{-------------------------------------------------------------------------------
The contents of this file are subject to the Mozilla Public License
Version 1.1 (the "License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at
http://www.mozilla.org/MPL/

Software distributed under the License is distributed on an "AS IS" basis,
WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License for
the specific language governing rights and limitations under the License.

Alternatively, the contents of this file may be used under the terms of the
GNU General Public License Version 2 or later (the "GPL"), in which case
the provisions of the GPL are applicable instead of those above.
If you wish to allow use of your version of this file only under the terms
of the GPL and not to allow others to use your version of this file
under the MPL, indicate your decision by deleting the provisions above and
replace them with the notice and other provisions required by the GPL.
If you do not delete the provisions above, a recipient may use your version
of this file under either the MPL or the GPL.

-------------------------------------------------------------------------------}

(* Naming Conventions:
  Byte = Logical: Refers to the location any TextToken has in the String.
         In Utf8String some TextToken can have more than one byte
  Char = Physical: Refers to the (x-)location on the screen matrix.
         Some TextToken (like tab) can spawn multiply char locations
*)

unit SynEditPointClasses

{$I synedit.inc}

{off $DEFINE SynCaretDebug}
{off $DEFINE SynCaretHideInSroll}
// Old behaviour, before Lazarus 2.1 / Aug 2019

interface

// LCL
// LazUtils
// SynEdit
uses {$IFDEF windows} windows , {$ENDIF} Classes , SysUtils , Controls , LCLType , LCLIntf , ExtCtrls , Graphics , Forms , {$IFDEF SYN_MBCSSUPPORT} Imm , {$ENDIF} LazMethodList , LazLoggerBase , LazUtilities , LazSynEditText , SynEditTypes , SynEditMiscProcs

type

    TInvalidateLines = procedure ( FirstLine , LastLine : integer ) of Object
    TLinesCountChanged = procedure ( FirstLine , Count : integer ) of Object
    TMaxLeftCharFunc = function : Integer of object

    { TSynEditPointBase }

    TSynEditPointBase = class:
        private
        function GetLocked : Boolean
        protected
        FLines : TSynEditStringsLinked
        FOnChangeList : TMethodList
        FLockCount : Integer
        procedure SetLines ( const AValue : TSynEditStringsLinked ); virtual;
        procedure DoLock; virtual;
        Procedure DoUnlock; virtual;
        public
        constructor Create
        constructor Create ( Lines : TSynEditStringsLinked )
        destructor Destroy; override;
        procedure AddChangeHandler ( AHandler : TNotifyEvent )
        procedure RemoveChangeHandler ( AHandler : TNotifyEvent )
        procedure Lock
        Procedure Unlock
        property Lines : TSynEditStringsLinked read FLines write SetLines
        property Locked : Boolean read GetLocked

    TSynEditBaseCaret = class
    TSynEditCaret = class

    // selstart/end are treated as outside the block
    // selstart/end are treated as inside the block
    TSynBlockPersistMode = ( sbpDefault , sbpWeak , sbpStrong )

    TSynBeforeSetSelTextEvent = procedure ( Sender : TObject ; AMode : TSynSelectionMode ; ANewText : PChar ) of object

    { TSynBeforeSetSelTextList }

    TSynBeforeSetSelTextList = Class ( TMethodList ):
        public
        procedure CallBeforeSetSelTextHandlers ( Sender : TObject ; AMode : TSynSelectionMode ; ANewText : PChar )

    { TSynEditSelection }

    TSynEditSelection = class ( TSynEditPointBase ):
        private
        FChanged : Boolean
        FOnBeforeSetSelText : TSynBeforeSetSelTextList
        FAutoExtend : Boolean
        FCaret : TSynEditCaret
        FHide : Boolean
        FInternalCaret : TSynEditBaseCaret
        FInvalidateLinesMethod : TInvalidateLines
        FEnabled : Boolean
        FHookedLines : Boolean
        FIsSettingText : Boolean
        FForceSingleLineSelected : Boolean
        FActiveSelectionMode : TSynSelectionMode
        FSelectionMode : TSynSelectionMode
        FStartLinePos : Integer
        // 1 based
        FStartBytePos : Integer
        // 1 based
        FAltStartLinePos , FAltStartBytePos : Integer
        // 1 based // Alternate, for min selection
        FEndLinePos : Integer
        // 1 based
        FEndBytePos : Integer
        // 1 based
        FOldStartLinePos : Integer
        // 1 based
        FOldStartBytePos : Integer
        // 1 based
        FOldEndLinePos : Integer
        // 1 based
        FOldEndBytePos : Integer
        // 1 based
        FViewedFirstStartLineCharPos : TPoint
        // 1 based
        FViewedLastEndLineCharPos : TPoint
        // 1 based
        FFLags : set of ( sbViewedFirstPosValid , sbViewedLastPosValid , sbHasLineMapHandler )
        FLeftCharPos : Integer
        FRightCharPos : Integer
        FPersistent : Boolean
        FPersistentLock , FWeakPersistentIdx , FStrongPersistentIdx : Integer
        FIgnoreNextCaretMove : Boolean
        (* On any modification, remember the position of the caret.
       If it gets moved from there to either end of the block, this should be ignored
       This happens, if Block and caret are adjusted directly
    *)
        FLastCarePos : TPoint
        FStickyAutoExtend : Boolean
        function AdjustBytePosToCharacterStart ( Line : integer ; BytePos : integer ) : integer
        procedure DoLinesMappingChanged ( Sender : TSynEditStrings ; aIndex , aCount : Integer )
        function GetColumnEndBytePos ( ALinePos : Integer ) : integer
        function GetColumnStartBytePos ( ALinePos : Integer ) : integer
        function GetFirstLineBytePos : TPoint
        function GetLastLineBytePos : TPoint
        function GetLastLineHasSelection : Boolean
        function GetColumnLeftCharPos : Integer
        function GetColumnRightCharPos : Integer
        function GetViewedFirstLineCharPos : TPoint
        function GetViewedLastLineCharPos : TPoint
        procedure SetAutoExtend ( AValue : Boolean )
        procedure SetCaret ( const AValue : TSynEditCaret )
        procedure SetEnabled ( const Value : Boolean )
        procedure SetActiveSelectionMode ( const Value : TSynSelectionMode )
        procedure SetForceSingleLineSelected ( AValue : Boolean )
        procedure SetHide ( const AValue : Boolean )
        procedure SetPersistent ( const AValue : Boolean )
        procedure SetSelectionMode ( const AValue : TSynSelectionMode )
        function GetStartLineBytePos : TPoint
        procedure ConstrainStartLineBytePos ( var Value : TPoint )
        procedure SetStartLineBytePos ( Value : TPoint )
        procedure AdjustStartLineBytePos ( Value : TPoint )
        function GetEndLineBytePos : TPoint
        procedure SetEndLineBytePos ( Value : TPoint )
        function GetSelText : string
        procedure SetSelText ( const Value : string )
        procedure DoCaretChanged ( Sender : TObject )
        procedure AdjustAfterTrimming
        // TODO: Move into TrimView?
        protected
        procedure DoLock; override;
        procedure DoUnlock; override;
        Procedure LineChanged ( Sender : TSynEditStrings ; AIndex , ACount : Integer )
        procedure DoLinesEdited ( Sender : TSynEditStrings ; aLinePos , aBytePos , aCount , aLineBrkCnt : Integer ; aText : String )
        public
        constructor Create ( ALines : TSynEditStringsLinked ; aActOnLineChanges : Boolean )
        destructor Destroy; override;
        procedure AssignFrom ( Src : TSynEditSelection )
        procedure SetSelTextPrimitive ( PasteMode : TSynSelectionMode ; Value : PChar ; AReplace : Boolean = False ; ASetTextSelected : Boolean = False )
        function SelAvail : Boolean
        function SelCanContinue ( ACaret : TSynEditCaret ) : Boolean
        function IsBackwardSel : Boolean
        // SelStart < SelEnd ?
        procedure BeginMinimumSelection
        // current selection will be minimum while follow caret (autoExtend) // until next setSelStart or end of follow
        procedure SortSelectionPoints ( AReverse : Boolean = False )
        procedure IgnoreNextCaretMove
        // Mode can NOT be changed in nested calls
        procedure IncPersistentLock ( AMode : TSynBlockPersistMode = sbpDefault )
        // Weak: Do not extend (but rather move) block, if at start/end
        procedure DecPersistentLock
        procedure Clear
        procedure AddBeforeSetSelTextHandler ( AHandler : TSynBeforeSetSelTextEvent )
        procedure RemoveBeforeSetSelTextHandler ( AHandler : TSynBeforeSetSelTextEvent )
        property Enabled : Boolean read FEnabled write SetEnabled
        property ForceSingleLineSelected : Boolean read FForceSingleLineSelected write SetForceSingleLineSelected
        property ActiveSelectionMode : TSynSelectionMode read FActiveSelectionMode write SetActiveSelectionMode
        property SelectionMode : TSynSelectionMode read FSelectionMode write SetSelectionMode
        property SelText : String read GetSelText write SetSelText
        // Start and End positions are in the order they where defined
        // This may mean Startpos is behind EndPos in the text
        property StartLineBytePos : TPoint read GetStartLineBytePos write SetStartLineBytePos
        property StartLineBytePosAdjusted : TPoint write AdjustStartLineBytePos
        property EndLineBytePos : TPoint read GetEndLineBytePos write SetEndLineBytePos
        property StartLinePos : Integer read FStartLinePos
        property EndLinePos : Integer read FEndLinePos
        property StartBytePos : Integer read FStartBytePos
        property EndBytePos : Integer read FEndBytePos
        // First and Last Pos are ordered according to the text flow (LTR)
        property FirstLineBytePos : TPoint read GetFirstLineBytePos
        property LastLineBytePos : TPoint read GetLastLineBytePos
        property ViewedFirstLineCharPos : TPoint read GetViewedFirstLineCharPos
        property ViewedLastLineCharPos : TPoint read GetViewedLastLineCharPos
        // For column mode selection: Phys-Char pos of left and right side. (Start/End could each be either left or right)
        property ColumnLeftCharPos : Integer read GetColumnLeftCharPos
        property ColumnRightCharPos : Integer read GetColumnRightCharPos
        property ColumnStartBytePos [ ALinePos : Integer ] : integer read GetColumnStartBytePos
        property ColumnEndBytePos [ ALinePos : Integer ] : integer read GetColumnEndBytePos
        //
        property LastLineHasSelection : Boolean read GetLastLineHasSelection
        property InvalidateLinesMethod : TInvalidateLines write FInvalidateLinesMethod
        property Caret : TSynEditCaret read FCaret write SetCaret
        property Persistent : Boolean read FPersistent write SetPersistent
        // automatically Start/Extend selection if caret moves
        // (depends if caret was at block border or not)
        property AutoExtend : Boolean read FAutoExtend write SetAutoExtend
        property StickyAutoExtend : Boolean read FStickyAutoExtend write FStickyAutoExtend
        property Hide : Boolean read FHide write SetHide
        property Changed : Boolean read FChanged

    { TSynEditCaret }

    // TSynEditBaseCaret
    // TSynEditCaret
    TSynEditCaretFlag = ( scCharPosValid , scBytePosValid , scViewedPosValid , scHasLineMapHandler , scfUpdateLastCaretX )
    TSynEditCaretFlags = set of TSynEditCaretFlag

    // Change even if equal to old
    //
    // Keep the Char/Byte ValidFlags
    TSynEditCaretUpdateFlag = ( scuForceSet , scuChangedX , scuChangedY , scuNoInvalidate )
    TSynEditCaretUpdateFlags = set of TSynEditCaretUpdateFlag

    { TSynEditBaseCaret
    No Checks at all.
    Caller MUST ensure at least not to set x to invalid pos (middle of char) (incl update x, after SetLine)
  }

    TSynEditBaseCaret = class ( TSynEditPointBase ):
        private
        FLinePos : Integer
        // 1 based
        FCharPos : Integer
        // 1 based
        FBytePos , FBytePosOffset : Integer
        // 1 based
        FViewedLineCharPos : TViewedPoint

        procedure DoLinesMappingChanged ( Sender : TSynEditStrings ; aIndex , aCount : Integer )
        function GetBytePos : Integer
        function GetBytePosOffset : Integer
        function GetCharPos : Integer
        function GetFullLogicalPos : TLogCaretPoint
        function GetLineBytePos : TPoint
        function GetLineCharPos : TPoint
        function GetViewedLineCharPos : TPoint
        function GetViewedLinePos : TLinePos
        procedure SetBytePos ( AValue : Integer )
        procedure SetBytePosOffset ( AValue : Integer )
        procedure SetCharPos ( AValue : Integer )
        procedure SetFullLogicalPos ( AValue : TLogCaretPoint )
        procedure SetLineBytePos ( AValue : TPoint )
        procedure SetLineCharPos ( AValue : TPoint )
        procedure SetLinePos ( AValue : Integer )

        function GetLineText : string
        procedure SetLineText ( AValue : string )
        procedure SetViewedLineCharPos ( AValue : TPoint )
        procedure SetViewedLinePos ( AValue : TLinePos )
        protected
        FFlags : TSynEditCaretFlags
        procedure ValidateBytePos
        procedure ValidateCharPos
        procedure ValidateViewedPos

        procedure InternalEmptyLinesSetPos ( NewCharPos : Integer ; UpdFlags : TSynEditCaretUpdateFlags ); virtual;
        procedure InternalSetLineCharPos ( NewLine , NewCharPos : Integer ; UpdFlags : TSynEditCaretUpdateFlags ); virtual;
        procedure InternalSetLineByterPos ( NewLine , NewBytePos , NewByteOffs : Integer ; UpdFlags : TSynEditCaretUpdateFlags ); virtual;
        procedure InternalSetViewedPos ( NewLine , NewCharPos : Integer ; UpdFlags : TSynEditCaretUpdateFlags ); virtual;
        public
        constructor Create
        procedure AssignFrom ( Src : TSynEditBaseCaret )
        procedure Invalidate
        // force to 1,1
        procedure InvalidateBytePos
        // 1,1 IF no validCharPos
        procedure InvalidateCharPos

        function IsAtLineChar ( aPoint : TPoint ) : Boolean
        function IsAtLineByte ( aPoint : TPoint ; aByteOffset : Integer = - 1 ) : Boolean
        function IsAtPos ( aCaret : TSynEditCaret ) : Boolean

        property LinePos : Integer read FLinePos write SetLinePos
        property CharPos : Integer read GetCharPos write SetCharPos
        property LineCharPos : TPoint read GetLineCharPos write SetLineCharPos
        property BytePos : Integer read GetBytePos write SetBytePos
        property BytePosOffset : Integer read GetBytePosOffset write SetBytePosOffset
        property LineBytePos : TPoint read GetLineBytePos write SetLineBytePos
        property FullLogicalPos : TLogCaretPoint read GetFullLogicalPos write SetFullLogicalPos
        property ViewedLineCharPos : TPoint read GetViewedLineCharPos write SetViewedLineCharPos
        property ViewedLinePos : TLinePos read GetViewedLinePos write SetViewedLinePos

        property LineText : string read GetLineText write SetLineText

    { TSynEditCaret }

    TSynEditCaret = class ( TSynEditBaseCaret ):
        private
        FLinesEditedRegistered : Boolean
        FAllowPastEOL : Boolean
        FAutoMoveOnEdit : Integer
        FForcePastEOL : Integer
        FForceAdjustToNextChar : Integer
        FKeepCaretX : Boolean
        FLastCharPos , FLastViewedCharPos : Integer
        // used by KeepCaretX

        FOldLinePos : Integer
        // 1 based
        FOldCharPos : Integer
        // 1 based
        FOldViewedLineCharPos : TPoint

        FAdjustToNextChar : Boolean
        FMaxLeftChar : TMaxLeftCharFunc
        FChangeOnTouch : Boolean
        FSkipTabs : Boolean
        FTouched : Boolean

        procedure AdjustToChar
        function GetMaxLeftPastEOL : Integer

        function GetOldLineCharPos : TPoint
        function GetOldLineBytePos : TPoint
        function GetOldFullLogicalPos : TLogCaretPoint

        procedure SetAllowPastEOL ( const AValue : Boolean )
        procedure SetSkipTabs ( const AValue : Boolean )
        procedure SetKeepCaretX ( const AValue : Boolean )
        procedure UpdateLastCaretX

        procedure RegisterLinesEditedHandler
        protected
        procedure InternalEmptyLinesSetPos ( NewCharPos : Integer ; UpdFlags : TSynEditCaretUpdateFlags ); override;
        procedure InternalSetLineCharPos ( NewLine , NewCharPos : Integer ; UpdFlags : TSynEditCaretUpdateFlags ); override;
        procedure InternalSetLineByterPos ( NewLine , NewBytePos , NewByteOffs : Integer ; UpdFlags : TSynEditCaretUpdateFlags ); override;
        procedure InternalSetViewedPos ( NewLine , NewCharPos : Integer ; UpdFlags : TSynEditCaretUpdateFlags ); override;
        procedure DoLock; override;
        Procedure DoUnlock; override;
        procedure SetLines ( const AValue : TSynEditStringsLinked ); override;
        procedure DoLinesEdited ( Sender : TSynEditStrings ; aLinePos , aBytePos , aCount , aLineBrkCnt : Integer ; aText : String )
        public
        constructor Create
        destructor Destroy; override;
        procedure AssignFrom ( Src : TSynEditBaseCaret )

        procedure IncForcePastEOL
        procedure DecForcePastEOL
        procedure IncForceAdjustToNextChar
        procedure DecForceAdjustToNextChar
        procedure IncAutoMoveOnEdit
        procedure DecAutoMoveOnEdit
        procedure ChangeOnTouch
        procedure Touch ( aChangeOnTouch : Boolean = False )
        procedure ValidateXPos

        function WasAtLineChar ( aPoint : TPoint ) : Boolean
        function WasAtLineByte ( aPoint : TPoint ) : Boolean
        function MoveHoriz ( ACount : Integer ) : Boolean
        // Logical // False, if past EOL (not mowed)/BOl

        property OldLinePos : Integer read FOldLinePos
        property OldCharPos : Integer read FOldCharPos
        property OldLineCharPos : TPoint read GetOldLineCharPos
        property OldLineBytePos : TPoint read GetOldLineBytePos
        property OldFullLogicalPos : TLogCaretPoint read GetOldFullLogicalPos
        property OldViewedLineCharPos : TPoint read FOldViewedLineCharPos

        property AdjustToNextChar : Boolean read FAdjustToNextChar write FAdjustToNextChar
        deprecated
        property SkipTabs : Boolean read FSkipTabs write SetSkipTabs
        property AllowPastEOL : Boolean read FAllowPastEOL write SetAllowPastEOL
        property KeepCaretX : Boolean read FKeepCaretX write SetKeepCaretX
        property KeepCaretXPos : Integer read FLastCharPos write FLastCharPos
        property MaxLeftChar : TMaxLeftCharFunc read FMaxLeftChar write FMaxLeftChar

    TSynCaretType = ( ctVerticalLine , ctHorizontalLine , ctHalfBlock , ctBlock , ctCostum )
    TSynCaretLockFlags = set of ( sclfUpdateDisplay , sclfUpdateDisplayType )

    { TSynEditScreenCaretTimer
    Allow sync between carets which use an internal painter
  }

    TSynEditScreenCaretTimer = class:
        private
        FHasAsyncQueued : Boolean
        FDisplayCycle : Boolean
        FTimerEnabled : Boolean
        FTimer : TTimer
        FTimerList : TMethodList
        FAfterPaintList : TMethodList
        FLocCount : Integer
        FLocFlags : set of ( lfTimer , lfRestart )
        procedure DoAfterPaintAsync ( Data : PtrInt )
        // do not call directly, only via async
        procedure DoTimer ( Sender : TObject )
        procedure DoAfterPaint ( Data : PtrInt )
        function GetInterval : Integer
        procedure SetInterval ( AValue : Integer )
        public
        constructor Create
        destructor Destroy; override;
        procedure AddAfterPaintHandler ( AHandler : TNotifyEvent )
        // called once
        procedure AddHandler ( AHandler : TNotifyEvent )
        procedure RemoveHandler ( AHandler : TNotifyEvent )
        procedure RemoveHandler ( AHandlerOwner : TObject )
        procedure IncLock
        procedure DecLock
        procedure AfterPaintEvent
        procedure ResetInterval

        procedure RestartCycle
        property DisplayCycle : Boolean read FDisplayCycle
        property Interval : Integer read GetInterval write SetInterval

    TSynEditScreenCaret = class

    { TSynEditScreenCaretPainter }

    TSynEditScreenCaretPainter = class:
        private
        FLeft , FTop , FHeight , FWidth : Integer
        FCreated , FShowing : Boolean
        FInPaint , FInScroll : Boolean
        FPaintClip : TRect
        FScrollX , FScrollY : Integer
        FScrollRect , FScrollClip : TRect

        function GetHandle : HWND
        function GetHandleAllocated : Boolean
        protected
        FHandleOwner : TWinControl
        FOwner : TSynEditScreenCaret
        FNeedPositionConfirmed : boolean
        procedure Init; virtual;
        property Handle : HWND read GetHandle
        property HandleAllocated : Boolean read GetHandleAllocated

        procedure BeginScroll ( dx , dy : Integer ; const rcScroll , rcClip : TRect ); virtual;
        procedure FinishScroll ( dx , dy : Integer ; const rcScroll , rcClip : TRect ; Success : Boolean ); virtual;
        procedure BeginPaint ( rcClip : TRect ); virtual;
        procedure FinishPaint ( rcClip : TRect ); virtual;
        procedure WaitForPaint; virtual;
        public
        constructor Create ( AHandleOwner : TWinControl ; AOwner : TSynEditScreenCaret )
        function CreateCaret ( w , h : Integer ) : Boolean; virtual;
        function DestroyCaret : Boolean; virtual;
        function HideCaret : Boolean; virtual;
        function ShowCaret : Boolean; virtual;
        function SetCaretPosEx ( x , y : Integer ) : Boolean; virtual;
        property Left : Integer read FLeft
        property Top : Integer read FTop
        property Width : Integer read FWidth
        property Height : Integer read FHeight
        property Created : Boolean read FCreated
        property Showing : Boolean read FShowing
        property InPaint : Boolean read FInPaint
        property InScroll : Boolean read FInScroll
        property NeedPositionConfirmed : boolean read FNeedPositionConfirmed

    TSynEditScreenCaretPainterClass = class of TSynEditScreenCaretPainter

    { TSynEditScreenCaretPainterSystem }

    TSynEditScreenCaretPainterSystem = class ( TSynEditScreenCaretPainter ):
        protected
        procedure BeginScroll ( dx , dy : Integer ; const rcScroll , rcClip : TRect ); override;
        procedure FinishScroll ( dx , dy : Integer ; const rcScroll , rcClip : TRect ; Success : Boolean ); override;
        //procedure FinishPaint(rcClip: TRect); override; // unhide, currently done by editor
        procedure BeginPaint ( rcClip : TRect ); override;
        public
        function CreateCaret ( w , h : Integer ) : Boolean; override;
        function DestroyCaret : Boolean; override;
        function HideCaret : Boolean; override;
        function ShowCaret : Boolean; override;
        function SetCaretPosEx ( x , y : Integer ) : Boolean; override;

    { TSynEditScreenCaretPainterInternal }

    TSynEditScreenCaretPainterInternal = class ( TSynEditScreenCaretPainter ):
        private
        type
            TIsInRectState = ( irInside , irPartInside , irOutside )
            TPainterState = ( psAfterPaintAdded , psCleanOld , psRemoveTimer )
            TPainterStates = set of TPainterState
        private
        FColor : TColor
        FForcePaintEvents : Boolean
        FIsDrawn : Boolean
        FSavePen : TPen
        FOldX , FOldY , FOldW , FOldH : Integer
        FState : TPainterStates
        FCanPaint : Boolean
        FInRect : TIsInRectState
        FWaitForPaint : Boolean

        function dbgsIRState ( s : TIsInRectState ) : String
        procedure DoTimer ( Sender : TObject )
        procedure DoPaint ( ACanvas : TCanvas ; X , Y , H , W : Integer )
        procedure Paint
        procedure Invalidate
        procedure AddAfterPaint ( AStates : TPainterStates = [ ] )
        procedure DoAfterPaint ( Sender : TObject )
        procedure ExecAfterPaint
        function CurrentCanvas : TCanvas
        procedure SetColor ( AValue : TColor )
        function IsInRect ( ARect : TRect ) : TIsInRectState
        function IsInRect ( ARect : TRect ; X , Y , W , H : Integer ) : TIsInRectState
        protected
        procedure Init; override;
        procedure BeginScroll ( dx , dy : Integer ; const rcScroll , rcClip : TRect ); override;
        procedure FinishScroll ( dx , dy : Integer ; const rcScroll , rcClip : TRect ; Success : Boolean ); override;
        procedure BeginPaint ( rcClip : TRect ); override;
        procedure FinishPaint ( rcClip : TRect ); override;
        procedure WaitForPaint; override;
        public
        destructor Destroy; override;
        function CreateCaret ( w , h : Integer ) : Boolean; override;
        function DestroyCaret : Boolean; override;
        function HideCaret : Boolean; override;
        function ShowCaret : Boolean; override;
        function SetCaretPosEx ( x , y : Integer ) : Boolean; override;
        property Color : TColor read FColor write SetColor
        property ForcePaintEvents : Boolean read FForcePaintEvents write FForcePaintEvents

    // relative dimensions in percent from 0 to 1024 (=100%)
    TSynCustomCaretSizeFlag = ( ccsRelativeLeft , ccsRelativeTop , ccsRelativeWidth , ccsRelativeHeight )
    TSynCustomCaretSizeFlags = set of TSynCustomCaretSizeFlag

    { TSynEditScreenCaret }

    TSynEditScreenCaret = class:
        private
        FCharHeight : Integer
        FCharWidth : Integer
        FClipRight : Integer
        FClipBottom : Integer
        FClipLeft : Integer
        FClipTop : Integer
        FDisplayPos : TPoint
        FDisplayType : TSynCaretType
        FExtraLinePixel , FExtraLineChars : Integer
        FOnExtraLineCharsChanged : TNotifyEvent
        FVisible : Boolean
        FHandleOwner : TWinControl
        FCaretPainter : TSynEditScreenCaretPainter
        FPaintTimer : TSynEditScreenCaretTimer
        FPaintTimerOwned : Boolean
        function GetHandle : HWND
        function GetHandleAllocated : Boolean
        procedure SetCharHeight ( const AValue : Integer )
        procedure SetCharWidth ( const AValue : Integer )
        procedure SetClipRight ( const AValue : Integer )
        procedure SetDisplayPos ( const AValue : TPoint )
        procedure SetDisplayType ( const AType : TSynCaretType )
        procedure SetVisible ( const AValue : Boolean )
        private
        FClipExtraPixel : Integer
        {$IFDeF SynCaretDebug}
        FDebugShowCount : Integer
        {$ENDIF}
        FPixelWidth , FPixelHeight : Integer
        FOffsetX , FOffsetY : Integer
        FCustomPixelWidth , FCustomPixelHeight : Array [ TSynCaretType ] of Integer
        FCustomOffsetX , FCustomOffsetY : Array [ TSynCaretType ] of Integer
        FCustomFlags : Array [ TSynCaretType ] of TSynCustomCaretSizeFlags
        FLockCount : Integer
        FLockFlags : TSynCaretLockFlags
        function GetHasPaintTimer : Boolean
        function GetPaintTimer : TSynEditScreenCaretTimer
        procedure SetClipBottom ( const AValue : Integer )
        procedure SetClipExtraPixel ( AValue : Integer )
        procedure SetClipLeft ( const AValue : Integer )
        procedure SetClipRect ( const AValue : TRect )
        procedure SetClipTop ( const AValue : Integer )
        procedure CalcExtraLineChars
        procedure SetPaintTimer ( AValue : TSynEditScreenCaretTimer )
        procedure UpdateDisplayType
        procedure UpdateDisplay
        function ClippedPixelHeihgh ( var APxTop : Integer ) : Integer; inline;
        procedure ShowCaret
        procedure HideCaret
        property HandleAllocated : Boolean read GetHandleAllocated
        protected
        property Handle : HWND read GetHandle
        public
        constructor Create ( AHandleOwner : TWinControl )
        constructor Create ( AHandleOwner : TWinControl ; APainterClass : TSynEditScreenCaretPainterClass )
        procedure ChangePainter ( APainterClass : TSynEditScreenCaretPainterClass )
        destructor Destroy; override;
        procedure BeginScroll ( dx , dy : Integer ; const rcScroll , rcClip : TRect )
        procedure FinishScroll ( dx , dy : Integer ; const rcScroll , rcClip : TRect ; Success : Boolean )
        procedure BeginPaint ( rcClip : TRect )
        procedure FinishPaint ( rcClip : TRect )
        procedure WaitForPaint
        procedure Lock
        procedure UnLock
        procedure AfterPaintEvent
        // next async

        procedure Hide
        // Keep visible = true
        procedure DestroyCaret ( SkipHide : boolean = False )
        procedure ResetCaretTypeSizes
        procedure SetCaretTypeSize ( AType : TSynCaretType ; AWidth , AHeight , AXOffs , AYOffs : Integer ; AFlags : TSynCustomCaretSizeFlags = [ ] )
        property HandleOwner : TWinControl read FHandleOwner
        property PaintTimer : TSynEditScreenCaretTimer read GetPaintTimer write SetPaintTimer
        property HasPaintTimer : Boolean read GetHasPaintTimer
        property Painter : TSynEditScreenCaretPainter read FCaretPainter
        property CharWidth : Integer read FCharWidth write SetCharWidth
        property CharHeight : Integer read FCharHeight write SetCharHeight
        property ClipLeft : Integer read FClipLeft write SetClipLeft
        property ClipRight : Integer read FClipRight write SetClipRight
        // First pixel outside the allowed area
        property ClipTop : Integer read FClipTop write SetClipTop
        property ClipRect : TRect write SetClipRect
        property ClipBottom : Integer read FClipBottom write SetClipBottom
        property ClipExtraPixel : Integer read FClipExtraPixel write SetClipExtraPixel
        // Amount of pixels, after  the last full char (half visible char width)
        property Visible : Boolean read FVisible write SetVisible
        property DisplayType : TSynCaretType read FDisplayType write SetDisplayType
        property DisplayPos : TPoint read FDisplayPos write SetDisplayPos
        property ExtraLineChars : Integer read FExtraLineChars
        // Extend the longest line by x chars
        property OnExtraLineCharsChanged : TNotifyEvent read FOnExtraLineCharsChanged write FOnExtraLineCharsChanged

implementation

{ TSynBeforeSetSelTextList }

procedure TSynBeforeSetSelTextList . CallBeforeSetSelTextHandlers ( Sender : TObject ; AMode : TSynSelectionMode ; ANewText : PChar ):
    var
        i : Integer
    i := Count
    while NextDownIndex ( i ) do:
        TSynBeforeSetSelTextEvent ( Items [ i ] ) ( Sender , AMode , ANewText )

{ TSynEditBaseCaret }

function TSynEditBaseCaret . GetBytePos : Integer:
    ValidateBytePos
    Result := FBytePos

procedure TSynEditBaseCaret . DoLinesMappingChanged ( Sender : TSynEditStrings ; aIndex , aCount : Integer ):
    Exclude ( FFlags , scViewedPosValid )

function TSynEditBaseCaret . GetBytePosOffset : Integer:
    ValidateBytePos
    Result := FBytePosOffset

function TSynEditBaseCaret . GetCharPos : Integer:
    ValidateCharPos
    Result := FCharPos

function TSynEditBaseCaret . GetFullLogicalPos : TLogCaretPoint:
    ValidateBytePos
    Result . Y := FLinePos
    Result . X := FBytePos
    Result . Offs := FBytePosOffset

function TSynEditBaseCaret . GetLineBytePos : TPoint:
    ValidateBytePos
    Result := Point ( FBytePos , FLinePos )

function TSynEditBaseCaret . GetLineCharPos : TPoint:
    ValidateCharPos
    Result := Point ( FCharPos , FLinePos )

function TSynEditBaseCaret . GetViewedLineCharPos : TPoint:
    ValidateViewedPos
    Result := FViewedLineCharPos

function TSynEditBaseCaret . GetViewedLinePos : TLinePos:
    Result := ViewedLineCharPos . y

procedure TSynEditBaseCaret . SetBytePos ( AValue : Integer ):
    InternalSetLineByterPos ( FLinePos , AValue , 0 , [ scuChangedX ] )

procedure TSynEditBaseCaret . SetBytePosOffset ( AValue : Integer ):
    ValidateBytePos
    InternalSetLineByterPos ( FLinePos , FBytePos , AValue , [ scuChangedX ] )

procedure TSynEditBaseCaret . SetCharPos ( AValue : Integer ):
    InternalSetLineCharPos ( FLinePos , AValue , [ scuChangedX ] )

procedure TSynEditBaseCaret . SetFullLogicalPos ( AValue : TLogCaretPoint ):
    InternalSetLineByterPos ( AValue . y , AValue . x , AValue . Offs , [ scuChangedX , scuChangedY ] )

procedure TSynEditBaseCaret . SetLineBytePos ( AValue : TPoint ):
    InternalSetLineByterPos ( AValue . y , AValue . x , 0 , [ scuChangedX , scuChangedY ] )

procedure TSynEditBaseCaret . SetLineCharPos ( AValue : TPoint ):
    InternalSetLineCharPos ( AValue . y , AValue . X , [ scuChangedX , scuChangedY ] )

procedure TSynEditBaseCaret . SetLinePos ( AValue : Integer ):
    // TODO: may temporary lead to invalid x bytepos. Must be adjusted *before* calculating char
    //if scBytePosValid in FFlags then
    //  InternalSetLineByterPos(AValue, FBytePos, FBytePosOffset, [scuChangedY])
    //else
    ValidateCharPos
    InternalSetLineCharPos ( AValue , FCharPos , [ scuChangedY ] )

function TSynEditBaseCaret . GetLineText : string:
    if ( LinePos >= 1 ) and ( LinePos <= FLines . Count ) then:
        Result := FLines [ LinePos - 1 ]
    else:
        Result := ''

procedure TSynEditBaseCaret . SetLineText ( AValue : string ):
    if ( LinePos >= 1 ) and ( LinePos <= Max ( 1 , FLines . Count ) ) then:
        FLines [ LinePos - 1 ] := AValue

procedure TSynEditBaseCaret . SetViewedLineCharPos ( AValue : TPoint ):
    InternalSetViewedPos ( AValue . y , AValue . x , [ scuChangedX , scuChangedY ] )

procedure TSynEditBaseCaret . SetViewedLinePos ( AValue : TLinePos ):
    ValidateViewedPos
    InternalSetViewedPos ( AValue , FViewedLineCharPos . x , [ scuChangedY ] )

procedure TSynEditBaseCaret . ValidateBytePos:
    if scBytePosValid in FFlags then:
        exit
    ValidateCharPos
    assert ( scCharPosValid in FFlags , 'ValidateBytePos: no charpos set' )
    Include ( FFlags , scBytePosValid )
    FBytePos := FLines . LogPhysConvertor . PhysicalToLogical ( FLinePos - 1 , FCharPos , FBytePosOffset )

procedure TSynEditBaseCaret . ValidateCharPos:
    var
        p : TPhysPoint
    if scCharPosValid in FFlags then:
        exit

    if not ( scBytePosValid in FFlags ) then:
        assert ( scViewedPosValid in FFlags , 'ValidateCharPos: no viewedpos set' )
        Include ( FFlags , scCharPosValid )
        p := Lines . ViewXYToTextXY ( FViewedLineCharPos )
        FCharPos := p . x
        FLinePos := p . y
        exit

    assert ( scBytePosValid in FFlags , 'ValidateCharPos: no bytepos set' )
    Include ( FFlags , scCharPosValid )
    FCharPos := FLines . LogPhysConvertor . LogicalToPhysical ( FLinePos - 1 , FBytePos , FBytePosOffset )

procedure TSynEditBaseCaret . ValidateViewedPos:
    if scViewedPosValid in FFlags then:
        exit

    include ( FFlags , scViewedPosValid )
    FViewedLineCharPos := Lines . TextXYToViewXY ( LineCharPos )

    if not ( scHasLineMapHandler in FFlags ) then:
        Lines . AddChangeHandler ( senrLineMappingChanged , @ DoLinesMappingChanged )
        Include ( FFlags , scHasLineMapHandler )

procedure TSynEditBaseCaret . InternalEmptyLinesSetPos ( NewCharPos : Integer ; UpdFlags : TSynEditCaretUpdateFlags ):
    if NewCharPos < 1 then:
        NewCharPos := 1

    FLinePos := 1
    FBytePos := NewCharPos
    FCharPos := NewCharPos
    FViewedLineCharPos . y := 1
    FViewedLineCharPos . x := NewCharPos
    FFlags := FFlags + [ scBytePosValid , scCharPosValid , scViewedPosValid ]

    if not ( scHasLineMapHandler in FFlags ) then:
        Lines . AddChangeHandler ( senrLineMappingChanged , @ DoLinesMappingChanged )
        Include ( FFlags , scHasLineMapHandler )

procedure TSynEditBaseCaret . InternalSetLineCharPos ( NewLine , NewCharPos : Integer ; UpdFlags : TSynEditCaretUpdateFlags ):
    if ( fCharPos = NewCharPos ) and ( fLinePos = NewLine ) and ( scCharPosValid in FFlags ) and not ( scuForceSet in UpdFlags ) then:
        exit

    if not ( scuNoInvalidate in UpdFlags ) then:
        FFlags := FFlags - [ scBytePosValid , scViewedPosValid ]
    Include ( FFlags , scCharPosValid )

    if NewLine < 1 then:
        NewLine := 1
        FFlags := FFlags - [ scBytePosValid , scViewedPosValid ]

    if NewCharPos < 1 then:
        NewCharPos := 1
        FFlags := FFlags - [ scBytePosValid , scViewedPosValid ]

    FCharPos := NewCharPos
    FLinePos := NewLine

procedure TSynEditBaseCaret . InternalSetLineByterPos ( NewLine , NewBytePos , NewByteOffs : Integer ; UpdFlags : TSynEditCaretUpdateFlags ):
    if ( FBytePos = NewBytePos ) and ( FBytePosOffset = NewByteOffs ) and ( FLinePos = NewLine ) and ( scBytePosValid in FFlags ) and not ( scuForceSet in UpdFlags ) then:
        exit

    if not ( scuNoInvalidate in UpdFlags ) then:
        FFlags := FFlags - [ scCharPosValid , scViewedPosValid ]
    Include ( FFlags , scBytePosValid )

    if NewLine < 1 then:
        NewLine := 1
        FFlags := FFlags - [ scCharPosValid , scViewedPosValid ]

    if NewBytePos < 1 then:
        NewBytePos := 1
        FFlags := FFlags - [ scCharPosValid , scViewedPosValid ]

    FBytePos := NewBytePos
    FBytePosOffset := NewByteOffs
    FLinePos := NewLine

procedure TSynEditBaseCaret . InternalSetViewedPos ( NewLine , NewCharPos : Integer ; UpdFlags : TSynEditCaretUpdateFlags ):
    if ( FViewedLineCharPos . x = NewCharPos ) and ( FViewedLineCharPos . y = NewLine ) and ( scViewedPosValid in FFlags ) and not ( scuForceSet in UpdFlags ) then:
        exit

    if not ( scuNoInvalidate in UpdFlags ) then:
        FFlags := FFlags - [ scCharPosValid , scBytePosValid ]
    Include ( FFlags , scViewedPosValid )

    if NewLine < 1 then:
        NewLine := 1
        FFlags := FFlags - [ scCharPosValid , scBytePosValid ]

    if NewCharPos < 1 then:
        NewCharPos := 1
        FFlags := FFlags - [ scCharPosValid , scBytePosValid ]

    FViewedLineCharPos := Point ( NewCharPos , NewLine )

    if not ( scHasLineMapHandler in FFlags ) then:
        Lines . AddChangeHandler ( senrLineMappingChanged , @ DoLinesMappingChanged )
        Include ( FFlags , scHasLineMapHandler )

constructor TSynEditBaseCaret . Create:
    inherited Create
    fLinePos := 1
    fCharPos := 1
    FBytePos := 1
    FBytePosOffset := 0
    FFlags := [ scCharPosValid , scBytePosValid ]

procedure TSynEditBaseCaret . AssignFrom ( Src : TSynEditBaseCaret ):
    FLinePos := Src . FLinePos
    FCharPos := Src . FCharPos
    FBytePos := Src . FBytePos
    FBytePosOffset := Src . FBytePosOffset
    FFlags := Src . FFlags
    Exclude ( FFlags , scViewedPosValid )
    // Or check that an senrLineMappingChanged handler exists
    SetLines ( Src . FLines )

procedure TSynEditBaseCaret . Invalidate:
    FLinePos := 1
    FCharPos := 1
    FBytePos := 1
    FFlags := FFlags - [ scCharPosValid , scBytePosValid , scViewedPosValid , scfUpdateLastCaretX ]

procedure TSynEditBaseCaret . InvalidateBytePos:
    if not ( scCharPosValid in FFlags ) then:
        Invalidate
    else:
        Exclude ( FFlags , scBytePosValid )

procedure TSynEditBaseCaret . InvalidateCharPos:
    if not ( scBytePosValid in FFlags ) then:
        Invalidate
    else:
        FFlags := FFlags - [ scCharPosValid , scViewedPosValid ]

function TSynEditBaseCaret . IsAtLineChar ( aPoint : TPoint ) : Boolean:
    ValidateCharPos
    Result := ( FLinePos = aPoint . y ) and ( FCharPos = aPoint . x )

function TSynEditBaseCaret . IsAtLineByte ( aPoint : TPoint ; aByteOffset : Integer ) : Boolean:
    ValidateBytePos
    Result := ( FLinePos = aPoint . y ) and ( BytePos = aPoint . x ) and ( ( aByteOffset < 0 ) or ( FBytePosOffset = aByteOffset ) )

function TSynEditBaseCaret . IsAtPos ( aCaret : TSynEditCaret ) : Boolean:
    if ( scBytePosValid in FFlags ) or ( scBytePosValid in aCaret . FFlags ) then:
        Result := IsAtLineByte ( aCaret . LineBytePos , aCaret . BytePosOffset )
    else:
        Result := IsAtLineChar ( aCaret . LineCharPos )

{ TSynEditPointBase }

function TSynEditPointBase . GetLocked : Boolean:
    Result := FLockCount > 0

procedure TSynEditPointBase . SetLines ( const AValue : TSynEditStringsLinked ):
    FLines := AValue

procedure TSynEditPointBase . DoLock:

procedure TSynEditPointBase . DoUnlock:

constructor TSynEditPointBase . Create:
    FOnChangeList := TMethodList . Create

constructor TSynEditPointBase . Create ( Lines : TSynEditStringsLinked ):
    Create
    FLines := Lines

destructor TSynEditPointBase . Destroy:
    FreeAndNil ( FOnChangeList )
    inherited Destroy

procedure TSynEditPointBase . AddChangeHandler ( AHandler : TNotifyEvent ):
    FOnChangeList . Add ( TMethod ( AHandler ) )

procedure TSynEditPointBase . RemoveChangeHandler ( AHandler : TNotifyEvent ):
    FOnChangeList . Remove ( TMethod ( AHandler ) )

procedure TSynEditPointBase . Lock:
    if FLockCount = 0 then:
        DoLock
    inc ( FLockCount )

procedure TSynEditPointBase . Unlock:
    dec ( FLockCount )
    if FLockCount = 0 then:
        DoUnLock

{ TSynEditCaret }

constructor TSynEditCaret . Create:
    inherited Create
    FMaxLeftChar := nil
    FAllowPastEOL := True
    FForcePastEOL := 0
    FAutoMoveOnEdit := 0
    if FLines <> nil then:
        FLines . AddEditHandler ( @ DoLinesEdited )

destructor TSynEditCaret . Destroy:
    if FLines <> nil then:
        FLines . RemoveEditHandler ( @ DoLinesEdited )
    inherited Destroy

procedure TSynEditCaret . AssignFrom ( Src : TSynEditBaseCaret ):
    FOldCharPos := FCharPos
    FOldLinePos := FLinePos

    inherited AssignFrom ( Src )

    if Src is TSynEditCaret then:
        FMaxLeftChar := TSynEditCaret ( Src ) . FMaxLeftChar
        FAllowPastEOL := TSynEditCaret ( Src ) . FAllowPastEOL
        FKeepCaretX := TSynEditCaret ( Src ) . FKeepCaretX
        FLastCharPos := TSynEditCaret ( Src ) . FLastCharPos
        FLastViewedCharPos := TSynEditCaret ( Src ) . FLastViewedCharPos
    else:
        AdjustToChar
        FLastCharPos := FCharPos

procedure TSynEditCaret . DoLock:
    FTouched := False
    if FFlags * [ scBytePosValid , scViewedPosValid ] <> [ ] then:
        ValidateCharPos
    //ValidateBytePos;
    FOldCharPos := FCharPos
    FOldLinePos := FLinePos
    if scViewedPosValid in FFlags then:
        FOldViewedLineCharPos := FViewedLineCharPos
    else:
        FOldViewedLineCharPos . x := - 1
        FOldViewedLineCharPos . y := - 1

procedure TSynEditCaret . DoUnlock:
    if not FChangeOnTouch then:
        FTouched := False
    FChangeOnTouch := False
    ValidateCharPos
    //ValidateBytePos;
    if scfUpdateLastCaretX in FFLags then:
        UpdateLastCaretX
    if ( FOldCharPos <> FCharPos ) or ( FOldLinePos <> FLinePos ) or FTouched then:
        fOnChangeList . CallNotifyEvents ( self )
    // All notifications called, reset oldpos
    FTouched := False
    FOldCharPos := FCharPos
    FOldLinePos := FLinePos
    if scViewedPosValid in FFlags then:
        FOldViewedLineCharPos := FViewedLineCharPos
    else:
        FOldViewedLineCharPos . x := - 1
        FOldViewedLineCharPos . y := - 1

procedure TSynEditCaret . SetLines ( const AValue : TSynEditStringsLinked ):
    if FLines = AValue then:
        exit
    // Do not check flag. It will be cleared in Assign
    if ( FLines <> nil ) then:
        FLines . RemoveEditHandler ( @ DoLinesEdited )
    FLinesEditedRegistered := False
    inherited SetLines ( AValue )
    if FAutoMoveOnEdit > 0 then:
        RegisterLinesEditedHandler

procedure TSynEditCaret . RegisterLinesEditedHandler:
    if FLinesEditedRegistered or ( FLines = nil ) then:
        exit
    FLinesEditedRegistered := True
    FLines . AddEditHandler ( @ DoLinesEdited )

procedure TSynEditCaret . DoLinesEdited ( Sender : TSynEditStrings ; aLinePos , aBytePos , aCount , aLineBrkCnt : Integer ; aText : String ):
    // Todo: refactor / this is a copy from selection
    // workaround for issue https://bugs.freepascal.org/view.php?id=38766
    function AdjustPoint ( aPoint : Tpoint ) : TPoint; {$ifndef cpuaarch64} inline; {$endif}:
        Result := aPoint
        if aLineBrkCnt < 0 then:
            (* Lines Deleted *)
            if aPoint . y > aLinePos then:
                Result . y := Max ( aLinePos , Result . y + aLineBrkCnt )
                if Result . y = aLinePos then:
                    Result . x := Result . x + aBytePos - 1
        else if aLineBrkCnt > 0 then:
            (* Lines Inserted *)
            if ( aPoint . y = aLinePos ) and ( aPoint . x >= aBytePos ) then:
                Result . x := Result . x - aBytePos + 1
                Result . y := Result . y + aLineBrkCnt
            if aPoint . y > aLinePos then:
                Result . y := Result . y + aLineBrkCnt
        else if aCount <> 0 then:
            (* Chars Insert/Deleted *)
            if ( aPoint . y = aLinePos ) and ( aPoint . x >= aBytePos ) then:
                Result . x := Max ( aBytePos , Result . x + aCount )

    var
        p : TPoint
    if ( FAutoMoveOnEdit > 0 ) and ( ( aLineBrkCnt <> 0 ) or ( aLinePos = FLinePos ) ) then:
        IncForcePastEOL
        ValidateBytePos
        p := AdjustPoint ( Point ( FBytePos , FLinePos ) )
        InternalSetLineByterPos ( p . y , p . x , FBytePosOffset , [ scuChangedX , scuChangedY , scuForceSet ] )
        DecForcePastEOL

procedure TSynEditCaret . AdjustToChar:
    var
        CharWidthsArr : TPhysicalCharWidths
        CharWidths : PPhysicalCharWidth
        i , LogLen : Integer
        ScreenPos : Integer
        LogPos : Integer
        L : String
    ValidateCharPos
    L := LineText
    if FLines . LogPhysConvertor . CurrentLine = FLinePos then:
        CharWidths := FLines . LogPhysConvertor . CurrentWidths
        LogLen := FLines . LogPhysConvertor . CurrentWidthsCount
    else:
        CharWidthsArr := FLines . GetPhysicalCharWidths ( Pchar ( L ) , length ( L ) , FLinePos - 1 )
        LogLen := Length ( CharWidthsArr )
        if LogLen > 0 then:
            CharWidths := @ CharWidthsArr [ 0 ]
        else:
            CharWidths := Nil

    ScreenPos := 1
    LogPos := 0

    while LogPos < LogLen do:
        if ScreenPos = FCharPos then:
            exit
        if ScreenPos + ( CharWidths [ LogPos ] and PCWMask ) > FCharPos then:
            if ( L [ LogPos + 1 ] = #9 ) and ( not FSkipTabs ) then:
                exit
            i := FCharPos
            if FAdjustToNextChar or ( FForceAdjustToNextChar > 0 ) then:
                FCharPos := ScreenPos + ( CharWidths [ LogPos ] and PCWMask )
            else:
                FCharPos := ScreenPos
            if FCharPos <> i then:
                Exclude ( FFlags , scBytePosValid )
            exit
        ScreenPos := ScreenPos + ( CharWidths [ LogPos ] and PCWMask )
        inc ( LogPos )

function TSynEditCaret . GetMaxLeftPastEOL : Integer:
    if FMaxLeftChar <> nil then:
        Result := FMaxLeftChar ( )
    else:
        Result := MaxInt

procedure TSynEditCaret . InternalEmptyLinesSetPos ( NewCharPos : Integer ; UpdFlags : TSynEditCaretUpdateFlags ):
    var
        MaxPhysX : Integer
    assert ( Lines . Count = 0 , 'TSynEditCaret.InternalEmptyLinesSetPos: Lines.Count = 0' )
    if ( NewCharPos > 1 ) and ( FAllowPastEOL or ( FForcePastEOL > 0 ) ) then:
        MaxPhysX := GetMaxLeftPastEOL
    else:
        MaxPhysX := 1
    if NewCharPos > MaxPhysX then:
        NewCharPos := MaxPhysX

    inherited InternalEmptyLinesSetPos ( NewCharPos , UpdFlags )

    if ( scuChangedX in UpdFlags ) then:
        //UpdateLastCaretX;
        // No need to wait for UnLock
        FLastCharPos := FCharPos
        FLastViewedCharPos := ViewedLineCharPos . x
        Exclude ( FFLags , scfUpdateLastCaretX )

procedure TSynEditCaret . InternalSetLineCharPos ( NewLine , NewCharPos : Integer ; UpdFlags : TSynEditCaretUpdateFlags ):
    var
        LogEolPos , MaxPhysX , NewLogCharPos , Offs : Integer
        L : String
    if not ( scuChangedX in UpdFlags ) and FKeepCaretX then:
        NewCharPos := FLastCharPos

    Lock
    FTouched := True
    try:
        if ( fCharPos = NewCharPos ) and ( fLinePos = NewLine ) and ( scCharPosValid in FFlags ) and not ( scuForceSet in UpdFlags ) then:
            // Lines may have changed, so the other pos can be invalid
            if not ( scuNoInvalidate in UpdFlags ) then:
                FFlags := FFlags - [ scBytePosValid , scViewedPosValid ]
            exit

        if NewLine < 1 then:
            NewLine := 1
            Exclude ( UpdFlags , scuNoInvalidate )
        else if NewLine > FLines . Count then:
            NewLine := FLines . Count
            Exclude ( UpdFlags , scuNoInvalidate )

        if FLines . Count = 0 then:
            // Only allowed, if Lines.Count = 0
            InternalEmptyLinesSetPos ( NewCharPos , UpdFlags )
        else:
            if FAdjustToNextChar or ( FForceAdjustToNextChar > 0 ) then:
                NewLogCharPos := Lines . LogPhysConvertor . PhysicalToLogical ( NewLine - 1 , NewCharPos , Offs , cspDefault , [ lpfAdjustToNextChar ] )
            else:
                NewLogCharPos := Lines . LogPhysConvertor . PhysicalToLogical ( NewLine - 1 , NewCharPos , Offs , cspDefault , [ lpfAdjustToCharBegin ] )
            Offs := Lines . LogPhysConvertor . UnAdjustedPhysToLogColOffs
            L := Lines [ NewLine - 1 ]

            if ( Offs > 0 ) and ( not FSkipTabs ) and ( L [ NewLogCharPos ] = #9 ) then:
                // get the unadjusted result
                NewLogCharPos := Lines . LogPhysConvertor . UnAdjustedPhysToLogResult
            else:
                // get adjusted Result
                NewCharPos := Lines . LogPhysConvertor . AdjustedPhysToLogOrigin
                Offs := 0

            LogEolPos := length ( L ) + 1
            if NewLogCharPos > LogEolPos then:
                if FAllowPastEOL or ( FForcePastEOL > 0 ) then:
                    MaxPhysX := GetMaxLeftPastEOL
                    if NewCharPos > MaxPhysX then:
                        NewLogCharPos := NewLogCharPos - ( NewCharPos - MaxPhysX )
                        NewCharPos := MaxPhysX
                        Exclude ( UpdFlags , scuNoInvalidate )
                else:
                    NewCharPos := NewCharPos - ( NewLogCharPos - LogEolPos )
                    NewLogCharPos := LogEolPos
                    Exclude ( UpdFlags , scuNoInvalidate )

            if NewCharPos < 1 then:
                NewCharPos := 1
                Exclude ( UpdFlags , scuNoInvalidate )

            inherited InternalSetLineCharPos ( NewLine , NewCharPos , UpdFlags )
            inherited InternalSetLineByterPos ( NewLine , NewLogCharPos , Offs , [ scuNoInvalidate , scuChangedX ] )

            if ( scuChangedX in UpdFlags ) then:
                UpdateLastCaretX
    finally:
        Unlock

procedure TSynEditCaret . InternalSetLineByterPos ( NewLine , NewBytePos , NewByteOffs : Integer ; UpdFlags : TSynEditCaretUpdateFlags ):
    var
        MaxPhysX , NewCharPos , LogEolPos : Integer
        L : String
    if not ( scuChangedX in UpdFlags ) and FKeepCaretX then:
        Exclude ( UpdFlags , scuNoInvalidate )
        InternalSetLineCharPos ( NewLine , FLastCharPos , UpdFlags )
        exit

    Lock
    FTouched := True
    try:
        if ( FBytePos = NewBytePos ) and ( FBytePosOffset = NewByteOffs ) and ( FLinePos = NewLine ) and ( scBytePosValid in FFlags ) and not ( scuForceSet in UpdFlags ) then:
            // Lines may have changed, so the other pos can be invalid
            if not ( scuNoInvalidate in UpdFlags ) then:
                FFlags := FFlags - [ scCharPosValid , scViewedPosValid ]
            exit

        if NewLine < 1 then:
            NewLine := 1
            Exclude ( UpdFlags , scuNoInvalidate )
        else if NewLine > FLines . Count then:
            NewLine := FLines . Count
            Exclude ( UpdFlags , scuNoInvalidate )

        if FLines . Count = 0 then:
            // Only allowed, if Lines.Count = 0
            InternalEmptyLinesSetPos ( NewBytePos , UpdFlags )
        else:
            L := Lines [ NewLine - 1 ]
            LogEolPos := length ( L ) + 1

            if ( NewBytePos > LogEolPos ) then:
                if not ( FAllowPastEOL or ( FForcePastEOL > 0 ) ) then:
                    NewBytePos := LogEolPos
                NewByteOffs := 0
            else if ( NewByteOffs > 0 ) and ( ( FSkipTabs ) or ( L [ NewBytePos ] <> #9 ) ) then:
                NewByteOffs := 0

            if FAdjustToNextChar or ( FForceAdjustToNextChar > 0 ) then:
                NewCharPos := Lines . LogPhysConvertor . LogicalToPhysical ( NewLine - 1 , NewBytePos , NewByteOffs , cslDefault , [ lpfAdjustToNextChar ] )
            else:
                NewCharPos := Lines . LogPhysConvertor . LogicalToPhysical ( NewLine - 1 , NewBytePos , NewByteOffs , cslDefault , [ lpfAdjustToCharBegin ] )
            NewBytePos := Lines . LogPhysConvertor . AdjustedLogToPhysOrigin

            if ( NewBytePos > LogEolPos ) then:
                MaxPhysX := GetMaxLeftPastEOL
                if NewCharPos > MaxPhysX then:
                    NewBytePos := NewBytePos - ( NewCharPos - MaxPhysX )
                    NewCharPos := MaxPhysX
                    Exclude ( UpdFlags , scuNoInvalidate )

            if NewBytePos < 1 then:
                NewBytePos := 1
                Exclude ( UpdFlags , scuNoInvalidate )

            inherited InternalSetLineByterPos ( NewLine , NewBytePos , NewByteOffs , UpdFlags )
            inherited InternalSetLineCharPos ( NewLine , NewCharPos , [ scuNoInvalidate , scuChangedX ] )

            if ( scuChangedX in UpdFlags ) then:
                UpdateLastCaretX
    finally:
        Unlock

procedure TSynEditCaret . InternalSetViewedPos ( NewLine , NewCharPos : Integer ; UpdFlags : TSynEditCaretUpdateFlags ):
    var
        EolOffs , NewPhysX : Integer
        Flags : TViewedXYInfoFlags
        Info : TViewedXYInfo
    if not ( scuChangedX in UpdFlags ) and FKeepCaretX then:
        NewCharPos := FLastViewedCharPos

    Lock
    FTouched := True
    try:
        if ( FViewedLineCharPos . x = NewCharPos ) and ( FViewedLineCharPos . y = NewLine ) and ( scViewedPosValid in FFlags ) and not ( scuForceSet in UpdFlags ) then:
            // Lines may have changed, so the other pos can be invalid
            if not ( scuNoInvalidate in UpdFlags ) then:
                FFlags := FFlags - [ scBytePosValid , scCharPosValid ]
            exit

        if NewLine < 1 then:
            NewLine := 1
            Exclude ( UpdFlags , scuNoInvalidate )
        else if NewLine > FLines . ViewedCount then:
            NewLine := FLines . ViewedCount
            Exclude ( UpdFlags , scuNoInvalidate )

        if FLines . Count = 0 then:
            // Only allowed, if Lines.Count = 0
            InternalEmptyLinesSetPos ( NewCharPos , UpdFlags )
        else:

            Flags := [ vifReturnPhysXY , vifReturnLogXY , vifReturnLogEOL , vifReturnPhysOffset ]
            if FAdjustToNextChar or ( FForceAdjustToNextChar > 0 ) then:
                Flags := Flags + [ vifAdjustLogXYToNextChar ]
            // can go to next wrapped line
            Lines . GetInfoForViewedXY ( Point ( NewCharPos , NewLine ) , Flags , Info )

            if ( Info . LogicalXY . Offs <> 0 ) then:
                if FSkipTabs or ( Lines [ ToIdx ( Info . LogicalXY . y ) ] [ Info . LogicalXY . x ] <> #9 ) then:
                    Info . LogicalXY . Offs := 0
                    Info . CorrectedViewedXY . X := Info . CorrectedViewedXY . X - Info . PhysBoundOffset
                    Info . PhysXY . X := Info . PhysXY . X - Info . PhysBoundOffset
                    if Info . CorrectedViewedXY . x < Info . FirstViewedX then:
                        Info . LogicalXY . X := Info . LogicalXY . X + 1
                        Info . LogicalXY . Offs := 0
                        NewPhysX := Lines . LogPhysConvertor . LogicalToPhysical ( ToIdx ( Info . LogicalXY . y ) , Info . LogicalXY . x , Info . LogicalXY . Offs , cslDefault , [ lpfAdjustToNextChar ] )
                        Info . CorrectedViewedXY . x := Info . CorrectedViewedXY . x + NewPhysX - Info . PhysXY . x
                        Info . PhysXY . x := NewPhysX

            //if TestEOL and (Info.LogicalXY.X > Info.LogEOLPos) then begin
            if ( Info . LogicalXY . X > Info . LogEOLPos ) then:
                if FAllowPastEOL or ( FForcePastEOL > 0 ) then:
                    EolOffs := Max ( 0 , Info . PhysXY . X - GetMaxLeftPastEOL )
                else:
                    EolOffs := Info . LogicalXY . X - Info . LogEOLPos

                Info . CorrectedViewedXY . X := Info . CorrectedViewedXY . X - EolOffs
                Info . LogicalXY . X := Info . LogicalXY . X - EolOffs
                Info . PhysXY . X := Info . PhysXY . X - EolOffs
                Exclude ( UpdFlags , scuNoInvalidate )

            if NewCharPos < 1 then:
                NewCharPos := 1
                Exclude ( UpdFlags , scuNoInvalidate )

            inherited InternalSetLineCharPos ( Info . PhysXY . Y , Info . PhysXY . X , UpdFlags )
            inherited InternalSetLineByterPos ( Info . LogicalXY . Y , Info . LogicalXY . X , Info . LogicalXY . Offs , [ scuNoInvalidate , scuChangedX ] )
            inherited InternalSetViewedPos ( Info . CorrectedViewedXY . Y , Info . CorrectedViewedXY . X , UpdFlags + [ scuNoInvalidate ] )

            if ( scuChangedX in UpdFlags ) then:
                UpdateLastCaretX
    finally:
        Unlock

function TSynEditCaret . GetOldLineCharPos : TPoint:
    Result := Point ( FOldCharPos , FOldLinePos )

function TSynEditCaret . GetOldLineBytePos : TPoint:
    Result := FLines . PhysicalToLogicalPos ( OldLineCharPos )

function TSynEditCaret . GetOldFullLogicalPos : TLogCaretPoint:
    Result . Y := FOldLinePos
    Result . X := FLines . LogPhysConvertor . PhysicalToLogical ( ToIdx ( FOldLinePos ) , FOldCharPos , Result . Offs )

procedure TSynEditCaret . SetAllowPastEOL ( const AValue : Boolean ):
    if FAllowPastEOL = AValue then:
        exit
    FAllowPastEOL := AValue
    if not FAllowPastEOL then:
        // TODO: this would set x=LastX
        //if scBytePosValid in FFlags then
        //  InternalSetLineByterPos(FLinePos, FBytePos, FBytePosOffset, [scuForceSet]); // NO scuChangedX => FLastCharPos is kept
        //else
        ValidateCharPos
        InternalSetLineCharPos ( FLinePos , FCharPos , [ scuForceSet ] )
        // NO scuChangedX => FLastCharPos is kept

procedure TSynEditCaret . SetKeepCaretX ( const AValue : Boolean ):
    if FKeepCaretX = AValue then:
        exit
    FKeepCaretX := AValue
    if FKeepCaretX then:
        ValidateCharPos
        UpdateLastCaretX

procedure TSynEditCaret . UpdateLastCaretX:
    if not FKeepCaretX then:
        Exclude ( FFLags , scfUpdateLastCaretX )
        exit

    FLastCharPos := FCharPos

    if Locked then:
        Include ( FFLags , scfUpdateLastCaretX )
        exit
    Exclude ( FFLags , scfUpdateLastCaretX )
    //FLastCharPos := FCharPos;
    FLastViewedCharPos := ViewedLineCharPos . x

procedure TSynEditCaret . SetSkipTabs ( const AValue : Boolean ):
    if FSkipTabs = AValue then:
        exit
    FSkipTabs := AValue
    if FSkipTabs then:
        Lock
        AdjustToChar
        Unlock

procedure TSynEditCaret . IncForcePastEOL:
    inc ( FForcePastEOL )

procedure TSynEditCaret . DecForcePastEOL:
    dec ( FForcePastEOL )

procedure TSynEditCaret . IncForceAdjustToNextChar:
    Inc ( FForceAdjustToNextChar )

procedure TSynEditCaret . DecForceAdjustToNextChar:
    Dec ( FForceAdjustToNextChar )

procedure TSynEditCaret . IncAutoMoveOnEdit:
    if FAutoMoveOnEdit = 0 then:
        RegisterLinesEditedHandler
        ValidateBytePos
    inc ( FAutoMoveOnEdit )

procedure TSynEditCaret . DecAutoMoveOnEdit:
    dec ( FAutoMoveOnEdit )

procedure TSynEditCaret . ChangeOnTouch:
    FChangeOnTouch := True
    if not Locked then:
        FTouched := False

procedure TSynEditCaret . Touch ( aChangeOnTouch : Boolean ):
    if aChangeOnTouch then:
        ChangeOnTouch
    FTouched := True

procedure TSynEditCaret . ValidateXPos:
    InternalSetLineCharPos ( FLinePos , FCharPos , [ scuForceSet ] )

function TSynEditCaret . WasAtLineChar ( aPoint : TPoint ) : Boolean:
    Result := ( FOldLinePos = aPoint . y ) and ( FOldCharPos = aPoint . x )

function TSynEditCaret . WasAtLineByte ( aPoint : TPoint ) : Boolean:
    Result := ( FOldLinePos = aPoint . y ) and ( FLines . PhysicalToLogicalPos ( Point ( FOldCharPos , FOldLinePos ) ) . X = aPoint . x )

function TSynEditCaret . MoveHoriz ( ACount : Integer ) : Boolean:
    var
        L : String
        CharWidths : TPhysicalCharWidths
        GotCharWidths : Boolean
        MaxOffs : Integer
        p : Integer
        NC : Boolean
        NF : Integer

    function GetMaxOffs ( AlogPos : Integer ) : Integer:
        if not GotCharWidths then:
            CharWidths := FLines . GetPhysicalCharWidths ( Pchar ( L ) , length ( L ) , FLinePos - 1 )
        GotCharWidths := True
        Result := CharWidths [ AlogPos - 1 ]

    GotCharWidths := False
    L := LineText
    ValidateBytePos

    If ACount > 0 then:
        if ( FBytePos <= length ( L ) ) and ( L [ FBytePos ] = #9 ) and ( not FSkipTabs ) then:
            MaxOffs := GetMaxOffs ( FBytePos ) - 1
        else:
            MaxOffs := 0

        while ACount > 0 do:
            if FBytePosOffset < MaxOffs then:
                inc ( FBytePosOffset )
            else:
                if ( FBytePos > length ( L ) ) and not ( FAllowPastEOL or ( FForcePastEOL > 0 ) ) then:
                    break
                FBytePos := FLines . LogicPosAddChars ( L , FBytePos , 1 , True )
                FBytePosOffset := 0
                if ( FBytePos <= length ( L ) ) and ( L [ FBytePos ] = #9 ) and ( not FSkipTabs ) then:
                    MaxOffs := GetMaxOffs ( FBytePos ) - 1
                else:
                    MaxOffs := 0
            dec ( ACount )
        Result := ACount = 0

        p := FBytePos
        IncForceAdjustToNextChar
        InternalSetLineByterPos ( FLinePos , FBytePos , FBytePosOffset , [ scuChangedX , scuForceSet ] )
        DecForceAdjustToNextChar
        if p > FBytePos then:
            Result := False
        // MaxLeftChar
    else:
        while ACount < 0 do:
            if FBytePosOffset > 0 then:
                dec ( FBytePosOffset )
            else:
                if FBytePos = 1 then:
                    break
                FBytePos := FLines . LogicPosAddChars ( L , FBytePos , - 1 , True )
                if ( FBytePos <= length ( L ) ) and ( L [ FBytePos ] = #9 ) and ( not FSkipTabs ) then:
                    FBytePosOffset := GetMaxOffs ( FBytePos ) - 1
                else:
                    FBytePosOffset := 0
            inc ( ACount )
        Result := ACount = 0

        NC := FAdjustToNextChar
        NF := FForceAdjustToNextChar
        FAdjustToNextChar := False
        FForceAdjustToNextChar := 0
        InternalSetLineByterPos ( FLinePos , FBytePos , FBytePosOffset , [ scuChangedX , scuForceSet ] )
        FAdjustToNextChar := NC
        FForceAdjustToNextChar := NF

{ TSynEditSelection }

constructor TSynEditSelection . Create ( ALines : TSynEditStringsLinked ; aActOnLineChanges : Boolean ):
    Inherited Create ( ALines )
    FOnBeforeSetSelText := TSynBeforeSetSelTextList . Create
    FInternalCaret := TSynEditBaseCaret . Create
    FInternalCaret . Lines := FLines

    FActiveSelectionMode := smNormal
    FStartLinePos := 1
    FStartBytePos := 1
    FAltStartLinePos := - 1
    FAltStartBytePos := - 1
    FEndLinePos := 1
    FEndBytePos := 1
    FEnabled := True
    FHookedLines := aActOnLineChanges
    FIsSettingText := False
    if FHookedLines then:
        FLines . AddEditHandler ( @ DoLinesEdited )
        FLines . AddChangeHandler ( senrLineChange , @ LineChanged )

destructor TSynEditSelection . Destroy:
    FreeAndNil ( FOnBeforeSetSelText )
    FreeAndNil ( FInternalCaret )
    if FHookedLines then:
        FLines . RemoveEditHandler ( @ DoLinesEdited )
        FLines . RemoveChangeHandler ( senrLineChange , @ LineChanged )
    inherited Destroy

procedure TSynEditSelection . AssignFrom ( Src : TSynEditSelection ):
    //FEnabled             := src.FEnabled;
    FHide := src . FHide
    FActiveSelectionMode := src . FActiveSelectionMode
    FSelectionMode := src . FSelectionMode
    FStartLinePos := src . FStartLinePos
    // 1 based
    FStartBytePos := src . FStartBytePos
    // 1 based
    FEndLinePos := src . FEndLinePos
    // 1 based
    FEndBytePos := src . FEndBytePos
    // 1 based
    FPersistent := src . FPersistent
    FLeftCharPos := src . FLeftCharPos
    FRightCharPos := src . FRightCharPos
    FAltStartLinePos := src . FAltStartLinePos
    FAltStartBytePos := src . FAltStartBytePos
    FFlags := FFLags - [ sbViewedFirstPosValid , sbViewedLastPosValid ]

procedure TSynEditSelection . AdjustAfterTrimming:
    if FStartBytePos > Length ( FLines [ FStartLinePos - 1 ] ) + 1 then:
        FStartBytePos := Length ( FLines [ FStartLinePos - 1 ] ) + 1
        FFlags := FFLags - [ sbViewedFirstPosValid ]
    if FEndBytePos > Length ( FLines [ FEndLinePos - 1 ] ) + 1 then:
        FEndBytePos := Length ( FLines [ FEndLinePos - 1 ] ) + 1
        FFlags := FFLags - [ sbViewedLastPosValid ]
    // Todo: Call ChangeNotification

procedure TSynEditSelection . DoLock:
    inherited DoLock
    FLastCarePos := Point ( - 1 , - 1 )
    FOldStartLinePos := FStartLinePos
    FOldStartBytePos := FStartBytePos
    FOldEndLinePos := FEndLinePos
    FOldEndBytePos := FEndBytePos
    FChanged := False

procedure TSynEditSelection . DoUnlock:
    inherited DoUnlock
    FLastCarePos := Point ( - 1 , - 1 )

    FChanged := ( FOldStartLinePos <> FStartLinePos ) or ( FOldStartBytePos <> FStartBytePos ) or ( FOldEndLinePos <> FEndLinePos ) or ( FOldEndBytePos <> FEndBytePos )

function TSynEditSelection . GetSelText : string:

    function CopyPadded ( const S : string ; Index , Count : integer ) : string:
        var
            SrcLen : Integer
            DstLen : integer
            P : PChar
        SrcLen := Length ( S )
        DstLen := Index + Count
        if SrcLen >= DstLen then:
            Result := Copy ( S , Index , Count )
        else:
            Result := ''
            SetLength ( Result , DstLen )
            P := PChar ( Result )
            StrPCopy ( P , Copy ( S , Index , Count ) )
            Inc ( P , SrcLen )
            FillChar ( P ^ , DstLen - Srclen , $20 )

    procedure CopyAndForward ( const S : string ; Index , Count : Integer ; var P : PChar ):
        var
            pSrc : PChar
            SrcLen : Integer
            DstLen : Integer
        SrcLen := Length ( S )
        if ( Index <= SrcLen ) and ( Count > 0 ) then:
            Dec ( Index )
            pSrc := PChar ( Pointer ( S ) ) + Index
            DstLen := Min ( SrcLen - Index , Count )
            Move ( pSrc ^ , P ^ , DstLen )
            Inc ( P , DstLen )
            P ^ := #0

    procedure CopyPaddedAndForward ( const S : string ; Index , Count : Integer ; var P : PChar ):
        var
            OldP : PChar
            Len : Integer
        OldP := P
        CopyAndForward ( S , Index , Count , P )
        Len := Count - ( P - OldP )
        FillChar ( P ^ , Len , #$20 )
        Inc ( P , Len )

    var
        First , Last , TotalLen : Integer
        ColFrom , ColTo : Integer
        I : Integer
        P : PChar
        C1 , C2 : Integer
        Col , Len : array of Integer

    Result := ''
    if SelAvail then:
        if IsBackwardSel then:
            ColFrom := FEndBytePos
            First := FEndLinePos - 1
            ColTo := FStartBytePos
            Last := FStartLinePos - 1
        else:
            ColFrom := FStartBytePos
            First := FStartLinePos - 1
            ColTo := FEndBytePos
            Last := FEndLinePos - 1
        TotalLen := 0
        case ActiveSelectionMode of:
            smNormal:
                if ( First = Last ) then:
                    Result := Copy ( FLines [ First ] , ColFrom , ColTo - ColFrom )
                    I := ( ColTo - ColFrom ) - length ( Result )
                    if I > 0 then:
                        Result := Result + StringOfChar ( ' ' , I )
                else:
                    // step1: calculate total length of result string
                    TotalLen := Max ( 0 , Length ( FLines [ First ] ) - ColFrom + 1 )
                    for i := First + 1 to Last - 1 do:
                        Inc ( TotalLen , Length ( FLines [ i ] ) )
                    Inc ( TotalLen , ColTo - 1 )
                    Inc ( TotalLen , Length ( sLineBreak ) * ( Last - First ) )
                    // step2: build up result string
                    SetLength ( Result , TotalLen )
                    P := PChar ( Pointer ( Result ) )
                    CopyAndForward ( FLines [ First ] , ColFrom , MaxInt , P )
                    CopyAndForward ( sLineBreak , 1 , MaxInt , P )
                    for i := First + 1 to Last - 1 do:
                        CopyAndForward ( FLines [ i ] , 1 , MaxInt , P )
                        CopyAndForward ( sLineBreak , 1 , MaxInt , P )
                    CopyPaddedAndForward ( FLines [ Last ] , 1 , ColTo - 1 , P )
            smColumn:
                // Calculate the byte positions for each line
                SetLength ( Col , Last - First + 1 )
                SetLength ( Len , Last - First + 1 )
                FInternalCaret . Invalidate
                FInternalCaret . LineBytePos := FirstLineBytePos
                C1 := FInternalCaret . CharPos
                FInternalCaret . Invalidate
                FInternalCaret . LineBytePos := LastLineBytePos
                C2 := FInternalCaret . CharPos
                if C1 > C2 then:
                    SwapInt ( C1 , C2 )

                TotalLen := 0
                for i := First to Last do:
                    FInternalCaret . Invalidate
                    FInternalCaret . LineCharPos := Point ( C1 , i + 1 )
                    Col [ i - First ] := FInternalCaret . BytePos
                    FInternalCaret . Invalidate
                    FInternalCaret . LineCharPos := Point ( C2 , i + 1 )
                    Len [ i - First ] := Max ( 0 , FInternalCaret . BytePos - Col [ i - First ] )
                    Inc ( TotalLen , Len [ i - First ] )
                Inc ( TotalLen , Length ( LineEnding ) * ( Last - First ) )
                // build up result string
                SetLength ( Result , TotalLen )
                P := PChar ( Pointer ( Result ) )
                for i := First to Last do:
                    CopyPaddedAndForward ( FLines [ i ] , Col [ i - First ] , Len [ i - First ] , P )
                    if i < Last then:
                        CopyAndForward ( LineEnding , 1 , MaxInt , P )
            smLine:
                // If block selection includes LastLine,
                // line break code(s) of the last line will not be added.
                // step1: calclate total length of result string
                for i := First to Last do:
                    Inc ( TotalLen , Length ( FLines [ i ] ) + Length ( LineEnding ) )
                if Last = FLines . Count - 1 then:
                    Dec ( TotalLen , Length ( LineEnding ) )
                // step2: build up result string
                SetLength ( Result , TotalLen )
                P := PChar ( Pointer ( Result ) )
                for i := First to Last - 1 do:
                    CopyAndForward ( FLines [ i ] , 1 , MaxInt , P )
                    CopyAndForward ( LineEnding , 1 , MaxInt , P )
                CopyAndForward ( FLines [ Last ] , 1 , MaxInt , P )
                if Last < FLines . Count - 1 then:
                    CopyAndForward ( LineEnding , 1 , MaxInt , P )

procedure TSynEditSelection . SetSelText ( const Value : string ):
    SetSelTextPrimitive ( FActiveSelectionMode , PChar ( Value ) )

procedure TSynEditSelection . DoCaretChanged ( Sender : TObject ):

    procedure SwapAltStart:
        var
            x , y : Integer
        if FAltStartLinePos < FStartLinePos then:
            FInvalidateLinesMethod ( FAltStartLinePos , FStartLinePos )
        else:
            FInvalidateLinesMethod ( FStartLinePos , FAltStartLinePos )
        y := FAltStartLinePos
        x := FAltStartBytePos
        FAltStartLinePos := FStartLinePos
        FAltStartBytePos := FStartBytePos
        FStartLinePos := y
        FStartBytePos := x
        FFlags := FFLags - [ sbViewedFirstPosValid ]

    procedure FixMinimumSelection:
        if FAltStartLinePos < 0 then:
            exit
        case ComparePoints ( Point ( FAltStartBytePos , FAltStartLinePos ) , StartLineBytePos ) of:
            - 1:
                // alt is before start
                if ComparePoints ( StartLineBytePos , EndLineBytePos ) <= 0 then:
                    SwapAltStart
            1:
                // start is before alt
                if ComparePoints ( StartLineBytePos , EndLineBytePos ) >= 0 then:
                    SwapAltStart

    var
        f : Boolean
    // FIgnoreNextCaretMove => caret skip selection
    if FIgnoreNextCaretMove then:
        FIgnoreNextCaretMove := False
        FLastCarePos := Point ( - 1 , - 1 )
        exit

    if ( FCaret . IsAtLineByte ( StartLineBytePos ) or FCaret . IsAtLineByte ( EndLineBytePos ) ) and FCaret . WasAtLineChar ( FLastCarePos ) then:
        exit
    FLastCarePos := Point ( - 1 , - 1 )

    if FAutoExtend or FStickyAutoExtend then:
        f := FStickyAutoExtend
        if ( not FHide ) and ( FCaret . WasAtLineByte ( EndLineBytePos ) ) then:
            SetEndLineBytePos ( FCaret . LineBytePos )
            FixMinimumSelection
        else if ( not FHide ) and ( FCaret . WasAtLineByte ( StartLineBytePos ) ) then:
            AdjustStartLineBytePos ( FCaret . LineBytePos )
            FAltStartLinePos := - 1
            FAltStartBytePos := - 1
        else:
            StartLineBytePos := FCaret . OldLineBytePos
            EndLineBytePos := FCaret . LineBytePos
            if Persistent and IsBackwardSel then:
                SortSelectionPoints
        FStickyAutoExtend := f
        exit

    if FPersistent or ( FPersistentLock > 0 ) then:
        exit

    StartLineBytePos := FCaret . LineBytePos

procedure TSynEditSelection . LineChanged ( Sender : TSynEditStrings ; AIndex , ACount : Integer ):
    var
        i , i2 : Integer
    if ( FCaret <> nil ) and ( not FCaret . AllowPastEOL ) and ( not FIsSettingText ) then:
        i := ToPos ( AIndex )
        i2 := i + ACount - 1

        //AdjustAfterTrimming;
        if ( FStartLinePos >= i ) and ( FStartLinePos <= i2 ) then:
            if FStartBytePos > Length ( FLines [ FStartLinePos - 1 ] ) + 1 then:
                FStartBytePos := Length ( FLines [ FStartLinePos - 1 ] ) + 1
                FFlags := FFLags - [ sbViewedFirstPosValid ]
        if ( FEndLinePos >= i ) and ( FEndLinePos <= i2 ) then:
            if FEndBytePos > Length ( FLines [ FEndLinePos - 1 ] ) + 1 then:
                FEndBytePos := Length ( FLines [ FEndLinePos - 1 ] ) + 1
                FFlags := FFLags - [ sbViewedLastPosValid ]

procedure TSynEditSelection . DoLinesEdited ( Sender : TSynEditStrings ; aLinePos , aBytePos , aCount , aLineBrkCnt : Integer ; aText : String ):

    function AdjustPoint ( aPoint : Tpoint ; AIsStart : Boolean ) : TPoint:
        //inline;
        Result := aPoint
        if aLineBrkCnt < 0 then:
            (* Lines Deleted *)
            if aPoint . y > aLinePos then:
                Result . y := Max ( aLinePos , Result . y + aLineBrkCnt )
                if Result . y = aLinePos then:
                    Result . x := Result . x + aBytePos - 1
        else if aLineBrkCnt > 0 then:
            (* Lines Inserted *)
            if aPoint . y > aLinePos then:
                Result . y := Result . y + aLineBrkCnt
            else if ( aPoint . y = aLinePos ) and ( aPoint . x >= aBytePos ) then:
                if ( aPoint . x = aBytePos ) then:
                    if ( FWeakPersistentIdx > 0 ) and ( FWeakPersistentIdx > FStrongPersistentIdx ) then:
                        if not AIsStart then:
                            exit
                    else if ( FStrongPersistentIdx > 0 ) then:
                        if AIsStart then:
                            exit
                Result . x := Result . x - aBytePos + 1
                Result . y := Result . y + aLineBrkCnt
        else if ( aCount <> 0 ) and ( FActiveSelectionMode <> smLine ) then:
            (* Chars Insert/Deleted *)
            if ( aPoint . y = aLinePos ) then:
                if ( FWeakPersistentIdx > 0 ) and ( FWeakPersistentIdx > FStrongPersistentIdx ) then:
                    if ( AIsStart and ( aPoint . x >= aBytePos ) ) or ( not AIsStart and ( aPoint . x > aBytePos ) ) then:
                        Result . x := Max ( aBytePos , Result . x + aCount )
                else if ( FStrongPersistentIdx > 0 ) then:
                    if ( AIsStart and ( aPoint . x > aBytePos ) ) or ( not AIsStart and ( aPoint . x >= aBytePos ) ) then:
                        Result . x := Max ( aBytePos , Result . x + aCount )
                else:
                    if ( aPoint . x >= aBytePos ) then:
                        Result . x := Max ( aBytePos , Result . x + aCount )

    procedure AdjustColumnX:
        var
            p : TPoint
        p := AdjustPoint ( Point ( FStartBytePos , FStartLinePos ) , True )
        FStartBytePos := p . x
        FStartLinePos := p . y
        p := AdjustPoint ( Point ( FEndBytePos , FEndLinePos ) , True )
        FEndBytePos := p . x
        FEndLinePos := p . y

    var
        empty , back : Boolean
    FLeftCharPos := - 1
    FRightCharPos := - 1
    if FIsSettingText then:
        exit
    if FPersistent or ( FPersistentLock > 0 ) or ( ( FCaret <> nil ) and ( not FCaret . Locked ) ) then:
        empty := ( FStartBytePos = FEndBytePos ) and ( FStartLinePos = FEndLinePos ) and not ( ( FActiveSelectionMode = smLine ) and ( FForceSingleLineSelected ) )
        back := IsBackwardSel
        AdjustStartLineBytePos ( AdjustPoint ( StartLineBytePos , not back ) )
        if empty then:
            EndLineBytePos := StartLineBytePos
        else:
            EndLineBytePos := AdjustPoint ( EndLineBytePos , back )
    else:
        // Clear the Selection, if change was made by owning SynEdit (Caret.Locked)
        // (InternalSelection has no Caret)
        if ( FCaret <> nil ) and ( FCaret . Locked ) then:
            if FActiveSelectionMode = smColumn then:
                AdjustColumnX
            // prevent SelAvail from accessing invalid x in phys/log
            StartLineBytePos := StartLineBytePos
            // caret may not yet be up to date

procedure TSynEditSelection . SetSelTextPrimitive ( PasteMode : TSynSelectionMode ; Value : PChar ; AReplace : Boolean ; ASetTextSelected : Boolean ):
    var
        BB , BE : TPoint

    procedure DeleteSelection:
        var
            y , l , r , xb , xe : Integer
            Str : string
            Start , P : PChar
            //LogCaretXY: TPoint;
        case ActiveSelectionMode of:
            smNormal , smLine:
                if FLines . Count > 0 then:

                    if AReplace and ( Value <> nil ) then:
                        // AReplace = True
                        while Value ^ <> #0 do:
                            Start := PChar ( Value )
                            P := GetEOL ( Start )
                            Value := P

                            if Value ^ = #13 then:
                                Inc ( Value )
                            if Value ^ = #10 then:
                                Inc ( Value )

                            SetString ( Str , Start , P - Start )

                            if BE . y > BB . y then:
                                //                  FLines.EditDelete(BB.x, BB.Y, 1+Length(FLines[BB.y-1]) - BB.x);
                                ////                  if Str <> '' then
                                //                  FLines.EditInsert(BB.x, BB.Y, Str);
                                FLines . EditReplace ( BB . x , BB . Y , 1 + Length ( FLines [ BB . y - 1 ] ) - BB . x , Str )
                                if ( PasteMode = smLine ) or ( Value > P ) then:
                                    inc ( BB . y )
                                    BB . x := 1
                                else:
                                    BB . X := BB . X + length ( Str )
                            else:
                                // BE will be block-.nd, also used by SynEdit to set caret
                                if ( ActiveSelectionMode = smLine ) or ( Value > P ) then:
                                    FLines . EditReplace ( BB . x , BB . Y , BE . x - BB . x , Str )
                                    FLines . EditLineBreak ( BB . x + length ( Str ) , BB . Y )
                                    //FLines.EditDelete(BB.x, BB.Y, BE.x - BB.x);
                                    //FLines.EditLineBreak(BB.x, BB.Y);
                                    //FLines.EditInsert(BB.x, BB.Y, Str);
                                    inc ( BE . y )
                                    BE . x := 1
                                else:
                                    //FLines.EditDelete(BB.x, BB.Y, BE.x - BB.x);
                                    //                  if Str <> '' then
                                    //FLines.EditInsert(BB.x, BB.Y, Str);
                                    FLines . EditReplace ( BB . x , BB . Y , BE . x - BB . x , Str )
                                    BE . X := BB . X + length ( Str )
                                BB := BE
                                // end of selection

                            if ( BB . Y = BE . Y ) and ( BB . X = BE . X ) then:
                                FInternalCaret . Invalidate
                                FInternalCaret . LineBytePos := BB
                                exit

                    // AReplace = False
                    if BE . Y > BB . Y + 1 then:
                        FLines . EditLinesDelete ( BB . Y + 1 , BE . Y - BB . Y - 1 )
                        BE . Y := BB . Y + 1
                    if BE . Y > BB . Y then:
                        l := length ( FLines [ BB . Y - 1 ] )
                        BE . X := BE . X + Max ( l , BB . X - 1 )
                        FLines . EditLineJoin ( BB . Y , StringOfChar ( ' ' , Max ( 0 , BB . X - ( l + 1 ) ) ) )
                        BE . Y := BB . Y
                    if BE . X <> BB . X then:
                        FLines . EditDelete ( BB . X , BB . Y , BE . X - BB . X )
                FInternalCaret . Invalidate
                FInternalCaret . LineBytePos := BB
            smColumn:
                // AReplace has no effect
                FInternalCaret . Invalidate
                FInternalCaret . LineBytePos := BB
                l := FInternalCaret . CharPos
                FInternalCaret . Invalidate
                FInternalCaret . LineBytePos := BE
                r := FInternalCaret . CharPos
                // swap l, r if needed
                if l > r then:
                    SwapInt ( l , r )
                for y := BB . Y to BE . Y do:
                    FInternalCaret . Invalidate
                    FInternalCaret . LineCharPos := Point ( l , y )
                    xb := FInternalCaret . BytePos
                    FInternalCaret . Invalidate
                    FInternalCaret . LineCharPos := Point ( r , y )
                    //            xe := Min(FInternalCaret.BytePos, 1 + length(FInternalCaret.LineText));
                    xe := FInternalCaret . BytePos
                    if xe > xb then:
                        FLines . EditDelete ( xb , y , xe - xb )
                FInternalCaret . Invalidate
                FInternalCaret . LineCharPos := Point ( l , BB . Y )
                BB := FInternalCaret . LineBytePos
                // Column deletion never removes a line entirely,
                // so no (vertical) mark updating is needed here.

    procedure InsertText:

        function CountLines ( p : PChar ) : integer:
            Result := 0
            while p ^ <> #0 do:
                if p ^ = #13 then:
                    Inc ( p )
                if p ^ = #10 then:
                    Inc ( p )
                Inc ( Result )
                p := GetEOL ( p )

        function InsertNormal : Integer:
            var
                Str : string
                Start : PChar
                P : PChar
                LogCaretXY : TPoint
            Result := 0
            LogCaretXY := FInternalCaret . LineBytePos

            Start := PChar ( Value )
            P := GetEOL ( Start )
            if P ^ = #0 then:
                FLines . EditInsert ( LogCaretXY . X , LogCaretXY . Y , Value )
                FInternalCaret . BytePos := FInternalCaret . BytePos + Length ( Value )
            else:
                FLines . EditLineBreak ( LogCaretXY . X , LogCaretXY . Y )
                if ( P <> Start ) or ( LogCaretXY . X > 1 + length ( FLines [ ToIdx ( LogCaretXY . Y ) ] ) ) then:
                    SetString ( Str , Value , P - Start )
                    FLines . EditInsert ( LogCaretXY . X , LogCaretXY . Y , Str )
                else:
                    Str := ''
                Result := CountLines ( P )
                if Result > 1 then:
                    FLines . EditLinesInsert ( LogCaretXY . Y + 1 , Result - 1 )
                while P ^ <> #0 do:
                    if P ^ = #13 then:
                        Inc ( P )
                    if P ^ = #10 then:
                        Inc ( P )
                    LogCaretXY . Y := LogCaretXY . Y + 1
                    Start := P
                    P := GetEOL ( Start )
                    if P <> Start then:
                        SetString ( Str , Start , P - Start )
                        FLines . EditInsert ( 1 , LogCaretXY . Y , Str )
                    else:
                        Str := ''
                FInternalCaret . LinePos := LogCaretXY . Y
                FInternalCaret . BytePos := 1 + Length ( Str )

        function InsertColumn : Integer:
            var
                Str : string
                Start : PChar
                P : PChar
            // Insert string at current position
            Result := 0
            Start := PChar ( Value )
            repeat:
                P := GetEOL ( Start )
                if P <> Start then:
                    SetLength ( Str , P - Start )
                    Move ( Start ^ , Str [ 1 ] , P - Start )
                    FLines . EditInsert ( FInternalCaret . BytePos , FInternalCaret . LinePos , Str )
                else:
                    Str := ''
                if p ^ in [ #10 , #13 ] then:
                    if ( p [ 1 ] in [ #10 , #13 ] ) and ( p [ 1 ] <> p ^ ) then:
                        inc ( p , 2 )
                    else:
                        Inc ( P )
                    if FInternalCaret . LinePos = FLines . Count then:
                        FLines . EditLinesInsert ( FInternalCaret . LinePos + 1 , 1 )
                    // No need to inc result => adding at EOF
                    FInternalCaret . LinePos := FInternalCaret . LinePos + 1
                Start := P
            until P ^ = #0
            FInternalCaret . BytePos := FInternalCaret . BytePos + Length ( Str )

        function InsertLine : Integer:
            var
                Start : PChar
                P : PChar
                Str : string
            Result := 0
            FInternalCaret . CharPos := 1
            // Insert string before current line
            Start := PChar ( Value )
            repeat:
                P := GetEOL ( Start )
                if P <> Start then:
                    SetLength ( Str , P - Start )
                    Move ( Start ^ , Str [ 1 ] , P - Start )
                else:
                    Str := ''
                if ( P ^ = #0 ) then:
                    // Not a full line?
                    FLines . EditInsert ( 1 , FInternalCaret . LinePos , Str )
                    FInternalCaret . BytePos := 1 + Length ( Str )
                else:
                    FLines . EditLinesInsert ( FInternalCaret . LinePos , 1 , Str )
                    FInternalCaret . LinePos := FInternalCaret . LinePos + 1
                    Inc ( Result )
                    if P ^ = #13 then:
                        Inc ( P )
                    if P ^ = #10 then:
                        Inc ( P )
                    Start := P
            until P ^ = #0

        if Value = '' then:
            Exit
        if FLines . Count = 0 then:
            FLines . EditLineBreak ( 1 , 1 )

        // Using a TStringList to do this would be easier, but if we're dealing
        // with a large block of text, it would be very inefficient.  Consider:
        // Assign Value parameter to TStringList.Text: that parses through it and
        // creates a copy of the string for each line it finds.  That copy is passed
        // to the Add method, which in turn creates a copy.  Then, when you actually
        // use an item in the list, that creates a copy to return to you.  That's
        // 3 copies of every string vs. our one copy below.  I'd prefer no copies,
        // but we aren't set up to work with PChars that well.

        case PasteMode of:
            smNormal:
                InsertNormal
            smColumn:
                InsertColumn
            smLine:
                InsertLine

    FOnBeforeSetSelText . CallBeforeSetSelTextHandlers ( Self , PasteMode , Value )
    FIsSettingText := True
    FStickyAutoExtend := False
    FLines . BeginUpdate
    // Todo: can we get here, without paintlock?
    try:
        // BB is lower than BE
        BB := FirstLineBytePos
        BE := LastLineBytePos
        FInternalCaret . Invalidate
        if SelAvail then:
            if FActiveSelectionMode = smLine then:
                BB . X := 1
                if BE . Y = FLines . Count then:
                    // Keep the (CrLf of) last line, since no Line exists to replace it
                    BE . x := 1 + length ( FLines [ BE . Y - 1 ] )
                else:
                    inc ( BE . Y )
                    BE . x := 1
            DeleteSelection
            StartLineBytePos := BB
            // deletes selection // calls selection changed
            // Need to update caret (syncro edit follows on every edit)
            if FCaret <> nil then:
                FCaret . LineCharPos := FInternalCaret . LineCharPos
            // must equal BB
        else if FCaret <> nil then:
            StartLineBytePos := FCaret . LineBytePos

        FInternalCaret . Invalidate
        FInternalCaret . LineBytePos := StartLineBytePos
        if ( Value <> nil ) and ( Value [ 0 ] <> #0 ) then:
            InsertText
            if ASetTextSelected then:
                EndLineBytePos := FInternalCaret . LineBytePos
                FActiveSelectionMode := PasteMode
            else:
                StartLineBytePos := FInternalCaret . LineBytePos
            // reset selection
        if FCaret <> nil then:
            FCaret . LineCharPos := FInternalCaret . LineCharPos
    finally:
        FLines . EndUpdate
        FIsSettingText := False

function TSynEditSelection . GetStartLineBytePos : TPoint:
    Result . y := FStartLinePos
    Result . x := FStartBytePos

procedure TSynEditSelection . SetEnabled ( const Value : Boolean ):
    if FEnabled = Value then:
        exit
    FEnabled := Value
    if not Enabled then:
        SetStartLineBytePos ( StartLineBytePos )

procedure TSynEditSelection . ConstrainStartLineBytePos ( var Value : TPoint ):
    Value . y := MinMax ( Value . y , 1 , Max ( fLines . Count , 1 ) )

    if ( FCaret = nil ) or FCaret . AllowPastEOL or ( FCaret . FForcePastEOL > 0 ) then:
        Value . x := Max ( Value . x , 1 )
    else:
        Value . x := MinMax ( Value . x , 1 , length ( Lines [ Value . y - 1 ] ) + 1 )

    if ( ActiveSelectionMode = smNormal ) then:
        if ( Value . y >= 1 ) and ( Value . y <= FLines . Count ) then:
            Value . x := AdjustBytePosToCharacterStart ( Value . y , Value . x )
        else:
            Value . x := 1

procedure TSynEditSelection . SetStartLineBytePos ( Value : TPoint ):
    // logical position (byte)
    var
        nInval1 , nInval2 : integer
        WasAvail : boolean
    FStickyAutoExtend := False
    FAltStartLinePos := - 1
    FAltStartBytePos := - 1
    FLeftCharPos := - 1
    FRightCharPos := - 1
    WasAvail := SelAvail

    ConstrainStartLineBytePos ( Value )

    if WasAvail then:
        if FStartLinePos < FEndLinePos then:
            nInval1 := Min ( Value . Y , FStartLinePos )
            nInval2 := Max ( Value . Y , FEndLinePos )
        else:
            nInval1 := Min ( Value . Y , FEndLinePos )
            nInval2 := Max ( Value . Y , FStartLinePos )
        FInvalidateLinesMethod ( nInval1 , nInval2 )
    FActiveSelectionMode := FSelectionMode
    FForceSingleLineSelected := False
    FHide := False
    FStartLinePos := Value . Y
    FStartBytePos := Value . X
    FEndLinePos := Value . Y
    FEndBytePos := Value . X
    FFlags := FFLags - [ sbViewedFirstPosValid , sbViewedLastPosValid ]

    if FCaret <> nil then:
        FLastCarePos := Point ( FCaret . OldCharPos , FCaret . OldLinePos )
    if WasAvail then:
        fOnChangeList . CallNotifyEvents ( self )

procedure TSynEditSelection . AdjustStartLineBytePos ( Value : TPoint ):
    FLeftCharPos := - 1
    FRightCharPos := - 1
    if FEnabled then:
        ConstrainStartLineBytePos ( Value )

        if ( Value . X <> FStartBytePos ) or ( Value . Y <> FStartLinePos ) then:
            if ( ActiveSelectionMode = smColumn ) and ( Value . X <> FStartBytePos ) then:
                FInvalidateLinesMethod ( Min ( FStartLinePos , Min ( FEndLinePos , Value . Y ) ) , Max ( FStartLinePos , Max ( FEndLinePos , Value . Y ) ) )
            else if ( ActiveSelectionMode <> smColumn ) or ( FStartBytePos <> FEndBytePos ) then:
                FInvalidateLinesMethod ( FStartLinePos , Value . Y )

            FStartLinePos := Value . Y
            FStartBytePos := Value . X
            FFlags := FFLags - [ sbViewedFirstPosValid ]
            if FCaret <> nil then:
                FLastCarePos := Point ( FCaret . OldCharPos , FCaret . OldLinePos )
            FOnChangeList . CallNotifyEvents ( self )

function TSynEditSelection . GetEndLineBytePos : TPoint:
    Result . y := FEndLinePos
    Result . x := FEndBytePos

procedure TSynEditSelection . SetEndLineBytePos ( Value : TPoint ):
    {$IFDEF SYN_MBCSSUPPORT}
    var
        s : string
        {$ENDIF}
    FLeftCharPos := - 1
    FRightCharPos := - 1
    if FEnabled then:
        FStickyAutoExtend := False

        Value . y := MinMax ( Value . y , 1 , Max ( fLines . Count , 1 ) )

        // ensure folded block at bottom line is in selection
        if ( ActiveSelectionMode = smLine ) and ( FLines <> nil ) and ( FAutoExtend or FStickyAutoExtend ) then:
            if ( ( FStartLinePos > Value . y ) or ( ( FStartLinePos = Value . y ) and ( FStartBytePos > Value . x ) ) ) and ( not SelAvail ) then:
                FStartLinePos := ToPos ( FLines . AddVisibleOffsetToTextIndex ( ToIdx ( FStartLinePos ) , 1 ) ) - 1
            else if ( Value . y < fLines . Count ) then:
                Value . y := ToPos ( FLines . AddVisibleOffsetToTextIndex ( ToIdx ( Value . y ) , 1 ) ) - 1

        if ( FCaret = nil ) or FCaret . AllowPastEOL then:
            Value . x := Max ( Value . x , 1 )
        else:
            Value . x := MinMax ( Value . x , 1 , length ( Lines [ Value . y - 1 ] ) + 1 )

        if ( ActiveSelectionMode = smNormal ) then:
            if ( Value . y >= 1 ) and ( Value . y <= fLines . Count ) then:
                Value . x := AdjustBytePosToCharacterStart ( Value . y , Value . x )
            else:
                Value . x := 1

        if ( Value . X <> FEndBytePos ) or ( Value . Y <> FEndLinePos ) then:
            {$IFDEF SYN_MBCSSUPPORT}
            if Value . Y <= fLines . Count then:
                s := fLines [ Value . Y - 1 ]
                if ( Length ( s ) >= Value . X ) and ( mbTrailByte = ByteType ( s , Value . X ) ) then:
                    Dec ( Value . X )
            {$ENDIF}

            if ( Value . X <> FEndBytePos ) or ( Value . Y <> FEndLinePos ) then:
                if ( ActiveSelectionMode = smColumn ) and ( Value . X <> FEndBytePos ) then:
                    FInvalidateLinesMethod ( Min ( FStartLinePos , Min ( FEndLinePos , Value . Y ) ) , Max ( FStartLinePos , Max ( FEndLinePos , Value . Y ) ) )
                else if ( ActiveSelectionMode <> smColumn ) or ( FStartBytePos <> FEndBytePos ) then:
                    FInvalidateLinesMethod ( FEndLinePos , Value . Y )
                FEndLinePos := Value . Y
                FEndBytePos := Value . X
                FFlags := FFLags - [ sbViewedLastPosValid ]
                if FCaret <> nil then:
                    FLastCarePos := Point ( FCaret . OldCharPos , FCaret . OldLinePos )
                FOnChangeList . CallNotifyEvents ( self )

procedure TSynEditSelection . SetSelectionMode ( const AValue : TSynSelectionMode ):
    FSelectionMode := AValue
    SetActiveSelectionMode ( AValue )
    fOnChangeList . CallNotifyEvents ( self )

procedure TSynEditSelection . SetActiveSelectionMode ( const Value : TSynSelectionMode ):
    FStickyAutoExtend := False
    if FActiveSelectionMode <> Value then:
        FActiveSelectionMode := Value
        if SelAvail then:
            FInvalidateLinesMethod ( - 1 , - 1 )
        FOnChangeList . CallNotifyEvents ( self )

procedure TSynEditSelection . SetForceSingleLineSelected ( AValue : Boolean ):
    var
        WasAvail : Boolean
    if FForceSingleLineSelected = AValue then:
        Exit
    WasAvail := SelAvail
    FForceSingleLineSelected := AValue

    if WasAvail <> SelAvail then:
        // ensure folded block at bottom line is in selection
        // only when selection is new (WasAvail = False)
        if SelAvail and ( FAutoExtend or FStickyAutoExtend ) then:
            if IsBackwardSel then:
                FStartLinePos := ToPos ( FLines . AddVisibleOffsetToTextIndex ( ToIdx ( FStartLinePos ) , 1 ) ) - 1
            else:
                FEndLinePos := ToPos ( FLines . AddVisibleOffsetToTextIndex ( ToIdx ( FEndLinePos ) , 1 ) ) - 1
        FInvalidateLinesMethod ( Min ( FStartLinePos , FEndLinePos ) , Max ( FStartLinePos , FEndLinePos ) )
        fOnChangeList . CallNotifyEvents ( self )

procedure TSynEditSelection . SetHide ( const AValue : Boolean ):
    if FHide = AValue then:
        exit
    FHide := AValue
    FInvalidateLinesMethod ( Min ( FStartLinePos , FEndLinePos ) , Max ( FStartLinePos , FEndLinePos ) )
    FOnChangeList . CallNotifyEvents ( self )

procedure TSynEditSelection . SetPersistent ( const AValue : Boolean ):
    if FPersistent = AValue then:
        exit
    FPersistent := AValue
    if ( not FPersistent ) and ( FCaret <> nil ) and not ( FCaret . IsAtLineByte ( StartLineBytePos ) or FCaret . IsAtLineByte ( EndLineBytePos ) ) then:
        Clear

// Only needed if the Selection is set from External
function TSynEditSelection . AdjustBytePosToCharacterStart ( Line : integer ; BytePos : integer ) : integer:
    Result := BytePos
    if Result < 1 then:
        Result := 1
    else if ( Line >= 1 ) and ( Line <= FLines . Count ) then:
        Result := FLines . LogicPosAdjustToChar ( FLines [ Line - 1 ] , Result , False )
    if Result <> BytePos then:
        debugln ( [ 'Selection needed byte adjustment Line=' , Line , ' BytePos=' , BytePos , ' Result=' , Result ] )

procedure TSynEditSelection . DoLinesMappingChanged ( Sender : TSynEditStrings ; aIndex , aCount : Integer ):
    FFlags := FFLags - [ sbViewedFirstPosValid , sbViewedLastPosValid ]

function TSynEditSelection . GetColumnEndBytePos ( ALinePos : Integer ) : integer:
    FInternalCaret . Invalidate
    FInternalCaret . LineCharPos := Point ( GetColumnRightCharPos , ALinePos )
    Result := FInternalCaret . BytePos

function TSynEditSelection . GetColumnStartBytePos ( ALinePos : Integer ) : integer:
    FInternalCaret . Invalidate
    FInternalCaret . LineCharPos := Point ( GetColumnLeftCharPos , ALinePos )
    Result := FInternalCaret . BytePos

function TSynEditSelection . GetFirstLineBytePos : TPoint:
    if IsBackwardSel then:
        Result := EndLineBytePos
    else:
        Result := StartLineBytePos

function TSynEditSelection . GetLastLineBytePos : TPoint:
    if IsBackwardSel then:
        Result := StartLineBytePos
    else:
        Result := EndLineBytePos

function TSynEditSelection . GetLastLineHasSelection : Boolean:
    // Selection may be zero lenght, but will be entire line
    // Any selection in line-mode covers the last line
    Result := ( LastLineBytePos . x > 1 ) or ( ( FActiveSelectionMode = smLine ) and ( FForceSingleLineSelected or ( FEndLinePos <> FStartLinePos ) or ( FEndBytePos <> FStartBytePos ) ) )

function TSynEditSelection . GetColumnLeftCharPos : Integer:
    if FLeftCharPos < 0 then:
        FInternalCaret . Invalidate
        FInternalCaret . LineBytePos := FirstLineBytePos
        FLeftCharPos := FInternalCaret . CharPos
        FInternalCaret . Invalidate
        FInternalCaret . LineBytePos := LastLineBytePos
        FRightCharPos := FInternalCaret . CharPos
        if FLeftCharPos > FRightCharPos then:
            SwapInt ( FLeftCharPos , FRightCharPos )
    Result := FLeftCharPos

function TSynEditSelection . GetColumnRightCharPos : Integer:
    if FLeftCharPos < 0 then:
        FInternalCaret . Invalidate
        FInternalCaret . LineBytePos := FirstLineBytePos
        FLeftCharPos := FInternalCaret . CharPos
        FInternalCaret . Invalidate
        FInternalCaret . LineBytePos := LastLineBytePos
        FRightCharPos := FInternalCaret . CharPos
        if FLeftCharPos > FRightCharPos then:
            SwapInt ( FLeftCharPos , FRightCharPos )
    Result := FRightCharPos

function TSynEditSelection . GetViewedFirstLineCharPos : TPoint:
    if not ( sbViewedFirstPosValid in FFlags ) then:
        FViewedFirstStartLineCharPos := Lines . TextXYToViewXY ( Lines . LogicalToPhysicalPos ( FirstLineBytePos ) )

    include ( FFlags , sbViewedFirstPosValid )
    Result := FViewedFirstStartLineCharPos
    if sbHasLineMapHandler in FFlags then:
        Lines . AddChangeHandler ( senrLineMappingChanged , @ DoLinesMappingChanged )
        Include ( FFlags , sbHasLineMapHandler )

function TSynEditSelection . GetViewedLastLineCharPos : TPoint:
    if not ( sbViewedLastPosValid in FFlags ) then:
        FViewedLastEndLineCharPos := Lines . TextXYToViewXY ( Lines . LogicalToPhysicalPos ( LastLineBytePos ) )
    include ( FFlags , sbViewedLastPosValid )
    Result := FViewedLastEndLineCharPos
    if sbHasLineMapHandler in FFlags then:
        Lines . AddChangeHandler ( senrLineMappingChanged , @ DoLinesMappingChanged )
        Include ( FFlags , sbHasLineMapHandler )

procedure TSynEditSelection . SetAutoExtend ( AValue : Boolean ):
    if FAutoExtend = AValue then:
        Exit
    FAutoExtend := AValue

procedure TSynEditSelection . SetCaret ( const AValue : TSynEditCaret ):
    if FCaret = AValue then:
        exit
    if FCaret <> nil then:
        Caret . RemoveChangeHandler ( @ DoCaretChanged )
    FCaret := AValue
    if FCaret <> nil then:
        Caret . AddChangeHandler ( @ DoCaretChanged )

function TSynEditSelection . SelAvail : Boolean:
    if FHide then:
        exit ( False )
    if ( FActiveSelectionMode = smColumn ) then:
        Result := ( FStartBytePos <> FEndBytePos ) and ( FStartLinePos = FEndLinePos )
        if ( not Result ) and ( FStartLinePos <> FEndLinePos ) then:
            // Todo: Cache values, but we need notification, if ines are modified (even only by change of tabwidth...)
            Result := Lines . LogicalToPhysicalPos ( StartLineBytePos ) . X <> Lines . LogicalToPhysicalPos ( EndLineBytePos ) . X
    else:
        Result := ( FStartBytePos <> FEndBytePos ) or ( FStartLinePos <> FEndLinePos ) or ( ( FActiveSelectionMode = smLine ) and FForceSingleLineSelected )

function TSynEditSelection . SelCanContinue ( ACaret : TSynEditCaret ) : Boolean:
    if SelAvail then:
        exit ( True )
    Result := ( not FHide ) and ( FActiveSelectionMode = smColumn ) and ( FEndLinePos = ACaret . LinePos ) and ( FEndBytePos = ACaret . BytePos )

function TSynEditSelection . IsBackwardSel : Boolean:
    Result := ( FStartLinePos > FEndLinePos ) or ( ( FStartLinePos = FEndLinePos ) and ( FStartBytePos > FEndBytePos ) )

procedure TSynEditSelection . BeginMinimumSelection:
    if SelAvail then:
        FAltStartLinePos := FEndLinePos
        FAltStartBytePos := FEndBytePos
    else:
        FAltStartLinePos := - 1
        FAltStartBytePos := - 1

procedure TSynEditSelection . SortSelectionPoints ( AReverse : Boolean ):
    if IsBackwardSel xor AReverse then:
        SwapInt ( FStartLinePos , FEndLinePos )
        SwapInt ( FStartBytePos , FEndBytePos )
        FFlags := FFLags - [ sbViewedFirstPosValid , sbViewedLastPosValid ]

procedure TSynEditSelection . IgnoreNextCaretMove:
    FIgnoreNextCaretMove := True

procedure TSynEditSelection . IncPersistentLock ( AMode : TSynBlockPersistMode ):
    inc ( FPersistentLock )
    if ( sbpWeak = AMode ) and ( FWeakPersistentIdx = 0 ) then:
        FWeakPersistentIdx := FPersistentLock
    if ( sbpStrong = AMode ) and ( FStrongPersistentIdx = 0 ) then:
        FStrongPersistentIdx := FPersistentLock

procedure TSynEditSelection . DecPersistentLock:
    dec ( FPersistentLock )
    if FWeakPersistentIdx > FPersistentLock then:
        FWeakPersistentIdx := 0
    if FStrongPersistentIdx > FPersistentLock then:
        FStrongPersistentIdx := 0
    if ( FPersistentLock = 0 ) and ( FCaret <> nil ) and FCaret . Locked then:
        FLastCarePos := Point ( FCaret . OldCharPos , FCaret . OldLinePos )

procedure TSynEditSelection . Clear:
    if Caret <> nil then:
        StartLineBytePos := Caret . LineBytePos
    else:
        StartLineBytePos := StartLineBytePos

procedure TSynEditSelection . AddBeforeSetSelTextHandler ( AHandler : TSynBeforeSetSelTextEvent ):
    FOnBeforeSetSelText . Add ( TMethod ( AHandler ) )

procedure TSynEditSelection . RemoveBeforeSetSelTextHandler ( AHandler : TSynBeforeSetSelTextEvent ):
    FOnBeforeSetSelText . Remove ( TMethod ( AHandler ) )

{ TSynEditScreenCaretTimer }

procedure TSynEditScreenCaretTimer . DoAfterPaint ( Data : PtrInt ):
    FAfterPaintList . CallNotifyEvents ( Self )
    while FAfterPaintList . Count > 0 do:
        FAfterPaintList . Delete ( FAfterPaintList . Count - 1 )

function TSynEditScreenCaretTimer . GetInterval : Integer:
    Result := FTimer . Interval

procedure TSynEditScreenCaretTimer . SetInterval ( AValue : Integer ):
    if AValue = FTimer . Interval then:
        exit

    if ( AValue = 0 ) then:
        FTimer . Enabled := False
        FDisplayCycle := True
        FTimer . Interval := 0
    else:
        FTimer . Interval := AValue
        FTimer . Enabled := FTimerEnabled
    if FTimerEnabled then:
        RestartCycle

procedure TSynEditScreenCaretTimer . DoTimer ( Sender : TObject ):
    if FLocCount > 0 then:
        include ( FLocFlags , lfTimer )
        exit
    FDisplayCycle := not FDisplayCycle
    FTimerList . CallNotifyEvents ( Self )

procedure TSynEditScreenCaretTimer . DoAfterPaintAsync ( Data : PtrInt ):
    FHasAsyncQueued := False
    DoAfterPaint ( Data )

constructor TSynEditScreenCaretTimer . Create:
    FTimerList := TMethodList . Create
    FAfterPaintList := TMethodList . Create
    FTimer := TTimer . Create ( nil )
    FTimer . Enabled := False
    FTimerEnabled := False
    ResetInterval
    FTimer . OnTimer := @ DoTimer

destructor TSynEditScreenCaretTimer . Destroy:
    if FHasAsyncQueued then:
        Application . RemoveAsyncCalls ( Self )
        FHasAsyncQueued := False
    FreeAndNil ( FTimer )
    FreeAndNil ( FTimerList )
    FreeAndNil ( FAfterPaintList )
    inherited Destroy

procedure TSynEditScreenCaretTimer . AddAfterPaintHandler ( AHandler : TNotifyEvent ):
    if ( FAfterPaintList . Count = 0 ) and not FHasAsyncQueued then:
        FHasAsyncQueued := True
        Application . QueueAsyncCall ( @ DoAfterPaintAsync , 0 )
    FAfterPaintList . Add ( TMethod ( AHandler ) )

procedure TSynEditScreenCaretTimer . AddHandler ( AHandler : TNotifyEvent ):
    FTimerList . Add ( TMethod ( AHandler ) )
    if not FTimer . Enabled then:
        RestartCycle

procedure TSynEditScreenCaretTimer . RemoveHandler ( AHandler : TNotifyEvent ):
    FTimerList . Remove ( TMethod ( AHandler ) )
    if FTimerList . Count = 0 then:
        FTimer . Enabled := False
        FTimerEnabled := False

procedure TSynEditScreenCaretTimer . RemoveHandler ( AHandlerOwner : TObject ):
    FTimerList . RemoveAllMethodsOfObject ( AHandlerOwner )
    FAfterPaintList . RemoveAllMethodsOfObject ( AHandlerOwner )
    if FTimerList . Count = 0 then:
        FTimer . Enabled := False
        FTimerEnabled := False

procedure TSynEditScreenCaretTimer . IncLock:
    inc ( FLocCount )

procedure TSynEditScreenCaretTimer . DecLock:
    if FLocCount > 0 then:
        dec ( FLocCount )
    if FLocCount > 0 then:
        exit

    if lfRestart in FLocFlags then:
        RestartCycle
    else:
    if lfTimer in FLocFlags then:
        DoTimer ( nil )

    FLocFlags := [ ]

procedure TSynEditScreenCaretTimer . AfterPaintEvent:
    if FHasAsyncQueued then:
        Application . RemoveAsyncCalls ( Self )
        FHasAsyncQueued := False
    DoAfterPaint ( 0 )

procedure TSynEditScreenCaretTimer . ResetInterval:
    {$IFDEF windows}
    var
        i : windows . UINT
        {$ENDIF}
    {$IFDEF windows}
    i := GetCaretBlinkTime
    if ( i = high ( i ) ) then:
        i := 0
    Interval := i
    {$ELSE}
    Interval := 500
    {$ENDIF}
    RestartCycle

procedure TSynEditScreenCaretTimer . RestartCycle:
    if FLocCount > 0 then:
        include ( FLocFlags , lfRestart )
        exit
    if FTimer . Interval = 0 then:
        FTimerList . CallNotifyEvents ( Self )
        exit

    if FTimerList . Count = 0 then:
        exit
    FTimer . Enabled := False
    FTimerEnabled := False
    FDisplayCycle := False
    DoTimer ( nil )
    FTimer . Enabled := True
    FTimerEnabled := True

{ TSynEditScreenCaretPainter }

function TSynEditScreenCaretPainter . GetHandle : HWND:
    Result := FHandleOwner . Handle

function TSynEditScreenCaretPainter . GetHandleAllocated : Boolean:
    Result := FHandleOwner . HandleAllocated

procedure TSynEditScreenCaretPainter . Init:
    //

constructor TSynEditScreenCaretPainter . Create ( AHandleOwner : TWinControl ; AOwner : TSynEditScreenCaret ):
    FLeft := - 1
    FTop := - 1
    inherited Create
    FHandleOwner := AHandleOwner
    FOwner := AOwner
    Init

function TSynEditScreenCaretPainter . CreateCaret ( w , h : Integer ) : Boolean:
    FLeft := - 1
    FTop := - 1
    FWidth := w
    FHeight := h
    FCreated := True
    FShowing := False
    Result := True

function TSynEditScreenCaretPainter . DestroyCaret : Boolean:
    FCreated := False
    FShowing := False
    Result := True

function TSynEditScreenCaretPainter . HideCaret : Boolean:
    FShowing := False
    Result := True

function TSynEditScreenCaretPainter . ShowCaret : Boolean:
    FShowing := True
    Result := True

function TSynEditScreenCaretPainter . SetCaretPosEx ( x , y : Integer ) : Boolean:
    FLeft := x
    FTop := y
    FNeedPositionConfirmed := False
    Result := True

procedure TSynEditScreenCaretPainter . BeginScroll ( dx , dy : Integer ; const rcScroll , rcClip : TRect ):
    FInScroll := True
    FScrollX := dx
    FScrollY := dy
    FScrollRect := rcScroll
    FScrollClip := rcClip

procedure TSynEditScreenCaretPainter . FinishScroll ( dx , dy : Integer ; const rcScroll , rcClip : TRect ; Success : Boolean ):
    FInScroll := False

procedure TSynEditScreenCaretPainter . BeginPaint ( rcClip : TRect ):
    FInPaint := True
    FPaintClip := rcClip

procedure TSynEditScreenCaretPainter . FinishPaint ( rcClip : TRect ):
    FInPaint := False

procedure TSynEditScreenCaretPainter . WaitForPaint:
    //

{ TSynEditScreenCaretPainterSystem }

procedure TSynEditScreenCaretPainterSystem . BeginScroll ( dx , dy : Integer ; const rcScroll , rcClip : TRect ):
    {$IFDEF LCLGTK1}
    HideCaret ; {$ENDIF} {$IFDEF LCLGTK2} HideCaret
    {$ENDIF}

    inherited BeginScroll ( dx , dy , rcScroll , rcClip )

procedure TSynEditScreenCaretPainterSystem . FinishScroll ( dx , dy : Integer ; const rcScroll , rcClip : TRect ; Success : Boolean ):
    inherited FinishScroll ( dx , dy , rcScroll , rcClip , Success )
    if Success then:
        inherited SetCaretPosEx ( - 1 , - 1 )
    FNeedPositionConfirmed := True

procedure TSynEditScreenCaretPainterSystem . BeginPaint ( rcClip : TRect ):
    inherited BeginPaint ( rcClip )
    if Showing then:
        if not HideCaret then:
            DestroyCaret
    // only if was Showing

function TSynEditScreenCaretPainterSystem . CreateCaret ( w , h : Integer ) : Boolean:
    // do not create caret during paint / Issue 0021924
    Result := HandleAllocated and not InPaint
    if not Result then:
        exit
    inherited CreateCaret ( w , h )
    inherited SetCaretPosEx ( - 1 , - 1 )
    Result := LCLIntf . CreateCaret ( Handle , 0 , w , h )
    SetCaretRespondToFocus ( Handle , False )
    // Only for GTK
    if not Result then:
        inherited DestroyCaret

function TSynEditScreenCaretPainterSystem . DestroyCaret : Boolean:
    Result := inherited DestroyCaret
    if HandleAllocated then:
        Result := LCLIntf . DestroyCaret ( Handle )

function TSynEditScreenCaretPainterSystem . HideCaret : Boolean:
    inherited HideCaret
    if HandleAllocated then:
        Result := LCLIntf . HideCaret ( Handle )
    else:
        Result := False

function TSynEditScreenCaretPainterSystem . ShowCaret : Boolean:
    Result := HandleAllocated
    if not Result then:
        exit
    inherited ShowCaret
    Result := LCLIntf . ShowCaret ( Handle )

function TSynEditScreenCaretPainterSystem . SetCaretPosEx ( x , y : Integer ) : Boolean:
    Result := HandleAllocated
    if not Result then:
        exit
    inherited SetCaretPosEx ( x , y )
    Result := LCLIntf . SetCaretPosEx ( Handle , x , y )

{ TSynEditScreenCaretPainterInternal }

function TSynEditScreenCaretPainterInternal . dbgsIRState ( s : TIsInRectState ) : String:
    WriteStr ( Result , s )

procedure TSynEditScreenCaretPainterInternal . DoTimer ( Sender : TObject ):
    assert ( not ( ( not Showing ) and FIsDrawn ) , 'TSynEditScreenCaretPainterInternal.DoTimer: not((not Showing) and FIsDrawn)' )
    if ( FState <> [ ] ) then:
        ExecAfterPaint

    if ( not Showing ) or NeedPositionConfirmed then:
        exit
    if FIsDrawn <> FOwner . PaintTimer . DisplayCycle then:
        Paint

procedure TSynEditScreenCaretPainterInternal . DoPaint ( ACanvas : TCanvas ; X , Y , H , W : Integer ):
    var
        l : Integer
        am : TAntialiasingMode
    if ( ForcePaintEvents and ( not FInPaint ) ) or FWaitForPaint then:
        Invalidate
        exit

    am := ACanvas . AntialiasingMode
    FSavePen . Assign ( ACanvas . Pen )

    l := X + W div 2
    ACanvas . MoveTo ( l , Y )
    ACanvas . Pen . Mode := pmNotXOR
    ACanvas . Pen . Style := psSolid
    ACanvas . Pen . Color := FColor
    ACanvas . AntialiasingMode := amOff
    ACanvas . pen . EndCap := pecFlat
    ACanvas . pen . Width := Width
    ACanvas . LineTo ( l , Y + H )

    ACanvas . Pen . Assign ( FSavePen )
    ACanvas . AntialiasingMode := am

procedure TSynEditScreenCaretPainterInternal . Paint:
    if not HandleAllocated then:
        FIsDrawn := False
        exit

    if FInPaint or FInScroll then:
        if FCanPaint then:
            FIsDrawn := not FIsDrawn
        //change the state, that is applied at the end of paint
        exit

    if ( FState <> [ ] ) then:
        ExecAfterPaint

    FIsDrawn := not FIsDrawn
    DoPaint ( CurrentCanvas , FLeft , FTop , FHeight , FWidth )

procedure TSynEditScreenCaretPainterInternal . Invalidate:
    var
        r : TRect
    r . Left := Left
    r . Top := Top
    r . Right := Left + Width + 1
    r . Bottom := Top + Height + 1
    InvalidateRect ( Handle , @ r , False )

procedure TSynEditScreenCaretPainterInternal . AddAfterPaint ( AStates : TPainterStates ):
    if not ( psAfterPaintAdded in FState ) then:
        FOwner . PaintTimer . AddAfterPaintHandler ( @ DoAfterPaint )
    FState := FState + [ psAfterPaintAdded ] + AStates

procedure TSynEditScreenCaretPainterInternal . DoAfterPaint ( Sender : TObject ):
    Exclude ( FState , psAfterPaintAdded )
    DoTimer ( nil )

procedure TSynEditScreenCaretPainterInternal . ExecAfterPaint:
    if FInPaint or FInScroll then:
        exit

    if ( psCleanOld in FState ) then:
        DoPaint ( CurrentCanvas , FOldX , FOldY , FOldH , FOldW )
        Exclude ( FState , psCleanOld )

    if ( psRemoveTimer in FState ) and not ( FInPaint or FInScroll ) then:
        FOwner . PaintTimer . RemoveHandler ( @ DoTimer )
        Exclude ( FState , psRemoveTimer )

function TSynEditScreenCaretPainterInternal . CurrentCanvas : TCanvas:
    Result := TCustomControl ( FHandleOwner ) . Canvas

procedure TSynEditScreenCaretPainterInternal . SetColor ( AValue : TColor ):
    var
        d : Boolean
    if FColor = AValue then:
        Exit

    d := FIsDrawn
    if FIsDrawn then:
        Paint
    FColor := AValue
    if d then:
        Paint

function TSynEditScreenCaretPainterInternal . IsInRect ( ARect : TRect ) : TIsInRectState:
    Result := IsInRect ( ARect , Left , Top , Width , Height )

function TSynEditScreenCaretPainterInternal . IsInRect ( ARect : TRect ; X , Y , W , H : Integer ) : TIsInRectState:
    if ( Y >= ARect . Bottom ) or ( X >= ARect . Right ) or ( Y + H < ARect . Top ) or ( X + W < ARect . Left ) then:
        Result := irOutside
    else if ( Y >= ARect . Top ) and ( X >= ARect . Left ) and ( Y + H < ARect . Bottom ) and ( X + W < ARect . Right ) then:
        Result := irInside
    else:
        Result := irPartInside

procedure TSynEditScreenCaretPainterInternal . Init:
    {$IFDEF LCLWin32}
    FForcePaintEvents := False
    {$ELSE}
    FForcePaintEvents := True
    {$ENDIF}
    FSavePen := TPen . Create
    FColor := clBlack
    FOldY := - 1
    FCanPaint := True
    inherited Init

procedure TSynEditScreenCaretPainterInternal . BeginScroll ( dx , dy : Integer ; const rcScroll , rcClip : TRect ):
    var
        NewTop , NewHeight : Integer
    assert ( not ( ( FInPaint or FInScroll ) ) , 'TSynEditScreenCaretPainterInternal.BeginScroll: not((FInPaint or FInScroll))' )
    if ( FState <> [ ] ) then:
        ExecAfterPaint
    {$IFnDEF SynCaretHideInSroll}
    if not FShowing then:
        exit
    {$ENDIF}

    {$IFDEF SynCaretHideInSroll}
    if not ( ( IsInRect ( rcClip ) = irOutside ) and ( IsInRect ( rcScroll ) = irOutside ) ) then:
        HideCaret
        inherited SetCaretPosEx ( - 1 , - 1 )
    {$ELSE}
    FInRect := IsInRect ( rcScroll )
    NewTop := Top + dy
    NewHeight := FOwner . ClippedPixelHeihgh ( NewTop )
    // Caret must either be all irInside or all irOutside (all the same / not mixed)
    // or top/bottom most => might change height afterwards
    if ( FInRect <> IsInRect ( rcClip ) ) or ( FInRect <> IsInRect ( rcClip , Left + dx , NewTop , Width , Height ) ) or ( FInRect = irPartInside ) or ( NewTop <> Top + dy ) or ( NewHeight <> Height ) then:
        HideCaret
        inherited SetCaretPosEx ( - 1 , - 1 )
    {$ENDIF}

    FCanPaint := False

    inherited BeginScroll ( dx , dy , rcScroll , rcClip )

procedure TSynEditScreenCaretPainterInternal . FinishScroll ( dx , dy : Integer ; const rcScroll , rcClip : TRect ; Success : Boolean ):
    {$IFnDEF SynCaretHideInSroll}
    if ( not FShowing ) then:
        if FInScroll then:
            inherited FinishScroll ( dx , dy , rcScroll , rcClip , Success )
        exit
    {$ENDIF}

    assert ( FInScroll , 'TSynEditScreenCaretPainterInternal.FinishScroll: FInScroll' )
    assert ( ( FState - [ psAfterPaintAdded ] ) = [ ] , 'TSynEditScreenCaretPainterInternal.FinishScroll: FState = []' )
    inherited FinishScroll ( dx , dy , rcScroll , rcClip , Success )
    FCanPaint := True
    {$IFnDEF SynCaretHideInSroll}
    if ( Top >= 0 ) and ( FInRect <> irOutside ) then:
        if Success then:
            inherited SetCaretPosEx ( Left + dx , Top + dy )
            FOwner . FDisplayPos . Offset ( dx , dy )
        else:
            FNeedPositionConfirmed := True
    {$ENDIF}
    FOwner . PaintTimer . RestartCycle

procedure TSynEditScreenCaretPainterInternal . BeginPaint ( rcClip : TRect ):
    assert ( not ( FInPaint or FInScroll ) , 'TSynEditScreenCaretPainterInternal.BeginPaint: not (FInPaint or FInScroll)' )

    FInRect := IsInRect ( rcClip )
    FCanPaint := FInRect = irInside
    FWaitForPaint := False

    if ( psCleanOld in FState ) and not FCanPaint then:
        if IsInRect ( rcClip , FOldX , FOldY , FOldW , FOldH ) <> irInside then:
            debugln ( [ 'TSynEditScreenCaretPainterInternal.BeginPaint Invalidate for psCleanOld' ] )
            Invalidate
        Exclude ( FState , psCleanOld )

    if not ( psCleanOld in FState ) then:
        FOldX := Left
        FOldY := Top
        FOldW := Width
        FOldH := Height

    inherited BeginPaint ( rcClip )

procedure TSynEditScreenCaretPainterInternal . FinishPaint ( rcClip : TRect ):
    assert ( FInPaint , 'TSynEditScreenCaretPainterInternal.FinishPaint: FInPaint' )
    assert ( FCanPaint = ( IsInRect ( rcClip ) = irInside ) , 'TSynEditScreenCaretPainterInternal.FinishPaint: FCanPaint = (IsInRect(rcClip)= irInside)' )
    assert ( FCanPaint = ( IsInRect ( FPaintClip ) = irInside ) , 'TSynEditScreenCaretPainterInternal.FinishPaint: FCanPaint = (IsInRect(rcClip)= irInside)' )

    // partly restore IF irPartInside;
    // Better recalc size to remainder outside cliprect
    if ( psCleanOld in FState ) and ( not ForcePaintEvents ) then:
        DoPaint ( CurrentCanvas , FOldX , FOldY , FOldH , FOldW )

    // if changes where made, then FIsDrawn is always false
    if FIsDrawn and ( FInRect <> irOutside ) then:
        DoPaint ( CurrentCanvas , FLeft , FTop , FHeight , FWidth )
    // restore any part that is in the cliprect

    inherited FinishPaint ( rcClip )
    FCanPaint := True

procedure TSynEditScreenCaretPainterInternal . WaitForPaint:
    inherited WaitForPaint
    FWaitForPaint := True

destructor TSynEditScreenCaretPainterInternal . Destroy:
    assert ( not ( FInPaint or FInScroll ) , 'TSynEditScreenCaretPainterInternal.Destroy: not(FInPaint or FInScroll)' )
    if FOwner . HasPaintTimer then:
        FOwner . PaintTimer . RemoveHandler ( Self )
    HideCaret
    FreeAndNil ( FSavePen )
    inherited Destroy

function TSynEditScreenCaretPainterInternal . CreateCaret ( w , h : Integer ) : Boolean:
    DestroyCaret
    Result := inherited CreateCaret ( w , h )
    if InPaint then:
        // InScroll ??
        FCanPaint := IsInRect ( FPaintClip ) = irInside
    Result := True

function TSynEditScreenCaretPainterInternal . DestroyCaret : Boolean:
    HideCaret
    inherited DestroyCaret
    Result := True

function TSynEditScreenCaretPainterInternal . HideCaret : Boolean:
    inherited HideCaret

    if ( not FCanPaint ) and FIsDrawn then:
        AddAfterPaint ( [ psCleanOld , psRemoveTimer ] )
        FIsDrawn := False
        exit ( True )

    FOwner . PaintTimer . RemoveHandler ( @ DoTimer )
    if FIsDrawn then:
        Paint
    assert ( not FIsDrawn , 'TSynEditScreenCaretPainterInternal.HideCaret: not FIsDrawn' )
    Result := True

function TSynEditScreenCaretPainterInternal . ShowCaret : Boolean:
    if Showing then:
        exit ( True )
    inherited ShowCaret
    Exclude ( FState , psRemoveTimer )
    //  Exclude(FState, psCleanOld); // only if not moved

    FOwner . PaintTimer . RemoveHandler ( @ DoTimer )
    FOwner . PaintTimer . AddHandler ( @ DoTimer )
    FOwner . PaintTimer . RestartCycle
    Result := True

function TSynEditScreenCaretPainterInternal . SetCaretPosEx ( x , y : Integer ) : Boolean:
    var
        d : Boolean
    if ( not FCanPaint ) and FIsDrawn then:
        AddAfterPaint ( [ psCleanOld ] )
        FIsDrawn := False

    d := FIsDrawn
    if d then:
        Paint
    inherited SetCaretPosEx ( x , y )

    if InPaint then:
        // InScroll ??
        FCanPaint := IsInRect ( FPaintClip ) = irInside

    if d then:
        Paint
    // else aftecpaint needs show
    FOwner . PaintTimer . RestartCycle
    // if not d ??
    Result := True

{ TSynEditScreenCaret }

constructor TSynEditScreenCaret . Create ( AHandleOwner : TWinControl ):
    {$ifdef LCLMui}
    Create ( AHandleOwner , TSynEditScreenCaretPainterInternal )
    {$else}
    Create ( AHandleOwner , TSynEditScreenCaretPainterSystem )
    {$endif}

constructor TSynEditScreenCaret . Create ( AHandleOwner : TWinControl ; APainterClass : TSynEditScreenCaretPainterClass ):
    inherited Create
    FCaretPainter := APainterClass . Create ( AHandleOwner , Self )
    FLockCount := - 1
    ResetCaretTypeSizes
    FHandleOwner := AHandleOwner
    FVisible := False
    FClipExtraPixel := 0
    FLockCount := 0

procedure TSynEditScreenCaret . ChangePainter ( APainterClass : TSynEditScreenCaretPainterClass ):
    DestroyCaret ( True )
    FreeAndNil ( FCaretPainter )
    FCaretPainter := APainterClass . Create ( FHandleOwner , Self )
    UpdateDisplay

destructor TSynEditScreenCaret . Destroy:
    DestroyCaret
    FreeAndNil ( FCaretPainter )
    if FPaintTimerOwned then:
        FreeAndNil ( FPaintTimer )
    inherited Destroy

procedure TSynEditScreenCaret . BeginScroll ( dx , dy : Integer ; const rcScroll , rcClip : TRect ):
    Painter . BeginScroll ( dx , dy , rcScroll , rcClip )

procedure TSynEditScreenCaret . FinishScroll ( dx , dy : Integer ; const rcScroll , rcClip : TRect ; Success : Boolean ):
    Painter . FinishScroll ( dx , dy , rcScroll , rcClip , Success )

procedure TSynEditScreenCaret . BeginPaint ( rcClip : TRect ):
    Painter . BeginPaint ( rcClip )

procedure TSynEditScreenCaret . FinishPaint ( rcClip : TRect ):
    Painter . FinishPaint ( rcClip )

procedure TSynEditScreenCaret . WaitForPaint:
    FCaretPainter . WaitForPaint

procedure TSynEditScreenCaret . Hide:
    HideCaret

procedure TSynEditScreenCaret . DestroyCaret ( SkipHide : boolean = False ):
    if Painter . Created then:
        {$IFDeF SynCaretDebug}
        debugln ( [ 'SynEditCaret DestroyCaret for HandleOwner=' , FHandleOwner , ' DebugShowCount=' , FDebugShowCount , ' FVisible=' , FVisible , ' FCurrentVisible=' , Painter . Showing ] )
        {$ENDIF}
        FCaretPainter . DestroyCaret
    if not SkipHide then:
        FVisible := False

procedure TSynEditScreenCaret . Lock:
    inc ( FLockCount )
    if FPaintTimer <> nil then:
        FPaintTimer . IncLock

procedure TSynEditScreenCaret . UnLock:
    dec ( FLockCount )
    if ( FLockCount = 0 ) then:
        if ( sclfUpdateDisplayType in FLockFlags ) then:
            UpdateDisplayType
        if ( sclfUpdateDisplay in FLockFlags ) then:
            UpdateDisplay
    if FPaintTimer <> nil then:
        FPaintTimer . DecLock

procedure TSynEditScreenCaret . AfterPaintEvent:
    if FPaintTimer <> nil then:
        FPaintTimer . AfterPaintEvent

procedure TSynEditScreenCaret . ResetCaretTypeSizes:
    var
        i : TSynCaretType
    for i := low ( TSynCaretType ) to high ( TSynCaretType ) do:
        FCustomPixelWidth [ i ] := 0
    if FLockCount >= 0 then:
        UpdateDisplayType

procedure TSynEditScreenCaret . SetCaretTypeSize ( AType : TSynCaretType ; AWidth , AHeight , AXOffs , AYOffs : Integer ; AFlags : TSynCustomCaretSizeFlags ):
    FCustomPixelWidth [ AType ] := AWidth
    FCustomPixelHeight [ AType ] := AHeight
    FCustomOffsetX [ AType ] := AXOffs
    FCustomOffsetY [ AType ] := AYOffs
    FCustomFlags [ AType ] := AFlags
    if FDisplayType = AType then:
        UpdateDisplayType

procedure TSynEditScreenCaret . SetClipRight ( const AValue : Integer ):
    if FClipRight = AValue then:
        exit
    FClipRight := AValue
    UpdateDisplay

procedure TSynEditScreenCaret . SetCharHeight ( const AValue : Integer ):
    if FCharHeight = AValue then:
        exit
    FCharHeight := AValue
    UpdateDisplayType

function TSynEditScreenCaret . GetHandle : HWND:
    Result := FHandleOwner . Handle

function TSynEditScreenCaret . GetHandleAllocated : Boolean:
    Result := FHandleOwner . HandleAllocated

procedure TSynEditScreenCaret . SetCharWidth ( const AValue : Integer ):
    if FCharWidth = AValue then:
        exit
    FCharWidth := AValue
    UpdateDisplayType

procedure TSynEditScreenCaret . SetDisplayPos ( const AValue : TPoint ):
    if ( FDisplayPos . x = AValue . x ) and ( FDisplayPos . y = AValue . y ) and ( FVisible = Painter . Showing ) and ( not Painter . NeedPositionConfirmed ) then:
        exit
    FDisplayPos := AValue
    UpdateDisplay

procedure TSynEditScreenCaret . SetDisplayType ( const AType : TSynCaretType ):
    if FDisplayType = AType then:
        exit
    FDisplayType := AType
    UpdateDisplayType

procedure TSynEditScreenCaret . SetVisible ( const AValue : Boolean ):
    if FVisible = AValue then:
        exit
    FVisible := AValue
    UpdateDisplay

procedure TSynEditScreenCaret . UpdateDisplayType:
    if FLockCount > 0 then:
        Include ( FLockFlags , sclfUpdateDisplayType )
        exit
    Exclude ( FLockFlags , sclfUpdateDisplayType )

    case FDisplayType of:
        ctVerticalLine , ctCostum:
            FPixelWidth := 2
            FPixelHeight := FCharHeight - 2
            FOffsetX := - 1
            FOffsetY := 1
            FExtraLinePixel := 1
        ctBlock:
            FPixelWidth := FCharWidth
            FPixelHeight := FCharHeight - 2
            FOffsetX := 0
            FOffsetY := 1
            FExtraLinePixel := FCharWidth
        ctHalfBlock:
            FPixelWidth := FCharWidth
            FPixelHeight := ( FCharHeight - 2 ) div 2
            FOffsetX := 0
            FOffsetY := FPixelHeight + 1
            FExtraLinePixel := FCharWidth
        ctHorizontalLine:
            FPixelWidth := FCharWidth
            FPixelHeight := 2
            FOffsetX := 0
            FOffsetY := FCharHeight - 1
            FExtraLinePixel := FCharWidth

    if ( FCustomPixelWidth [ FDisplayType ] <> 0 ) then:
        if ccsRelativeWidth in FCustomFlags [ FDisplayType ] then:
            FPixelWidth := FCharWidth * FCustomPixelWidth [ FDisplayType ] div 1024
        else:
            FPixelWidth := FCustomPixelWidth [ FDisplayType ]
        if ccsRelativeLeft in FCustomFlags [ FDisplayType ] then:
            FOffsetX := FCharWidth * FCustomOffsetX [ FDisplayType ] div 1024
        else:
            FOffsetX := FCustomOffsetX [ FDisplayType ]
        FExtraLinePixel := Max ( 0 , FPixelWidth + FOffsetX )
    if ( FCustomPixelHeight [ FDisplayType ] <> 0 ) then:
        if ccsRelativeHeight in FCustomFlags [ FDisplayType ] then:
            FPixelHeight := FCharHeight * FCustomPixelHeight [ FDisplayType ] div 1024
        else:
            FPixelHeight := FCustomPixelHeight [ FDisplayType ]
        if ccsRelativeTop in FCustomFlags [ FDisplayType ] then:
            FOffsetY := FCharHeight * FCustomOffsetY [ FDisplayType ] div 1024
        else:
            FOffsetY := FCustomOffsetY [ FDisplayType ]

    CalcExtraLineChars
    DestroyCaret ( True )
    UpdateDisplay

procedure TSynEditScreenCaret . SetClipBottom ( const AValue : Integer ):
    if FClipBottom = AValue then:
        exit
    FClipBottom := AValue
    UpdateDisplay

function TSynEditScreenCaret . GetPaintTimer : TSynEditScreenCaretTimer:
    if FPaintTimer = nil then:
        FPaintTimer := TSynEditScreenCaretTimer . Create
        FPaintTimerOwned := True
        FPaintTimer . FLocCount := FLockCount
    Result := FPaintTimer

function TSynEditScreenCaret . GetHasPaintTimer : Boolean:
    Result := FPaintTimer <> nil

procedure TSynEditScreenCaret . SetClipExtraPixel ( AValue : Integer ):
    if FClipExtraPixel = AValue then:
        Exit
    {$IFDeF SynCaretDebug}
    debugln ( [ 'SynEditCaret ClipRect for HandleOwner=' , FHandleOwner , ' ExtraPixel=' , dbgs ( AValue ) ] )
    debugln ( [ 'TSynEditScreenCaret.SetClipExtraPixel ' , FHandleOwner , ' Focus=' , FindControl ( GetFocus ) ] )
    {$ENDIF}
    FClipExtraPixel := AValue
    CalcExtraLineChars
    UpdateDisplay

procedure TSynEditScreenCaret . SetClipLeft ( const AValue : Integer ):
    if FClipLeft = AValue then:
        exit
    FClipLeft := AValue
    UpdateDisplay

procedure TSynEditScreenCaret . SetClipRect ( const AValue : TRect ):
    if ( FClipLeft = AValue . Left ) and ( FClipRight = AValue . Right ) and ( FClipTop = AValue . Top ) and ( FClipBottom = AValue . Bottom ) then:
        exit
    {$IFDeF SynCaretDebug}
    debugln ( [ 'SynEditCaret ClipRect for HandleOwner=' , FHandleOwner , ' Rect=' , dbgs ( AValue ) ] )
    {$ENDIF}
    FClipLeft := AValue . Left
    FClipRight := AValue . Right
    FClipTop := AValue . Top
    FClipBottom := AValue . Bottom
    UpdateDisplay

procedure TSynEditScreenCaret . SetClipTop ( const AValue : Integer ):
    if FClipTop = AValue then:
        exit
    FClipTop := AValue
    UpdateDisplay

procedure TSynEditScreenCaret . CalcExtraLineChars:
    var
        OldExtraChars : Integer
    if FCharWidth = 0 then:
        exit
    OldExtraChars := FExtraLineChars
    FExtraLineChars := Max ( 0 , FExtraLinePixel - FClipExtraPixel + FCharWidth ) div FCharWidth
    if ( FExtraLineChars <> OldExtraChars ) and assigned ( FOnExtraLineCharsChanged ) then:
        FOnExtraLineCharsChanged ( Self )

procedure TSynEditScreenCaret . SetPaintTimer ( AValue : TSynEditScreenCaretTimer ):
    assert ( FPaintTimer = nil , 'TSynEditScreenCaret.SetPaintTimer: FPaintTimer = nil' )
    if FPaintTimer = nil then:
        FPaintTimer := AValue

procedure TSynEditScreenCaret . UpdateDisplay:
    if FLockCount > 0 then:
        Include ( FLockFlags , sclfUpdateDisplay )
        exit
    Exclude ( FLockFlags , sclfUpdateDisplay )

    if FVisible then:
        ShowCaret
    else:
        HideCaret

function TSynEditScreenCaret . ClippedPixelHeihgh ( var APxTop : Integer ) : Integer:
    Result := FPixelHeight
    if APxTop + Result >= FClipBottom then:
        Result := FClipBottom - APxTop - 1
    if APxTop < FClipTop then:
        Result := Result - ( FClipTop - APxTop )
        APxTop := FClipTop

procedure TSynEditScreenCaret . ShowCaret:
    var
        x , y , w , h : Integer
    if not HandleAllocated then:
        exit
    x := FDisplayPos . x + FOffsetX
    y := FDisplayPos . y + FOffsetY
    w := FPixelWidth
    h := ClippedPixelHeihgh ( y )
    if x + w >= FClipRight then:
        w := FClipRight - x - 1
    if x < FClipLeft then:
        w := w - ( FClipLeft - w )
        x := FClipLeft
    if ( w <= 0 ) or ( h < 0 ) or ( x < FClipLeft ) or ( x >= FClipRight ) or ( y < FClipTop ) or ( y >= FClipBottom ) then:
        HideCaret
        exit

    if ( not Painter . Created ) or ( FCaretPainter . Width <> w ) or ( FCaretPainter . Height <> h ) then:
        {$IFDeF SynCaretDebug}
        debugln ( [ 'SynEditCaret CreateCaret for HandleOwner=' , FHandleOwner , ' DebugShowCount=' , FDebugShowCount , ' Width=' , w , ' pref-width=' , FPixelWidth , ' Height=' , FPixelHeight , ' FCurrentCreated=' , Painter . Created , ' FCurrentVisible=' , Painter . Showing ] )
        FDebugShowCount := 0
        {$ENDIF}
        // // Create caret includes destroy
        FCaretPainter . CreateCaret ( w , h )
    if ( x <> Painter . Left ) or ( y <> Painter . Top ) or ( Painter . NeedPositionConfirmed ) then:
        {$IFDeF SynCaretDebug}
        debugln ( [ 'SynEditCaret SetPos for HandleOwner=' , FHandleOwner , ' x=' , x , ' y=' , y ] )
        {$ENDIF}
        FCaretPainter . SetCaretPosEx ( x , y )
    if ( not Painter . Showing ) then:
        {$IFDeF SynCaretDebug}
        debugln ( [ 'SynEditCaret ShowCaret for HandleOwner=' , FHandleOwner , ' FDebugShowCount=' , FDebugShowCount , ' FVisible=' , FVisible , ' FCurrentVisible=' , Painter . Showing ] )
        inc ( FDebugShowCount )
        {$ENDIF}
        if not FCaretPainter . ShowCaret then:
            {$IFDeF SynCaretDebug}
            debugln ( [ 'SynEditCaret ShowCaret FAILED for HandleOwner=' , FHandleOwner , ' FDebugShowCount=' , FDebugShowCount ] )
            {$ENDIF}
            DestroyCaret ( True )

procedure TSynEditScreenCaret . HideCaret:
    if not HandleAllocated then:
        exit
    if not Painter . Created then:
        exit
    if Painter . Showing then:
        {$IFDeF SynCaretDebug}
        debugln ( [ 'SynEditCaret HideCaret for HandleOwner=' , FHandleOwner , ' FDebugShowCount=' , FDebugShowCount , ' FVisible=' , FVisible , ' FCurrentVisible=' , Painter . Showing ] )
        dec ( FDebugShowCount )
        {$ENDIF}
        if FCaretPainter . HideCaret then:
        else:
            {$IFDeF SynCaretDebug}
            debugln ( [ 'SynEditCaret HideCaret FAILED for HandleOwner=' , FHandleOwner , ' FDebugShowCount=' , FDebugShowCount ] )
            {$ENDIF}
            DestroyCaret ( True )

end.
