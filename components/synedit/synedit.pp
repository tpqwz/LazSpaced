{-------------------------------------------------------------------------------
The contents of this file are subject to the Mozilla Public License
Version 1.1 (the "License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at
http://www.mozilla.org/MPL/

Software distributed under the License is distributed on an "AS IS" basis,
WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License for
the specific language governing rights and limitations under the License.

The Original Code is: SynEdit.pas, released 2000-04-07.
The Original Code is based on mwCustomEdit.pas by Martin Waldenburg, part of
the mwEdit component suite.
Portions created by Martin Waldenburg are Copyright (C) 1998 Martin Waldenburg.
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

  -DoubleBuffered
  -Font.CharSet
  -THintWindow
  -DragAcceptFiles

-------------------------------------------------------------------------------}

unit SynEdit
{$IFDEF WINCE}
{$IFnDEF WinIME}
{$DEFINE WithoutWinIME}
{$ENDIF}
{$ENDIF}
{$IFDEF Windows}
{$IFnDEF WithoutWinIME}
{$DEFINE WinIME}
{$DEFINE WinIMEFull}
{$ENDIF}
{$ENDIF}

{$IFDEF LCLCOCOA}
{$DEFINE CocoaIME}
{$ENDIF}

{$I synedit.inc}

{$IFDEF LCLGTK1}
{$DEFINE EnableDoubleBuf}
// gtk1 does not have double buffering
{$ENDIF}
{$IFDEF LCLGTK2}
{ $DEFINE EnableDoubleBuf}
// gtk2.10 paints faster to memory
// gtk2.12 paints faster directly
{$ENDIF}

{$IFDEF Windows}
(* * On Windows 10 there is an issue, where under certain conditions a "ghost" of the text caret remains visible.
     That is one or a series of vertical black lines remain on the screen.
     * This can be reproduced, by moving part (eg bottom) of editor off screen (not just behind the taskbar, but
     off screen). Then press caret down to scroll. Ghost carets will scroll in with the new text.
     Similar move caret to a place off-screen, unfocus editor, and refocus by clicking into the editor (move caret
     while setting focus).
     To reproduce, the editor must have a visible gutter; and must not have "current line" highlight.
     * The conditions to cause this:
     - Caret must be in part of editor that is outside the screen.
     - Caret must be destroyed (maybe only hidden?), or ScrollWindowEx must affect caret
     - Caret must be in a part of the editor for which NO call to "invalidate" was made,
       but which will be repainted.
       E.g. the gutter, but not the line area received an invalidate, and another line above/below was invalidated
       (can happen through ScrollWindowEx). -> In this case the paint message receives a rect, that contains the caret,
       even though the part containing the caret was never explicitly invalidated.
     If this happens, while the caret is on screen (even if hidden behind another window/taskbar) then all works ok.
     But if the caret was off screen, a permanent image of the caret will remain (once scrolled/moved into the screen area).
     It seem that in this case windows does not update the information, that the caret became "invisible" when paint did paint
     over it. So if the already over-painted caret, is later (by Windows) attempted to be hidden by a final "xor", then it actually
     is made permanently visible.

     As a solution, in the above conditions, the full line (actually the text part with the caret) must be invalidated too.
     Since this is hard to track, the workaround will invalidate the full line, in any case that potentially could meet the
     conditions
  *)
{$DEFINE Windows10GhostCaretIssue}
{$ENDIF}

interface

{ $DEFINE SYNSCROLLDEBUG}
{ $DEFINE VerboseKeys}
{ $DEFINE VerboseSynEditInvalidate}
{ $DEFINE SYNDEBUGPRINT}
{$IFDEF SynUndoDebug}
{$Define SynUndoDebugItems}
{$Define SynUndoDebugCalls}
{$ENDIF}

// LCL
// LazUtils
// SynEdit
// Markup
// Lines
// Gutter
uses LazSynIMMBase , {$IFDEF WinIME} LazSynIMM , {$ENDIF} {$IFDEF CocoaIME} LazSynCocoaIMM , {$ENDIF} {$IFDEF Gtk2IME} LazSynGtk2IMM , {$ENDIF} {$IFDEF USE_UTF8BIDI_LCL} FreeBIDI , utf8bidi , {$ENDIF} {$IFDEF WithSynExperimentalCharWidth} SynEditTextSystemCharWidth , {$ENDIF} Types , SysUtils , Classes , LCLIntf , LCLType , LMessages , LResources , Messages , Controls , Graphics , Forms , StdCtrls , ExtCtrls , Menus , Clipbrd , StdActns , LCLClasses , LazUtilities , LazMethodList , LazLoggerBase , LazTracer , LazUTF8 , SynEditTypes , SynEditSearch , SynEditKeyCmds , SynEditMouseCmds , SynEditMiscProcs , SynEditPointClasses , SynBeautifier , SynEditMarks , SynEditMarkup , SynEditMarkupHighAll , SynEditMarkupBracket , SynEditMarkupWordGroup , SynEditMarkupCtrlMouseLink , SynEditMarkupSpecialLine , SynEditMarkupSelection , SynEditMarkupSpecialChar , SynEditTextBase , LazSynEditText , SynEditTextBuffer , SynEditLines , SynEditTextTrimmer , SynEditTextTabExpander , SynEditTextDoubleWidthChars , SynEditFoldedView , SynGutterBase , SynGutter , SynEditMiscClasses , SynEditHighlighter , LazSynTextArea , SynEditTextBidiChars , SynGutterCodeFolding , SynGutterChanges , SynGutterLineNumber , SynGutterMarks , SynGutterLineOverview , LazEditMiscProcs , LazEditTextAttributes , LazEditTextGridPainter , LazEditMatchingBracketUtils , LazEditTypes , LazEditHighlighter , LazEditASyncRunner

const
    // SynDefaultFont is determined in InitSynDefaultFont()
    SynFontNameForDefault = 'syn/default'
    SynDefaultFontName : String = ''
    SynDefaultFontHeight : Integer = 0
    SynDefaultFontSize : Integer = 0
    SynDefaultFontPitch = fpFixed
    SynDefaultFontQuality = fqDefault

    // maximum scroll range
    MAX_SCROLL = 32767

type

    { TSynControlFont }

    TSynControlFont = class ( TControlFont ):
        private
        function IsSynFontNameStored : Boolean
        published
        property Name stored IsSynFontNameStored
        property Pitch default SynDefaultFontPitch
        property Quality default SynDefaultFontQuality

    TSynEditMarkupClass = SynEditMarkup . TSynEditMarkupClass
    TSynReplaceAction = ( raCancel , raSkip , raReplace , raReplaceAll )

    TSynDropFilesEvent = procedure ( Sender : TObject ; X , Y : integer ; AFiles : TStrings ) of object

    TPaintEvent = procedure ( Sender : TObject ; ACanvas : TCanvas ) of object

    TChangeUpdatingEvent = procedure ( ASender : TObject ; AnUpdating : Boolean ) of object

    TProcessCommandEvent = procedure ( Sender : TObject ; var Command : TSynEditorCommand ; var AChar : TUTF8Char ; Data : pointer ) of object

    TReplaceTextEvent = procedure ( Sender : TObject ; const ASearch , AReplace : string ; Line , Column : integer ; var ReplaceAction : TSynReplaceAction ) of object

    TSynCopyPasteAction = ( scaContinue , scaPlainText , scaAbort )
    TSynCopyPasteEvent = procedure ( Sender : TObject ; var AText : String ; var AMode : TSynSelectionMode ; ALogStartPos : TPoint ; var AnAction : TSynCopyPasteAction ) of object

    TSynEditCaretType = SynEditPointClasses . TSynCaretType

    // used in TextBetweenPointsEx
    // Caret stays at the same numeric values, if text is inserted before caret, the text moves, but the caret stays
    // Caret moves with text. Except if it is at a selection boundary, in which case it stays with the selection (movement depends on setMoveBlock/setExtendBlock)
    // Caret moves with text. Can be used if the caret should move away from the bound of a persistent selection
    TSynCaretAdjustMode = ( scamIgnore , scamAdjust , scamForceAdjust , scamEnd , scamBegin )

    (* This is used, if text is *replaced*.
     What to do with marks in text that is deleted/replaced
  *)
    // used in SetTextBetweenPoints
    //
    // smaDrop
    TSynMarksAdjustMode = ( smaMoveUp , smaKeep )

    // select the new text
    // keep/move existent selection (only if not setSelect)
    // weak persistent // see TSynBlockPersistMode
    // strong persistent // see TSynBlockPersistMode
    TSynEditTextFlag = ( setSelect , setPersistentBlock , setMoveBlock , setExtendBlock )
    TSynEditTextFlags = set of TSynEditTextFlag

    // trailing spaces
    TSynEditHasTextFlag = ( shtIncludeVirtual )
    TSynEditHasTextFlags = set of TSynEditHasTextFlag

    // when doing EnsureCursorPos keep top/Left, if they where set explicitly after the caret (only applies before handle creation)
    // Call TopView:=TopView / Ensure they are in MAX-scrollRange
    // MarkupManager is locked until handle gets created
    // Mouse-states
    // SynEdit is drag-source
    // SynEdit is drag target
    TSynStateFlag = ( sfCaretChanged , sfHideCursor , sfEnsureCursorPos , sfEnsureCursorPosAtResize , sfEnsureCursorPosForEditRight , sfEnsureCursorPosForEditLeft , sfExplicitTopLine , sfExplicitLeftChar , sfExplicitTopLineForFoldState , sfCheckScrollRangeVert , sfCheckScrollRangeHoriz , sfRecalculateScrollOnEdit , sfPreventScrollAfterSelect , sfIgnoreNextChar , sfPainting , sfHasPainted , sfHasScrolled , sfScrollBarChanged , sfHorizScrollBarVisible , sfVertScrollBarVisible , sfGutterResized , sfAfterLoadFromFileNeeded , sfAfterHandleCreatedNeeded , sfRecalcCharExtentNeeded , sfRecalcCharsAndLinesInWinNeeded , sfMarkupMgrWaitingForHandle , sfLeftGutterClick , sfRightGutterClick , sfInClick , sfDblClicked , sfTripleClicked , sfQuadClicked , sfWaitForDragging , sfWaitForDraggingNoCaret , sfIsDragging , sfDraggingOver , sfWaitForMouseSelecting , sfMouseSelecting , sfMouseDoneSelecting , sfIgnoreUpClick , sfSelChanged )
    //mh 2000-10-30
    TSynStateFlags = set of TSynStateFlag

    TSynEditorMouseOption = SynEditMouseCmds . TSynEditorMouseOption
    //emUseMouseActions          // Enable mouse actions
    //emAltSetsColumnMode        // Allows to activate "column" selection mode, if <Alt> key is pressed and text is being selected with mouse
    //emDragDropEditing          // Allows to drag-and-drop text blocks within the control
    //emRightMouseMovesCursor    // When clicking with the right mouse button, for a popup menu, move the caret to clicked position
    //emDoubleClickSelectsLine   // Selects entire line with double-click, otherwise double-click selects only current word
    //emShowCtrlMouseLinks       // Pressing <Ctrl> key (SYNEDIT_LINK_MODIFIER) will highlight the word under mouse cursor
    //emCtrlWheelZoom            // Allows to zoom editor by <Ctrl+MouseWheel> commands
    TSynEditorMouseOptions = SynEditMouseCmds . TSynEditorMouseOptions

    // options for textbuffersharing
    // Shared Editors use the same list of marks
    TSynEditorShareOption = ( eosShareMarks )
    TSynEditorShareOptions = set of TSynEditorShareOption

    TSynVisibleSpecialChars = SynEditTypes . TSynVisibleSpecialChars

const
    //
    // Allows you to select a block of text and drag it within the document to another location
    // When clicking with the right mouse for a popup menu, move the cursor to that location
    // Select line on double click
    // Pressing Ctrl (SYNEDIT_LINK_MODIFIER) will highlight the word under the mouse cursor
    SYNEDIT_OLD_MOUSE_OPTIONS = [ eoAltSetsColumnMode , eoDragDropEditing , eoRightMouseMovesCursor , eoDoubleClickSelectsLine , eoShowCtrlMouseLinks ]

    // eoAltSetsColumnMode
    // eoDragDropEditing
    // eoRightMouseMovesCursor
    // eoDoubleClickSelectsLine
    // eoShowCtrlMouseLinks
    SYNEDIT_OLD_MOUSE_OPTIONS_MAP : array [ eoAltSetsColumnMode .. eoShowCtrlMouseLinks ] of TSynEditorMouseOption = ( emAltSetsColumnMode , emDragDropEditing , emRightMouseMovesCursor , emDoubleClickSelectsLine , emShowCtrlMouseLinks )

    SYNEDIT_DEFAULT_SHARE_OPTIONS = [ eosShareMarks ]

    SYNEDIT_DEFAULT_VISIBLESPECIALCHARS = [ vscSpace , vscTabAtLast ]

type
    // use scAll to update a statusbar when another TCustomSynEdit got the focus
    TSynStatusChange = SynEditTypes . TSynStatusChange
    TSynStatusChanges = SynEditTypes . TSynStatusChanges
    TStatusChangeEvent = SynEditTypes . TStatusChangeEvent

    TCustomSynEdit = class

    { TLazSynEditPlugin }

    TLazSynEditPlugin = class ( TSynEditFriend ):
        protected
        procedure BeforeEditorChange; virtual;
        procedure AfterEditorChange; virtual;
        procedure RegisterToEditor ( AValue : TCustomSynEdit )
        procedure UnRegisterFromEditor ( AValue : TCustomSynEdit )
        procedure SetEditor ( const AValue : TCustomSynEdit ); virtual;
        function GetEditor : TCustomSynEdit
        // if true, this will be destroyed by synedit
        function OwnedByEditor : Boolean; virtual;
        procedure DoEditorDestroyed ( const AValue : TCustomSynEdit ); virtual;
        procedure DoEditorAdded ( AValue : TCustomSynEdit ); virtual;
        procedure DoEditorRemoving ( AValue : TCustomSynEdit ); virtual;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        property Editor : TCustomSynEdit read GetEditor write SetEditor

    { TSynHookedKeyTranslationList }

    TSynHookedKeyTranslationList = Class ( TMethodList ):
        public
        // ComboKeyStrokes decides, either FinishComboOnly, or new stroke
        procedure CallHookedKeyTranslationHandlers ( Sender : TObject ; Code : word ; SState : TShiftState ; var Data : pointer ; var IsStartOfCombo : boolean ; var Handled : boolean ; var Command : TSynEditorCommand ; var ComboKeyStrokes : TSynEditKeyStrokes )

    { TSynUndoRedoItemHandlerList }

    TSynUndoRedoItemHandlerList = Class ( TMethodList ):
        public
        function CallUndoRedoItemHandlers ( Caller : TObject ; Item : TSynEditUndoItem ) : Boolean

    { TLazSynMouseDownEventList }

    TLazSynMouseDownEventList = Class ( TMethodList ):
        public
        procedure CallMouseDownHandlers ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer )

    { TSynEditMouseLastCaretEventList }

    TSynEditMouseLastCaretEventList = Class ( TMethodList ):
        public
        procedure CallMouseLastCaretHandlers ( Sender : TObject ; Caret : TPoint )

    { TLazSynKeyDownEventList }

    TLazSynKeyDownEventList = Class ( TMethodList ):
        public
        procedure CallKeyDownHandlers ( Sender : TObject ; var Key : Word ; Shift : TShiftState )

    { TLazSynKeyPressEventList }

    TLazSynKeyPressEventList = Class ( TMethodList ):
        public
        procedure CallKeyPressHandlers ( Sender : TObject ; var Key : char )

    { TLazSynUtf8KeyPressEventList }

    TLazSynUtf8KeyPressEventList = Class ( TMethodList ):
        public
        procedure CallUtf8KeyPressHandlers ( Sender : TObject ; var UTF8Key : TUTF8Char )

    TGutterClickEvent = SynGutterBase . TGutterClickEvent {%H-}

    TSynMouseLinkEvent = procedure ( Sender : TObject ; X , Y : Integer ; var AllowMouseLink : Boolean ) of object

    TSynHomeMode = ( synhmDefault , synhmFirstWord )

    TSynCoordinateMappingFlag = SynEditTypes . TSynCoordinateMappingFlag
    TSynCoordinateMappingFlags = SynEditTypes . TSynCoordinateMappingFlags

    // begin or end of word with smart gaps (1 char)
    TLazSynWordBoundary = ( swbWordBegin , swbWordEnd , swbTokenBegin , swbTokenEnd , swbCaseChange , swbWordSmart )

    { TSynScrollOnEditOptions }

    TSynScrollOnEditOptions = class ( TPersistent ):
        private
        FKeepBorderDistance : integer
        FKeepBorderDistancePercent : integer
        FOnChange : TNotifyEvent
        FScrollExtraColumns : integer
        FScrollExtraMax : integer
        FScrollExtraPercent : integer
        procedure SetKeepBorderDistance ( AValue : integer )
        procedure SetKeepBorderDistancePercent ( AValue : integer )
        procedure SetScrollExtraColumns ( AValue : integer )
        procedure SetScrollExtraMax ( AValue : integer )
        procedure SetScrollExtraPercent ( AValue : integer )
        protected
        FCurrentDistance : integer
        FCurrentColumns : integer
        public
        constructor Create
        procedure Assign ( Source : TPersistent ); override;
        procedure SetDefaults; virtual;
        property OnChange : TNotifyEvent read FOnChange write FOnChange

        property KeepBorderDistance : integer read FKeepBorderDistance write SetKeepBorderDistance
        property KeepBorderDistancePercent : integer read FKeepBorderDistancePercent write SetKeepBorderDistancePercent
        property ScrollExtraColumns : integer read FScrollExtraColumns write SetScrollExtraColumns
        property ScrollExtraPercent : integer read FScrollExtraPercent write SetScrollExtraPercent
        property ScrollExtraMax : integer read FScrollExtraMax write SetScrollExtraMax

    { TSynScrollOnEditLeftOptions }

    TSynScrollOnEditLeftOptions = class ( TSynScrollOnEditOptions ):
        private
        const CKeepBorderDistance = 2
        CKeepBorderDistancePercent = 0
        CScrollExtraColumns = 5
        CScrollExtraPercent = 20
        CScrollExtraMax = 10
        public
        procedure SetDefaults; override;
        published
        property KeepBorderDistance default CKeepBorderDistance
        property KeepBorderDistancePercent default CKeepBorderDistancePercent
        property ScrollExtraColumns default CScrollExtraColumns
        property ScrollExtraPercent default CScrollExtraPercent
        property ScrollExtraMax default CScrollExtraMax

    { TSynScrollOnEditRightOptions }

    TSynScrollOnEditRightOptions = class ( TSynScrollOnEditOptions ):
        private
        const CKeepBorderDistance = 0
        CKeepBorderDistancePercent = 0
        CScrollExtraColumns = 10
        CScrollExtraPercent = 30
        CScrollExtraMax = 25
        public
        procedure SetDefaults; override;
        published
        property KeepBorderDistance default CKeepBorderDistance
        property KeepBorderDistancePercent default CKeepBorderDistancePercent
        property ScrollExtraColumns default CScrollExtraColumns
        property ScrollExtraPercent default CScrollExtraPercent
        property ScrollExtraMax default CScrollExtraMax

    { TCustomSynEdit }

    TCustomSynEdit = class ( TSynEditBase ):
        procedure SelAvailChange ( Sender : TObject )
        private
        type
            TSynDecPaintLockState = ( dplNoNewPaintLock , dplNoAfterLoadFromFile , dplNoUpdateScrollBar , dplNoScrollAfterTopLine , dplNoEnsureCursorPos , dplNoUpdateCaret , dplNoStatusChange , dplNoSelAvailChange , dplNoResetScrollRange )
            TSynDecPaintLockStates = set of TSynDecPaintLockState
        private
        FImeHandler : LazSynIme
        {$IFDEF Gtk2IME}
        protected
        procedure GTK_IMComposition ( var Message : TMessage ); message LM_IM_COMPOSITION;
        {$ENDIF}
        {$IFDEF CocoaIME}
        private
        procedure COCOA_IMComposition ( var Message : TMessage ); message LM_IM_COMPOSITION;
        {$ENDIF}
        {$IFDEF WinIME}
        private
        procedure WMImeRequest ( var Msg : TMessage ); message WM_IME_REQUEST;
        procedure WMImeNotify ( var Msg : TMessage ); message WM_IME_NOTIFY;
        procedure WMImeStartComposition ( var Msg : TMessage ); message WM_IME_STARTCOMPOSITION;
        procedure WMImeComposition ( var Msg : TMessage ); message WM_IME_COMPOSITION;
        procedure WMImeEndComposition ( var Msg : TMessage ); message WM_IME_ENDCOMPOSITION; {$ENDIF}
        private
        procedure SetImeHandler ( AValue : LazSynIme )
        protected
        // SynEdit takes ownership
        property ImeHandler : LazSynIme read FImeHandler write SetImeHandler
        private
        procedure WMDropFiles ( var Msg : TMessage ); message WM_DROPFILES;
        procedure WMEraseBkgnd ( var Msg : TMessage ); message WM_ERASEBKGND;
        procedure WMGetDlgCode ( var Msg : TWMGetDlgCode ); message WM_GETDLGCODE;
        procedure WMHScroll ( var Msg : TLMScroll ); message WM_HSCROLL;
        procedure WMKillFocus ( var Msg : TWMKillFocus ); message WM_KILLFOCUS;
        procedure WMExit ( var Message : TLMExit ); message LM_EXIT;
        procedure WMMouseWheel ( var Message : TLMMouseEvent ); message LM_MOUSEWHEEL;
        //procedure WMMouseWheel(var Msg: TMessage); message WM_MOUSEWHEEL;
        procedure WMMouseHorizWheel ( var Message : TLMMouseEvent ); message LM_MOUSEHWHEEL;
        procedure WMSetFocus ( var Msg : TLMSetFocus ); message WM_SETFOCUS;
        procedure WMVScroll ( var Msg : TLMScroll ); message WM_VSCROLL;
        protected
        procedure CMWantSpecialKey ( var Message : TLMessage ); message CM_WANTSPECIALKEY;
        private
        FScrollOnEditLeftOptions : TSynScrollOnEditOptions
        FScrollOnEditRightOptions : TSynScrollOnEditOptions
        FTextCursor , FOffTextCursor , FOverrideCursor : TCursor
        FBlockIndent : integer
        FBlockTabIndent : integer
        FCaret : TSynEditCaret
        FInternalCaret : TSynEditCaret
        //FScreenCaret: TSynEditScreenCaret;
        FInternalBlockSelection : TSynEditSelection
        FLastCaretXForMoveSelection : Integer
        FOnChangeUpdating : TChangeUpdatingEvent
        FMouseSelectionMode : TSynSelectionMode
        FMouseSelectionCmd : TSynEditorMouseCommand
        fMarkupManager : TSynEditMarkupManager
        fMarkupHighAll : TSynEditMarkupHighlightAll
        fMarkupHighCaret : TSynEditMarkupHighlightAllCaret
        fMarkupBracket : TSynEditMarkupBracket
        fMarkupWordGroup : TSynEditMarkupWordGroup
        fMarkupCtrlMouse : TSynEditMarkupCtrlMouseLink
        fMarkupSpecialLine : TSynEditMarkupSpecialLine
        fMarkupSelection : TSynEditMarkupSelection
        fMarkupSpecialChar : TSynEditMarkupSpecialChar
        fSynTextFont : TFont
        FLastSetFontSize : Integer
        fInserting : Boolean
        FLastMouseLocation : TSynMouseLocationInfo
        FChangedLinesStart : integer
        // 1 based, 0 means invalid
        FChangedLinesEnd : integer
        // 1 based, 0 means invalid, -1 means rest of screen
        FChangedLinesDiff : integer
        // count changed +/-
        FBeautifier , FDefaultBeautifier : TSynCustomBeautifier
        FBeautifyStartLineIdx , FBeautifyEndLineIdx : Integer

        FFoldedLinesView : TSynEditFoldedView
        FShareOptions : TSynEditorShareOptions
        FVisibleSpecialChars : TSynVisibleSpecialChars
        FTextViewsManager : TSynTextViewsManager
        FTrimmedLinesView : TSynEditStringTrimmingList
        FDoubleWidthChrLinesView : SynEditStringDoubleWidthChars
        FBidiChrLinesView : TSynEditStringBidiChars
        {$IFDEF WithSynExperimentalCharWidth}
        FSysCharWidthLinesView : TSynEditStringSystemWidthChars
        {$ENDIF}
        FTabbedLinesView : TSynEditStringTabExpanderBase
        FTheLinesView : TSynEditStringsLinked
        FLines : TSynEditStringListBase
        // The real (un-mapped) line-buffer
        FStrings : TStrings
        // External TStrings based interface to the Textbuffer

        fMaxLeftChar : Integer
        // 1024
        FPaintLock : Integer
        FPaintLockOwnerCnt : Integer
        FUndoBlockAtPaintLock : Integer
        FStatusChangeLock : Integer
        FRecalcCharsAndLinesLock : Integer
        FDoingResizeLock : Integer
        FInvalidateRect : TRect
        FInDecPaintLockState : TSynDecPaintLockStates
        {$IFOPT C+}
        // asserts on
        FAssertInDecPaintLockDone : TSynDecPaintLockStates
        {$ENDIF}
        FScrollBars : TScrollStyle
        FOldTopView : Integer
        FCachedTopLine , FCachedBottomLine , FCachedPartialBottomLine : Integer
        FLastTextChangeStamp : Int64
        fHighlighter : TLazEditCustomHighlighter
        fUndoList : TSynEditUndoList
        fRedoList : TSynEditUndoList
        FBookMarks : array [ 0 .. 9 ] of TSynEditMark
        fMouseDownX : integer
        fMouseDownY : integer
        FMouseDownButton : TMouseButton
        FMouseDownShift : TShiftState
        FConfirmMouseDownMatchAct : TSynEditMouseAction
        FConfirmMouseDownMatchFound : Boolean
        FMouseWheelAccumulator , FMouseWheelLinesAccumulator : Array [ Boolean ] of integer
        fOverwriteCaret : TSynEditCaretType
        fInsertCaret : TSynEditCaretType
        FKeyStrokes : TSynEditMainKeyStrokes
        FCurrentComboKeyStrokes : TSynEditKeyStrokes
        // Holding info about the keystroke(s) already received for a mult-stroke-combo
        FMouseActions , FMouseSelActions , FMouseTextActions : TSynEditMouseInternalActions
        FMouseActionSearchHandlerList : TSynEditMouseActionSearchList
        FMouseActionExecHandlerList : TSynEditMouseActionExecList
        FMouseLastCaretHandlerList : TSynEditMouseLastCaretEventList
        FMouseActionShiftMask : TShiftState
        FMarkList : TSynEditMarkList
        FUseUTF8 : boolean deprecated 'always true'
        fWantTabs : boolean
        FLeftGutter , FRightGutter : TSynGutter
        //FOnGutterClick: TGutterClickEvent; // TODO: Use in 5.99 when FLeftGutter.OnGutterClick is removed
        fTabWidth : integer
        fTextDrawer : TLazEditTextGridPainter
        FPaintLineColor , FPaintLineColor2 : TLazEditTextAttributeModifier
        fStateFlags : TSynStateFlags
        fStatusChanges : TSynStatusChanges
        fTSearch : TSynEditSearch
        fHookedCommandHandlers : TList
        FHookedKeyTranslationList : TSynHookedKeyTranslationList
        FUndoRedoItemHandlerList : TSynUndoRedoItemHandlerList
        FMouseDownEventList : TLazSynMouseDownEventList
        FQueryMouseCursorList : TObject
        FKeyDownEventList : TLazSynKeyDownEventList
        FKeyUpEventList : TLazSynKeyDownEventList
        FKeyPressEventList : TLazSynKeyPressEventList
        FUtf8KeyPressEventList : TLazSynUtf8KeyPressEventList
        FStatusChangedList : TObject
        FPaintEventHandlerList : TObject
        // TSynPaintEventHandlerList
        FScrollEventHandlerList : TObject
        // TSynScrollEventHandlerList
        FPlugins : TList
        fScrollTimer : TTimer
        FScrollDeltaX , FScrollDeltaY : Integer
        FInMouseClickEvent : Boolean
        // event handlers
        FOnCutCopy : TSynCopyPasteEvent
        FOnPaste : TSynCopyPasteEvent
        fOnChange : TNotifyEvent
        FOnClearMark : TPlaceMarkEvent
        // djlp 2000-08-29
        fOnCommandProcessed : TProcessCommandEvent
        fOnDropFiles : TSynDropFilesEvent
        fOnPaint : TPaintEvent
        FOnPlaceMark : TPlaceMarkEvent
        fOnProcessCommand : TProcessCommandEvent
        fOnProcessUserCommand : TProcessCommandEvent
        fOnReplaceText : TReplaceTextEvent
        fOnSpecialLineColors : TSpecialLineColorsEvent
        // needed, because bug fpc 11926
        fOnStatusChange : TStatusChangeEvent
        FOnSpecialLineMarkup : TSpecialLineMarkupEvent
        // needed, because bug fpc 11926
        FOnClickLink : TMouseEvent
        FOnMouseLink : TSynMouseLinkEvent
        FPendingFoldState : String

        procedure DoTopViewChanged ( Sender : TObject )
        function GetFont : TSynControlFont; inline;
        function GetIsStickySelecting : Boolean
        function GetKeyStrokesStored : Boolean
        function GetOnSpecialLineMarkupEx : TSpecialLineMarkupExEvent
        procedure SetFont ( AValue : TSynControlFont )
        procedure SetOnSpecialLineMarkupEx ( AValue : TSpecialLineMarkupExEvent )
        procedure SetScrollOnEditLeftOptions ( AValue : TSynScrollOnEditOptions )
        procedure SetScrollOnEditRightOptions ( AValue : TSynScrollOnEditOptions )
        procedure SetTabViewClass ( AValue : TSynEditStringTabExpanderClass )
        procedure UpdateScreenCaret
        procedure AquirePrimarySelection
        function GetChangeStamp : int64
        function GetDefSelectionMode : TSynSelectionMode
        function GetFoldedCodeLineColor : TLazEditHighlighterAttributesModifier
        function GetFoldState : String
        function GetHiddenCodeLineColor : TLazEditHighlighterAttributesModifier
        function GetPaintLockOwner : TSynEditBase
        function GetPlugin ( Index : Integer ) : TLazSynEditPlugin
        function GetRightEdge : Integer
        function GetRightEdgeColor : TColor
        function GetTextBetweenPoints ( aStartPoint , aEndPoint : TPoint ) : String
        procedure SetBlockTabIndent ( AValue : integer )
        procedure SetBracketMatchColor ( AValue : TLazEditHighlighterAttributesModifier )
        procedure SetTextCursor ( AValue : TCursor )
        procedure SetDefSelectionMode ( const AValue : TSynSelectionMode )
        procedure SetFoldedCodeColor ( AValue : TLazEditHighlighterAttributesModifier )
        procedure SetFoldedCodeLineColor ( AValue : TLazEditHighlighterAttributesModifier )
        procedure SetFoldState ( const AValue : String )
        procedure SetHiddenCodeLineColor ( AValue : TLazEditHighlighterAttributesModifier )
        procedure SetHighlightAllColor ( AValue : TLazEditHighlighterAttributesModifier )
        procedure SetIncrementColor ( AValue : TLazEditHighlighterAttributesModifier )
        procedure SetLineHighlightColor ( AValue : TLazEditHighlighterAttributesModifier )
        procedure SetMouseLinkColor ( AValue : TLazEditHighlighterAttributesModifier )
        procedure SetOffTextCursor ( AValue : TCursor )
        procedure SetPaintLockOwner ( const AValue : TSynEditBase )
        procedure SetShareOptions ( const AValue : TSynEditorShareOptions )
        procedure SetTextBetweenPointsSimple ( aStartPoint , aEndPoint : TPoint ; const AValue : String )
        procedure SetTextBetweenPointsEx ( aStartPoint , aEndPoint : TPoint ; aCaretMode : TSynCaretAdjustMode ; const AValue : String )
        procedure SetVisibleSpecialChars ( AValue : TSynVisibleSpecialChars )
        procedure SurrenderPrimarySelection
        procedure ComputeCaret ( X , Y : Integer )
        procedure DoBlockIndent ( AColumnIndentOutside : Boolean = False )
        procedure DoBlockIndentColSel ( AnIndentOutside : Boolean = False ; ADeleteAtRightBound : Boolean = False )
        procedure DoBlockUnindent ( AColumnIndentOutside : Boolean = False )
        procedure DoBlockUnindentColSel ( AnIndentOutside : Boolean = False ; ADeleteAtLeftBound : Boolean = False )
        procedure DoHomeKey ( aMode : TSynHomeMode = synhmDefault )
        procedure DoEndKey
        procedure DoTabKey
        function FindHookedCmdEvent ( AHandlerProc : THookedCommandEvent ) : integer
        function GetBracketHighlightStyle : TSynEditBracketHighlightStyle
        function GetCanPaste : Boolean
        function GetFoldedCodeColor : TLazEditHighlighterAttributesModifier
        function GetMarkup ( Index : integer ) : TSynEditMarkup
        function GetMarkupByClass ( Index : TSynEditMarkupClass ) : TSynEditMarkup
        function GetCaretUndo : TSynEditUndoItem
        function GetHighlightAllColor : TLazEditHighlighterAttributesModifier
        function GetIncrementColor : TLazEditHighlighterAttributesModifier
        function GetLineHighlightColor : TLazEditHighlighterAttributesModifier
        function GetOnGutterClick : TGutterClickEvent
        function GetBracketMatchColor : TLazEditHighlighterAttributesModifier
        function GetMouseLinkColor : TLazEditHighlighterAttributesModifier
        function GetTrimSpaceType : TSynEditStringTrimmingType
        procedure SetBracketHighlightStyle ( const AValue : TSynEditBracketHighlightStyle )
        procedure SetOnGutterClick ( const AValue : TGutterClickEvent )
        procedure SetSpecialLineColors ( const AValue : TSpecialLineColorsEvent )
        procedure SetSpecialLineMarkup ( const AValue : TSpecialLineMarkupEvent )
        function GetHookedCommandHandlersCount : integer
        function GetLineText : string
        function GetCharLen ( const Line : string ; CharStartPos : integer ) : integer
        // TODO: deprecated
        procedure SetBeautifier ( NewBeautifier : TSynCustomBeautifier )
        function GetMaxUndo : Integer
        procedure SetTrimSpaceType ( const AValue : TSynEditStringTrimmingType )
        function SynGetText : string
        procedure GutterChanged ( Sender : TObject )
        procedure GutterResized ( Sender : TObject )
        // x-pixel pos of first char on canvas
        function TextLeftPixelOffset ( IncludeGutterTextDist : Boolean = True ) : Integer
        function TextRightPixelOffset : Integer
        function IsPointInSelection ( Value : TPoint ; AnIgnoreAtSelectionBound : Boolean = False ) : boolean
        procedure LockUndo
        procedure MoveCaretHoriz ( DX : integer )
        procedure MoveCaretVert ( DY : integer ; UseScreenLine : Boolean = False )
        procedure PrimarySelectionRequest ( const RequestedFormatID : TClipboardFormat ; Data : TStream )
        procedure ScanRanges
        procedure ScanChangedLines ( AChangedLinesStart , AChangedLinesEnd , AChangedLinesDiff : Integer ; ATextChanged : Boolean )
        procedure IdleScanRanges ( AnEditorId : TLazEditEditorId ; ATaskId : TLazEditTaskId ; AMaxTime : integer ; var AData : Pointer ; var ADone : boolean ; var APriorities : TTLazEditTaskPriorities )
        procedure DoBlockSelectionChanged ( Sender : TObject )
        procedure SetBlockIndent ( const AValue : integer )
        procedure SetCaretAndSelection ( const ptCaret , ptBefore , ptAfter : TPoint ; Mode : TSynSelectionMode = smCurrent ; MakeSelectionVisible : Boolean = False ; AForceSingleLineSelected : Boolean = False )
        procedure SetGutter ( const Value : TSynGutter )
        procedure SetRightGutter ( const AValue : TSynGutter )
        procedure RemoveHooksFromHighlighter
        procedure SetInsertCaret ( const Value : TSynEditCaretType )
        procedure SetInsertMode ( const Value : boolean )
        procedure SetKeyStrokes ( const Value : TSynEditMainKeyStrokes )
        procedure SetLastMouseCaret ( const AValue : TPoint )
        function CurrentMaxLeftChar ( AIncludeCharsInWin : Boolean = False ) : Integer

        function CurrentMaxLineLen : Integer
        procedure SetLineText ( Value : string )
        procedure SetMaxLeftChar ( Value : integer )
        procedure SetMaxUndo ( const Value : Integer )
        procedure UpdateOptions
        procedure UpdateOptions2
        procedure UpdateMouseOptions
        procedure SetOverwriteCaret ( const Value : TSynEditCaretType )
        procedure SetRightEdge ( Value : Integer )
        procedure SetRightEdgeColor ( Value : TColor )
        procedure SetScrollBars ( const Value : TScrollStyle )
        function GetSelectionMode : TSynSelectionMode
        procedure SetSelectionMode ( const Value : TSynSelectionMode )
        procedure SetTabWidth ( Value : integer )
        procedure SynSetText ( const Value : string )
        function CurrentMaxTopView : Integer
        procedure ScrollAfterTopLineChanged
        procedure SetWantTabs ( const Value : boolean )
        procedure SetWordBlock ( Value : TPoint )
        procedure SetLineBlock ( Value : TPoint ; WithLeadSpaces : Boolean = True )
        procedure SetParagraphBlock ( Value : TPoint )
        procedure RecalcScrollOnEdit ( Sender : TObject )
        procedure RecalcCharsAndLinesInWin ( CheckCaret : Boolean )
        procedure ResetScrollAfterRecalcCharsAndLinesInWin
        procedure StatusChangedEx ( Sender : TObject ; Changes : TSynStatusChanges )
        procedure UndoRedoAdded ( Sender : TObject )
        procedure ModifiedChanged ( Sender : TObject )
        procedure UnlockUndo
        procedure UpdateCaret ( IgnorePaintLock : Boolean = False )
        procedure UpdateScrollBars
        procedure ChangeTextBuffer ( NewBuffer : TSynEditStringList )
        function IsMarkListShared : Boolean
        procedure RecreateMarkList
        procedure DestroyMarkList
        procedure ExtraLineCharsChanged ( Sender : TObject )
        procedure InternalBeginUndoBlock ( aList : TSynEditUndoList = nil )
        // includes paintlock
        procedure InternalEndUndoBlock ( aList : TSynEditUndoList = nil )
        protected
        FScreenCaretPainterClass : TSynEditScreenCaretPainterClass deprecated 'need refactor'
        {$IFDEF EnableDoubleBuf}
        // the double buffer
        BufferBitmap : TBitmap ; SavedCanvas : TCanvas
        // the normal TCustomControl canvas during paint
        {$ENDIF}
        FTextArea : TLazSynTextArea
        FLeftGutterArea , FRightGutterArea : TLazSynGutterArea
        FPaintArea : TLazSynSurfaceManager
        property ScreenCaret : TSynEditScreenCaret read FScreenCaret
        property OnClickLink : TMouseEvent read FOnClickLink write FOnClickLink
        property OnMouseLink : TSynMouseLinkEvent read FOnMouseLink write FOnMouseLink

        procedure Paint; override;
        procedure StartPaintBuffer ( const ClipRect : TRect )
        procedure EndPaintBuffer ( const ClipRect : TRect )
        procedure DoOnPaint; virtual;
        function GetPaintArea : TLazSynSurfaceManager; override;
        procedure IncPaintLock
        procedure DecPaintLock
        procedure DoIncPaintLock ( Sender : TObject )
        procedure DoDecPaintLock ( Sender : TObject )
        procedure DoIncForeignPaintLock ( Sender : TObject )
        procedure DoDecForeignPaintLock ( Sender : TObject )
        // Called *before* paintlock, and *after* paintlock
        procedure SetUpdateState ( NewUpdating : Boolean ; Sender : TObject ); virtual;
        procedure IncStatusChangeLock
        procedure DecStatusChangeLock
        procedure StatusChanged ( AChanges : TSynStatusChanges ); override;
        property PaintLockOwner : TSynEditBase read GetPaintLockOwner write SetPaintLockOwner
        property TextDrawer : TLazEditTextGridPainter read fTextDrawer

        procedure DoAutoAdjustLayout ( const AMode : TLayoutAdjustmentPolicy ; const AXProportion , AYProportion : Double ); override;
        protected
        function WaitingForInitialSize : boolean; inline;
        procedure DoHandleInitialSizeFinished
        procedure DoAllAutoSize; override;
        procedure CreateHandle; override;
        procedure CreateParams ( var Params : TCreateParams ); override;
        procedure CreateWnd; override;
        procedure DestroyWnd; override;
        procedure VisibleChanged; override;
        procedure Loaded; override;
        function GetChildOwner : TComponent; override;
        procedure KeyDown ( var Key : Word ; Shift : TShiftState ); override;
        procedure UTF8KeyPress ( var Key : TUTF8Char ); override;
        procedure KeyPress ( var Key : Char ); override;
        procedure KeyUp ( var Key : Word ; Shift : TShiftState ); override;
        procedure MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ); override;
        procedure MouseMove ( Shift : TShiftState ; X , Y : Integer ); override;
        procedure MouseUp ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ); override;
        procedure DragTimerHandler
        procedure ScrollTimerHandler ( Sender : TObject )
        procedure DoContextPopup ( MousePos : TPoint ; var Handled : Boolean ); override;
        function GetMouseActionInfo ( AButton : TSynMouseButton ; AShift : TShiftState ; X , Y : Integer ; ACCount : TSynMAClickCount ; ADir : TSynMAClickDir ; AWheelDelta : Integer = 0 ) : TSynEditMouseActionInfo
        procedure FindAndHandleMouseAction ( var AnInfo : TSynEditMouseActionInfo ; out AnActionResult : TSynEditMouseActionResult )
        function DoHandleMouseAction ( AnActionList : TSynEditMouseActions ; var AnInfo : TSynEditMouseActionInfo ) : Boolean
        procedure DoHandleMouseActionResult ( AnActionResult : TSynEditMouseActionResult )
        function CheckDragDropAccept ( ANewCaret : TPoint ; ASource : TObject ; out ADropMove : boolean ) : boolean

        protected
        function GetBlockBegin : TPoint; override;
        function GetBlockEnd : TPoint; override;
        procedure SetBlockBegin ( Value : TPoint ); override;
        procedure SetBlockEnd ( Value : TPoint ); override;
        function GetCharsInWindow : Integer; override;
        function GetCharWidth : integer; override;
        function GetLeftChar : Integer; override;
        function GetLineHeight : integer; override;
        function GetLinesInWindow : Integer; override;
        function GetTopLine : Integer; override;
        function GetBottomLine : Integer; override;
        function GetPartialBottomLine : Integer; override;
        procedure SetLeftChar ( Value : Integer ); override;
        procedure SetTopLine ( Value : Integer ); override;
        function GetCaretX : Integer; override;
        function GetCaretY : Integer; override;
        function GetCaretXY : TPoint; override;
        procedure SetCaretX ( const Value : Integer ); override;
        procedure SetCaretY ( const Value : Integer ); override;
        procedure SetCaretXY ( Value : TPoint ); override;
        function GetLogicalCaretXY : TPoint; override;
        procedure SetLogicalCaretXY ( const NewLogCaretXY : TPoint ); override;
        function GetMouseActions : TSynEditMouseActions; override;
        function GetMouseSelActions : TSynEditMouseActions; override;
        function GetMouseTextActions : TSynEditMouseActions; override;
        procedure SetMouseActions ( const AValue : TSynEditMouseActions ); override;
        procedure SetMouseSelActions ( const AValue : TSynEditMouseActions ); override;
        procedure SetMouseTextActions ( AValue : TSynEditMouseActions ); override;
        procedure SetExtraCharSpacing ( const Value : integer ); override;
        procedure SetExtraLineSpacing ( const Value : integer ); override;
        procedure SetHighlighter ( const Value : TLazEditCustomHighlighter ); virtual;
        procedure UpdateShowing; override;
        (* Fractions go +/- 1..256 // Fraction bigger 256 mean on opposite side outside hot zone *)
        procedure SetColor ( Value : TColor ); override;
        function GetDragHotZoneInfo ( x , y : Integer ; out HorizFraction , VertFraction : Integer ) : boolean
        procedure DragOver ( Source : TObject ; X , Y : Integer ; State : TDragState ; var Accept : Boolean ); override;
        procedure DoOnResize; override;
        procedure CalculatePreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); override;
        function RealGetText : TCaption; override;
        procedure RealSetText ( const Value : TCaption ); override;
        function GetLines : TStrings; override;
        function GetModified : Boolean; override;
        function GetViewedTextBuffer : TSynEditStringsLinked; override;
        function GetFoldedTextBuffer : TObject; override;
        function GetTextBuffer : TSynEditStrings; override;
        procedure SetLines ( Value : TStrings ); override;
        function GetMarkupMgr : TObject; override;
        function GetCanRedo : Boolean; override;
        function GetCanUndo : Boolean; override;
        function GetCaretObj : TSynEditCaret; override;
        function GetHighlighterObj : TLazEditCustomHighlighter; override;
        function GetMarksObj : TObject; override;
        function GetSelectedColor : TLazEditHighlighterAttributesModifier; override;
        function GetTextViewsManager : TSynTextViewsManager; override;
        procedure FontChanged ( Sender : TObject ); override;
        function ControlFontClass : TControlFontClass; override;
        Procedure LineCountChanged ( Sender : TSynEditStrings ; AIndex , ACount : Integer )
        Procedure LineTextChanged ( Sender : TSynEditStrings ; AIndex , ACount : Integer )
        procedure SizeOrFontChanged ( bFont : boolean )
        procedure DoHighlightChanged ( Sender : TSynEditStrings ; AIndex , ACount : Integer )
        procedure DoHighlightAttribChanged ( Sender : TObject )
        procedure DoHighlightRescanNeeded ( Sender : TObject )
        procedure ListCleared ( Sender : TObject )
        procedure FoldChanged ( Sender : TSynEditStrings ; aIndex , aCount : Integer )
        function GetTopView : Integer
        procedure SetTopView ( AValue : Integer )
        procedure MarkListChange ( Sender : TSynEditMark ; Changes : TSynEditMarkChangeReasons )
        procedure NotifyHookedCommandHandlers ( var Command : TSynEditorCommand ; var AChar : TUTF8Char ; Data : pointer ; ATime : THookedCommandFlag ); virtual;
        function NextWordLogicalPos ( ABoundary : TLazSynWordBoundary = swbWordBegin ; WordEndForDelete : Boolean = false ) : TPoint
        function PrevWordLogicalPos ( ABoundary : TLazSynWordBoundary = swbWordBegin ) : TPoint
        procedure RecalcCharExtent
        procedure RedoItem ( Item : TSynEditUndoItem )
        procedure CaretChanged ( Sender : TObject )
        procedure SetModified ( Value : boolean ); override;
        procedure SetMouseOptions ( AValue : TSynEditorMouseOptions ); override;
        procedure SetName ( const Value : TComponentName ); override;
        procedure SetOptions ( Value : TSynEditorOptions ); override;
        procedure SetOptions2 ( Value : TSynEditorOptions2 ); override;
        procedure SetSelectedColor ( const AValue : TLazEditHighlighterAttributesModifier ); override;
        procedure SetSelTextExternal ( const Value : string ); override;
        procedure SetSelTextPrimitive ( PasteMode : TSynSelectionMode ; Value : PChar ; AddToUndoList : Boolean = false )
        procedure UndoItem ( Item : TSynEditUndoItem )
        procedure UpdateCursor
        // no method DoOnDropFiles, intercept the WM_DROPFILES instead
        procedure DoOnCommandProcessed ( Command : TSynEditorCommand ; AChar : TUTF8Char ; Data : pointer ); virtual;
        procedure DoOnProcessCommand ( var Command : TSynEditorCommand ; var AChar : TUTF8Char ; Data : pointer ); virtual;
        function DoOnReplaceText ( const ASearch , AReplace : string ; Line , Column : integer ) : TSynReplaceAction; virtual;
        procedure DoOnStatusChange ( Changes : TSynStatusChanges ); virtual;
        property LastMouseCaret : TPoint read FLastMouseLocation . LastMouseCaret write SetLastMouseCaret
        // TODO: deprecate? see MouseMove
        //L505
        function GetSelEnd : integer; override;
        function GetSelStart : integer; override;
        procedure SetSelEnd ( const Value : integer ); override;
        procedure SetSelStart ( const Value : integer ); override;
        property TextView : TSynEditStringsLinked read FTheLinesView
        function PasteFromClipboardEx ( ClipHelper : TSynClipboardStream ; AForceColumnMode : Boolean = False ) : Boolean
        function FindNextUnfoldedLine ( iLine : integer ; Down : boolean ) : Integer
        // Todo: Reduce the argument list of CreateGutter
        function CreateGutter ( AOwner : TSynEditBase ; ASide : TSynGutterSide ; ATextDrawer : TLazEditTextGridPainter ) : TSynGutter; virtual;
        public
        constructor Create ( AOwner : TComponent ); override;
        procedure BeforeDestruction; override;
        destructor Destroy; override;
        procedure AfterLoadFromFile
        procedure ScrollBy ( DeltaX , DeltaY : Integer ); override;
        procedure BeginUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( ACaller : String = '' ) {$ENDIF}; override;
        procedure BeginUpdate ( WithUndoBlock : Boolean = True ); override;
        procedure EndUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( ACaller : String = '' ) {$ENDIF}; override;
        procedure EndUpdate; override;
        public
        property TopView : Integer read GetTopView write SetTopView
        // TopLine converted into Visible(View) lines
        // Caret
        function CaretXPix : Integer; override;
        function CaretYPix : Integer; override;
        procedure EnsureCursorPosVisible
        procedure MoveCaretToVisibleArea
        procedure MoveCaretIgnoreEOL ( const NewCaret : TPoint )
        procedure MoveLogicalCaretIgnoreEOL ( const NewLogCaret : TPoint )

        // Selection
        procedure ClearSelection
        procedure SelectAll
        procedure SelectToBrace
        procedure SelectWord
        procedure SelectLine ( WithLeadSpaces : Boolean = True )
        procedure SelectParagraph

        property BlockBegin : TPoint read GetBlockBegin write SetBlockBegin
        // Set Blockbegin. For none persistent also sets Blockend. Setting Caret may undo this and should be done before setting block
        property BlockEnd : TPoint read GetBlockEnd write SetBlockEnd
        property SelStart : Integer read GetSelStart write SetSelStart
        // 1-based byte pos of first selected char
        deprecated 'Use "BlockBegin" / SynMemo compatibility - very slow / SynEdit operates on x/y'
        property SelEnd : Integer read GetSelEnd write SetSelEnd
        // 1-based byte pos of first char after selction end
        deprecated 'Use "BlockEnd" / SynMemo compatibility - very slow / SynEdit operates on x/y'
        property IsBackwardSel : Boolean read GetIsBackwardSel
        property SelText : string read GetSelText write SetSelTextExternal

        // Text Raw (not undo-able)
        procedure Clear
        procedure Append ( const Value : String )
        function HasText ( AFlags : TSynEditHasTextFlags = [ ] ) : Boolean
        property LineText : string read GetLineText write SetLineText
        // textline at CaretY
        property Text : string read SynGetText write SynSetText
        // No uncommited (trailing/trimmable) spaces

        // Text (unho-able)
        procedure ClearAll
        procedure InsertTextAtCaret ( aText : String ; aCaretMode : TSynCaretAdjustMode = scamEnd )

        // Logical Points
        property TextBetweenPoints [ aStartPoint , aEndPoint : TPoint ] : String read GetTextBetweenPoints write SetTextBetweenPointsSimple
        property TextBetweenPointsEx [ aStartPoint , aEndPoint : TPoint ; CaretMode : TSynCaretAdjustMode ] : String write SetTextBetweenPointsEx
        procedure SetTextBetweenPoints ( aStartPoint , aEndPoint : TPoint ; const AValue : String ; aFlags : TSynEditTextFlags = [ ] ; aCaretMode : TSynCaretAdjustMode = scamIgnore ; aMarksMode : TSynMarksAdjustMode = smaMoveUp ; aSelectionMode : TSynSelectionMode = smNormal )

        function GetLineState ( ALine : Integer ) : TSynLineState; override;
        procedure MarkTextAsSaved

        // BoorMark
        procedure ClearBookMark ( BookMark : Integer )
        function GetBookMark ( BookMark : integer ; var X , Y : integer ) : boolean
        function GetBookMark ( BookMark : integer ; var X , Y , ALeft , ATop : integer ) : boolean
        procedure GotoBookMark ( BookMark : Integer )
        function IsBookmark ( BookMark : integer ) : boolean
        procedure SetBookMark ( BookMark : Integer ; X : Integer ; Y : Integer ; AnLeft : Integer = - 1 ; AnTop : Integer = - 1 )
        property Marks : TSynEditMarkList read fMarkList

        // Undo/Redo
        procedure ClearUndo; override;
        procedure Redo; override;
        // Clipboard
        procedure Undo; override;
        procedure CopyToClipboard
        procedure CutToClipboard
        procedure PasteFromClipboard ( AForceColumnMode : Boolean = False )
        procedure DoCopyToClipboard ( SText : string ; FoldInfo : String = '' )
        property CanPaste : Boolean read GetCanPaste

        procedure DragDrop ( Source : TObject ; X , Y : Integer ); override;
        function ExecuteAction ( ExeAction : TBasicAction ) : boolean; override;
        procedure CommandProcessor ( Command : TSynEditorCommand ; AChar : TUTF8Char ; Data : pointer ; ASkipHooks : THookedCommandFlags = [ ] ); virtual;
        procedure ExecuteCommand ( Command : TSynEditorCommand ; const AChar : TUTF8Char ; Data : pointer ); virtual;
        function GetHighlighterAttriAtRowCol ( XY : TPoint ; out Token : string ; out Attri : TLazEditTextAttribute ) : boolean
        function GetHighlighterAttriAtRowColEx ( XY : TPoint ; out Token : string ; out TokenType , Start : Integer ; out Attri : TLazEditTextAttribute ; ContinueIfPossible : boolean = False ) : boolean
        function GetHighlighterAttriAtRowColEx ( XY : TPoint ; out TokenType : Integer ; ContinueIfPossible : boolean = False ) : boolean
        procedure CaretAtIdentOrString ( XY : TPoint ; out AtIdent , NearString : Boolean )
        procedure GetWordBoundsAtRowCol ( const XY : TPoint ; out StartX , EndX : integer ); override;
        function GetWordAtRowCol ( XY : TPoint ) : string; override;
        // use next word pos instead
        function NextTokenPos : TPoint; virtual; deprecated;
        function NextWordPos : TPoint; virtual;
        function PrevWordPos : TPoint; virtual;
        function IdentChars : TSynIdentChars
        function IsIdentChar ( const c : TUTF8Char ) : boolean

        function IsLinkable ( Y , X1 , X2 : Integer ) : Boolean; override;
        procedure InvalidateGutter; override;
        procedure InvalidateLine ( Line : integer ); override;
        // Currently invalidates full line => that may change
        procedure InvalidateGutterLines ( FirstLine , LastLine : integer ); override;
        // Byte to Char
        procedure InvalidateLines ( FirstLine , LastLine : integer ); override;
        function LogicalToPhysicalPos ( const p : TPoint ) : TPoint; override;
        // Char to Byte
        function LogicalToPhysicalCol ( const Line : String ; Index , LogicalPos : integer ) : integer; override;
        function PhysicalToLogicalPos ( const p : TPoint ) : TPoint; override;
        function PhysicalToLogicalCol ( const Line : string ; Index , PhysicalPos : integer ) : integer; override;
        (* from SynMemo - NOT recommended to use - Extremely slow code
       SynEdit (and SynMemo) is a Line-based Editor and not meant to be accessed as a continuous text
       Warning: This ignores trailing spaces (same as in SynMemo). Result may be incorrect.
       If the caret must be adjusted use      SetTextBetweenPoints()
    *)
        function PhysicalLineLength ( Line : String ; Index : integer ) : integer; override;
        function CharIndexToRowCol ( Index : integer ) : TPoint
        experimental
        deprecated 'SynMemo compatibility - very slow / SynEdit operates on x/y'
        function RowColToCharIndex ( RowCol : TPoint ) : integer
        experimental
        deprecated 'SynMemo compatibility - very slow / SynEdit operates on x/y'
        // End "from SynMemo"

        // Pixel
        function ScreenColumnToXValue ( Col : integer ) : integer
        // map screen column to screen pixel
        function ScreenXYToPixels ( RowCol : TScreenPoint ) : TPoint
        // converts screen position (1,1) based
        function RowColumnToPixels ( RowCol : TScreenPoint ) : TPoint; deprecated 'use ScreenXYToPixels(TextXYToScreenXY(point))';
        function PixelsToRowColumn ( Pixels : TPoint ; aFlags : TSynCoordinateMappingFlags = [ scmLimitToLines ] ) : TPhysPoint
        function PixelsToLogicalPos ( const Pixels : TPoint ) : TLogPoint
        //
        function ScreenRowToRow ( ScreenRow : integer ; LimitToLines : Boolean = True ) : integer; override; deprecated 'use ScreenXYToTextXY';
        (* ScreenXY:
       First visible (scrolled in) screen line is 1
       First column is 1 => column does not take scrolling into account
    *)
        function RowToScreenRow ( PhysicalRow : integer ) : integer; override; deprecated 'use TextXYToScreenXY';
        function ScreenXYToTextXY ( AScreenXY : TPhysScreenPoint ; LimitToLines : Boolean = True ) : TPhysPoint; override;
        function TextXYToScreenXY ( APhysTextXY : TPhysPoint ) : TPhysScreenPoint; override;
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        procedure RegisterCommandHandler ( AHandlerProc : THookedCommandEvent ; AHandlerData : pointer ; AFlags : THookedCommandFlags = [ hcfPreExec , hcfPostExec ] ); override;
        procedure UnregisterCommandHandler ( AHandlerProc : THookedCommandEvent ); override;
        procedure RegisterMouseActionSearchHandler ( AHandlerProc : TSynEditMouseActionSearchProc ); override;
        procedure UnregisterMouseActionSearchHandler ( AHandlerProc : TSynEditMouseActionSearchProc ); override;
        procedure RegisterMouseActionExecHandler ( AHandlerProc : TSynEditMouseActionExecProc ); override;
        procedure UnregisterMouseActionExecHandler ( AHandlerProc : TSynEditMouseActionExecProc ); override;
        procedure RegisterMouseLastCaretHandler ( AHandlerProc : TSynMouseLastCaretEvent ); override;
        procedure UnregisterMouseLastCaretHandler ( AHandlerProc : TSynMouseLastCaretEvent ); override;
        procedure RegisterKeyTranslationHandler ( AHandlerProc : THookedKeyTranslationEvent ); override;
        procedure UnRegisterKeyTranslationHandler ( AHandlerProc : THookedKeyTranslationEvent ); override;
        procedure RegisterUndoRedoItemHandler ( AHandlerProc : TSynUndoRedoItemEvent ); override;
        procedure UnRegisterUndoRedoItemHandler ( AHandlerProc : TSynUndoRedoItemEvent ); override;
        procedure RegisterStatusChangedHandler ( AStatusChangeProc : TStatusChangeEvent ; AChanges : TSynStatusChanges ); override;
        procedure UnRegisterStatusChangedHandler ( AStatusChangeProc : TStatusChangeEvent ); override;
        procedure RegisterBeforeMouseDownHandler ( AHandlerProc : TMouseEvent ); override;
        procedure UnregisterBeforeMouseDownHandler ( AHandlerProc : TMouseEvent ); override;
        procedure RegisterQueryMouseCursorHandler ( AHandlerProc : TSynQueryMouseCursorEvent ); override;
        procedure UnregisterQueryMouseCursorHandler ( AHandlerProc : TSynQueryMouseCursorEvent ); override;
        procedure RegisterBeforeKeyDownHandler ( AHandlerProc : TKeyEvent ); override;
        procedure UnregisterBeforeKeyDownHandler ( AHandlerProc : TKeyEvent ); override;
        procedure RegisterBeforeKeyUpHandler ( AHandlerProc : TKeyEvent ); override;
        procedure UnregisterBeforeKeyUpHandler ( AHandlerProc : TKeyEvent ); override;
        procedure RegisterBeforeKeyPressHandler ( AHandlerProc : TKeyPressEvent ); override;
        procedure UnregisterBeforeKeyPressHandler ( AHandlerProc : TKeyPressEvent ); override;
        procedure RegisterBeforeUtf8KeyPressHandler ( AHandlerProc : TUTF8KeyPressEvent ); override;
        procedure UnregisterBeforeUtf8KeyPressHandler ( AHandlerProc : TUTF8KeyPressEvent ); override;
        procedure RegisterPaintEventHandler ( APaintEventProc : TSynPaintEventProc ; AnEvents : TSynPaintEvents ); override;
        procedure UnRegisterPaintEventHandler ( APaintEventProc : TSynPaintEventProc ); override;
        procedure RegisterScrollEventHandler ( AScrollEventProc : TSynScrollEventProc ; AnEvents : TSynScrollEvents ); override;
        procedure UnRegisterScrollEventHandler ( AScrollEventProc : TSynScrollEventProc ); override;
        function SearchReplace ( const ASearch , AReplace : string ; AOptions : TSynSearchOptions ) : integer
        function SearchReplaceEx ( const ASearch , AReplace : string ; AOptions : TSynSearchOptions ; AStart : TPoint ) : integer

        procedure SetUseIncrementalColor ( const AValue : Boolean )
        procedure SetDefaultKeystrokes; virtual;
        procedure ResetMouseActions
        // set mouse-actions according to current Options / may clear them
        procedure SetOptionFlag ( Flag : TSynEditorOption ; Value : boolean )
        Procedure SetHighlightSearch ( const ASearch : String ; AOptions : TSynSearchOptions )
        function UpdateAction ( TheAction : TBasicAction ) : boolean; override;
        procedure WndProc ( var Msg : TMessage ); override;
        procedure EraseBackground ( DC : HDC ); override;
        procedure GetChildren ( Proc : TGetChildProc ; Root : TComponent ); override;
        function FindGutterFromGutterPartList ( const APartList : TObject ) : TObject; override;
        public
        procedure FindMatchingBracket; override;
        // Returns Physical
        function FindMatchingBracket ( PhysStartBracket : TPoint ; StartIncludeNeighborChars , MoveCaret , SelectBrackets , OnlyVisible : Boolean ) : TPoint; override;
        // Returns Logical
        function FindMatchingBracketLogical ( LogicalStartBracket : TPoint ; StartIncludeNeighborChars , MoveCaret , SelectBrackets , OnlyVisible : Boolean ) : TPoint; override;
        // Returns Logical
        //code fold
        function FindMatchingBracketLogical ( var LogicalStartBracket : TLogTokenPos ; SearchSide : TLazEditBracketSearchDirection ; MoveCaret : Boolean = False ; SelectBrackets : Boolean = False ; OnlyVisible : Boolean = False ) : TLogTokenPos; override;
        procedure CodeFoldAction ( iLine : integer ); deprecated;
        procedure UnfoldAll; deprecated;
        procedure FoldAll ( StartLevel : Integer = 0 ; IgnoreNested : Boolean = False ); deprecated;
        property FoldState : String read GetFoldState write SetFoldState

        procedure AddKey ( Command : TSynEditorCommand ; Key1 : word ; SS1 : TShiftState ; Key2 : word ; SS2 : TShiftState )
        public
        property MaxLeftChar : integer read fMaxLeftChar write SetMaxLeftChar default 1024

        property ScrollOnEditLeftOptions : TSynScrollOnEditOptions read FScrollOnEditLeftOptions write SetScrollOnEditLeftOptions
        property ScrollOnEditRightOptions : TSynScrollOnEditOptions read FScrollOnEditRightOptions write SetScrollOnEditRightOptions

        property UseIncrementalColor : Boolean write SetUseIncrementalColor
        property PaintLock : Integer read fPaintLock

        property UseUTF8 : boolean read FUseUTF8
        deprecated 'always true'
        procedure Invalidate; override;
        property ChangeStamp : int64 read GetChangeStamp
        procedure ShareTextBufferFrom ( AShareEditor : TCustomSynEdit )
        procedure UnShareTextBuffer

        function PluginCount : Integer
        property Plugin [ Index : Integer ] : TLazSynEditPlugin read GetPlugin
        function MarkupCount : Integer
        property Markup [ Index : integer ] : TSynEditMarkup read GetMarkup
        property MarkupByClass [ Index : TSynEditMarkupClass ] : TSynEditMarkup read GetMarkupByClass
        property TrimSpaceType : TSynEditStringTrimmingType read GetTrimSpaceType write SetTrimSpaceType
        public
        // Caret
        procedure SetCaretTypeSize ( AType : TSynCaretType ; AWidth , AHeight , AXOffs , AYOffs : Integer )
        property InsertCaret : TSynEditCaretType read FInsertCaret write SetInsertCaret default ctVerticalLine
        property OverwriteCaret : TSynEditCaretType read FOverwriteCaret write SetOverwriteCaret default ctBlock

        // Selection
        property DefaultSelectionMode : TSynSelectionMode read GetDefSelectionMode write SetDefSelectionMode default smNormal
        property SelectionMode : TSynSelectionMode read GetSelectionMode write SetSelectionMode default smNormal
        property IsStickySelecting : Boolean read GetIsStickySelecting

        // Cursor
        // Colors
        procedure UpdateCursorOverride; override;
        property MarkupManager : TSynEditMarkupManager read fMarkupManager
        property Color default clWhite
        property Cursor : TCursor read FTextCursor write SetTextCursor default crIBeam
        property OffTextCursor : TCursor read FOffTextCursor write SetOffTextCursor default crDefault
        property IncrementColor : TLazEditHighlighterAttributesModifier read GetIncrementColor write SetIncrementColor
        property HighlightAllColor : TLazEditHighlighterAttributesModifier read GetHighlightAllColor write SetHighlightAllColor
        property BracketMatchColor : TLazEditHighlighterAttributesModifier read GetBracketMatchColor write SetBracketMatchColor
        property MouseLinkColor : TLazEditHighlighterAttributesModifier read GetMouseLinkColor write SetMouseLinkColor
        property LineHighlightColor : TLazEditHighlighterAttributesModifier read GetLineHighlightColor write SetLineHighlightColor
        property FoldedCodeColor : TLazEditHighlighterAttributesModifier read GetFoldedCodeColor write SetFoldedCodeColor
        property FoldedCodeLineColor : TLazEditHighlighterAttributesModifier read GetFoldedCodeLineColor write SetFoldedCodeLineColor
        property HiddenCodeLineColor : TLazEditHighlighterAttributesModifier read GetHiddenCodeLineColor write SetHiddenCodeLineColor

        property Beautifier : TSynCustomBeautifier read fBeautifier write SetBeautifier
        property BlockIndent : integer read FBlockIndent write SetBlockIndent default 2
        property BlockTabIndent : integer read FBlockTabIndent write SetBlockTabIndent default 0
        property Highlighter : TLazEditCustomHighlighter read fHighlighter write SetHighlighter
        property Gutter : TSynGutter read FLeftGutter write SetGutter
        property RightGutter : TSynGutter read FRightGutter write SetRightGutter
        property InsertMode : boolean read fInserting write SetInsertMode default true
        property KeyStrokes : TSynEditMainKeyStrokes read FKeyStrokes write SetKeyStrokes stored GetKeyStrokesStored
        property MaxUndo : Integer read GetMaxUndo write SetMaxUndo default 1024
        property MouseActions
        property MouseSelActions
        property MouseTextActions
        property ShareOptions : TSynEditorShareOptions read FShareOptions write SetShareOptions default SYNEDIT_DEFAULT_SHARE_OPTIONS
        experimental
        property VisibleSpecialChars : TSynVisibleSpecialChars read FVisibleSpecialChars write SetVisibleSpecialChars default SYNEDIT_DEFAULT_VISIBLESPECIALCHARS
        property RightEdge : Integer read GetRightEdge write SetRightEdge default 80
        property RightEdgeColor : TColor read GetRightEdgeColor write SetRightEdgeColor default clSilver
        property ScrollBars : TScrollStyle read FScrollBars write SetScrollBars default ssBoth
        property BracketHighlightStyle : TSynEditBracketHighlightStyle read GetBracketHighlightStyle write SetBracketHighlightStyle default sbhsBoth
        property TabWidth : integer read fTabWidth write SetTabWidth default 8
        property WantTabs : boolean read fWantTabs write SetWantTabs default True
        property TabViewClass : TSynEditStringTabExpanderClass write SetTabViewClass

        // Events
        property OnChange : TNotifyEvent read FOnChange write FOnChange
        property OnChangeUpdating : TChangeUpdatingEvent read FOnChangeUpdating write FOnChangeUpdating
        property OnCutCopy : TSynCopyPasteEvent read FOnCutCopy write FOnCutCopy
        property OnPaste : TSynCopyPasteEvent read FOnPaste write FOnPaste
        property OnDropFiles : TSynDropFilesEvent read fOnDropFiles write fOnDropFiles
        //property OnGutterClick: TGutterClickEvent read FOnGutterClick write FOnGutterClick;
        property OnGutterClick : TGutterClickEvent read GetOnGutterClick write SetOnGutterClick
        // TODO: Change to FOnGutterClick in 5.99
        property OnPaint : TPaintEvent read fOnPaint write fOnPaint
        // OnPlaceBookmark only triggers for Bookmarks
        property OnPlaceBookmark : TPlaceMarkEvent read FOnPlaceMark write FOnPlaceMark
        // OnClearBookmark only triggers for Bookmarks
        property OnClearBookmark : TPlaceMarkEvent read FOnClearMark write FOnClearMark
        property OnKeyDown
        property OnKeyPress
        property OnProcessCommand : TProcessCommandEvent read FOnProcessCommand write FOnProcessCommand
        property OnProcessUserCommand : TProcessCommandEvent read FOnProcessUserCommand write FOnProcessUserCommand
        property OnCommandProcessed : TProcessCommandEvent read fOnCommandProcessed write fOnCommandProcessed
        property OnReplaceText : TReplaceTextEvent read fOnReplaceText write fOnReplaceText
        property OnSpecialLineColors : TSpecialLineColorsEvent read FOnSpecialLineColors write SetSpecialLineColors
        deprecated
        property OnSpecialLineMarkup : TSpecialLineMarkupEvent read FOnSpecialLineMarkup write SetSpecialLineMarkup
        deprecated
        property OnSpecialLineMarkupEx : TSpecialLineMarkupExEvent read GetOnSpecialLineMarkupEx write SetOnSpecialLineMarkupEx
        property OnStatusChange : TStatusChangeEvent read fOnStatusChange write fOnStatusChange
        property Font : TSynControlFont read GetFont write SetFont

    TSynEdit = class ( TCustomSynEdit ):
        published
        // inherited properties
        property Align
        property Beautifier
        property BlockIndent
        property BlockTabIndent
        property BorderSpacing
        property Anchors
        property Constraints
        property Color
        property Cursor default crIBeam
        property OffTextCursor default crDefault
        property Enabled
        property Font
        property Height
        property Name
        property ParentColor default false
        property ParentFont default false
        property ParentShowHint
        property PopupMenu
        property ShowHint
        property TabOrder
        property TabStop default True
        property Tag
        property Visible
        property Width
        // inherited events
        property OnClick
        property OnContextPopup
        property OnDblClick
        property OnTripleClick
        property OnQuadClick
        property OnDragDrop
        property OnDragOver
        // ToDo Docking
        property OnEndDock
        property OnEndDrag
        property OnEnter
        property OnExit
        property OnKeyDown
        property OnKeyPress
        property OnKeyUp
        property OnMouseDown
        property OnMouseMove
        property OnMouseUp
        property OnClickLink
        property OnMouseLink
        property OnMouseEnter
        property OnMouseLeave
        property OnMouseWheel
        property OnMouseWheelDown
        property OnMouseWheelUp
        // ToDo Docking
        property OnStartDock
        property OnStartDrag
        property OnUTF8KeyPress
        // TCustomSynEdit properties
        property BookMarkOptions
        property BorderStyle default bsSingle
        property ExtraCharSpacing
        property ExtraLineSpacing
        property Gutter
        property RightGutter
        property HideSelection
        property Highlighter
        property InsertCaret
        property InsertMode
        property KeyStrokes
        property MouseActions
        property MouseTextActions
        property MouseSelActions
        property Lines
        property MaxLeftChar
        property MaxUndo
        property OnResize
        property Options
        property Options2
        property MouseOptions
        property VisibleSpecialChars
        property OverwriteCaret
        property ReadOnly
        property RightEdge
        property RightEdgeColor
        property ScrollBars
        property SelectedColor
        property ScrollOnEditLeftOptions
        property ScrollOnEditRightOptions
        property IncrementColor
        property HighlightAllColor
        property BracketHighlightStyle
        property BracketMatchColor
        property FoldedCodeColor
        property MouseLinkColor
        property LineHighlightColor
        property DefaultSelectionMode
        property SelectionMode
        property TabWidth
        property WantTabs
        // TCustomSynEdit events
        property OnChange
        property OnChangeUpdating
        property OnCutCopy
        property OnPaste
        property OnClearBookmark
        // djlp 2000-08-29
        property OnCommandProcessed
        property OnDropFiles
        property OnGutterClick
        property OnPaint
        property OnPlaceBookmark
        property OnProcessCommand
        property OnProcessUserCommand
        property OnReplaceText
        property OnShowHint
        property OnSpecialLineColors
        deprecated
        property OnSpecialLineMarkup
        property OnStatusChange

procedure Register

implementation

var
    LOG_SynMouseEvents : PLazLoggerLogGroup

const
    GutterTextDist = 2
    //Pixel

function DbgS ( const s : TSynEdit . TSynDecPaintLockState ) : string; overload:
    WriteStr ( Result , s )
function DbgS ( const s : TSynEdit . TSynDecPaintLockStates ) : string; overload:
    var
        x : TSynEdit . TSynDecPaintLockState
    Result := ''
    for x in s do:
        Result := Result + ',' + DbgS ( x )
    if Result <> '' then:
        Result [ 1 ] := '['
        Result := Result + ']'

type

    TSynTextViewsManagerInternal = class ( TSynTextViewsManager ):
        public
        property TextBuffer

    { TSynEditMarkListInternal }

    TSynEditMarkListInternal = class ( TSynEditMarkList ):
        private
        function GetLinesView : TSynEditStringsLinked
        procedure SetLinesView ( const AValue : TSynEditStringsLinked )
        protected
        procedure AddOwnerEdit ( AEdit : TSynEditBase )
        procedure RemoveOwnerEdit ( AEdit : TSynEditBase )
        property LinesView : TSynEditStringsLinked read GetLinesView write SetLinesView

    TSynStatusChangedHandlerList = Class ( TSynFilteredMethodList ):
        public
        procedure Add ( AHandler : TStatusChangeEvent ; Changes : TSynStatusChanges )
        procedure Remove ( AHandler : TStatusChangeEvent )
        procedure CallStatusChangedHandlers ( Sender : TObject ; Changes : TSynStatusChanges )

    { TSynPaintEventHandlerList }

    TSynPaintEventHandlerList = Class ( TSynFilteredMethodList ):
        public
        procedure Add ( AHandler : TSynPaintEventProc ; Changes : TSynPaintEvents )
        procedure Remove ( AHandler : TSynPaintEventProc )
        procedure CallPaintEventHandlers ( Sender : TObject ; AnEvent : TSynPaintEvent ; const rcClip : TRect )

    { TSynScrollEventHandlerList}

    TSynScrollEventHandlerList = Class ( TSynFilteredMethodList ):
        public
        procedure Add ( AHandler : TSynScrollEventProc ; Changes : TSynScrollEvents )
        procedure Remove ( AHandler : TSynScrollEventProc )
        procedure CallScrollEventHandlers ( Sender : TObject ; AnEvent : TSynScrollEvent ; dx , dy : Integer ; const rcScroll , rcClip : TRect )

    { TSynQueryMouseCursorList }

    TSynQueryMouseCursorList = Class ( TSynMethodList ):
        public
        procedure Add ( AHandler : TSynQueryMouseCursorEvent )
        procedure Remove ( AHandler : TSynQueryMouseCursorEvent )
        procedure CallScrollEventHandlers ( Sender : TObject ; const AMouseLocation : TSynMouseLocationInfo ; var AnCursor : TCursor )

    { TSynEditUndoCaret }

    TSynEditUndoCaret = class ( TSynEditUndoItem ):
        private
        FCaretPos : TPoint
        protected
        function IsEqualContent ( AnItem : TSynEditUndoItem ) : Boolean; override;
        function DebugString : String; override;
        public
        constructor Create ( CaretPos : TPoint )
        function IsCaretInfo : Boolean; override;
        function PerformUndo ( Caller : TObject ) : Boolean; override;

    { TSynEditUndoSelCaret }

    TSynEditUndoSelCaret = class ( TSynEditUndoItem ):
        private
        FCaretPos , FBeginPos , FEndPos : TPoint
        FBlockMode : TSynSelectionMode
        FForceSingleLineSelected : Boolean
        protected
        function IsEqualContent ( AnItem : TSynEditUndoItem ) : Boolean; override;
        function DebugString : String; override;
        public
        function IsCaretInfo : Boolean; override;
        constructor Create ( CaretPos , BeginPos , EndPos : TPoint ; BlockMode : TSynSelectionMode ; AForceSingleLineSelected : Boolean )
        function PerformUndo ( Caller : TObject ) : Boolean; override;

    { TSynEditUndoIndent }

    TSynEditUndoIndent = class ( TSynEditUndoItem ):
        public
        FPosY1 , FPosY2 , FCnt , FTabCnt : Integer
        public
        constructor Create ( APosY , EPosY , ACnt , ATabCnt : Integer )
        function PerformUndo ( Caller : TObject ) : Boolean; override;

    { TSynEditUndoUnIndent }

    TSynEditUndoUnIndent = class ( TSynEditUndoItem ):
        public
        FPosY1 , FPosY2 : Integer
        FText : String
        public
        constructor Create ( APosY , EPosY : Integer ; AText : String )
        function PerformUndo ( Caller : TObject ) : Boolean; override;

    { TSynEditMouseGlobalActions }

    TSynEditMouseGlobalActions = class ( TSynEditMouseInternalActions ):
        protected
        procedure InitForOptions ( AnOptions : TSynEditorMouseOptions ); override;

    { TSynEditMouseTextActions }

    TSynEditMouseTextActions = class ( TSynEditMouseInternalActions ):
        protected
        procedure InitForOptions ( AnOptions : TSynEditorMouseOptions ); override;

    { TSynEditMouseSelActions }

    TSynEditMouseSelActions = class ( TSynEditMouseInternalActions ):
        protected
        procedure InitForOptions ( AnOptions : TSynEditorMouseOptions ); override;

    { THookedCommandHandlerEntry }

    THookedCommandHandlerEntry = class ( TObject ):
        private
        FEvent : THookedCommandEvent
        FData : pointer
        FFlags : THookedCommandFlags
        function Equals ( AEvent : THookedCommandEvent ) : boolean; reintroduce;
        public
        constructor Create ( AEvent : THookedCommandEvent ; AData : pointer ; AFlags : THookedCommandFlags )

    { TSynEditUndoCaret }

function TSynEditUndoCaret . IsEqualContent ( AnItem : TSynEditUndoItem ) : Boolean:
    Result := ( FCaretPos . x = TSynEditUndoCaret ( AnItem ) . FCaretPos . x ) and ( FCaretPos . y = TSynEditUndoCaret ( AnItem ) . FCaretPos . y )

function TSynEditUndoCaret . DebugString : String:
    Result := 'CaretPos=' + dbgs ( FCaretPos )

constructor TSynEditUndoCaret . Create ( CaretPos : TPoint ):
    FCaretPos := CaretPos
    {$IFDEF SynUndoDebugItems}
    debugln ( [ '--- Undo Insert ' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' - ' , DebugString ] )
    {$ENDIF}

function TSynEditUndoCaret . IsCaretInfo : Boolean:
    Result := True

function TSynEditUndoCaret . PerformUndo ( Caller : TObject ) : Boolean:
    Result := Caller is TCustomSynEdit
    if Result then:
        {$IFDEF SynUndoDebugItems}
        debugln ( [ '--- Undo Perform ' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' - ' , DebugString ] )
        {$ENDIF}
    with TCustomSynEdit ( Caller ) do:
        FCaret . LineCharPos := FCaretPos
        FTheLinesView . CurUndoList . AddChange ( TSynEditUndoCaret . Create ( FCaretPos ) )

{ TSynEditUndoSelCaret }

constructor TSynEditUndoSelCaret . Create ( CaretPos , BeginPos , EndPos : TPoint ; BlockMode : TSynSelectionMode ; AForceSingleLineSelected : Boolean ):
    FCaretPos := CaretPos
    FBeginPos := BeginPos
    FEndPos := EndPos
    FBlockMode := BlockMode
    FForceSingleLineSelected := AForceSingleLineSelected
    {$IFDEF SynUndoDebugItems}
    debugln ( [ '--- Undo Insert ' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' - ' , DebugString ] )
    {$ENDIF}

function TSynEditUndoSelCaret . IsEqualContent ( AnItem : TSynEditUndoItem ) : Boolean:
    Result := ( FCaretPos . x = TSynEditUndoSelCaret ( AnItem ) . FCaretPos . x ) and ( FCaretPos . y = TSynEditUndoSelCaret ( AnItem ) . FCaretPos . y ) and ( FBeginPos . x = TSynEditUndoSelCaret ( AnItem ) . FBeginPos . x ) and ( FBeginPos . y = TSynEditUndoSelCaret ( AnItem ) . FBeginPos . y ) and ( FEndPos . x = TSynEditUndoSelCaret ( AnItem ) . FEndPos . x ) and ( FEndPos . y = TSynEditUndoSelCaret ( AnItem ) . FEndPos . y ) and ( FBlockMode = TSynEditUndoSelCaret ( AnItem ) . FBlockMode ) and ( FForceSingleLineSelected = TSynEditUndoSelCaret ( AnItem ) . FForceSingleLineSelected )

function TSynEditUndoSelCaret . DebugString : String:
    Result := 'CaretPos=' + dbgs ( FCaretPos ) + ' Begin=' + dbgs ( FBeginPos ) + ' End=' + dbgs ( FEndPos ) + ' Mode=' + dbgs ( ord ( FBlockMode ) )

function TSynEditUndoSelCaret . IsCaretInfo : Boolean:
    Result := True

function TSynEditUndoSelCaret . PerformUndo ( Caller : TObject ) : Boolean:
    Result := Caller is TCustomSynEdit
    if Result then:
        {$IFDEF SynUndoDebugItems}
        debugln ( [ '--- Undo Perform ' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' - ' , DebugString ] )
        {$ENDIF}
    with TCustomSynEdit ( Caller ) do:
        SetCaretAndSelection ( FCaretPos , FBeginPos , FEndPos , FBlockMode , True , FForceSingleLineSelected )
        FTheLinesView . CurUndoList . AddChange ( TSynEditUndoSelCaret . Create ( FCaretPos , FBeginPos , FEndPos , FBlockMode , FForceSingleLineSelected ) )

{ TSynEditUndoIndent }

constructor TSynEditUndoIndent . Create ( APosY , EPosY , ACnt , ATabCnt : Integer ):
    FPosY1 := APosY
    FPosY2 := EPosY
    FCnt := ACnt
    FTabCnt := ATabCnt

function TSynEditUndoIndent . PerformUndo ( Caller : TObject ) : Boolean:
    Result := False

{ TSynEditUndoUnIndent }

constructor TSynEditUndoUnIndent . Create ( APosY , EPosY : Integer ; AText : String ):
    FPosY1 := APosY
    FPosY2 := EPosY
    FText := AText

function TSynEditUndoUnIndent . PerformUndo ( Caller : TObject ) : Boolean:
    Result := False

function RoundOff ( X : Extended ) : Longint:
    if ( x >= 0 ) then:
        Result := TruncToInt ( x + 0.5 )
    else:
        Result := TruncToInt ( x - 0.5 )

{ TSynEditMouseGlobalActions }

procedure TSynEditMouseGlobalActions . InitForOptions ( AnOptions : TSynEditorMouseOptions ):
    BeginUpdate
    try:
        // Normal wheel: scroll dependent on visible scroll-bars
        AddCommand ( emcWheelScrollDown , False , mbXWheelDown , ccAny , cdDown , [ ] , [ ] )
        AddCommand ( emcWheelScrollUp , False , mbXWheelUp , ccAny , cdDown , [ ] , [ ] )

        AddCommand ( emcWheelHorizScrollDown , False , mbXWheelLeft , ccAny , cdDown , [ ] , [ ] )
        AddCommand ( emcWheelHorizScrollUp , False , mbXWheelRight , ccAny , cdDown , [ ] , [ ] )

        if emCtrlWheelZoom in AnOptions then:
            AddCommand ( emcWheelZoomOut , False , mbXWheelDown , ccAny , cdDown , [ ssCtrl ] , [ ssCtrl ] )
            AddCommand ( emcWheelZoomIn , False , mbXWheelUp , ccAny , cdDown , [ ssCtrl ] , [ ssCtrl ] )
    finally:
        EndUpdate

{ TSynEditMouseTextActions }

procedure TSynEditMouseTextActions . InitForOptions ( AnOptions : TSynEditorMouseOptions ):
    var
        rmc : Boolean
    BeginUpdate
    try:
        Clear
        rmc := ( emRightMouseMovesCursor in AnOptions )
        //// eoRightMouseMovesCursor
        //if (eoRightMouseMovesCursor in ChangedOptions) then begin
        //  for i := FMouseActions.Count-1 downto 0 do
        //    if FMouseActions[i].Button = mbXRight then
        //      FMouseActions[i].MoveCaret := (eoRightMouseMovesCursor in fOptions);
        //end;

        AddCommand ( emcStartSelections , True , mbXLeft , ccSingle , cdDown , [ ] , [ ssShift , ssAlt ] , emcoSelectionStart )
        AddCommand ( emcStartSelections , True , mbXLeft , ccSingle , cdDown , [ ssShift ] , [ ssShift , ssAlt ] , emcoSelectionContinue )
        if ( emAltSetsColumnMode in AnOptions ) then:
            AddCommand ( emcStartColumnSelections , True , mbXLeft , ccSingle , cdDown , [ ssAlt ] , [ ssShift , ssAlt ] , emcoSelectionStart )
            AddCommand ( emcStartColumnSelections , True , mbXLeft , ccSingle , cdDown , [ ssShift , ssAlt ] , [ ssShift , ssAlt ] , emcoSelectionContinue )
        if ( emShowCtrlMouseLinks in AnOptions ) then:
            AddCommand ( emcMouseLink , False , mbXLeft , ccSingle , cdUp , [ SYNEDIT_LINK_MODIFIER ] , [ ssShift , ssAlt , ssCtrl ] + [ SYNEDIT_LINK_MODIFIER ] )

        if ( emDoubleClickSelectsLine in AnOptions ) then:
            AddCommand ( emcSelectLine , True , mbXLeft , ccDouble , cdDown , [ ] , [ ] )
            AddCommand ( emcSelectPara , True , mbXLeft , ccTriple , cdDown , [ ] , [ ] )
        else:
            AddCommand ( emcSelectWord , True , mbXLeft , ccDouble , cdDown , [ ] , [ ] )
            AddCommand ( emcSelectLine , True , mbXLeft , ccTriple , cdDown , [ ] , [ ] )
        AddCommand ( emcSelectPara , True , mbXLeft , ccQuad , cdDown , [ ] , [ ] )

        AddCommand ( emcContextMenu , rmc , mbXRight , ccSingle , cdUp , [ ] , [ ] , emcoSelectionCaretMoveNever )

        AddCommand ( emcPasteSelection , True , mbXMiddle , ccSingle , cdDown , [ ] , [ ] )
    finally:
        EndUpdate

{ TSynEditMouseSelActions }

procedure TSynEditMouseSelActions . InitForOptions ( AnOptions : TSynEditorMouseOptions ):
    BeginUpdate
    try:
        Clear
        //rmc := (eoRightMouseMovesCursor in AnOptions);

        if ( emDragDropEditing in AnOptions ) then:
            AddCommand ( emcStartDragMove , False , mbXLeft , ccSingle , cdDown , [ ] , [ ssShift ] )
    finally:
        EndUpdate

{ THookedCommandHandlerEntry }

constructor THookedCommandHandlerEntry . Create ( AEvent : THookedCommandEvent ; AData : pointer ; AFlags : THookedCommandFlags ):
    inherited Create
    fEvent := AEvent
    fData := AData
    FFlags := AFlags

function THookedCommandHandlerEntry . Equals ( AEvent : THookedCommandEvent ) : boolean:
    with TMethod ( fEvent ) do:
        Result := ( Code = TMethod ( AEvent ) . Code ) and ( Data = TMethod ( AEvent ) . Data )

function dbgs ( aStateFlag : TSynStateFlag ) : string; overload:
    Result := ''
    WriteStr ( Result , aStateFlag )
function dbgs ( aStateFlags : TSynStateFlags ) : string; overload:
    var
        i : TSynStateFlag
    Result := ''
    for i := low ( TSynStateFlags ) to high ( TSynStateFlags ) do:
        if i in aStateFlags then:
            if Result <> '' then:
                Result := Result + ','
            Result := Result + dbgs ( i )
    if Result <> '' then:
        Result := '[' + Result + ']'

procedure InitSynDefaultFont:
    procedure CheckFont ( f : String ):
        if SynDefaultFontName <> '' then:
            exit
        if Screen . Fonts . IndexOf ( f ) >= 0 then:
            SynDefaultFontName := f
    if SynDefaultFontName <> '' then:
        exit
    {$IFDEF WINDOWS}
    CheckFont ( 'Consolas' )
    CheckFont ( 'Cascadia Mono' )
    CheckFont ( 'Courier New' )
    CheckFont ( 'DejaVu Sans Mono' )
    CheckFont ( 'Lucida Console' )
    {$ENDIF}
    {$IFDEF LCLcarbon}
    // Note: carbon is case sensitive
    CheckFont ( 'SF Mono' )
    CheckFont ( 'Menlo' )
    CheckFont ( 'Monaco' )
    // Note: carbon is case sensitive
    CheckFont ( 'DejaVu Sans Mono' )
    {$ENDIF}
    {$IFDEF LCLcocoa}
    // Note: carbon is case sensitive
    CheckFont ( 'SF Mono' )
    CheckFont ( 'Menlo' )
    CheckFont ( 'Monaco' )
    CheckFont ( 'Andale Mono' )
    CheckFont ( 'DejaVu Sans Mono' )
    {$ENDIF}

    // Fallback for all other OS, or not resolved above
    CheckFont ( 'Monospace' )
    CheckFont ( 'DejaVu Sans Mono' )
    CheckFont ( 'Courier New' )

{ TSynScrollOnEditOptions }

procedure TSynScrollOnEditOptions . SetKeepBorderDistance ( AValue : integer ):
    if FKeepBorderDistance = AValue then:
        Exit
    AValue := MinMax ( AValue , 0 , 1000 )
    FKeepBorderDistance := AValue

procedure TSynScrollOnEditOptions . SetKeepBorderDistancePercent ( AValue : integer ):
    if FKeepBorderDistancePercent = AValue then:
        Exit
    AValue := MinMax ( AValue , 0 , 100 )
    FKeepBorderDistancePercent := AValue

procedure TSynScrollOnEditOptions . SetScrollExtraColumns ( AValue : integer ):
    if FScrollExtraColumns = AValue then:
        Exit
    AValue := MinMax ( AValue , 0 , 1000 )
    FScrollExtraColumns := AValue

procedure TSynScrollOnEditOptions . SetScrollExtraMax ( AValue : integer ):
    if FScrollExtraMax = AValue then:
        Exit
    AValue := MinMax ( AValue , 0 , 1000 )
    FScrollExtraMax := AValue

procedure TSynScrollOnEditOptions . SetScrollExtraPercent ( AValue : integer ):
    if FScrollExtraPercent = AValue then:
        Exit
    AValue := MinMax ( AValue , 0 , 100 )
    FScrollExtraPercent := AValue

procedure TSynScrollOnEditOptions . Assign ( Source : TPersistent ):
    if not ( Source is TSynScrollOnEditOptions ) then:
        exit
    FKeepBorderDistance := TSynScrollOnEditOptions ( Source ) . FKeepBorderDistance
    FKeepBorderDistancePercent := TSynScrollOnEditOptions ( Source ) . FKeepBorderDistancePercent
    FScrollExtraColumns := TSynScrollOnEditOptions ( Source ) . FScrollExtraColumns
    FScrollExtraMax := TSynScrollOnEditOptions ( Source ) . FScrollExtraMax
    FScrollExtraPercent := TSynScrollOnEditOptions ( Source ) . FScrollExtraPercent
    if Assigned ( FOnChange ) then:
        FOnChange ( Self )

constructor TSynScrollOnEditOptions . Create:
    inherited Create
    SetDefaults

procedure TSynScrollOnEditOptions . SetDefaults:
    //

{ TSynScrollOnEditLeftOptions }

procedure TSynScrollOnEditLeftOptions . SetDefaults:
    inherited SetDefaults
    FKeepBorderDistance := CKeepBorderDistance
    FKeepBorderDistancePercent := CKeepBorderDistancePercent
    FScrollExtraColumns := CScrollExtraColumns
    FScrollExtraMax := CScrollExtraMax
    FScrollExtraPercent := CScrollExtraPercent

{ TSynScrollOnEditRightOptions }

procedure TSynScrollOnEditRightOptions . SetDefaults:
    FKeepBorderDistance := CKeepBorderDistance
    FKeepBorderDistancePercent := CKeepBorderDistancePercent
    FScrollExtraColumns := CScrollExtraColumns
    FScrollExtraMax := CScrollExtraMax
    FScrollExtraPercent := CScrollExtraPercent

{ TSynControlFont }

function TSynControlFont . IsSynFontNameStored : Boolean:
    Result := LowerCase ( Name ) <> LowerCase ( SynFontNameForDefault )

{ TCustomSynEdit }

procedure TCustomSynEdit . AquirePrimarySelection:
    var
        FormatList : Array [ 0 .. 1 ] of TClipboardFormat
    if ( not SelAvail ) or ( PrimarySelection . OnRequest = @ PrimarySelectionRequest ) then:
        exit
    FormatList [ 0 ] := CF_TEXT
    FormatList [ 1 ] := TSynClipboardStream . ClipboardFormatId
    try:
        PrimarySelection . SetSupportedFormats ( 2 , @ FormatList [ 0 ] )
        PrimarySelection . OnRequest := @ PrimarySelectionRequest
    except:

function TCustomSynEdit . GetChangeStamp : int64:
    Result := TSynEditStringList ( FLines ) . TextChangeStamp

function TCustomSynEdit . GetCharsInWindow : Integer:
    if not Assigned ( FTextArea ) then:
        Result := - 1
    else:
        Result := FTextArea . CharsInWindow

function TCustomSynEdit . GetCharWidth : integer:
    if not Assigned ( FTextArea ) then:
        Result := - 1
    else:
        Result := FTextArea . CharWidth

function TCustomSynEdit . GetDefSelectionMode : TSynSelectionMode:
    Result := FBlockSelection . SelectionMode

function TCustomSynEdit . GetFoldedCodeLineColor : TLazEditHighlighterAttributesModifier:
    Result := FFoldedLinesView . MarkupInfoFoldedCodeLine

function TCustomSynEdit . GetFoldState : String:
    if ( FPendingFoldState <> '' ) then:
        Result := FPendingFoldState
    else:
        Result := FFoldedLinesView . GetFoldDescription ( 0 , 0 , - 1 , - 1 , True )

function TCustomSynEdit . GetHiddenCodeLineColor : TLazEditHighlighterAttributesModifier:
    Result := FFoldedLinesView . MarkupInfoHiddenCodeLine

function TCustomSynEdit . GetLeftChar : Integer:
    if not Assigned ( FTextArea ) then:
        Result := - 1
    else:
        Result := FTextArea . LeftChar

function TCustomSynEdit . GetLineHeight : integer:
    if not Assigned ( FTextArea ) then:
        Result := - 1
    else:
        Result := FTextArea . LineHeight

function TCustomSynEdit . GetLinesInWindow : Integer:
    if not Assigned ( FTextArea ) then:
        Result := - 1
    else:
        Result := FTextArea . LinesInWindow

function TCustomSynEdit . GetModified : Boolean:
    Result := TSynEditStringList ( FLines ) . Modified

function TCustomSynEdit . GetMouseActions : TSynEditMouseActions:
    Result := FMouseActions . UserActions

function TCustomSynEdit . GetMouseSelActions : TSynEditMouseActions:
    Result := FMouseSelActions . UserActions

function TCustomSynEdit . GetMouseTextActions : TSynEditMouseActions:
    Result := FMouseTextActions . UserActions

function TCustomSynEdit . GetPaintLockOwner : TSynEditBase:
    Result := TSynEditStringList ( FLines ) . PaintLockOwner

function TCustomSynEdit . GetPlugin ( Index : Integer ) : TLazSynEditPlugin:
    Result := TLazSynEditPlugin ( fPlugins [ Index ] )

function TCustomSynEdit . GetRightEdge : Integer:
    if not Assigned ( FTextArea ) then:
        Result := - 1
    else:
        Result := FTextArea . RightEdgeColumn

function TCustomSynEdit . GetRightEdgeColor : TColor:
    if not Assigned ( FTextArea ) then:
        Result := clNone
    else:
        Result := FTextArea . RightEdgeColor

function TCustomSynEdit . GetTextBetweenPoints ( aStartPoint , aEndPoint : TPoint ) : String:
    FInternalBlockSelection . SelectionMode := smNormal
    FInternalBlockSelection . StartLineBytePos := aStartPoint
    FInternalBlockSelection . EndLineBytePos := aEndPoint
    Result := FInternalBlockSelection . SelText

function TCustomSynEdit . GetTopLine : Integer:
    if not Assigned ( FTextArea ) then:
        exit ( - 1 )

    if FCachedTopLine > 0 then:
        exit ( FCachedTopLine )
    Result := FTheLinesView . ViewToTextIndex ( ToIdx ( FTextArea . TopViewedLine ) ) + 1
    FCachedTopLine := Result

function TCustomSynEdit . GetBottomLine : Integer:
    if not Assigned ( FTextArea ) then:
        exit ( - 1 )

    if FCachedBottomLine > 0 then:
        exit ( FCachedBottomLine )

    Result := ToPos ( FTheLinesView . ViewToTextIndex ( ToIdx ( TopView + LinesInWindow - 1 ) ) )
    if ( Result >= Lines . Count ) then:
        Result := Lines . Count

    FCachedBottomLine := Result

function TCustomSynEdit . GetPartialBottomLine : Integer:
    if not Assigned ( FTextArea ) then:
        exit ( - 1 )

    if not FTextArea . HasPartiallyVisibleLastLine then:
        exit ( GetBottomLine )

    if FCachedPartialBottomLine > 0 then:
        exit ( FCachedPartialBottomLine )

    Result := ToPos ( FTheLinesView . ViewToTextIndex ( ToIdx ( TopView + LinesInWindow ) ) )
    if ( Result >= Lines . Count ) then:
        Result := Lines . Count

    FCachedPartialBottomLine := Result

procedure TCustomSynEdit . SetBlockTabIndent ( AValue : integer ):
    if FBlockTabIndent = AValue then:
        Exit
    FBlockTabIndent := AValue

procedure TCustomSynEdit . SetBracketMatchColor ( AValue : TLazEditHighlighterAttributesModifier ):
    fMarkupBracket . MarkupInfo . Assign ( AValue )

procedure TCustomSynEdit . SetTextCursor ( AValue : TCursor ):
    if FTextCursor = AValue then:
        exit
    FTextCursor := AValue
    UpdateCursor

procedure TCustomSynEdit . SetOffTextCursor ( AValue : TCursor ):
    if FOffTextCursor = AValue then:
        Exit
    FOffTextCursor := AValue
    UpdateCursor

procedure TCustomSynEdit . SetDefSelectionMode ( const AValue : TSynSelectionMode ):
    FBlockSelection . SelectionMode := AValue
    // Includes active

procedure TCustomSynEdit . SetFoldedCodeColor ( AValue : TLazEditHighlighterAttributesModifier ):
    FFoldedLinesView . MarkupInfoFoldedCode . Assign ( AValue )

procedure TCustomSynEdit . SetFoldedCodeLineColor ( AValue : TLazEditHighlighterAttributesModifier ):
    FFoldedLinesView . MarkupInfoFoldedCodeLine . Assign ( AValue )

procedure TCustomSynEdit . SurrenderPrimarySelection:
    if PrimarySelection . OnRequest = @ PrimarySelectionRequest then:
        PrimarySelection . OnRequest := nil

function TCustomSynEdit . PixelsToRowColumn ( Pixels : TPoint ; aFlags : TSynCoordinateMappingFlags = [ scmLimitToLines ] ) : TPhysPoint:
    // converts the client area coordinate
    // to Caret position (physical position, (1,1) based)
    // To get the text/logical position use PixelsToLogicalPos
    Result := YToPos ( FTextArea . PixelsToRowColumn ( Pixels , aFlags ) )
    Result := ScreenXYToTextXY ( Result , scmLimitToLines in aFlags )

function TCustomSynEdit . PixelsToLogicalPos ( const Pixels : TPoint ) : TLogPoint:
    Result := PhysicalToLogicalPos ( PixelsToRowColumn ( Pixels ) )

function TCustomSynEdit . ScreenRowToRow ( ScreenRow : integer ; LimitToLines : Boolean = True ) : integer:
    // ScreenRow is 0-base
    // result is 1-based
    Result := ToPos ( FTheLinesView . ViewToTextIndex ( ToIdx ( TopView + ScreenRow ) ) )
    if LimitToLines and ( Result >= Lines . Count ) then:
        Result := Lines . Count
    //  DebugLn(['=== ScreenRow TO Row   In:',ScreenRow,'  out:',Result, ' topline=',TopLine, '  view topline=',FFoldedLinesView.TopLine]);

function TCustomSynEdit . RowToScreenRow ( PhysicalRow : integer ) : integer:
    // returns -1 for lines above visible screen (<TopLine)
    // 0 for the first line
    // 0 to LinesInWindow for visible lines (incl last partial visible line)
    // and returns LinesInWindow+1 for lines below visible screen
    Result := ToPos ( FTheLinesView . TextToViewIndex ( ToIdx ( PhysicalRow ) ) ) - TopView
    if Result < - 1 then:
        Result := - 1
    if Result > LinesInWindow + 1 then:
        Result := LinesInWindow + 1
    //  DebugLn(['=== Row TO ScreenRow   In:',PhysicalRow,'  out:',Result]);

function TCustomSynEdit . ScreenXYToTextXY ( AScreenXY : TPhysScreenPoint ; LimitToLines : Boolean ) : TPhysPoint:
    AScreenXY . y := AScreenXY . y + ToIdx ( TopView )
    Result := FTheLinesView . ViewXYToTextXY ( AScreenXY )
    if LimitToLines and ( Result . y > Lines . Count ) then:
        Result . y := Lines . Count

function TCustomSynEdit . TextXYToScreenXY ( APhysTextXY : TPhysPoint ) : TPhysScreenPoint:
    Result := FTheLinesView . TextXYToViewXY ( APhysTextXY )
    Result . y := Result . y - ToIdx ( TopView )

function TCustomSynEdit . ScreenXYToPixels ( RowCol : TScreenPoint ) : TPoint:
    // converts screen position (1,1) based
    // to client area coordinate (0,0 based on canvas)
    Result := FTextArea . RowColumnToPixels ( YToIdx ( RowCol ) )

function TCustomSynEdit . RowColumnToPixels ( RowCol : TScreenPoint ) : TPoint:
    Result := ScreenXYToPixels ( TextXYToScreenXY ( RowCol ) )

procedure TCustomSynEdit . ComputeCaret ( X , Y : Integer ):
    // set caret to pixel position
    FCaret . LineCharPos := PixelsToRowColumn ( Point ( X , Y ) )

procedure TCustomSynEdit . DoCopyToClipboard ( SText : string ; FoldInfo : String = '' ):
    var
        ClipHelper : TSynClipboardStream
        PasteAction : TSynCopyPasteAction
        PMode : TSynSelectionMode
    PasteAction := scaContinue
    if length ( FoldInfo ) = 0 then:
        PasteAction := scaPlainText
    PMode := SelectionMode
    if assigned ( FOnCutCopy ) then:
        FOnCutCopy ( self , SText , PMode , FBlockSelection . FirstLineBytePos , PasteAction )
        if PasteAction = scaAbort then:
            exit

    if SText = '' then:
        exit
    Clipboard . Clear
    ClipHelper := TSynClipboardStream . Create
    try:
        ClipHelper . Text := SText
        ClipHelper . SelectionMode := PMode
        // TODO if scaPlainText and smNormal, then avoid SynEdits own clipboard format

        if PasteAction = scaContinue then:
            // Fold
            if length ( FoldInfo ) > 0 then:
                ClipHelper . AddTag ( synClipTagFold , @ FoldInfo [ 1 ] , length ( FoldInfo ) )

        if not ClipHelper . WriteToClipboard ( Clipboard ) then:
            {$IFDEF SynClipboardExceptions}
            raise ESynEditError . Create ( 'Clipboard copy operation failed' )
            {$ENDIF}
    finally:
        ClipHelper . Free

procedure TCustomSynEdit . CopyToClipboard:
    var
        FInfo : String
    if SelAvail then:
        FInfo := ''
        if eoFoldedCopyPaste in fOptions2 then:
            FInfo := FFoldedLinesView . GetFoldDescription ( FBlockSelection . FirstLineBytePos . Y - 1 , FBlockSelection . FirstLineBytePos . X , FBlockSelection . LastLineBytePos . Y - 1 , FBlockSelection . LastLineBytePos . X )
        DoCopyToClipboard ( SelText , FInfo )

procedure TCustomSynEdit . CutToClipboard:
    var
        FInfo : String
    if SelAvail then:
        FInfo := ''
        if eoFoldedCopyPaste in fOptions2 then:
            FInfo := FFoldedLinesView . GetFoldDescription ( FBlockSelection . FirstLineBytePos . Y - 1 , FBlockSelection . FirstLineBytePos . X , FBlockSelection . LastLineBytePos . Y - 1 , FBlockSelection . LastLineBytePos . X )
        DoCopyToClipboard ( SelText , FInfo )
        SetSelTextExternal ( '' )

procedure TCustomSynEdit . DoTopViewChanged ( Sender : TObject ):
    FTheLinesView := TSynEditStringsLinked ( Sender )

    if FPaintArea = nil then:
        exit
    // In SynEdit.Create

    FPaintArea . DisplayView := FTheLinesView . DisplayView
    FCaret . Lines := FTheLinesView
    FInternalCaret . Lines := FTheLinesView
    FBlockSelection . Lines := FTheLinesView
    FInternalBlockSelection . Lines := FTheLinesView
    FMarkupManager . Lines := FTheLinesView
    FTextArea . TheLinesView := FTheLinesView
    if FMarkList <> nil then:
        // skip, if in ChangeTextBuffer / senrTextBufferChanged hasn't been sent yet
        SizeOrFontChanged ( True )

function TCustomSynEdit . GetFont : TSynControlFont:
    Result := TSynControlFont ( inherited Font )

function TCustomSynEdit . GetIsStickySelecting : Boolean:
    Result := FBlockSelection . StickyAutoExtend

function TCustomSynEdit . GetKeyStrokesStored : Boolean:
    if LCL_SaveBackwardCompatibleLfm then:
        exit ( True )
    Result := FKeyStrokes . IsModified or FKeyStrokes . ForceSaveToLfm

function TCustomSynEdit . GetOnSpecialLineMarkupEx : TSpecialLineMarkupExEvent:
    Result := fMarkupSpecialLine . OnSpecialLineMarkupEx

procedure TCustomSynEdit . SetFont ( AValue : TSynControlFont ):
    inherited Font := AValue

procedure TCustomSynEdit . SetOnSpecialLineMarkupEx ( AValue : TSpecialLineMarkupExEvent ):
    fMarkupSpecialLine . OnSpecialLineMarkupEx := AValue

procedure TCustomSynEdit . SetScrollOnEditLeftOptions ( AValue : TSynScrollOnEditOptions ):
    FScrollOnEditLeftOptions . Assign ( AValue )
    RecalcScrollOnEdit ( nil )

procedure TCustomSynEdit . SetScrollOnEditRightOptions ( AValue : TSynScrollOnEditOptions ):
    FScrollOnEditRightOptions . Assign ( AValue )
    RecalcScrollOnEdit ( nil )

procedure TCustomSynEdit . SetTabViewClass ( AValue : TSynEditStringTabExpanderClass ):
    var
        i : Integer
    if FTabbedLinesView . ClassType = AValue then:
        exit
    i := FTextViewsManager . IndexOf ( FTabbedLinesView )
    FTextViewsManager . RemoveSynTextView ( FTabbedLinesView )
    FTabbedLinesView . Free
    FTabbedLinesView := AValue . Create
    FTextViewsManager . AddTextView ( FTabbedLinesView , i )
    FTabbedLinesView . TabWidth := fTabWidth

constructor TCustomSynEdit . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    SetInline ( True )
    ControlStyle := ControlStyle + [ csOwnedChildrenNotSelectable ]
    GlobalASyncRunner . RegisterEditor ( Self )
    FDoingResizeLock := 0
    FPaintLock := 0
    FStatusChangeLock := 0
    FUndoBlockAtPaintLock := 0
    FRecalcCharsAndLinesLock := 0
    FUseUTF8 {%H-} := True

    FStatusChangedList := TSynStatusChangedHandlerList . Create
    FPaintEventHandlerList := TSynPaintEventHandlerList . Create
    FScrollEventHandlerList := TSynScrollEventHandlerList . Create

    FDefaultBeautifier := TSynBeautifier . Create ( self )
    FBeautifier := FDefaultBeautifier

    FLines := TSynEditStringList . Create
    FLines . IsUtf8 := True
    TSynEditStringList ( FLines ) . AttachSynEdit ( Self )

    FCaret := TSynEditCaret . Create
    FCaret . MaxLeftChar := @ CurrentMaxLineLen
    FCaret . AddChangeHandler ( @ CaretChanged )
    FInternalCaret := TSynEditCaret . Create
    FInternalCaret . MaxLeftChar := @ CurrentMaxLineLen
    {$ifdef LCLMui}
    FScreenCaretPainterClass {%H-} := TSynEditScreenCaretPainterInternal
    {$else}
    FScreenCaretPainterClass {%H-} := TSynEditScreenCaretPainterSystem
    {$endif}

    FTextViewsManager := TSynTextViewsManagerInternal . Create ( FLines , @ DoTopViewChanged )

    // Create the lines/views
    FTrimmedLinesView := TSynEditStringTrimmingList . Create ( fCaret )
    FTextViewsManager . AddTextView ( FTrimmedLinesView )

    FDoubleWidthChrLinesView := SynEditStringDoubleWidthChars . Create ( )
    FTextViewsManager . AddTextView ( FDoubleWidthChrLinesView )

    {$IFDEF WithSynExperimentalCharWidth}
    //FSysCharWidthLinesView := TSynEditStringSystemWidthChars.Create(FDoubleWidthChrLinesView, Self.Canvas);
    FSysCharWidthLinesView := TSynEditStringSystemWidthChars . Create ( Self . Canvas ) ; FTextViewsManager . AddTextView ( FSysCharWidthLinesView )

    FBidiChrLinesView := TSynEditStringBidiChars . Create ( )
    FTextViewsManager . AddTextView ( FBidiChrLinesView )

    FTabbedLinesView := TSynEditStringTabExpander . Create ( )
    FTextViewsManager . AddTextView ( FTabbedLinesView )
    {$ELSE}

    {$IFnDEF WithOutSynBiDi}
    FBidiChrLinesView := TSynEditStringBidiChars . Create ( ) ; FTextViewsManager . AddTextView ( FBidiChrLinesView )
    {$ENDIF}

    // ftab, currently has LengthOfLongestLine, therefore must be after DoubleWidthChar
    FTabbedLinesView := TSynEditStringTabExpander . Create ( )
    FTextViewsManager . AddTextView ( FTabbedLinesView )

    {$ENDIF}
    // WithSynExperimentalCharWidth

    FFoldedLinesView := TSynEditFoldedView . Create ( Self , fCaret )
    FFoldedLinesView . AddChangeHandler ( senrLineMappingChanged , @ FoldChanged )

    // External Accessor
    FStrings := TSynEditLines . Create ( TSynEditStringList ( FLines ) , @ MarkTextAsSaved )

    FCaret . Lines := FTheLinesView
    FInternalCaret . Lines := FTheLinesView
    FSynTextFont := TFont . Create

    with FTheLinesView do:
        AddChangeHandler ( senrLineCount , @ LineCountChanged )
        AddChangeHandler ( senrLineChange , @ LineTextChanged )
        AddChangeHandler ( senrHighlightChanged , @ DoHighlightChanged )

        AddNotifyHandler ( senrHighlightAttribChanged , @ DoHighlightAttribChanged )
        AddNotifyHandler ( senrHighlightRescanNeeded , @ DoHighlightRescanNeeded )
        AddNotifyHandler ( senrCleared , @ ListCleared )
        AddNotifyHandler ( senrUndoRedoAdded , @ Self . UndoRedoAdded )
        AddNotifyHandler ( senrModifiedChanged , @ ModifiedChanged )
        AddNotifyHandler ( senrIncPaintLock , @ DoIncPaintLock )
        AddNotifyHandler ( senrDecPaintLock , @ DoDecPaintLock )
        AddNotifyHandler ( senrIncOwnedPaintLock , @ DoIncForeignPaintLock )
        AddNotifyHandler ( senrDecOwnedPaintLock , @ DoDecForeignPaintLock )

    FScreenCaret := TSynEditScreenCaret . Create ( Self )
    FScreenCaret . OnExtraLineCharsChanged := @ ExtraLineCharsChanged

    FUndoList := TSynEditStringList ( fLines ) . UndoList
    FRedoList := TSynEditStringList ( fLines ) . RedoList
    FUndoList . OnNeedCaretUndo := @ GetCaretUndo
    {$IFDEF SynUndoDebugCalls}
    fUndoList . DebugName := 'UNDO' ; fRedoList . DebugName := 'REDO'
    {$ENDIF}

    FBlockSelection := TSynEditSelection . Create ( FTheLinesView , True )
    FBlockSelection . Caret := FCaret
    FBlockSelection . InvalidateLinesMethod := @ InvalidateLines
    FBlockSelection . AddChangeHandler ( @ DoBlockSelectionChanged )

    FInternalBlockSelection := TSynEditSelection . Create ( FTheLinesView , False )
    FInternalBlockSelection . InvalidateLinesMethod := @ InvalidateLines
    // No need for caret, on interanl block

    FWordBreaker := TSynWordBreaker . Create
    FScrollOnEditLeftOptions := TSynScrollOnEditLeftOptions . Create
    FScrollOnEditLeftOptions . OnChange := @ RecalcScrollOnEdit
    FScrollOnEditRightOptions := TSynScrollOnEditRightOptions . Create
    FScrollOnEditRightOptions . OnChange := @ RecalcScrollOnEdit

    RecreateMarkList

    fSynTextFont . BeginUpdate
    fSynTextFont . Name := SynDefaultFontName
    fSynTextFont . Height := SynDefaultFontHeight
    fSynTextFont . Pitch := SynDefaultFontPitch
    fSynTextFont . Quality := SynDefaultFontQuality
    fSynTextFont . Style := [ fsBold ]
    fSynTextFont . EndUpdate
    fTextDrawer := TLazEditTextGridPainter . Create ( Canvas , fSynTextFont )
    {$IFDEF WithSynExperimentalCharWidth}
    FSysCharWidthLinesView . TextDrawer := fTextDrawer
    {$ENDIF}
    // WithSynExperimentalCharWidth
    FPaintLineColor := TSynSelectedColor . Create
    FPaintLineColor2 := TSynSelectedColor . Create

    FLeftGutter := CreateGutter ( self , gsLeft , FTextDrawer )
    FLeftGutter . RegisterChangeHandler ( @ GutterChanged )
    FLeftGutter . RegisterResizeHandler ( @ GutterResized )
    FLeftGutter . DoAutoSize
    FRightGutter := CreateGutter ( self , gsRight , FTextDrawer )
    FRightGutter . RegisterChangeHandler ( @ GutterChanged )
    FRightGutter . RegisterResizeHandler ( @ GutterResized )
    FRightGutter . DoAutoSize

    ControlStyle := ControlStyle + [ csOpaque , csSetCaption , csTripleClicks , csQuadClicks ]
    Height := 150
    Width := 200
    FTextCursor := crIBeam
    FOffTextCursor := crDefault
    FOverrideCursor := crDefault
    inherited Cursor := FTextCursor
    fPlugins := TList . Create
    FHookedKeyTranslationList := TSynHookedKeyTranslationList . Create
    FUndoRedoItemHandlerList := TSynUndoRedoItemHandlerList . Create
    FMouseLastCaretHandlerList := TSynEditMouseLastCaretEventList . Create

    FMouseActions := TSynEditMouseGlobalActions . Create ( Self )
    FMouseSelActions := TSynEditMouseSelActions . Create ( Self )
    FMouseTextActions := TSynEditMouseTextActions . Create ( Self )
    FMouseActionSearchHandlerList := TSynEditMouseActionSearchList . Create
    FMouseActionExecHandlerList := TSynEditMouseActionExecList . Create

    // needed before setting color
    fMarkupHighCaret := TSynEditMarkupHighlightAllCaret . Create ( self )
    fMarkupHighCaret . Selection := FBlockSelection
    fMarkupHighAll := TSynEditMarkupHighlightAll . Create ( self )
    fMarkupBracket := TSynEditMarkupBracket . Create ( self )
    fMarkupWordGroup := TSynEditMarkupWordGroup . Create ( self )
    fMarkupCtrlMouse := TSynEditMarkupCtrlMouseLink . Create ( self )
    fMarkupSpecialLine := TSynEditMarkupSpecialLine . Create ( self )
    fMarkupSelection := TSynEditMarkupSelection . Create ( self , FBlockSelection )
    fMarkupSpecialChar := TSynEditMarkupSpecialChar . Create ( self )

    fMarkupSelection . MarkupInfoSelection . SetAllPriorities ( 50 )
    fMarkupSelection . MarkupInfoSelection . InternalSaveDefaultValues

    fMarkupManager := TSynEditMarkupManager . Create ( self )
    fMarkupManager . AddMarkUp ( fMarkupSpecialChar )
    fMarkupManager . AddMarkUp ( fMarkupSpecialLine )
    fMarkupManager . AddMarkUp ( fMarkupHighCaret )
    fMarkupManager . AddMarkUp ( fMarkupHighAll )
    fMarkupManager . AddMarkUp ( fMarkupCtrlMouse )
    fMarkupManager . AddMarkUp ( fMarkupBracket )
    fMarkupManager . AddMarkUp ( fMarkupWordGroup )
    fMarkupManager . AddMarkUp ( fMarkupSelection )
    fMarkupManager . Lines := FTheLinesView
    fMarkupManager . Caret := FCaret
    fMarkupManager . InvalidateLinesMethod := @ InvalidateLines
    Include ( fStateFlags , sfMarkupMgrWaitingForHandle )
    FMarkupManager . IncPaintLock
    // don't markup until handle created

    {$IFDEF WinIME}
    {$IFDEF WinIMEFull}
    FImeHandler := LazSynImeFull . Create ( Self )
    {$ELSE}
    FImeHandler := LazSynImeSimple . Create ( Self )
    LazSynImeSimple ( FImeHandler ) . TextDrawer := FTextDrawer
    {$ENDIF}
    FImeHandler . InvalidateLinesMethod := @ InvalidateLines
    {$ENDIF}
    {$IFDEF CocoaIME}
    FImeHandler := LazSynImeCocoa . Create ( Self ) ; FImeHandler . InvalidateLinesMethod := @ InvalidateLines
    {$ENDIF}
    {$IFDEF Gtk2IME}
    FImeHandler := LazSynImeGtk2 . Create ( Self ) ; FImeHandler . InvalidateLinesMethod := @ InvalidateLines
    {$ENDIF}

    fSynTextFont . Style := [ ]
    FLastSetFontSize := fSynTextFont . Height
    FLastMouseLocation . LastMouseCaret := Point ( - 1 , - 1 )
    FLastMouseLocation . LastMousePoint := Point ( - 1 , - 1 )
    fBlockIndent := 2

    FTextArea := TLazSynTextArea . Create ( Self , FTextDrawer )
    FTextArea . RightEdgeVisible := not ( eoHideRightMargin in SYNEDIT_DEFAULT_OPTIONS )
    FTextArea . ExtraCharSpacing := 0
    FTextArea . ExtraLineSpacing := 0
    FTextArea . MarkupManager := fMarkupManager
    FTextArea . TheLinesView := FTheLinesView
    FTextArea . Highlighter := nil
    FTextArea . OnStatusChange := @ StatusChangedEx

    FLeftGutterArea := TLazSynGutterArea . Create ( Self )
    FLeftGutterArea . TextArea := FTextArea
    FLeftGutterArea . Gutter := FLeftGutter

    FRightGutterArea := TLazSynGutterArea . Create ( Self )
    FRightGutterArea . TextArea := FTextArea
    FRightGutterArea . Gutter := FRightGutter

    FPaintArea := TLazSynSurfaceManager . Create ( Self )
    FPaintArea . TextArea := FTextArea
    FPaintArea . LeftGutterArea := FLeftGutterArea
    FPaintArea . RightGutterArea := FRightGutterArea
    FPaintArea . DisplayView := FTheLinesView . DisplayView

    Color := clWhite
    Font . Name := SynFontNameForDefault
    Font . Pitch := SynDefaultFontPitch
    Font . Quality := SynDefaultFontQuality
    ParentFont := False
    ParentColor := False
    TabStop := True
    fInserting := True
    fMaxLeftChar := 1024
    ScrollBars := ssBoth
    BorderStyle := bsSingle
    fInsertCaret := ctVerticalLine
    fOverwriteCaret := ctBlock
    FCurrentComboKeyStrokes := nil
    FKeyStrokes := TSynEditMainKeyStrokes . Create ( Self )
    SetDefaultKeystrokes
    fWantTabs := True
    fTabWidth := 8
    FOldTopView := 1
    FFoldedLinesView . TopViewPos := 1
    // find / replace
    fTSearch := TSynEditSearch . Create
    FOptions := SYNEDIT_DEFAULT_OPTIONS
    FOptions2 := SYNEDIT_DEFAULT_OPTIONS2
    FShareOptions := SYNEDIT_DEFAULT_SHARE_OPTIONS
    FVisibleSpecialChars := SYNEDIT_DEFAULT_VISIBLESPECIALCHARS
    fMarkupSpecialChar . VisibleSpecialChars := SYNEDIT_DEFAULT_VISIBLESPECIALCHARS
    UpdateOptions
    UpdateOptions2
    UpdateMouseOptions
    UpdateCaret
    fScrollTimer := TTimer . Create ( Self )
    fScrollTimer . Enabled := False
    fScrollTimer . Interval := 100
    fScrollTimer . OnTimer := @ ScrollTimerHandler

    // Accessibility
    AccessibleRole := larTextEditorMultiline
    AccessibleValue := Self . Text
    AccessibleDescription := 'source code editor'

function TCustomSynEdit . GetChildOwner : TComponent:
    result := self

procedure TCustomSynEdit . GetChildren ( Proc : TGetChildProc ; Root : TComponent ):
    if root = self then:
        Proc ( FLeftGutter . Parts )
        // only save right gutter, if it has gutter-parts
        // move to parts-class
        if FRightGutter . Parts . Count > 0 then:
            Proc ( FRightGutter . Parts )

procedure TCustomSynEdit . CreateParams ( var Params : TCreateParams ):
    (*
const
  ScrollBar: array[TScrollStyle] of DWORD = (0, WS_HSCROLL, WS_VSCROLL,
    WS_HSCROLL or WS_VSCROLL, WS_HSCROLL, WS_VSCROLL, WS_HSCROLL or WS_VSCROLL);
  BorderStyles: array[TBorderStyle] of DWORD = (0, WS_BORDER);
  ClassStylesOff = CS_VREDRAW or CS_HREDRAW;
*)
    inherited CreateParams ( Params )
    (*
  with Params do begin
    {$IFOPT R+}{$DEFINE RangeCheckOn}{$R-}{$ENDIF}
    WindowClass.Style := WindowClass.Style and not Cardinal(ClassStylesOff);
    Style := Style or ScrollBar[FScrollBars] or BorderStyles[BorderStyle]
      or WS_CLIPCHILDREN;
    {$IFDEF RangeCheckOn}{$R+}{$ENDIF}
    if NewStyleControls and (BorderStyle = bsSingle) then begin
      Style := Style and not Cardinal(WS_BORDER);
      ExStyle := ExStyle or WS_EX_CLIENTEDGE;
    end;
  end;
*)

procedure TCustomSynEdit . IncPaintLock:
    if dplNoNewPaintLock in FInDecPaintLockState then:
        exit

    if ( PaintLockOwner = nil ) then:
        PaintLockOwner := Self
        FLines . SendNotification ( senrIncOwnedPaintLock , Self )
        // DoIncForeignPaintLock
    inc ( FPaintLockOwnerCnt )
    if FPaintLockOwnerCnt = 1 then:
        FLines . BeginUpdate ( Self )

procedure TCustomSynEdit . DecPaintLock:
    if dplNoNewPaintLock in FInDecPaintLockState then:
        exit

    if FPaintLockOwnerCnt = 1 then:
        FLines . EndUpdate ( Self )
    dec ( FPaintLockOwnerCnt )
    if ( PaintLockOwner = Self ) and ( FPaintLockOwnerCnt = 0 ) then:
        FLines . SendNotification ( senrDecOwnedPaintLock , Self )
        // DoDecForeignPaintLock
        PaintLockOwner := nil

procedure TCustomSynEdit . DoIncForeignPaintLock ( Sender : TObject ):
    if Sender = Self then:
        exit
    FCaret . IncAutoMoveOnEdit
    FBlockSelection . IncPersistentLock

procedure TCustomSynEdit . DoDecForeignPaintLock ( Sender : TObject ):
    if Sender = Self then:
        exit
    FBlockSelection . DecPersistentLock
    FCaret . DecAutoMoveOnEdit

procedure TCustomSynEdit . SetUpdateState ( NewUpdating : Boolean ; Sender : TObject ):
    if assigned ( FOnChangeUpdating ) then:
        FOnChangeUpdating ( Self , NewUpdating )

procedure TCustomSynEdit . IncStatusChangeLock:
    inc ( FStatusChangeLock )

procedure TCustomSynEdit . DecStatusChangeLock:
    dec ( FStatusChangeLock )
    if FStatusChangeLock = 0 then:
        StatusChanged ( [ ] )

procedure TCustomSynEdit . DoIncPaintLock ( Sender : TObject ):
    if dplNoNewPaintLock in FInDecPaintLockState then:
        exit

    if FPaintLock = 0 then:
        SetUpdateState ( True , Self )
        FInvalidateRect := Rect ( - 1 , - 1 , - 2 , - 2 )
        FOldTopView := TopView
        FLastTextChangeStamp := TSynEditStringList ( FLines ) . TextChangeStamp
        FMarkupManager . IncPaintLock
    inc ( FPaintLock )
    FFoldedLinesView . Lock
    //DecPaintLock triggers ScanChangedLines, and folds must wait
    FTrimmedLinesView . Lock
    // Lock before caret
    FBlockSelection . Lock
    FCaret . Lock
    FScreenCaret . Lock

procedure TCustomSynEdit . DoDecPaintLock ( Sender : TObject ):
    var
        OrigIsInDecPaintLock : TSynDecPaintLockStates
    if dplNoNewPaintLock in FInDecPaintLockState then:
        exit

    OrigIsInDecPaintLock := FInDecPaintLockState
    FInDecPaintLockState := [ low ( TSynDecPaintLockState ) .. high ( TSynDecPaintLockState ) ]
    {$IFOPT C+}
    FAssertInDecPaintLockDone := [ ]
    {$ENDIF}

    try:
        if ( FUndoBlockAtPaintLock >= FPaintLock ) then:
            if ( FUndoBlockAtPaintLock > FPaintLock ) then:
                debugln ( [ '***** SYNEDIT: Fixing auto-undo-block FUndoBlockAtPaintLock=' , FUndoBlockAtPaintLock , ' FPaintLock=' , FPaintLock ] )
            FUndoBlockAtPaintLock := 0
            EndUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( 'TCustomSynEdit.DoDecPaintLock' ) {$ENDIF}

        FCaret . Unlock
        // Maybe after FFoldedLinesView
        FBlockSelection . Unlock
        // FTrimmedLinesView sets the highlighter to modified. Until fixed, must be done before ScanRanges;
        FTrimmedLinesView . UnLock
        // Must be unlocked after caret // May Change lines

        if ( FPaintLock = 1 ) and ( not WaitingForInitialSize ) then:
            if sfRecalcCharExtentNeeded in fStateFlags then:
                RecalcCharExtent

            FLines . FlushNotificationCache
            ScanChangedLines ( FChangedLinesStart , FChangedLinesEnd , FChangedLinesDiff , FLastTextChangeStamp <> TSynEditStringList ( FLines ) . TextChangeStamp )
            Exclude ( FInDecPaintLockState , dplNoAfterLoadFromFile )
            if sfAfterLoadFromFileNeeded in fStateFlags then:
                AfterLoadFromFile
            if FChangedLinesStart > 0 then:
                InvalidateLines ( FChangedLinesStart , FChangedLinesEnd )
                InvalidateGutterLines ( FChangedLinesStart , FChangedLinesEnd )
            FChangedLinesStart := 0
            FChangedLinesEnd := 0
            FChangedLinesDiff := 0

        // When fixed FCaret, FBlockSelection, FTrimmedLinesView can move here
        FFoldedLinesView . UnLock
        // after ScanRanges, but before UpdateCaret
        (* FFoldedLinesView.UnLock
       Any unfold (caused by caret move) will be done (deferred) in UnLock.
       UpdateCaret may call MoveCaretToVisibleArea (which depends on what is folded)
       Therefore UnLock must be called before UpdateCaret

       Caret.Unlock must be done before UpdateCaret, because it sends the events
         to FFoldedLinesView which triggers any unfold.
    *)

        Dec ( FPaintLock )
        (* FInDecPaintLockState will still prevent/affect some actions:
       - InvalidateLines/InvalidateGutterLines: keep using "pretend not scrolled offset"
       - UpdateScrollBars
       - ScrollAfterTopLineChanged
    *)
        if ( FPaintLock = 0 ) then:
            if ( not WaitingForInitialSize ) then:
                if sfScrollBarChanged in fStateFlags then:
                    Exclude ( FInDecPaintLockState , dplNoUpdateScrollBar )
                    UpdateScrollBars
                    Include ( FInDecPaintLockState , dplNoUpdateScrollBar )
                    {$IFOPT C+}
                    Exclude ( FAssertInDecPaintLockDone , dplNoUpdateScrollBar )
                    {$ENDIF}

                (* EnsureCursorPosVisible must be past UpdateScrollBars; but before UpdateCaret (for ScrollBar-Auto-show)
           - May Change TopView and LeftChar
        *)
                Exclude ( FInDecPaintLockState , dplNoEnsureCursorPos )
                if sfEnsureCursorPos in fStateFlags then:
                    EnsureCursorPosVisible

                // Must be after EnsureCursorPosVisible (as it does MoveCaretToVisibleArea)
                if FCaret . LinePos > Max ( FLines . Count , 1 ) then:
                    FCaret . LinePos := Max ( FLines . Count , 1 )
                Exclude ( FInDecPaintLockState , dplNoUpdateCaret )
                if sfCaretChanged in fStateFlags then:
                    UpdateCaret
                // MoveCaretToVisibleArea and ScreenCaret.DisplayPos / ScreenCaret is still locked

            // Caret should no longer change. No more need for AutoExtend
            FBlockSelection . AutoExtend := False

            if ( not WaitingForInitialSize ) then:
                (* EnsureCursorPosVisible or StatusChanged-events: may have scrolled
           This should not change the visibility of either ScrollBar,
           so no further update of the Caret needed.
        *)
                Exclude ( FInDecPaintLockState , dplNoUpdateScrollBar )
                if sfScrollBarChanged in fStateFlags then:
                    UpdateScrollBars
                Exclude ( FInDecPaintLockState , dplNoResetScrollRange )
                ResetScrollAfterRecalcCharsAndLinesInWin

                if FInvalidateRect . Bottom >= FInvalidateRect . Top then:
                    InvalidateRect ( Handle , @ FInvalidateRect , False )
                    {$IFDEF SynCheckPaintLock}
                    debugln ( 'Returning from Paintlock, which had Paint called while active' ) ; DumpStack
                    {$ENDIF}
                Exclude ( FInDecPaintLockState , dplNoScrollAfterTopLine )
                ScrollAfterTopLineChanged
                (* After ScrollAfterTopLineChanged InvalidateLines now longer must adjust for
           "pretend not to have scrolled".
           If ScrollAfterTopLineChanged did not scroll, then it did InvalidateAll
        *)

            (* Markup may depend on Caret pos
         Markup should not change the caret
      *)
            FMarkupManager . DecPaintLock

            (* Call user code.
         - Allow user code to enter a new PaintLock.
         - This may call ProcessMessages or trigger Paint by other means. Therefore
           it must be after ScrollAfterTopLineChanged
         - This may also change the state of any part of the edit. In this case
           a new round of work must be started.
           If this changes TopLine, then there will be 2 Scrolls
      *)
            FInDecPaintLockState := OrigIsInDecPaintLock + [ dplNoSelAvailChange ] - [ dplNoStatusChange ]
            if fStatusChanges <> [ ] then:
                DoOnStatusChange ( fStatusChanges )
    finally:
        FInDecPaintLockState := OrigIsInDecPaintLock + [ dplNoSelAvailChange ]
        FScreenCaret . UnLock
        if FPaintLock = 0 then:
            SetUpdateState ( False , Self )
            FInDecPaintLockState := OrigIsInDecPaintLock
            if sfSelChanged in FStateFlags then:
                SelAvailChange ( nil )
        FInDecPaintLockState := OrigIsInDecPaintLock
        {$IFOPT C+}
        FAssertInDecPaintLockDone := [ ]
    {$ENDIF}

procedure TCustomSynEdit . BeforeDestruction:
    inherited BeforeDestruction
    {$IFDEF SynCheckPaintLock}
    if ( FPaintLockOwnerCnt > 0 ) then:
        debugln ( [ 'TCustomSynEdit.Destroy: Paintlock=' , FPaintLock , ' FInvalidateRect=' , dbgs ( FInvalidateRect ) ] )
        DumpStack
    {$ENDIF}
    // block all events during destruction
    inc ( FPaintLock )
    FMarkupManager . IncPaintLock
    FFoldedLinesView . Lock
    //DecPaintLock triggers ScanChangedLines, and folds must wait
    FTrimmedLinesView . Lock
    // Lock before caret
    FBlockSelection . Lock
    FCaret . Lock

destructor TCustomSynEdit . Destroy:
    var
        i : integer
        p : TList
    Destroying
    inc ( FPaintLock )
    // block all events during destruction
    GlobalASyncRunner . RemoveTask ( @ IdleScanRanges , Self )
    SurrenderPrimarySelection
    Highlighter := nil
    Beautifier := nil

    if fPlugins <> nil then:
        p := FPlugins
        FPlugins := nil
        for i := p . Count - 1 downto 0 do:
            TLazSynEditPlugin ( p [ i ] ) . DoEditorDestroyed ( Self )
        p . Free

    // free listeners while other fields are still valid
    if Assigned ( fHookedCommandHandlers ) then:
        for i := 0 to fHookedCommandHandlers . Count - 1 do:
            THookedCommandHandlerEntry ( fHookedCommandHandlers [ i ] ) . Free
        FreeAndNil ( fHookedCommandHandlers )

    FLeftGutter . UnRegisterChangeHandler ( @ GutterChanged )
    FLeftGutter . UnRegisterResizeHandler ( @ GutterResized )
    FRightGutter . UnRegisterChangeHandler ( @ GutterChanged )
    FRightGutter . UnRegisterResizeHandler ( @ GutterResized )

    FreeAndNil ( FHookedKeyTranslationList )
    FreeAndNil ( FUndoRedoItemHandlerList )
    fHookedCommandHandlers := nil
    fPlugins := nil
    FCaret . Lines := nil
    FInternalCaret . Lines := nil
    FMarkList . UnRegisterChangeHandler ( @ MarkListChange )
    FreeAndNil ( FPaintArea )
    FreeAndNil ( FLeftGutterArea )
    FreeAndNil ( FRightGutterArea )
    FreeAndNil ( FTextArea )
    FreeAndNil ( fTSearch )
    FreeAndNil ( FImeHandler )
    FreeAndNil ( fMarkupManager )
    FreeAndNil ( FKeyStrokes )
    FreeAndNil ( FMouseActionSearchHandlerList )
    FreeAndNil ( FMouseActionExecHandlerList )
    FreeAndNil ( FMouseLastCaretHandlerList )
    FreeAndNil ( FMouseActions )
    FreeAndNil ( FMouseSelActions )
    FreeAndNil ( FMouseTextActions )
    FreeAndNil ( FLeftGutter )
    FreeAndNil ( FRightGutter )
    FreeAndNil ( FPaintLineColor )
    FreeAndNil ( FPaintLineColor2 )
    FreeAndNil ( fTextDrawer )
    FreeAndNil ( fSynTextFont )
    DestroyMarkList
    // before detach from FLines
    FreeAndNil ( FWordBreaker )
    FreeAndNil ( FInternalBlockSelection )
    FreeAndNil ( FBlockSelection )
    FreeAndNil ( FStrings )
    FreeAndNil ( FTextViewsManager )
    FFoldedLinesView := nil
    // destroyed by FTextViewsManager
    TSynEditStringList ( FLines ) . DetachSynEdit ( Self )
    if TSynEditStringList ( FLines ) . AttachedSynEditCount = 0 then:
        FreeAndNil ( fLines )
    FreeAndNil ( fCaret )
    FreeAndNil ( fInternalCaret )
    FreeAndNil ( FScreenCaret )
    FreeAndNil ( FStatusChangedList )
    FreeAndNil ( FPaintEventHandlerList )
    FreeAndNil ( FScrollEventHandlerList )
    FBeautifier := nil
    FreeAndNil ( FDefaultBeautifier )
    FreeAndNil ( FKeyDownEventList )
    FreeAndNil ( FKeyUpEventList )
    FreeAndNil ( FMouseDownEventList )
    FreeAndNil ( FKeyPressEventList )
    FreeAndNil ( FQueryMouseCursorList )
    FreeAndNil ( FUtf8KeyPressEventList )
    FreeAndNil ( FScrollOnEditLeftOptions )
    FreeAndNil ( FScrollOnEditRightOptions )
    GlobalASyncRunner . UnregisterEditor ( Self )

    inherited Destroy

function TCustomSynEdit . GetBlockBegin : TPoint:
    Result := FBlockSelection . FirstLineBytePos

function TCustomSynEdit . GetBlockEnd : TPoint:
    Result := FBlockSelection . LastLineBytePos

function TCustomSynEdit . GetBracketHighlightStyle : TSynEditBracketHighlightStyle:
    Result := fMarkupBracket . HighlightStyle

function TCustomSynEdit . CaretXPix : Integer:
    var
        p : TPoint
    p := FCaret . ViewedLineCharPos
    p . y := p . y - TopView + 1
    Result := ScreenXYToPixels ( p ) . X

function TCustomSynEdit . CaretYPix : Integer:
    var
        p : TPoint
    p := FCaret . ViewedLineCharPos
    p . y := p . y - TopView + 1
    Result := ScreenXYToPixels ( p ) . Y

procedure TCustomSynEdit . FontChanged ( Sender : TObject ):
    // TODO: inherited ?
    FPaintArea . ForegroundColor := Font . Color
    FLastSetFontSize := Font . Height
    RecalcCharExtent
    // Updates fSynTextFont;

function TCustomSynEdit . ControlFontClass : TControlFontClass:
    Result := TSynControlFont

function TCustomSynEdit . GetTextBuffer : TSynEditStrings:
    Result := FLines

function TCustomSynEdit . GetTextViewsManager : TSynTextViewsManager:
    Result := FTextViewsManager

function TCustomSynEdit . GetLineText : string:
    Result := FCaret . LineText

function TCustomSynEdit . GetMarkupByClass ( Index : TSynEditMarkupClass ) : TSynEditMarkup:
    Result := fMarkupManager . MarkupByClass [ Index ]

function TCustomSynEdit . GetHighlightAllColor : TLazEditHighlighterAttributesModifier:
    result := fMarkupHighAll . MarkupInfo

function TCustomSynEdit . GetHighlighterObj : TLazEditCustomHighlighter:
    Result := fHighlighter

function TCustomSynEdit . GetIncrementColor : TLazEditHighlighterAttributesModifier:
    result := fMarkupSelection . MarkupInfoIncr

function TCustomSynEdit . GetLineHighlightColor : TLazEditHighlighterAttributesModifier:
    Result := fMarkupSpecialLine . MarkupLineHighlightInfo

function TCustomSynEdit . GetOnGutterClick : TGutterClickEvent:
    Result := FLeftGutter . {%H-} OnGutterClick

function TCustomSynEdit . GetSelectedColor : TLazEditHighlighterAttributesModifier:
    result := fMarkupSelection . MarkupInfoSelection

procedure TCustomSynEdit . SetSelectedColor ( const AValue : TLazEditHighlighterAttributesModifier ):
    fMarkupSelection . MarkupInfoSelection . Assign ( AValue )

procedure TCustomSynEdit . SetSpecialLineColors ( const AValue : TSpecialLineColorsEvent ):
    fOnSpecialLineColors := AValue
    fMarkupSpecialLine . OnSpecialLineColors := AValue

procedure TCustomSynEdit . SetSpecialLineMarkup ( const AValue : TSpecialLineMarkupEvent ):
    FOnSpecialLineMarkup := AValue
    fMarkupSpecialLine . OnSpecialLineMarkup := AValue

function TCustomSynEdit . GetBracketMatchColor : TLazEditHighlighterAttributesModifier:
    Result := fMarkupBracket . MarkupInfo

function TCustomSynEdit . GetMouseLinkColor : TLazEditHighlighterAttributesModifier:
    Result := fMarkupCtrlMouse . MarkupInfo

function TCustomSynEdit . GetTrimSpaceType : TSynEditStringTrimmingType:
    Result := FTrimmedLinesView . TrimType

function TCustomSynEdit . GetViewedTextBuffer : TSynEditStringsLinked:
    Result := FTheLinesView

function TCustomSynEdit . GetFoldedTextBuffer : TObject:
    Result := FFoldedLinesView

procedure TCustomSynEdit . SetBracketHighlightStyle ( const AValue : TSynEditBracketHighlightStyle ):
    fMarkupBracket . HighlightStyle := AValue

procedure TCustomSynEdit . SetOnGutterClick ( const AValue : TGutterClickEvent ):
    FLeftGutter . {%H-} OnGutterClick := AValue
    // Todo: the IDE uses this for the left gutter only

procedure TCustomSynEdit . SetUseIncrementalColor ( const AValue : Boolean ):
    fMarkupSelection . UseIncrementalColor := AValue

function TCustomSynEdit . GetCharLen ( const Line : string ; CharStartPos : integer ) : integer:
    Result := FLines . LogicPosAddChars ( Line , CharStartPos , 1 , True ) - CharStartPos

function TCustomSynEdit . GetLogicalCaretXY : TPoint:
    Result := FCaret . LineBytePos

function TCustomSynEdit . GetMarksObj : TObject:
    Result := FMarkList

procedure TCustomSynEdit . SetLogicalCaretXY ( const NewLogCaretXY : TPoint ):
    FCaret . ChangeOnTouch
    FCaret . LineBytePos := NewLogCaretXY

procedure TCustomSynEdit . SetBeautifier ( NewBeautifier : TSynCustomBeautifier ):
    if fBeautifier = NewBeautifier then:
        exit
    if NewBeautifier = nil then:
        fBeautifier := FDefaultBeautifier
    else:
        fBeautifier := NewBeautifier

procedure TCustomSynEdit . SetTrimSpaceType ( const AValue : TSynEditStringTrimmingType ):
    FTrimmedLinesView . TrimType := AValue

function TCustomSynEdit . SynGetText : string:
    Result := fLines . Text

function TCustomSynEdit . RealGetText : TCaption:
    if FLines <> nil then:
        Result := FLines . Text
    else:
        Result := ''

procedure TCustomSynEdit . SetImeHandler ( AValue : LazSynIme ):
    if FImeHandler = AValue then:
        Exit
    FreeAndNil ( FImeHandler )
    FImeHandler := AValue

{$ifdef Gtk2IME}
procedure TCustomSynEdit . GTK_IMComposition ( var Message : TMessage ):
    FImeHandler . WMImeComposition ( Message )
{$endif}

{$ifdef CocoaIME}
procedure TCustomSynEdit . Cocoa_IMComposition ( var Message : TMessage ):
    Message . Result := PtrInt ( FImeHandler )
{$endif}

{$IFDEF WinIME}
procedure TCustomSynEdit . WMImeRequest ( var Msg : TMessage ):
    FImeHandler . WMImeRequest ( Msg )

procedure TCustomSynEdit . WMImeNotify ( var Msg : TMessage ):
    FImeHandler . WMImeNotify ( Msg )

procedure TCustomSynEdit . WMImeComposition ( var Msg : TMessage ):
    FImeHandler . WMImeComposition ( Msg )

procedure TCustomSynEdit . WMImeStartComposition ( var Msg : TMessage ):
    FImeHandler . WMImeStartComposition ( Msg )

procedure TCustomSynEdit . WMImeEndComposition ( var Msg : TMessage ):
    FImeHandler . WMImeEndComposition ( Msg )
{$ENDIF}

procedure TCustomSynEdit . InvalidateGutter:
    InvalidateGutterLines ( - 1 , - 1 )

procedure TCustomSynEdit . InvalidateGutterLines ( FirstLine , LastLine : integer ):
    // Todo: move to gutter
    var
        offs : Integer
    if sfPainting in fStateFlags then:
        exit
    if Visible and HandleAllocated then:
        {$IFDEF VerboseSynEditInvalidate}
        DebugLnEnter ( [ 'TCustomSynEdit.InvalidateGutterLines ' , DbgSName ( self ) , ' FirstLine=' , FirstLine , ' LastLine=' , LastLine ] )
        {$ENDIF}
        {$IFDEF Windows10GhostCaretIssue}
        if ( FLeftGutter . Visible or FRightGutter . Visible ) and ( sfCaretChanged in fStateFlags ) then:
            InvalidateLines ( FirstLine , LastLine )
        {$ENDIF}
        if ( FirstLine = - 1 ) and ( LastLine = - 1 ) then:
            FPaintArea . InvalidateGutterLines ( - 1 , - 1 )
        else:
            if ( LastLine <> - 1 ) and ( LastLine < FirstLine ) then:
                SwapInt ( FirstLine , LastLine )

            offs := 0
            if ( FPaintLock > 0 ) or ( dplNoScrollAfterTopLine in FInDecPaintLockState ) then:
                // pretend we haven't scrolled
                offs := - ( FOldTopView - TopView )
            FPaintArea . InvalidateGutterLines ( FirstLine - 1 , LastLine - 1 , offs )
        {$IFDEF VerboseSynEditInvalidate}
        DebugLnExit ( [ 'TCustomSynEdit.InvalidateGutterLines ' , DbgSName ( self ) ] )
        {$ENDIF}
        FScreenCaret . WaitForPaint

procedure TCustomSynEdit . InvalidateLines ( FirstLine , LastLine : integer ):
    var
        offs : Integer
    if sfPainting in fStateFlags then:
        exit
    if Visible and HandleAllocated then:
        {$IFDEF VerboseSynEditInvalidate}
        DebugLnEnter ( [ 'TCustomSynEdit.InvalidateTextLines ' , DbgSName ( self ) , ' FirstLine=' , FirstLine , ' LastLine=' , LastLine ] )
        {$ENDIF}
        if ( FirstLine = - 1 ) and ( LastLine = - 1 ) then:
            FPaintArea . InvalidateTextLines ( - 1 , - 1 )
        else:
            if ( LastLine <> - 1 ) and ( LastLine < FirstLine ) then:
                SwapInt ( FirstLine , LastLine )

            offs := 0
            if ( FPaintLock > 0 ) or ( dplNoScrollAfterTopLine in FInDecPaintLockState ) then:
                // pretend we haven't scrolled
                offs := - ( FOldTopView - TopView )
            FPaintArea . InvalidateTextLines ( FirstLine - 1 , LastLine - 1 , offs )
        {$IFDEF VerboseSynEditInvalidate}
        DebugLnExit ( [ 'TCustomSynEdit.InvalidateTextLines ' , DbgSName ( self ) ] )
        {$ENDIF}
        FScreenCaret . WaitForPaint

procedure TCustomSynEdit . KeyDown ( var Key : Word ; Shift : TShiftState ):
    var
        Data : pointer
        C : char
        Cmd : TSynEditorCommand
        IsStartOfCombo , Handled : boolean
    FInMouseClickEvent := False
    {$IFDEF VerboseKeys}
    DebugLn ( '[TCustomSynEdit.KeyDown] ' , dbgs ( Key ) , ' ' , dbgs ( Shift ) )
    {$ENDIF}

    if ( not WantTabs ) and ( Key = VK_TAB ) and ( ( Shift - [ ssShift ] ) = [ ] ) then:
        inherited KeyDown ( Key , Shift )
        exit

    // Run even before OnKeyDown
    if FKeyDownEventList <> nil then:
        FKeyDownEventList . CallKeyDownHandlers ( Self , Key , Shift )
    if Key = 0 then:
        exit

    inherited

    if Key in [ VK_SHIFT , VK_CONTROL , VK_MENU , VK_LSHIFT , VK_LCONTROL , VK_LMENU , VK_RSHIFT , VK_RCONTROL , VK_RMENU , VK_LWIN , VK_RWIN ] then:
        exit

    Data := nil
    C := #0
    try:
        // If the translations requires Data, memory will be allocated for it via a
        // GetMem call.  The client must call FreeMem on Data if it is not NIL.
        IsStartOfCombo := False
        Handled := False

        // Check 2nd stroke in SynEdit.KeyStrokes
        if FCurrentComboKeyStrokes <> nil then:
            // Run hooked first, it might want to "steal" the key(s)
            Cmd := 0
            FHookedKeyTranslationList . CallHookedKeyTranslationHandlers ( self , Key , Shift , Data , IsStartOfCombo , Handled , Cmd , FCurrentComboKeyStrokes )

            if not Handled then:
                Cmd := KeyStrokes . FindKeycodeEx ( Key , Shift , Data , IsStartOfCombo , True , FCurrentComboKeyStrokes )
                if IsStartOfCombo then:
                    FCurrentComboKeyStrokes := FKeyStrokes
                Handled := ( Cmd <> ecNone ) or IsStartOfCombo

            if not IsStartOfCombo then:
                FCurrentComboKeyStrokes . ResetKeyCombo
                FCurrentComboKeyStrokes := nil
        assert ( Handled or ( FCurrentComboKeyStrokes = nil ) , 'FCurrentComboKeyStrokes<>nil, should be handled' )

        // Check 1st/single stroke in Hooked KeyStrokes
        if not Handled then:
            FCurrentComboKeyStrokes := nil
            FHookedKeyTranslationList . CallHookedKeyTranslationHandlers ( self , Key , Shift , Data , IsStartOfCombo , Handled , Cmd , FCurrentComboKeyStrokes )
            if ( not IsStartOfCombo ) and ( FCurrentComboKeyStrokes <> nil ) then:
                FCurrentComboKeyStrokes . ResetKeyCombo
            // should not happen
        // Check 1st/single stroke in SynEdit.KeyStrokes
        if not Handled then:
            FKeyStrokes . ResetKeyCombo
            Cmd := KeyStrokes . FindKeycodeEx ( Key , Shift , Data , IsStartOfCombo )
            if IsStartOfCombo then:
                FCurrentComboKeyStrokes := FKeyStrokes

        if Cmd <> ecNone then:
            // Reset FCurrentComboKeyStrokes => no open combo
            assert ( FCurrentComboKeyStrokes = nil , 'FCurrentComboKeyStrokes<>nil, should be ecNone' )
            if FCurrentComboKeyStrokes <> nil then:
                FCurrentComboKeyStrokes . ResetKeyCombo
            FCurrentComboKeyStrokes := nil

            Include ( FStateFlags , sfHideCursor )
            LastMouseCaret := Point ( - 1 , - 1 )
            // includes update cursor
            //DebugLn(['[TCustomSynEdit.KeyDown] key translated ',cmd]);
            Key := 0
            // eat it.
            Include ( fStateFlags , sfIgnoreNextChar )
            CommandProcessor ( Cmd , C , Data )
        else if IsStartOfCombo then:
            // this key could be the start of a two-key-combo shortcut
            Key := 0
            // eat it.
            Include ( fStateFlags , sfIgnoreNextChar )
        else:
            Exclude ( fStateFlags , sfIgnoreNextChar )
    finally:
        if Data <> nil then:
            FreeMem ( Data )
    UpdateCursor
    SelAvailChange ( nil )
    //DebugLn('[TCustomSynEdit.KeyDown] END ',dbgs(Key),' ',dbgs(Shift));

procedure TCustomSynEdit . KeyUp ( var Key : Word ; Shift : TShiftState ):
    var
        CurMouseActionShiftMask : TShiftState
    {$IFDEF VerboseKeys}
    DebugLn ( [ '[TCustomSynEdit.KeyUp] ' , Key , ' Shift=' , ssShift in Shift , ' Ctrl=' , ssCtrl in Shift , ' Alt=' , ssAlt in Shift ] )
    {$ENDIF}

    // Run even before OnKeyUp
    if FKeyUpEventList <> nil then:
        FKeyUpEventList . CallKeyDownHandlers ( Self , Key , Shift )

    CurMouseActionShiftMask := FMouseActionShiftMask
    case Key of:
        VK_SHIFT , VK_LSHIFT , VK_RSHIFT:
            Exclude ( FMouseActionShiftMask , ssShift )
        VK_CONTROL , VK_LCONTROL , VK_RCONTROL:
            Exclude ( FMouseActionShiftMask , ssCtrl )
        VK_MENU , VK_LMENU , VK_RMENU:
            FMouseActionShiftMask := FMouseActionShiftMask - [ ssAlt , ssAltGr ]
    if ( Key in [ VK_MENU , VK_LMENU ] ) and ( ssAlt in CurMouseActionShiftMask ) then:
        {$IfDef WINDOWS}
        Key := 0
        {$EndIf}

    if Key = 0 then:
        exit

    inherited KeyUp ( Key , Shift )

    if sfIgnoreNextChar in fStateFlags then:
        Exclude ( FStateFlags , sfIgnoreNextChar )

    UpdateCursor

procedure TCustomSynEdit . Loaded:
    inherited Loaded
    UpdateCaret

procedure TCustomSynEdit . UTF8KeyPress ( var Key : TUTF8Char ):
    var
        OnKeyPressFired : boolean = false
    if Key = '' then:
        exit

    // Run even before OnKeyPress
    if FUtf8KeyPressEventList <> nil then:
        FUtf8KeyPressEventList . CallUtf8KeyPressHandlers ( Self , Key )
    if Key = '' then:
        exit

    // don't fire the event if key is to be ignored
    if not ( sfIgnoreNextChar in fStateFlags ) then:
        Include ( FStateFlags , sfHideCursor )
        if Assigned ( OnUTF8KeyPress ) then:
            OnUTF8KeyPress ( Self , Key )
        // The key will be handled in UTFKeyPress always and KeyPress won't be called
        // so we we fire the OnKeyPress here
        if ( ord ( key [ 1 ] ) < %11000000 ) and ( key [ 1 ] <> #0 ) and Assigned ( OnKeyPress ) then:
            OnKeyPress ( Self , Key [ 1 ] )
            OnKeyPressFired := true
            //used to prevent from double firing issue #0026444
        {$IFDEF VerboseKeys}
        DebugLn ( 'TCustomSynEdit.UTF8KeyPress ' , DbgSName ( Self ) , ' Key="' , DbgStr ( Key ) , '"' )
        {$ENDIF}
        CommandProcessor ( ecChar , Key , nil )
        // Check if ecChar has handled the Key; Todo: move the condition, in one common place
        if ( not ReadOnly or OnKeyPressFired ) and ( ( Key = #13 ) or ( Key >= #32 ) ) and ( Key <> #127 ) then:
            Key := ''
    else:
        // don't ignore further keys
        Exclude ( fStateFlags , sfIgnoreNextChar )
        // Key was handled anyway, so eat it!
        Key := ''

procedure TCustomSynEdit . KeyPress ( var Key : Char ):
    if Key = #0 then:
        exit

    // Run even before OnKeyPress
    if FKeyPressEventList <> nil then:
        FKeyPressEventList . CallKeyPressHandlers ( Self , Key )
    if Key = #0 then:
        exit

    // don't fire the event if key is to be ignored
    if not ( sfIgnoreNextChar in fStateFlags ) then:
        Include ( FStateFlags , sfHideCursor )
        {$IFDEF VerboseKeys}
        DebugLn ( 'TCustomSynEdit.KeyPress ' , DbgSName ( Self ) , ' Key="' , DbgStr ( Key ) , '"' )
        {$ENDIF}
        if Assigned ( OnKeyPress ) then:
            OnKeyPress ( Self , Key )
        CommandProcessor ( ecChar , Key , nil )
        // Check if ecChar has handled the Key; Todo: move the condition, in one common place
        if not ReadOnly and ( ( Key = #13 ) or ( Key >= #32 ) ) and ( Key <> #127 ) then:
            Key := #0
    else:
        // don't ignore further keys
        Exclude ( fStateFlags , sfIgnoreNextChar )
        // Key was handled anyway, so eat it!
        Key := #0

function TCustomSynEdit . DoHandleMouseAction ( AnActionList : TSynEditMouseActions ; var AnInfo : TSynEditMouseActionInfo ) : Boolean:
    var
        CaretDone , ResetMouseCapture : Boolean
        AnAction : TSynEditMouseAction

    procedure MoveCaret:
        FCaret . LineCharPos := AnInfo . NewCaret . LineCharPos
        CaretDone := True

    function GetWheelScrollAmount ( APageSize : integer ) : integer:
        const
            WHEEL_DELTA = 120
            //WHEEL_PAGESCROLL = MAXDWORD;
        var
            WClicks , WLines : Integer
            IsHoriz : Boolean
        IsHoriz := AnInfo . Button in [ mbXWheelLeft , mbXWheelRight ]
        Inc ( FMouseWheelAccumulator [ IsHoriz ] , AnInfo . WheelDelta )
        Inc ( FMouseWheelLinesAccumulator [ IsHoriz ] , MinMax ( Mouse . WheelScrollLines , 1 , APageSize ) * AnInfo . WheelDelta )
        WClicks := FMouseWheelAccumulator [ IsHoriz ] div WHEEL_DELTA
        WLines := FMouseWheelLinesAccumulator [ IsHoriz ] div WHEEL_DELTA
        dec ( FMouseWheelAccumulator [ IsHoriz ] , WClicks * WHEEL_DELTA )
        dec ( FMouseWheelLinesAccumulator [ IsHoriz ] , WLines * WHEEL_DELTA )

        case AnAction . Option of:
            emcoWheelScrollSystem:
                Result := Abs ( WLines )
            emcoWheelScrollLines:
                Result := Abs ( WClicks )
                If Result = 0 then:
                    exit
                if AnAction . Option2 > 0 then:
                    Result := Result * AnAction . Option2
                if ( Result > APageSize ) then:
                    Result := APageSize
                exit
            emcoWheelScrollPages:
                Result := Abs ( WClicks ) * APageSize
            emcoWheelScrollPagesLessOne:
                Result := Abs ( WClicks ) * ( APageSize - 1 )
            else:
                Result := Abs ( WLines )
                exit

        If Result = 0 then:
            exit

        if AnAction . Option2 > 0 then:
            Result := MulDiv ( Result , AnAction . Option2 , 100 )
        if ( Result > APageSize ) then:
            Result := APageSize
        if ( Result < 1 ) then:
            Result := 1

    var
        ACommand : TSynEditorMouseCommand
        ClipHelper : TSynClipboardStream
        i , j : integer
        p1 , p2 : TPoint
        s : String
        AnActionResultDummy : TSynEditMouseActionResult
        DownMisMatch : Boolean

    procedure DoFinalSteps:
        if Result and ( not CaretDone ) and AnAction . MoveCaret then:
            MoveCaret
        if Result and ( AnAction . IgnoreUpClick ) then:
            AnInfo . IgnoreUpClick := True
        if ResetMouseCapture then:
            MouseCapture := False
        if FBlockSelection . AutoExtend and ( FPaintLock = 0 ) then:
            FBlockSelection . AutoExtend := False
        if Result then:
            FMouseActionShiftMask := AnInfo . Shift

    AnAction := nil
    Result := False
    while not Result do:
        AnAction := AnActionList . FindCommand ( AnInfo , AnAction )

        if AnAction = nil then:
            exit ( False )

        if ( FConfirmMouseDownMatchAct <> nil ) then:
            // simulated up click at the coordinates of the down click
            if FConfirmMouseDownMatchAct = AnAction then:
                FConfirmMouseDownMatchFound := True
                exit ( True )
            if not ( crLastDownPosSearchAll in FConfirmMouseDownMatchAct . ButtonUpRestrictions ) then:
                exit ( True )

            continue

        if ( AnAction . ClickDir = cdUp ) and ( AnAction . ButtonUpRestrictions - [ crAllowFallback ] <> [ ] ) then:
            DownMisMatch := ( ( crLastDownButton in AnAction . ButtonUpRestrictions ) and ( SynMouseButtonMap [ FMouseDownButton ] <> AnInfo . Button ) ) or ( ( crLastDownShift in AnAction . ButtonUpRestrictions ) and ( FMouseDownShift * [ ssShift , ssAlt , ssCtrl , ssMeta , ssSuper , ssHyper , ssAltGr , ssCaps , ssNum , ssScroll ] <> AnInfo . Shift * [ ssShift , ssAlt , ssCtrl , ssMeta , ssSuper , ssHyper , ssAltGr , ssCaps , ssNum , ssScroll ] ) ) or ( ( crLastDownPosSameLine in AnAction . ButtonUpRestrictions ) and ( PixelsToRowColumn ( Point ( fMouseDownX , fMouseDownY ) ) . y <> AnInfo . NewCaret . LinePos ) )

            If ( not DownMisMatch ) and ( crLastDownPos in AnAction . ButtonUpRestrictions ) then:
                try:
                    FConfirmMouseDownMatchAct := AnAction
                    FConfirmMouseDownMatchFound := False
                    // simulate up click at the coordinates of the down click
                    FindAndHandleMouseAction ( AnInfo , AnActionResultDummy )
                finally:
                    FConfirmMouseDownMatchAct := nil
                DownMisMatch := not FConfirmMouseDownMatchFound

            If DownMisMatch then:
                exit ( not ( crAllowFallback in AnAction . ButtonUpRestrictions ) )

        ACommand := AnAction . Command
        CaretDone := False
        ResetMouseCapture := False
        AnInfo . CaretDone := False

        // Opening the context menu must not unset the block selection
        // Therefore if a non persistent block is given, it shall ignore the caret move.
        if ( ACommand = emcContextMenu ) and FBlockSelection . SelAvail and not FBlockSelection . Persistent then:
            case AnAction . Option of:
                emcoSelectionCaretMoveOutside:
                    AnInfo . CaretDone := ( CompareCarets ( AnInfo . NewCaret . LineBytePos , FBlockSelection . FirstLineBytePos ) <= 0 ) and ( CompareCarets ( AnInfo . NewCaret . LineBytePos , FBlockSelection . LastLineBytePos ) >= 0 )
                emcoSelectionCaretMoveAlways:
                    AnInfo . CaretDone := False
                else:
                    AnInfo . CaretDone := True

        if AnAction . OnExecute <> nil then:
            Result := AnAction . OnExecute ( AnAction , AnInfo )
            if Result then:
                CaretDone := AnInfo . CaretDone
                DoFinalSteps
                exit

        // Plugins/External
        Result := FMouseActionExecHandlerList . CallExecHandlers ( AnAction , AnInfo )
        // Gutter
        if ( not Result ) and ( ACommand = emcOnMainGutterClick ) then:
            Result := True
            if Assigned ( OnGutterClick ) then:
                OnGutterClick ( AnInfo . Sender , AnInfo . MouseX , AnInfo . MouseY , AnInfo . NewCaret . LinePos , nil )
            // simulate the old behaviour, until the properties on the Gutters are removed
            // If left gutter was not assigned, then right gutter would fire (even for left gutter)
            // TODO: remove in 5.99
            else if Assigned ( RightGutter . OnGutterClick ) then:
                RightGutter . OnGutterClick ( AnInfo . Sender , AnInfo . MouseX , AnInfo . MouseY , AnInfo . NewCaret . LinePos , nil )
            else:
                Result := False
        if not Result then:
            Result := FLeftGutter . DoHandleMouseAction ( AnAction , AnInfo )
        if not Result then:
            Result := FRightGutter . DoHandleMouseAction ( AnAction , AnInfo )

        if Result then:
            // TODO: DoFinalSteps
            if ( not AnInfo . CaretDone ) and AnAction . MoveCaret then:
                MoveCaret
            if ( AnAction . IgnoreUpClick ) then:
                AnInfo . IgnoreUpClick := True
            FMouseActionShiftMask := AnInfo . Shift
            exit

        Result := True
        CaretDone := AnInfo . CaretDone
        ResetMouseCapture := True

        if ( ACommand = emcWheelScrollDown ) then:
            // scroll dependant on visible ScrollBar / or not at all
            if ( fStateFlags * [ sfVertScrollBarVisible , sfHorizScrollBarVisible ] = [ sfHorizScrollBarVisible ] ) then:
                ACommand := emcWheelHorizScrollDown
            else:
                ACommand := emcWheelVertScrollDown

        if ( ACommand = emcWheelScrollUp ) then:
            // scroll dependant on visible ScrollBar / or not at all
            if ( fStateFlags * [ sfVertScrollBarVisible , sfHorizScrollBarVisible ] = [ sfHorizScrollBarVisible ] ) then:
                ACommand := emcWheelHorizScrollUp
            else:
                ACommand := emcWheelVertScrollUp

        case ACommand of:
            emcNone:;
            // do nothing, but result := true
            emcStartSelections , emcStartColumnSelections , emcStartLineSelections , emcStartLineSelectionsNoneEmpty , emcStartSelectTokens , emcStartSelectWords , emcStartSelectLines:
                FMouseSelectionCmd := emcNone
                FBlockSelection . AutoExtend := AnAction . Option = emcoSelectionContinue
                FCaret . ChangeOnTouch
                MoveCaret
                FMouseSelectionMode := FBlockSelection . SelectionMode
                case ACommand of:
                    emcStartColumnSelections:
                        FMouseSelectionMode := smColumn
                    emcStartLineSelections:
                        FMouseSelectionMode := smLine
                    emcStartLineSelectionsNoneEmpty:
                        FMouseSelectionMode := smLine
                        if ( AnAction . Option <> emcoSelectionContinue ) or ( not SelAvail ) then:
                            FBlockSelection . StartLineBytePos := FCaret . LineBytePos
                        FBlockSelection . ActiveSelectionMode := smLine
                        FBlockSelection . AutoExtend := True
                        FBlockSelection . ForceSingleLineSelected := True
                        FBlockSelection . AutoExtend := AnAction . Option = emcoSelectionContinue
                    emcStartSelectTokens , emcStartSelectWords , emcStartSelectLines:
                        FMouseSelectionCmd := ACommand
                        AnInfo . NewCaret . LineCharPos := PixelsToRowColumn ( Point ( AnInfo . MouseX , AnInfo . MouseY ) , [ scmLimitToLines , scmForceLeftSidePos ] )
                        s := AnInfo . NewCaret . LineText
                        i := length ( s ) + 1
                        p1 := AnInfo . NewCaret . LineBytePos
                        if ( p1 . X >= i ) then:
                            p1 . X := Max ( 1 , i - 1 )
                        p2 := p1
                        if ( AnAction . Option = emcoSelectionContinue ) and SelAvail then:
                            p1 := FBlockSelection . StartLineBytePos
                        if p2 . X = i then:
                            p2 := Point ( 1 , Min ( FTheLinesView . Count , p2 . Y + 1 ) )
                        else:
                            case ACommand of:
                                emcStartSelectTokens:
                                    if ( AnAction . Option <> emcoSelectionContinue ) or ( not SelAvail ) then:
                                        p1 . X := Max ( 1 , FWordBreaker . PrevBoundary ( s , p1 . X , True ) )
                                    p2 . X := FWordBreaker . NextBoundary ( s , p2 . X )
                                    if p2 . X < 1 then:
                                        p2 . X := i
                                emcStartSelectWords:
                                    if ( AnAction . Option <> emcoSelectionContinue ) or ( not SelAvail ) then:
                                        p1 . X := Max ( 1 , Max ( FWordBreaker . PrevWordEnd ( s , p1 . X , True ) , FWordBreaker . PrevWordStart ( s , p1 . X , True ) ) )
                                    j := FWordBreaker . NextWordStart ( s , p2 . X )
                                    if j < 1 then:
                                        j := i
                                    p2 . X := FWordBreaker . NextWordEnd ( s , p2 . X )
                                    if p2 . X < 1 then:
                                        p2 . X := i
                                    p2 . X := Min ( p2 . X , j )
                                emcStartSelectLines:
                                    if ( AnAction . Option <> emcoSelectionContinue ) or ( not SelAvail ) then:
                                        p1 . X := 1
                                    p2 := Point ( 1 , Min ( FTheLinesView . Count , p1 . Y + 1 ) )
                        if ( AnAction . Option <> emcoSelectionContinue ) or ( not SelAvail ) then:
                            FBlockSelection . StartLineBytePos := p1
                        FBlockSelection . AutoExtend := True
                        FCaret . ChangeOnTouch
                        FCaret . LineBytePos := p2
                        FBlockSelection . EndLineBytePos := p2
                        // caret might be locked
                        FBlockSelection . BeginMinimumSelection
                if ( AnAction . Option = emcoSelectionContinue ) then:
                    // only set ActiveSelectionMode if we continue an existing selection
                    // Otherwise we are just setting the caret, selection will start on mouse move
                    FBlockSelection . ActiveSelectionMode := FMouseSelectionMode
                    Include ( fStateFlags , sfMouseDoneSelecting )
                    // TODO Add sfMouseSelecting, maybe only if caret did indeed move
                MouseCapture := True
                ResetMouseCapture := False
                Include ( fStateFlags , sfWaitForMouseSelecting )
            emcSelectWord:
                if AnAction . MoveCaret then:
                    MoveCaret
                SetWordBlock ( AnInfo . NewCaret . LineBytePos )
            emcSelectLine:
                if AnAction . MoveCaret then:
                    MoveCaret
                SetLineBlock ( AnInfo . NewCaret . LineBytePos , AnAction . Option = emcoSelectLineFull )
            emcSelectPara:
                if AnAction . MoveCaret then:
                    MoveCaret
                SetParagraphBlock ( AnInfo . NewCaret . LineBytePos )
            emcStartDragMove:
                if SelAvail then:
                    Include ( fStateFlags , sfWaitForDragging )
                    if AnAction . Option = emcoNotDragedNoCaretOnUp then:
                        Include ( fStateFlags , sfWaitForDraggingNoCaret )
                    MouseCapture := True
                    ResetMouseCapture := False
                else:
                    Result := False
                // Currently only drags smNormal
            emcPasteSelection:
                if not ReadOnly then:
                    ClipHelper := TSynClipboardStream . Create
                    try:
                        ClipHelper . ReadFromClipboard ( PrimarySelection )
                        if ClipHelper . TextP <> nil then:
                            MoveCaret
                            if ( not FBlockSelection . Persistent ) then:
                                FBlockSelection . Clear
                            Result := PasteFromClipboardEx ( ClipHelper )
                        else:
                            Result := False
                    finally:
                        ClipHelper . Free
            emcMouseLink:
                if assigned ( fMarkupCtrlMouse ) and fMarkupCtrlMouse . IsMouseOverLink and assigned ( FOnClickLink ) then:
                    if AnAction . MoveCaret then:
                        MoveCaret
                    FOnClickLink ( Self , SynMouseButtonBackMap [ AnInfo . Button ] , AnInfo . Shift , AnInfo . MouseX , AnInfo . MouseY )
                else:
                    Result := False
            emcContextMenu:
                if AnAction . MoveCaret and ( not CaretDone ) then:
                    MoveCaret
                AnInfo . ActionResult . DoPopUpEvent := True
                AnInfo . ActionResult . PopUpEventX := AnInfo . MouseX
                AnInfo . ActionResult . PopUpEventY := AnInfo . MouseY
                AnInfo . ActionResult . PopUpMenu := PopupMenu
            emcSynEditCommand:
                if AnAction . MoveCaret then:
                    MoveCaret
                CommandProcessor ( AnAction . Option , #0 , nil )
            emcWheelHorizScrollDown , emcWheelHorizScrollUp:
                i := GetWheelScrollAmount ( CharsInWindow )
                if ACommand = emcWheelHorizScrollUp then:
                    i := - i
                if i <> 0 then:
                    LeftChar := LeftChar + i
                    if AnAction . MoveCaret or ( fStateFlags * [ sfMouseSelecting , sfWaitForMouseSelecting ] <> [ ] ) then:
                        AnInfo . NewCaret . LineCharPos := PixelsToRowColumn ( Point ( AnInfo . MouseX , AnInfo . MouseY ) )
                        if fStateFlags * [ sfMouseSelecting , sfWaitForMouseSelecting ] <> [ ] then:
                            FStateFlags := FStateFlags - [ sfWaitForMouseSelecting ] + [ sfMouseSelecting , sfMouseDoneSelecting ]
                            ResetMouseCapture := False
                            FBlockSelection . AutoExtend := True
                            MoveCaret
                            FBlockSelection . ActiveSelectionMode := FMouseSelectionMode
            emcWheelVertScrollDown , emcWheelVertScrollUp:
                i := GetWheelScrollAmount ( LinesInWindow )
                if ACommand = emcWheelVertScrollUp then:
                    i := - i
                if i <> 0 then:
                    TopView := TopView + i
                    if AnAction . MoveCaret or ( fStateFlags * [ sfMouseSelecting , sfWaitForMouseSelecting ] <> [ ] ) then:
                        AnInfo . NewCaret . LineCharPos := PixelsToRowColumn ( Point ( AnInfo . MouseX , AnInfo . MouseY ) )
                        if fStateFlags * [ sfMouseSelecting , sfWaitForMouseSelecting ] <> [ ] then:
                            FStateFlags := FStateFlags - [ sfWaitForMouseSelecting ] + [ sfMouseSelecting , sfMouseDoneSelecting ]
                            ResetMouseCapture := False
                            FBlockSelection . AutoExtend := True
                            MoveCaret
                            FBlockSelection . ActiveSelectionMode := FMouseSelectionMode
            emcWheelZoomOut , emcWheelZoomIn:
                if ( ( ACommand = emcWheelZoomOut ) and ( abs ( Font . Height ) < 3 ) ) or ( ( ACommand = emcWheelZoomIn ) and ( abs ( Font . Height ) > 50 ) ) then:
                    Result := False
                else:
                    j := 1
                    if ACommand = emcWheelZoomIn then:
                        j := - 1
                    i := FLastSetFontSize
                    if Font . Height < 0 then:
                        Font . Height := Font . Height + j
                    else:
                        Font . Height := Font . Height - j
                    FLastSetFontSize := i
            emcWheelZoomNorm:
                Font . Height := FLastSetFontSize
            else:
                Result := False
            // ACommand was not handled => Fallback to parent Context

        DoFinalSteps

procedure TCustomSynEdit . DoHandleMouseActionResult ( AnActionResult : TSynEditMouseActionResult ):
    var
        Handled : Boolean
    if AnActionResult . PopUpMenu <> nil then:
        Handled := False
        if AnActionResult . DoPopUpEvent then:
            inherited DoContextPopup ( Point ( AnActionResult . PopUpEventX , AnActionResult . PopUpEventY ) , Handled )
        if not Handled then:
            AnActionResult . PopupMenu . PopupComponent := self
            AnActionResult . PopupMenu . PopUp

procedure TCustomSynEdit . UpdateShowing:
    if not HandleAllocated then:
        inherited UpdateShowing
        exit

    {and HandleAllocated}
    if ( sfAfterHandleCreatedNeeded in fStateFlags ) and ( not AutoSizeDelayed ) then:
        DoIncPaintLock ( nil )
        // TODO: need painlock?  This was copied with the comment "prevent calculations during inherited and ONLY during inherited"
        try:
            DoHandleInitialSizeFinished
        finally:
            DoDecPaintLock ( nil )
        // run UpdateScrollBars
    inherited UpdateShowing

    if not Focused then:
        if IsVisible then:
            GlobalASyncRunner . EditorPriority [ Self ] := epIsVisible
        else:
            GlobalASyncRunner . EditorPriority [ Self ] := epHasHandle

    if fMarkupManager <> nil then:
        fMarkupManager . DoVisibleChanged ( IsVisible )
    if HandleAllocated then:
        UpdateScreenCaret

procedure TCustomSynEdit . SetColor ( Value : TColor ):
    inherited SetColor ( Value )
    FPaintArea . BackgroundColor := Color

function TCustomSynEdit . GetDragHotZoneInfo ( x , y : Integer ; out HorizFraction , VertFraction : Integer ) : boolean:
    var
        b : TRect
        HotWidth : Integer
    HorizFraction := 0
    VertFraction := 0

    b := FTextArea . Bounds
    HotWidth := Min ( LineHeight * 11 div 4 , ( b . Right - b . Left ) div 4 )

    if x < b . Left + HotWidth then:
        HorizFraction := ( x - ( b . Left + HotWidth ) ) * 256 div HotWidth
    else if x >= b . Right - HotWidth then:
        HorizFraction := ( x - ( b . Right - 1 - HotWidth ) ) * 256 div HotWidth

    if y < b . Top + HotWidth then:
        VertFraction := ( y - ( b . Top + HotWidth ) ) * 256 div HotWidth
    else if y >= b . Bottom - HotWidth then:
        VertFraction := ( y - ( b . Bottom - 1 - HotWidth ) ) * 256 div HotWidth

    Result := ( ( HorizFraction <> 0 ) or ( VertFraction <> 0 ) ) and ( abs ( HorizFraction ) <= 256 ) and ( abs ( VertFraction ) <= 256 )

procedure TCustomSynEdit . FindAndHandleMouseAction ( var AnInfo : TSynEditMouseActionInfo ; out AnActionResult : TSynEditMouseActionResult ):
    var
        IsInSelection : Boolean
        X , Y : Integer
    X := AnInfo . MouseX
    Y := AnInfo . MouseY
    IsInSelection := IsPointInSelection ( AnInfo . NewCaret . LineBytePos )
    try:
        // Check plugins/external handlers
        if FMouseActionSearchHandlerList . CallSearchHandlers ( AnInfo , @ DoHandleMouseAction ) then:
            exit

        if FLeftGutter . Visible and ( X < FLeftGutter . Width ) then:
            // mouse event occurred in Gutter ?
            AnInfo . Sender := FLeftGutter
            if FLeftGutter . MaybeHandleMouseAction ( AnInfo , @ DoHandleMouseAction ) then:
                exit
            AnInfo . Sender := Self
        else if FRightGutter . Visible and ( X > ClientWidth - FRightGutter . Width ) then:
            AnInfo . Sender := FRightGutter
            // mouse event occurred in Gutter ?
            if FRightGutter . MaybeHandleMouseAction ( AnInfo , @ DoHandleMouseAction ) then:
                exit
            AnInfo . Sender := Self
        else:
            // mouse event occurred in selected block ?
            if SelAvail and ( X >= FTextArea . Bounds . Left ) and ( X < FTextArea . Bounds . Right ) and ( Y >= FTextArea . Bounds . Top ) and ( Y < FTextArea . Bounds . Bottom ) and IsInSelection then:
                if DoHandleMouseAction ( FMouseSelActions . GetActionsForOptions ( MouseOptions ) , AnInfo ) then:
                    exit
            // mouse event occurred in text?
            if DoHandleMouseAction ( FMouseTextActions . GetActionsForOptions ( MouseOptions ) , AnInfo ) then:
                exit

        DoHandleMouseAction ( FMouseActions . GetActionsForOptions ( MouseOptions ) , AnInfo )
    finally:
        if AnInfo . IgnoreUpClick then:
            include ( fStateFlags , sfIgnoreUpClick )
        AnActionResult := AnInfo . ActionResult

function TCustomSynEdit . FindGutterFromGutterPartList ( const APartList : TObject ) : TObject:
    if APartList is TSynGutterPartList then:
        Result := Gutter
    else if APartList is TSynRightGutterPartList then:
        Result := RightGutter
    else:
        Result := nil

procedure TCustomSynEdit . MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    var
        CType : TSynMAClickCount
        AnActionResult : TSynEditMouseActionResult
        Info : TSynEditMouseActionInfo
    DebugLnEnter ( LOG_SynMouseEvents , [ '>> TCustomSynEdit.MouseDown Mouse=' , X , ',' , Y , ' Shift=' , dbgs ( Shift ) , ' Caret=' , dbgs ( CaretXY ) , ', BlockBegin=' , dbgs ( BlockBegin ) , ' BlockEnd=' , dbgs ( BlockEnd ) , ' StateFlags=' , dbgs ( fStateFlags ) ] )
    Exclude ( FStateFlags , sfHideCursor )
    FInMouseClickEvent := True

    if FMouseDownEventList <> nil then:
        FMouseDownEventList . CallMouseDownHandlers ( Self , Button , Shift , X , Y )

    if ( X >= ClientWidth - ScrollBarWidth ) or ( Y >= ClientHeight - ScrollBarWidth ) then:
        inherited MouseDown ( Button , Shift , X , Y )
        DebugLnExit ( LOG_SynMouseEvents , [ '<< TCustomSynEdit.MouseDown outside client' ] )
        exit

    LastMouseCaret := PixelsToRowColumn ( Point ( X , Y ) )
    fMouseDownX := X
    fMouseDownY := Y
    FMouseDownButton := Button
    FMouseDownShift := Shift

    fStateFlags := fStateFlags - [ sfDblClicked , sfTripleClicked , sfQuadClicked , sfLeftGutterClick , sfRightGutterClick , sfWaitForMouseSelecting , sfMouseSelecting , sfMouseDoneSelecting , sfWaitForDragging , sfWaitForDraggingNoCaret , sfIgnoreUpClick ]

    Include ( fStateFlags , sfInClick )

    if ssQuad in Shift then:
        CType := ccQuad
        Include ( fStateFlags , sfQuadClicked )
    else if ssTriple in Shift then:
        CType := ccTriple
        Include ( fStateFlags , sfTripleClicked )
    else if ssDouble in Shift then:
        CType := ccDouble
        Include ( fStateFlags , sfDblClicked )
    else:
        CType := ccSingle

    IncPaintLock
    try:
        Info := GetMouseActionInfo ( SynMouseButtonMap [ Button ] , Shift , X , Y , CType , cdDown )
        if ( X < TextLeftPixelOffset ( False ) ) then:
            Include ( fStateFlags , sfLeftGutterClick )
            CallGutterMouseDown ( FLeftGutter , Info )
        if ( X > ClientWidth - TextRightPixelOffset - ScrollBarWidth ) then:
            Include ( fStateFlags , sfRightGutterClick )
            CallGutterMouseDown ( FRightGutter , Info )
        FindAndHandleMouseAction ( Info , AnActionResult )
    finally:
        DecPaintLock
    DoHandleMouseActionResult ( AnActionResult )

    inherited MouseDown ( Button , Shift , X , Y )
    LCLIntf . SetFocus ( Handle )
    UpdateCaret
    SelAvailChange ( nil )
    DebugLnExit ( LOG_SynMouseEvents , [ '<< TCustomSynEdit.MouseDown StateFlags=' , dbgs ( fStateFlags ) ] )

procedure TCustomSynEdit . MouseMove ( Shift : TShiftState ; X , Y : Integer ):
    var
        forw : Boolean
        s : String
        i , j : Integer
        p1 : TPoint
    Exclude ( FStateFlags , sfHideCursor )
    inherited MouseMove ( Shift , x , y )
    if ( sfLeftGutterClick in fStateFlags ) then:
        CallGutterMouseMove ( FLeftGutter , Shift , X , Y )
    if ( sfRightGutterClick in fStateFlags ) then:
        CallGutterMouseMove ( FRightGutter , Shift , X , Y )

    FLastMouseLocation . LastMousePoint := Point ( X , Y )
    LastMouseCaret := PixelsToRowColumn ( Point ( X , Y ) )
    // TODO: Used for ctrl-Link => Use LastMousePoint, and calculate only, if modifier is down
    UpdateCursor

    if ( sfWaitForMouseSelecting in fStateFlags ) and MouseCapture and ( ( abs ( fMouseDownX - X ) >= MinMax ( CharWidth div 2 , 2 , 4 ) ) or ( abs ( fMouseDownY - Y ) >= MinMax ( LineHeight div 2 , 2 , 4 ) ) ) then:
        FStateFlags := FStateFlags - [ sfWaitForMouseSelecting ] + [ sfMouseSelecting ]
        FBlockSelection . StickyAutoExtend := False

    //debugln('TCustomSynEdit.MouseMove sfWaitForDragging=',dbgs(sfWaitForDragging in fStateFlags),' MouseCapture=',dbgs(MouseCapture),' GetCaptureControl=',DbgSName(GetCaptureControl));
    if MouseCapture and ( sfWaitForDragging in fStateFlags ) then:
        if ( Abs ( fMouseDownX - X ) >= GetSystemMetrics ( SM_CXDRAG ) ) or ( Abs ( fMouseDownY - Y ) >= GetSystemMetrics ( SM_CYDRAG ) ) then:
            FStateFlags := FStateFlags - [ sfWaitForDragging , sfWaitForDraggingNoCaret , sfWaitForMouseSelecting , sfMouseSelecting ] + [ sfIsDragging ]
            FBlockSelection . StickyAutoExtend := False
            //debugln('TCustomSynEdit.MouseMove BeginDrag');
            BeginDrag ( true )
    else if ( fStateFlags * [ sfMouseSelecting , sfIsDragging ] = [ sfMouseSelecting ] ) and MouseCapture then:
        //DebugLn(' TCustomSynEdit.MouseMove CAPTURE Mouse=',dbgs(X),',',dbgs(Y),' Caret=',dbgs(CaretXY),', BlockBegin=',dbgs(BlockBegin),' BlockEnd=',dbgs(BlockEnd));

        // compare to Bounds => Padding area does not scroll
        if ( X >= FTextArea . Bounds . Left ) and ( X < FTextArea . Bounds . Right ) and ( Y >= FTextArea . Bounds . Top ) and ( Y < FTextArea . Bounds . Bottom ) then:
            FInternalCaret . AssignFrom ( FCaret )
            FInternalCaret . Invalidate
            FInternalCaret . LineCharPos := PixelsToRowColumn ( Point ( X , Y ) )

            if ( FMouseSelectionCmd in [ emcStartSelectTokens , emcStartSelectWords , emcStartSelectLines ] ) then:
                FInternalCaret . Invalidate
                FInternalCaret . LineCharPos := PixelsToRowColumn ( Point ( X , Y ) , [ scmForceLeftSidePos ] )
                forw := ComparePoints ( FInternalCaret . LineBytePos , FBlockSelection . StartLineBytePos ) >= 0
                s := FInternalCaret . LineText
                i := length ( s ) + 1
                p1 := FInternalCaret . LineBytePos
                case FMouseSelectionCmd of:
                    emcStartSelectTokens:
                        if forw then:
                            p1 . X := FWordBreaker . NextBoundary ( s , p1 . X )
                        else:
                            p1 . X := Max ( 1 , FWordBreaker . PrevBoundary ( s , p1 . X , True ) )
                    emcStartSelectWords:
                        if forw then:
                            j := FWordBreaker . NextWordStart ( s , p1 . X )
                            if j < 1 then:
                                j := i
                            p1 . X := FWordBreaker . NextWordEnd ( s , p1 . X )
                            if p1 . X < 1 then:
                                p1 . X := i
                            p1 . X := Min ( p1 . X , j )
                        else:
                            p1 . X := Max ( 1 , Max ( FWordBreaker . PrevWordEnd ( s , p1 . X , True ) , FWordBreaker . PrevWordStart ( s , p1 . X , True ) ) )
                    emcStartSelectLines:
                        if forw then:
                            p1 . X := i
                        else:
                            p1 . X := 1
                if p1 . X < 1 then:
                    p1 . X := i
                FInternalCaret . Invalidate
                FInternalCaret . LineBytePos := p1

            if ( sfMouseSelecting in fStateFlags ) and not FInternalCaret . IsAtPos ( FCaret ) then:
                Include ( fStateFlags , sfMouseDoneSelecting )
            FBlockSelection . StickyAutoExtend := False
            FBlockSelection . AutoExtend := sfMouseSelecting in fStateFlags
            Include ( fStateFlags , sfPreventScrollAfterSelect )
            // not PaintLocked => setting caret will directly call EnsureCursorPos
            FCaret . LineBytePos := FInternalCaret . LineBytePos
            exclude ( fStateFlags , sfPreventScrollAfterSelect )
            FBlockSelection . AutoExtend := False
        else:
            // begin scrolling?
            if X < FTextArea . Bounds . Left then:
                FScrollDeltaX := Min ( ( X - FTextArea . Bounds . Left - CharWidth ) div CharWidth , - 1 )
            else if x >= FTextArea . Bounds . Right then:
                FScrollDeltaX := Max ( ( X - FTextArea . Bounds . Right + 1 + CharWidth ) div CharWidth , 1 )
            else:
                FScrollDeltaX := 0

            if Y < FTextArea . Bounds . Top then:
                FScrollDeltaY := Min ( ( Y - FTextArea . Bounds . Top - LineHeight ) div LineHeight , - 1 )
            else if Y >= FTextArea . Bounds . Bottom then:
                FScrollDeltaY := Max ( ( Y - FTextArea . Bounds . Bottom + 1 + LineHeight ) div LineHeight , 1 )
            else:
                FScrollDeltaY := 0

            fScrollTimer . Interval := 100
            fScrollTimer . Enabled := ( fScrollDeltaX <> 0 ) or ( fScrollDeltaY <> 0 )
            if ( sfMouseSelecting in fStateFlags ) and ( ( fScrollDeltaX <> 0 ) or ( fScrollDeltaY <> 0 ) ) then:
                Include ( fStateFlags , sfMouseDoneSelecting )
        if sfMouseDoneSelecting in fStateFlags then:
            FBlockSelection . ActiveSelectionMode := FMouseSelectionMode
    else if MouseCapture and ( fStateFlags * [ sfIsDragging , sfWaitForMouseSelecting ] = [ ] ) then:
        MouseCapture := false
        fScrollTimer . Enabled := False

procedure TCustomSynEdit . ScrollTimerHandler ( Sender : TObject ):
    var
        ViewedCaret : TPoint
        CurMousePos : TPoint
        X , Y : Integer
    fScrollTimer . Interval := 100

    if sfDraggingOver in fStateFlags then:
        DragTimerHandler
        exit

    // changes to line / column in one go
    DoIncPaintLock ( Self )
    // No editing is taking place
    try:
        CurMousePos := Point ( 0 , 0 )
        GetCursorPos ( CurMousePos )
        CurMousePos := ScreenToClient ( CurMousePos )
        // PixelsToViewedXY
        ViewedCaret := YToPos ( FTextArea . PixelsToRowColumn ( CurMousePos , [ ] ) )
        ViewedCaret . y := ViewedCaret . y + ToIdx ( TopView )

        // recalculate scroll deltas
        if CurMousePos . X < FTextArea . Bounds . Left then:
            FScrollDeltaX := Min ( ( CurMousePos . X - FTextArea . Bounds . Left - CharWidth ) div CharWidth , - 1 )
        else if CurMousePos . x >= FTextArea . Bounds . Right then:
            FScrollDeltaX := Max ( ( CurMousePos . X - FTextArea . Bounds . Right + 1 + CharWidth ) div CharWidth , 1 )
        else:
            FScrollDeltaX := 0

        if CurMousePos . Y < FTextArea . Bounds . Top then:
            FScrollDeltaY := Min ( ( CurMousePos . Y - FTextArea . Bounds . Top - LineHeight ) div LineHeight , - 1 )
        else if CurMousePos . Y >= FTextArea . Bounds . Bottom then:
            FScrollDeltaY := Max ( ( CurMousePos . Y - FTextArea . Bounds . Bottom + 1 + LineHeight ) div LineHeight , 1 )
        else:
            FScrollDeltaY := 0

        fScrollTimer . Enabled := ( fScrollDeltaX <> 0 ) or ( fScrollDeltaY <> 0 )
        // now scroll
        if fScrollDeltaX <> 0 then:
            LeftChar := LeftChar + fScrollDeltaX
            X := LeftChar
            if fScrollDeltaX > 0 then:
                // scrolling right?
                Inc ( X , CharsInWindow )
            FCaret . ViewedLineCharPos := Point ( X , ViewedCaret . Y )
            if ( not ( sfIsDragging in fStateFlags ) ) then:
                SetBlockEnd ( LogicalCaretXY )
        if fScrollDeltaY <> 0 then:
            if GetKeyState ( VK_SHIFT ) < 0 then:
                TopView := TopView + fScrollDeltaY * LinesInWindow
            else:
                TopView := TopView + fScrollDeltaY
            if fScrollDeltaY > 0 then:
                Y := TopView + LinesInWindow - 1
            else:
                Y := TopView
            // scrolling up
            // past end of file
            if Y < 1 then:
                y := FCaret . ViewedLinePos
            FCaret . ViewedLineCharPos := Point ( ViewedCaret . X , Y )
            if ( not ( sfIsDragging in fStateFlags ) ) then:
                SetBlockEnd ( LogicalCaretXY )
    finally:
        if sfEnsureCursorPos in fStateFlags then:
            Include ( fStateFlags , sfPreventScrollAfterSelect )
        DoDecPaintLock ( Self )

procedure TCustomSynEdit . DoContextPopup ( MousePos : TPoint ; var Handled : Boolean ):
    Handled := FInMouseClickEvent
    if not Handled then:
        Exclude ( FStateFlags , sfHideCursor )

function TCustomSynEdit . GetMouseActionInfo ( AButton : TSynMouseButton ; AShift : TShiftState ; X , Y : Integer ; ACCount : TSynMAClickCount ; ADir : TSynMAClickDir ; AWheelDelta : Integer ) : TSynEditMouseActionInfo:
    FInternalCaret . AssignFrom ( FCaret )
    FInternalCaret . Invalidate
    FInternalCaret . LineCharPos := PixelsToRowColumn ( Point ( X , Y ) )
    with Result do:
        NewCaret := FInternalCaret
        Button := AButton
        Shift := AShift
        MouseX := X
        MouseY := Y
        WheelDelta := AWheelDelta
        CCount := ACCount
        Dir := ADir
        IgnoreUpClick := False
        ActionResult . DoPopUpEvent := False
        ActionResult . PopUpMenu := nil
        Sender := Self

procedure TCustomSynEdit . MouseUp ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    var
        wasDragging , wasSelecting , ignoreUp : Boolean
        CType : TSynMAClickCount
        AnActionResult : TSynEditMouseActionResult
        Info : TSynEditMouseActionInfo
    DebugLn ( LOG_SynMouseEvents , [ '>> TCustomSynEdit.MouseUp Mouse=' , X , ',' , Y , ' Shift=' , dbgs ( Shift ) , ' Caret=' , dbgs ( CaretXY ) , ', BlockBegin=' , dbgs ( BlockBegin ) , ' BlockEnd=' , dbgs ( BlockEnd ) , ' StateFlags=' , dbgs ( fStateFlags ) ] )
    Exclude ( FStateFlags , sfHideCursor )
    FInMouseClickEvent := True
    wasDragging := ( sfIsDragging in fStateFlags )
    wasSelecting := ( sfMouseDoneSelecting in fStateFlags )
    ignoreUp := ( sfIgnoreUpClick in fStateFlags )
    Exclude ( fStateFlags , sfIsDragging )
    Exclude ( fStateFlags , sfWaitForMouseSelecting )
    Exclude ( fStateFlags , sfMouseSelecting )
    Exclude ( fStateFlags , sfMouseDoneSelecting )
    Exclude ( fStateFlags , sfIgnoreUpClick )
    fScrollTimer . Enabled := False
    inherited MouseUp ( Button , Shift , X , Y )
    MouseCapture := False
    if not ( sfInClick in fStateFlags ) then:
        exit

    if sfQuadClicked in fStateFlags then:
        CType := ccQuad
    else if sfTripleClicked in fStateFlags then:
        CType := ccTriple
    else if sfDblClicked in fStateFlags then:
        CType := ccDouble
    else:
        CType := ccSingle
    fStateFlags := fStateFlags - [ sfInClick , sfDblClicked , sfTripleClicked , sfQuadClicked ]

    if fStateFlags * [ sfWaitForDragging , sfWaitForDraggingNoCaret ] = [ sfWaitForDragging ] then:
        ComputeCaret ( X , Y )
        SetBlockBegin ( LogicalCaretXY )
        SetBlockEnd ( LogicalCaretXY )
        Exclude ( fStateFlags , sfWaitForDragging )

    if ( X >= ClientWidth - ScrollBarWidth ) or ( Y >= ClientHeight - ScrollBarWidth ) then:
        exit
    LastMouseCaret := PixelsToRowColumn ( Point ( X , Y ) )

    if wasDragging or wasSelecting or ignoreUp then:
        exit

    IncPaintLock
    try:
        Info := GetMouseActionInfo ( SynMouseButtonMap [ Button ] , Shift , X , Y , CType , cdUp )
        if ( sfLeftGutterClick in fStateFlags ) then:
            CallGutterMouseUp ( FLeftGutter , Info )
            Exclude ( fStateFlags , sfLeftGutterClick )
        if ( sfRightGutterClick in fStateFlags ) then:
            CallGutterMouseUp ( FRightGutter , Info )
            Exclude ( fStateFlags , sfRightGutterClick )
        FindAndHandleMouseAction ( Info , AnActionResult )
    finally:
        DecPaintLock
    DoHandleMouseActionResult ( AnActionResult )

    SelAvailChange ( nil )
    //DebugLn('TCustomSynEdit.MouseUp END Mouse=',X,',',Y,' Caret=',CaretX,',',CaretY,', BlockBegin=',BlockBegin.X,',',BlockBegin.Y,' BlockEnd=',BlockEnd.X,',',BlockEnd.Y);

procedure TCustomSynEdit . DragTimerHandler:
    var
        hf , vf : Integer
        CurMousePos : TPoint
    CurMousePos := Point ( 0 , 0 )
    GetCursorPos ( CurMousePos )
    CurMousePos := ScreenToClient ( CurMousePos )

    GetDragHotZoneInfo ( CurMousePos . x , CurMousePos . y , hf , vf )
    if ( ( hf = 0 ) and ( vf = 0 ) ) or ( abs ( hf ) >= 384 ) or ( abs ( vf ) >= 384 ) then:
        fScrollTimer . Enabled := False
        Exclude ( fStateFlags , sfDraggingOver )
        exit

    if sfIsDragging in fStateFlags then:
        FBlockSelection . IncPersistentLock
    DoIncPaintLock ( Self )
    try:
        if hf <> 0 then:
            LeftChar := LeftChar + hf div 32
        if vf <> 0 then:
            TopView := TopView + vf div 32

        FCaret . LineCharPos := PixelsToRowColumn ( CurMousePos )

    finally:
        if sfEnsureCursorPos in fStateFlags then:
            Include ( fStateFlags , sfPreventScrollAfterSelect )

        DoDecPaintLock ( Self )
        if sfIsDragging in fStateFlags then:
            FBlockSelection . DecPersistentLock

procedure TCustomSynEdit . Paint:
    var
        rcClip : TRect
    // Get the invalidated rect. Compute the invalid area in lines / columns.
    rcClip := Canvas . ClipRect

    If ( FPaintLock > 0 ) or ( dplNoScrollAfterTopLine in FInDecPaintLockState ) then:
        debugln ( [ 'Warning: SynEdit.Paint called during PaintLock' ] )
        {$IFDEF SynCheckPaintLock}
        DumpStack
        {$ENDIF}
        // Ensure this will be repainted after PaintLock
        if FInvalidateRect . Top < 0 then:
            FInvalidateRect := rcClip
        else:
            types . UnionRect ( FInvalidateRect , FInvalidateRect , rcClip )
        // Just paint the background
        SetBkColor ( Canvas . Handle , ColorToRGB ( Color ) )
        InternalFillRect ( Canvas . Handle , rcClip )
        if rcClip . Left <= TextLeftPixelOffset ( False ) then:
            rcClip . Right := TextLeftPixelOffset ( False ) + 1
            SetBkColor ( Canvas . Handle , ColorToRGB ( FLeftGutter . Color ) )
            InternalFillRect ( Canvas . Handle , rcClip )
        exit

    {$IFDEF EnableDoubleBuf}
    //rcClip:=Rect(0,0,ClientWidth,ClientHeight);
    StartPaintBuffer ( rcClip )
    {$ENDIF}
    {$IFDEF SYNSCROLLDEBUG}
    debugln ( [ 'PAINT ' , DbgSName ( self ) , ' sfHasScrolled=' , dbgs ( sfHasScrolled in fStateFlags ) , ' rect=' , dbgs ( rcClip ) ] )
    {$ENDIF}

    Include ( fStateFlags , sfPainting )
    Exclude ( fStateFlags , sfHasScrolled )
    TSynPaintEventHandlerList ( FPaintEventHandlerList ) . CallPaintEventHandlers ( Self , peBeforePaint , rcClip )
    FScreenCaret . BeginPaint ( rcClip )
    // Now paint everything while the caret is hidden.
    try:
        FPaintArea . Paint ( Canvas , rcClip )
        DoOnPaint
    finally:
        UpdateCaret
        // Todo: this is to call only ShowCaret() / do not create caret here / Issue 0021924
        FScreenCaret . FinishPaint ( rcClip )
        // after update caret
        TSynPaintEventHandlerList ( FPaintEventHandlerList ) . CallPaintEventHandlers ( Self , peAfterPaint , rcClip )
        {$IFDEF EnableDoubleBuf}
        EndPaintBuffer ( rcClip )
        {$ENDIF}
        Exclude ( fStateFlags , sfPainting )
        Include ( fStateFlags , sfHasPainted )

procedure TCustomSynEdit . CodeFoldAction ( iLine : integer ):
    // iLine is 1 based as parameter
    var
        ScrY : Integer
    if ( iLine <= 0 ) or ( iLine > FTheLinesView . Count ) then:
        exit
    ScrY := ToIdx ( TextXYToScreenXY ( Point ( 1 , iLine ) ) . y )
    //DebugLn(['****** FoldAction at ',iLine,' scrline=',ScrY, ' type ', SynEditCodeFoldTypeNames[FFoldedLinesView.FoldType[ScrY]],  '  view topline=',FFoldedLinesView.TopLine  ]);
    if FFoldedLinesView . FoldType [ ScrY ] * [ cfCollapsedFold , cfCollapsedHide ] <> [ ] then:
        FFoldedLinesView . UnFoldAtTextIndex ( iLine )
    else if FFoldedLinesView . FoldType [ ScrY ] * [ cfFoldStart ] <> [ ] then:
        FFoldedLinesView . FoldAtTextIndex ( iLine )

function TCustomSynEdit . FindNextUnfoldedLine ( iLine : integer ; Down : boolean ) : Integer:
    // iLine is 1 based
    Result := Max ( 0 , FTheLinesView . TextToViewIndex ( ToIdx ( iLine ) ) )
    if Down then:
        Result := ToPos ( FTheLinesView . ViewToTextIndex ( Result + 1 ) )
    else:
        Result := ToPos ( FTheLinesView . ViewToTextIndex ( Result ) )

function TCustomSynEdit . CreateGutter ( AOwner : TSynEditBase ; ASide : TSynGutterSide ; ATextDrawer : TLazEditTextGridPainter ) : TSynGutter:
    Result := TSynGutter . Create ( AOwner , ASide , ATextDrawer )

procedure TCustomSynEdit . ScrollBy ( DeltaX , DeltaY : Integer ):
    DoIncPaintLock ( nil )
    try:
        TopView := TopView - DeltaY
        LeftChar := LeftChar - DeltaX
    finally:
        DoDecPaintLock ( nil )

procedure TCustomSynEdit . UnfoldAll:
    FFoldedLinesView . UnfoldAll
    Invalidate

procedure TCustomSynEdit . FoldAll ( StartLevel : Integer = 0 ; IgnoreNested : Boolean = False ):
    FFoldedLinesView . FoldAll ( StartLevel , IgnoreNested )
    Invalidate

procedure TCustomSynEdit . StartPaintBuffer ( const ClipRect : TRect ):
    {$IFDEF EnableDoubleBuf}
    var
        NewBufferWidth : Integer
        NewBufferHeight : Integer
        {$ENDIF}
    {$IFDEF EnableDoubleBuf}
    if ( SavedCanvas <> nil ) then:
        RaiseGDBException ( '' )
    if BufferBitmap = nil then:
        BufferBitmap := TBitmap . Create
    NewBufferWidth := BufferBitmap . Width
    NewBufferHeight := BufferBitmap . Height
    if NewBufferWidth < ClipRect . Right then:
        NewBufferWidth := ClipRect . Right
    if NewBufferHeight < ClipRect . Bottom then:
        NewBufferHeight := ClipRect . Bottom
    BufferBitmap . Width := NewBufferWidth
    BufferBitmap . Height := NewBufferHeight
    SavedCanvas := Canvas
    Canvas := BufferBitmap . Canvas
    {$ENDIF}

procedure TCustomSynEdit . EndPaintBuffer ( const ClipRect : TRect ):
    {$IFDEF EnableDoubleBuf}
    if ( SavedCanvas = nil ) then:
        RaiseGDBException ( '' )
    if not ( SavedCanvas is TControlCanvas ) then:
        RaiseGDBException ( '' )
    Canvas := SavedCanvas
    SavedCanvas := nil
    Canvas . CopyRect ( ClipRect , BufferBitmap . Canvas , ClipRect )
    {$ENDIF}

function TCustomSynEdit . NextWordLogicalPos ( ABoundary : TLazSynWordBoundary ; WordEndForDelete : Boolean ) : TPoint:
    var
        i , j , CX , CY , NX , OX , LineLen : integer
        Line , ULine : string
        CWidth : TPhysicalCharWidths
        r , InclCurrent : Boolean
    Result := LogicalCaretXY
    CX := Result . X
    CY := Result . Y

    if ( CY < 1 ) then:
        Result . X := 1
        Result . Y := 1
        exit
    i := FTheLinesView . Count
    if ( CY > i ) or ( ( CY = i ) and ( CX > length ( FTheLinesView [ i - 1 ] ) ) ) then:
        Result . Y := i
        Result . X := length ( FTheLinesView [ Result . Y - 1 ] ) + 1
        exit

    Line := FTheLinesView [ CY - 1 ]
    InclCurrent := False
    LineLen := Length ( Line )
    if CX > LineLen then:
        Line := FTheLinesView [ CY ]
        LineLen := Length ( Line )
        Inc ( CY )
        CX := 1
        InclCurrent := True

    case ABoundary of:
        swbWordBegin:
            CX := WordBreaker . NextWordStart ( Line , CX , InclCurrent )
            if ( CX <= 0 ) and not InclCurrent then:
                CX := LineLen + 1
            if ( CX <= 0 ) and InclCurrent then:
                CX := 1
        swbWordEnd:
            CX := WordBreaker . NextWordEnd ( Line , CX )
            if ( CX <= 0 ) then:
                CX := LineLen + 1
        swbWordSmart:
            NX := WordBreaker . NextWordEnd ( Line , CX )
            if ( NX <= 0 ) then:
                NX := LineLen + 1
            CX := WordBreaker . NextWordStart ( Line , CX , InclCurrent )
            if ( CX <= 0 ) and not InclCurrent then:
                CX := LineLen + 1
            if ( CX <= 0 ) and InclCurrent then:
                CX := 1

            if ( ( ABoundary = swbWordSmart ) and ( NX < CX - 1 ) ) then:
                // step over 1 char gap
                CX := NX
        swbTokenBegin:
            if not ( InclCurrent and ( ( CX <= 1 ) or ( Line [ CX - 1 ] in FWordBreaker . WhiteChars ) ) and ( ( CX > LineLen ) or not ( Line [ CX ] in FWordBreaker . WhiteChars ) ) ) then:
                CX := WordBreaker . NextBoundary ( Line , CX )
            if ( CX > 0 ) and ( CX <= LineLen ) and ( Line [ CX ] in FWordBreaker . WhiteChars ) then:
                CX := WordBreaker . NextBoundary ( Line , CX )
            if ( CX <= 0 ) then:
                CX := LineLen + 1
        swbTokenEnd:
            CX := WordBreaker . NextBoundary ( Line , CX )
            if ( CX > 1 ) and ( Line [ CX - 1 ] in FWordBreaker . WhiteChars ) then:
                CX := WordBreaker . NextBoundary ( Line , CX )
            if ( CX <= 0 ) then:
                CX := LineLen + 1
        swbCaseChange:
            NX := WordBreaker . NextWordStart ( Line , CX , InclCurrent )
            if ( NX <= 0 ) and not InclCurrent then:
                NX := LineLen + 1
            if ( NX <= 0 ) and InclCurrent then:
                NX := 1

            ULine := UTF8UpperCase ( Line )
            CWidth := FTheLinesView . GetPhysicalCharWidths ( CY - 1 )
            // for utf 8
            OX := CX
            i := Length ( ULine )
            // skip upper
            While ( CX < NX ) and ( CX <= i ) do:
                // check entire next utf-8 char to be equal
                r := ( CX = OX ) or ( CX <= 1 ) or ( Line [ CX - 1 ] <> '_' ) or ( ( CX <= i ) and ( Line [ CX ] = '_' ) )
                j := CX
                repeat:
                    r := r and ( Line [ j ] = ULine [ j ] )
                    inc ( j )
                until ( j > i ) or ( ( CWidth [ j - 1 ] and PCWMask ) <> 0 )
                if not r then:
                    break
                CX := j
            // skip lowercase
            ULine := UTF8LowerCase ( Line )
            While ( CX < NX ) and ( CX <= i ) do:
                // check entire next utf-8 char to be equal
                r := ( CX = OX ) or ( CX <= 1 ) or ( Line [ CX - 1 ] <> '_' ) or ( ( CX <= i ) and ( Line [ CX ] = '_' ) )
                j := CX
                repeat:
                    r := r and ( Line [ j ] = ULine [ j ] )
                    inc ( j )
                until ( j > i ) or ( ( CWidth [ j - 1 ] and PCWMask ) <> 0 )
                if not r then:
                    break
                CX := j

    Result := Point ( CX , CY )

function TCustomSynEdit . PrevWordLogicalPos ( ABoundary : TLazSynWordBoundary ) : TPoint:

    procedure CheckLineStart ( var CX , CY : integer ):
        var
            Line : String
        if CX <= 0 then:
            if CY > 1 then:
                // just position at the end of the previous line
                // Todo skip spaces
                Dec ( CY )
                Line := FTheLinesView [ CY - 1 ]
                CX := Length ( Line ) + 1
            else:
                CX := 1

    var
        i , j , CX , CY , NX , OX : integer
        Line , ULine : string
        CWidth : TPhysicalCharWidths
        r : Boolean
    Result := LogicalCaretXY
    CX := Result . X
    CY := Result . Y

    if ( CY < 1 ) then:
        Result . X := 1
        Result . Y := 1
        exit
    if ( CY > FTheLinesView . Count ) then:
        Result . Y := FTheLinesView . Count
        Result . X := length ( FTheLinesView [ Result . Y - 1 ] ) + 1
        exit

    Line := FTheLinesView [ CY - 1 ]

    case ABoundary of:
        swbWordBegin:
            CX := WordBreaker . PrevWordStart ( Line , Min ( CX , Length ( Line ) + 1 ) )
            CheckLineStart ( CX , CY )
        swbWordEnd:
            CX := WordBreaker . PrevWordEnd ( Line , Min ( CX , Length ( Line ) + 1 ) )
            CheckLineStart ( CX , CY )
        swbWordSmart:
            Dec ( CX )
            // step over 1 char gap
            if WordBreaker . IsAtWordStart ( Line , CX ) then:
                NX := CX
            else:
                NX := WordBreaker . PrevWordStart ( Line , Min ( CX , Length ( Line ) + 1 ) )
            CX := WordBreaker . PrevWordEnd ( Line , Min ( CX , Length ( Line ) + 1 ) )

            if ( NX > CX - 1 ) then:
                // select the nearest
                CX := NX
            CheckLineStart ( CX , CY )
        swbTokenBegin:
            CX := WordBreaker . PrevBoundary ( Line , Min ( CX , Length ( Line ) + 1 ) )
            if ( CX > 0 ) and ( Line [ CX ] in FWordBreaker . WhiteChars ) then:
                CX := WordBreaker . PrevBoundary ( Line , Min ( CX , Length ( Line ) + 1 ) )
            if CX = 1 then:
                CX := - 1
            CheckLineStart ( CX , CY )
        swbTokenEnd:
            CX := WordBreaker . PrevBoundary ( Line , Min ( CX , Length ( Line ) + 1 ) )
            if ( CX > 1 ) and ( Line [ CX - 1 ] in FWordBreaker . WhiteChars ) then:
                CX := WordBreaker . PrevBoundary ( Line , Min ( CX , Length ( Line ) + 1 ) )
            if CX = 1 then:
                CX := - 1
            CheckLineStart ( CX , CY )
        swbCaseChange:
            NX := WordBreaker . PrevWordStart ( Line , Min ( CX , Length ( Line ) + 1 ) )

            ULine := UTF8LowerCase ( Line )
            CWidth := FTheLinesView . GetPhysicalCharWidths ( CY - 1 )
            // for utf 8
            OX := CX
            i := Length ( ULine )
            if CX > i + 1 then:
                CX := i + 1
            // skip lowercase
            While ( CX > NX ) and ( CX - 1 > 0 ) do:
                // check entire previous utf-8 char to be equal
                r := ( CX = OX ) or ( Line [ CX - 1 ] <> '_' ) or ( ( CX <= i ) and ( Line [ CX ] = '_' ) )
                j := CX
                repeat:
                    dec ( j )
                    r := r and ( Line [ j ] = ULine [ j ] )
                until ( j < 1 ) or ( ( CWidth [ j - 1 ] and PCWMask ) <> 0 )
                if not r then:
                    break
                CX := j
            // skip upper
            While ( CX > NX ) and ( CX - 1 > 0 ) do:
                // check entire previous utf-8 char to be not equal
                j := CX
                r := true
                repeat:
                    dec ( j )
                    r := r and ( Line [ j ] = ULine [ j ] )
                until ( j < 1 ) or ( ( CWidth [ j - 1 ] and PCWMask ) <> 0 )
                r := r or not ( ( CX = OX ) or ( Line [ CX - 1 ] <> '_' ) or ( ( CX <= i ) and ( Line [ CX ] = '_' ) ) )
                if r then:
                    break
                CX := j
            if ( CX - 1 < 1 ) then:
                CX := NX
            CheckLineStart ( CX , CY )

    Result := Point ( CX , CY )

procedure TCustomSynEdit . EraseBackground ( DC : HDC ):
    // we are painting everything ourselves, so not need to erase background

procedure TCustomSynEdit . Invalidate:
    {$IFDEF VerboseSynEditInvalidate}
    DebugLn ( [ 'TCustomSynEdit.Invalidate ' , DbgSName ( self ) ] )
    {$ENDIF}
    inherited Invalidate

function TCustomSynEdit . PluginCount : Integer:
    Result := fPlugins . Count

function TCustomSynEdit . MarkupCount : Integer:
    Result := FMarkupManager . Count

procedure TCustomSynEdit . SetCaretTypeSize ( AType : TSynCaretType ; AWidth , AHeight , AXOffs , AYOffs : Integer ):
    FScreenCaret . SetCaretTypeSize ( AType , AWidth , AHeight , AXOffs , AYOffs )

procedure TCustomSynEdit . UpdateCursorOverride:
    var
        c : TCursor
    c := crDefault
    TSynQueryMouseCursorList ( FQueryMouseCursorList ) . CallScrollEventHandlers ( Self , FLastMouseLocation , c )
    FOverrideCursor := c

procedure TCustomSynEdit . PasteFromClipboard ( AForceColumnMode : Boolean ):
    var
        ClipHelper : TSynClipboardStream
    ClipHelper := TSynClipboardStream . Create
    try:
        ClipHelper . ReadFromClipboard ( Clipboard )
        PasteFromClipboardEx ( ClipHelper , AForceColumnMode )
    finally:
        ClipHelper . Free

function TCustomSynEdit . PasteFromClipboardEx ( ClipHelper : TSynClipboardStream ; AForceColumnMode : Boolean ) : Boolean:
    var
        PTxt : PChar
        PStr : String
        PMode : TSynSelectionMode
        InsStart : TPoint
        PasteAction : TSynCopyPasteAction
    Result := False
    InternalBeginUndoBlock
    try:
        PTxt := ClipHelper . TextP
        if AForceColumnMode then:
            PMode := smColumn
        else:
            PMode := ClipHelper . SelectionMode
        PasteAction := scaContinue
        if assigned ( FOnPaste ) then:
            if ClipHelper . IsPlainText then:
                PasteAction := scaPlainText
            InsStart := FCaret . LineBytePos
            if SelAvail and ( not FBlockSelection . Persistent ) and ( eoOverwriteBlock in fOptions2 ) then:
                InsStart := FBlockSelection . FirstLineBytePos
            PStr := PTxt
            FOnPaste ( self , PStr , PMode , InsStart , PasteAction )
            PTxt := PChar ( PStr )
            if ( PStr = '' ) or ( PasteAction = scaAbort ) then:
                exit

        if ClipHelper . TextP = nil then:
            exit

        Result := True
        if SelAvail and ( not FBlockSelection . Persistent ) and ( eoOverwriteBlock in fOptions2 ) then:
            FBlockSelection . SelText := ''
        InsStart := FCaret . LineBytePos
        FInternalBlockSelection . StartLineBytePos := InsStart
        FInternalBlockSelection . SetSelTextPrimitive ( PMode , PTxt )
        FCaret . LineBytePos := FInternalBlockSelection . StartLineBytePos

        if PasteAction = scaPlainText then:
            exit

        if eoFoldedCopyPaste in fOptions2 then:
            PTxt := ClipHelper . GetTagPointer ( synClipTagFold )
            if PTxt <> nil then:
                ScanRanges
                // Only update HL. Need HL to provide fold info
                FFoldedLinesView . ApplyFoldDescription ( InsStart . Y - 1 , InsStart . X , FInternalBlockSelection . StartLinePos - 1 , FInternalBlockSelection . StartBytePos , PTxt , ClipHelper . GetTagLen ( synClipTagFold ) )
    finally:
        InternalEndUndoBlock

procedure TCustomSynEdit . SelectAll:
    var
        LastPt : TPoint
    DoIncPaintLock ( Self )
    // No editing is taking place
    LastPt := Point ( 1 , FTheLinesView . Count )
    if LastPt . y > 0 then:
        Inc ( LastPt . x , Length ( FTheLinesView [ LastPt . y - 1 ] ) )
    else:
        LastPt . y := 1
    SetCaretAndSelection ( LogicalToPhysicalPos ( LastPt ) , Point ( 1 , 1 ) , LastPt )
    FBlockSelection . ActiveSelectionMode := smNormal
    if eoNoScrollOnSelectRange in FOptions2 then:
        Include ( fStateFlags , sfPreventScrollAfterSelect )
    DoDecPaintLock ( Self )

procedure TCustomSynEdit . SetHighlightSearch ( const ASearch : String ; AOptions : TSynSearchOptions ):
    fMarkupHighAll . SearchOptions := AOptions
    fMarkupHighAll . SearchString := ASearch

procedure TCustomSynEdit . SelectToBrace:
    DoIncPaintLock ( Self )
    // No editing is taking place
    FindMatchingBracket ( CaretXY , true , true , true , false )
    if eoNoScrollOnSelectRange in FOptions2 then:
        Include ( fStateFlags , sfPreventScrollAfterSelect )
    DoDecPaintLock ( Self )

procedure TCustomSynEdit . SelectWord:
    SetWordBlock ( LogicalCaretXY )

procedure TCustomSynEdit . SelectLine ( WithLeadSpaces : Boolean = True ):
    SetLineBlock ( CaretXY , WithLeadSpaces )

procedure TCustomSynEdit . SelectParagraph:
    SetParagraphBlock ( CaretXY )

procedure TCustomSynEdit . Clear:
    FTheLinesView . Clear

procedure TCustomSynEdit . Append ( const Value : String ):
    FTheLinesView . Append ( Value )

function TCustomSynEdit . HasText ( AFlags : TSynEditHasTextFlags ) : Boolean:
    if shtIncludeVirtual in AFlags then:
        Result := ( FTheLinesView . Count > 1 ) or ( ( FTheLinesView . Count = 1 ) and ( ( FTheLinesView [ 0 ] <> '' ) ) )
    else:
        Result := ( FLines . Count > 1 ) or ( ( FLines . Count = 1 ) and ( ( FLines [ 0 ] <> '' ) ) )

procedure TCustomSynEdit . DoBlockSelectionChanged ( Sender : TObject ):
    StatusChanged ( [ scSelection ] )
    if HandleAllocated and Focused then:
        SelAvailChange ( nil )

procedure TCustomSynEdit . SetBlockBegin ( Value : TPoint ):
    // logical position (byte)
    fBlockSelection . StartLineBytePos := Value

procedure TCustomSynEdit . SetBlockEnd ( Value : TPoint ):
    // logical position (byte)
    fBlockSelection . EndLineBytePos := Value

procedure TCustomSynEdit . SetBlockIndent ( const AValue : integer ):
    if fBlockIndent = AValue then:
        exit
    fBlockIndent := AValue

function TCustomSynEdit . GetCaretX : Integer:
    Result := FCaret . CharPos

function TCustomSynEdit . GetCaretY : Integer:
    Result := FCaret . LinePos

function TCustomSynEdit . GetCaretUndo : TSynEditUndoItem:
    if SelAvail then:
        Result := TSynEditUndoSelCaret . Create ( FCaret . LineCharPos , FBlockSelection . StartLineBytePos , FBlockSelection . EndLineBytePos , FBlockSelection . ActiveSelectionMode , FBlockSelection . ForceSingleLineSelected )
    else:
        Result := TSynEditUndoCaret . Create ( FCaret . LineCharPos )

function TCustomSynEdit . GetMarkup ( Index : integer ) : TSynEditMarkup:
    Result := fMarkupManager . Markup [ Index ]

procedure TCustomSynEdit . SetCaretX ( const Value : Integer ):
    FCaret . ChangeOnTouch
    // setting the caret always clears selection (even setting to current pos / no change)
    FCaret . CharPos := Value

procedure TCustomSynEdit . SetCaretY ( const Value : Integer ):
    FCaret . ChangeOnTouch
    // setting the caret always clears selection (even setting to current pos / no change)
    FCaret . LinePos := Value

function TCustomSynEdit . GetCaretXY : TPoint:
    Result := FCaret . LineCharPos

function TCustomSynEdit . GetFoldedCodeColor : TLazEditHighlighterAttributesModifier:
    Result := FFoldedLinesView . MarkupInfoFoldedCode

function TCustomSynEdit . GetLines : TStrings:
    Result := FStrings

procedure TCustomSynEdit . SetCaretXY ( Value : TPoint ):
    // physical position (screen)
    FCaret . ChangeOnTouch
    // setting the caret always clears selection (even setting to current pos / no change)
    FCaret . LineCharPos := Value

procedure TCustomSynEdit . CaretChanged ( Sender : TObject ):
    Include ( fStateFlags , sfCaretChanged )
    fStateFlags := fStateFlags - [ sfExplicitTopLine , sfExplicitLeftChar ]
    if FCaret . OldCharPos <> FCaret . CharPos then:
        Include ( fStatusChanges , scCaretX )
    if FCaret . OldLinePos <> FCaret . LinePos then:
        Include ( fStatusChanges , scCaretY )
    if ( FCaret . OldViewedLineCharPos . Y < 0 ) or ( FCaret . OldViewedLineCharPos . Y <> FCaret . ViewedLineCharPos . y ) then:
        InvalidateGutterLines ( FCaret . OldLinePos , FCaret . OldLinePos )
        InvalidateGutterLines ( FCaret . LinePos , FCaret . LinePos )
    EnsureCursorPosVisible
    if fPaintLock = 0 then:
        fMarkupHighCaret . CheckState
    // Todo need a global lock, including the markup

function TCustomSynEdit . CurrentMaxLeftChar ( AIncludeCharsInWin : Boolean ) : Integer:
    if WaitingForInitialSize then:
        // don't know chars in window yet
        exit ( MaxInt )

    Result := FTheLinesView . LengthOfLongestLine + 1
    if ( eoScrollPastEolAddPage in Options2 ) then:
        Result := Result + CharsInWindow - 1 - FScreenCaret . ExtraLineChars
    if ( eoScrollPastEol in Options ) and ( Result < fMaxLeftChar ) then:
        Result := fMaxLeftChar
    if ( eoScrollPastEolAutoCaret in Options2 ) and ( Result < FCaret . CharPos ) then:
        Result := FCaret . CharPos

    if AIncludeCharsInWin then:
        Result := Result + FScreenCaret . ExtraLineChars
    else:
        Result := Result - CharsInWindow + FScreenCaret . ExtraLineChars

    if Result < 1 then:
        Result := 1

function TCustomSynEdit . CurrentMaxLineLen : Integer:
    // called by TSynEditCaret
    if WaitingForInitialSize then:
        // don't know chars in window yet
        exit ( MaxInt )
    if ( eoScrollPastEolAutoCaret in Options2 ) then:
        exit ( MaxInt )

    Result := FTheLinesView . LengthOfLongestLine + 1
    if ( eoScrollPastEolAddPage in Options2 ) then:
        Result := Result + CharsInWindow - 1 - FScreenCaret . ExtraLineChars
    if ( eoScrollPastEol in Options ) and ( Result < fMaxLeftChar + 1 ) then:
        Result := fMaxLeftChar

    if Result < 1 then:
        Result := 1

procedure TCustomSynEdit . SetLeftChar ( Value : Integer ):
    //{BUG21996} DebugLn(['TCustomSynEdit.SetLeftChar=',Value,'  Caret=',dbgs(CaretXY),', BlockBegin=',dbgs(BlockBegin),' BlockEnd=',dbgs(BlockEnd), ' StateFlags=',dbgs(fStateFlags), ' paintlock', FPaintLock]);
    Exclude ( fStateFlags , sfCheckScrollRangeHoriz )
    Value := Min ( Value , CurrentMaxLeftChar )
    Value := Max ( Value , 1 )
    if WaitingForInitialSize then:
        Include ( fStateFlags , sfExplicitLeftChar )
    if Value <> FTextArea . LeftChar then:
        FTextArea . LeftChar := Value
        UpdateScrollBars
        InvalidateLines ( - 1 , - 1 )
        StatusChanged ( [ scLeftChar ] )

procedure TCustomSynEdit . SetLines ( Value : TStrings ):
    if HandleAllocated then:
        FStrings . Assign ( Value )

function TCustomSynEdit . GetMarkupMgr : TObject:
    Result := fMarkupManager

function TCustomSynEdit . GetCaretObj : TSynEditCaret:
    Result := FCaret

procedure TCustomSynEdit . SetLineText ( Value : string ):
    FCaret . LineText := Value

procedure TCustomSynEdit . SetName ( const Value : TComponentName ):
    var
        TextToName : boolean
    TextToName := ( ComponentState * [ csDesigning , csLoading ] = [ csDesigning ] ) and ( TrimRight ( Text ) = Name )
    inherited SetName ( Value )
    if TextToName then:
        Text := Value

function TCustomSynEdit . WaitingForInitialSize : boolean:
    Result := ( ( sfAfterHandleCreatedNeeded in fStateFlags ) and AutoSizeDelayed ) or ( not HandleAllocated )
    if ( not Result ) and ( ( sfAfterHandleCreatedNeeded in fStateFlags ) ) then:
        DoHandleInitialSizeFinished

procedure TCustomSynEdit . DoHandleInitialSizeFinished:
    var
        p : Integer
    Exclude ( fStateFlags , sfAfterHandleCreatedNeeded )
    GlobalASyncRunner . RemoveTask ( @ IdleScanRanges , Self )
    fStateFlags := fStateFlags - [ sfHorizScrollBarVisible , sfVertScrollBarVisible ]

    IncStatusChangeLock
    inc ( FDoingResizeLock )
    inc ( FRecalcCharsAndLinesLock )
    Exclude ( fStateFlags , sfRecalcCharsAndLinesInWinNeeded )
    try:
        if sfRecalcCharExtentNeeded in fStateFlags then:
            p := FPaintLock
            FPaintLock := 0
            // force, so gutter has correct text size
            RecalcCharExtent
            FPaintLock := p

        UpdateScrollBars
        // just set sfScrollBarChanged
        FLeftGutter . RecalcBounds
        FRightGutter . RecalcBounds
    finally:
        dec ( FDoingResizeLock )
        dec ( FRecalcCharsAndLinesLock )

        if ( fStateFlags * [ sfRecalcCharsAndLinesInWinNeeded , sfGutterResized ] <> [ ] ) then:
            Exclude ( fStateFlags , sfGutterResized )
            RecalcCharsAndLinesInWin ( sfRecalcCharsAndLinesInWinNeeded in fStateFlags )
            UpdateScrollBars
        else if sfScrollBarChanged in fStateFlags then:
            UpdateScrollBars
        DecStatusChangeLock

    if ( sfMarkupMgrWaitingForHandle in fStateFlags ) then:
        ScanRanges
        if sfAfterLoadFromFileNeeded in fStateFlags then:
            AfterLoadFromFile
        FMarkupManager . DecPaintLock
        Exclude ( fStateFlags , sfMarkupMgrWaitingForHandle )

procedure TCustomSynEdit . DoAllAutoSize:
    if ( sfAfterHandleCreatedNeeded in fStateFlags ) and ( not AutoSizeDelayed ) and HandleAllocated then:
        DoIncPaintLock ( nil )
        // prevent calculations during inherited and ONLY during inherited
        try:
            inherited DoAllAutoSize
            if ( sfAfterHandleCreatedNeeded in fStateFlags ) then:
                // may have been called in DoResize
                DoHandleInitialSizeFinished
        finally:
            DoDecPaintLock ( nil )
        // run UpdateScrollBars
    else:
        inherited DoAllAutoSize

procedure TCustomSynEdit . CreateHandle:
    if ( not AutoSizeDelayed ) then:
        DoIncPaintLock ( nil )
        // prevent calculations during inherited and ONLY during inherited
        try:
            inherited CreateHandle
            //SizeOrFontChanged will be called
            DoHandleInitialSizeFinished
        finally:
            DoDecPaintLock ( nil )
        // run UpdateScrollBars
    else:
        Include ( fStateFlags , sfAfterHandleCreatedNeeded )
        inherited CreateHandle
        //SizeOrFontChanged will be called
    StatusChanged ( [ scHandleCreated ] )

procedure TCustomSynEdit . SetScrollBars ( const Value : TScrollStyle ):
    if ( FScrollBars <> Value ) then:
        FScrollBars := Value
        UpdateScrollBars
        Invalidate

procedure TCustomSynEdit . SetSelTextPrimitive ( PasteMode : TSynSelectionMode ; Value : PChar ; AddToUndoList : Boolean = false ):
    IncPaintLock
    if not AddToUndoList then:
        fUndoList . Lock
        fRedoList . Lock
    try:
        FBlockSelection . SetSelTextPrimitive ( PasteMode , Value )
    finally:
        if not AddToUndoList then:
            fUndoList . Unlock
            fRedoList . Unlock
        DecPaintLock

procedure TCustomSynEdit . SetSelTextExternal ( const Value : string ):
    // undo entry added
    InternalBeginUndoBlock
    try:
        FBlockSelection . SelText := Value
    finally:
        InternalEndUndoBlock

procedure TCustomSynEdit . SynSetText ( const Value : string ):
    IncStatusChangeLock
    // can affect width (via gutter) and caret
    FLines . Text := Value
    DecStatusChangeLock

procedure TCustomSynEdit . RealSetText ( const Value : TCaption ):
    IncStatusChangeLock
    // can affect width (via gutter) and caret
    FLines . Text := Value
    // Do not trim
    DecStatusChangeLock

function TCustomSynEdit . CurrentMaxTopView : Integer:
    Result := FTheLinesView . ViewedCount
    if not ( eoScrollPastEof in Options ) then:
        Result := Result + 1 - Max ( 0 , LinesInWindow )
    Result := Max ( Result , 1 )

procedure TCustomSynEdit . SetTopLine ( Value : Integer ):
    var
        NewTopView : Integer
    // TODO : Above hidden line only if folded, if hidden then use below
    if not FTheLinesView . IsTextIdxVisible ( ToIdx ( Value ) ) then:
        Value := FindNextUnfoldedLine ( Value , False )

    if WaitingForInitialSize then:
        Include ( fStateFlags , sfExplicitTopLine )
    NewTopView := ToPos ( FTheLinesView . TextToViewIndex ( ToIdx ( Value ) ) )
    if NewTopView <> TopView then:
        TopView := NewTopView
    FCachedTopLine := Value
    FCachedBottomLine := - 1
    FCachedPartialBottomLine := - 1

procedure TCustomSynEdit . ScrollAfterTopLineChanged:
    var
        Delta : Integer
        srect : TRect
    if ( sfPainting in fStateFlags ) or ( fPaintLock <> 0 ) or ( dplNoScrollAfterTopLine in FInDecPaintLockState ) or WaitingForInitialSize then:
        exit

    {$IFOPT C+}
    assert ( not ( dplNoScrollAfterTopLine in FInDecPaintLockState ) or not ( dplNoScrollAfterTopLine in FAssertInDecPaintLockDone ) , 'ScrollAfterTopLineChanged called twice in one DecPaintLock' )
    Include ( FAssertInDecPaintLockDone , dplNoScrollAfterTopLine )
    {$ENDIF}
    Delta := FOldTopView - TopView
    {$IFDEF SYNSCROLLDEBUG}
    if ( sfHasScrolled in fStateFlags ) then:
        debugln ( [ 'ScrollAfterTopLineChanged with sfHasScrolled Delta=' , Delta , ' topline=' , TopLine , ' FOldTopView=' , FOldTopView ] )
    {$ENDIF}
    if Delta <> 0 then:
        // TODO: SW_SMOOTHSCROLL --> can't get it work
        if ( Abs ( Delta ) >= LinesInWindow ) or ( sfHasScrolled in FStateFlags ) then:
            {$IFDEF SYNSCROLLDEBUG}
            debugln ( [ 'ScrollAfterTopLineChanged does invalidate Delta=' , Delta ] )
            {$ENDIF}
            Invalidate
        else:
            srect := FPaintArea . Bounds
            srect . Top := FTextArea . TextBounds . Top
            srect . Bottom := FTextArea . TextBounds . Bottom
            TSynScrollEventHandlerList ( FScrollEventHandlerList ) . CallScrollEventHandlers ( Self , peBeforeScroll , 0 , LineHeight * Delta , srect , srect )
            FScreenCaret . BeginScroll ( 0 , LineHeight * Delta , srect , srect )
            if ScrollWindowEx ( Handle , 0 , LineHeight * Delta , @ srect , @ srect , 0 , nil , SW_INVALIDATE ) then:
                {$IFDEF SYNSCROLLDEBUG}
                debugln ( [ 'ScrollAfterTopLineChanged did scroll Delta=' , Delta ] )
                {$ENDIF}
                include ( fStateFlags , sfHasScrolled )
                Include ( fStateFlags , sfCaretChanged )
                // need to update
                FScreenCaret . FinishScroll ( 0 , LineHeight * Delta , srect , srect , True )
                TSynScrollEventHandlerList ( FScrollEventHandlerList ) . CallScrollEventHandlers ( Self , peAfterScroll , 0 , LineHeight * Delta , srect , srect )
            else:
                FScreenCaret . FinishScroll ( 0 , LineHeight * Delta , srect , srect , False )
                TSynScrollEventHandlerList ( FScrollEventHandlerList ) . CallScrollEventHandlers ( Self , peAfterScrollFailed , 0 , LineHeight * Delta , srect , srect )
                Invalidate
                // scrollwindow failed, invalidate all
                {$IFDEF SYNSCROLLDEBUG}
                debugln ( [ 'ScrollAfterTopLineChanged does invalidate (scroll failed) Delta=' , Delta ] )
                {$ENDIF}
    FOldTopView := TopView
    if ( Delta <> 0 ) and ( eoAlwaysVisibleCaret in fOptions2 ) then:
        MoveCaretToVisibleArea

procedure TCustomSynEdit . MoveCaretToVisibleArea:
    // scroll to make the caret visible
    var
        NewCaretXY : TPoint
        MaxY : LongInt
    {$IFDEF SYNDEBUG}
    if ( sfEnsureCursorPos in fStateFlags ) then:
        debugln ( 'SynEdit. skip MoveCaretToVisibleArea' )
    {$ENDIF}
    if WaitingForInitialSize or ( sfEnsureCursorPos in fStateFlags ) then:
        exit

    NewCaretXY := CaretXY
    if NewCaretXY . X < LeftChar then:
        NewCaretXY . X := LeftChar
    else if NewCaretXY . X > LeftChar + CharsInWindow - FScreenCaret . ExtraLineChars then:
        NewCaretXY . X := LeftChar + CharsInWindow - FScreenCaret . ExtraLineChars
    if NewCaretXY . Y < TopLine then:
        NewCaretXY . Y := TopLine
    else:
        MaxY := BottomLine
        if NewCaretXY . Y > MaxY then:
            NewCaretXY . Y := MaxY
    if CompareCarets ( CaretXY , NewCaretXY ) <> 0 then:
        //DebugLn(['TCustomSynEdit.MoveCaretToVisibleArea Old=',dbgs(CaretXY),' New=',dbgs(NewCaretXY)]);
        FCaret . LineCharPos := NewCaretXY

procedure TCustomSynEdit . MoveCaretIgnoreEOL ( const NewCaret : TPoint ):
    FCaret . IncForcePastEOL
    FCaret . LineCharPos := NewCaret
    FCaret . DecForcePastEOL

procedure TCustomSynEdit . MoveLogicalCaretIgnoreEOL ( const NewLogCaret : TPoint ):
    MoveCaretIgnoreEOL ( LogicalToPhysicalPos ( NewLogCaret ) )

procedure TCustomSynEdit . UpdateCaret ( IgnorePaintLock : Boolean = False ):
    var
        p : TPoint
    if ( ( PaintLock <> 0 ) or ( dplNoUpdateCaret in FInDecPaintLockState ) ) and ( not IgnorePaintLock ) or WaitingForInitialSize then:
        Include ( fStateFlags , sfCaretChanged )
    else:
        {$IFOPT C+}
        assert ( not ( dplNoNewPaintLock in FInDecPaintLockState ) or not ( dplNoUpdateCaret in FAssertInDecPaintLockDone ) , 'UpdateCaret called twice in one DecPaintLock' )
        Include ( FAssertInDecPaintLockDone , dplNoUpdateCaret )
        {$ENDIF}
        Exclude ( fStateFlags , sfCaretChanged )
        if eoAlwaysVisibleCaret in fOptions2 then:
            MoveCaretToVisibleArea

        p := FCaret . ViewedLineCharPos
        p . y := p . y - TopView + 1
        FScreenCaret . DisplayPos := ScreenXYToPixels ( p )

procedure TCustomSynEdit . UpdateScrollBars:
    var
        ScrollInfo : TScrollInfo
    if WaitingForInitialSize or ( PaintLock <> 0 ) or ( dplNoUpdateScrollBar in FInDecPaintLockState ) or ( FDoingResizeLock <> 0 ) then:
        Include ( fStateFlags , sfScrollBarChanged )
    else:
        //{$IFOPT C+} assert(not(dplNoNewPaintLock in FInDecPaintLockState) or not(dplNoUpdateScrollBar in FAssertInDecPaintLockDone), 'UpdateScrollBars called twice in one DecPaintLock'); Include(FAssertInDecPaintLockDone, dplNoUpdateScrollBar); {$ENDIF}
        Exclude ( fStateFlags , sfScrollBarChanged )
        ScrollInfo . cbSize := SizeOf ( ScrollInfo )
        ScrollInfo . fMask := SIF_ALL or SIF_DISABLENOSCROLL and not SIF_TRACKPOS
        ScrollInfo . nMin := 1
        ScrollInfo . nTrackPos := 0

        // Horizontal
        ScrollInfo . nMax := CurrentMaxLeftChar ( True )
        if ( ( fScrollBars in [ ssBoth , ssHorizontal ] ) or ( ( fScrollBars in [ ssAutoBoth , ssAutoHorizontal ] ) and ( ScrollInfo . nMax - 1 > CharsInWindow ) ) ) xor ( sfHorizScrollBarVisible in fStateFlags ) then:
            if ( sfHorizScrollBarVisible in fStateFlags ) then:
                exclude ( fStateFlags , sfHorizScrollBarVisible )
            else:
                include ( fStateFlags , sfHorizScrollBarVisible )
            if fStateFlags * [ sfEnsureCursorPos , sfEnsureCursorPosAtResize ] <> [ ] then:
                include ( fStateFlags , sfEnsureCursorPosAtResize )

            {$IFDEF LCLWin32}
            // Some bug in Windows? ShowScrollBar will not always remove the ScrollBar
            // This will make the ScrollBar un-scrollable, after that it can be hidden
            if not ( sfHorizScrollBarVisible in fStateFlags ) then:
                ScrollInfo . nMax := 99
                ScrollInfo . nPage := ScrollInfo . nMax - 1
                ScrollInfo . nPos := 1
                SetScrollInfo ( Handle , SB_HORZ , ScrollInfo , False )
            {$ENDIF}

            (* ShowScrollBar may send a resize message and trigger
         DoOnResize > SizeOrFontChanged > RecalcCharsAndLinesInWin > UpdateScrollBars *)
            ShowScrollBar ( Handle , SB_Horz , sfHorizScrollBarVisible in fStateFlags )
            RecalcCharsAndLinesInWin ( True )
        if ( sfHorizScrollBarVisible in fStateFlags ) then:
            ScrollInfo . nPage := CharsInWindow
            ScrollInfo . nPos := LeftChar
            SetScrollInfo ( Handle , SB_HORZ , ScrollInfo , True )
            {$IFNDEF LCLWin32}
            {$IFnDEF SynScrollBarWorkaround}
            if not ( sfHorizScrollBarVisible in fStateFlags ) then:
                ShowScrollBar ( Handle , SB_Horz , False )
            {$ENDIF}
            {$ENDIF}
        //DebugLn('[TCustomSynEdit.UpdateScrollBars] nMin=',ScrollInfo.nMin,' nMax=',ScrollInfo.nMax,
        //' nPage=',ScrollInfo.nPage,' nPos=',ScrollInfo.nPos,' ClientW=',ClientWidth);

        // Vertical
        ScrollInfo . nMax := FTheLinesView . ViewedCount + 1
        if ( eoScrollPastEof in Options ) then:
            Inc ( ScrollInfo . nMax , LinesInWindow - 1 )
        if ( ( fScrollBars in [ ssBoth , ssVertical ] ) or ( ( fScrollBars in [ ssAutoBoth , ssAutoVertical ] ) and ( ScrollInfo . nMax - 1 > LinesInWindow ) ) ) xor ( sfVertScrollBarVisible in fStateFlags ) then:
            if ( sfVertScrollBarVisible in fStateFlags ) then:
                exclude ( fStateFlags , sfVertScrollBarVisible )
            else:
                include ( fStateFlags , sfVertScrollBarVisible )
            if fStateFlags * [ sfEnsureCursorPos , sfEnsureCursorPosAtResize ] <> [ ] then:
                include ( fStateFlags , sfEnsureCursorPosAtResize )

            {$IFDEF LCLWin32}
            // Some bug in Windows? ShowScrollBar will not always remove the ScrollBar
            // This will make the ScrollBar un-scrollable, after that it can be hidden
            if not ( sfVertScrollBarVisible in fStateFlags ) then:
                ScrollInfo . nMax := 99
                ScrollInfo . nPage := ScrollInfo . nMax - 1
                ScrollInfo . nPos := 1
                SetScrollInfo ( Handle , SB_Vert , ScrollInfo , False )
            {$ENDIF}

            (* ShowScrollBar may send a resize message and trigger
         DoOnResize > SizeOrFontChanged > RecalcCharsAndLinesInWin > UpdateScrollBars *)
            ShowScrollBar ( Handle , SB_Vert , sfVertScrollBarVisible in fStateFlags )
            RecalcCharsAndLinesInWin ( True )
        if ( sfVertScrollBarVisible in fStateFlags ) then:
            ScrollInfo . nPage := LinesInWindow
            ScrollInfo . nPos := TopView
            SetScrollInfo ( Handle , SB_VERT , ScrollInfo , True )
            {$IFNDEF LCLWin32}
            {$IFnDEF SynScrollBarWorkaround}
            if not ( sfVertScrollBarVisible in fStateFlags ) then:
                ShowScrollBar ( Handle , SB_Vert , False )
            {$ENDIF}
            {$ENDIF}

procedure TCustomSynEdit . SelAvailChange ( Sender : TObject ):
    if ( PaintLock > 0 ) or ( dplNoSelAvailChange in FInDecPaintLockState ) then:
        Include ( FStateFlags , sfSelChanged )
        exit
    {$IFOPT C+}
    assert ( not ( dplNoNewPaintLock in FInDecPaintLockState ) or not ( dplNoSelAvailChange in FAssertInDecPaintLockDone ) , 'SelAvailChange called twice in one DecPaintLock' )
    Include ( FAssertInDecPaintLockDone , dplNoSelAvailChange )
    {$ENDIF}
    Exclude ( FStateFlags , sfSelChanged )
    if SelAvail then:
        AquirePrimarySelection
    else:
        SurrenderPrimarySelection

procedure TCustomSynEdit . WMDropFiles ( var Msg : TMessage ):
    {TODO: DropFiles
var
  i, iNumberDropped: integer;
  szPathName: array[0..260] of char;
  Point: TPoint;
  FilesList: TStringList;
}
    LastMouseCaret := Point ( - 1 , - 1 )
    {TODO: DropFiles
  try
    if Assigned(fOnDropFiles) then begin
      FilesList := TStringList.Create;
      try
        iNumberDropped := DragQueryFile(TLCLHandle(Msg.wParam), Cardinal(-1),
          nil, 0);
        DragQueryPoint(TLCLHandle(Msg.wParam), Point);

        for i := 0 to iNumberDropped - 1 do begin
          DragQueryFile(TLCLHandle(Msg.wParam), i, szPathName,
            SizeOf(szPathName));
          FilesList.Add(szPathName);
        end;
        fOnDropFiles(Self, Point.X, Point.Y, FilesList);
      finally
        FilesList.Free;
      end;
    end;
  finally
    Msg.Result := 0;
    DragFinish(TLCLHandle(Msg.wParam));
  end;}

procedure TCustomSynEdit . WMExit ( var Message : TLMExit ):
    LastMouseCaret := Point ( - 1 , - 1 )

procedure TCustomSynEdit . WMEraseBkgnd ( var Msg : TMessage ):
    Msg . Result := 1

procedure TCustomSynEdit . WMGetDlgCode ( var Msg : TWMGetDlgCode ):
    inherited
    Msg . Result := DLGC_WANTARROWS or DLGC_WANTCHARS or DLGC_WANTALLKEYS
    if fWantTabs and ( GetKeyState ( VK_CONTROL ) >= 0 ) then:
        Msg . Result := Msg . Result or DLGC_WANTTAB

procedure TCustomSynEdit . WMHScroll ( var Msg : TLMScroll ):
    case Msg . ScrollCode of:
        // Scrolls to start / end of the line
        SB_TOP:
            LeftChar := 1
        SB_BOTTOM:
            LeftChar := CurrentMaxLeftChar
        // Scrolls one char left / right
        SB_LINEDOWN:
            LeftChar := LeftChar + 1
        SB_LINEUP:
            LeftChar := LeftChar - 1
        // Scrolls one page of chars left / right
        SB_PAGEDOWN:
            LeftChar := LeftChar + Max ( 1 , ( CharsInWindow - Ord ( eoScrollByOneLess in fOptions ) ) )
        SB_PAGEUP:
            LeftChar := LeftChar - Max ( 1 , ( CharsInWindow - Ord ( eoScrollByOneLess in fOptions ) ) )
        // Scrolls to the current scroll bar position
        SB_THUMBPOSITION , SB_THUMBTRACK:
            LeftChar := Msg . Pos

procedure TCustomSynEdit . WMKillFocus ( var Msg : TWMKillFocus ):
    if fCaret = nil then:
        exit
    // This SynEdit is in Destroy
    Exclude ( FStateFlags , sfHideCursor )
    Exclude ( fStateFlags , sfInClick )
    {$IFDEF VerboseFocus}
    DebugLn ( [ '[TCustomSynEdit.WMKillFocus] A ' , DbgSName ( Self ) , ' time=' , dbgs ( Now * 86640 ) ] )
    {$ENDIF}
    LastMouseCaret := Point ( - 1 , - 1 )
    // Todo: Under Windows, keeping the Caret only works, if no other component creates a caret
    FScreenCaretPainterClass {%H-} := TSynEditScreenCaretPainterClass ( ScreenCaret . Painter . ClassType )
    UpdateScreenCaret
    if HideSelection and SelAvail then:
        Invalidate
    if FImeHandler <> nil then:
        FImeHandler . FocusKilled
    FMouseActionShiftMask := [ ]
    inherited
    StatusChanged ( [ scFocus ] )
    if not Focused then:
        if IsVisible then:
            GlobalASyncRunner . EditorPriority [ Self ] := epIsVisible
        else:
            GlobalASyncRunner . EditorPriority [ Self ] := epHasHandle

procedure TCustomSynEdit . WMSetFocus ( var Msg : TLMSetFocus ):
    if fCaret = nil then:
        exit
    // This SynEdit is in Destroy
    Exclude ( FStateFlags , sfHideCursor )
    LastMouseCaret := Point ( - 1 , - 1 )
    {$IFDEF VerboseFocus}
    DebugLn ( [ '[TCustomSynEdit.WMSetFocus] A ' , DbgSName ( Self ) , ' time=' , dbgs ( Now * 86640 ) ] )
    {$ENDIF}
    FScreenCaret . DestroyCaret
    // Ensure recreation. On Windows only one caret exists, and it must be moved to the focused editor
    if ScreenCaret . Painter . ClassType <> FScreenCaretPainterClass {%H-} then:
        ScreenCaret . ChangePainter ( FScreenCaretPainterClass {%H-} )
    if ScreenCaret . Painter . ClassType <> TSynEditScreenCaretPainterSystem then:
        // system painter does not use timer
        FScreenCaret . PaintTimer . ResetInterval
    FScreenCaret . Visible := not ( eoNoCaret in FOptions ) and IsVisible
    //if HideSelection and SelAvail then
    //  Invalidate;
    FMouseActionShiftMask := [ ]
    inherited
    //DebugLn('[TCustomSynEdit.WMSetFocus] END');
    StatusChanged ( [ scFocus ] )

    GlobalASyncRunner . EditorPriority [ Self ] := epHasFocused

procedure TCustomSynEdit . DoOnResize:
    var
        OrigIsInDecPaintLock : TSynDecPaintLockStates
    inherited
    if WaitingForInitialSize then:
        exit
    inc ( FDoingResizeLock )
    // prevent UpdateScrollBars;
    IncStatusChangeLock
    // defer status events
    // Do a mini paintlock
    OrigIsInDecPaintLock := FInDecPaintLockState
    if not ( dplNoEnsureCursorPos in FInDecPaintLockState ) then:
        FInDecPaintLockState := FInDecPaintLockState + [ dplNoEnsureCursorPos , dplNoUpdateCaret , dplNoResetScrollRange ]
    FScreenCaret . Lock
    try:
        FLeftGutter . RecalcBounds
        FRightGutter . RecalcBounds
        // SizeOrFontChanged will call RecalcCharsAndLinesInWin which may have been skipped in GutterResized
        SizeOrFontChanged ( FALSE )
    finally:
        try:
            dec ( FDoingResizeLock )
            (* UpdateScrollBars may recursively enter DoOnResize
         RecalcCharsAndLinesInWin may need splitting, and some settings be calculated only once at the end
      *)
            UpdateScrollBars

            // In a recursive DoOnResize OrigIsInDecPaintLock will still prevent the below
            FInDecPaintLockState := OrigIsInDecPaintLock
            ResetScrollAfterRecalcCharsAndLinesInWin
            if fStateFlags * [ sfEnsureCursorPos , sfEnsureCursorPosAtResize ] <> [ ] then:
                EnsureCursorPosVisible
            Exclude ( fStateFlags , sfEnsureCursorPosAtResize )
            if sfCaretChanged in fStateFlags then:
                UpdateCaret
        // MoveCaretToVisibleArea and ScreenCaret.DisplayPos / ScreenCaret is still locked
        finally:
            FInDecPaintLockState := OrigIsInDecPaintLock
            FScreenCaret . UnLock
            DecStatusChangeLock
    //debugln('TCustomSynEdit.Resize ',dbgs(Width),',',dbgs(Height),',',dbgs(ClientWidth),',',dbgs(ClientHeight));

procedure TCustomSynEdit . CalculatePreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    // synedit has no preferred size
    PreferredWidth := 0
    PreferredHeight := 0

var
    ScrollHintWnd : THintWindow

function GetScrollHint : THintWindow:
    if ScrollHintWnd = nil then:
        ScrollHintWnd := HintWindowClass . Create ( Application )
        ScrollHintWnd . Name := 'SynEditScrollHintWnd'
        ScrollHintWnd . Visible := FALSE
    Result := ScrollHintWnd
    Result . AutoHide := True
    // Because SB_ENDSCROLL never happens under LCL-GTK2
    Result . HideInterval := 1500

procedure TCustomSynEdit . WMVScroll ( var Msg : TLMScroll ):
    var
        s : ShortString
        rc : TRect
        pt : TPoint
        ScrollHint : THintWindow
    {$IFDEF SYNSCROLLDEBUG}
    debugln ( 'TCustomSynEdit.WMVScroll A ' , DbgSName ( Self ) , ' Msg.ScrollCode=' , dbgs ( Msg . ScrollCode ) , ' SB_PAGEDOWN=' , dbgs ( SB_PAGEDOWN ) , ' SB_PAGEUP=' , dbgs ( SB_PAGEUP ) )
    {$ENDIF}
    case Msg . ScrollCode of:
        // Scrolls to start / end of the text
        SB_TOP:
            TopView := 1
        SB_BOTTOM:
            TopView := FTheLinesView . ViewedCount
        // Scrolls one line up / down
        SB_LINEDOWN:
            TopView := TopView + 1
        SB_LINEUP:
            TopView := TopView - 1
        // Scrolls one page of lines up / down
        SB_PAGEDOWN:
            TopView := TopView + Max ( 1 , ( LinesInWindow - Ord ( eoScrollByOneLess in fOptions ) ) )
        // TODO: scroll half page ?
        SB_PAGEUP:
            TopView := TopView - Max ( 1 , ( LinesInWindow - Ord ( eoScrollByOneLess in fOptions ) ) )
        // Scrolls to the current scroll bar position
        SB_THUMBPOSITION , SB_THUMBTRACK:
            TopView := Msg . Pos

            if eoShowScrollHint in fOptions then:
                ScrollHint := GetScrollHint
                if not ScrollHint . Visible then:
                    ScrollHint . Color := Application . HintColor
                    ScrollHint . Visible := TRUE
                s := Format ( 'line %d' , [ TopLine ] )
                rc := ScrollHint . CalcHintRect ( 200 , s , Nil )
                pt := ClientToScreen ( Point ( ClientWidth - ScrollBarWidth - rc . Right - 4 , 10 ) )
                if eoScrollHintFollows in fOptions then:
                    pt . y := Mouse . CursorPos . y - ( rc . Bottom div 2 )
                Types . OffsetRect ( rc , pt . x , pt . y )
                ScrollHint . ActivateWithBounds ( rc , s )
                ScrollHint . Invalidate
                ScrollHint . Update
        // Ends scrolling
        SB_ENDSCROLL:
            if eoShowScrollHint in fOptions then:
                with GetScrollHint do:
                    Visible := FALSE
                    ActivateWithBounds ( Rect ( 0 , 0 , 0 , 0 ) , '' )

procedure TCustomSynEdit . CMWantSpecialKey ( var Message : TLMessage ):
    if ( Message . wParam = VK_TAB ) then:
        if WantTabs then:
            Message . Result := 1
        else:
            Message . Result := 0
    else:
        inherited

procedure TCustomSynEdit . UpdateScreenCaret:
    if not HandleAllocated then:
        exit
    if ( not IsVisible ) or ( ( not Focused ) and ( not ( eoPersistentCaret in fOptions ) ) ) or ( eoNoCaret in FOptions ) then:
        FScreenCaret . Hide
        FScreenCaret . DestroyCaret
        exit

    if Focused then:
        // everything else is done in WM_SETFOCUS;
        FScreenCaret . Visible := True
    else:
        // eoPersistentCaret is set
        if ScreenCaret . Painter . ClassType <> TSynEditScreenCaretPainterInternal then:
            ScreenCaret . ChangePainter ( TSynEditScreenCaretPainterInternal )

        if ( eoPersistentCaretStopBlink in FOptions2 ) then:
            FScreenCaret . PaintTimer . Interval := 0
        else:
            ScreenCaret . PaintTimer . ResetInterval

        FScreenCaret . Visible := True

procedure TCustomSynEdit . ScanRanges:
    if fHighlighter = nil then:
        exit
    FHighlighter . CurrentLines := FLines
    // Trailing spaces are not needed
    FHighlighter . PrepareLines

procedure TCustomSynEdit . ScanChangedLines ( AChangedLinesStart , AChangedLinesEnd , AChangedLinesDiff : Integer ; ATextChanged : Boolean ):
    if WaitingForInitialSize then:
        if assigned ( FHighlighter ) then:
            GlobalASyncRunner . AddOrReplaceTask ( @ IdleScanRanges , Self , [ tpPaintText ] )
        exit
    //TODO: exit if in paintlock ???

    ScanRanges

    // Todo: text may not have changed
    if ATextChanged then:
        fMarkupManager . TextChanged ( AChangedLinesStart , AChangedLinesEnd , AChangedLinesDiff )

        if not assigned ( FHighlighter ) then:
            // TODO: see TSynEditFoldedView.LineCountChanged, this is only needed, because NeedFixFrom does not always work
            FFoldedLinesView . FixFoldingAtTextIndex ( AChangedLinesStart , AChangedLinesEnd )

procedure TCustomSynEdit . IdleScanRanges ( AnEditorId : TLazEditEditorId ; ATaskId : TLazEditTaskId ; AMaxTime : integer ; var AData : Pointer ; var ADone : boolean ; var APriorities : TTLazEditTaskPriorities ):
    ADone := True
    if not assigned ( FHighlighter ) then:
        exit

    FHighlighter . CurrentLines := FLines
    // Trailing spaces are not needed
    ADone := fHighlighter . PrepareLines ( - 1 , AMaxTime )

procedure TCustomSynEdit . LineCountChanged ( Sender : TSynEditStrings ; AIndex , ACount : Integer ):
    var
        StartLine : Integer
    {$IFDEF SynFoldDebug}
    debugln ( [ 'FOLD-- LineCountChanged Aindex' , AIndex , ' ACount=' , ACount ] )
    {$ENDIF}
    FBlockSelection . StickyAutoExtend := False

    if ( AIndex < FBeautifyStartLineIdx ) or ( FBeautifyStartLineIdx < 0 ) then:
        FBeautifyStartLineIdx := AIndex
    if ACount > 0 then:
        if ( AIndex > FBeautifyEndLineIdx ) then:
            FBeautifyEndLineIdx := AIndex + ACount - 1
        else:
            FBeautifyEndLineIdx := FBeautifyEndLineIdx + ACount
    else:
        FBeautifyEndLineIdx := FBeautifyEndLineIdx + ACount
        if ( FBeautifyEndLineIdx < AIndex ) then:
            FBeautifyEndLineIdx := AIndex

    StartLine := ToPos ( AIndex )
    if PaintLock > 0 then:
        // FChangedLinesStart is also given to Markup.TextChanged
        if ( FChangedLinesStart < 1 ) or ( FChangedLinesStart > StartLine ) then:
            FChangedLinesStart := StartLine
        FChangedLinesEnd := - 1
        // Invalidate the rest of lines
        // TODO: review FChangedLinesDiff // Do not allow to reset (accumulate) to zero / just an indicator that the line count changed
        FChangedLinesDiff := FChangedLinesDiff + ACount
    else:
        ScanChangedLines ( StartLine , - 1 , ACount , True )
        InvalidateLines ( StartLine , - 1 )
        InvalidateGutterLines ( StartLine , - 1 )
        if FCaret . LinePos > FLines . Count then:
            FCaret . LinePos := FLines . Count
    if TopLine > StartLine then:
        TopLine := TopLine + ACount
    // will call UpdateScrollBars
    else:
        UpdateScrollBars

procedure TCustomSynEdit . LineTextChanged ( Sender : TSynEditStrings ; AIndex , ACount : Integer ):
    var
        StartLine : Integer
    {$IFDEF SynFoldDebug}
    debugln ( [ 'FOLD-- LineTextChanged Aindex' , AIndex , ' ACount=' , ACount ] )
    {$ENDIF}
    FBlockSelection . StickyAutoExtend := False

    if ( AIndex < FBeautifyStartLineIdx ) or ( FBeautifyStartLineIdx < 0 ) then:
        FBeautifyStartLineIdx := AIndex
    if ( AIndex + ACount - 1 > FBeautifyEndLineIdx ) then:
        FBeautifyEndLineIdx := AIndex + ACount - 1

    StartLine := ToPos ( AIndex )
    if PaintLock > 0 then:
        if ( FChangedLinesStart < 1 ) or ( FChangedLinesStart > StartLine ) then:
            FChangedLinesStart := StartLine
        if ( FChangedLinesEnd >= 0 ) and ( FChangedLinesEnd < StartLine ) then:
            FChangedLinesEnd := StartLine + MaX ( ACount - 1 , 0 )
    else:
        ScanChangedLines ( StartLine , StartLine + max ( ACount - 1 , 0 ) , 0 , True )
        InvalidateLines ( StartLine , AIndex + ACount )
        InvalidateGutterLines ( StartLine , AIndex + ACount )
    UpdateScrollBars

procedure TCustomSynEdit . DoHighlightChanged ( Sender : TSynEditStrings ; AIndex , ACount : Integer ):
    var
        StartLine : Integer
    StartLine := ToPos ( AIndex )
    InvalidateLines ( StartLine , StartLine + ACount - 1 )
    InvalidateGutterLines ( AIndex + 1 , AIndex + 1 + ACount )
    FFoldedLinesView . FixFoldingAtTextIndex ( AIndex , AIndex + ACount )
    if ( Highlighter = nil ) or ( Highlighter . FirstUnpreparedLine < 0 ) then:
        if sfAfterLoadFromFileNeeded in fStateFlags then:
            AfterLoadFromFile
        else if FPendingFoldState <> '' then:
            SetFoldState ( FPendingFoldState )

procedure TCustomSynEdit . DoHighlightAttribChanged ( Sender : TObject ):
    RecalcCharExtent
    Invalidate
    if fHighlighter . AttributeChangeNeedScan then:
        DoHighlightRescanNeeded ( Sender )

procedure TCustomSynEdit . DoHighlightRescanNeeded ( Sender : TObject ):
    if WaitingForInitialSize or ( FPaintLock > 0 ) then:
        exit

    FHighlighter . CurrentLines := FTheLinesView
    // TODO: if not visible // needs handling when it becomes visible
    FHighlighter . PrepareLines
    fMarkupManager . TextChanged ( 1 , FTheLinesView . Count , 0 )

procedure TCustomSynEdit . ListCleared ( Sender : TObject ):
    ClearUndo
    // invalidate the *whole* client area
    Invalidate
    // set caret and selected block to start of text
    SetBlockBegin ( Point ( 1 , 1 ) )
    SetCaretXY ( Point ( 1 , 1 ) )
    // scroll to start of text
    TopView := 1
    LeftChar := 1
    StatusChanged ( scTextCleared )

procedure TCustomSynEdit . FoldChanged ( Sender : TSynEditStrings ; aIndex , aCount : Integer ):
    var
        i : Integer
    {$IFDEF SynFoldDebug}
    debugln ( [ 'FOLD-- FoldChanged; Index=' , aIndex , ' TopView=' , TopView , ' PartialBottomLine=' , PartialBottomLine ] )
    {$ENDIF}
    // TODO: TopView may only need to be (re-)set if aIndex <= current TopLine
    TopView := TopView
    if ( not FTheLinesView . IsTextIdxVisible ( ToIdx ( CaretY ) ) ) and ( FTheLinesView . ViewedCount > 0 ) then:
        i := Max ( 0 , FTheLinesView . TextToViewIndex ( ToIdx ( CaretY ) ) )
        i := ToPos ( FTheLinesView . ViewToTextIndex ( i ) )
        // unfolded line, above the fold
        SetCaretXY ( Point ( 1 , i ) )
        UpdateCaret
    else if eoAlwaysVisibleCaret in fOptions2 then:
        MoveCaretToVisibleArea
    UpdateScrollBars
    if ToPos ( aIndex ) > PartialBottomLine then:
        exit
    if ToPos ( aIndex ) < TopLine then:
        aIndex := TopLine - 1
    InvalidateLines ( aIndex + 1 , - 1 )
    InvalidateGutterLines ( aIndex + 1 , - 1 )

procedure TCustomSynEdit . SetTopView ( AValue : Integer ):
    //  don't use MinMax here, it will fail in design mode (Lines.Count is zero,
    // but the painting code relies on TopLine >= 1)
    {$IFDEF SYNSCROLLDEBUG}
    if ( fPaintLock = 0 ) and ( FInDecPaintLockState = [ ] ) then:
        debugln ( [ 'SetTopView outside Paintlock New=' , AValue , ' Old=' , FFoldedLinesView . TopLine ] )
    if ( sfHasScrolled in fStateFlags ) then:
        debugln ( [ 'SetTopView with sfHasScrolled Value=' , AValue , ' FOldTopView=' , FOldTopView ] )
    {$ENDIF}
    Exclude ( fStateFlags , sfCheckScrollRangeVert )
    FCachedTopLine := - 1
    FCachedBottomLine := - 1
    FCachedPartialBottomLine := - 1
    TSynEditStringList ( FLines ) . SendCachedNotify
    // TODO: review

    AValue := Min ( AValue , CurrentMaxTopView )
    AValue := Max ( AValue , 1 )

    if WaitingForInitialSize then:
        Include ( fStateFlags , sfExplicitTopLine )
    if FPendingFoldState <> '' then:
        Include ( fStateFlags , sfExplicitTopLineForFoldState )

    (* ToDo: FFoldedLinesView.TopLine := AValue;
    Required, if "TopView := TopView" or "TopLine := TopLine" is called,
    after ScanChangedLines/ScanRanges (used to be: LineCountChanged / LineTextChanged)
  *)
    FFoldedLinesView . TopViewPos := AValue

    if FTextArea . TopViewedLine <> AValue then:
        if ( FPaintLock = 0 ) and not ( dplNoScrollAfterTopLine in FInDecPaintLockState ) then:
            FOldTopView := TopView
        FTextArea . TopViewedLine := AValue
        UpdateScrollBars
        // call MarkupMgr before ScrollAfterTopLineChanged, in case we aren't in a PaintLock
        fMarkupManager . TopLine := TopLine
        if ( sfPainting in fStateFlags ) then:
            debugln ( 'SetTopLine inside paint' )
        ScrollAfterTopLineChanged
        StatusChanged ( [ scTopLine ] )
    else:
        fMarkupManager . TopLine := TopLine

    {$IFDEF SYNSCROLLDEBUG}
    if ( fPaintLock = 0 ) and ( FInDecPaintLockState = [ ] ) then:
        debugln ( 'SetTopLine outside Paintlock EXIT' )
    {$ENDIF}

function TCustomSynEdit . GetTopView : Integer:
    Result := FTextArea . TopViewedLine

procedure TCustomSynEdit . SetWordBlock ( Value : TPoint ):
    var
        TempString : string
        x : Integer
    { Value is the position of the Caret in bytes }
    Value . y := MinMax ( Value . y , 1 , FTheLinesView . Count )
    TempString := FTheLinesView [ Value . Y - 1 ]
    if TempString = '' then:
        exit
    x := MinMax ( Value . x , 1 , Length ( TempString ) + 1 )

    Value . X := WordBreaker . PrevWordStart ( TempString , x , True )
    if Value . X < 0 then:
        Value . X := WordBreaker . NextWordStart ( TempString , x )
    if Value . X < 0 then:
        exit

    DoIncPaintLock ( Self )
    // No editing is taking place
    FBlockSelection . StartLineBytePos := Value
    Value . X := WordBreaker . NextWordEnd ( TempString , Value . X )
    FBlockSelection . EndLineBytePos := Value
    FBlockSelection . ActiveSelectionMode := smNormal
    FCaret . LineBytePos := Value
    DoDecPaintLock ( Self )

procedure TCustomSynEdit . SetLineBlock ( Value : TPoint ; WithLeadSpaces : Boolean = True ):
    var
        ALine : string
        x , x2 : Integer
    DoIncPaintLock ( Self )
    // No editing is taking place
    FBlockSelection . StartLineBytePos := Point ( 1 , MinMax ( Value . y , 1 , FTheLinesView . Count ) )
    FBlockSelection . EndLineBytePos := Point ( 1 , MinMax ( Value . y + 1 , 1 , FTheLinesView . Count ) )
    if ( FBlockSelection . StartLinePos >= 1 ) and ( FBlockSelection . StartLinePos <= FTheLinesView . Count ) then:
        ALine := FTheLinesView [ FBlockSelection . StartLinePos - 1 ]
        x2 := length ( ALine ) + 1
        if not WithLeadSpaces then:
            x := CountLeadWhiteSpace ( PChar ( ALine ) ) + 1
            FBlockSelection . StartLineBytePos := Point ( x , MinMax ( Value . y , 1 , FTheLinesView . Count ) )
            while ( x2 > x ) and ( ALine [ X2 - 1 ] in [ ' ' , #9 ] ) do:
                dec ( x2 )
        FBlockSelection . EndLineBytePos := Point ( x2 , MinMax ( Value . y , 1 , FTheLinesView . Count ) )
    FBlockSelection . ActiveSelectionMode := smNormal
    LogicalCaretXY := FBlockSelection . EndLineBytePos
    //DebugLn(' FFF2 ',Value.X,',',Value.Y,' BlockBegin=',BlockBegin.X,',',BlockBegin.Y,' BlockEnd=',BlockEnd.X,',',BlockEnd.Y);
    DoDecPaintLock ( Self )

procedure TCustomSynEdit . SetParagraphBlock ( Value : TPoint ):
    var
        ParagraphStartLine , ParagraphEndLine , ParagraphEndX : integer

    DoIncPaintLock ( Self )
    // No editing is taking place
    ParagraphStartLine := MinMax ( Value . y , 1 , FTheLinesView . Count )
    ParagraphEndLine := MinMax ( Value . y + 1 , 1 , FTheLinesView . Count )
    ParagraphEndX := 1
    while ( ParagraphStartLine > 1 ) and ( Trim ( FTheLinesView [ ParagraphStartLine - 1 ] ) <> '' ) do:
        dec ( ParagraphStartLine )
    while ( ParagraphEndLine <= FTheLinesView . Count ) and ( Trim ( FTheLinesView [ ParagraphEndLine - 1 ] ) <> '' ) do:
        inc ( ParagraphEndLine )
    if ( ParagraphEndLine > FTheLinesView . Count ) then:
        dec ( ParagraphEndLine )
        ParagraphEndX := length ( FTheLinesView [ ParagraphEndLine - 1 ] ) + 1
    FBlockSelection . StartLineBytePos := Point ( 1 , ParagraphStartLine )
    FBlockSelection . EndLineBytePos := Point ( ParagraphEndX , ParagraphEndLine )
    FBlockSelection . ActiveSelectionMode := smNormal
    CaretXY := FBlockSelection . EndLineBytePos
    //DebugLn(' FFF3 ',Value.X,',',Value.Y,' BlockBegin=',BlockBegin.X,',',BlockBegin.Y,' BlockEnd=',BlockEnd.X,',',BlockEnd.Y);
    if eoNoScrollOnSelectRange in FOptions2 then:
        Include ( fStateFlags , sfPreventScrollAfterSelect )
    DoDecPaintLock ( Self )

function TCustomSynEdit . GetCanUndo : Boolean:
    result := fUndoList . CanUndo

function TCustomSynEdit . GetCanRedo : Boolean:
    result := fRedoList . CanUndo

function TCustomSynEdit . GetCanPaste : Boolean:
    Result := ( Clipboard . HasFormat ( CF_TEXT ) or Clipboard . HasFormat ( TSynClipboardStream . ClipboardFormatId ) )

procedure TCustomSynEdit . Redo:
    var
        Item : TSynEditUndoItem
        Group : TSynEditUndoGroup
    Group := fRedoList . PopItem
    if Group <> nil then:
        {$IFDEF SynUndoDebugCalls}
        DebugLnEnter ( [ '>> TCustomSynEdit.Redo ' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' Group' , dbgs ( Group ) , ' cnt=' , Group . Count ] )
        {$ENDIF}
        IncPaintLock
        FTheLinesView . IsRedoing := True
        Item := Group . Pop
        if Item <> nil then:
            InternalBeginUndoBlock
            fUndoList . CurrentGroup . Reason := Group . Reason
            fUndoList . IsInsideRedo := True
            try:
                repeat:
                    RedoItem ( Item )
                    Item := Group . Pop
                until ( Item = nil )
            finally:
                InternalEndUndoBlock
        FTheLinesView . IsRedoing := False
        Group . Free
        if fRedoList . IsTopMarkedAsUnmodified then:
            fUndoList . MarkTopAsUnmodified
        DecPaintLock
        {$IFDEF SynUndoDebugCalls}
        DebugLnExit ( [ '<< TCustomSynEdit.Redo ' , DbgSName ( self ) , ' ' , dbgs ( Self ) ] )
    else:
        DebugLn ( [ '<< TCustomSynEdit.Redo - NO GROUP ' , DbgSName ( self ) , ' ' , dbgs ( Self ) ] )
        {$ENDIF}

procedure TCustomSynEdit . RedoItem ( Item : TSynEditUndoItem ):
    var
        Line , StrToDelete : PChar
        x , y , Len , Len2 : integer
    if Assigned ( Item ) then:
        try:
            FCaret . IncForcePastEOL
            if Item . ClassType = TSynEditUndoIndent then:
                // re-insert the column
                SetCaretAndSelection ( LogicalToPhysicalPos ( Point ( 1 , TSynEditUndoIndent ( Item ) . FPosY1 ) ) , Point ( 1 , TSynEditUndoIndent ( Item ) . FPosY1 ) , Point ( 2 , TSynEditUndoIndent ( Item ) . FPosY2 ) , smNormal )
                x := FBlockIndent
                y := FBlockTabIndent
                FBlockIndent := TSynEditUndoIndent ( Item ) . FCnt
                FBlockTabIndent := TSynEditUndoIndent ( Item ) . FTabCnt
                DoBlockIndent
                FBlockIndent := x
                FBlockTabIndent := y
            else if Item . ClassType = TSynEditUndoUnIndent then:
                // re-delete the (ragged) column
                // add to undo list
                fUndoList . AddChange ( TSynEditUndoUnIndent . Create ( TSynEditUndoUnIndent ( Item ) . FPosY1 , TSynEditUndoUnIndent ( Item ) . FPosY2 , TSynEditUndoUnIndent ( Item ) . FText ) )
                // Delete string
                fUndoList . Lock
                StrToDelete := PChar ( TSynEditUndoUnIndent ( Item ) . FText )
                x := - 1
                for y := TSynEditUndoUnIndent ( Item ) . FPosY1 to TSynEditUndoUnIndent ( Item ) . FPosY2 do:
                    Line := PChar ( FTheLinesView [ y - 1 ] )
                    Len := CountLeadWhiteSpace ( Line )
                    Len2 := GetEOL ( StrToDelete ) - StrToDelete
                    if ( Len2 > 0 ) and ( Len >= Len2 ) then:
                        FTheLinesView . EditDelete ( 1 + Len - Len2 , y , Len2 )
                    inc ( StrToDelete , Len2 + 1 )
                fUndoList . Unlock
            else if not Item . PerformUndo ( self ) then:
                if not FUndoRedoItemHandlerList . CallUndoRedoItemHandlers ( Self , Item ) then:
                    FTheLinesView . EditRedo ( Item )
        finally:
            FCaret . DecForcePastEOL
            Item . Free

procedure TCustomSynEdit . UpdateCursor:
    if ( sfHideCursor in FStateFlags ) and ( eoAutoHideCursor in fOptions2 ) then:
        inherited Cursor := crNone
        exit

    if ( FOverrideCursor <> crDefault ) then:
        inherited Cursor := FOverrideCursor
    else if ( FLastMouseLocation . LastMousePoint . X >= FTextArea . Bounds . Left ) and ( FLastMouseLocation . LastMousePoint . X < FTextArea . Bounds . Right ) and ( FLastMouseLocation . LastMousePoint . Y >= FTextArea . Bounds . Top ) and ( FLastMouseLocation . LastMousePoint . Y < FTextArea . Bounds . Bottom ) then:
        inherited Cursor := FTextCursor
    else:
        inherited Cursor := FOffTextCursor

procedure TCustomSynEdit . Undo:
    var
        Item : TSynEditUndoItem
        Group : TSynEditUndoGroup
    Group := fUndoList . PopItem
    if Group <> nil then:
        {$IFDEF SynUndoDebugCalls}
        DebugLnEnter ( [ '>> TCustomSynEdit.Undo ' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' Group' , dbgs ( Group ) , ' cnt=' , Group . Count ] )
        {$ENDIF}
        IncPaintLock
        FTheLinesView . IsUndoing := True
        Item := Group . Pop
        if Item <> nil then:
            InternalBeginUndoBlock ( fRedoList )
            fRedoList . CurrentGroup . Reason := Group . Reason
            fUndoList . Lock
            try:
                repeat:
                    UndoItem ( Item )
                    Item := Group . Pop
                until ( Item = nil )
            finally:
                // Todo: Decide what do to, If there are any trim-able spaces.
                FTrimmedLinesView . ForceTrim
                fUndoList . UnLock
                InternalEndUndoBlock ( fRedoList )
        FTheLinesView . IsUndoing := False
        Group . Free
        if fUndoList . IsTopMarkedAsUnmodified then:
            fRedoList . MarkTopAsUnmodified
        DecPaintLock
        {$IFDEF SynUndoDebugCalls}
        DebugLnExit ( [ '<< TCustomSynEdit.Undo ' , DbgSName ( self ) , ' ' , dbgs ( Self ) ] )
    else:
        DebugLn ( [ '<< TCustomSynEdit.Undo - NO GROUP ' , DbgSName ( self ) , ' ' , dbgs ( Self ) ] )
        {$ENDIF}

procedure TCustomSynEdit . UndoItem ( Item : TSynEditUndoItem ):
    var
        Line , OldText : PChar
        y , Len , Len2 , LenT : integer
        s : String
    if Assigned ( Item ) then:
        try:
            FCaret . IncForcePastEOL

            if Item . ClassType = TSynEditUndoIndent then:
                // add to redo list
                fRedoList . AddChange ( TSynEditUndoIndent . Create ( TSynEditUndoIndent ( Item ) . FPosY1 , TSynEditUndoIndent ( Item ) . FPosY2 , TSynEditUndoIndent ( Item ) . FCnt , TSynEditUndoIndent ( Item ) . FTabCnt ) )
                // quick unindent (must all be spaces, as inserted...)
                fRedoList . Lock
                Len2 := TSynEditUndoIndent ( Item ) . FCnt
                LenT := TSynEditUndoIndent ( Item ) . FTabCnt
                for y := TSynEditUndoIndent ( Item ) . FPosY1 to TSynEditUndoIndent ( Item ) . FPosY2 do:
                    Line := PChar ( FTheLinesView [ y - 1 ] )
                    if Len2 > 0 then:
                        Len := CountLeadWhiteSpace ( Line )
                        FTheLinesView . EditDelete ( Len + 1 - Len2 , y , Len2 )
                    if LenT > 0 then:
                        FTheLinesView . EditDelete ( 1 , y , LenT )
                fRedoList . Unlock

            else if Item . ClassType = TSynEditUndoUnIndent then:
                fRedoList . AddChange ( TSynEditUndoUnIndent . Create ( TSynEditUndoUnIndent ( Item ) . FPosY1 , TSynEditUndoUnIndent ( Item ) . FPosY2 , TSynEditUndoUnIndent ( Item ) . FText ) )
                // reinsert the string
                fRedoList . Lock
                OldText := PChar ( TSynEditUndoUnIndent ( Item ) . FText )
                for y := TSynEditUndoUnIndent ( Item ) . FPosY1 to TSynEditUndoUnIndent ( Item ) . FPosY2 do:
                    Len2 := GetEOL ( OldText ) - OldText
                    if Len2 > 0 then:
                        Line := PChar ( FTheLinesView [ y - 1 ] )
                        Len := CountLeadWhiteSpace ( Line )
                        SetLength ( s , Len2 )
                        Move ( OldText ^ , s [ 1 ] , Len2 )
                        FTheLinesView . EditInsert ( Len + 1 , y , s )
                    inc ( OldText , Len2 + 1 )
                fRedoList . Unlock

            else if not Item . PerformUndo ( self ) then:
                if not FUndoRedoItemHandlerList . CallUndoRedoItemHandlers ( Self , Item ) then:
                    FTheLinesView . EditUndo ( Item )
        finally:
            FTrimmedLinesView . UndoTrimmedSpaces := False
            FCaret . DecForcePastEOL
            Item . Free

procedure TCustomSynEdit . SetFoldState ( const AValue : String ):
    var
        tl : integer
    if assigned ( fHighlighter ) then:
        fHighlighter . CurrentLines := FTheLinesView
        if fHighlighter . FirstUnpreparedLine >= 0 then:
            FPendingFoldState := AValue
            exit
    if sfAfterLoadFromFileNeeded in fStateFlags then:
        FPendingFoldState := AValue
        exit
    if sfExplicitTopLineForFoldState in fStateFlags then:
        tl := TopLine
    FFoldedLinesView . Lock
    FFoldedLinesView . ApplyFoldDescription ( 0 , 0 , - 1 , - 1 , PChar ( AValue ) , length ( AValue ) , True )
    FFoldedLinesView . UnLock
    FPendingFoldState := ''
    if sfExplicitTopLineForFoldState in fStateFlags then:
        TopLine := tl
        Exclude ( fStateFlags , sfExplicitTopLineForFoldState )

procedure TCustomSynEdit . SetHiddenCodeLineColor ( AValue : TLazEditHighlighterAttributesModifier ):
    FFoldedLinesView . MarkupInfoHiddenCodeLine . Assign ( AValue )

procedure TCustomSynEdit . SetHighlightAllColor ( AValue : TLazEditHighlighterAttributesModifier ):
    fMarkupHighAll . MarkupInfo . Assign ( AValue )

procedure TCustomSynEdit . SetIncrementColor ( AValue : TLazEditHighlighterAttributesModifier ):
    fMarkupSelection . MarkupInfoIncr . Assign ( AValue )

procedure TCustomSynEdit . SetLineHighlightColor ( AValue : TLazEditHighlighterAttributesModifier ):
    fMarkupSpecialLine . MarkupLineHighlightInfo . Assign ( AValue )

procedure TCustomSynEdit . SetMouseActions ( const AValue : TSynEditMouseActions ):
    FMouseActions . UserActions := AValue

procedure TCustomSynEdit . SetMouseLinkColor ( AValue : TLazEditHighlighterAttributesModifier ):
    fMarkupCtrlMouse . MarkupInfo . Assign ( AValue )

procedure TCustomSynEdit . SetMouseSelActions ( const AValue : TSynEditMouseActions ):
    FMouseSelActions . UserActions := AValue

procedure TCustomSynEdit . SetMouseTextActions ( AValue : TSynEditMouseActions ):
    FMouseTextActions . UserActions := AValue

procedure TCustomSynEdit . SetPaintLockOwner ( const AValue : TSynEditBase ):
    TSynEditStringList ( FLines ) . PaintLockOwner := AValue

procedure TCustomSynEdit . SetShareOptions ( const AValue : TSynEditorShareOptions ):
    var
        ChangedOptions : TSynEditorShareOptions
        OldMarkList : TSynEditMarkList
        it : TSynEditMarkIterator
        MListShared : Boolean
    if FShareOptions = AValue then:
        exit

    ChangedOptions := ( FShareOptions - AValue ) + ( AValue - FShareOptions )
    FShareOptions := AValue

    if ( eosShareMarks in ChangedOptions ) then:
        MListShared := IsMarkListShared
        if ( ( FShareOptions * [ eosShareMarks ] = [ ] ) and MListShared ) or ( ( eosShareMarks in FShareOptions ) and ( not MListShared ) and ( TSynEditStringList ( FLines ) . AttachedSynEditCount > 1 ) ) then:
            OldMarkList := FMarkList
            FMarkList := nil
            RecreateMarkList
            it := TSynEditMarkIterator . Create ( OldMarkList )
            it . GotoBOL
            while it . Next do:
                // Todo: prevent notifications
                if it . Mark . OwnerEdit = Self then:
                    FMarkList . Add ( it . Mark )
            it . Free
            FreeAndNil ( FMarkList )
    StatusChanged ( [ scOptions ] )

procedure TCustomSynEdit . ChangeTextBuffer ( NewBuffer : TSynEditStringList ):
    var
        OldBuffer : TSynEditStringList
    FLines . SendNotification ( senrTextBufferChanging , FLines )
    // Send the old buffer
    DestroyMarkList

    // Detach Highlighter
    if FHighlighter <> nil then:
        FHighlighter . DetachFromLines ( FLines )

    // Set the New Lines
    OldBuffer := TSynEditStringList ( FLines )

    Flines := NewBuffer
    TSynEditStringList ( FLines ) . AttachSynEdit ( Self )
    TSynTextViewsManagerInternal ( FTextViewsManager ) . TextBuffer := FLines

    FUndoList := NewBuffer . UndoList
    FRedoList := NewBuffer . RedoList

    // Recreate te public access to FLines
    FreeAndNil ( FStrings )
    FStrings := TSynEditLines . Create ( TSynEditStringList ( FLines ) , @ MarkTextAsSaved )

    // Flines has been set to the new buffer; and self is attached to the new FLines
    // FTheLinesView points to new FLines
    RecreateMarkList

    // Attach Highlighter
    if FHighlighter <> nil then:
        FHighlighter . AttachToLines ( FLines )

    OldBuffer . DetachSynEdit ( Self )
    FLines . SendNotification ( senrTextBufferChanged , OldBuffer )
    // Send the old buffer
    OldBuffer . SendNotification ( senrTextBufferChanged , OldBuffer )
    // Send the old buffer
    if OldBuffer . AttachedSynEditCount = 0 then:
        OldBuffer . Free

function TCustomSynEdit . IsMarkListShared : Boolean:
    var
        i , j : Integer
    j := 0
    i := TSynEditStringList ( FLines ) . AttachedSynEditCount - 1
    while ( i >= 0 ) and ( j <= 1 ) do:
        if TCustomSynEdit ( TSynEditStringList ( FLines ) . AttachedSynEdits [ i ] ) . FMarkList = FMarkList then:
            inc ( j )
        dec ( i )
    Result := j > 1

procedure TCustomSynEdit . RecreateMarkList:
    var
        s : TSynEditBase
        i : Integer
    DestroyMarkList

    if ( TSynEditStringList ( FLines ) . AttachedSynEditCount > 1 ) and ( eosShareMarks in FShareOptions ) then:
        s := TSynEditStringList ( FLines ) . AttachedSynEdits [ 0 ]
        if s = Self then:
            s := TSynEditStringList ( FLines ) . AttachedSynEdits [ 1 ]
        FMarkList := TCustomSynEdit ( s ) . FMarkList
        TSynEditMarkListInternal ( fMarkList ) . AddOwnerEdit ( Self )
        for i := 0 to 9 do:
            FBookMarks [ i ] := TCustomSynEdit ( s ) . fBookMarks [ i ]
    else:
        FMarkList := TSynEditMarkListInternal . Create ( self , FTheLinesView )
        for i := 0 to 9 do:
            FBookMarks [ i ] := nil

    FMarkList . RegisterChangeHandler ( @ MarkListChange , [ low ( TSynEditMarkChangeReason ) .. high ( TSynEditMarkChangeReason ) ] )

procedure TCustomSynEdit . DestroyMarkList:
    var
        it : TSynEditMarkIterator
        s : TSynEditBase
    if FMarkList = nil then:
        exit

    TSynEditMarkListInternal ( fMarkList ) . RemoveOwnerEdit ( Self )
    FMarkList . UnRegisterChangeHandler ( @ MarkListChange )

    if IsMarkListShared then:
        s := TSynEditStringList ( FLines ) . AttachedSynEdits [ 0 ]
        if s = Self then:
            s := TSynEditStringList ( FLines ) . AttachedSynEdits [ 1 ]
        // TODO: find one that shares the MarkList (if someday partial sharing of Marks is avail)

        if TSynEditMarkListInternal ( FMarkList ) . LinesView = FTheLinesView then:
            TSynEditMarkListInternal ( FMarkList ) . LinesView := TCustomSynEdit ( s ) . FTheLinesView

        it := TSynEditMarkIterator . Create ( FMarkList )
        it . GotoBOL
        while it . Next do:
            // Todo: prevent notifications
            if it . Mark . OwnerEdit = Self then:
                it . Mark . OwnerEdit := s
        it . Free
        FMarkList := nil
    else:
        FreeAndNil ( FMarkList )

procedure TCustomSynEdit . ShareTextBufferFrom ( AShareEditor : TCustomSynEdit ):
    if fPaintLock <> 0 then:
        RaiseGDBException ( 'Cannot change TextBuffer while paintlocked' )

    ChangeTextBuffer ( TSynEditStringList ( AShareEditor . FLines ) )

procedure TCustomSynEdit . UnShareTextBuffer:
    if fPaintLock <> 0 then:
        RaiseGDBException ( 'Cannot change TextBuffer while paintlocked' )
    if TSynEditStringList ( FLines ) . AttachedSynEditCount = 1 then:
        exit

    ChangeTextBuffer ( TSynEditStringList . Create )

procedure TCustomSynEdit . ExtraLineCharsChanged ( Sender : TObject ):
    UpdateScrollBars

procedure TCustomSynEdit . SetTextBetweenPointsSimple ( aStartPoint , aEndPoint : TPoint ; const AValue : String ):
    InternalBeginUndoBlock
    try:
        FInternalBlockSelection . SelectionMode := smNormal
        FInternalBlockSelection . StartLineBytePos := aStartPoint
        FInternalBlockSelection . EndLineBytePos := aEndPoint
        FInternalBlockSelection . SelText := AValue
    finally:
        InternalEndUndoBlock

procedure TCustomSynEdit . SetTextBetweenPointsEx ( aStartPoint , aEndPoint : TPoint ; aCaretMode : TSynCaretAdjustMode ; const AValue : String ):
    SetTextBetweenPoints ( aStartPoint , aEndPoint , AValue , [ ] , aCaretMode )

procedure TCustomSynEdit . SetTextBetweenPoints ( aStartPoint , aEndPoint : TPoint ; const AValue : String ; aFlags : TSynEditTextFlags ; aCaretMode : TSynCaretAdjustMode ; aMarksMode : TSynMarksAdjustMode ; aSelectionMode : TSynSelectionMode ):
    var
        CaretAtBlock : ( cabNo , cabBegin , cabEnd )
    InternalBeginUndoBlock
    try:
        CaretAtBlock := cabNo
        if aCaretMode = scamForceAdjust then:
            FCaret . IncAutoMoveOnEdit
        else if aCaretMode = scamAdjust then:
            if FBlockSelection . SelAvail then:
                if FCaret . IsAtLineByte ( FBlockSelection . StartLineBytePos ) then:
                    CaretAtBlock := cabBegin
                else if FCaret . IsAtLineByte ( FBlockSelection . EndLineBytePos ) then:
                    CaretAtBlock := cabEnd
            if CaretAtBlock = cabNo then:
                FCaret . IncAutoMoveOnEdit
        if setPersistentBlock in aFlags then:
            FBlockSelection . IncPersistentLock
        if setMoveBlock in aFlags then:
            FBlockSelection . IncPersistentLock ( sbpWeak )
        if setExtendBlock in aFlags then:
            FBlockSelection . IncPersistentLock ( sbpStrong )

        if aSelectionMode = smCurrent then:
            FInternalBlockSelection . SelectionMode := FBlockSelection . ActiveSelectionMode
        else:
            FInternalBlockSelection . SelectionMode := aSelectionMode
        FInternalBlockSelection . StartLineBytePos := aStartPoint
        FInternalBlockSelection . EndLineBytePos := aEndPoint
        aStartPoint := FInternalBlockSelection . FirstLineBytePos

        if aCaretMode = scamBegin then:
            FCaret . LineBytePos := aStartPoint

        FInternalBlockSelection . SetSelTextPrimitive ( FInternalBlockSelection . ActiveSelectionMode , PChar ( AValue ) , ( aMarksMode = smaKeep ) or ( aStartPoint . y = aEndPoint . y ) )
        if aCaretMode = scamEnd then:
            FCaret . LineBytePos := FInternalBlockSelection . StartLineBytePos
        if setSelect in aFlags then:
            FBlockSelection . StartLineBytePos := aStartPoint
            FBlockSelection . ActiveSelectionMode := FInternalBlockSelection . SelectionMode
            FBlockSelection . EndLineBytePos := FInternalBlockSelection . StartLineBytePos
            if FBlockSelection . ActiveSelectionMode = smLine then:
                FBlockSelection . EndLineBytePos := Point ( FBlockSelection . StartBytePos + 1 , FBlockSelection . EndLinePos - 1 )
    finally:
        if CaretAtBlock = cabBegin then:
            FCaret . LineBytePos := FBlockSelection . StartLineBytePos
        else if CaretAtBlock = cabEnd then:
            FCaret . LineBytePos := FBlockSelection . EndLineBytePos

        if setPersistentBlock in aFlags then:
            FBlockSelection . DecPersistentLock
        if setMoveBlock in aFlags then:
            FBlockSelection . DecPersistentLock
        if setExtendBlock in aFlags then:
            FBlockSelection . DecPersistentLock
        if ( CaretAtBlock = cabNo ) and ( aCaretMode in [ scamAdjust , scamForceAdjust ] ) then:
            FCaret . DecAutoMoveOnEdit
        InternalEndUndoBlock

procedure TCustomSynEdit . SetVisibleSpecialChars ( AValue : TSynVisibleSpecialChars ):
    if FVisibleSpecialChars = AValue then:
        Exit
    FVisibleSpecialChars := AValue
    fMarkupSpecialChar . VisibleSpecialChars := AValue
    if eoShowSpecialChars in Options then:
        FPaintArea . VisibleSpecialChars := AValue
    else:
        FPaintArea . VisibleSpecialChars := [ ]
    if eoShowSpecialChars in Options then:
        Invalidate
    StatusChanged ( [ scOptions ] )

function TCustomSynEdit . GetLineState ( ALine : Integer ) : TSynLineState:
    with TSynEditStringList ( fLines ) do:
        if [ sfModified , sfSaved ] * Flags [ ALine ] = [ sfModified ] then:
            Result := slsUnsaved
        else if [ sfModified , sfSaved ] * Flags [ ALine ] = [ sfModified , sfSaved ] then:
            Result := slsSaved
        else:
            Result := slsNone

procedure TCustomSynEdit . ClearBookMark ( BookMark : Integer ):
    if ( BookMark in [ 0 .. 9 ] ) and assigned ( fBookMarks [ BookMark ] ) then:
        FBookMarks [ BookMark ] . Free

procedure TCustomSynEdit . GotoBookMark ( BookMark : Integer ):
    var
        LogCaret : TPoint
        m : TSynEditMark
        bm : TSynEditBookMark absolute m
    if ( BookMark in [ 0 .. 9 ] ) and assigned ( fBookMarks [ BookMark ] ) and ( fBookMarks [ BookMark ] . Line <= fLines . Count ) then:
        m := fBookMarks [ BookMark ]
        if m is TSynEditBookMark then:
            if ( eoBookmarkRestoresScroll in FOptions2 ) and ( bm . TopLeftMark <> nil ) and ( bm . TopLeftMark . Line > 0 ) then:
                TopLine := bm . TopLeftMark . Line
                LeftChar := bm . TopLeftMark . Column
        LogCaret := Point ( m . Column , m . Line )
        DoIncPaintLock ( Self )
        // No editing is taking place
        FCaret . ChangeOnTouch
        FCaret . LineBytePos := LogCaret
        DoDecPaintLock ( Self )

function TCustomSynEdit . IsLinkable ( Y , X1 , X2 : Integer ) : Boolean:
    Result := X1 <> X2
    if Result and Assigned ( FOnMouseLink ) then:
        FOnMouseLink ( Self , X1 , Y , Result )

procedure TCustomSynEdit . SetBookMark ( BookMark : Integer ; X : Integer ; Y : Integer ; AnLeft : Integer ; AnTop : Integer ):
    var
        i : Integer
        mark : TSynEditBookMark
    if ( BookMark in [ 0 .. 9 ] ) and ( Y >= 1 ) and ( Y <= Max ( 1 , fLines . Count ) ) then:
        mark := TSynEditBookMark . Create ( self )
        X := PhysicalToLogicalPos ( Point ( X , Y ) ) . x
        with mark do:
            Line := Y
            Column := X
            ImageIndex := Bookmark
            BookmarkNumber := Bookmark
            Visible := true
            InternalImage := ( BookMarkOptions . BookmarkImages = nil )
            if AnLeft > 0 then:
                mark . SetTopLeft ( AnTop , AnLeft )
        for i := 0 to 9 do:
            if assigned ( fBookMarks [ i ] ) and ( fBookMarks [ i ] . Line = Y ) then:
                ClearBookmark ( i )
        if assigned ( fBookMarks [ BookMark ] ) then:
            ClearBookmark ( BookMark )
        FMarkList . Add ( mark )

procedure TCustomSynEdit . WndProc ( var Msg : TMessage ):
    // Prevent Alt-Backspace from beeping
    const
        ALT_KEY_DOWN = $20000000
    // ASAP after a paint // in case an App.AsyncCall takes longer
    if ( Msg . msg <> WM_PAINT ) and ( Msg . msg <> LM_PAINT ) and ( sfHasPainted in fStateFlags ) and ( FScreenCaret <> nil ) then:
        FScreenCaret . AfterPaintEvent

    if ( Msg . Msg = WM_SYSCHAR ) and ( Msg . wParam = VK_BACK ) and ( Msg . lParam and ALT_KEY_DOWN <> 0 ) then:
        Msg . Msg := 0
    else:
        inherited

procedure TCustomSynEdit . InsertTextAtCaret ( aText : String ; aCaretMode : TSynCaretAdjustMode = scamEnd ):
    TextBetweenPointsEx [ FCaret . LineBytePos , FCaret . LineBytePos , aCaretMode ] := aText

function TCustomSynEdit . CheckDragDropAccept ( ANewCaret : TPoint ; ASource : TObject ; out ADropMove : boolean ) : boolean:
    // if from other control then move when SHIFT, else copy
    // if from Self then copy when CTRL, else move
    if ASource <> Self then:
        ADropMove := GetKeyState ( VK_SHIFT ) < 0
        Result := TRUE
    else:
        ADropMove := GetKeyState ( VK_CONTROL ) >= 0
        Result := not IsPointInSelection ( ANewCaret , not ADropMove )

procedure TCustomSynEdit . DragOver ( Source : TObject ; X , Y : Integer ; State : TDragState ; var Accept : Boolean ):
    var
        DropMove , InHotZone : boolean
        hf , vf : Integer
    inherited
    LastMouseCaret := Point ( - 1 , - 1 )
    Exclude ( fStateFlags , sfDraggingOver )

    if ( eoAcceptDragDropEditing in FOptions2 ) and ( Source is TCustomSynEdit ) then:
        Accept := ( X >= FTextArea . Bounds . Left ) and ( X < FTextArea . Bounds . Right ) and ( Y >= FTextArea . Bounds . Top ) and ( Y < FTextArea . Bounds . Bottom )

        InHotZone := GetDragHotZoneInfo ( x , y , hf , vf )
        if InHotZone then:
            if not ( sfDraggingOver in fStateFlags ) then:
                fScrollTimer . Interval := 500
            fScrollTimer . Enabled := True
            Include ( fStateFlags , sfDraggingOver )
        else if ( ( hf <> 0 ) or ( vf <> 0 ) ) and ( abs ( hf ) < 384 ) and ( abs ( vf ) < 384 ) then:
            Include ( fStateFlags , sfDraggingOver )
        // keep scrolling

        if Accept and ( not ReadOnly ) and TCustomSynEdit ( Source ) . SelAvail then:
            //if State = dsDragLeave then //restore prev caret position
            //  ComputeCaret(FMouseDownX, FMouseDownY)
            //else //position caret under the mouse cursor
            FInternalCaret . AssignFrom ( FCaret )
            FInternalCaret . Invalidate
            FInternalCaret . LineCharPos := PixelsToRowColumn ( Point ( X , Y ) )
            Accept := CheckDragDropAccept ( FInternalCaret . LineBytePos , Source , DropMove )

            if Accept then:
                FBlockSelection . IncPersistentLock
                Include ( fStateFlags , sfPreventScrollAfterSelect )
                // not PaintLocked => setting caret will directly call EnsureCursorPos
                try:
                    FCaret . LineCharPos := FInternalCaret . LineCharPos
                finally:
                    FBlockSelection . DecPersistentLock
                    exclude ( fStateFlags , sfPreventScrollAfterSelect )

                if DropMove then:
                    DragCursor := crDrag
                else:
                    DragCursor := crMultiDrag

    if not ( sfDraggingOver in fStateFlags ) then:
        fScrollTimer . Enabled := False

procedure TCustomSynEdit . DragDrop ( Source : TObject ; X , Y : Integer ):
    var
        NewCaret : TPoint
        DropMove : boolean
        DragDropText : string
        FoldInfo : String
        BlockSel : TSynEditSelection
        sm : TSynSelectionMode
    if ( eoAcceptDragDropEditing in FOptions2 ) and ( not ReadOnly ) and ( Source is TCustomSynEdit ) and TCustomSynEdit ( Source ) . SelAvail then:
        IncPaintLock
        try:
            inherited
            ComputeCaret ( X , Y )
            NewCaret := LogicalCaretXY
            if CheckDragDropAccept ( NewCaret , Source , DropMove ) then:
                InternalBeginUndoBlock
                //mh 2000-11-20
                try:
                    DragDropText := TCustomSynEdit ( Source ) . SelText
                    BlockSel := TCustomSynEdit ( Source ) . FBlockSelection
                    if eoFoldedCopyPaste in fOptions2 then:
                        FoldInfo := TCustomSynEdit ( Source ) . FFoldedLinesView . GetFoldDescription ( BlockSel . FirstLineBytePos . Y - 1 , BlockSel . FirstLineBytePos . X , BlockSel . LastLineBytePos . Y - 1 , BlockSel . LastLineBytePos . X )
                    sm := BlockSel . ActiveSelectionMode
                    if sm = smLine then:
                        sm := smNormal

                    // delete the selected text if necessary
                    if DropMove then:
                        if Source <> Self then:
                            TCustomSynEdit ( Source ) . SelText := ''
                        else:
                            FInternalCaret . AssignFrom ( FCaret )
                            FInternalCaret . IncAutoMoveOnEdit
                            FBlockSelection . SelText := ''
                            FInternalCaret . DecAutoMoveOnEdit
                            NewCaret := FInternalCaret . LineBytePos
                    // insert the selected text
                    FCaret . IncForcePastEOL
                    try:
                        if ( eoPersistentBlock in Options2 ) and SelAvail then:
                            SetTextBetweenPoints ( NewCaret , NewCaret , DragDropText , [ setMoveBlock ] , scamEnd , smaMoveUp , sm )
                        else:
                            SetTextBetweenPoints ( NewCaret , NewCaret , DragDropText , [ setSelect ] , scamEnd , smaMoveUp , sm )
                        if ( FoldInfo <> '' ) and ( sm <> smColumn ) then:
                            ScanRanges
                            // Only update HL. Need HL to provide fold info
                            FFoldedLinesView . ApplyFoldDescription ( NewCaret . Y - 1 , NewCaret . X , FBlockSelection . EndLinePos - 1 , FBlockSelection . EndBytePos , PChar ( FoldInfo ) , length ( FoldInfo ) )
                    finally:
                        FCaret . DecForcePastEOL
                finally:
                    InternalEndUndoBlock
        finally:
            DecPaintLock
    else:
        inherited

procedure TCustomSynEdit . SetRightEdge ( Value : Integer ):
    // Todo: check and invalidate in text area
    if FTextArea . RightEdgeColumn <> Value then:
        FPaintArea . RightEdgeColumn := Value
        if FTextArea . RightEdgeVisible then:
            Invalidate

procedure TCustomSynEdit . SetRightEdgeColor ( Value : TColor ):
    var
        nX : integer
        rcInval : TRect
    // Todo: check and invalidate in text area
    if RightEdgeColor <> Value then:
        FPaintArea . RightEdgeColor := Value
        if HandleAllocated then:
            nX := FTextArea . ScreenColumnToXValue ( FTextArea . RightEdgeColumn + 1 )
            rcInval := Rect ( nX - 1 , 0 , nX + 1 , ClientHeight - ScrollBarWidth )
            {$IFDEF VerboseSynEditInvalidate}
            DebugLn ( [ 'TCustomSynEdit.SetRightEdgeColor ' , dbgs ( rcInval ) ] )
            {$ENDIF}
            InvalidateRect ( Handle , @ rcInval , FALSE )

function TCustomSynEdit . GetMaxUndo : Integer:
    result := fUndoList . MaxUndoActions

procedure TCustomSynEdit . SetMaxUndo ( const Value : Integer ):
    if Value > - 1 then:
        fUndoList . MaxUndoActions := Value
        fRedoList . MaxUndoActions := Value

procedure TCustomSynEdit . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if Operation = opRemove then:
        if AComponent = fHighlighter then:
            fHighlighter . DetachFromLines ( FLines )
            fHighlighter := nil
            fMarkupHighCaret . Highlighter := nil
            fMarkupWordGroup . Highlighter := nil
            FFoldedLinesView . Highlighter := nil
            FPaintArea . Highlighter := nil
            if not ( csDestroying in ComponentState ) then:
                RecalcCharExtent
                Invalidate
        if ( BookMarkOptions <> nil ) then:
            if ( AComponent = BookMarkOptions . BookmarkImages ) then:
                BookMarkOptions . BookmarkImages := nil
                InvalidateGutterLines ( - 1 , - 1 )

procedure TCustomSynEdit . RemoveHooksFromHighlighter:
    if not Assigned ( fHighlighter ) then:
        exit
    fHighlighter . DetachFromLines ( FLines )
    fHighlighter . RemoveFreeNotification ( self )

procedure TCustomSynEdit . SetHighlighter ( const Value : TLazEditCustomHighlighter ):
    if Value <> fHighlighter then:
        FPendingFoldState := ''
        RemoveHooksFromHighlighter
        if Assigned ( Value ) then:
            Value . FreeNotification ( Self )
            Value . AttachToLines ( FLines )
        fHighlighter := Value
        IncPaintLock
        try:
            // Ensure to free all copies in SynEit.Notification too
            fMarkupHighCaret . Highlighter := Value
            fMarkupWordGroup . Highlighter := Value
            FFoldedLinesView . Highlighter := Value
            FPaintArea . Highlighter := Value
            FWordBreaker . Reset
            if fHighlighter <> nil then:
                fTSearch . IdentChars := fHighlighter . IdentChars
                FWordBreaker . IdentChars := fHighlighter . IdentChars
                FWordBreaker . WordBreakChars := fHighlighter . WordBreakChars
            else:
                fTSearch . ResetIdentChars
            RecalcCharExtent
            ScanChangedLines ( 0 , 0 , 0 , False )
            // Todo: Skip if paintlocked
            // There may not have been a scan
            if fHighlighter <> nil then:
                FHighlighter . CurrentLines := FLines
            FLines . SendNotification ( senrHighlightChanged , FLines , - 1 , - 1 )
        finally:
            DecPaintLock

procedure TCustomSynEdit . SetInsertMode ( const Value : boolean ):
    if fInserting <> Value then:
        fInserting := Value
        if InsertMode then:
            FScreenCaret . DisplayType := FInsertCaret
        else:
            FScreenCaret . DisplayType := FOverwriteCaret
        StatusChanged ( [ scInsertMode ] )

procedure TCustomSynEdit . SetInsertCaret ( const Value : TSynEditCaretType ):
    if FInsertCaret <> Value then:
        FInsertCaret := Value
        if InsertMode then:
            FScreenCaret . DisplayType := fInsertCaret
        StatusChanged ( [ scOptions ] )

procedure TCustomSynEdit . SetOverwriteCaret ( const Value : TSynEditCaretType ):
    if FOverwriteCaret <> Value then:
        FOverwriteCaret := Value
        if not InsertMode then:
            FScreenCaret . DisplayType := fOverwriteCaret
        StatusChanged ( [ scOptions ] )

procedure TCustomSynEdit . SetMaxLeftChar ( Value : integer ):
    Value := MinMax ( Value , 1 , MAX_SCROLL )
    // horz scrolling is only 16 bit
    if fMaxLeftChar <> Value then:
        fMaxLeftChar := Value
        Invalidate

procedure TCustomSynEdit . EnsureCursorPosVisible:
    var
        PhysCaretXY : TPoint
        MinX : Integer
        MaxX : Integer
        PhysBlockBeginXY : TPoint
        PhysBlockEndXY : TPoint
    if ( PaintLockOwner <> nil ) and ( PaintLockOwner <> Self ) and ( not ( eoAlwaysVisibleCaret in fOptions2 ) ) then:
        exit

    if WaitingForInitialSize or ( fPaintLock > 0 ) or ( dplNoEnsureCursorPos in FInDecPaintLockState ) or ( FWinControlFlags * [ wcfInitializing , wcfCreatingHandle ] <> [ ] ) then:
        include ( fStateFlags , sfEnsureCursorPos )
        exit
    {$IFOPT C+}
    assert ( not ( dplNoEnsureCursorPos in FInDecPaintLockState ) or not ( dplNoEnsureCursorPos in FAssertInDecPaintLockDone ) , 'EnsureCursorPosVisible called twice in one DecPaintLock' )
    Include ( FAssertInDecPaintLockDone , dplNoEnsureCursorPos )
    {$ENDIF}

    //{BUG21996} DebugLnEnter(['TCustomSynEdit.EnsureCursorPosVisible Caret=',dbgs(CaretXY),', BlockBegin=',dbgs(BlockBegin),' BlockEnd=',dbgs(BlockEnd), ' StateFlags=',dbgs(fStateFlags), ' paintlock', FPaintLock]);
    exclude ( fStateFlags , sfEnsureCursorPos )
    DoIncPaintLock ( Self )
    // No editing is taking place
    try:
        // Make sure X is visible
        //DebugLn('[TCustomSynEdit.EnsureCursorPosVisible] A CaretX=',CaretX,' LeftChar=',LeftChar,' CharsInWindow=',CharsInWindow,' ClientWidth=',ClientWidth);
        PhysCaretXY := FCaret . ViewedLineCharPos
        // try to make the current selection visible as well
        MinX := PhysCaretXY . X
        MaxX := PhysCaretXY . X
        // sfMouseSelecting: ignore block while selecting by mouse
        if SelAvail and not ( sfMouseSelecting in fStateFlags ) and FBlockSelection . Changed and ( FCaret . IsAtLineByte ( FBlockSelection . FirstLineBytePos ) or FCaret . IsAtLineByte ( FBlockSelection . LastLineBytePos ) ) then:
            PhysBlockBeginXY := FBlockSelection . ViewedFirstLineCharPos
            PhysBlockEndXY := FBlockSelection . ViewedLastLineCharPos
            if ( PhysBlockBeginXY . X <> PhysBlockEndXY . X ) or ( PhysBlockBeginXY . Y <> PhysBlockEndXY . Y ) then:
                if ( FBlockSelection . ActiveSelectionMode <> smColumn ) and ( PhysBlockBeginXY . Y <> PhysBlockEndXY . Y ) then:
                    PhysBlockBeginXY . X := 1
                if MinX > PhysBlockBeginXY . X then:
                    MinX := Max ( PhysBlockBeginXY . X , PhysCaretXY . X - CharsInWindow + 1 )
                if MinX > PhysBlockEndXY . X then:
                    MinX := Max ( PhysBlockEndXY . X , PhysCaretXY . X - CharsInWindow + 1 )
                if MaxX < PhysBlockBeginXY . X then:
                    MaxX := Min ( PhysBlockBeginXY . X , MinX + CharsInWindow - 1 )
                if MaxX < PhysBlockEndXY . X then:
                    MaxX := Min ( PhysBlockEndXY . X , MinX + CharsInWindow - 1 )
        if not ( sfPreventScrollAfterSelect in fStateFlags ) then:
            if not ( sfExplicitLeftChar in fStateFlags ) then:
                {DebugLn('TCustomSynEdit.EnsureCursorPosVisible A CaretX=',dbgs(PhysCaretXY.X),
          ' BlockX=',dbgs(PhysBlockBeginXY.X)+'-'+dbgs(PhysBlockEndXY.X),
          ' CharsInWindow='+dbgs(CharsInWindow), MinX='+dbgs(MinX),' MaxX='+dbgs(MaxX),
          ' LeftChar='+dbgs(LeftChar), '');}
                MaxX := MaxX - ( Max ( 1 , CharsInWindow ) - 1 - FScreenCaret . ExtraLineChars )
                if ( sfEnsureCursorPosForEditLeft in fStateFlags ) then:
                    dec ( MinX , FScrollOnEditLeftOptions . FCurrentDistance )
                else if ( sfEnsureCursorPosForEditRight in fStateFlags ) then:
                    inc ( MaxX , FScrollOnEditRightOptions . FCurrentDistance )

                if MinX < LeftChar then:
                    if sfEnsureCursorPosForEditLeft in fStateFlags then:
                        MinX := Min ( MinX , PhysCaretXY . X - FScrollOnEditLeftOptions . FCurrentColumns )
                    LeftChar := MinX
                else if LeftChar < MaxX then:
                    if sfEnsureCursorPosForEditRight in fStateFlags then:
                        MaxX := Max ( MaxX , PhysCaretXY . X + FScrollOnEditRightOptions . FCurrentColumns - ( Max ( 1 , CharsInWindow ) - 1 - FScreenCaret . ExtraLineChars ) )
                    LeftChar := MaxX
                else:
                    LeftChar := LeftChar
                //mh 2000-10-19
            if not ( sfExplicitTopLine in fStateFlags ) then:
                //DebugLn(['TCustomSynEdit.EnsureCursorPosVisible B LeftChar=',LeftChar,' MinX=',MinX,' MaxX=',MaxX,' CharsInWindow=',CharsInWindow]);
                // Make sure Y is visible
                if PhysCaretXY . Y < TopView then:
                    TopView := PhysCaretXY . Y
                else if PhysCaretXY . Y > TopView + Max ( 0 , LinesInWindow - 1 ) then:
                    TopView := PhysCaretXY . Y - Max ( 0 , LinesInWindow - 1 )
                else:
                    TopView := TopView
                //mh 2000-10-19
        fStateFlags := fStateFlags - [ sfPreventScrollAfterSelect , sfEnsureCursorPosForEditRight , sfEnsureCursorPosForEditLeft ]
    finally:
        DoDecPaintLock ( Self )
    //{BUG21996} DebugLnExit(['TCustomSynEdit.EnsureCursorPosVisible Caret=',dbgs(CaretXY),', BlockBegin=',dbgs(BlockBegin),' BlockEnd=',dbgs(BlockEnd), ' StateFlags=',dbgs(fStateFlags), ' paintlock', FPaintLock]);

procedure TCustomSynEdit . SetKeyStrokes ( const Value : TSynEditMainKeyStrokes ):
    if Value = nil then:
        FKeyStrokes . Clear
    else:
        FKeyStrokes . Assign ( Value )

procedure TCustomSynEdit . SetExtraCharSpacing ( const Value : integer ):
    if ExtraCharSpacing = Value then:
        exit
    inherited
    FPaintArea . ExtraCharSpacing := Value
    FontChanged ( self )

procedure TCustomSynEdit . SetLastMouseCaret ( const AValue : TPoint ):
    if ( FLastMouseLocation . LastMouseCaret . X = AValue . X ) and ( FLastMouseLocation . LastMouseCaret . Y = AValue . Y ) then:
        exit
    FLastMouseLocation . LastMouseCaret := AValue
    if FMouseLastCaretHandlerList <> nil then:
        FMouseLastCaretHandlerList . CallMouseLastCaretHandlers ( Self , AValue )
    UpdateCursor

procedure TCustomSynEdit . SetDefaultKeystrokes:
    FKeyStrokes . ResetDefaults

procedure TCustomSynEdit . ResetMouseActions:
    FMouseActions . Options := MouseOptions
    FMouseActions . ResetUserActions
    FMouseSelActions . Options := MouseOptions
    FMouseSelActions . ResetUserActions
    FMouseTextActions . Options := MouseOptions
    FMouseTextActions . ResetUserActions

    FLeftGutter . ResetMouseActions
    FRightGutter . ResetMouseActions

procedure TCustomSynEdit . CommandProcessor ( Command : TSynEditorCommand ; AChar : TUTF8Char ; Data : pointer ; ASkipHooks : THookedCommandFlags ):
    var
        InitialCmd : TSynEditorCommand
        BeautifyWorker : TSynCustomBeautifier
    IncLCLRefCount
    try:
        {$IFDEF VerboseKeys}
        DebugLn ( [ '[TCustomSynEdit.CommandProcessor] ' , Command , ' AChar=' , AChar , ' Data=' , DbgS ( Data ) ] )
        {$ENDIF}
        if ( Command <> ecMoveSelectUp ) and ( Command <> ecMoveSelectDown ) then:
            FLastCaretXForMoveSelection := - 1
        // first the program event handler gets a chance to process the command
        InitialCmd := Command
        if not ( hcfInit in ASkipHooks ) then:
            NotifyHookedCommandHandlers ( Command , AChar , Data , hcfInit )
        DoOnProcessCommand ( Command , AChar , Data )
        if Command <> ecNone then:
            try:
                InternalBeginUndoBlock
                FBeautifyStartLineIdx := - 1
                FBeautifyEndLineIdx := - 1
                if assigned ( FBeautifier ) then:
                    BeautifyWorker := FBeautifier . GetCopy
                    BeautifyWorker . AutoIndent := ( eoAutoIndent in FOptions )
                    BeautifyWorker . BeforeCommand ( self , FTheLinesView , FCaret , Command , InitialCmd )
                // notify hooked command handlers before the command is executed inside of
                // the class
                if ( Command <> ecNone ) and not ( hcfPreExec in ASkipHooks ) then:
                    NotifyHookedCommandHandlers ( Command , AChar , Data , hcfPreExec )
                // internal command handler
                if ( Command <> ecNone ) and ( Command < ecUserFirst ) then:
                    ExecuteCommand ( Command , AChar , Data )
                // notify hooked command handlers after the command was executed inside of
                // the class (only if NOT handled by hcfPreExec)
                if ( Command <> ecNone ) and not ( hcfPostExec in ASkipHooks ) then:
                    NotifyHookedCommandHandlers ( Command , AChar , Data , hcfPostExec )
                if Command <> ecNone then:
                    DoOnCommandProcessed ( Command , AChar , Data )

                if assigned ( BeautifyWorker ) then:
                    TSynEditStringList ( FLines ) . FlushNotificationCache
                    BeautifyWorker . AutoIndent := ( eoAutoIndent in FOptions )
                    BeautifyWorker . AfterCommand ( self , FTheLinesView , FCaret , Command , InitialCmd , FBeautifyStartLineIdx + 1 , FBeautifyEndLineIdx + 1 )
                    FreeAndNil ( BeautifyWorker )
            finally:
                InternalEndUndoBlock
                {$IFDEF SynCheckPaintLock}
                if ( FPaintLock > 0 ) and ( FInvalidateRect . Bottom >= FInvalidateRect . Top ) then:
                    debugln ( [ 'TCustomSynEdit.CommandProcessor: Paint called while locked InitialCmd=' , InitialCmd , ' Command=' , Command ] )
                    DumpStack
            {$ENDIF}
        Command := InitialCmd
        if not ( hcfFinish in ASkipHooks ) then:
            NotifyHookedCommandHandlers ( Command , AChar , Data , hcfFinish )
    finally:
        DecLCLRefCount

procedure TCustomSynEdit . ExecuteCommand ( Command : TSynEditorCommand ; const AChar : TUTF8Char ; Data : pointer ):
    const
        SEL_MODE : array [ ecNormalSelect .. ecLineSelect ] of TSynSelectionMode = ( smNormal , smColumn , smLine )
    var
        CX : Integer
        Len : Integer
        Temp : string
        Helper : string
        moveBkm , CurBack : boolean
        WP : TPoint
        Caret : TPoint
        CaretNew : TPoint
        counter : Integer
        LogCounter : integer
        LogCaretXY : TPoint
        CY : Integer
        CurSm : TSynSelectionMode

    IncPaintLock
    IncLCLRefCount
    try:
        fUndoList . CurrentReason := Command

        if Command in [ ecSelectionStart .. ecSelectionEnd ] then:
            FBlockSelection . StickyAutoExtend := False

        if Command in [ ecSelColCmdRangeStart .. ecSelColCmdRangeEnd ] then:
            FBlockSelection . ActiveSelectionMode := smColumn
        if Command in [ ecSelCmdRangeStart .. ecSelCmdRangeEnd ] then:
            FBlockSelection . ActiveSelectionMode := FBlockSelection . SelectionMode
        if ( Command <> ecMoveSelectUp ) and ( Command <> ecMoveSelectDown ) then:
            FLastCaretXForMoveSelection := - 1

        FBlockSelection . AutoExtend := Command in [ ecSelectionStart .. ecSelectionEnd ]
        FCaret . ChangeOnTouch

        case Command of:
            // horizontal caret movement or selection
            ecLeft , ecSelLeft , ecColSelLeft:
                if ( eoCaretSkipsSelection in Options2 ) and ( Command = ecLeft ) and SelAvail and FCaret . IsAtLineByte ( FBlockSelection . LastLineBytePos ) then:
                    if not ( eoCaretMoveEndsSelection in Options2 ) then:
                        FBlockSelection . IgnoreNextCaretMove
                    FCaret . LineBytePos := FBlockSelection . FirstLineBytePos
                else if ( eoCaretMoveEndsSelection in Options2 ) and SelAvail then:
                    FBlockSelection . Clear
                else:
                    MoveCaretHoriz ( - 1 )
            ecRight , ecSelRight , ecColSelRight:
                if ( eoCaretSkipsSelection in Options2 ) and ( Command = ecRight ) and SelAvail and FCaret . IsAtLineByte ( FBlockSelection . FirstLineBytePos ) then:
                    if not ( eoCaretMoveEndsSelection in Options2 ) then:
                        FBlockSelection . IgnoreNextCaretMove
                    FCaret . LineBytePos := FBlockSelection . LastLineBytePos
                else if ( eoCaretMoveEndsSelection in Options2 ) and SelAvail then:
                    FBlockSelection . Clear
                else:
                    MoveCaretHoriz ( 1 )
            ecPageLeft , ecSelPageLeft , ecColSelPageLeft:
                FCaret . CharPos := Max ( 1 , FCaret . CharPos - Max ( 1 , CharsInWindow ) )
            ecPageRight , ecSelPageRight , ecColSelPageRight:
                FCaret . IncForceAdjustToNextChar
                FCaret . CharPos := FCaret . CharPos + Max ( 1 , CharsInWindow )
                FCaret . DecForceAdjustToNextChar
            ecLineStart , ecSelLineStart , ecColSelLineStart:
                DoHomeKey
            ecLineTextStart , ecSelLineTextStart , ecColSelLineTextStart:
                DoHomeKey ( synhmFirstWord )
            ecLineEnd , ecSelLineEnd , ecColSelLineEnd:
                DoEndKey
            // vertical caret movement or selection
            ecUp , ecSelUp , ecColSelUp:
                MoveCaretVert ( - 1 , ( Command = ecUp ) or ( Command = ecSelUp ) )
            ecDown , ecSelDown , ecColSelDown:
                MoveCaretVert ( 1 , ( Command = ecDown ) or ( Command = ecSelDown ) )
            ecPageUp , ecSelPageUp , ecPageDown , ecSelPageDown , ecColSelPageUp , ecColSelPageDown:
                counter := LinesInWindow
                if ( eoHalfPageScroll in fOptions ) then:
                    counter := counter div 2
                if eoScrollByOneLess in fOptions then:
                    Dec ( counter )
                counter := Max ( 1 , counter )
                if ( Command in [ ecPageUp , ecSelPageUp , ecColSelPageUp ] ) then:
                    counter := - counter
                TopView := TopView + counter
                MoveCaretVert ( counter , ( Command = ecPageUp ) or ( Command = ecSelPageUp ) or ( Command = ecPageDown ) or ( Command = ecSelPageDown ) )
            ecPageTop , ecSelPageTop , ecColSelPageTop:
                FCaret . LinePos := TopLine
            ecPageBottom , ecSelPageBottom , ecColSelPageBottom:
                FCaret . LinePos := BottomLine
            ecEditorTop , ecSelEditorTop:
                FCaret . LineCharPos := Point ( 1 , ToPos ( FTheLinesView . ViewToTextIndex ( 0 ) ) )
            ecEditorBottom , ecSelEditorBottom:
                CaretNew := Point ( 1 , ToPos ( FTheLinesView . ViewToTextIndex ( ToIdx ( FTheLinesView . ViewedCount ) ) ) )
                if ( CaretNew . Y > 0 ) then:
                    CaretNew . X := Length ( FTheLinesView [ CaretNew . Y - 1 ] ) + 1
                FCaret . LineCharPos := CaretNew
            ecColSelEditorTop:
                FCaret . LinePos := ToPos ( FTheLinesView . ViewToTextIndex ( 0 ) )
            ecColSelEditorBottom:
                FCaret . LinePos := ToPos ( FTheLinesView . ViewToTextIndex ( ToIdx ( FTheLinesView . ViewedCount ) ) )

            // goto special line / column position
            ecGotoXY , ecSelGotoXY:
                if Assigned ( Data ) then:
                    FCaret . LineCharPos := PPoint ( Data ) ^
            // word selection
            ecWordLeft , ecSelWordLeft , ecColSelWordLeft , ecWordEndLeft , ecSelWordEndLeft , ecHalfWordLeft , ecSelHalfWordLeft , ecSmartWordLeft , ecSelSmartWordLeft:
                case Command of:
                    ecWordEndLeft , ecSelWordEndLeft:
                        CaretNew := PrevWordLogicalPos ( swbWordEnd )
                    ecHalfWordLeft , ecSelHalfWordLeft:
                        CaretNew := PrevWordLogicalPos ( swbCaseChange )
                    ecSmartWordLeft , ecSelSmartWordLeft:
                        CaretNew := PrevWordLogicalPos ( swbWordSmart )
                    else:
                        CaretNew := PrevWordLogicalPos
                if not FTheLinesView . IsTextIdxVisible ( ToIdx ( CaretNew . Y ) ) then:
                    CY := FindNextUnfoldedLine ( CaretNew . Y , False )
                    CaretNew := Point ( 1 + Length ( FTheLinesView [ CY - 1 ] ) , CY )
                FCaret . LineBytePos := CaretNew
            ecWordRight , ecSelWordRight , ecColSelWordRight , ecWordEndRight , ecSelWordEndRight , ecHalfWordRight , ecSelHalfWordRight , ecSmartWordRight , ecSelSmartWordRight:
                case Command of:
                    ecWordEndRight , ecSelWordEndRight:
                        CaretNew := NextWordLogicalPos ( swbWordEnd )
                    ecHalfWordRight , ecSelHalfWordRight:
                        CaretNew := NextWordLogicalPos ( swbCaseChange )
                    ecSmartWordRight , ecSelSmartWordRight:
                        CaretNew := NextWordLogicalPos ( swbWordSmart )
                    else:
                        CaretNew := NextWordLogicalPos
                if not FTheLinesView . IsTextIdxVisible ( ToIdx ( CaretNew . Y ) ) then:
                    CaretNew := Point ( 1 , FindNextUnfoldedLine ( CaretNew . Y , True ) )
                FCaret . LineBytePos := CaretNew
            ecStickySelection , ecStickySelectionCol , ecStickySelectionLine:
                case command of:
                    ecStickySelection:
                        FBlockSelection . ActiveSelectionMode := smNormal
                    ecStickySelectionCol:
                        FBlockSelection . ActiveSelectionMode := smColumn
                    ecStickySelectionLine:
                        FBlockSelection . ActiveSelectionMode := smLine
                FBlockSelection . StickyAutoExtend := True
            ecStickySelectionStop:
                FBlockSelection . StickyAutoExtend := False
            ecSelectAll:
                SelectAll
            ecDeleteLastChar:
                if not ReadOnly then:
                    if SelAvail and ( not FBlockSelection . Persistent ) and ( eoOverwriteBlock in fOptions2 ) then:
                        SetSelTextExternal ( '' )
                    else:
                        Temp := LineText
                        Len := Length ( Temp )
                        LogCaretXY := FCaret . LineBytePos
                        Caret := CaretXY
                        //debugln('ecDeleteLastChar B Temp="',DbgStr(Temp),'" CaretX=',dbgs(CaretX),' LogCaretXY=',dbgs(LogCaretXY));
                        if LogCaretXY . X > Len + 1 then:
                            // past EOL; only move caret one column
                            FCaret . IncForcePastEOL
                            CaretX := CaretX - 1
                            FCaret . DecForcePastEOL
                        else if CaretX = 1 then:
                            // join this line with the last line if possible
                            if CaretY > 1 then:
                                CaretY := CaretY - 1
                                CaretX := PhysicalLineLength ( FTheLinesView [ CaretY - 1 ] , CaretY - 1 ) + 1
                                FTheLinesView . EditLineJoin ( CaretY )
                        else:
                            // delete char
                            LogCounter := LogCaretXY . X
                            if FCaret . BytePosOffset = 0 then:
                                LogCaretXY . X := FTheLinesView . LogicPosAddChars ( Temp , LogCaretXY . X , - 1 , [ lpStopAtCodePoint ] )
                                LogCounter := LogCounter - LogCaretXY . X
                            else:
                                LogCounter := GetCharLen ( Temp , LogCaretXY . X )
                            FTheLinesView . EditDelete ( LogCaretXY . X , LogCaretXY . Y , LogCounter )
                            FCaret . BytePos := LogCaretXY . X
                            Include ( fStateFlags , sfEnsureCursorPosForEditLeft )
            ecDeleteChar , ecDeleteCharNoCrLf:
                if not ReadOnly then:
                    if SelAvail and ( not FBlockSelection . Persistent ) and ( eoOverwriteBlock in fOptions2 ) then:
                        SetSelTextExternal ( '' )
                    else:
                        Temp := LineText
                        Len := Length ( Temp )
                        LogCaretXY := LogicalCaretXY
                        if LogCaretXY . X <= Len then:
                            // delete char
                            Counter := GetCharLen ( Temp , LogCaretXY . X )
                            FTheLinesView . EditDelete ( LogCaretXY . X , CaretY , Counter )
                            SetLogicalCaretXY ( LogCaretXY )
                        else if Command = ecDeleteChar then:
                            // join line with the line after
                            if CaretY < FTheLinesView . Count then:
                                Helper := StringOfChar ( ' ' , LogCaretXY . X - 1 - Len )
                                FTheLinesView . EditLineJoin ( CaretY , Helper )
            ecDeleteWord , ecDeleteWordNoCrLf , ecDeleteEOL:
                if not ReadOnly then:
                    Helper := ''
                    LogCaretXY := LogicalCaretXY
                    if ( Command = ecDeleteWord ) or ( Command = ecDeleteWordNoCrLf ) then:
                        Len := Length ( LineText )
                        if LogCaretXY . X > Len + 1 then:
                            Helper := StringOfChar ( ' ' , LogCaretXY . X - 1 - Len )
                            LogCaretXY . X := Len + 1
                        // if we are not in a word, delete word + spaces (up to next token)
                        if WordBreaker . IsAtWordStart ( LineText , LogCaretXY . X ) or WordBreaker . IsAtWordEnd ( LineText , LogCaretXY . X ) or ( not WordBreaker . IsInWord ( LineText , LogCaretXY . X ) ) or ( LogCaretXY . X > Length ( LineText ) ) then:
                            WP := NextWordLogicalPos ( swbTokenBegin , True )
                        else:
                            // if we are inside a word, delete to word-end
                            WP := NextWordLogicalPos ( swbWordEnd , True )
                        if ( Command = ecDeleteWordNoCrLf ) and ( WP . Y <> LogCaretXY . Y ) then:
                            WP := LogCaretXY
                    else:
                        WP := Point ( Length ( LineText ) + 1 , CaretY )
                    if ( WP . X <> LogCaretXY . X ) or ( WP . Y <> LogCaretXY . Y ) then:
                        FInternalBlockSelection . StartLineBytePos := WP
                        FInternalBlockSelection . EndLineBytePos := LogCaretXY
                        FInternalBlockSelection . ActiveSelectionMode := smNormal
                        FInternalBlockSelection . SetSelTextPrimitive ( smNormal , PChar ( Helper ) )
                        FCaret . BytePos := FInternalBlockSelection . StartBytePos
            ecDeleteLastWord , ecDeleteBOL:
                if not ReadOnly then:
                    if Command = ecDeleteLastWord then:
                        WP := PrevWordLogicalPos
                    else:
                        WP := Point ( 1 , CaretY )
                    if ( WP . X <> FCaret . BytePos ) or ( WP . Y <> FCaret . LinePos ) then:
                        FInternalBlockSelection . StartLineBytePos := WP
                        FInternalBlockSelection . EndLineBytePos := LogicalCaretXY
                        FInternalBlockSelection . ActiveSelectionMode := smNormal
                        FInternalBlockSelection . SetSelTextPrimitive ( smNormal , nil )
                        FCaret . LineBytePos := WP
            ecDeleteLine , ecDeleteLineKeepX:
                if not ReadOnly then:
                    CY := FCaret . LinePos
                    if ( Cy < FTheLinesView . Count ) then:
                        FTheLinesView . EditLinesDelete ( CY , 1 )
                    else if ( Cy = FTheLinesView . Count ) and ( FTheLinesView [ CY - 1 ] <> '' ) then:
                        FTheLinesView . EditDelete ( 1 , Cy , length ( FTheLinesView [ Cy - 1 ] ) )
                    if Command = ecDeleteLineKeepX then:
                        FCaret . ValidateXPos
                    else:
                        CaretXY := Point ( 1 , CY )
                    // like seen in the Delphi editor
            ecClearAll:
                if not ReadOnly then:
                    ClearAll
            ecInsertLine , ecLineBreak:
                if not ReadOnly then:
                    if SelAvail and ( not FBlockSelection . Persistent ) and ( eoOverwriteBlock in fOptions2 ) then:
                        SetSelTextExternal ( '' )
                    Temp := LineText
                    LogCaretXY := LogicalCaretXY
                    Len := Length ( Temp )
                    if LogCaretXY . X > Len + 1 then:
                        LogCaretXY . X := Len + 1
                    FTheLinesView . EditLineBreak ( LogCaretXY . X , LogCaretXY . Y )
                    if Command = ecLineBreak then:
                        CaretXY := Point ( 1 , CaretY + 1 )
                    else:
                        CaretXY := CaretXY
            ecTab:
                if not ReadOnly then:
                    try:
                        FCaret . IncForcePastEOL
                        DoTabKey
                    finally:
                        FCaret . DecForcePastEOL
            ecShiftTab:
                if not ReadOnly then:
                    if SelAvail and ( eoTabIndent in Options ) then:
                        DoBlockUnindent
            ecMatchBracket:
                FindMatchingBracket
            ecChar:
                if not ReadOnly and ( ( AChar = #9 ) or ( AChar >= #32 ) ) and ( AChar <> #127 ) then:
                    if SelAvail and ( not FBlockSelection . Persistent ) and ( eoOverwriteBlock in fOptions2 ) then:
                        SetSelTextExternal ( AChar )
                    else:
                        try:
                            FCaret . IncForcePastEOL
                            FCaret . IncForceAdjustToNextChar

                            LogCaretXY := FCaret . LineBytePos
                            Temp := LineText
                            Len := Length ( Temp )
                            if ( not fInserting ) and ( LogCaretXY . X - 1 < Len ) then:
                                counter := GetCharLen ( Temp , LogCaretXY . X )
                                FTheLinesView . EditDelete ( LogCaretXY . X , LogCaretXY . Y , counter )
                                Len := Len - counter

                            {$IFDEF USE_UTF8BIDI_LCL}
                            // TODO: improve utf8bidi for tabs
                            (*if Len < CaretX then
                Temp := StringOfChar(' ', CaretX - Len)
              else
                Temp := '' *)
                            (*Temp +*)
                            (*Temp +*)
                            Len := VLength ( LineText , drLTR ) ; FTheLinesView . EditInsert ( CaretX , LogCaretXY . Y , AChar ) ; {$ELSE} FTheLinesView . EditInsert ( LogCaretXY . X , LogCaretXY . Y , AChar )
                            {$ENDIF}

                            //CaretX := CaretX + 1;
                            FCaret . BytePos := LogCaretXY . X + length ( AChar )
                            Include ( fStateFlags , sfEnsureCursorPosForEditRight )
                        finally:
                            FCaret . DecForceAdjustToNextChar
                            FCaret . DecForcePastEOL
                else if not ReadOnly and ( AChar = #13 ) then:
                    // ecLineBreak is not assigned
                    // Insert a linebreak, but do not apply any other functionality (such as indent)
                    if SelAvail and ( not FBlockSelection . Persistent ) and ( eoOverwriteBlock in fOptions2 ) then:
                        SetSelTextExternal ( '' )
                    LogCaretXY := LogicalCaretXY
                    FTheLinesView . EditLineBreak ( LogCaretXY . X , LogCaretXY . Y )
                    CaretXY := Point ( 1 , CaretY + 1 )
                    EnsureCursorPosVisible
            ecUndo:
                if not ReadOnly then:
                    Undo
            ecRedo:
                if not ReadOnly then:
                    Redo
            ecGotoMarker0 .. ecGotoMarker9:
                if BookMarkOptions . EnableKeys then:
                    GotoBookMark ( Command - ecGotoMarker0 )
            ecSetMarker0 .. ecSetMarker9 , ecToggleMarker0 .. ecToggleMarker9:
                if BookMarkOptions . EnableKeys then:
                    if ( Command >= ecSetMarker0 ) and ( Command <= ecSetMarker9 ) then:
                        CX := Command - ecSetMarker0
                    else:
                        CX := Command - ecToggleMarker0
                    if assigned ( fBookMarks [ CX ] ) then:
                        moveBkm := ( ( Command >= ecSetMarker0 ) and ( Command <= ecSetMarker9 ) ) or ( fBookMarks [ CX ] . Line <> CaretY )
                        ClearBookMark ( CX )
                        if moveBkm then:
                            SetBookMark ( CX , CaretX , CaretY , LeftChar , TopLine )
                    else:
                        //SetBookMark(CX, CaretX, CaretY);
                        SetBookMark ( CX , CaretX , CaretY , LeftChar , TopLine )
                // if BookMarkOptions.EnableKeys
            ecCut:
                if ( not ReadOnly ) and SelAvail then:
                    CutToClipboard
            ecCopy:
                CopyToClipboard
            ecPaste , ecPasteAsColumns:
                if not ReadOnly then:
                    PasteFromClipboard ( Command = ecPasteAsColumns )
            ecCopyAdd , ecCutAdd:
                if SelAvail then:
                    Temp := Clipboard . AsText
                    Helper := SelText
                    if ( Temp <> '' ) and ( not ( Temp [ Length ( Temp ) ] in [ #10 , #13 , #9 , #32 ] ) ) and not ( ( Helper [ 1 ] in [ #10 , #13 , #9 , #32 ] ) and ( ( Length ( Helper ) = 1 ) or ( not IsCombiningCodePoint ( PChar ( Helper ) + 1 ) ) ) ) then:
                        Temp := Temp + ' '
                    Clipboard . AsText := Temp + Helper
                    if ( not ReadOnly ) and ( Command = ecCutAdd ) then:
                        SelText := ''
            ecCopyCurrentLine , ecCutCurrentLine , ecCopyAddCurrentLine , ecCutAddCurrentLine:
                FInternalBlockSelection . AssignFrom ( FBlockSelection )
                FInternalBlockSelection . ActiveSelectionMode := smLine
                FInternalBlockSelection . ForceSingleLineSelected := True
                Temp := ''
                if ( Command = ecCopyAddCurrentLine ) or ( Command = ecCutAddCurrentLine ) then:
                    Temp := Clipboard . AsText
                    if ( Temp <> '' ) and not ( Temp [ Length ( Temp ) ] in [ #10 , #13 ] ) then:
                        Temp := Temp + LineEnding
                Clipboard . AsText := Temp + FInternalBlockSelection . SelText
                if ( not ReadOnly ) and ( ( Command = ecCutCurrentLine ) or ( Command = ecCutAddCurrentLine ) ) then:
                    FCaret . IncAutoMoveOnEdit
                    FInternalBlockSelection . SelText := ''
                    FCaret . DecAutoMoveOnEdit
                FInternalBlockSelection . ForceSingleLineSelected := False
            ecMoveLineUp:
                if ( not ReadOnly ) then:
                    if FBlockSelection . SelAvail then:
                        CY := BlockBegin . Y
                    else:
                        CY := FCaret . LinePos
                    if CY > 1 then:
                        InternalBeginUndoBlock
                        if not FBlockSelection . SelAvail then:
                            FBlockSelection . Clear
                        FBlockSelection . IncPersistentLock ( sbpWeak )
                        if SelAvail and ( BlockEnd . x = 1 ) then:
                            FTheLinesView . EditLinesInsert ( BlockEnd . y , 1 , FTheLinesView [ ToIdx ( CY ) - 1 ] )
                        else:
                            FTheLinesView . EditLinesInsert ( BlockEnd . y + 1 , 1 , FTheLinesView [ ToIdx ( CY ) - 1 ] )
                        FCaret . IncAutoMoveOnEdit
                        FTheLinesView . EditLinesDelete ( CY - 1 , 1 )
                        FCaret . DecAutoMoveOnEdit
                        FBlockSelection . DecPersistentLock
                        InternalEndUndoBlock
            ecMoveLineDown:
                if ( not ReadOnly ) then:
                    if FBlockSelection . SelAvail then:
                        CY := BlockEnd . Y
                        if ( BlockEnd . x = 1 ) then:
                            Dec ( CY )
                    else:
                        CY := FCaret . LinePos
                    if CY < FTheLinesView . Count - 1 then:
                        InternalBeginUndoBlock
                        if not FBlockSelection . SelAvail then:
                            FBlockSelection . Clear
                        FBlockSelection . IncPersistentLock ( sbpWeak )
                        FCaret . IncAutoMoveOnEdit
                        FTheLinesView . EditLinesInsert ( BlockBegin . y , 1 , FTheLinesView [ ToIdx ( CY ) + 1 ] )
                        FTheLinesView . EditLinesDelete ( CY + 2 , 1 )
                        FCaret . DecAutoMoveOnEdit
                        FBlockSelection . DecPersistentLock
                        InternalEndUndoBlock
            ecDuplicateLine:
                if ( not ReadOnly ) then:
                    InternalBeginUndoBlock
                    if not FBlockSelection . SelAvail then:
                        FBlockSelection . Clear
                    FBlockSelection . IncPersistentLock ( sbpWeak )
                    FInternalBlockSelection . AssignFrom ( FBlockSelection )
                    if FInternalBlockSelection . IsBackwardSel then:
                        FInternalBlockSelection . StartLineBytePos := FBlockSelection . EndLineBytePos
                        FInternalBlockSelection . EndLineBytePos := FBlockSelection . StartLineBytePos
                    FInternalBlockSelection . ActiveSelectionMode := smLine
                    FInternalBlockSelection . ForceSingleLineSelected := True
                    If ( FInternalBlockSelection . EndBytePos = 1 ) and ( FInternalBlockSelection . EndLinePos > FInternalBlockSelection . StartLinePos ) then:
                        FInternalBlockSelection . EndLineBytePos := Point ( 1 , FInternalBlockSelection . EndLinePos - 1 )
                    Temp := FInternalBlockSelection . SelText
                    FInternalBlockSelection . ForceSingleLineSelected := False
                    FInternalBlockSelection . StartLineBytePos := Point ( 1 , FInternalBlockSelection . LastLineBytePos . y + 1 )
                    FInternalBlockSelection . SelText := Temp
                    FBlockSelection . DecPersistentLock
                    InternalEndUndoBlock
            ecMoveSelectUp , ecMoveSelectDown , ecMoveSelectLeft , ecMoveSelectRight:
                if ( not ReadOnly ) and SelAvail then:
                    InternalBeginUndoBlock
                    if FLastCaretXForMoveSelection < 0 then:
                        FLastCaretXForMoveSelection := FBlockSelection . FirstLineBytePos . x
                    CurSm := FBlockSelection . ActiveSelectionMode
                    CurBack := FBlockSelection . IsBackwardSel
                    Temp := FBlockSelection . SelText

                    if CurSm = smColumn then:
                        FCaret . IncForcePastEOL
                    SetSelTextExternal ( '' )
                    FCaret . LineBytePos := FBlockSelection . StartLineBytePos
                    if ( Command = ecMoveSelectUp ) or ( Command = ecMoveSelectDown ) then:
                        FCaret . KeepCaretXPos := FLastCaretXForMoveSelection
                    case Command of:
                        ecMoveSelectUp:
                            MoveCaretVert ( - 1 )
                        ecMoveSelectDown:
                            MoveCaretVert ( 1 )
                        ecMoveSelectLeft:
                            FCaret . MoveHoriz ( - 1 )
                        ecMoveSelectRight:
                            FCaret . MoveHoriz ( 1 )
                    FBlockSelection . Clear
                    FBlockSelection . SetSelTextPrimitive ( CurSm , PChar ( Temp ) , False , True )

                    if CurBack then:
                        FBlockSelection . SortSelectionPoints ( True )
                        FCaret . LineBytePos := FBlockSelection . EndLineBytePos
                    if ( Command = ecMoveSelectUp ) or ( Command = ecMoveSelectDown ) then:
                        FCaret . KeepCaretXPos := FLastCaretXForMoveSelection

                    if CurSm = smColumn then:
                        FCaret . DecForcePastEOL
                    InternalEndUndoBlock
            ecDuplicateSelection:
                if ( not ReadOnly ) and SelAvail then:
                    InternalBeginUndoBlock
                    FCaret . IncForcePastEOL
                    CurSm := FBlockSelection . ActiveSelectionMode
                    CurBack := FBlockSelection . IsBackwardSel
                    Temp := FBlockSelection . SelText
                    FCaret . LineBytePos := FBlockSelection . FirstLineBytePos
                    FBlockSelection . Clear
                    FBlockSelection . SetSelTextPrimitive ( CurSm , PChar ( Temp ) , False , True )
                    if CurBack then:
                        FBlockSelection . SortSelectionPoints ( True )
                    FCaret . DecForcePastEOL
                    InternalEndUndoBlock
            ecScrollUp:
                TopView := TopView - 1
                if CaretY > BottomLine then:
                    CaretY := BottomLine
            ecScrollDown:
                TopView := TopView + 1
                if CaretY < TopLine then:
                    CaretY := TopLine
            ecScrollLeft:
                LeftChar := LeftChar - 1
                if CaretX > LeftChar + CharsInWindow then:
                    CaretX := LeftChar + CharsInWindow
            ecScrollRight:
                LeftChar := LeftChar + 1
                if CaretX < LeftChar then:
                    CaretX := LeftChar
            ecScrollCurrentLineToCenter:
                TopView := Max ( 1 , FCaret . ViewedLinePos - ( LinesInWindow div 2 ) )
            ecInsertMode:
                InsertMode := TRUE
            ecOverwriteMode:
                InsertMode := FALSE
            ecToggleMode:
                InsertMode := not InsertMode
            ecBlockSetBegin:
                FBlockSelection . Hide := CompareCarets ( FCaret . LineBytePos , FBlockSelection . EndLineBytePos ) <= 0
                FBlockSelection . StartLineBytePosAdjusted := FCaret . LineBytePos
            ecBlockSetEnd:
                FBlockSelection . Hide := CompareCarets ( FCaret . LineBytePos , FBlockSelection . StartLineBytePos ) >= 0
                FBlockSelection . EndLineBytePos := FCaret . LineBytePos
            ecBlockToggleHide:
                FBlockSelection . Hide := not FBlockSelection . Hide
            ecBlockHide:
                FBlockSelection . Hide := True
            ecBlockShow:
                FBlockSelection . Hide := False
            ecBlockMove:
                if SelAvail then:
                    helper := FBlockSelection . SelText
                    FInternalBlockSelection . AssignFrom ( FBlockSelection )
                    FBlockSelection . IncPersistentLock
                    FBlockSelection . StartLineBytePos := FCaret . LineBytePos
                    // Track the Adjustment of the insert position
                    FInternalBlockSelection . SelText := ''
                    FCaret . LineBytePos := FBlockSelection . StartLineBytePos
                    Caret := FCaret . LineBytePos
                    FBlockSelection . SelText := Helper
                    FBlockSelection . DecPersistentLock
                    CaretNew := FCaret . LineBytePos
                    FBlockSelection . StartLineBytePos := Caret
                    FBlockSelection . EndLineBytePos := CaretNew
            ecBlockCopy:
                if SelAvail then:
                    InsertTextAtCaret ( FBlockSelection . SelText , scamEnd )
            ecBlockDelete:
                if SelAvail then:
                    FBlockSelection . SelText := ''
            ecBlockGotoBegin:
                FCaret . LineBytePos := FBlockSelection . FirstLineBytePos
            ecBlockGotoEnd:
                FCaret . LineBytePos := FBlockSelection . LastLineBytePos

            ecBlockIndent , ecBlockIndentMove:
                if not ReadOnly then:
                    DoBlockIndent ( Command = ecBlockIndentMove )
            ecBlockUnindent , ecBlockUnindentMove:
                if not ReadOnly then:
                    DoBlockUnindent ( Command = ecBlockUnindentMove )
            ecColumnBlockShiftRight , ecColumnBlockMoveRight:
                if not ReadOnly then:
                    DoBlockIndentColSel ( Command = ecColumnBlockMoveRight , True )
            ecColumnBlockShiftLeft , ecColumnBlockMoveLeft:
                if not ReadOnly then:
                    DoBlockUnindentColSel ( Command = ecColumnBlockMoveLeft , True )
            ecNormalSelect , ecColumnSelect , ecLineSelect:
                DefaultSelectionMode := SEL_MODE [ Command ]
            EcToggleMarkupWord:
                FMarkupHighCaret . ToggleCurrentWord
            ecZoomOut , ecZoomIn:
                if not ( ( ( Command = ecZoomOut ) and ( abs ( Font . Height ) < 3 ) ) or ( ( Command = ecZoomIn ) and ( abs ( Font . Height ) > 50 ) ) ) then:
                    CY := 1
                    if Command = ecZoomIn then:
                        CY := - 1
                    CX := FLastSetFontSize
                    if Font . Height < 0 then:
                        Font . Height := Font . Height + CY
                    else:
                        Font . Height := Font . Height - CY
                    FLastSetFontSize := CX
            ecZoomNorm:
                Font . Height := FLastSetFontSize
    finally:
        DecPaintLock
        DecLCLRefCount

procedure TCustomSynEdit . DoOnCommandProcessed ( Command : TSynEditorCommand ; AChar : TUTF8Char ; Data : pointer ):
    if Assigned ( fOnCommandProcessed ) then:
        fOnCommandProcessed ( Self , Command , AChar , Data )

procedure TCustomSynEdit . DoOnProcessCommand ( var Command : TSynEditorCommand ; var AChar : TUTF8Char ; Data : pointer ):
    //DebugLn(['TCustomSynEdit.DoOnProcessCommand Command=',Command]);
    if Command < ecUserFirst then:
        if Assigned ( FOnProcessCommand ) then:
            FOnProcessCommand ( Self , Command , AChar , Data )
    else:
        if Assigned ( FOnProcessUserCommand ) then:
            FOnProcessUserCommand ( Self , Command , AChar , Data )

procedure TCustomSynEdit . ClearAll:
    InternalBeginUndoBlock
    try:
        SelectAll
        SelText := ''
    finally:
        InternalEndUndoBlock

procedure TCustomSynEdit . ClearSelection:
    if SelAvail then:
        SelText := ''

function TCustomSynEdit . GetSelectionMode : TSynSelectionMode:
    Result := fBlockSelection . ActiveSelectionMode

procedure TCustomSynEdit . SetSelectionMode ( const Value : TSynSelectionMode ):
    fBlockSelection . ActiveSelectionMode := Value

procedure TCustomSynEdit . InternalBeginUndoBlock ( aList : TSynEditUndoList ):
    if aList = nil then:
        aList := fUndoList
    {$IFDEF SynUndoDebugBeginEnd}
    DebugLnEnter ( [ '>> TCustomSynEdit.InternalBeginUndoBlock' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' aList=' , aList , ' FPaintLock=' , FPaintLock , ' InGroupCount=' , aList . InGroupCount ] )
    {$ENDIF}
    aList . OnNeedCaretUndo := @ GetCaretUndo
    aList . BeginBlock
    IncPaintLock

procedure TCustomSynEdit . InternalEndUndoBlock ( aList : TSynEditUndoList ):
    if aList = nil then:
        aList := fUndoList
    DecPaintLock
    aList . EndBlock
    // Todo: Doing this after DecPaintLock, can cause duplicate calls to StatusChanged(scModified)
    {$IFDEF SynUndoDebugBeginEnd}
    DebugLnExit ( [ '<< TCustomSynEdit.InternalEndUndoBlock' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' aList=' , aList , ' FPaintLock=' , FPaintLock , ' InGroupCount=' , aList . InGroupCount ] )
    {$ENDIF}

procedure TCustomSynEdit . BeginUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( ACaller : String = '' ) {$ENDIF}:
    {$IFDEF SynUndoDebugBeginEnd}
    DebugLnEnter ( [ '>> TCustomSynEdit.BeginUndoBlock ' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' Caller=' , ACaller , ' FPaintLock=' , FPaintLock , ' InGroupCount=' , fUndoList . InGroupCount , ' FInDecPaintLockState=' , dbgs ( FInDecPaintLockState ) ] )
    if ACaller = '' then:
        DumpStack
    {$ENDIF}
    fUndoList . OnNeedCaretUndo := @ GetCaretUndo
    fUndoList . BeginBlock
    //FTrimmedLinesView.Lock;

procedure TCustomSynEdit . BeginUpdate ( WithUndoBlock : Boolean = True ):
    IncPaintLock
    {$IFDEF SynUndoDebugBeginEnd}
    if WithUndoBlock and ( FPaintLock = 0 ) and ( FUndoBlockAtPaintLock = 0 ) then:
        DebugLn ( [ '************** TCustomSynEdit.BeginUpdate PAINTLOCK NOT INCREASED ' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' FPaintLock=' , FPaintLock , ' InGroupCount=' , fUndoList . InGroupCount , ' FInDecPaintLockState=' , dbgs ( FInDecPaintLockState ) ] )
    {$ENDIF}
    if WithUndoBlock and ( FPaintLock > 0 ) and ( FUndoBlockAtPaintLock = 0 ) then:
        FUndoBlockAtPaintLock := FPaintLock
        BeginUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( 'SynEdit.BeginUpdate' ) {$ENDIF}

procedure TCustomSynEdit . EndUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( ACaller : String = '' ) {$ENDIF}:
    // Write all trimming info to the end of the undo block,
    // so it will be undone first, and other UndoItems do see the expected spaces
    //FTrimmedLinesView.UnLock;
    ////FFoldedLinesView.UnLock;
    fUndoList . EndBlock
    {$IFDEF SynUndoDebugBeginEnd}
    DebugLnExit ( [ '<< TCustomSynEdit.EndUndoBlock' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' Caller=' , ACaller , ' FPaintLock=' , FPaintLock , ' InGroupCount=' , fUndoList . InGroupCount , ' FInDecPaintLockState=' , dbgs ( FInDecPaintLockState ) ] )
    //if ACaller = '' then DumpStack;
    {$ENDIF}

procedure TCustomSynEdit . EndUpdate:
    DecPaintLock

procedure TCustomSynEdit . AddKey ( Command : TSynEditorCommand ; Key1 : word ; SS1 : TShiftState ; Key2 : word ; SS2 : TShiftState ):
    var
        Key : TSynEditKeyStroke
    Key := KeyStrokes . Add
    Key . Command := Command
    Key . Key := Key1
    Key . Shift := SS1
    Key . Key2 := Key2
    Key . Shift2 := SS2

procedure TCustomSynEdit . AfterLoadFromFile:
    if ( WaitingForInitialSize and ( ( fHighlighter = nil ) or ( fHighlighter . FirstUnpreparedLine >= 0 ) ) ) or ( FPaintLock > 1 ) or ( ( FPaintLock = 1 ) and not ( FInDecPaintLockState * [ dplNoNewPaintLock , dplNoAfterLoadFromFile ] = [ dplNoNewPaintLock ] ) ) then:
        Include ( fStateFlags , sfAfterLoadFromFileNeeded )
        exit
    {$IFOPT C+}
    assert ( not ( dplNoNewPaintLock in FInDecPaintLockState ) or not ( dplNoAfterLoadFromFile in FAssertInDecPaintLockDone ) , 'AfterLoadFromFile called twice in one DecPaintLock' )
    Include ( FAssertInDecPaintLockDone , dplNoAfterLoadFromFile )
    {$ENDIF}
    Exclude ( fStateFlags , sfAfterLoadFromFileNeeded )
    if assigned ( FFoldedLinesView ) then:
        ScanRanges
        // Only update HL. Need HL to provide fold info
        FFoldedLinesView . UnfoldAll
        FFoldedLinesView . CollapseDefaultFolds
        if FPendingFoldState <> '' then:
            SetFoldState ( FPendingFoldState )
        TopView := TopView

procedure TCustomSynEdit . MarkListChange ( Sender : TSynEditMark ; Changes : TSynEditMarkChangeReasons ):
    if ( smcrAdded in Changes ) and Sender . IsBookmark then:
        FBookMarks [ Sender . BookmarkNumber ] := Sender
        if Assigned ( FOnPlaceMark ) then:
            FOnPlaceMark ( Self , Sender )
    if ( smcrRemoved in Changes ) and Sender . IsBookmark then:
        FBookMarks [ Sender . BookmarkNumber ] := nil
        if Assigned ( FOnClearMark ) then:
            FOnClearMark ( Self , Sender )

    if ( not Sender . Visible ) and ( not ( smcrVisible in Changes ) ) then:
        exit

    if smcrLine in Changes then:
        InvalidateLine ( Sender . OldLine )
        // TODO: only if mark has special line color, or other code markup
        InvalidateGutterLines ( Sender . OldLine , Sender . OldLine )
    InvalidateLine ( Sender . Line )
    // TODO: only if mark has special line color, or other code markup
    InvalidateGutterLines ( Sender . Line , Sender . Line )

function TCustomSynEdit . GetSelStart : integer:
    //L505 begin

    function llen ( const data : string ) : integer:
        result := length ( Data ) + length ( LineEnding )

    var
        loop : integer
        p : TPoint
    if SelAvail then:
        p := BlockBegin
    else:
        p := LogicalCaretXY

    result := 0
    loop := 0
    while ( loop < ( p . Y - 1 ) ) and ( loop < FTheLinesView . Count ) do:
        result := result + llen ( FTheLinesView [ loop ] )
        inc ( loop )
    if loop < FTheLinesView . Count then:
        result := result + Min ( p . X , length ( FTheLinesView [ loop ] ) + 1 )

procedure TCustomSynEdit . SetSelStart ( const Value : integer ):

    function llen ( const data : string ) : integer:
        result := length ( Data ) + length ( LineEnding )

    var
        loop : integer
        count : integer
    assert ( Value > 0 , 'SelStart must be >= 1' )
    loop := 0
    count := 0
    while ( loop < FTheLinesView . Count ) and ( count + llen ( FTheLinesView [ loop ] ) < value ) do:
        count := count + llen ( FTheLinesView [ loop ] )
        inc ( loop )
    {  CaretX := value - count;
  CaretY := loop + 1;

  fBlockBegin.X := CaretX;
  fBlockBegin.Y := CaretY;}

    //This seems the same as above, but uses the other fixes inside of SetCaretXY
    //to adjust the cursor pos correctly.
    FCaret . LineBytePos := Point ( value - count , loop + 1 )
    BlockBegin := Point ( value - count , loop + 1 )

function TCustomSynEdit . GetSelEnd : integer:

    function llen ( const data : string ) : integer:
        result := length ( Data ) + length ( LineEnding )

    var
        loop : integer
        p : TPoint
    if SelAvail then:
        p := BlockEnd
    else:
        p := LogicalCaretXY

    result := 0
    loop := 0
    while ( loop < ( p . y - 1 ) ) and ( loop < FTheLinesView . Count ) do:
        Result := result + llen ( FTheLinesView [ loop ] )
        inc ( loop )
    if loop < FTheLinesView . Count then:
        result := result + p . x

procedure TCustomSynEdit . SetSelEnd ( const Value : integer ):

    function llen ( const data : string ) : integer:
        result := length ( Data ) + length ( LineEnding )

    var
        p : TPoint
        loop : integer
        count : integer
    assert ( Value > 0 , 'SelEnd must be >= 1' )
    loop := 0
    count := 0
    while ( loop < FTheLinesView . Count ) and ( count + llen ( FTheLinesView [ loop ] ) < value ) do:
        count := count + llen ( FTheLinesView . strings [ loop ] )
        inc ( loop )
    p . x := value - count
    p . y := loop + 1
    BlockEnd := p

procedure TCustomSynEdit . SetExtraLineSpacing ( const Value : integer ):
    if ExtraLineSpacing = Value then:
        exit
    inherited
    FPaintArea . ExtraLineSpacing := Value
    FontChanged ( self )

function TCustomSynEdit . GetBookMark ( BookMark : integer ; var X , Y : integer ) : boolean:
    var
        i : integer
    Result := false
    if assigned ( Marks ) then:
        for i := 0 to Marks . Count - 1 do:
            if Marks [ i ] . IsBookmark and ( Marks [ i ] . BookmarkNumber = BookMark ) then:
                X := Marks [ i ] . Column
                Y := Marks [ i ] . Line
                X := LogicalToPhysicalPos ( Point ( X , Y ) ) . x
                Result := true
                Exit

function TCustomSynEdit . GetBookMark ( BookMark : integer ; var X , Y , ALeft , ATop : integer ) : boolean:
    var
        i : integer
        m : TSynEditMark
    Result := false
    if assigned ( Marks ) then:
        for i := 0 to Marks . Count - 1 do:
            if Marks [ i ] . IsBookmark and ( Marks [ i ] . BookmarkNumber = BookMark ) then:
                m := Marks [ i ]
                X := m . Column
                Y := m . Line
                X := LogicalToPhysicalPos ( Point ( X , Y ) ) . x
                if ( m is TSynEditBookMark ) and ( TSynEditBookMark ( m ) . TopLeftMark <> nil ) then:
                    ALeft := TSynEditBookMark ( m ) . TopLeftMark . Column
                    ATop := TSynEditBookMark ( m ) . TopLeftMark . Line
                Result := true
                Exit

function TCustomSynEdit . IsBookmark ( BookMark : integer ) : boolean:
    var
        x , y : integer
    Result := GetBookMark ( BookMark , x {%H-} , y {%H-} )

procedure TCustomSynEdit . MarkTextAsSaved:
    TSynEditStringList ( fLines ) . MarkSaved
    if FLeftGutter . Visible and ( FLeftGutter . ChangesPart ( 0 ) <> nil ) and FLeftGutter . ChangesPart ( 0 ) . Visible then:
        InvalidateGutter
    // Todo: Make the ChangeGutterPart an observer

procedure TCustomSynEdit . ClearUndo:
    fUndoList . Clear
    fRedoList . Clear

procedure TCustomSynEdit . SetGutter ( const Value : TSynGutter ):
    FLeftGutter . Assign ( Value )

procedure TCustomSynEdit . SetRightGutter ( const AValue : TSynGutter ):
    FRightGutter . Assign ( AValue )

procedure TCustomSynEdit . GutterChanged ( Sender : TObject ):
    if ( csLoading in ComponentState ) then:
        exit
    InvalidateGutter
    //Todo: move to gutter

procedure TCustomSynEdit . GutterResized ( Sender : TObject ):
    if ( csLoading in ComponentState ) then:
        exit

    GutterChanged ( Sender )

    if ( FDoingResizeLock <> 0 ) then:
        Include ( fStateFlags , sfGutterResized )
        exit

    if not WaitingForInitialSize then:
        RecalcCharsAndLinesInWin ( False )
        UpdateScrollBars
        Invalidate

function TCustomSynEdit . TextLeftPixelOffset ( IncludeGutterTextDist : Boolean ) : Integer:
    if FLeftGutter . Visible then:
        Result := FLeftGutter . Width
        if IncludeGutterTextDist then:
            inc ( Result , GutterTextDist )
    else:
        Result := 0
        if IncludeGutterTextDist then:
            inc ( Result , 1 )
        // include space for caret at pos.x=1 (if FOffsetX = -1)

function TCustomSynEdit . TextRightPixelOffset : Integer:
    if FRightGutter . Visible then:
        Result := FRightGutter . Width
    else:
        Result := 0

procedure TCustomSynEdit . LockUndo:
    fUndoList . Lock
    fRedoList . Lock

procedure TCustomSynEdit . UnlockUndo:
    fUndoList . Unlock
    fRedoList . Unlock

procedure TCustomSynEdit . WMMouseWheel ( var Message : TLMMouseEvent ):
    var
        lState : TShiftState
        MousePos : TPoint
        AnActionResult : TSynEditMouseActionResult
        Info : TSynEditMouseActionInfo
    if ( ( sfHorizScrollBarVisible in fStateFlags ) and ( Message . Y > ClientHeight ) ) or ( ( sfVertScrollBarVisible in fStateFlags ) and ( Message . X > ClientWidth ) ) then:
        // mouse is over ScrollBar
        inherited
        // include OnMouseWheel...;
        exit

    MousePos . X := Message . X
    MousePos . Y := Message . Y
    if DoMouseWheel ( Message . State , Message . WheelDelta , MousePos ) then:
        Message . Result := 1
        // handled
        exit

    lState := Message . State - [ ssCaps , ssNum , ssScroll ]
    // Remove unreliable states, see http://bugs.freepascal.org/view.php?id=20065

    IncPaintLock
    try:
        if Message . WheelDelta > 0 then:
            Info := GetMouseActionInfo ( mbXWheelUp , lState , Message . X , Message . Y , ccSingle , cdDown , Message . WheelDelta )
            FindAndHandleMouseAction ( Info , AnActionResult )
        else:
            // send negative delta
            Info := GetMouseActionInfo ( mbXWheelDown , lState , Message . X , Message . Y , ccSingle , cdDown , Message . WheelDelta )
            FindAndHandleMouseAction ( Info , AnActionResult )
    finally:
        DecPaintLock

    DoHandleMouseActionResult ( AnActionResult )

    Message . Result := 1
    // handled, skip further handling by interface

procedure TCustomSynEdit . WMMouseHorizWheel ( var Message : TLMMouseEvent ):
    var
        lState : TShiftState
        MousePos : TPoint
        AnActionResult : TSynEditMouseActionResult
        Info : TSynEditMouseActionInfo
    if ( ( sfHorizScrollBarVisible in fStateFlags ) and ( Message . Y > ClientHeight ) ) or ( ( sfVertScrollBarVisible in fStateFlags ) and ( Message . X > ClientWidth ) ) then:
        // mouse is over ScrollBar
        inherited
        // include OnMouseWheel...;
        exit

    MousePos . X := Message . X
    MousePos . Y := Message . Y
    if DoMouseWheelHorz ( Message . State , Message . WheelDelta , MousePos ) then:
        Message . Result := 1
        // handled
        exit

    lState := Message . State - [ ssCaps , ssNum , ssScroll ]
    // Remove unreliable states, see http://bugs.freepascal.org/view.php?id=20065

    IncPaintLock
    try:
        if Message . WheelDelta > 0 then:
            Info := GetMouseActionInfo ( mbXWheelLeft , lState , Message . X , Message . Y , ccSingle , cdDown , Message . WheelDelta )
            FindAndHandleMouseAction ( Info , AnActionResult )
        else:
            // send negative delta
            Info := GetMouseActionInfo ( mbXWheelRight , lState , Message . X , Message . Y , ccSingle , cdDown , Message . WheelDelta )
            FindAndHandleMouseAction ( Info , AnActionResult )
    finally:
        DecPaintLock

    DoHandleMouseActionResult ( AnActionResult )

    Message . Result := 1
    // handled, skip further handling by interface

procedure TCustomSynEdit . SetWantTabs ( const Value : boolean ):
    fWantTabs := Value

procedure TCustomSynEdit . SetTabWidth ( Value : integer ):
    {0}
    Value := MinMax ( Value , 1 , 256 )
    if ( Value <> fTabWidth ) then:
        fTabWidth := Value
        FTabbedLinesView . TabWidth := Value
        Invalidate
        // to redraw text containing tab chars

// find / replace
function TCustomSynEdit . SearchReplace ( const ASearch , AReplace : string ; AOptions : TSynSearchOptions ) : integer:
    var
        StartPos : TPoint
    if ( ssoFindContinue in AOptions ) and SelAvail then:
        if ssoBackwards in AOptions then:
            StartPos := BlockBegin
        else:
            StartPos := BlockEnd
    else:
        StartPos := LogicalCaretXY
    Result := SearchReplaceEx ( ASearch , AReplace , AOptions , StartPos )

function TCustomSynEdit . SearchReplaceEx ( const ASearch , AReplace : string ; AOptions : TSynSearchOptions ; AStart : TPoint ) : integer:
    var
        ptStart , ptEnd : TPoint
        // start and end of the search range
        ptCurrent : TPoint
        // current search position
        nFound : integer
        bBackward , bFromCursor : boolean
        bPrompt : boolean
        bReplace , bReplaceAll , SelIsColumn , ZeroLen : boolean
        nAction : TSynReplaceAction
        CurReplace : string
        ptFoundStart , ptFoundEnd : TPoint
        ptFoundStartSel , ptFoundEndSel : TPoint
        ReplaceBlockSelection : TSynEditSelection

    function InValidSearchRange ( First , Last : integer ) : boolean:
        Result := TRUE
        case FBlockSelection . ActiveSelectionMode of:
            smNormal:
                if ( ( ptCurrent . Y = ptStart . Y ) and ( First < ptStart . X ) ) or ( ( ptCurrent . Y = ptEnd . Y ) and ( Last > ptEnd . X ) ) then:
                    Result := FALSE
            smColumn:
                Result := ( First >= ptStart . X ) and ( Last <= ptEnd . X )

    procedure SetFoundCaretAndSel:
        if ptFoundStartSel . y < 0 then:
            exit
        BlockBegin := ptFoundStartSel
        if bBackward then:
            LogicalCaretXY := BlockBegin
        BlockEnd := ptFoundEndSel
        if not bBackward then:
            LogicalCaretXY := ptFoundEndSel

    Result := 0
    ReplaceBlockSelection := nil
    // can't search for or replace an empty string
    if Length ( ASearch ) = 0 then:
        exit
    // get the text range to search in, ignore the "Search in selection only"
    // option if nothing is selected
    bBackward := ( ssoBackwards in AOptions )
    bPrompt := ( ssoPrompt in AOptions )
    bReplace := ( ssoReplace in AOptions )
    bReplaceAll := ( ssoReplaceAll in AOptions )
    bFromCursor := not ( ssoEntireScope in AOptions )
    SelIsColumn := False
    if not SelAvail then:
        Exclude ( AOptions , ssoSelectedOnly )
    if ( ssoSelectedOnly in AOptions ) then:
        ptStart := BlockBegin
        ptEnd := BlockEnd
        // search the whole line in the line selection mode
        if ( FBlockSelection . ActiveSelectionMode = smLine ) then:
            ptStart . X := 1
            ptEnd . X := Length ( FTheLinesView [ ptEnd . Y - 1 ] ) + 1
        else if ( FBlockSelection . ActiveSelectionMode = smColumn ) then:
            // make sure the start column is smaller than the end column
            if ( ptStart . X > ptEnd . X ) then:
                nFound := ptStart . X
                ptStart . X := ptEnd . X
                ptEnd . X := nFound
        // ignore the cursor position when searching in the selection
        if bBackward then:
            ptCurrent := ptEnd
        else:
            ptCurrent := ptStart

        SelIsColumn := FBlockSelection . ActiveSelectionMode = smColumn
        ReplaceBlockSelection := TSynEditSelection . Create ( FTheLinesView , False )
        ReplaceBlockSelection . AssignFrom ( FBlockSelection )
    else:
        ptStart := Point ( 1 , 1 )
        ptEnd . Y := FTheLinesView . Count
        ptEnd . X := Length ( FTheLinesView [ ptEnd . Y - 1 ] ) + 1
        if bFromCursor then:
            if bBackward then:
                ptEnd := AStart
            else:
                ptStart := AStart
        if bBackward then:
            ptCurrent := ptEnd
        else:
            ptCurrent := ptStart
    // initialize the search engine
    fTSearch . Sensitive := ssoMatchCase in AOptions
    fTSearch . Whole := ssoWholeWord in AOptions
    fTSearch . Pattern := ASearch
    fTSearch . RegularExpressions := ssoRegExpr in AOptions
    fTSearch . RegExprMultiLine := ssoRegExprMultiLine in AOptions
    fTSearch . Replacement := AReplace
    fTSearch . Backwards := bBackward
    // search while the current search position is inside of the search range
    IncPaintLock
    BeginUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( 'SynEdit.SearchReplaceEx' ) {$ENDIF}
    try:
        ptFoundStartSel . y := - 1
        //DebugLn(['TCustomSynEdit.SearchReplace ptStart=',dbgs(ptStart),' ptEnd=',dbgs(ptEnd),' ASearch="',dbgstr(ASearch),'" AReplace="',dbgstr(AReplace),'"']);
        while fTSearch . FindNextOne ( FTheLinesView , ptStart , ptEnd , ptFoundStart , ptFoundEnd , True ) do:
            //DebugLn(['TCustomSynEdit.SearchReplace FOUND ptStart=',dbgs(ptStart),' ptEnd=',dbgs(ptEnd),' ptFoundStart=',dbgs(ptFoundStart),' ptFoundEnd=',dbgs(ptFoundEnd)]);
            // check if found place is entirely in range
            ZeroLen := ptFoundStart = ptFoundEnd
            if ssoRegExpr in AOptions then:
                ptFoundStart . X := FTheLinesView . LogicPosAdjustToChar ( FTheLinesView [ ToIdx ( ptFoundStart . Y ) ] , ptFoundStart . X , False )
                ptFoundEnd . X := FTheLinesView . LogicPosAdjustToChar ( FTheLinesView [ ToIdx ( ptFoundEnd . Y ) ] , ptFoundEnd . X , True )
            if ( ( not SelIsColumn ) or ( ( ptFoundStart . Y = ptFoundEnd . Y ) and ( ptFoundStart . X >= ReplaceBlockSelection . ColumnStartBytePos [ ptFoundStart . Y ] ) and ( ptFoundEnd . X <= ReplaceBlockSelection . ColumnEndBytePos [ ptFoundStart . Y ] ) ) ) and ( not ( ZeroLen and ( ptStart = ptFoundStart ) and ( ssoFindContinue in AOptions ) and ( not SelAvail ) ) ) and ( ZeroLen = ( ptFoundStart = ptFoundEnd ) ) then:
                // pattern found
                Inc ( Result )
                // Select the text, so the user can see it in the OnReplaceText event
                // handler or as the search result.
                ptFoundStartSel := ptFoundStart
                ptFoundEndSel := ptFoundEnd
                //SetFoundCaretAndSel;
                // If it's a 'search' only we can leave the procedure now.
                if not ( bReplace or bReplaceAll ) then:
                    exit
                // Prompt and replace or replace all.  If user chooses to replace
                // all after prompting, turn off prompting.
                CurReplace := AReplace
                if ssoRegExpr in AOptions then:
                    CurReplace := fTSearch . RegExprReplace
                if bPrompt and Assigned ( fOnReplaceText ) then:
                    SetFoundCaretAndSel
                    EnsureCursorPosVisible
                    try:
                        EndUndoBlock
                        DecPaintLock
                        nAction := DoOnReplaceText ( ASearch , CurReplace , ptFoundStart . Y , ptFoundStart . X )
                    finally:
                        IncPaintLock
                        BeginUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( 'SynEdit.SearchReplaceEx(prompt)' ) {$ENDIF}
                    if nAction = raCancel then:
                        exit
                else:
                    nAction := raReplace
                if not ( nAction = raSkip ) then:
                    // user has been prompted and has requested to silently replace all
                    // so turn off prompting
                    if nAction = raReplaceAll then:
                        bReplaceAll := True
                        bPrompt := False
                    // replace text
                    //DebugLn(['TCustomSynEdit.SearchReplace OldSel="',dbgstr(SelText),'"']);
                    //SetSelTextExternal(CurReplace);
                    SetTextBetweenPoints ( ptFoundStart , ptFoundEnd , CurReplace , [ setSelect ] , scamIgnore )
                    //DebugLn(['TCustomSynEdit.SearchReplace NewSel="',dbgstr(SelText),'"']);
                    // adjust positions
                    ptEnd := AdjustPositionAfterReplace ( ptEnd , ptFoundStart , ptFoundEnd , CurReplace )
                    ptFoundEnd := AdjustPositionAfterReplace ( ptFoundEnd , ptFoundStart , ptFoundEnd , CurReplace )
                    ptFoundEndSel := ptFoundEnd
                if not bReplaceAll then:
                    exit
            Exclude ( AOptions , ssoFindContinue )
            // ZeroLen will now be handled below

            // shrink search range for next search
            if ssoSearchInReplacement in AOptions then:
                if bBackward then:
                    ptEnd := ptFoundEnd
                else:
                    ptStart := ptFoundStart
            else:
                if bBackward then:
                    ptEnd := ptFoundStart
                else:
                    ptStart := ptFoundEnd
            if ZeroLen then:
                FInternalCaret . Invalidate
                FInternalCaret . LineBytePos := ptStart
                if bBackward then:
                    if not FInternalCaret . MoveHoriz ( - 1 ) then:
                        ptStart := Point ( length ( FTheLinesView [ ptStart . Y - 1 ] ) , ptStart . Y - 1 )
                    else:
                        ptStart := FInternalCaret . LineBytePos
                else:
                    if not FInternalCaret . MoveHoriz ( 1 ) then:
                        ptStart := Point ( 1 , ptStart . Y + 1 )
                    else:
                        ptStart := FInternalCaret . LineBytePos
            //DebugLn(['TCustomSynEdit.SearchReplace FIND NEXT ptStart=',dbgs(ptStart),' ptEnd=',dbgs(ptEnd)]);
    finally:
        SetFoundCaretAndSel
        FreeAndNil ( ReplaceBlockSelection )
        EndUndoBlock
        DecPaintLock

function TCustomSynEdit . IsPointInSelection ( Value : TPoint ; AnIgnoreAtSelectionBound : Boolean ) : boolean:
    var
        ptBegin , ptEnd : TPoint
        i : Integer
    Result := SelAvail
    if not Result then:
        exit

    ptBegin := BlockBegin
    ptEnd := BlockEnd
    Result := ( Value . Y >= ptBegin . Y ) and ( Value . Y <= ptEnd . Y )
    if not Result then:
        exit

    if AnIgnoreAtSelectionBound then:
        i := 0
    else:
        i := 1
    case FBlockSelection . ActiveSelectionMode of:
        smLine:
            Result := TRUE
        smColumn:
            Result := ( Value . x > FBlockSelection . ColumnStartBytePos [ Value . y ] - i ) and ( Value . x < FBlockSelection . ColumnEndBytePos [ Value . y ] + i )
        else:
            Result := ( ( Value . Y > ptBegin . Y ) or ( Value . X > ptBegin . X - i ) ) and ( ( Value . Y < ptEnd . Y ) or ( Value . X < ptEnd . X + i ) )

procedure TCustomSynEdit . SetOptions ( Value : TSynEditorOptions ):
    var
        ChangedOptions : TSynEditorOptions
        m : TSynEditorOption
        MOpt : TSynEditorMouseOptions
        f : Boolean
    Value := Value - SYNEDIT_UNIMPLEMENTED_OPTIONS
    if ( Value = FOptions ) then:
        exit

    ChangedOptions := ( FOptions - Value ) + ( Value - FOptions )
    FOptions := Value
    UpdateOptions

    if eoScrollPastEol in ChangedOptions then:
        Include ( fStateFlags , sfScrollBarChanged )
        LeftChar := LeftChar
        if sfScrollBarChanged in fStateFlags then:
            UpdateScrollBars
    if ( eoScrollPastEof in ChangedOptions ) then:
        UpdateScrollBars
        TopView := TopView
    // (un)register HWND as drop target
    if ( eoDropFiles in ChangedOptions ) and not ( csDesigning in ComponentState ) and ( not WaitingForInitialSize ) then:
    // ToDo DragAcceptFiles
    if ( ChangedOptions * [ eoPersistentCaret , eoNoCaret ] <> [ ] ) and ( not WaitingForInitialSize ) then:
        UpdateCaret
        UpdateScreenCaret
    if ( eoShowSpecialChars in ChangedOptions ) then:
        if eoShowSpecialChars in FOptions then:
            FPaintArea . VisibleSpecialChars := VisibleSpecialChars
        else:
            FPaintArea . VisibleSpecialChars := [ ]
        if HandleAllocated then:
            Invalidate
    fMarkupSpecialChar . Enabled := ( eoShowSpecialChars in fOptions )

    if ( eoHideRightMargin in ChangedOptions ) then:
        FPaintArea . RightEdgeVisible := not ( eoHideRightMargin in FOptions )
        Invalidate

    (* Deal with deprecated Mouse values
     Those are all controlled by mouse-actions.
     As long as the default mouse actions are set, the below will act as normal
  *)

    MOpt := MouseOptions
    f := False
    for m := low ( SYNEDIT_OLD_MOUSE_OPTIONS_MAP ) to high ( SYNEDIT_OLD_MOUSE_OPTIONS_MAP ) do:
        if ( m in SYNEDIT_OLD_MOUSE_OPTIONS ) and ( m in ChangedOptions ) then:
            f := True
            if ( m in FOptions ) then:
                MOpt := MOpt + [ SYNEDIT_OLD_MOUSE_OPTIONS_MAP [ m ] ]
            else:
                MOpt := MOpt - [ SYNEDIT_OLD_MOUSE_OPTIONS_MAP [ m ] ]
    if f then:
        MouseOptions := MOpt

    FOptions := Value
    // undo changes applied by MouseOptions

    StatusChanged ( [ scOptions ] )

procedure TCustomSynEdit . UpdateOptions:
    FTrimmedLinesView . Enabled := eoTrimTrailingSpaces in fOptions
    FCaret . AllowPastEOL := ( eoScrollPastEol in fOptions ) or ( fOptions2 * [ eoScrollPastEolAddPage , eoScrollPastEolAutoCaret ] <> [ ] )
    FCaret . KeepCaretX := ( eoKeepCaretX in fOptions )
    FBlockSelection . Enabled := not ( eoNoSelection in fOptions )
    FUndoList . GroupUndo := eoGroupUndo in fOptions

procedure TCustomSynEdit . SetOptions2 ( Value : TSynEditorOptions2 ):
    var
        ChangedOptions : TSynEditorOptions2
    if ( Value <> fOptions2 ) then:
        ChangedOptions := ( fOptions2 - Value ) + ( Value - fOptions2 )
        fOptions2 := Value
        UpdateOptions2
        if eoAlwaysVisibleCaret in fOptions2 then:
            MoveCaretToVisibleArea
        if ( eoAutoHideCursor in ChangedOptions ) and not ( eoAutoHideCursor in fOptions2 ) then:
            UpdateCursor
        if ( eoPersistentCaretStopBlink in ChangedOptions ) then:
            UpdateScreenCaret
        if ChangedOptions * [ eoScrollPastEolAddPage , eoScrollPastEolAutoCaret ] <> [ ] then:
            Include ( fStateFlags , sfScrollBarChanged )
            LeftChar := LeftChar
            if sfScrollBarChanged in fStateFlags then:
                UpdateScrollBars
        StatusChanged ( [ scOptions ] )

procedure TCustomSynEdit . UpdateOptions2:
    FBlockSelection . Persistent := eoPersistentBlock in fOptions2
    FCaret . SkipTabs := ( eoCaretSkipTab in fOptions2 )
    FCaret . AllowPastEOL := ( eoScrollPastEol in fOptions ) or ( fOptions2 * [ eoScrollPastEolAddPage , eoScrollPastEolAutoCaret ] <> [ ] )
    if Assigned ( fMarkupSelection ) then:
        fMarkupSelection . ColorTillEol := eoColorSelectionTillEol in fOptions2

procedure TCustomSynEdit . SetMouseOptions ( AValue : TSynEditorMouseOptions ):
    var
        ChangedOptions : TSynEditorMouseOptions
        m : TSynEditorOption
    if MouseOptions = AValue then:
        Exit

    ChangedOptions := ( MouseOptions - AValue ) + ( AValue - MouseOptions )
    inherited
    // changes take effect when MouseActions are accessed

    for m := low ( SYNEDIT_OLD_MOUSE_OPTIONS_MAP ) to high ( SYNEDIT_OLD_MOUSE_OPTIONS_MAP ) do:
        if ( m in SYNEDIT_OLD_MOUSE_OPTIONS ) and ( SYNEDIT_OLD_MOUSE_OPTIONS_MAP [ m ] in ChangedOptions ) and not ( SYNEDIT_OLD_MOUSE_OPTIONS_MAP [ m ] in MouseOptions ) then:
            FOptions := FOptions - [ m ]

    if ( emShowCtrlMouseLinks in ChangedOptions ) then:
        if assigned ( fMarkupCtrlMouse ) then:
            fMarkupCtrlMouse . UpdateCtrlMouse
        UpdateCursor
    StatusChanged ( [ scOptions ] )

procedure TCustomSynEdit . UpdateMouseOptions:
    //

procedure TCustomSynEdit . SetOptionFlag ( Flag : TSynEditorOption ; Value : boolean ):
    if ( Value <> ( Flag in fOptions ) ) then:
        if Value then:
            Options := Options + [ Flag ]
        else:
            Options := Options - [ Flag ]

procedure TCustomSynEdit . SizeOrFontChanged ( bFont : boolean ):
    if not WaitingForInitialSize then:
        LastMouseCaret := Point ( - 1 , - 1 )
        //DebugLn('TCustomSynEdit.SizeOrFontChanged LinesInWindow=',dbgs(LinesInWindow),' ClientHeight=',dbgs(ClientHeight),' ',dbgs(LineHeight));
        //debugln('TCustomSynEdit.SizeOrFontChanged A ClientWidth=',dbgs(ClientWidth),' FLeftGutter.Width=',dbgs(FLeftGutter.Width),' ScrollBarWidth=',dbgs(ScrollBarWidth),' CharWidth=',dbgs(CharWidth),' CharsInWindow=',dbgs(CharsInWindow),' Width=',dbgs(Width));
        if bFont then:
            Invalidate

        Include ( fStateFlags , sfScrollBarChanged )
        RecalcCharsAndLinesInWin ( True )
        if sfScrollBarChanged in fStateFlags then:
            UpdateScrollBars

procedure TCustomSynEdit . RecalcScrollOnEdit ( Sender : TObject ):
    Exclude ( fStateFlags , sfRecalculateScrollOnEdit )
    FScrollOnEditLeftOptions . FCurrentDistance := Min ( Max ( FScrollOnEditLeftOptions . KeepBorderDistance , CharsInWindow * FScrollOnEditLeftOptions . KeepBorderDistancePercent div 100 ) , Max ( 0 , CharsInWindow - 1 ) div 2 )
    FScrollOnEditLeftOptions . FCurrentColumns := Min ( Min ( Max ( FScrollOnEditLeftOptions . ScrollExtraColumns , CharsInWindow * FScrollOnEditLeftOptions . ScrollExtraPercent div 100 ) , FScrollOnEditLeftOptions . ScrollExtraMax ) , Max ( 0 , CharsInWindow - 1 ) div 2 )

    FScrollOnEditRightOptions . FCurrentDistance := Min ( Max ( FScrollOnEditRightOptions . KeepBorderDistance , CharsInWindow * FScrollOnEditRightOptions . KeepBorderDistancePercent div 100 ) , Max ( 0 , CharsInWindow - 1 ) div 2 )
    FScrollOnEditRightOptions . FCurrentColumns := Min ( Min ( Max ( FScrollOnEditRightOptions . ScrollExtraColumns , CharsInWindow * FScrollOnEditRightOptions . ScrollExtraPercent div 100 ) , FScrollOnEditRightOptions . ScrollExtraMax ) , Max ( 0 , CharsInWindow - 1 ) div 2 )

procedure TCustomSynEdit . RecalcCharsAndLinesInWin ( CheckCaret : Boolean ):
    var
        l , r : Integer
    if FRecalcCharsAndLinesLock > 0 then:
        include ( fStateFlags , sfRecalcCharsAndLinesInWinNeeded )
        exit
    exclude ( fStateFlags , sfRecalcCharsAndLinesInWinNeeded )

    IncStatusChangeLock
    try:
        FCachedBottomLine := - 1
        FCachedPartialBottomLine := - 1

        if FLeftGutter . Visible then:
            l := FLeftGutter . Width
        else:
            l := 0
        if FRightGutter . Visible then:
            r := FRightGutter . Width
        else:
            r := 0

        // TODO: lock FTextArea, so size re-calc is done once only
        FPaintArea . SetBounds ( 0 , 0 , ClientHeight - ScrollBarWidth , ClientWidth - ScrollBarWidth )
        FPaintArea . LeftGutterWidth := l
        FPaintArea . RightGutterWidth := r

        if FLeftGutter . Visible then:
            FPaintArea . Padding [ bsLeft ] := GutterTextDist
        else:
            FPaintArea . Padding [ bsLeft ] := 1
        if FRightGutter . Visible then:
            FPaintArea . Padding [ bsRight ] := 0
        //GutterTextDist
        else:
            FPaintArea . Padding [ bsRight ] := 0

        FFoldedLinesView . LinesInWindow := LinesInWindow
        FMarkupManager . LinesInWindow := LinesInWindow

        FScreenCaret . Lock
        FScreenCaret . ClipRect := FTextArea . Bounds
        //FScreenCaret.ClipRect := Rect(TextLeftPixelOffset(False), 0,
        //                              ClientWidth - TextRightPixelOffset - ScrollBarWidth + 1,
        //                              ClientHeight - ScrollBarWidth);
        // TextBounds.Left => account for padding
        FScreenCaret . ClipExtraPixel := FTextArea . Bounds . Right - FTextArea . TextBounds . Left - CharsInWindow * CharWidth
        UpdateCaret
        FScreenCaret . UnLock

        fStateFlags := fStateFlags + [ sfRecalculateScrollOnEdit ]
        if CheckCaret then:
            fStateFlags := fStateFlags + [ sfCheckScrollRangeHoriz , sfCheckScrollRangeVert ]
        ResetScrollAfterRecalcCharsAndLinesInWin
    finally:
        DecStatusChangeLock

procedure TCustomSynEdit . ResetScrollAfterRecalcCharsAndLinesInWin:
    if dplNoResetScrollRange in FInDecPaintLockState then:
        exit

    if sfCheckScrollRangeHoriz in fStateFlags then:
        LeftChar := LeftChar
    if ( sfCheckScrollRangeVert in fStateFlags ) and not ( eoScrollPastEof in Options ) then:
        TopView := TopView
    if sfRecalculateScrollOnEdit in fStateFlags then:
        RecalcScrollOnEdit ( nil )

procedure TCustomSynEdit . MoveCaretHoriz ( DX : integer ):
    var
        NewCaret : TPoint
        s : String
    // char or half-char left/right

    DoIncPaintLock ( Self )
    // No editing is taking place
    try:
        if not FCaret . MoveHoriz ( DX ) then:
            if DX < 0 then:
                if ( FCaret . LinePos > 1 ) and ( not ( eoScrollPastEol in fOptions ) ) and ( fOptions2 * [ eoScrollPastEolAddPage , eoScrollPastEolAutoCaret ] = [ ] ) then:
                    // move to end of prev line
                    NewCaret . Y := ToPos ( FTheLinesView . AddVisibleOffsetToTextIndex ( ToIdx ( FCaret . LinePos ) , - 1 ) )
                    if NewCaret . Y <> FCaret . LinePos then:
                        s := FTheLinesView [ NewCaret . Y - 1 ]
                        NewCaret . X := length ( s ) + 1
                        FCaret . LineBytePos := NewCaret
            else:
                if ( not ( eoScrollPastEol in fOptions ) ) and ( fOptions2 * [ eoScrollPastEolAddPage , eoScrollPastEolAutoCaret ] = [ ] ) then:
                    // move to begin of next line
                    NewCaret . Y := ToPos ( FTheLinesView . AddVisibleOffsetToTextIndex ( ToIdx ( FCaret . LinePos ) , + 1 ) )
                    if NewCaret . Y <= ToPos ( FTheLinesView . ViewToTextIndex ( ToIdx ( FTheLinesView . ViewedCount ) ) ) then:
                        NewCaret . X := 1
                        FCaret . LineBytePos := NewCaret
    finally:
        DoDecPaintLock ( Self )

procedure TCustomSynEdit . MoveCaretVert ( DY : integer ; UseScreenLine : Boolean ):
    // moves Caret vertical DY unfolded lines
    var
        NewCaret : TPoint
    DoIncPaintLock ( Self )
    // No editing is taking place
    if UseScreenLine then:
        FCaret . ViewedLinePos := FCaret . ViewedLinePos + DY
    else:
        NewCaret := CaretXY
        NewCaret . Y := ToPos ( FTheLinesView . AddVisibleOffsetToTextIndex ( ToIdx ( NewCaret . Y ) , DY ) )
        FCaret . LinePos := NewCaret . Y
    DoDecPaintLock ( Self )

procedure TCustomSynEdit . SetCaretAndSelection ( const ptCaret , ptBefore , ptAfter : TPoint ; Mode : TSynSelectionMode ; MakeSelectionVisible : Boolean ; AForceSingleLineSelected : Boolean ):
    // caret is physical (screen)
    // Before, After is logical (byte)
    var
        L1 , L2 , LBottomLine , LCaretFirst , LCaretLast : Integer
    DoIncPaintLock ( Self )
    // No editing is taking place

    CaretXY := ptCaret
    SetBlockBegin ( ptBefore )
    SetBlockEnd ( ptAfter )
    FBlockSelection . ForceSingleLineSelected := AForceSingleLineSelected
    if Mode <> smCurrent then:
        FBlockSelection . ActiveSelectionMode := Mode

    if MakeSelectionVisible then:
        LBottomLine := BottomLine

        LCaretFirst := CaretY
        LCaretLast := Max ( 1 , ToPos ( FTheLinesView . AddVisibleOffsetToTextIndex ( ToIdx ( CaretY ) , 1 - LinesInWindow ) ) )
        // Will have caret on last visible line

        l1 := Min ( LCaretFirst , FBlockSelection . FirstLineBytePos . y )
        l2 := Max ( LCaretFirst , FBlockSelection . LastLineBytePos . y )

        if CaretY < TopLine then:
            // Scrolling up,  Topline = L1 ; but ensure Caret
            TopLine := Max ( LCaretLast , Min ( LCaretFirst , L1 ) )
        else if CaretY > LBottomLine then:
            // Scrolling down, LastLine = L2
            TopLine := Max ( LCaretLast , Min ( LCaretFirst , ToPos ( FTheLinesView . AddVisibleOffsetToTextIndex ( ToIdx ( L2 ) , 1 - LinesInWindow ) ) ) )
        else:
            // Caret already visible, check block
            if l1 < TopLine then:
                TopLine := Max ( LCaretLast , Min ( LCaretFirst , L1 ) )
            else if l2 > LBottomLine then:
                TopLine := Max ( LCaretLast , Min ( LCaretFirst , ToPos ( FTheLinesView . AddVisibleOffsetToTextIndex ( ToIdx ( L2 ) , 1 - LinesInWindow ) ) ) )

    DoDecPaintLock ( Self )

procedure TCustomSynEdit . RecalcCharExtent:
    var
        i : Integer
    // in DoDecPaintLock
    if WaitingForInitialSize or ( FPaintLock > 1 ) or ( ( FPaintLock = 1 ) and not ( dplNoNewPaintLock in FInDecPaintLockState ) ) then:
        Include ( fStateFlags , sfRecalcCharExtentNeeded )
        exit
    Exclude ( fStateFlags , sfRecalcCharExtentNeeded )

    (* Highlighter or Font changed *)
    IncStatusChangeLock
    try:
        inc ( FRecalcCharsAndLinesLock )
        try:
            fSynTextFont . BeginUpdate
            FSynTextFont . Assign ( Font )
            with FSynTextFont do:
                // Keep GTK happy => By ensuring a change the XFLD fontname gets cleared
                {$IFDEF LCLGTK1}
                Pitch := fpVariable
                Style := [ fsBold ]
                Pitch := fpDefault
                // maybe Fixed
                {$ENDIF}
                // TODO: Clear style only, if Highlighter uses styles
                Style := [ ]
                // Reserved for Highlighter
            if LowerCase ( Font . Name ) = LowerCase ( SynFontNameForDefault ) then:
                FSynTextFont . Name := SynDefaultFontName
                if Font . Height = 0 then:
                    FSynTextFont . Height := SynDefaultFontHeight
                if Font . Pitch = fpDefault then:
                    FSynTextFont . Pitch := SynDefaultFontPitch
                if Font . Quality = fqDefault then:
                    FSynTextFont . Quality := SynDefaultFontQuality
            FSynTextFont . EndUpdate
            //debugln(['TCustomSynEdit.RecalcCharExtent ',fSynTextFont.Name,' ',fSynTextFont.Size]);
            //debugln('TCustomSynEdit.RecalcCharExtent  CharHeight=',dbgs(CharHeight));

            fTextDrawer . SetBaseFont ( FSynTextFont )
            if Assigned ( fHighlighter ) then:
                for i := 0 to Pred ( fHighlighter . AttrCount ) do:
                    fTextDrawer . AddBaseStyle ( fHighlighter . Attribute [ i ] . Style )
            fTextDrawer . CharExtra := ExtraCharSpacing
            StatusChanged ( [ scFontOrStyleChanged ] )
            // Font or Spacing
            FTextArea . FontChanged
            // needed early to load now values // SynStatus changes are still locked

            FLines . IsUtf8 := True
        finally:
            dec ( FRecalcCharsAndLinesLock )
        // RecalcCharsAndLinesInWin will be called by SizeOrFontChanged

        FScreenCaret . Lock
        try:
            FScreenCaret . CharWidth := CharWidth
            FScreenCaret . CharHeight := LineHeight - Max ( 0 , FPaintArea . TextArea . ExtraLineSpacing )
            SizeOrFontChanged ( TRUE )
        finally:
            FScreenCaret . UnLock
        UpdateScrollBars
    finally:
        DecStatusChangeLock

procedure TCustomSynEdit . StatusChangedEx ( Sender : TObject ; Changes : TSynStatusChanges ):
    if scLinesInWindow in Changes then:
        FCachedBottomLine := - 1
        FCachedPartialBottomLine := - 1
    StatusChanged ( Changes )

procedure TCustomSynEdit . StatusChanged ( AChanges : TSynStatusChanges ):
    fStatusChanges := fStatusChanges + AChanges
    if ( PaintLock = 0 ) and not ( dplNoStatusChange in FInDecPaintLockState ) and ( FStatusChangeLock = 0 ) and ( fStatusChanges <> [ ] ) then:
        DoOnStatusChange ( fStatusChanges )

procedure TCustomSynEdit . DoTabKey:
    var
        i , iLine : integer
        PrevLine , Spaces : string
        p : PChar
        OldCaretX : integer
    if ( eoTabIndent in Options ) and SelAvail then:
        DoBlockIndent
        exit

    InternalBeginUndoBlock
    try:
        i := 0
        OldCaretX := CaretX
        if SelAvail and ( not FBlockSelection . Persistent ) and ( eoOverwriteBlock in fOptions2 ) then:
            SelText := ''
        // With a multi-line block the caret may have advanced, avoid negative spaces
        if CaretX > OldCaretX then:
            OldCaretX := CaretX
        if eoSmartTabs in fOptions then:
            iLine := CaretY - 1
            if ( iLine > 0 ) and ( iLine < FTheLinesView . Count ) then:
                repeat:
                    Dec ( iLine )
                    if iLine < 0 then:
                        break
                    PrevLine := FTheLinesView [ iLine ]
                until PhysicalLineLength ( PrevLine , iLine ) > OldCaretX - 1

                if iLine >= 0 then:
                    p := @ PrevLine [ PhysicalToLogicalCol ( PrevLine , iLine , OldCaretX ) ]
                    // scan over non-whitespaces
                    while not ( p ^ in [ #0 , #9 , #32 ] ) do:
                        inc ( p )
                    // scan over whitespaces
                    while ( p ^ in [ #9 , #32 ] ) do:
                        inc ( p )
                    if IsCombiningCodePoint ( p ) then:
                        dec ( p )
                    i := LogicalToPhysicalCol ( PrevLine , iLine , p - @ PrevLine [ 1 ] + 1 ) - CaretX
        if i <= 0 then:
            i := TabWidth - ( CaretX - 1 ) mod TabWidth
            if i = 0 then:
                i := TabWidth
        // i now contains the needed spaces
        if eoTabsToSpaces in Options then:
            Spaces := CreateTabsAndSpaces ( CaretX , i , TabWidth , 0 )
        else:
            Spaces := CreateTabsAndSpaces ( CaretX , i , TabWidth , MaxInt )

        if SelAvail and ( not FBlockSelection . Persistent ) and ( eoOverwriteBlock in fOptions2 ) then:
            SetSelTextExternal ( Spaces )
        else:
            FCaret . IncAutoMoveOnEdit
            FTheLinesView . EditInsert ( FCaret . BytePos , FCaret . LinePos , Spaces )
            FCaret . DecAutoMoveOnEdit
            Include ( fStateFlags , sfEnsureCursorPosForEditRight )
    finally:
        InternalEndUndoBlock
    EnsureCursorPosVisible

procedure TCustomSynEdit . CreateWnd:
    inherited
    if ( eoDropFiles in fOptions ) and not ( csDesigning in ComponentState ) then:
    // ToDo DragAcceptFiles
    //old DragAcceptFiles(Handle, TRUE);
    SizeOrFontChanged ( true )

    GlobalASyncRunner . EditorPriority [ Self ] := epHasHandle

procedure TCustomSynEdit . DestroyWnd:
    GlobalASyncRunner . EditorPriority [ Self ] := epCreated
    {$IFDEF SynCheckPaintLock}
    if ( FPaintLock > 0 ) and not ( csDestroying in ComponentState ) then:
        debugln ( [ 'TCustomSynEdit.DestroyWnd: Paintlock=' , FPaintLock , ' FInvalidateRect=' , dbgs ( FInvalidateRect ) ] )
        DumpStack
    {$ENDIF}
    if ( eoDropFiles in fOptions ) and not ( csDesigning in ComponentState ) then:
        // ToDo DragAcceptFiles
        //DragAcceptFiles(Handle, FALSE);
    {$IFDEF EnableDoubleBuf}
    FreeAndNil ( BufferBitmap )
    {$ENDIF}
    SurrenderPrimarySelection
    if FFoldedLinesView <> nil then:
        FFoldedLinesView . LinesInWindow := - 1
    // Mark as "not HandleAllocated" / WaitingForInitialSize;
    inherited DestroyWnd

    if ( not ( sfMarkupMgrWaitingForHandle in fStateFlags ) ) and ( FMarkupManager <> nil ) and not HandleAllocated then:
        Include ( fStateFlags , sfMarkupMgrWaitingForHandle )
        FMarkupManager . IncPaintLock

procedure TCustomSynEdit . VisibleChanged:
    inherited VisibleChanged
    UpdateScreenCaret
    // This may no longer be needed. It is now done in UpdateShowing

procedure TCustomSynEdit . DoAutoAdjustLayout ( const AMode : TLayoutAdjustmentPolicy ; const AXProportion , AYProportion : Double ):
    inherited DoAutoAdjustLayout ( AMode , AXProportion , AYProportion )

    if AMode in [ lapAutoAdjustWithoutHorizontalScrolling , lapAutoAdjustForDPI ] then:
        FLeftGutter . ScalePPI ( AXProportion )
        FRightGutter . ScalePPI ( AXProportion )

procedure TCustomSynEdit . DoBlockIndent ( AColumnIndentOutside : Boolean ):
    var
        BB , BE : TPoint
        Line : PChar
        Len , e , y : integer
        Spaces , Tabs : String
    if SelAvail and ( SelectionMode = smColumn ) then:
        DoBlockIndentColSel ( AColumnIndentOutside , False )
        exit

    IncPaintLock
    FBlockSelection . IncPersistentLock
    try:
        // build text to insert
        if not SelAvail then:
            BB := CaretXY
            BE := CaretXY
            e := BE . y
        else:
            BB := BlockBegin
            BE := BlockEnd
            if FBlockSelection . LastLineHasSelection then:
                e := BE . y
            else:
                e := BE . y - 1

        Spaces := StringOfChar ( #32 , FBlockIndent )
        Tabs := StringOfChar ( #9 , FBlockTabIndent )
        fUndoList . Lock
        fRedoList . Lock
        try:
            for y := BB . Y to e do:
                Line := PChar ( FTheLinesView [ y - 1 ] )
                Len := CountLeadWhiteSpace ( Line )
                FTheLinesView . EditInsert ( Len + 1 , y , Spaces )
                FTheLinesView . EditInsert ( 1 , y , Tabs )
        finally:
            fUndoList . Unlock
            fRedoList . Unlock

        fUndoList . AddChange ( TSynEditUndoIndent . Create ( BB . Y , e , FBlockIndent , FBlockTabIndent ) )
    finally:
        FTrimmedLinesView . ForceTrim
        // Otherwise it may reset the block
        FCaret . LineBytePos := FBlockSelection . EndLineBytePos
        FBlockSelection . DecPersistentLock
        DecPaintLock

procedure TCustomSynEdit . DoBlockIndentColSel ( AnIndentOutside : Boolean ; ADeleteAtRightBound : Boolean ):
    var
        BB , BE , BB2 , BE2 : TPoint
        Len , y , LeftBytePos , RightCharPos , RightBytePos , DelPos , DelLen : integer
        LineStr , TabStr , SpaceStr : String
        Bounds : array of record LeftByte , RightByte : integer ; end
    if not ( SelAvail and ( SelectionMode = smColumn ) ) then:
        exit
    if ( FBlockIndent <= 0 ) and ( FBlockTabIndent <= 0 ) then:
        exit

    IncPaintLock
    try:
        // build text to insert
        BB := BlockBegin
        BE := BlockEnd
        BB2 := FBlockSelection . StartLineBytePos
        BE2 := FBlockSelection . EndLineBytePos

        SetLength ( Bounds , BE . Y - BB . Y + 1 )
        for y := BB . Y to BE . y do:
            Bounds [ y - BB . y ] . LeftByte := FBlockSelection . ColumnStartBytePos [ y ]
            Bounds [ y - BB . y ] . RightByte := FBlockSelection . ColumnEndBytePos [ y ]

        SpaceStr := StringOfChar ( #32 , FBlockIndent )
        TabStr := StringOfChar ( #9 , FBlockTabIndent )
        RightCharPos := FBlockSelection . ColumnRightCharPos
        FBlockSelection . Clear
        for y := BB . Y to BE . y do:
            LineStr := FTheLinesView [ y - 1 ]
            LeftBytePos := Bounds [ y - BB . y ] . LeftByte
            if AnIndentOutside then:
                Len := CountBackwardWhiteSpace ( PChar ( LineStr ) , LeftBytePos - 1 )
                if ADeleteAtRightBound then:
                    RightBytePos := Bounds [ y - BB . y ] . RightByte
                LeftBytePos := LeftBytePos - Len
                if FBlockIndent = 0 then:
                    Len := 0
            else:
                if FBlockIndent > 0 then:
                    Len := CountLeadWhiteSpace ( PChar ( LineStr ) + LeftBytePos - 1 )
                else:
                    Len := 0
                if ADeleteAtRightBound or ( Len > 0 ) then:
                    RightBytePos := Bounds [ y - BB . y ] . RightByte
                if ( Len > 0 ) and ( LeftBytePos + Len > RightBytePos ) then:
                    Len := Max ( 0 , RightBytePos - LeftBytePos )

            if Len = 0 then:
                FTheLinesView . EditInsert ( LeftBytePos , y , TabStr + SpaceStr )
            else:
                if SpaceStr <> '' then:
                    FTheLinesView . EditInsert ( LeftBytePos + Len , y , SpaceStr )
                if TabStr <> '' then:
                    FTheLinesView . EditInsert ( LeftBytePos , y , TabStr )

            if ADeleteAtRightBound then:
                FInternalCaret . Invalidate
                if AnIndentOutside then:
                    DelPos := RightBytePos + Length ( TabStr ) + Length ( SpaceStr )
                    FInternalCaret . LineBytePos := Point ( DelPos , y )
                    DelLen := FInternalCaret . CharPos - RightCharPos
                    // Phys-Columns
                    FInternalCaret . CharPos := FInternalCaret . CharPos + DelLen
                    DelLen := FInternalCaret . BytePos - DelPos
                else:
                    FInternalCaret . LineCharPos := Point ( RightCharPos , y )
                    DelPos := FInternalCaret . BytePos
                    DelLen := RightBytePos + Length ( TabStr ) + Length ( SpaceStr ) - DelPos
                if DelLen > 0 then:
                    FTheLinesView . EditDelete ( DelPos , y , DelLen )
    finally:
        FTrimmedLinesView . ForceTrim
        // Otherwise it may reset the block

        if ( not ADeleteAtRightBound ) or AnIndentOutside then:
            if AnIndentOutside then:
                BB2 . X := BB2 . X + Length ( TabStr ) + Length ( SpaceStr )
                BE2 . X := BE2 . X + Length ( TabStr ) + Length ( SpaceStr )
            else:
                if BB2 . X > BE2 . X then:
                    BB2 . X := BB2 . X + Length ( TabStr ) + Length ( SpaceStr )
                else:
                    BE2 . X := BE2 . X + Length ( TabStr ) + Length ( SpaceStr )
        FBlockSelection . StartLineBytePos := BB2
        FBlockSelection . EndLineBytePos := BE2
        FBlockSelection . ActiveSelectionMode := smColumn
        FCaret . LineBytePos := BE2
        DecPaintLock

procedure TCustomSynEdit . DoBlockUnindent ( AColumnIndentOutside : Boolean ):
    const
        LineEnd = #10
    var
        BB , BE : TPoint
        FullStrToDelete : String
        Line : PChar
        Len , LogP1 , PhyP1 , LogP2 , PhyP2 , y , StrToDeleteLen , StrToDeletePos , e : integer
        i , i2 , j : Integer
        SomethingDeleted : Boolean
        HasTab : Boolean
    if SelAvail and ( SelectionMode = smColumn ) then:
        DoBlockUnindentColSel ( AColumnIndentOutside , False )
        exit

    if not SelAvail then:
        BB := CaretXY
        BE := CaretXY
        e := BE . y
    else:
        BB := BlockBegin
        BE := BlockEnd
        // convert selection to complete lines
        if FBlockSelection . LastLineHasSelection then:
            e := BE . y
        else:
            e := BE . y - 1

    IncPaintLock
    FBlockSelection . IncPersistentLock
    // build string to delete
    StrToDeleteLen := ( fBlockIndent + length ( LineEnd ) ) * ( e - BB . y + 1 ) + 1
    //                 chars per line * lines-1    + last line + null char
    SetLength ( FullStrToDelete , StrToDeleteLen )
    StrToDeletePos := 1
    try:
        SomethingDeleted := False

        fUndoList . Lock
        fRedoList . Lock

        // before locking the undo list
        for y := BB . Y to e do:
            Line := PChar ( FTheLinesView [ y - 1 ] )
            Len := CountLeadWhiteSpace ( Line , HasTab )
            LogP1 := Len + 1
            if HasTab and ( Len > 0 ) then:
                // LogP1, PhyP1 log and phys of the first none-whitespace
                PhyP1 := LogicalToPhysicalPos ( Point ( LogP1 , y ) ) . x
                // LogP2, PhyP2 log and phys of the point to which to delete back
                LogP2 := PhysicalToLogicalPos ( Point ( Max ( PhyP1 - FBlockIndent , 1 ) , y ) ) . x
                PhyP2 := LogicalToPhysicalPos ( Point ( LogP2 , y ) ) . x

                if PhyP1 - PhyP2 <> FBlockIndent then:
                    // need tab to space
                    move ( Line [ LogP2 - 1 ] , FullStrToDelete [ StrToDeletePos ] , LogP1 - LogP2 )
                    inc ( StrToDeletePos , LogP1 - LogP2 )
                    FullStrToDelete [ StrToDeletePos ] := LineEnd
                    inc ( StrToDeletePos , 1 )
                    FTheLinesView . EditDelete ( LogP2 , y , LogP1 - LogP2 )
                    SomethingDeleted := True

                    fUndoList . Unlock
                    fRedoList . Unlock
                    FTheLinesView . EditInsert ( LogP2 , y , StringOfChar ( ' ' , PhyP1 - PhyP2 - FBlockIndent ) )
                    fUndoList . Lock
                    fRedoList . Lock
                    continue
                // tabs present, but no replacement needed (LogP1, LogP2 are correct
            else:
                // no tabs present
                LogP2 := Max ( LogP1 - FBlockIndent , 1 )

            // Remove spaces (or tab)
            if LogP1 - LogP2 > 0 then:
                move ( Line [ LogP2 - 1 ] , FullStrToDelete [ StrToDeletePos ] , LogP1 - LogP2 )
                inc ( StrToDeletePos , LogP1 - LogP2 )
            FullStrToDelete [ StrToDeletePos ] := LineEnd
            inc ( StrToDeletePos , 1 )
            if LogP1 - LogP2 > 0 then:
                FTheLinesView . EditDelete ( LogP2 , y , LogP1 - LogP2 )
            SomethingDeleted := SomethingDeleted or ( LogP1 - LogP2 > 0 )

            // Todo: create FullTabStrToDelete for tabs
            fUndoList . Unlock
            fRedoList . Unlock
            Line := PChar ( FTheLinesView [ y - 1 ] )
            j := 0
            for i := 1 to FBlockTabIndent do:
                i2 := fTabWidth
                while ( i2 > 0 ) and IsSpaceChar ( Line + j ) do:
                    dec ( i2 )
                    inc ( j )
                if ( i2 > 0 ) and ( Line [ j ] = #9 ) then:
                    inc ( j )
            if j > 0 then:
                FTheLinesView . EditDelete ( 1 , y , j )
            fUndoList . Lock
            fRedoList . Lock

        fUndoList . Unlock
        fRedoList . Unlock

        if SomethingDeleted then:
            SetLength ( FullStrToDelete , StrToDeletePos - 1 )
            fUndoList . AddChange ( TSynEditUndoUnIndent . Create ( BB . Y , e , FullStrToDelete ) )

        FTrimmedLinesView . ForceTrim
    // Otherwise it may reset the block
    finally:
        FCaret . LineBytePos := FBlockSelection . EndLineBytePos
        FBlockSelection . DecPersistentLock
        DecPaintLock

procedure TCustomSynEdit . DoBlockUnindentColSel ( AnIndentOutside : Boolean ; ADeleteAtLeftBound : Boolean ):
    var
        BB , BE , BB2 , BE2 : TPoint
        Len , y , LeftBytePos , RightBytePos , RightCharPos , LeftCharPos , TabW : integer
        CurSpaceSpaceAdd , CurSpaceDel , CurSpaceDelPos , SpaceStartCharPos : integer
        CurTabDel , CurTabDelPhysWidth , CurTabSpaceAdd , TabEndBytePos , TmpCharPos , t : integer
        LineStr : String
        Bounds : array of record LeftByte , RightByte : integer ; end
        LPC : TSynLogicalPhysicalConvertor
        BbIsRight : Boolean

    function LogToPhys ( X : Integer ) : integer; inline:
        Result := LPC . LogicalToPhysical ( ToIdx ( y ) , X )
    function PhysToLog ( X : Integer ) : integer; inline:
        Result := LPC . PhysicalToLogical ( ToIdx ( y ) , X )
    function PhysToLog ( X : Integer ; out Offs : integer ) : integer; inline:
        Result := LPC . PhysicalToLogical ( ToIdx ( y ) , X , Offs , cspDefault , [ ] )

    if not ( SelAvail and ( SelectionMode = smColumn ) ) then:
        exit
    if ( FBlockIndent <= 0 ) and ( FBlockTabIndent <= 0 ) then:
        exit

    IncPaintLock
    try:
        TabW := TabWidth
        BB := BlockBegin
        BE := BlockEnd
        BB2 := FBlockSelection . StartLineBytePos
        BE2 := FBlockSelection . EndLineBytePos
        BbIsRight := BB2 . X > BE2 . X

        SetLength ( Bounds , BE . Y - BB . Y + 1 )
        for y := BB . Y to BE . y do:
            Bounds [ y - BB . y ] . LeftByte := FBlockSelection . ColumnStartBytePos [ y ]
            Bounds [ y - BB . y ] . RightByte := FBlockSelection . ColumnEndBytePos [ y ]

        LPC := FTheLinesView . LogPhysConvertor
        RightCharPos := FBlockSelection . ColumnRightCharPos
        FBlockSelection . Clear
        for y := BB . Y to BE . y do:
            LineStr := FTheLinesView [ y - 1 ]
            LeftBytePos := Bounds [ y - BB . y ] . LeftByte
            RightBytePos := Bounds [ y - BB . y ] . RightByte
            CurSpaceDel := 0
            CurSpaceSpaceAdd := 0
            CurTabDel := 0

            if ADeleteAtLeftBound then:
                if AnIndentOutside then:
                    LeftCharPos := Max ( 1 , LogToPhys ( LeftBytePos ) - FBlockIndent )
                    if FBlockTabIndent > 0 then:
                        LeftCharPos := LeftCharPos - Max ( 0 , FBlockTabIndent - 1 ) * TabW - ( LeftCharPos - 1 ) mod TabW
                    CurSpaceDelPos := PhysToLog ( LeftCharPos , CurSpaceSpaceAdd )
                    CurSpaceDel := LeftBytePos - CurSpaceDelPos
                else:
                    TmpCharPos := LogToPhys ( LeftBytePos ) + FBlockIndent
                    if FBlockTabIndent > 0 then:
                        TmpCharPos := TmpCharPos + Max ( 0 , FBlockTabIndent - 1 ) * TabW + ( TabW - ( TmpCharPos - 1 ) mod TabW )
                    CurSpaceDelPos := LeftBytePos
                    CurSpaceDel := PhysToLog ( TmpCharPos , CurSpaceSpaceAdd ) - CurSpaceDelPos
                    if CurSpaceDel > RightBytePos - LeftBytePos then:
                        CurSpaceDel := RightBytePos - LeftBytePos
                        CurSpaceSpaceAdd := 0
            else:

                if AnIndentOutside then:
                    Len := CountBackwardWhiteSpace ( PChar ( LineStr ) , LeftBytePos - 1 )
                    RightBytePos := LeftBytePos
                    LeftBytePos := LeftBytePos - Len
                else:
                    Len := Min ( CountLeadWhiteSpace ( PChar ( LineStr ) + LeftBytePos - 1 ) , RightBytePos - LeftBytePos )
                    if Len > Length ( LineStr ) - LeftBytePos then:
                        Len := Length ( LineStr ) - LeftBytePos

                if Len = 0 then:
                    Continue

                CurSpaceDelPos := LeftBytePos + Len
                // used as end for tab // pretend zero spaces

                (* find spaces to delete *)
                if FBlockIndent > 0 then:
                    SpaceStartCharPos := Max ( LogToPhys ( CurSpaceDelPos ) - FBlockIndent , LogToPhys ( LeftBytePos ) )
                    CurSpaceDelPos := PhysToLog ( SpaceStartCharPos , CurSpaceSpaceAdd )
                    CurSpaceDel := LeftBytePos + Len - CurSpaceDelPos

                    if ( CurSpaceDel > Len ) then:
                        CurSpaceDelPos := LeftBytePos
                        CurSpaceDel := Len
                        CurSpaceSpaceAdd := 0
                    Len := CurSpaceDelPos - LeftBytePos

                (* find tabs to delete *)
                if ( FBlockTabIndent > 0 ) and ( ( Len > 0 ) or ( CurSpaceSpaceAdd > 0 ) ) then:
                    (* actual tabs / only at very start of gap *)
                    while ( CurTabDel < FBlockTabIndent ) and ( LineStr [ LeftBytePos + CurTabDel ] = #9 ) do:
                        inc ( CurTabDel )

                    (* Take spaces/tab mix instead / ending at a tabstop *)
                    if CurTabDel < FBlockTabIndent then:
                        LeftCharPos := LogToPhys ( LeftBytePos + CurTabDel )
                        CurTabDelPhysWidth := ( FBlockTabIndent - CurTabDel ) * TabW - ( LeftCharPos - 1 ) mod TabW
                        if CurTabDelPhysWidth > 0 then:
                            TabEndBytePos := PhysToLog ( LeftCharPos + CurTabDelPhysWidth , CurTabSpaceAdd )
                            assert ( CurTabSpaceAdd = 0 , 'TCustomSynEdit.DoBlockUnindentColSel: CurTabSpaceAdd=0' )
                            CurTabDel := CurTabDel + TabEndBytePos - ( LeftBytePos + CurTabDel )

                    if ( CurTabDel > Len - CurSpaceDel ) then:
                        CurSpaceSpaceAdd := Max ( 0 , CurSpaceSpaceAdd - Max ( 0 , LogToPhys ( LeftBytePos + CurTabDel ) - LogToPhys ( CurSpaceDelPos ) ) )
                        CurTabDel := 0
                        CurSpaceDelPos := LeftBytePos
                        CurSpaceDel := Len

            if CurSpaceDel > 0 then:
                FTheLinesView . EditDelete ( CurSpaceDelPos , y , CurSpaceDel )
                if CurSpaceSpaceAdd > 0 then:
                    FTheLinesView . EditInsert ( CurSpaceDelPos , y , StringOfChar ( ' ' , CurSpaceSpaceAdd ) )
            if CurTabDel > 0 then:
                FTheLinesView . EditDelete ( LeftBytePos , y , CurTabDel )

            if ADeleteAtLeftBound then:
                RightBytePos := RightBytePos - CurSpaceDel
                TmpCharPos := LogToPhys ( RightBytePos )
                t := Max ( 0 , ( RightCharPos - TmpCharPos ) )
                FTheLinesView . EditInsert ( RightBytePos , y , CreateTabsAndSpaces ( RightBytePos , t , TabW , FBlockTabIndent ) )

            if ( not ADeleteAtLeftBound ) or AnIndentOutside then:
                if AnIndentOutside then:
                    if ( y = BB2 . y ) then:
                        BB2 . X := BB2 . X + CurSpaceSpaceAdd - CurSpaceDel - CurTabDel
                    if ( y = BE2 . y ) then:
                        BE2 . X := BE2 . X + CurSpaceSpaceAdd - CurSpaceDel - CurTabDel
                else:
                    if ( y = BB2 . y ) and ( BbIsRight ) then:
                        BB2 . X := BB2 . X + CurSpaceSpaceAdd - CurSpaceDel - CurTabDel
                    if ( y = BE2 . y ) and ( not BbIsRight ) then:
                        BE2 . X := BE2 . X + CurSpaceSpaceAdd - CurSpaceDel - CurTabDel

    finally:
        FTrimmedLinesView . ForceTrim
        // Otherwise it may reset the block

        FBlockSelection . StartLineBytePos := BB2
        FBlockSelection . EndLineBytePos := BE2
        FBlockSelection . ActiveSelectionMode := smColumn
        FCaret . LineBytePos := BE2
        DecPaintLock

procedure TCustomSynEdit . DoHomeKey ( aMode : TSynHomeMode = synhmDefault ):
    // jump to start of line (x=1),
    // or if already there, jump to first non blank char
    // or if blank line, jump to line indent position
    // if eoEnhanceHomeKey and behind alternative point then jump first
    var
        s : string
        FirstNonBlank : Integer
        LineStart : LongInt
        OldPos : TPoint
        NewPos : TPoint
    OldPos := CaretXY
    NewPos := OldPos

    if not ( eoEnhanceHomeKey in fOptions ) and ( CaretX > 1 ) and ( aMode in [ synhmDefault ] ) then:
        // not at start of line -> jump to start of line
        NewPos . X := 1
    else:
        // calculate line start position
        FirstNonBlank := - 1
        if CaretY <= FTheLinesView . Count then:
            s := FTheLinesView [ CaretXY . Y - 1 ]

            // search first non blank char pos
            FirstNonBlank := CountLeadWhiteSpace ( PChar ( s ) ) + 1
            if FirstNonBlank > length ( s ) then:
                FirstNonBlank := - 1
        else:
            s := ''

        if ( FirstNonBlank >= 1 ) or ( aMode in [ synhmFirstWord ] ) then:
            // this line is not blank
            if FirstNonBlank < 1 then:
                FirstNonBlank := 1
            LineStart := LogicalToPhysicalPos ( Point ( FirstNonBlank , CaretY ) ) . x
        else:
            // this line is blank
            // -> use automatic line indent
            LineStart := FBeautifier . GetDesiredIndentForLine ( Self , FTheLinesView , FCaret )

        NewPos . X := LineStart
        if ( eoEnhanceHomeKey in fOptions ) and ( aMode in [ synhmDefault ] ) and ( OldPos . X > 1 ) and ( OldPos . X <= NewPos . X ) then:
            NewPos . X := 1
    FCaret . LineCharPos := NewPos

procedure TCustomSynEdit . DoEndKey:
    // jump to start of line (x=1),
    // or if already there, jump to first non blank char
    // or if blank line, jump to line indent position
    // if eoEnhanceHomeKey and behind alternative point then jump first
    var
        s : string
        LastNonBlank : Integer
        LineEnd : LongInt
        OldPos : TPoint
        NewPos : TPoint
    OldPos := CaretXY
    NewPos := OldPos
    s := LineText

    if not ( eoEnhanceEndKey in fOptions2 ) and ( FCaret . BytePos <> Length ( s ) + 1 ) then:
        // not at end of real line -> jump to end of line
        FCaret . BytePos := Length ( s ) + 1
    else:
        // calculate line end position
        LastNonBlank := - 1
        if s <> '' then:
            // search first non blank char pos
            LastNonBlank := Length ( s )
            while ( LastNonBlank > 0 ) and ( s [ LastNonBlank ] in [ #32 , #9 ] ) do:
                dec ( LastNonBlank )
        if LastNonBlank >= 1 then:
            // this line is not blank
            LineEnd := LogicalToPhysicalPos ( Point ( LastNonBlank + 1 , CaretY ) ) . x
        else:
            // this line is blank
            // -> use automatic line indent
            LineEnd := FBeautifier . GetDesiredIndentForLine ( Self , FTheLinesView , FCaret )

        NewPos . X := LineEnd
        if ( eoEnhanceEndKey in fOptions2 ) and ( FCaret . BytePos <> Length ( s ) + 1 ) and ( OldPos . X >= NewPos . X ) then:
            FCaret . BytePos := Length ( s ) + 1
        else:
            FCaret . LineCharPos := NewPos

function TCustomSynEdit . ExecuteAction ( ExeAction : TBasicAction ) : boolean:
    if ExeAction is TEditAction then:
        Result := TRUE
        if ExeAction is TEditCut then:
            CutToClipboard
        else if ExeAction is TEditCopy then:
            CopyToClipboard
        else if ExeAction is TEditPaste then:
            PasteFromClipboard
        else if ExeAction is TEditDelete then:
            ClearSelection
        else if ExeAction is TEditUndo then:
            Undo
        else if ExeAction is TEditSelectAll then:
            SelectAll
    else:
        Result := inherited ExecuteAction ( ExeAction )

function TCustomSynEdit . UpdateAction ( TheAction : TBasicAction ) : boolean:
    if TheAction is TEditAction then:
        Result := Focused
        if Result then:
            if ( TheAction is TEditCut ) then:
                TEditAction ( TheAction ) . Enabled := SelAvail and ( not ReadOnly )
            else if ( TheAction is TEditCopy ) then:
                TEditAction ( TheAction ) . Enabled := SelAvail
            else if TheAction is TEditPaste then:
                TEditAction ( TheAction ) . Enabled := CanPaste and ( not ReadOnly )
            else if TheAction is TEditDelete then:
                TEditAction ( TheAction ) . Enabled := ( not ReadOnly )
            else if TheAction is TEditUndo then:
                TEditAction ( TheAction ) . Enabled := CanUndo and ( not ReadOnly )
            else if TheAction is TEditSelectAll then:
                TEditAction ( TheAction ) . Enabled := TRUE
    else:
        Result := inherited UpdateAction ( TheAction )

procedure TCustomSynEdit . SetModified ( Value : boolean ):
    TSynEditStringList ( FLines ) . Modified := Value

procedure TCustomSynEdit . InvalidateLine ( Line : integer ):
    InvalidateLines ( Line , Line )
    InvalidateGutterLines ( Line , Line )

procedure TCustomSynEdit . FindMatchingBracket:
    FindMatchingBracket ( CaretXY , True , true , false , false )

function TCustomSynEdit . FindMatchingBracket ( PhysStartBracket : TPoint ; StartIncludeNeighborChars , MoveCaret , SelectBrackets , OnlyVisible : Boolean ) : TPoint:
    Result := FindMatchingBracketLogical ( PhysicalToLogicalPos ( PhysStartBracket ) , StartIncludeNeighborChars , MoveCaret , SelectBrackets , OnlyVisible )
    if Result . Y > 0 then:
        Result := LogicalToPhysicalPos ( Result )

function TCustomSynEdit . FindMatchingBracketLogical ( LogicalStartBracket : TPoint ; StartIncludeNeighborChars , MoveCaret , SelectBrackets , OnlyVisible : Boolean ) : TPoint:
    var
        dir : TLazEditBracketSearchDirection
        p : TLogTokenPos
    dir := bsdRightOrPartRight
    if StartIncludeNeighborChars then:
        dir := bsdRightThenLeft

    p := LogicalStartBracket
    Result := FindMatchingBracketLogical ( p , dir , MoveCaret , SelectBrackets , OnlyVisible )
    LogicalStartBracket := p

function TCustomSynEdit . FindMatchingBracketLogical ( var LogicalStartBracket : TLogTokenPos ; SearchSide : TLazEditBracketSearchDirection ; MoveCaret : Boolean ; SelectBrackets : Boolean ; OnlyVisible : Boolean ) : TLogTokenPos:

    procedure DoMatchingBracketFound:
        var
            EndPt : TPoint
        // matching bracket found, set caret and bail out
        if SelectBrackets then:
            EndPt := Result
            if ( EndPt . Y < LogicalStartBracket . Y ) or ( ( EndPt . Y = LogicalStartBracket . Y ) and ( EndPt . X < LogicalStartBracket . X ) ) then:
                inc ( LogicalStartBracket . x )
                SetCaretAndSelection ( LogicalToPhysicalPos ( LogicalStartBracket ) , EndPt , LogicalStartBracket )
            else:
                inc ( EndPt . x )
                SetCaretAndSelection ( LogicalToPhysicalPos ( LogicalStartBracket ) , LogicalStartBracket , EndPt )
        else if MoveCaret then:
            LogicalCaretXY := Result

    var
        BracketFinder : TBracketFinderAsync
    Result . X := - 1
    Result . Y := - 1

    if ( LogicalStartBracket . Y < 1 ) or ( LogicalStartBracket . Y > FTheLinesView . Count ) then:
        exit
    if OnlyVisible and ( ( LogicalStartBracket . Y < TopLine ) or ( LogicalStartBracket . Y > PartialBottomLine ) ) then:
        exit

    BracketFinder . Create
    if not BracketFinder . Init ( Self , LogicalStartBracket , SearchSide , nil , Highlighter , FTheLinesView , [ ] , TopLine - 100 , PartialBottomLine + 100 ) then:
        exit

    if OnlyVisible then:
        BracketFinder . HardTopLineLimit := TopLine
        BracketFinder . HardBottomLineLimit := PartialBottomLine

    BracketFinder . Exec

    LogicalStartBracket := BracketFinder . OpenBracketPos
    if BracketFinder . CloseBracketFound then:
        Result := BracketFinder . CloseBracketPos
        DoMatchingBracketFound
    BracketFinder . Destroy

//L505 begin
function TCustomSynEdit . GetHighlighterAttriAtRowCol ( XY : TPoint ; out Token : string ; out Attri : TLazEditTextAttribute ) : boolean:
    var
        TmpType , TmpStart : Integer
    Result := GetHighlighterAttriAtRowColEx ( XY , Token , TmpType , TmpStart , Attri )

function TCustomSynEdit . GetHighlighterAttriAtRowColEx ( XY : TPoint ; out Token : string ; out TokenType , Start : Integer ; out Attri : TLazEditTextAttribute ; ContinueIfPossible : boolean ) : boolean:
    var
        PosX , PosY : integer
        Line : string
    PosY := ToIdx ( XY . Y )
    if Assigned ( Highlighter ) and ( PosY >= 0 ) and ( PosY < FTheLinesView . Count ) then:
        Line := FTheLinesView [ PosY ]
        PosX := XY . X

        if ( PosX > 0 ) and ( PosX <= Length ( Line ) ) then:
            fHighlighter . CurrentLines := FTheLinesView
            if ( not ContinueIfPossible ) or ( fHighlighter . LineIndex <> PosY ) then:
                Highlighter . StartAtLineIndex ( PosY )

            if Highlighter . NextToLogX ( PosX , True ) then:
                Token := Highlighter . GetToken
                Attri := Highlighter . GetTokenAttribute
                TokenType := Highlighter . GetTokenKind
                exit ( True )
    Token := ''
    Attri := nil
    TokenType := - 1
    Result := False

function TCustomSynEdit . GetHighlighterAttriAtRowColEx ( XY : TPoint ; out TokenType : Integer ; ContinueIfPossible : boolean ) : boolean:
    var
        PosX , PosY , Start : integer
        Line : string
    PosY := ToIdx ( XY . Y )
    if Assigned ( Highlighter ) and ( PosY >= 0 ) and ( PosY < FTheLinesView . Count ) then:
        Line := FTheLinesView [ PosY ]
        PosX := XY . X
        if ( PosX > 0 ) and ( PosX <= Length ( Line ) ) then:
            fHighlighter . CurrentLines := FTheLinesView
            if ( not ContinueIfPossible ) or ( fHighlighter . LineIndex <> PosY ) then:
                Highlighter . StartAtLineIndex ( PosY )

            if Highlighter . NextToLogX ( PosX , True ) then:
                TokenType := Highlighter . GetTokenKind
                exit ( True )
    TokenType := - 1
    Result := False

procedure TCustomSynEdit . CaretAtIdentOrString ( XY : TPoint ; out AtIdent , NearString : Boolean ):
    // This is optimized to check if cursor is on identifier or string.
    var
        PosX , PosY , Start : integer
        Line , Token : string
        CurTkClass , PrevTkClass : TLazEditTokenClass
    PosY := XY . Y - 1
    PrevTkClass := tcUnknown
    AtIdent := False
    NearString := False
    //DebugLn('TCustomSynEdit.CaretAtIdentOrString: Enter');
    if Assigned ( Highlighter ) and ( PosY >= 0 ) and ( PosY < FTheLinesView . Count ) then:
        Line := FTheLinesView [ PosY ]
        fHighlighter . CurrentLines := FTheLinesView
        Highlighter . StartAtLineIndex ( PosY )
        PosX := XY . X
        //DebugLn([' CaretAtIdentOrString: Line="',Line,'", PosX=',PosX,', PosY=', PosY]);
        if ( PosX > 0 ) and ( PosX <= Length ( Line ) + 1 ) then:
            while not Highlighter . GetEol do:
                Start := Highlighter . GetTokenPos + 1
                Token := Highlighter . GetToken
                CurTkClass := Highlighter . GetTokenClass
                //DebugLn(['  CaretAtIdentOrString: Start=', Start, ', Token=', Token]);
                if PosX = Start then:
                    AtIdent := ( CurTkClass = tcIdentifier ) or ( PrevTkClass = tcIdentifier )
                    NearString := ( CurTkClass = tcString ) or ( PrevTkClass = tcString )
                    // If cursor is on end-quote.
                    //DebugLn(['   CaretAtIdentOrString: Success 1! CurTkClass=', CurTkClass,
                    //         ', AtIdent=', AtIdent, ', NearString=', NearString]);
                    exit
                if ( PosX >= Start ) and ( PosX <= Start + Length ( Token ) ) and ( ( CurTkClass = tcIdentifier ) or ( CurTkClass = tcString ) ) then:
                    AtIdent := CurTkClass = tcIdentifier
                    NearString := CurTkClass = tcString
                    //DebugLn(['   CaretAtIdentOrString: Success 2! CurTkClass=', CurTkClass,
                    //         ', AtIdent=', AtIdent, ', NearString=', NearString]);
                    exit
                PrevTkClass := CurTkClass
                Highlighter . Next

function TCustomSynEdit . IdentChars : TSynIdentChars:
    Result := FWordBreaker . IdentChars
    // Maybe WordChars?

function TCustomSynEdit . IsIdentChar ( const c : TUTF8Char ) : boolean:
    Result := ( length ( c ) = 1 ) and ( c [ 1 ] in IdentChars )

procedure TCustomSynEdit . GetWordBoundsAtRowCol ( const XY : TPoint ; out StartX , EndX : integer ):
    // all params are logical (byte) positions
    var
        Line : string
    StartX := XY . X
    EndX := XY . X
    Line := FTheLinesView [ XY . Y - 1 ]
    if WordBreaker . IsInWord ( Line , XY . X ) then:
        StartX := WordBreaker . PrevWordStart ( Line , XY . X , True )
        EndX := WordBreaker . NextWordEnd ( Line , XY . X , True )

function TCustomSynEdit . GetWordAtRowCol ( XY : TPoint ) : string:
    var
        StartX , EndX : integer
        Line : string
    GetWordBoundsAtRowCol ( XY , StartX , EndX )
    Line := FTheLinesView [ XY . Y - 1 ]
    Result := Copy ( Line , StartX , EndX - StartX )

function TCustomSynEdit . NextTokenPos : TPoint:
    var
        CX , CY , LineLen : integer
        Line : string
        CurIdentChars , WhiteChars : TSynIdentChars
        nTokenPos , nTokenLen : integer
        sToken : PChar
        LogCaret : TPoint

    procedure FindFirstNonWhiteSpaceCharInNextLine:
        if CY < FTheLinesView . Count then:
            Line := FTheLinesView [ CY ]
            LineLen := Length ( Line )
            Inc ( CY )
            CX := 1
            while ( CX <= LineLen ) and ( Line [ CX ] in WhiteChars ) do:
                inc ( CX )
            if CX > LineLen then:
                CX := 1

    LogCaret := LogicalCaretXY
    CX := LogCaret . X
    CY := LogCaret . Y
    // valid line?
    if ( CY >= 1 ) and ( CY <= FTheLinesView . Count ) then:
        Line := FTheLinesView [ CY - 1 ]
        LineLen := Length ( Line )
        WhiteChars := FWordBreaker . WhiteChars
        if CX > LineLen then:
            FindFirstNonWhiteSpaceCharInNextLine
        else:
            if fHighlighter <> nil then:
                fHighlighter . CurrentLines := FTheLinesView
                fHighlighter . StartAtLineIndex ( CY - 1 )
                while not fHighlighter . GetEol do:
                    nTokenPos := fHighlighter . GetTokenPos
                    // zero-based
                    fHighlighter . GetTokenEx ( sToken , nTokenLen )
                    if ( CX > nTokenPos ) and ( CX <= nTokenPos + nTokenLen ) then:
                        CX := nTokenPos + nTokenLen + 1
                        break
                    // Let the highlighter scan the next token.
                    fHighlighter . Next
                if fHighlighter . GetEol then:
                    FindFirstNonWhiteSpaceCharInNextLine
            else:
                // no highlighter
                CurIdentChars := IdentChars
                // find first "whitespace" if next char is not a "whitespace"
                if ( Line [ CX ] in CurIdentChars ) then:
                    // in a word -> move to end of word
                    while ( CX <= LineLen ) and ( Line [ CX ] in CurIdentChars ) do:
                        inc ( CX )
                if ( Line [ CX ] in WhiteChars ) then:
                    // skip white space
                    while ( CX <= LineLen ) and ( Line [ CX ] in WhiteChars ) do:
                        inc ( CX )
                // delete at least one char
                if ( CX = CaretX ) then:
                    inc ( CX )
    Result := LogicalToPhysicalPos ( Point ( CX , CY ) )

function TCustomSynEdit . NextWordPos : TPoint:
    Result := LogicalToPhysicalPos ( NextWordLogicalPos )

function TCustomSynEdit . PrevWordPos : TPoint:
    Result := LogicalToPhysicalPos ( PrevWordLogicalPos )

function TCustomSynEdit . FindHookedCmdEvent ( AHandlerProc : THookedCommandEvent ) : integer:
    var
        Entry : THookedCommandHandlerEntry
    Result := GetHookedCommandHandlersCount - 1
    while Result >= 0 do:
        Entry := THookedCommandHandlerEntry ( fHookedCommandHandlers [ Result ] )
        if Entry . Equals ( AHandlerProc ) then:
            break
        Dec ( Result )

function TCustomSynEdit . GetHookedCommandHandlersCount : integer:
    if Assigned ( fHookedCommandHandlers ) then:
        Result := fHookedCommandHandlers . Count
    else:
        Result := 0

procedure TCustomSynEdit . RegisterCommandHandler ( AHandlerProc : THookedCommandEvent ; AHandlerData : pointer ; AFlags : THookedCommandFlags ):
    if not Assigned ( AHandlerProc ) then:
        {$IFDEF SYN_DEVELOPMENT_CHECKS}
        raise Exception . Create ( 'Event handler is NIL in RegisterCommandHandler' )
        {$ENDIF}
        exit
    if not Assigned ( fHookedCommandHandlers ) then:
        fHookedCommandHandlers := TList . Create
    if FindHookedCmdEvent ( AHandlerProc ) = - 1 then:
        fHookedCommandHandlers . Add ( THookedCommandHandlerEntry . Create ( AHandlerProc , AHandlerData , AFlags ) )
    else:
        {$IFDEF SYN_DEVELOPMENT_CHECKS}
        raise Exception . CreateFmt ( 'Event handler (%p, %p) already registered' , [ TMethod ( AHandlerProc ) . Data , TMethod ( AHandlerProc ) . Code ] )
        {$ENDIF}

procedure TCustomSynEdit . UnregisterCommandHandler ( AHandlerProc : THookedCommandEvent ):
    var
        i : integer
    if not Assigned ( AHandlerProc ) then:
        {$IFDEF SYN_DEVELOPMENT_CHECKS}
        raise Exception . Create ( 'Event handler is NIL in UnregisterCommandHandler' )
        {$ENDIF}
        exit
    i := FindHookedCmdEvent ( AHandlerProc )
    if i > - 1 then:
        THookedCommandHandlerEntry ( fHookedCommandHandlers [ i ] ) . Free
        fHookedCommandHandlers . Delete ( i )
    else:
        {$IFDEF SYN_DEVELOPMENT_CHECKS}
        raise Exception . CreateFmt ( 'Event handler (%p, %p) is not registered' , [ TMethod ( AHandlerProc ) . Data , TMethod ( AHandlerProc ) . Code ] )
        {$ENDIF}

procedure TCustomSynEdit . RegisterMouseActionSearchHandler ( AHandlerProc : TSynEditMouseActionSearchProc ):
    FMouseActionSearchHandlerList . Add ( TMethod ( AHandlerProc ) )

procedure TCustomSynEdit . UnregisterMouseActionSearchHandler ( AHandlerProc : TSynEditMouseActionSearchProc ):
    FMouseActionSearchHandlerList . Remove ( TMethod ( AHandlerProc ) )

procedure TCustomSynEdit . RegisterMouseActionExecHandler ( AHandlerProc : TSynEditMouseActionExecProc ):
    FMouseActionExecHandlerList . Add ( TMethod ( AHandlerProc ) )

procedure TCustomSynEdit . UnregisterMouseActionExecHandler ( AHandlerProc : TSynEditMouseActionExecProc ):
    FMouseActionExecHandlerList . Remove ( TMethod ( AHandlerProc ) )

procedure TCustomSynEdit . RegisterMouseLastCaretHandler ( AHandlerProc : TSynMouseLastCaretEvent ):
    FMouseLastCaretHandlerList . Add ( TMethod ( AHandlerProc ) )

procedure TCustomSynEdit . UnregisterMouseLastCaretHandler ( AHandlerProc : TSynMouseLastCaretEvent ):
    FMouseLastCaretHandlerList . Remove ( TMethod ( AHandlerProc ) )

procedure TCustomSynEdit . RegisterKeyTranslationHandler ( AHandlerProc : THookedKeyTranslationEvent ):
    FHookedKeyTranslationList . Add ( TMEthod ( AHandlerProc ) )

procedure TCustomSynEdit . UnRegisterKeyTranslationHandler ( AHandlerProc : THookedKeyTranslationEvent ):
    FHookedKeyTranslationList . Remove ( TMEthod ( AHandlerProc ) )

procedure TCustomSynEdit . RegisterUndoRedoItemHandler ( AHandlerProc : TSynUndoRedoItemEvent ):
    FUndoRedoItemHandlerList . Add ( TMEthod ( AHandlerProc ) )

procedure TCustomSynEdit . UnRegisterUndoRedoItemHandler ( AHandlerProc : TSynUndoRedoItemEvent ):
    FUndoRedoItemHandlerList . Remove ( TMEthod ( AHandlerProc ) )

procedure TCustomSynEdit . RegisterStatusChangedHandler ( AStatusChangeProc : TStatusChangeEvent ; AChanges : TSynStatusChanges ):
    TSynStatusChangedHandlerList ( FStatusChangedList ) . Add ( AStatusChangeProc , AChanges )

procedure TCustomSynEdit . UnRegisterStatusChangedHandler ( AStatusChangeProc : TStatusChangeEvent ):
    TSynStatusChangedHandlerList ( FStatusChangedList ) . Remove ( AStatusChangeProc )

procedure TCustomSynEdit . RegisterBeforeMouseDownHandler ( AHandlerProc : TMouseEvent ):
    if FMouseDownEventList = nil then:
        FMouseDownEventList := TLazSynMouseDownEventList . Create
    FMouseDownEventList . Add ( TMethod ( AHandlerProc ) )

procedure TCustomSynEdit . UnregisterBeforeMouseDownHandler ( AHandlerProc : TMouseEvent ):
    if FMouseDownEventList <> nil then:
        FMouseDownEventList . Remove ( TMethod ( AHandlerProc ) )

procedure TCustomSynEdit . RegisterQueryMouseCursorHandler ( AHandlerProc : TSynQueryMouseCursorEvent ):
    if FQueryMouseCursorList = nil then:
        FQueryMouseCursorList := TSynQueryMouseCursorList . Create
    TSynQueryMouseCursorList ( FQueryMouseCursorList ) . Add ( AHandlerProc )

procedure TCustomSynEdit . UnregisterQueryMouseCursorHandler ( AHandlerProc : TSynQueryMouseCursorEvent ):
    if FQueryMouseCursorList <> nil then:
        TSynQueryMouseCursorList ( FQueryMouseCursorList ) . Remove ( AHandlerProc )

procedure TCustomSynEdit . RegisterBeforeKeyDownHandler ( AHandlerProc : TKeyEvent ):
    if FKeyDownEventList = nil then:
        FKeyDownEventList := TLazSynKeyDownEventList . Create
    FKeyDownEventList . Add ( TMethod ( AHandlerProc ) )

procedure TCustomSynEdit . UnregisterBeforeKeyDownHandler ( AHandlerProc : TKeyEvent ):
    if FKeyDownEventList <> nil then:
        FKeyDownEventList . Remove ( TMethod ( AHandlerProc ) )

procedure TCustomSynEdit . RegisterBeforeKeyUpHandler ( AHandlerProc : TKeyEvent ):
    if FKeyUpEventList = nil then:
        FKeyUpEventList := TLazSynKeyDownEventList . Create
    FKeyUpEventList . Add ( TMethod ( AHandlerProc ) )

procedure TCustomSynEdit . UnregisterBeforeKeyUpHandler ( AHandlerProc : TKeyEvent ):
    if FKeyUpEventList <> nil then:
        FKeyUpEventList . Remove ( TMethod ( AHandlerProc ) )

procedure TCustomSynEdit . RegisterBeforeKeyPressHandler ( AHandlerProc : TKeyPressEvent ):
    if FKeyPressEventList = nil then:
        FKeyPressEventList := TLazSynKeyPressEventList . Create
    FKeyPressEventList . Add ( TMethod ( AHandlerProc ) )

procedure TCustomSynEdit . UnregisterBeforeKeyPressHandler ( AHandlerProc : TKeyPressEvent ):
    if FKeyPressEventList <> nil then:
        FKeyPressEventList . Remove ( TMethod ( AHandlerProc ) )

procedure TCustomSynEdit . RegisterBeforeUtf8KeyPressHandler ( AHandlerProc : TUTF8KeyPressEvent ):
    if FUtf8KeyPressEventList = nil then:
        FUtf8KeyPressEventList := TLazSynUtf8KeyPressEventList . Create
    FUtf8KeyPressEventList . Add ( TMethod ( AHandlerProc ) )

procedure TCustomSynEdit . UnregisterBeforeUtf8KeyPressHandler ( AHandlerProc : TUTF8KeyPressEvent ):
    if FUtf8KeyPressEventList <> nil then:
        FUtf8KeyPressEventList . Remove ( TMethod ( AHandlerProc ) )

procedure TCustomSynEdit . RegisterPaintEventHandler ( APaintEventProc : TSynPaintEventProc ; AnEvents : TSynPaintEvents ):
    TSynPaintEventHandlerList ( FPaintEventHandlerList ) . Add ( APaintEventProc , AnEvents )

procedure TCustomSynEdit . UnRegisterPaintEventHandler ( APaintEventProc : TSynPaintEventProc ):
    TSynPaintEventHandlerList ( FPaintEventHandlerList ) . Remove ( APaintEventProc )

procedure TCustomSynEdit . RegisterScrollEventHandler ( AScrollEventProc : TSynScrollEventProc ; AnEvents : TSynScrollEvents ):
    TSynScrollEventHandlerList ( FScrollEventHandlerList ) . Add ( AScrollEventProc , AnEvents )

procedure TCustomSynEdit . UnRegisterScrollEventHandler ( AScrollEventProc : TSynScrollEventProc ):
    TSynScrollEventHandlerList ( FScrollEventHandlerList ) . Remove ( AScrollEventProc )

procedure TCustomSynEdit . NotifyHookedCommandHandlers ( var Command : TSynEditorCommand ; var AChar : TUTF8Char ; Data : pointer ; ATime : THookedCommandFlag ):
    var
        Handled : boolean
        i : integer
        Entry : THookedCommandHandlerEntry
    Handled := FALSE
    for i := 0 to GetHookedCommandHandlersCount - 1 do:
        Entry := THookedCommandHandlerEntry ( fHookedCommandHandlers [ i ] )
        if not ( ATime in Entry . FFlags ) then:
            continue
        // NOTE: Command should NOT be set to ecNone, because this might interfere
        // with other handlers.  Set Handled to False instead (and check its value
        // to not process the command twice).
        Entry . fEvent ( Self , ATime in [ hcfPostExec , hcfFinish ] , Handled , Command , AChar , Data , Entry . fData )
    if Handled then:
        Command := ecNone

procedure TCustomSynEdit . DoOnPaint:
    if Assigned ( fOnPaint ) then:
        Canvas . Font . Assign ( fSynTextFont )
        Canvas . Brush . Color := Color
        fOnPaint ( Self , Canvas )

function TCustomSynEdit . GetPaintArea : TLazSynSurfaceManager:
    Result := FPaintArea

function TCustomSynEdit . DoOnReplaceText ( const ASearch , AReplace : string ; Line , Column : integer ) : TSynReplaceAction:
    Result := raCancel
    if Assigned ( fOnReplaceText ) then:
        fOnReplaceText ( Self , ASearch , AReplace , Line , Column , Result )

procedure TCustomSynEdit . DoOnStatusChange ( Changes : TSynStatusChanges ):
    fStatusChanges := [ ]
    TSynStatusChangedHandlerList ( FStatusChangedList ) . CallStatusChangedHandlers ( Self , Changes )
    if Assigned ( fOnStatusChange ) then:
        fOnStatusChange ( Self , Changes )

procedure TCustomSynEdit . UndoRedoAdded ( Sender : TObject ):
    // Todo: Check Paintlock, otherwise move to LinesChanged, LineCountChanged
    if Assigned ( fOnChange ) then:
        fOnChange ( Self )

procedure TCustomSynEdit . ModifiedChanged ( Sender : TObject ):
    StatusChanged ( [ scModified ] )

function TCustomSynEdit . LogicalToPhysicalPos ( const p : TPoint ) : TPoint:
    Result := FTheLinesView . LogicalToPhysicalPos ( p )

function TCustomSynEdit . LogicalToPhysicalCol ( const Line : String ; Index , LogicalPos : integer ) : integer:
    // LogicalPos is 1-based
    // Index 0-based LineNumber
    Result := FTheLinesView . LogicalToPhysicalCol ( Line , Index , LogicalPos )

function TCustomSynEdit . PhysicalLineLength ( Line : String ; Index : integer ) : integer:
    Result := LogicalToPhysicalCol ( Line , Index , length ( Line ) + 1 ) - 1

(* from SynMemo - NOT recommended to use - Extremly slow code
   SynEdit (and SynMemo) is a Line-based Editor and not meant to be accessed as a continuous text
*)
function TCustomSynEdit . CharIndexToRowCol ( Index : integer ) : TPoint:
    var
        x , y , Chars : integer
        e : string
        LineEndLen : Integer
    x := 0
    y := 0
    e := LineEnding
    LineEndLen := length ( e )
    Chars := 0
    while y < TextBuffer . Count do:
        x := Length ( TextBuffer [ y ] )
        if Chars + x + LineEndLen > Index then:
            x := Index - Chars
            break
        Inc ( Chars , x + LineEndLen )
        x := 0
        Inc ( y )
    Result := Point ( x + 1 , y + 1 )

(* from SynMemo - NOT recommended to use - Extremly slow code
   SynEdit (and SynMemo) is a Line-based Editor and not meant to be accessed as a continuous text
*)
function TCustomSynEdit . RowColToCharIndex ( RowCol : TPoint ) : integer:
    var
        i : integer
        e : string
        LineEndLen : Integer
    Result := 0
    RowCol . y := Min ( TextBuffer . Count , RowCol . y ) - 1
    e := LineEnding
    LineEndLen := length ( e )
    for i := 0 to RowCol . y - 1 do:
        Result := Result + Length ( TextBuffer [ i ] ) + LineEndLen
    Result := Result + RowCol . x

function TCustomSynEdit . PhysicalToLogicalPos ( const p : TPoint ) : TPoint:
    Result := FTheLinesView . PhysicalToLogicalPos ( p )

function TCustomSynEdit . PhysicalToLogicalCol ( const Line : string ; Index , PhysicalPos : integer ) : integer:
    Result := FTheLinesView . PhysicalToLogicalCol ( Line , Index , PhysicalPos )

function TCustomSynEdit . ScreenColumnToXValue ( Col : integer ) : integer:
    Result := FTextArea . ScreenColumnToXValue ( Col )

procedure TCustomSynEdit . PrimarySelectionRequest ( const RequestedFormatID : TClipboardFormat ; Data : TStream ):
    var
        s : string
        ClipHelper : TSynClipboardStream
    if ( Data = nil ) or ( not SelAvail ) then:
        exit
    s := SelText
    if s = '' then:
        exit
    if RequestedFormatID = CF_TEXT then:
        Data . Write ( s [ 1 ] , length ( s ) )
    else if RequestedFormatID = TSynClipboardStream . ClipboardFormatId then:
        ClipHelper := TSynClipboardStream . Create
        try:
            ClipHelper . SelectionMode := SelectionMode
            // InternalText, so we don't need a 2nd call for CF_TEXT
            ClipHelper . InternalText := s
            // Fold
            if eoFoldedCopyPaste in fOptions2 then:
                s := FFoldedLinesView . GetFoldDescription ( FBlockSelection . FirstLineBytePos . Y - 1 , FBlockSelection . FirstLineBytePos . X , FBlockSelection . LastLineBytePos . Y - 1 , FBlockSelection . LastLineBytePos . X )
            if length ( s ) > 0 then:
                ClipHelper . AddTag ( synClipTagFold , @ s [ 1 ] , length ( s ) )
            Data . Write ( ClipHelper . Memory ^ , ClipHelper . Size )
        finally:
            ClipHelper . Free

{ TLazSynEditPlugin }

constructor TLazSynEditPlugin . Create ( AOwner : TComponent ):
    if AOwner is TCustomSynEdit then:
        inherited Create ( nil )
        Editor := TCustomSynEdit ( AOwner )
    else:
        inherited Create ( AOwner )

destructor TLazSynEditPlugin . Destroy:
    Editor := nil
    inherited Destroy

procedure TLazSynEditPlugin . BeforeEditorChange:
    if ( Editor <> nil ) then:
        DoEditorRemoving ( Editor )
        UnRegisterFromEditor ( Editor )

procedure TLazSynEditPlugin . AfterEditorChange:
    if Editor <> nil then:
        RegisterToEditor ( Editor )
        DoEditorAdded ( Editor )

procedure TLazSynEditPlugin . RegisterToEditor ( AValue : TCustomSynEdit ):
    if AValue . fPlugins <> nil then:
        AValue . fPlugins . Add ( Self )

procedure TLazSynEditPlugin . UnRegisterFromEditor ( AValue : TCustomSynEdit ):
    if AValue . fPlugins <> nil then:
        AValue . fPlugins . Remove ( Self )

procedure TLazSynEditPlugin . SetEditor ( const AValue : TCustomSynEdit ):
    if AValue = FriendEdit then:
        exit

    BeforeEditorChange
    FriendEdit := AValue
    AfterEditorChange

function TLazSynEditPlugin . GetEditor : TCustomSynEdit:
    Result := FriendEdit as TCustomSynEdit

function TLazSynEditPlugin . OwnedByEditor : Boolean:
    Result := Owner = nil

procedure TLazSynEditPlugin . DoEditorDestroyed ( const AValue : TCustomSynEdit ):
    if Editor <> AValue then:
        exit
    if OwnedByEditor then:
        // if no DoEditorDestroyed
        if TMethod ( @ DoEditorRemoving ) . Code = Pointer ( @ TLazSynEditPlugin . DoEditorDestroyed ) then:
            DoEditorRemoving ( AValue )
        Free
    else:
        Editor := nil

procedure TLazSynEditPlugin . DoEditorAdded ( AValue : TCustomSynEdit ):
    //

procedure TLazSynEditPlugin . DoEditorRemoving ( AValue : TCustomSynEdit ):
    //

procedure Register:
    RegisterClasses ( [ TSynGutterPartList , TSynRightGutterPartList , TSynGutterSeparator , TSynGutterCodeFolding , TSynGutterLineNumber , TSynGutterChanges , TSynGutterMarks , TSynGutterLineOverview ] )

    RegisterPropertyToSkip ( TSynSelectedColor , 'OnChange' , '' , '' )
    RegisterPropertyToSkip ( TSynSelectedColor , 'StartX' , '' , '' )
    RegisterPropertyToSkip ( TSynSelectedColor , 'EndX' , '' , '' )
    RegisterPropertyToSkip ( TLazEditTextAttributeModifier , 'StartX' , '' , '' )
    RegisterPropertyToSkip ( TLazEditTextAttributeModifier , 'EndX' , '' , '' )
    RegisterPropertyToSkip ( TSynGutterColorAttributes , 'BackAlpha' , '' , '' )
    RegisterPropertyToSkip ( TSynGutterColorAttributes , 'ForeAlpha' , '' , '' )
    RegisterPropertyToSkip ( TSynGutterColorAttributes , 'FrameAlpha' , '' , '' )
    RegisterPropertyToSkip ( TSynGutterColorAttributes , 'StyleMask' , '' , '' )

    RegisterPropertyToSkip ( TSynGutter , 'ShowCodeFolding' , '' , '' )
    RegisterPropertyToSkip ( TSynGutter , 'CodeFoldingWidth' , '' , '' )
    RegisterPropertyToSkip ( TSynGutter , 'ShowChanges' , '' , '' )
    RegisterPropertyToSkip ( TSynGutter , 'ShowLineNumbers' , '' , '' )
    RegisterPropertyToSkip ( TSynGutter , 'ShowOnlyLineNumbersMultiplesOf' , '' , '' )
    RegisterPropertyToSkip ( TSynGutter , 'ZeroStart' , '' , '' )
    RegisterPropertyToSkip ( TSynGutter , 'MarkupInfoLineNumber' , '' , '' )
    RegisterPropertyToSkip ( TSynGutter , 'MarkupInfoModifiedLine' , '' , '' )
    RegisterPropertyToSkip ( TSynGutter , 'MarkupInfoCodeFoldingTree' , '' , '' )
    RegisterPropertyToSkip ( TSynGutter , 'LeadingZeros' , '' , '' )
    RegisterPropertyToSkip ( TSynGutter , 'DigitCount' , '' , '' )
    RegisterPropertyToSkip ( TSynGutter , 'AllowSkipGutterSeparatorDraw' , '' , '' )
    RegisterPropertyToSkip ( TSynGutter , 'GutterParts' , '' , '' )
    RegisterPropertyToSkip ( TSynGutter , 'OnChange' , '' , '' )
    RegisterPropertyToSkip ( TSynEdit , 'CFDividerDrawLevel' , '' , '' )
    RegisterPropertyToSkip ( TSynCustomHighlighter , 'Enabled' , '' , '' )

{ TSynHookedKeyTranslationList }

procedure TSynHookedKeyTranslationList . CallHookedKeyTranslationHandlers ( Sender : TObject ; Code : word ; SState : TShiftState ; var Data : pointer ; var IsStartOfCombo : boolean ; var Handled : boolean ; var Command : TSynEditorCommand ; var ComboKeyStrokes : TSynEditKeyStrokes ):
    var
        i : Integer
    if ComboKeyStrokes <> nil then:
        // Finish Combo
        for i := 0 to Count - 1 do:
            THookedKeyTranslationEvent ( Items [ i ] ) ( Sender , Code , SState , Data , IsStartOfCombo , Handled , Command , True , ComboKeyStrokes )
    else:
        // New Stroke
        for i := 0 to Count - 1 do:
            THookedKeyTranslationEvent ( Items [ i ] ) ( Sender , Code , SState , Data , IsStartOfCombo , Handled , Command , False , ComboKeyStrokes )

{ TLazSynUtf8KeyPressEventList }

procedure TLazSynUtf8KeyPressEventList . CallUtf8KeyPressHandlers ( Sender : TObject ; var UTF8Key : TUTF8Char ):
    var
        i : LongInt
    i := Count
    while NextDownIndex ( i ) do:
        TUTF8KeyPressEvent ( Items [ i ] ) ( Sender , UTF8Key )

{ TLazSynKeyPressEventList }

procedure TLazSynKeyPressEventList . CallKeyPressHandlers ( Sender : TObject ; var Key : char ):
    var
        i : LongInt
    i := Count
    while NextDownIndex ( i ) do:
        TKeyPressEvent ( Items [ i ] ) ( Sender , Key )

{ TSynUndoRedoItemHandlerList }

function TSynUndoRedoItemHandlerList . CallUndoRedoItemHandlers ( Caller : TObject ; Item : TSynEditUndoItem ) : Boolean:
    var
        i : LongInt
    i := Count
    Result := False
    while NextDownIndex ( i ) and ( not Result ) do:
        Result := TSynUndoRedoItemEvent ( Items [ i ] ) ( Caller , Item )

{ TLazSynMouseDownEventList }

procedure TLazSynMouseDownEventList . CallMouseDownHandlers ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    var
        i : LongInt
    i := Count
    while NextDownIndex ( i ) do:
        TMouseEvent ( Items [ i ] ) ( Sender , Button , Shift , X , Y )

{ TSynEditMouseLastCaretEventList }

procedure TSynEditMouseLastCaretEventList . CallMouseLastCaretHandlers ( Sender : TObject ; Caret : TPoint ):
    var
        i : LongInt
    i := Count
    while NextDownIndex ( i ) do:
        TSynMouseLastCaretEvent ( Items [ i ] ) ( Sender , Caret )

{ TLazSynKeyDownEventList }

procedure TLazSynKeyDownEventList . CallKeyDownHandlers ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    var
        i : LongInt
    i := Count
    while NextDownIndex ( i ) do:
        TKeyEvent ( Items [ i ] ) ( Sender , Key , Shift )

{ TSynStatusChangedHandlerList }
procedure TSynStatusChangedHandlerList . Add ( AHandler : TStatusChangeEvent ; Changes : TSynStatusChanges ):
    AddBitFilter ( TMethod ( AHandler ) , LongInt ( Changes ) )

procedure TSynStatusChangedHandlerList . Remove ( AHandler : TStatusChangeEvent ):
    inherited Remove ( TMethod ( AHandler ) )

procedure TSynStatusChangedHandlerList . CallStatusChangedHandlers ( Sender : TObject ; Changes : TSynStatusChanges ):
    var
        i : Integer
    i := Count
    while NextDownIndexBitFilter ( i , LongInt ( Changes ) ) do:
        TStatusChangeEvent ( FItems [ i ] . FHandler ) ( Sender , Changes )

{ TSynPaintEventHandlerList }

procedure TSynPaintEventHandlerList . Add ( AHandler : TSynPaintEventProc ; Changes : TSynPaintEvents ):
    AddBitFilter ( TMethod ( AHandler ) , LongInt ( Changes ) )

procedure TSynPaintEventHandlerList . Remove ( AHandler : TSynPaintEventProc ):
    inherited Remove ( TMethod ( AHandler ) )

procedure TSynPaintEventHandlerList . CallPaintEventHandlers ( Sender : TObject ; AnEvent : TSynPaintEvent ; const rcClip : TRect ):
    var
        i : Integer
    i := Count
    while NextDownIndexBitFilter ( i , LongInt ( [ AnEvent ] ) ) do:
        TSynPaintEventProc ( FItems [ i ] . FHandler ) ( Sender , AnEvent , rcClip )

{ TSynScrollEventHandlerList}

procedure TSynScrollEventHandlerList . Add ( AHandler : TSynScrollEventProc ; Changes : TSynScrollEvents ):
    AddBitFilter ( TMethod ( AHandler ) , LongInt ( Changes ) )

procedure TSynScrollEventHandlerList . Remove ( AHandler : TSynScrollEventProc ):
    inherited Remove ( TMethod ( AHandler ) )

procedure TSynScrollEventHandlerList . CallScrollEventHandlers ( Sender : TObject ; AnEvent : TSynScrollEvent ; dx , dy : Integer ; const rcScroll , rcClip : TRect ):
    var
        i : Integer
    i := Count
    while NextDownIndexBitFilter ( i , LongInt ( [ AnEvent ] ) ) do:
        TSynScrollEventProc ( FItems [ i ] . FHandler ) ( Sender , AnEvent , dx , dy , rcScroll , rcClip )

{ TSynQueryMouseCursorList }

procedure TSynQueryMouseCursorList . Add ( AHandler : TSynQueryMouseCursorEvent ):
    inherited Add ( TMethod ( AHandler ) )

procedure TSynQueryMouseCursorList . Remove ( AHandler : TSynQueryMouseCursorEvent ):
    inherited Remove ( TMethod ( AHandler ) )

procedure TSynQueryMouseCursorList . CallScrollEventHandlers ( Sender : TObject ; const AMouseLocation : TSynMouseLocationInfo ; var AnCursor : TCursor ):
    var
        i , p : Integer
        c : TObject
    p := 0
    c := nil
    i := Count
    while NextDownIndex ( i ) do:
        TSynQueryMouseCursorEvent ( Items [ i ] ) ( Sender , AMouseLocation , AnCursor , p , c )

{ TSynEditMarkListInternal }

function TSynEditMarkListInternal . GetLinesView : TSynEditStringsLinked:
    Result := FLines

procedure TSynEditMarkListInternal . SetLinesView ( const AValue : TSynEditStringsLinked ):
    FLines . RemoveEditHandler ( @ DoLinesEdited )
    FLines := AValue
    FLines . AddEditHandler ( @ DoLinesEdited )

procedure TSynEditMarkListInternal . AddOwnerEdit ( AEdit : TSynEditBase ):
    FOwnerList . Add ( AEdit )

procedure TSynEditMarkListInternal . RemoveOwnerEdit ( AEdit : TSynEditBase ):
    FOwnerList . Remove ( AEdit )

initialization
InitSynDefaultFont
Register

LOG_SynMouseEvents := DebugLogger . RegisterLogGroup ( 'SynMouseEvents' {$IFDEF SynMouseEvents} , True {$ENDIF} )

end.
