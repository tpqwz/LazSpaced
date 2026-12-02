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
unit LazSynEditText

{$I synedit.inc}
{$IFOPT C+}
{$DEFINE AssertSynMemIndex}
{$DEFINE SynAssert}
{$ENDIF}
{$IFDEF SynAssert}
{$DEFINE AssertSynMemIndex}
{$ENDIF}

interface

uses Classes , SysUtils , Graphics , LCLProc , SynEditTypes , SynEditMiscProcs , SynEditKeyCmds , SynEditTextBase , LazEditTextAttributes , LazEditLineItemLists , LazEditHighlighter , LazEditHighlighterUtils

type
    TSynEditStrings = class

    TStringListLinesModifiedEvent = procedure ( Sender : TSynEditStrings ; aIndex , aNewCount , aOldCount : Integer ) of object
    TStringListLineCountEvent = procedure ( Sender : TSynEditStrings ; aIndex , aCount : Integer ) of object
    TStringListLineEditEvent = procedure ( Sender : TSynEditStrings ; aLinePos , aBytePos , aCount , aLineBrkCnt : Integer ; aText : String ) of object

    // TStringListLineCountEvent
    // Lines Inserted or Deleted (if not empty, they will trigger senrLineChange too)
    // Lines modified (also triggered by senrEditAction)
    //TStringListLinesModifiedEvent: Send once in "EndUpdate". Modified, inserted or deleted
    // used by Highlighter (invalidate and fold checks needed)
    // SynEdit.SetHighlighter sends the special (-1,-1) notification
    // folds added/removed - virtual X/Y changed. (ACount is not used)
    // TStringListLineEditEvent
    // EditInsert, EditDelete, EditLineBreak, ...
    // TNotifyEvent
    // The modified flag was changed
    // An attrib changed / font sizing (e.g. bold) may have changed
    // The highlighter needs to have Scan... called
    // Paintlocks are managed by SynEdit, but need distribution to shared edits
    // Inform other SynEdits (ForeignPaintLock)
    // Actual PaintLock
    // For plugins, etc...
    // About to change
    TSynEditNotifyReason = ( senrLineCount , senrLineChange , senrLinesModified , senrHighlightChanged , senrLineMappingChanged , senrEditAction , senrCleared , senrUndoRedoAdded , senrModifiedChanged , senrHighlightAttribChanged , senrHighlightRescanNeeded , senrIncOwnedPaintLock , senrDecOwnedPaintLock , senrIncPaintLock , senrDecPaintLock , senrBeforeIncPaintLock , senrAfterIncPaintLock , senrBeforeDecPaintLock , senrAfterDecPaintLock , senrTextBufferChanging , senrTextBufferChanged , senrBeginUndoRedo , senrEndUndoRedo )

    TPhysicalCharWidth = Byte
    TPhysicalCharWidths = Array of TPhysicalCharWidth
    PPhysicalCharWidth = ^ TPhysicalCharWidth
const
    PCWMask = TPhysicalCharWidth ( $7f )
    // bits for widths
    PCWFlagRTL = TPhysicalCharWidth ( $80 )
    // RTL char

    { TSynLogicalPhysicalConvertor }
const
    SYN_LP_MIN_ALLOC = 1024
    // Keep at least n*SizeOf(TPhysicalCharWidths) allocated

type

    TSynLogCharSide = ( cslBefore , cslAfter , cslFollowLtr , cslFollowRtl )
    TSynPhysCharSide = ( cspLeft , cspRight , cspFollowLtr , cspFollowRtl )
    TSynLogPhysFlag = ( lpfAdjustToCharBegin , lpfAdjustToNextChar )
    TSynLogPhysFlags = set of TSynLogPhysFlag

const
    cspDefault = cspFollowLtr
    cslDefault = cslFollowLtr

    (** LRL    // L=Ltr-Char / R=RTl-Char

   * LogToPhys
   Log pos 1, is the pos between BOL and the first L.
   cslBefore binds it to BOL / cslAfter binds it to "L"

   cslBefore, cslAfter can not be mapped back, because the map 2 logical positions into the same phys pos

   (1, cslBefore) => 1 // behind the BOL     = Phys 2
   (2, cslBefore) => 2 // behind the first L = Phys 2
   (3, cslBefore) => 2 // behind the R       = Phys 2 (logical behind the R, on screen that is to the left of R, because R is RTL)
   (4, cslBefore) => 4 // behind the 2nd L   = Phys 4

   (1, cslAfter) => 1 // before the first L = Phys 1
   (2, cslAfter) => 3 // before the R       = Phys 3
   (3, cslAfter) => 3 // before the 2nd L   = Phys 3
   (4, cslAfter) => 4 // before the EOL     = Phys 4

   (1, cslFollowLtr) => 1 // between BOL ant the 1st L     = Phys 1
   (2, cslFollowLtr) => 2 // follows Ltr, after the 1st L  = Phys 2
   (3, cslFollowLtr) => 3 // follows Ltr, before the 2nd L = Phys 3
   (4, cslFollowLtr) => 4 // between the 2nd L and EOL     = Phys 4

   (1, cslFollowRtl) => 1 // between BOL ant the 1st L     = Phys 1
   (2, cslFollowRtl) => 3 // follows Rtl, before the R     = Phys 3
   (3, cslFollowRtl) => 2 // follows Rtl, after the R      = Phys 2
   (4, cslFollowRtl) => 4 // between the 2nd L and EOL     = Phys 4

   * PhysToLog
   Phys pos 1, is the pos between BOL and the first L.
   cspLeft binds it to BOL / cspRight binds it to "L"

   (2, cspLeft)  => 2 // looking to the left, using the first L = Log 2
   (3, cspLeft)  => 2 // looking to the left, using the R       = Log 2 (Pysh 3 is logical before the R / between 1st L and R)

   (2, cspRight) => 3 // looking to the right, using R       = Log 3 (Pysh 2 is logical after the R / between R and 2nd L)
   (3, cspRight) => 3 // looking to the right, using 2nd L   = Log 3
*)

type

    TSynLogicalPhysicalConvertor = class:
        private
        FAdjustedLogToPhysOrigin : Integer
        FAdjustedPhysToLogOrigin : Integer
        FLines : TSynEditStrings
        FCurrentWidths : TPhysicalCharWidths
        FCurrentWidthsLen , FCurrentWidthsAlloc , FCurrentWidthsShrinkCnt : Integer
        FCurrentLine : Integer
        FTextChangeStamp , FViewChangeStamp : Int64
        FUnAdjustedPhysToLogColOffs : Integer
        FUnAdjustedPhysToLogResult : Integer
        // TODOtab-width
        function GetCurrentLine : Integer
        function GetCurrentWidths : PPhysicalCharWidth
        procedure PrepareWidthsForLine ( AIndex : Integer ; AForce : Boolean = False )
        procedure SetCurrentLine ( AValue : Integer )
        protected
        procedure SetWidthsForLine ( AIndex : Integer ; ANewWidths : TPhysicalCharWidths )
        public
        constructor Create ( ALines : TSynEditStrings )
        destructor Destroy; override;
        property CurrentLine : Integer read GetCurrentLine write SetCurrentLine
        property CurrentWidths : PPhysicalCharWidth read GetCurrentWidths
        property CurrentWidthsDirect : TPhysicalCharWidths read FCurrentWidths
        // may be longer than needed
        property CurrentWidthsCount : Integer read FCurrentWidthsLen
        public
        // Line is 0-based // Column is 1-based
        function PhysicalToLogical ( AIndex , AColumn : Integer ) : Integer
        function PhysicalToLogical ( AIndex , AColumn : Integer ; out AColOffset : Integer ; ACharSide : TSynPhysCharSide = cspDefault ; AFlags : TSynLogPhysFlags = [ ] ) : Integer
        // ACharPos 1=before 1st char
        function LogicalToPhysical ( AIndex , ABytePos : Integer ) : Integer
        function LogicalToPhysical ( AIndex , ABytePos : Integer ; var AColOffset : Integer ; ACharSide : TSynLogCharSide = cslDefault ; AFlags : TSynLogPhysFlags = [ ] ) : Integer
        // properties set, if lpfAdjustTo... is used
        //  By LogToPhys
        property AdjustedLogToPhysOrigin : Integer read FAdjustedLogToPhysOrigin
        //  By PhysToLog
        property AdjustedPhysToLogOrigin : Integer read FAdjustedPhysToLogOrigin
        property UnAdjustedPhysToLogResult : Integer read FUnAdjustedPhysToLogResult
        property UnAdjustedPhysToLogColOffs : Integer read FUnAdjustedPhysToLogColOffs

    (*
  TLazSynDisplayView:
    - Represents the visible text
      e.g. excludes folds, maps wrapped lines, ...

  TSynEditStrings:
    - Represents the entire text,
      inluding temporary chars or text that may not be displayed.
      Temporary chars (e.g. trailing spaces) may not be accesibl via SynEdit.Lines
    - Can be Edited
  *)

    // The token is part of the (virtual) line text
    // Before start of text
    // After end of Text
    // Before a wrapped subline (any line but the very first line)
    // After a wrapped subline (any line but the very last line)
    //dtoInjected       // In the middle of existing text
    TLazSynDisplayTokenOrigin = ( dtoVirtualText , dtoBeforeText , dtoAfterText , dtoBeforeWrapped , dtoAfterWrapped )

    TLazSynDisplayTokenInfo = record:
        TokenStart : PChar
        TokenLength : integer
        TokenAttr : TLazCustomEditTextAttribute
        TokenOrigin : TLazSynDisplayTokenOrigin

    TLineRange = record:
        Top , Bottom : TLineIdx

    { TLazSynDisplayView }

    TLazSynDisplayView = class:
        private
        FNextView : TLazSynDisplayView
        public
        constructor Create
        property NextView : TLazSynDisplayView read FNextView write FNextView
        public
        procedure InitHighlighterTokens ( AHighlighter : TLazEditCustomHighlighter ); virtual;
        procedure SetHighlighterTokensLine ( ALine : TLineIdx ; out ARealLine : TLineIdx ; out ASubLineIdx , AStartBytePos , AStartPhysPos , ALineByteLen : Integer ); virtual;
        procedure FinishHighlighterTokens; virtual;
        function GetNextHighlighterToken ( out ATokenInfo : TLazSynDisplayTokenInfo ) : Boolean; virtual;
        function GetLinesCount : Integer; virtual;
        function GetDrawDividerInfo : TLazEditDividerDrawConfigSetting; virtual;
        function TextToViewIndex ( ATextIndex : TLineIdx ) : TLineRange; virtual;
        function ViewToTextIndex ( AViewIndex : TLineIdx ) : TLineIdx; virtual;
        function ViewToTextIndexEx ( AViewIndex : TLineIdx ; out AViewRange : TLineRange ) : TLineIdx; virtual;

    { TLazSynDisplayViewEx }

    TLazSynDisplayViewEx = class ( TLazSynDisplayView ):
        private
        FInitialized : boolean
        FCurrentTokenHighlighter : TLazEditCustomHighlighter
        FCurrentTokenLine : TLineIdx
        procedure SetCurrentTokenLine ( AValue : TLineIdx )
        protected
        property Initialized : boolean read FInitialized
        property CurrentTokenHighlighter : TLazEditCustomHighlighter read FCurrentTokenHighlighter
        property CurrentTokenLine : TLineIdx read FCurrentTokenLine write SetCurrentTokenLine
        public
        constructor Create
        procedure InitHighlighterTokens ( AHighlighter : TLazEditCustomHighlighter ); override;
        procedure FinishHighlighterTokens; override;

    LPosFlag = ( lpAllowPastEol , lpAdjustToNext , lpStopAtCodePoint )
    LPosFlags = set of LPosFlag

    // If PhysPos is not at a char bound, the bound to the  NextChar will be used. (Otherwise no adjustment)
    // return alternative coordinates
    // Return the logXPos of the EOL / -1 on a wrapped line
    // Physical distance of returned-ViewedPos.X from begin of LogPos
    TViewedXYInfoFlag = ( vifAdjustLogXYToNextChar , vifReturnPhysXY , vifReturnLogXY , vifReturnLogEOL , vifReturnPhysOffset )
    TViewedXYInfoFlags = set of TViewedXYInfoFlag

    TViewedXYInfo = record:
        CorrectedViewedXY : TViewedPoint
        // if before/after the last char (allowd caret pos) of a subline, then moved into range
        PhysXY : TPhysPoint
        LogicalXY : TLogCaretPoint
        PhysBoundOffset : Integer
        // Columns to RIGHT(end)-phisical bound of current glyp (negative offset)
        LogEOLPos : Integer
        // Last Logical Pos in full-line (ByteLength + 1)
        FirstViewedX : IntPos
        // First Column in wich caret can be placed on the current subline

    { TSynEditStrings }

    TSynEditStrings = class ( TLazEditStringsBase ):
        private
        FSenderUpdateCount : Integer
        FLogPhysConvertor : TSynLogicalPhysicalConvertor
        FLogPhysConvertorTmp : TSynLogicalPhysicalConvertor
        // used by none buffered lines
        protected
        function GetIsUtf8 : Boolean; virtual; abstract;
        procedure SetIsUtf8 ( const AValue : Boolean ); virtual; abstract;
        function GetExpandedString ( Index : integer ) : string; virtual; abstract;
        function GetLengthOfLongestLine : integer; virtual; abstract;
        procedure SetTextStr ( const Value : string ); override;
        function GetTextChangeStamp : int64; virtual; abstract;
        function GetViewChangeStamp : int64; virtual;
        function GetViewedCount : Integer; virtual;
        function GetViewedLines ( Index : integer ) : string; virtual;
        function GetIsInEditAction : Boolean; virtual; abstract;
        procedure IncIsInEditAction; virtual; abstract;
        procedure DecIsInEditAction; virtual; abstract;
        function GetUndoList : TSynEditUndoList; virtual; abstract;
        function GetRedoList : TSynEditUndoList; virtual; abstract;
        function GetCurUndoList : TSynEditUndoList; virtual; abstract;
        procedure SetIsUndoing ( const AValue : Boolean ); virtual; abstract;
        function GetIsUndoing : Boolean; virtual; abstract;
        procedure SetIsRedoing ( const AValue : Boolean ); virtual; abstract;
        function GetIsRedoing : Boolean; virtual; abstract;
        procedure IgnoreSendNotification ( AReason : TSynEditNotifyReason ; ReEnable : Boolean ); virtual; abstract;
        procedure SetUpdateState ( Updating : Boolean ); override;
        procedure SetUpdateState ( Updating : Boolean ; Sender : TObject ); virtual; abstract;
        procedure DoGetPhysicalCharWidths ( Line : PChar ; LineLen , Index : Integer ; PWidths : PPhysicalCharWidth ); virtual; abstract;
        procedure InternalGetInfoForViewedXY ( AViewedXY : TViewedPoint ; AFlags : TViewedXYInfoFlags ; out AViewedXYInfo : TViewedXYInfo ; ALogPhysConvertor : TSynLogicalPhysicalConvertor ); virtual;
        function GetDisplayView : TLazSynDisplayView; virtual;
        public
        constructor Create
        destructor Destroy; override;
        procedure BeginUpdate ( Sender : TObject ); overload;
        procedure EndUpdate ( Sender : TObject ); overload;
        function IsUpdating : Boolean

        // Currently Lines are physical
        procedure DeleteLines ( Index , NumLines : integer ); virtual; abstract;
        procedure InsertLines ( Index , NumLines : integer ); virtual; abstract;
        procedure InsertStrings ( Index : integer ; NewStrings : TStrings ); virtual; abstract;
        procedure SendHighlightChanged ( aIndex , aCount : Integer ); override;
        procedure SendHighlightAttributeChanged; override;
        procedure SendHighlightRescanNeeded; override;
        procedure SendNotification ( AReason : TSynEditNotifyReason ; ASender : TSynEditStrings ; aIndex , aCount : Integer ); virtual; abstract; overload;
        procedure SendNotification ( AReason : TSynEditNotifyReason ; ASender : TSynEditStrings ; aIndex , aCount : Integer ; aBytePos : Integer ; aLen : Integer ; aTxt : String ); virtual; abstract; overload;
        procedure SendNotification ( AReason : TSynEditNotifyReason ; ASender : TObject ); virtual; abstract; overload;
        procedure FlushNotificationCache; virtual; abstract;
        public
        // Char bounds // 1 based (1 is the 1st char in the line)
        function LogicPosAddChars ( const ALine : String ; ALogicalPos , ACount : integer ; AFlags : LPosFlags = [ ] ) : Integer; virtual; abstract; overload;
        function LogicPosIsAtChar ( const ALine : String ; ALogicalPos : integer ; AFlags : LPosFlags = [ ] ) : Boolean; virtual; abstract;
        function LogicPosAdjustToChar ( const ALine : String ; ALogicalPos : integer ; AFlags : LPosFlags = [ ] ) : Integer; virtual; abstract; overload;
        // deprecated;
        function LogicPosAddChars ( const ALine : String ; ALogicalPos , ACount : integer ; AllowPastEOL : Boolean ) : Integer; overload;
        // deprecated;
        // CharWidths
        function LogicPosAdjustToChar ( const ALine : String ; ALogicalPos : integer ; ANext : Boolean ; AllowPastEOL : Boolean = False ) : Integer; overload;
        function GetPhysicalCharWidths ( Index : Integer ) : TPhysicalCharWidths
        function GetPhysicalCharWidths ( Line : PChar ; LineLen , Index : Integer ) : TPhysicalCharWidths
        procedure GetPhysicalCharWidths ( Index : Integer ; var AResult : TPhysicalCharWidths ; out ALen : Integer )
        // Byte to Char
        function LogicalToPhysicalPos ( const p : TPoint ) : TPoint
        //deprecated;
        // Char to Byte
        function LogicalToPhysicalCol ( const Line : String ; Index , LogicalPos : integer ) : integer; virtual;
        function PhysicalToLogicalPos ( const p : TPoint ) : TPoint
        //deprecated;
        function PhysicalToLogicalCol ( const Line : string ; Index , PhysicalPos : integer ) : integer; virtual;
        property LogPhysConvertor : TSynLogicalPhysicalConvertor read FLogPhysConvertor write FLogPhysConvertor

        function TextToViewIndex ( aTextIndex : TLineIdx ) : TLineIdx; virtual;
        function ViewToTextIndex ( aViewIndex : TLineIdx ) : TLineIdx; virtual;
        function AddVisibleOffsetToTextIndex ( aTextIndex : TLineIdx ; LineOffset : Integer ) : TLineIdx; virtual;
        function IsTextIdxVisible ( aTextIndex : TLineIdx ) : Boolean; virtual;
        procedure GetInfoForViewedXY ( AViewedXY : TViewedPoint ; AFlags : TViewedXYInfoFlags ; out AViewedXYInfo : TViewedXYInfo )
        // ViewedToPhysAndLog
        (* Convert between TextBuffer and ViewedText
       X/Y are all 1-based
    *)
        function ViewXYToTextXY ( APhysViewXY : TViewedPoint ) : TPhysPoint; virtual;
        function TextXYToViewXY ( APhysTextXY : TPhysPoint ) : TViewedPoint; virtual;
        public
        // Currently Lines are physical
        procedure EditInsert ( LogX , LogY : Integer ; AText : String ); virtual; abstract;
        function EditDelete ( LogX , LogY , ByteLen : Integer ) : String; virtual; abstract;
        function EditReplace ( LogX , LogY , ByteLen : Integer ; AText : String ) : String; virtual; abstract;
        procedure EditLineBreak ( LogX , LogY : Integer ); virtual; abstract;
        procedure EditLineJoin ( LogY : Integer ; FillText : String = '' ); virtual; abstract;
        procedure EditLinesInsert ( LogY , ACount : Integer ; AText : String = '' ); virtual; abstract;
        procedure EditLinesDelete ( LogY , ACount : Integer ); virtual; abstract;
        procedure EditUndo ( Item : TSynEditUndoItem ); virtual; abstract;
        (* IsInEditAction
       While in EditAction a "senrEditAction" event is triggerred, that contains
       more detailed line-count change info.
       Yet senrLineCount is also sent.
       IsInEditAction allows one to skip senrLineCount, that are sent as senrEditAction
       Currently used by FoldView
    *)
        procedure EditRedo ( Item : TSynEditUndoItem ); virtual; abstract;
        property IsInEditAction : Boolean read GetIsInEditAction
        // Todo: have individual event types instead
        property UndoList : TSynEditUndoList read GetUndoList
        property RedoList : TSynEditUndoList read GetRedoList
        property CurUndoList : TSynEditUndoList read GetCurUndoList
        // Re or Undo (Redo while undoing)
        property IsUndoing : Boolean read GetIsUndoing write SetIsUndoing
        property IsRedoing : Boolean read GetIsRedoing write SetIsRedoing
        public
        property TextChangeStamp : int64 read GetTextChangeStamp
        property ViewChangeStamp : int64 read GetViewChangeStamp
        // tabs-size, trailing-spaces, ...
        property ExpandedStrings [ Index : integer ] : string read GetExpandedString
        deprecated
        property LengthOfLongestLine : integer read GetLengthOfLongestLine
        property ViewedLines [ Index : integer ] : string read GetViewedLines
        property ViewedCount : Integer read GetViewedCount
        property IsUtf8 : Boolean read GetIsUtf8 write SetIsUtf8
        public
        property DisplayView : TLazSynDisplayView read GetDisplayView

    TSynTextViewsManager = class

    { TSynEditStringsLinked }

    TSynEditStringsLinked = class ( TSynEditStrings ):
        private
        FManager : TSynTextViewsManager
        fSynStrings : TSynEditStrings
        fSynStringsEditing , fSynStringsState , fSynStringsLogPos , fSynStringsPhys , fSynStringsXYMap , fSynStringsNotify : TSynEditStrings
        protected
        procedure SetSynStrings ( AValue : TSynEditStrings ); virtual;
        function GetIsUtf8 : Boolean; override;
        procedure SetIsUtf8 ( const AValue : Boolean ); override;
        function GetTextChangeStamp : int64; override;
        function GetViewChangeStamp : int64; override;
        function GetRange ( Index : Pointer ) : TLazEditLineItems; override;
        procedure PutRange ( Index : Pointer ; const ARange : TLazEditLineItems ); override;
        function GetViewedCount : Integer; override;
        function GetViewedLines ( Index : integer ) : string; override;
        function GetExpandedString ( Index : integer ) : string; override;
        function GetLengthOfLongestLine : integer; override;
        procedure IgnoreSendNotification ( AReason : TSynEditNotifyReason ; IncIgnore : Boolean ); override;
        function GetIsInEditAction : Boolean; override;
        procedure IncIsInEditAction; override;
        procedure DecIsInEditAction; override;
        function GetUndoList : TSynEditUndoList; override;
        function GetRedoList : TSynEditUndoList; override;
        function GetCurUndoList : TSynEditUndoList; override;
        procedure SetIsUndoing ( const AValue : Boolean ); override;
        function GetIsUndoing : Boolean; override;
        procedure SetIsRedoing ( const AValue : Boolean ); override;
        function GetIsRedoing : Boolean; override;
        protected
        function GetCount : integer; override;
        function GetCapacity : integer; override;
        procedure SetCapacity ( NewCapacity : integer ); override;
        function Get ( Index : integer ) : string; override;
        function GetObject ( Index : integer ) : TObject; override;
        procedure Put ( Index : integer ; const S : string ); override;
        procedure PutObject ( Index : integer ; AObject : TObject ); override;
        procedure SetUpdateState ( Updating : Boolean ; Sender : TObject ); override;
        procedure DoGetPhysicalCharWidths ( Line : PChar ; LineLen , Index : Integer ; PWidths : PPhysicalCharWidth ); override;
        procedure InternalGetInfoForViewedXY ( AViewedXY : TViewedPoint ; AFlags : TViewedXYInfoFlags ; out AViewedXYInfo : TViewedXYInfo ; ALogPhysConvertor : TSynLogicalPhysicalConvertor ); override;
        function GetDisplayView : TLazSynDisplayView; override;
        procedure AddGenericHandler ( AReason : TSynEditNotifyReason ; AHandler : TMethod )
        procedure RemoveGenericHandler ( AReason : TSynEditNotifyReason ; AHandler : TMethod )

        procedure SetManager ( AManager : TSynTextViewsManager ); virtual;
        property Manager : TSynTextViewsManager read FManager
        public
        function Add ( const S : string ) : integer; override;
        procedure AddStrings ( AStrings : TStrings ); override;
        procedure Clear; override;
        procedure Delete ( Index : integer ); override;
        procedure DeleteLines ( Index , NumLines : integer ); override;
        procedure Insert ( Index : integer ; const S : string ); override;
        procedure InsertLines ( Index , NumLines : integer ); override;
        procedure InsertStrings ( Index : integer ; NewStrings : TStrings ); override;
        // experimental
        function GetPChar ( ALineIndex : Integer ; out ALen : Integer ) : PChar; override;
        procedure SendNotification ( AReason : TSynEditNotifyReason ; ASender : TSynEditStrings ; aIndex , aCount : Integer ); override; overload;
        procedure SendNotification ( AReason : TSynEditNotifyReason ; ASender : TSynEditStrings ; aIndex , aCount : Integer ; aBytePos : Integer ; aLen : Integer ; aTxt : String ); override; overload;
        procedure SendNotification ( AReason : TSynEditNotifyReason ; ASender : TObject ); override; overload;
        procedure FlushNotificationCache; override;
        procedure AddModifiedHandler ( AReason : TSynEditNotifyReason ; AHandler : TStringListLinesModifiedEvent )
        procedure AddChangeHandler ( AReason : TSynEditNotifyReason ; AHandler : TStringListLineCountEvent )
        procedure AddNotifyHandler ( AReason : TSynEditNotifyReason ; AHandler : TNotifyEvent )

        procedure RemoveModifiedHandler ( AReason : TSynEditNotifyReason ; AHandler : TStringListLinesModifiedEvent )
        procedure RemoveChangeHandler ( AReason : TSynEditNotifyReason ; AHandler : TStringListLineCountEvent )
        procedure RemoveNotifyHandler ( AReason : TSynEditNotifyReason ; AHandler : TNotifyEvent )

        procedure AddEditHandler ( AHandler : TStringListLineEditEvent )
        procedure RemoveEditHandler ( AHandler : TStringListLineEditEvent )

        procedure RemoveHanlders ( AOwner : TObject ); deprecated 'Use "RemoveHandlers" / Will be removed in 4.99';
        procedure RemoveHandlers ( AOwner : TObject )

        //function GetPhysicalCharWidths(Line: PChar; LineLen, Index: Integer): TPhysicalCharWidths; override;
        property NextLines : TSynEditStrings read fSynStrings write SetSynStrings
        public
        // Char bounds // 1 based (1 is the 1st char in the line)
        function LogicPosAddChars ( const ALine : String ; ALogicalPos , ACount : integer ; AFlags : LPosFlags = [ ] ) : Integer; override; overload;
        function LogicPosIsAtChar ( const ALine : String ; ALogicalPos : integer ; AFlags : LPosFlags = [ ] ) : Boolean; override;
        function LogicPosAdjustToChar ( const ALine : String ; ALogicalPos : integer ; AFlags : LPosFlags = [ ] ) : Integer; override; overload;
        function TextToViewIndex ( aTextIndex : TLineIdx ) : TLineIdx; override;
        function ViewToTextIndex ( aViewIndex : TLineIdx ) : TLineIdx; override;
        function AddVisibleOffsetToTextIndex ( aTextIndex : TLineIdx ; LineOffset : Integer ) : TLineIdx; override;
        // ViewedToPhysAndLog
        (* Convert between TextBuffer and ViewedText
       X/Y are all 1-based
    *)
        function IsTextIdxVisible ( aTextIndex : TLineIdx ) : Boolean; override;
        function ViewXYToTextXY ( APhysViewXY : TViewedPoint ) : TPhysPoint; override;
        function TextXYToViewXY ( APhysTextXY : TPhysPoint ) : TViewedPoint; override;
        public
        // LogX, LogY are 1-based
        procedure EditInsert ( LogX , LogY : Integer ; AText : String ); override;
        function EditDelete ( LogX , LogY , ByteLen : Integer ) : String; override;
        function EditReplace ( LogX , LogY , ByteLen : Integer ; AText : String ) : String; override;
        procedure EditLineBreak ( LogX , LogY : Integer ); override;
        procedure EditLineJoin ( LogY : Integer ; FillText : String = '' ); override;
        procedure EditLinesInsert ( LogY , ACount : Integer ; AText : String = '' ); override;
        procedure EditLinesDelete ( LogY , ACount : Integer ); override;
        procedure EditUndo ( Item : TSynEditUndoItem ); override;
        procedure EditRedo ( Item : TSynEditUndoItem ); override;

    TSynEditStringListBase = class ( TSynEditStrings ):
        protected
        procedure AddManagedHandler ( AReason : TSynEditNotifyReason ; AHandler : TMethod ); virtual; abstract;
        procedure RemoveManagedHandler ( AReason : TSynEditNotifyReason ; AHandler : TMethod ); virtual; abstract;
        procedure RemoveManagedHandlers ( AOwner : TObject ); virtual; abstract;

    { TSynTextViewsManager }

    TSynEditStringsLinkedClass = class of TSynEditStringsLinked

    TSynTextViewsManager = class:
        private
        FTextViewsList : TList
        FTextBuffer : TSynEditStringListBase
        FTopViewChangedCallback : TNotifyEvent
        FNotifyLists : Array [ TSynEditNotifyReason ] of TMethodList
        function GetSynTextView ( Index : integer ) : TSynEditStringsLinked
        function GetSynTextViewByClass ( Index : TSynEditStringsLinkedClass ) : TSynEditStringsLinked
        procedure SetTextBuffer ( AValue : TSynEditStringListBase )
        protected
        procedure AddGenericHandler ( AReason : TSynEditNotifyReason ; AHandler : TMethod )
        procedure RemoveGenericHandler ( AReason : TSynEditNotifyReason ; AHandler : TMethod )
        procedure RemoveHandlers ( AOwner : TObject )
        property TextBuffer : TSynEditStringListBase read FTextBuffer write SetTextBuffer
        public
        constructor Create ( ATextBuffer : TSynEditStringListBase ; ATopViewChangedCallback : TNotifyEvent )
        destructor Destroy; override;
        procedure ReconnectViews

        Procedure AddTextView ( aTextView : TSynEditStringsLinked ; AsFirst : Boolean = False )
        Procedure AddTextView ( aTextView : TSynEditStringsLinked ; AIndex : Integer )
        Procedure AddTextView ( aTextView : TSynEditStringsLinked ; AnAfter : TSynEditStringsLinked )
        Procedure RemoveSynTextView ( aTextView : TSynEditStringsLinked ; aDestroy : Boolean = False )
        function IndexOf ( aTextView : TSynEditStringsLinked ) : integer
        function Count : Integer
        property SynTextView [ Index : integer ] : TSynEditStringsLinked read GetSynTextView
        property SynTextViewByClass [ Index : TSynEditStringsLinkedClass ] : TSynEditStringsLinked read GetSynTextViewByClass

implementation

{ TLazSynDisplayViewEx }

procedure TLazSynDisplayViewEx . SetCurrentTokenLine ( AValue : TLineIdx ):
    {$IFDEF SynAssert}
    if not Initialized then:
        raise Exception . Create ( 'uninitialized SetCurrentTokenLine' )
    {$ENDIF}
    FCurrentTokenLine := AValue

constructor TLazSynDisplayViewEx . Create:
    inherited Create
    FInitialized := False

procedure TLazSynDisplayViewEx . InitHighlighterTokens ( AHighlighter : TLazEditCustomHighlighter ):
    {$IFDEF SynAssert}
    if FInitialized then:
        raise Exception . Create ( 'Nested InitHighlighterTokensForLine' )
    {$ENDIF}
    FCurrentTokenHighlighter := AHighlighter
    FCurrentTokenLine := - 1
    FInitialized := True
    inherited

procedure TLazSynDisplayViewEx . FinishHighlighterTokens:
    FCurrentTokenHighlighter := nil
    FInitialized := False
    inherited

{ TLazSynDisplayView }

constructor TLazSynDisplayView . Create:
    FNextView := nil

procedure TLazSynDisplayView . InitHighlighterTokens ( AHighlighter : TLazEditCustomHighlighter ):
    if assigned ( FNextView ) then:
        FNextView . InitHighlighterTokens ( AHighlighter )

procedure TLazSynDisplayView . SetHighlighterTokensLine ( ALine : TLineIdx ; out ARealLine : TLineIdx ; out ASubLineIdx , AStartBytePos , AStartPhysPos , ALineByteLen : Integer ):
    //AStartBytePos := 1;
    if assigned ( FNextView ) then:
        FNextView . SetHighlighterTokensLine ( ALine , ARealLine , ASubLineIdx , AStartBytePos , AStartPhysPos , ALineByteLen )

procedure TLazSynDisplayView . FinishHighlighterTokens:
    if assigned ( FNextView ) then:
        FNextView . FinishHighlighterTokens

function TLazSynDisplayView . GetNextHighlighterToken ( out ATokenInfo : TLazSynDisplayTokenInfo ) : Boolean:
    if assigned ( FNextView ) then:
        Result := FNextView . GetNextHighlighterToken ( ATokenInfo )
    else:
        Result := False

function TLazSynDisplayView . GetLinesCount : Integer:
    if assigned ( FNextView ) then:
        Result := FNextView . GetLinesCount
    else:
        Result := 0

function TLazSynDisplayView . GetDrawDividerInfo : TLazEditDividerDrawConfigSetting:
    if assigned ( FNextView ) then:
        Result := FNextView . GetDrawDividerInfo
    else:
        Result . Color := clNone

function TLazSynDisplayView . TextToViewIndex ( ATextIndex : TLineIdx ) : TLineRange:
    Result := NextView . TextToViewIndex ( ATextIndex )

function TLazSynDisplayView . ViewToTextIndex ( AViewIndex : TLineIdx ) : TLineIdx:
    Result := NextView . ViewToTextIndex ( AViewIndex )

function TLazSynDisplayView . ViewToTextIndexEx ( AViewIndex : TLineIdx ; out AViewRange : TLineRange ) : TLineIdx:
    Result := NextView . ViewToTextIndexEx ( AViewIndex , AViewRange )

{ TSynLogicalPhysicalConvertor }

procedure TSynLogicalPhysicalConvertor . PrepareWidthsForLine ( AIndex : Integer ; AForce : Boolean ):
    var
        LineLen : Integer
        Line : PChar
        //const dbg_cnt: integer = 0;
    if ( not AForce ) and ( FCurrentLine = AIndex ) and ( FLines . TextChangeStamp = FTextChangeStamp ) and ( FLines . ViewChangeStamp = FViewChangeStamp ) then:
        //debugln(['**************** RE-USING widths: ', AIndex,' (',dbgs(Pointer(self)),')']);
        //dbg_cnt := dbg_cnt + 1;
        exit

    if ( AIndex < 0 ) or ( AIndex >= FLines . Count ) then:
        FCurrentLine := - 1
        FCurrentWidthsLen := 0
        FViewChangeStamp := FLines . ViewChangeStamp
        FTextChangeStamp := FLines . TextChangeStamp
        exit

    Line := FLines . GetPChar ( AIndex , LineLen )
    if LineLen > FCurrentWidthsAlloc then:
        //debugln(['**************** COMPUTING widths (grow): ', AIndex,' (',dbgs(Pointer(self)),') old-alloc=', FCurrentWidthsAlloc, '  new-len=',LineLen]);
        SetLength ( FCurrentWidths , LineLen )
        FCurrentWidthsAlloc := LineLen
        FCurrentWidthsShrinkCnt := 0
    else if FCurrentWidthsAlloc > Max ( Max ( LineLen , FCurrentWidthsLen ) * 4 , SYN_LP_MIN_ALLOC ) then:
        //debugln(['**************** COMPUTING widths (shrink): ', AIndex,' (',dbgs(Pointer(self)),') old-alloc=', FCurrentWidthsAlloc, '  new-len=',LineLen]);
        inc ( FCurrentWidthsShrinkCnt )
        if FCurrentWidthsShrinkCnt > 20 then:
            FCurrentWidthsAlloc := Max ( Max ( LineLen , FCurrentWidthsLen ) , SYN_LP_MIN_ALLOC )
            SetLength ( FCurrentWidths , FCurrentWidthsAlloc )
        //end
        //else begin
        //  debugln(['**************** COMPUTING widths: ', AIndex,' (',dbgs(Pointer(self)),') alloc=',FCurrentWidthsAlloc]);
    //debugln(['**************** NEW for index:: ', AIndex,' (',dbgs(Pointer(self)),') after index: ', FCurrentLine, ' used ', dbg_cnt,' times // old-alloc=', FCurrentWidthsAlloc, '  new-len=',LineLen, '  viewchg:',dbgs(not(FViewChangeStamp=FLines.ViewChangeStamp)),' txtchg:',dbgs(not(FTextChangeStamp=FLines.TextChangeStamp))]); dbg_cnt := 0;

    FCurrentWidthsLen := LineLen
    if LineLen > 0 then:
        FLines . DoGetPhysicalCharWidths ( Line , LineLen , AIndex , @ FCurrentWidths [ 0 ] )
    FViewChangeStamp := FLines . ViewChangeStamp
    FTextChangeStamp := FLines . TextChangeStamp
    FCurrentLine := AIndex

procedure TSynLogicalPhysicalConvertor . SetCurrentLine ( AValue : Integer ):
    PrepareWidthsForLine ( AValue )

function TSynLogicalPhysicalConvertor . GetCurrentWidths : PPhysicalCharWidth:
    if FCurrentWidthsLen > 0 then:
        Result := @ FCurrentWidths [ 0 ]
    else:
        Result := nil

function TSynLogicalPhysicalConvertor . GetCurrentLine : Integer:
    if ( FLines . TextChangeStamp = FTextChangeStamp ) and ( FLines . ViewChangeStamp = FViewChangeStamp ) then:
        Result := FCurrentLine
    else:
        Result := - 1

procedure TSynLogicalPhysicalConvertor . SetWidthsForLine ( AIndex : Integer ; ANewWidths : TPhysicalCharWidths ):
    FCurrentWidths := ANewWidths
    FCurrentWidthsLen := length ( ANewWidths )
    FCurrentWidthsAlloc := FCurrentWidthsLen
    FCurrentLine := AIndex

    FViewChangeStamp := FLines . ViewChangeStamp
    FTextChangeStamp := FLines . TextChangeStamp

constructor TSynLogicalPhysicalConvertor . Create ( ALines : TSynEditStrings ):
    FLines := ALines
    FCurrentLine := - 1
    FCurrentWidths := nil
    FCurrentWidthsLen := 0
    FCurrentWidthsAlloc := 0

destructor TSynLogicalPhysicalConvertor . Destroy:
    SetLength ( FCurrentWidths , 0 )
    inherited Destroy

function TSynLogicalPhysicalConvertor . PhysicalToLogical ( AIndex , AColumn : Integer ) : Integer:
    var
        ColOffs : Integer
    Result := PhysicalToLogical ( AIndex , AColumn , ColOffs )

function TSynLogicalPhysicalConvertor . PhysicalToLogical ( AIndex , AColumn : Integer ; out AColOffset : Integer ; ACharSide : TSynPhysCharSide ; AFlags : TSynLogPhysFlags ) : Integer:
    var
        BytePos , ScreenPos , ScreenPosOld : integer
        RtlPos , RtlScreen : Integer
    FAdjustedPhysToLogOrigin := AColumn
    FUnAdjustedPhysToLogResult := AColumn
    FUnAdjustedPhysToLogColOffs := 0
    AColOffset := 0

    {$IFnDEF WithOutSynBiDi}
    if ( AColumn = 0 ) or ( ( AColumn = 1 ) and ( ACharSide in [ cspLeft , cspFollowLtr ] ) ) then:
        exit ( AColumn )
    {$ELSE}
    if ( AColumn = 0 ) or ( AColumn = 1 ) then:
        exit ( AColumn )
    {$ENDIF}

    PrepareWidthsForLine ( AIndex )

    ScreenPos := 1
    BytePos := 0
    {$IFnDEF WithOutSynBiDi }
    while BytePos < FCurrentWidthsLen do:
        if ( ( FCurrentWidths [ BytePos ] and PCWMask ) = 0 ) then:
            inc ( BytePos )
            continue

        // currently Ltr
        if ( ScreenPos = AColumn ) and ( ACharSide in [ cspLeft , cspFollowLtr ] ) then:
            AColOffset := 0
            FUnAdjustedPhysToLogResult := BytePos + 1
            exit ( BytePos + 1 )

        (* Inner RTL Loop *)
        If ( ( FCurrentWidths [ BytePos ] and PCWFlagRTL ) <> 0 ) then:
            RtlPos := BytePos
            RtlScreen := 0
            while ( RtlPos < FCurrentWidthsLen ) do:
                if ( ( FCurrentWidths [ RtlPos ] and PCWMask ) = 0 ) then:
                    inc ( RtlPos )
                    continue
                If ( ( FCurrentWidths [ RtlPos ] and PCWFlagRTL ) = 0 ) then:
                    break

                RtlScreen := RtlScreen + ( FCurrentWidths [ RtlPos ] and PCWMask )
                inc ( RtlPos )

            // RtlScreen is now the screen width of the RTL run
            ScreenPos := ScreenPos + RtlScreen
            if ( ScreenPos = AColumn ) and ( ACharSide in [ cspLeft , cspFollowRtl ] ) then:
                AColOffset := 0
                FUnAdjustedPhysToLogResult := BytePos + 1
                exit ( BytePos + 1 )
            else if ScreenPos > AColumn then:
                // Search in RTL
                while BytePos < FCurrentWidthsLen do:
                    if ( ( FCurrentWidths [ BytePos ] and PCWMask ) = 0 ) then:
                        inc ( BytePos )
                        continue

                    ScreenPosOld := ScreenPos
                    ScreenPos := ScreenPos - ( FCurrentWidths [ BytePos ] and PCWMask )
                    inc ( BytePos )

                    if ( ScreenPos < AColumn ) then:
                        AColOffset := ScreenPosOld - AColumn
                        FUnAdjustedPhysToLogResult := BytePos
                        FUnAdjustedPhysToLogColOffs := AColOffset
                        if ( AColOffset <> 0 ) then:
                            if lpfAdjustToCharBegin in AFlags then:
                                FAdjustedPhysToLogOrigin := ScreenPosOld
                                AColOffset := 0
                            else if lpfAdjustToNextChar in AFlags then:
                                FAdjustedPhysToLogOrigin := ScreenPos
                                AColOffset := 0
                                while ( BytePos < FCurrentWidthsLen ) and ( ( FCurrentWidths [ BytePos ] and PCWMask ) = 0 ) do:
                                    inc ( BytePos )
                                inc ( BytePos )
                        exit ( BytePos )

                if ( ScreenPos = AColumn ) then:
                    AColOffset := 0
                    FUnAdjustedPhysToLogResult := BytePos + 1
                    exit ( BytePos + 1 )

                // past EOL, line ends with RTL
                break
                // Leave the outer loop

            // Cuntinue in LTR
            BytePos := RtlPos
            assert ( BytePos <= FCurrentWidthsLen , 'BytePos <= FCurrentWidthsLen' )
            if BytePos >= FCurrentWidthsLen then:
                break
            // Leave the outer loop
        (* Inner RTL Loop END *)

        ScreenPosOld := ScreenPos
        ScreenPos := ScreenPos + ( FCurrentWidths [ BytePos ] and PCWMask )
        inc ( BytePos )

        if ScreenPos > AColumn then:
            AColOffset := AColumn - ScreenPosOld
            FUnAdjustedPhysToLogResult := BytePos
            FUnAdjustedPhysToLogColOffs := AColOffset
            if ( AColOffset <> 0 ) then:
                if lpfAdjustToCharBegin in AFlags then:
                    FAdjustedPhysToLogOrigin := ScreenPosOld
                    AColOffset := 0
                else if lpfAdjustToNextChar in AFlags then:
                    FAdjustedPhysToLogOrigin := ScreenPos
                    AColOffset := 0
                    while ( BytePos < FCurrentWidthsLen ) and ( ( FCurrentWidths [ BytePos ] and PCWMask ) = 0 ) do:
                        inc ( BytePos )
                    inc ( BytePos )
            exit ( BytePos )
    {$ELSE}
    while BytePos < FCurrentWidthsLen do:
        ScreenPosOld := ScreenPos
        ScreenPos := ScreenPos + ( FCurrentWidths [ BytePos ] and PCWMask )
        inc ( BytePos )
        if ScreenPos > AColumn then:
            AColOffset := AColumn - ScreenPosOld
            FUnAdjustedPhysToLogResult := BytePos
            FUnAdjustedPhysToLogColOffs := AColOffset
            if ( AColOffset <> 0 ) then:
                if lpfAdjustToCharBegin in AFlags then:
                    FAdjustedPhysToLogOrigin := ScreenPosOld
                    AColOffset := 0
                else if lpfAdjustToNextChar in AFlags then:
                    FAdjustedPhysToLogOrigin := ScreenPos
                    AColOffset := 0
                    while ( BytePos < FCurrentWidthsLen ) and ( ( FCurrentWidths [ BytePos ] and PCWMask ) = 0 ) do:
                        inc ( BytePos )
                    inc ( BytePos )
            exit ( BytePos )
    {$ENDIF}

    // Column at/past end of line
    AColOffset := 0
    Result := BytePos + 1 + AColumn - ScreenPos
    FUnAdjustedPhysToLogResult := Result

function TSynLogicalPhysicalConvertor . LogicalToPhysical ( AIndex , ABytePos : Integer ) : Integer:
    var
        ColOffs : Integer
    ColOffs := 0
    Result := LogicalToPhysical ( AIndex , ABytePos , ColOffs )

function TSynLogicalPhysicalConvertor . LogicalToPhysical ( AIndex , ABytePos : Integer ; var AColOffset : Integer ; ACharSide : TSynLogCharSide ; AFlags : TSynLogPhysFlags ) : Integer:
    var
        i : integer
        RtlLen : Integer
    Result := 0
    FAdjustedLogToPhysOrigin := ABytePos
    {$IFDEF AssertSynMemIndex}
    if ( ABytePos <= 0 ) then:
        raise Exception . Create ( Format ( 'Bad Bytpos for PhystoLogical BytePos=%d ColOffs= %d idx= %d' , [ ABytePos , AColOffset , AIndex ] ) )
    {$ENDIF}

    assert ( ABytePos > 0 , 'What uses abytepos = 0 ?' )
    {$IFnDEF WithOutSynBiDi}
    if ( ABytePos = 0 ) or ( ( ABytePos = 1 ) and ( AColOffset = 0 ) and ( ACharSide in [ cslBefore , cslFollowLtr ] ) ) then:
        exit ( ABytePos )
    {$ELSE}
    if ( ABytePos = 0 ) or ( ( ABytePos = 1 ) and ( AColOffset = 0 ) ) then:
        exit ( ABytePos )
    {$ENDIF}
    PrepareWidthsForLine ( AIndex )

    dec ( ABytePos )
    if ABytePos < FCurrentWidthsLen then:
        if ( FCurrentWidths [ ABytePos ] and PCWMask ) = 0 then:
            if lpfAdjustToCharBegin in AFlags then:
                while ( ABytePos > 0 ) and ( ( FCurrentWidths [ ABytePos ] and PCWMask ) = 0 ) do:
                    dec ( ABytePos )
            else if lpfAdjustToNextChar in AFlags then:
                while ( ABytePos < FCurrentWidthsLen ) and ( ( FCurrentWidths [ ABytePos ] and PCWMask ) = 0 ) do:
                    inc ( ABytePos )
            FAdjustedLogToPhysOrigin := ABytePos + 1
            assert ( ( FCurrentWidths [ ABytePos ] and PCWMask ) <> 0 , 'LogicalToPhysical at char' )
        if ABytePos < FCurrentWidthsLen then:
            AColOffset := Min ( AColOffset , ( FCurrentWidths [ ABytePos ] and PCWMask ) - 1 )
        Result := 1 + AColOffset

    if ABytePos >= FCurrentWidthsLen then:
        Result := 1 + ABytePos - FCurrentWidthsLen
        if Result > 1 then:
            ACharSide := cslAfter
        ABytePos := FCurrentWidthsLen
        AColOffset := 0

    RtlLen := 0
    for i := 0 to ABytePos - 1 do:
        if ( ( FCurrentWidths [ i ] and PCWMask ) = 0 ) then:
            continue
        {$IFnDEF WithOutSynBiDi}
        If ( ( FCurrentWidths [ i ] and PCWFlagRTL ) <> 0 ) then:
            RtlLen := RtlLen + ( FCurrentWidths [ i ] and PCWMask )
        else:
            Result := Result + RtlLen + ( FCurrentWidths [ i ] and PCWMask )
            RtlLen := 0
        {$ELSE}
        Result := Result + ( FCurrentWidths [ i ] and PCWMask )
        {$ENDIF}
    {$IFnDEF WithOutSynBiDi}

    // Next Char is Rtl
    // char is in the middle of the RTL run
    // may be before rtl run, but want to include entire run (1st log rtl-char is phys at other end)
    if ( ABytePos < FCurrentWidthsLen ) and ( ( FCurrentWidths [ ABytePos ] and PCWFlagRTL ) <> 0 ) and ( ( RtlLen > 0 ) or ( ACharSide in [ cslAfter , cslFollowRtl ] ) ) then:
        i := ABytePos
        // Add the remaining RTL chars
        while ( i < FCurrentWidthsLen ) and ( ( ( FCurrentWidths [ i ] and PCWFlagRTL ) <> 0 ) or ( ( FCurrentWidths [ i ] and PCWMask ) = 0 ) ) do:
            Result := Result + ( FCurrentWidths [ i ] and PCWMask )
            inc ( i )
    // next char is LTR
    else if ( ABytePos > FCurrentWidthsLen ) or ( ACharSide in [ cslAfter , cslFollowLtr ] ) and ( ( ABytePos = FCurrentWidthsLen ) or ( ( ABytePos < FCurrentWidthsLen ) and ( ( FCurrentWidths [ ABytePos ] and PCWFlagRTL ) = 0 ) ) ) then:
        Result := Result + RtlLen
    {$ENDIF}

{ TSynEditStrings }

constructor TSynEditStrings . Create:
    FLogPhysConvertor := TSynLogicalPhysicalConvertor . Create ( self )
    FLogPhysConvertorTmp := TSynLogicalPhysicalConvertor . Create ( self )
    inherited Create
    IsUtf8 := True

destructor TSynEditStrings . Destroy:
    FreeAndNil ( FLogPhysConvertor )
    FreeAndNil ( FLogPhysConvertorTmp )
    inherited Destroy

procedure TSynEditStrings . BeginUpdate ( Sender : TObject ):
    if FSenderUpdateCount = 0 then:
        SetUpdateState ( true , Sender )
    inc ( FSenderUpdateCount )

procedure TSynEditStrings . EndUpdate ( Sender : TObject ):
    If FSenderUpdateCount > 0 then:
        Dec ( FSenderUpdateCount )
    if FSenderUpdateCount = 0 then:
        SetUpdateState ( False , Sender )

function TSynEditStrings . IsUpdating : Boolean:
    Result := ( FSenderUpdateCount > 0 ) or ( UpdateCount > 0 )

procedure TSynEditStrings . SendHighlightChanged ( aIndex , aCount : Integer ):
    SendNotification ( senrHighlightChanged , Self , aIndex , aCount )

procedure TSynEditStrings . SendHighlightAttributeChanged:
    SendNotification ( senrHighlightAttribChanged , Self )

procedure TSynEditStrings . SendHighlightRescanNeeded:
    SendNotification ( senrHighlightRescanNeeded , Self )

function TSynEditStrings . LogicPosAddChars ( const ALine : String ; ALogicalPos , ACount : integer ; AllowPastEOL : Boolean ) : Integer:
    if AllowPastEOL then:
        Result := LogicPosAddChars ( ALine , ALogicalPos , ACount , [ lpAllowPastEol ] )
    else:
        Result := LogicPosAddChars ( ALine , ALogicalPos , ACount , [ ] )

function TSynEditStrings . LogicPosAdjustToChar ( const ALine : String ; ALogicalPos : integer ; ANext : Boolean ; AllowPastEOL : Boolean ) : Integer:
    var
        f : LPosFlags
    if AllowPastEOL then:
        f := [ lpAllowPastEol ]
    else:
        f := [ ]
    if ANext then:
        f := f + [ lpAdjustToNext ]
    Result := LogicPosAdjustToChar ( ALine , ALogicalPos , f )

function TSynEditStrings . GetPhysicalCharWidths ( Index : Integer ) : TPhysicalCharWidths:
    var
        s : PChar
        ALen : Integer
    s := GetPChar ( Index , ALen )
    Result := GetPhysicalCharWidths ( s , ALen , Index )

function TSynEditStrings . GetPhysicalCharWidths ( Line : PChar ; LineLen , Index : Integer ) : TPhysicalCharWidths:
    Result := nil
    if LineLen = 0 then:
        exit
    SetLength ( Result {%H-} , LineLen )
    DoGetPhysicalCharWidths ( Line , LineLen , Index , @ Result [ 0 ] )

procedure TSynEditStrings . GetPhysicalCharWidths ( Index : Integer ; var AResult : TPhysicalCharWidths ; out ALen : Integer ):
    var
        s : PChar
    s := GetPChar ( Index , ALen )
    if ALen = 0 then:
        exit
    if Length ( AResult ) < ALen then:
        SetLength ( AResult , ALen )
    DoGetPhysicalCharWidths ( s , ALen , Index , @ AResult [ 0 ] )

function TSynEditStrings . GetDisplayView : TLazSynDisplayView:
    Result := nil

function TSynEditStrings . GetViewedCount : Integer:
    Result := Count

function TSynEditStrings . GetViewedLines ( Index : integer ) : string:
    Result := Strings [ Index ]

procedure TSynEditStrings . SetTextStr ( const Value : string ):
    var
        StartPos : PChar
        p : PChar
        Last : PChar
        sl : TStringList
        s : string
    if Value = '' then:
        Clear
        exit
    BeginUpdate
    sl := TStringList . Create
    try:
        Clear
        p := PChar ( Value )
        StartPos := p
        Last := p + length ( Value )
        while p < Last do:
            if not ( p ^ in [ #10 , #13 ] ) then:
                inc ( p )
            else:
                SetLength ( s {%H-} , p - StartPos )
                if s <> '' then:
                    System . Move ( StartPos ^ , s [ 1 ] , length ( s ) )
                sl . Add ( s )
                if ( p [ 1 ] in [ #10 , #13 ] ) and ( p [ 1 ] <> p ^ ) then:
                    inc ( p )
                inc ( p )
                StartPos := p
        if StartPos < Last then:
            SetLength ( s , Last - StartPos )
            if s <> '' then:
                System . Move ( StartPos ^ , s [ 1 ] , length ( s ) )
            sl . Add ( s )
        AddStrings ( sl )
    finally:
        sl . Free
        EndUpdate

function TSynEditStrings . GetViewChangeStamp : int64:
    Result := 0

procedure TSynEditStrings . SetUpdateState ( Updating : Boolean ):
    // Update/check "FSenderUpdateCount", to avoid extra locking/unlocking
    if Updating then:
        BeginUpdate ( nil )
    else:
        EndUpdate ( nil )

procedure TSynEditStrings . InternalGetInfoForViewedXY ( AViewedXY : TViewedPoint ; AFlags : TViewedXYInfoFlags ; out AViewedXYInfo : TViewedXYInfo ; ALogPhysConvertor : TSynLogicalPhysicalConvertor ):
    var
        Offs : Integer
    AViewedXYInfo . CorrectedViewedXY := AViewedXY
    AViewedXYInfo . FirstViewedX := 1

    if AFlags * [ vifReturnPhysXY , vifReturnLogEOL ] <> [ ] then:
        AViewedXYInfo . PhysXY := AViewedXYInfo . CorrectedViewedXY

    if AFlags * [ vifReturnLogXY , vifReturnPhysOffset ] <> [ ] then:
        AViewedXYInfo . LogicalXY . y := AViewedXYInfo . PhysXY . y
        if vifAdjustLogXYToNextChar in AFlags then:
            AViewedXYInfo . LogicalXY . x := ALogPhysConvertor . PhysicalToLogical ( ToIdx ( AViewedXYInfo . PhysXY . y ) , AViewedXYInfo . PhysXY . x , Offs , cspDefault , [ lpfAdjustToNextChar ] )
        else:
            AViewedXYInfo . LogicalXY . x := ALogPhysConvertor . PhysicalToLogical ( ToIdx ( AViewedXYInfo . PhysXY . y ) , AViewedXYInfo . PhysXY . x , Offs , cspDefault , [ lpfAdjustToCharBegin ] )
        AViewedXYInfo . LogicalXY . Offs := ALogPhysConvertor . UnAdjustedPhysToLogColOffs
        AViewedXYInfo . PhysBoundOffset := AViewedXYInfo . PhysXY . x - ALogPhysConvertor . AdjustedPhysToLogOrigin

    if AFlags * [ vifReturnLogEOL ] <> [ ] then:
        AViewedXYInfo . LogEOLPos := ALogPhysConvertor . CurrentWidthsCount + 1

    // TODO wrap subline bounds

function TSynEditStrings . LogicalToPhysicalPos ( const p : TPoint ) : TPoint:
    Result := p
    Result . X := FLogPhysConvertor . LogicalToPhysical ( p . y - 1 , p . x )
    //  if Result.Y - 1 < Count then
    //    Result.X:=LogicalToPhysicalCol(self[Result.Y - 1], Result.Y, Result.X);

function TSynEditStrings . LogicalToPhysicalCol ( const Line : String ; Index , LogicalPos : integer ) : integer:
    var
        CharWidths : TPhysicalCharWidths
    CharWidths := GetPhysicalCharWidths ( Pchar ( Line ) , length ( Line ) , Index )

    FLogPhysConvertorTmp . SetWidthsForLine ( - 9 , CharWidths )
    Result := FLogPhysConvertorTmp . LogicalToPhysical ( - 9 , LogicalPos )

function TSynEditStrings . PhysicalToLogicalPos ( const p : TPoint ) : TPoint:
    Result := p
    Result . X := FLogPhysConvertor . PhysicalToLogical ( p . y - 1 , p . x )
    //  if (Result.Y>=1) and (Result.Y <= Count) then
    //    Result.X:=PhysicalToLogicalCol(self[Result.Y - 1], Result.Y - 1, Result.X);

function TSynEditStrings . PhysicalToLogicalCol ( const Line : string ; Index , PhysicalPos : integer ) : integer:
    var
        CharWidths : TPhysicalCharWidths
    CharWidths := GetPhysicalCharWidths ( PChar ( Line ) , length ( Line ) , Index )

    FLogPhysConvertorTmp . SetWidthsForLine ( - 9 , CharWidths )
    Result := FLogPhysConvertorTmp . PhysicalToLogical ( - 9 , PhysicalPos )

function TSynEditStrings . TextToViewIndex ( aTextIndex : TLineIdx ) : TLineIdx:
    Result := aTextIndex

function TSynEditStrings . ViewToTextIndex ( aViewIndex : TLineIdx ) : TLineIdx:
    Result := aViewIndex

function TSynEditStrings . AddVisibleOffsetToTextIndex ( aTextIndex : TLineIdx ; LineOffset : Integer ) : TLineIdx:
    Result := aTextIndex + LineOffset

function TSynEditStrings . IsTextIdxVisible ( aTextIndex : TLineIdx ) : Boolean:
    Result := True

procedure TSynEditStrings . GetInfoForViewedXY ( AViewedXY : TViewedPoint ; AFlags : TViewedXYInfoFlags ; out AViewedXYInfo : TViewedXYInfo ):
    InternalGetInfoForViewedXY ( AViewedXY , AFlags , AViewedXYInfo , LogPhysConvertor )

function TSynEditStrings . ViewXYToTextXY ( APhysViewXY : TViewedPoint ) : TPhysPoint:
    Result := APhysViewXY

function TSynEditStrings . TextXYToViewXY ( APhysTextXY : TPhysPoint ) : TViewedPoint:
    Result := APhysTextXY

{ TSynEditStringsLinked }

function TSynEditStringsLinked . Add ( const S : string ) : integer:
    Result := fSynStrings . Add ( S )

procedure TSynEditStringsLinked . AddStrings ( AStrings : TStrings ):
    fSynStrings . AddStrings ( AStrings )

procedure TSynEditStringsLinked . Clear:
    fSynStrings . Clear

procedure TSynEditStringsLinked . Delete ( Index : integer ):
    fSynStrings . Delete ( Index )

procedure TSynEditStringsLinked . DeleteLines ( Index , NumLines : integer ):
    fSynStrings . DeleteLines ( Index , NumLines )

procedure TSynEditStringsLinked . Insert ( Index : integer ; const S : string ):
    fSynStrings . Insert ( Index , S )

procedure TSynEditStringsLinked . InsertLines ( Index , NumLines : integer ):
    fSynStrings . InsertLines ( Index , NumLines )

procedure TSynEditStringsLinked . InsertStrings ( Index : integer ; NewStrings : TStrings ):
    fSynStrings . InsertStrings ( Index , NewStrings )

function TSynEditStringsLinked . GetPChar ( ALineIndex : Integer ; out ALen : Integer ) : PChar:
    Result := fSynStrings . GetPChar ( ALineIndex , ALen )

procedure TSynEditStringsLinked . SetIsUndoing ( const AValue : Boolean ):
    fSynStringsState . IsUndoing := AValue

function TSynEditStringsLinked . GetIsUndoing : Boolean:
    Result := fSynStringsState . IsUndoing

procedure TSynEditStringsLinked . SetIsRedoing ( const AValue : Boolean ):
    fSynStringsState . IsRedoing := AValue

function TSynEditStringsLinked . GetIsRedoing : Boolean:
    Result := fSynStringsState . IsRedoing

procedure TSynEditStringsLinked . SetSynStrings ( AValue : TSynEditStrings ):
    fSynStrings := AValue

    if fSynStrings = nil then:
        fSynStringsEditing := fSynStrings
        fSynStringsState := fSynStrings
        fSynStringsLogPos := fSynStrings
        fSynStringsXYMap := fSynStrings
        fSynStringsNotify := fSynStrings

        exit

    // Fast forward some methods
    if ( TMethod ( @ fSynStrings . EditInsert ) . Code = Pointer ( @ TSynEditStringsLinked . EditInsert ) ) and ( TMethod ( @ fSynStrings . EditDelete ) . Code = Pointer ( @ TSynEditStringsLinked . EditDelete ) ) and ( TMethod ( @ fSynStrings . EditReplace ) . Code = Pointer ( @ TSynEditStringsLinked . EditReplace ) ) and ( TMethod ( @ fSynStrings . EditLineBreak ) . Code = Pointer ( @ TSynEditStringsLinked . EditLineBreak ) ) and ( TMethod ( @ fSynStrings . EditLineJoin ) . Code = Pointer ( @ TSynEditStringsLinked . EditLineJoin ) ) and ( TMethod ( @ fSynStrings . EditLinesInsert ) . Code = Pointer ( @ TSynEditStringsLinked . EditLinesInsert ) ) and ( TMethod ( @ fSynStrings . EditLinesDelete ) . Code = Pointer ( @ TSynEditStringsLinked . EditLinesDelete ) ) and ( TMethod ( @ fSynStrings . EditUndo ) . Code = Pointer ( @ TSynEditStringsLinked . EditUndo ) ) and ( TMethod ( @ fSynStrings . EditRedo ) . Code = Pointer ( @ TSynEditStringsLinked . EditRedo ) ) then:
        fSynStringsEditing := TSynEditStringsLinked ( fSynStrings ) . fSynStringsEditing
    // forward directly to next view with edit actions
    else:
        fSynStringsEditing := fSynStrings

    // Methods that are usually only implemented by the real text-buffer
    // ...Range / GetCount => may get groups of their own
    if ( TMethod ( @ fSynStrings . GetIsInEditAction ) . Code = Pointer ( @ TSynEditStringsLinked . GetIsInEditAction ) ) and ( TMethod ( @ fSynStrings . IncIsInEditAction ) . Code = Pointer ( @ TSynEditStringsLinked . IncIsInEditAction ) ) and ( TMethod ( @ fSynStrings . DecIsInEditAction ) . Code = Pointer ( @ TSynEditStringsLinked . DecIsInEditAction ) ) and ( TMethod ( @ fSynStrings . GetTextChangeStamp ) . Code = Pointer ( @ TSynEditStringsLinked . GetTextChangeStamp ) ) and ( TMethod ( @ fSynStrings . GetUndoList ) . Code = Pointer ( @ TSynEditStringsLinked . GetUndoList ) ) and ( TMethod ( @ fSynStrings . GetRedoList ) . Code = Pointer ( @ TSynEditStringsLinked . GetRedoList ) ) and ( TMethod ( @ fSynStrings . GetCurUndoList ) . Code = Pointer ( @ TSynEditStringsLinked . GetCurUndoList ) ) and ( TMethod ( @ fSynStrings . SetIsUndoing ) . Code = Pointer ( @ TSynEditStringsLinked . SetIsUndoing ) ) and ( TMethod ( @ fSynStrings . GetIsUndoing ) . Code = Pointer ( @ TSynEditStringsLinked . GetIsUndoing ) ) and ( TMethod ( @ fSynStrings . SetIsRedoing ) . Code = Pointer ( @ TSynEditStringsLinked . SetIsRedoing ) ) and ( TMethod ( @ fSynStrings . GetIsRedoing ) . Code = Pointer ( @ TSynEditStringsLinked . GetIsRedoing ) ) and ( TMethod ( @ fSynStrings . SetUpdateState ) . Code = Pointer ( @ TSynEditStringsLinked . SetUpdateState ) ) and ( TMethod ( @ fSynStrings . GetRange ) . Code = Pointer ( @ TSynEditStringsLinked . GetRange ) ) and ( TMethod ( @ fSynStrings . PutRange ) . Code = Pointer ( @ TSynEditStringsLinked . PutRange ) ) and ( TMethod ( @ fSynStrings . GetCount ) . Code = Pointer ( @ TSynEditStringsLinked . GetCount ) ) then:
        fSynStringsState := TSynEditStringsLinked ( fSynStrings ) . fSynStringsState
    else:
        fSynStringsState := fSynStrings

    //    GetCount

    if ( TMethod ( @ fSynStrings . LogicPosAddChars ) . Code = Pointer ( @ TSynEditStringsLinked . LogicPosAddChars ) ) and ( TMethod ( @ fSynStrings . LogicPosIsAtChar ) . Code = Pointer ( @ TSynEditStringsLinked . LogicPosIsAtChar ) ) and ( TMethod ( @ fSynStrings . LogicPosAdjustToChar ) . Code = Pointer ( @ TSynEditStringsLinked . LogicPosAdjustToChar ) ) then:
        fSynStringsLogPos := TSynEditStringsLinked ( fSynStrings ) . fSynStringsLogPos
    else:
        fSynStringsLogPos := fSynStrings

    if ( TMethod ( @ fSynStrings . DoGetPhysicalCharWidths ) . Code = Pointer ( @ TSynEditStringsLinked . DoGetPhysicalCharWidths ) ) then:
        fSynStringsPhys := TSynEditStringsLinked ( fSynStrings ) . fSynStringsPhys
    else:
        fSynStringsPhys := fSynStrings

    if ( TMethod ( @ fSynStrings . ViewToTextIndex ) . Code = Pointer ( @ TSynEditStringsLinked . ViewToTextIndex ) ) and ( TMethod ( @ fSynStrings . TextToViewIndex ) . Code = Pointer ( @ TSynEditStringsLinked . TextToViewIndex ) ) and ( TMethod ( @ fSynStrings . ViewXYToTextXY ) . Code = Pointer ( @ TSynEditStringsLinked . ViewXYToTextXY ) ) and ( TMethod ( @ fSynStrings . TextXYToViewXY ) . Code = Pointer ( @ TSynEditStringsLinked . TextXYToViewXY ) ) then:
        fSynStringsXYMap := TSynEditStringsLinked ( fSynStrings ) . fSynStringsXYMap
    else:
        fSynStringsXYMap := fSynStrings

    //    GetCapacity
    //    SetCapacity
    //    Get
    //    GetObject
    //    Put
    //    PutObject

    if ( TMethod ( @ fSynStrings . IgnoreSendNotification ) . Code = Pointer ( @ TSynEditStringsLinked . IgnoreSendNotification ) ) and ( TMethod ( @ fSynStrings . SendNotification ) . Code = Pointer ( @ TSynEditStringsLinked . SendNotification ) ) and ( TMethod ( @ fSynStrings . SendNotification ) . Code = Pointer ( @ TSynEditStringsLinked . SendNotification ) ) and ( TMethod ( @ fSynStrings . SendNotification ) . Code = Pointer ( @ TSynEditStringsLinked . SendNotification ) ) and ( TMethod ( @ fSynStrings . FlushNotificationCache ) . Code = Pointer ( @ TSynEditStringsLinked . FlushNotificationCache ) ) then:
        fSynStringsNotify := TSynEditStringsLinked ( fSynStrings ) . fSynStringsNotify
    else:
        fSynStringsNotify := fSynStrings

function TSynEditStringsLinked . GetIsUtf8 : Boolean:
    Result := FSynStrings . IsUtf8

procedure TSynEditStringsLinked . SetIsUtf8 ( const AValue : Boolean ):
    if FSynStrings <> nil then:
        FSynStrings . IsUtf8 := AValue

function TSynEditStringsLinked . GetTextChangeStamp : int64:
    Result := fSynStringsState . GetTextChangeStamp

function TSynEditStringsLinked . GetViewChangeStamp : int64:
    Result := fSynStrings . GetViewChangeStamp

//Ranges
function TSynEditStringsLinked . GetRange ( Index : Pointer ) : TLazEditLineItems:
    Result := fSynStringsState . Ranges [ Index ]

procedure TSynEditStringsLinked . PutRange ( Index : Pointer ; const ARange : TLazEditLineItems ):
    fSynStringsState . Ranges [ Index ] := ARange

function TSynEditStringsLinked . GetViewedCount : Integer:
    Result := fSynStrings . ViewedCount

function TSynEditStringsLinked . GetViewedLines ( Index : integer ) : string:
    Result := fSynStrings . ViewedLines [ Index ]

function TSynEditStringsLinked . GetExpandedString ( Index : integer ) : string:
    Result := fSynStrings . GetExpandedString ( Index )

function TSynEditStringsLinked . GetLengthOfLongestLine : integer:
    Result := fSynStrings . GetLengthOfLongestLine

function TSynEditStringsLinked . GetRedoList : TSynEditUndoList:
    Result := fSynStringsState . GetRedoList

function TSynEditStringsLinked . GetUndoList : TSynEditUndoList:
    Result := fSynStringsState . GetUndoList

function TSynEditStringsLinked . GetCurUndoList : TSynEditUndoList:
    Result := fSynStringsState . GetCurUndoList

// Count
function TSynEditStringsLinked . GetCount : integer:
    Result := fSynStrings . Count

function TSynEditStringsLinked . GetCapacity : integer:
    Result := fSynStrings . Capacity

procedure TSynEditStringsLinked . SetCapacity ( NewCapacity : integer ):
    fSynStrings . Capacity := NewCapacity

function TSynEditStringsLinked . Get ( Index : integer ) : string:
    Result := fSynStrings . Get ( Index )

function TSynEditStringsLinked . GetObject ( Index : integer ) : TObject:
    Result := fSynStrings . GetObject ( Index )

procedure TSynEditStringsLinked . Put ( Index : integer ; const S : string ):
    fSynStrings . Put ( Index , S )

procedure TSynEditStringsLinked . PutObject ( Index : integer ; AObject : TObject ):
    fSynStrings . PutObject ( Index , AObject )

//function TSynEditStringsLinked.GetPhysicalCharWidths(Line: PChar; LineLen, Index: Integer): TPhysicalCharWidths;
//begin
//  Result := fSynStrings.GetPhysicalCharWidths(Line, LineLen, Index);
//end;

procedure TSynEditStringsLinked . SetUpdateState ( Updating : Boolean ; Sender : TObject ):
    // Update/check "FSenderUpdateCount" in linked lists too (avoid extra locking/unlocking)
    if Updating then:
        fSynStringsState . BeginUpdate ( Sender )
    else:
        fSynStringsState . EndUpdate ( Sender )

procedure TSynEditStringsLinked . DoGetPhysicalCharWidths ( Line : PChar ; LineLen , Index : Integer ; PWidths : PPhysicalCharWidth ):
    fSynStringsPhys . DoGetPhysicalCharWidths ( Line , LineLen , Index , PWidths )

procedure TSynEditStringsLinked . InternalGetInfoForViewedXY ( AViewedXY : TViewedPoint ; AFlags : TViewedXYInfoFlags ; out AViewedXYInfo : TViewedXYInfo ; ALogPhysConvertor : TSynLogicalPhysicalConvertor ):
    fSynStrings . InternalGetInfoForViewedXY ( AViewedXY , AFlags , AViewedXYInfo , ALogPhysConvertor )

function TSynEditStringsLinked . GetDisplayView : TLazSynDisplayView:
    Result := fSynStrings . GetDisplayView

procedure TSynEditStringsLinked . AddGenericHandler ( AReason : TSynEditNotifyReason ; AHandler : TMethod ):
    Manager . AddGenericHandler ( AReason , AHandler )

procedure TSynEditStringsLinked . RemoveGenericHandler ( AReason : TSynEditNotifyReason ; AHandler : TMethod ):
    Manager . RemoveGenericHandler ( AReason , AHandler )

procedure TSynEditStringsLinked . SetManager ( AManager : TSynTextViewsManager ):
    FManager := AManager

procedure TSynEditStringsLinked . EditInsert ( LogX , LogY : Integer ; AText : String ):
    fSynStringsEditing . EditInsert ( LogX , LogY , AText )

function TSynEditStringsLinked . EditDelete ( LogX , LogY , ByteLen : Integer ) : String:
    Result := fSynStringsEditing . EditDelete ( LogX , LogY , ByteLen )

function TSynEditStringsLinked . EditReplace ( LogX , LogY , ByteLen : Integer ; AText : String ) : String:
    Result := fSynStringsEditing . EditReplace ( LogX , LogY , ByteLen , AText )

procedure TSynEditStringsLinked . EditLineBreak ( LogX , LogY : Integer ):
    fSynStringsEditing . EditLineBreak ( LogX , LogY )

procedure TSynEditStringsLinked . EditLineJoin ( LogY : Integer ; FillText : String = '' ):
    fSynStringsEditing . EditLineJoin ( LogY , FillText )

procedure TSynEditStringsLinked . EditLinesInsert ( LogY , ACount : Integer ; AText : String = '' ):
    fSynStringsEditing . EditLinesInsert ( LogY , ACount , AText )

procedure TSynEditStringsLinked . EditLinesDelete ( LogY , ACount : Integer ):
    fSynStringsEditing . EditLinesDelete ( LogY , ACount )

procedure TSynEditStringsLinked . EditUndo ( Item : TSynEditUndoItem ):
    fSynStringsEditing . EditUndo ( Item )

procedure TSynEditStringsLinked . EditRedo ( Item : TSynEditUndoItem ):
    fSynStringsEditing . EditRedo ( Item )

procedure TSynEditStringsLinked . SendNotification ( AReason : TSynEditNotifyReason ; ASender : TSynEditStrings ; aIndex , aCount : Integer ):
    fSynStringsNotify . SendNotification ( AReason , ASender , aIndex , aCount )

procedure TSynEditStringsLinked . SendNotification ( AReason : TSynEditNotifyReason ; ASender : TSynEditStrings ; aIndex , aCount : Integer ; aBytePos : Integer ; aLen : Integer ; aTxt : String ):
    fSynStringsNotify . SendNotification ( AReason , ASender , aIndex , aCount , aBytePos , aLen , aTxt )

procedure TSynEditStringsLinked . SendNotification ( AReason : TSynEditNotifyReason ; ASender : TObject ):
    fSynStringsNotify . SendNotification ( AReason , ASender )

procedure TSynEditStringsLinked . FlushNotificationCache:
    fSynStringsNotify . FlushNotificationCache

procedure TSynEditStringsLinked . AddModifiedHandler ( AReason : TSynEditNotifyReason ; AHandler : TStringListLinesModifiedEvent ):
    assert ( AReason in [ senrLinesModified ] , 'AddModifiedHandler' )
    AddGenericHandler ( AReason , TMethod ( AHandler ) )

procedure TSynEditStringsLinked . AddChangeHandler ( AReason : TSynEditNotifyReason ; AHandler : TStringListLineCountEvent ):
    assert ( AReason in [ senrLineCount , senrLineChange , senrHighlightChanged , senrLineMappingChanged ] , 'AddChangeHandler' )
    AddGenericHandler ( AReason , TMethod ( AHandler ) )

procedure TSynEditStringsLinked . AddNotifyHandler ( AReason : TSynEditNotifyReason ; AHandler : TNotifyEvent ):
    assert ( AReason in [ senrCleared .. senrEndUndoRedo ] , 'AddNotifyHandler' )
    AddGenericHandler ( AReason , TMethod ( AHandler ) )

procedure TSynEditStringsLinked . RemoveModifiedHandler ( AReason : TSynEditNotifyReason ; AHandler : TStringListLinesModifiedEvent ):
    assert ( AReason in [ senrLinesModified ] , 'RemoveModifiedHandler' )
    RemoveGenericHandler ( AReason , TMethod ( AHandler ) )

procedure TSynEditStringsLinked . RemoveChangeHandler ( AReason : TSynEditNotifyReason ; AHandler : TStringListLineCountEvent ):
    assert ( AReason in [ senrLineCount , senrLineChange , senrHighlightChanged , senrLineMappingChanged ] , 'RemoveChangeHandler' )
    RemoveGenericHandler ( AReason , TMethod ( AHandler ) )

procedure TSynEditStringsLinked . RemoveNotifyHandler ( AReason : TSynEditNotifyReason ; AHandler : TNotifyEvent ):
    assert ( AReason in [ senrCleared .. senrEndUndoRedo ] , 'RemoveNotifyHandler' )
    RemoveGenericHandler ( AReason , TMethod ( AHandler ) )

procedure TSynEditStringsLinked . AddEditHandler ( AHandler : TStringListLineEditEvent ):
    AddGenericHandler ( senrEditAction , TMethod ( AHandler ) )

procedure TSynEditStringsLinked . RemoveEditHandler ( AHandler : TStringListLineEditEvent ):
    RemoveGenericHandler ( senrEditAction , TMethod ( AHandler ) )

procedure TSynEditStringsLinked . RemoveHanlders ( AOwner : TObject ):
    RemoveHandlers ( AOwner )

procedure TSynEditStringsLinked . RemoveHandlers ( AOwner : TObject ):
    Manager . RemoveHandlers ( AOwner )

function TSynEditStringsLinked . LogicPosAddChars ( const ALine : String ; ALogicalPos , ACount : integer ; AFlags : LPosFlags ) : Integer:
    Result := fSynStringsLogPos . LogicPosAddChars ( ALine , ALogicalPos , ACount , AFlags )

function TSynEditStringsLinked . LogicPosIsAtChar ( const ALine : String ; ALogicalPos : integer ; AFlags : LPosFlags ) : Boolean:
    Result := fSynStringsLogPos . LogicPosIsAtChar ( ALine , ALogicalPos , AFlags )

function TSynEditStringsLinked . LogicPosAdjustToChar ( const ALine : String ; ALogicalPos : integer ; AFlags : LPosFlags ) : Integer:
    Result := fSynStringsLogPos . LogicPosAdjustToChar ( ALine , ALogicalPos , AFlags )

function TSynEditStringsLinked . TextToViewIndex ( aTextIndex : TLineIdx ) : TLineIdx:
    Result := fSynStringsXYMap . TextToViewIndex ( aTextIndex )

function TSynEditStringsLinked . ViewToTextIndex ( aViewIndex : TLineIdx ) : TLineIdx:
    Result := fSynStringsXYMap . ViewToTextIndex ( aViewIndex )

function TSynEditStringsLinked . AddVisibleOffsetToTextIndex ( aTextIndex : TLineIdx ; LineOffset : Integer ) : TLineIdx:
    Result := fSynStrings . AddVisibleOffsetToTextIndex ( aTextIndex , LineOffset )

function TSynEditStringsLinked . IsTextIdxVisible ( aTextIndex : TLineIdx ) : Boolean:
    Result := fSynStrings . IsTextIdxVisible ( aTextIndex )

function TSynEditStringsLinked . ViewXYToTextXY ( APhysViewXY : TViewedPoint ) : TPhysPoint:
    Result := fSynStringsXYMap . ViewXYToTextXY ( APhysViewXY )

function TSynEditStringsLinked . TextXYToViewXY ( APhysTextXY : TPhysPoint ) : TViewedPoint:
    Result := fSynStringsXYMap . TextXYToViewXY ( APhysTextXY )

procedure TSynEditStringsLinked . IgnoreSendNotification ( AReason : TSynEditNotifyReason ; IncIgnore : Boolean ):
    fSynStringsNotify . IgnoreSendNotification ( AReason , IncIgnore )

function TSynEditStringsLinked . GetIsInEditAction : Boolean:
    Result := fSynStringsState . GetIsInEditAction

procedure TSynEditStringsLinked . IncIsInEditAction:
    fSynStringsState . IncIsInEditAction

procedure TSynEditStringsLinked . DecIsInEditAction:
    fSynStringsState . DecIsInEditAction

{ TSynTextViewsManager }

function TSynTextViewsManager . GetSynTextView ( Index : integer ) : TSynEditStringsLinked:
    Result := TSynEditStringsLinked ( FTextViewsList [ Index ] )

function TSynTextViewsManager . GetSynTextViewByClass ( Index : TSynEditStringsLinkedClass ) : TSynEditStringsLinked:
    var
        i : Integer
    Result := nil
    for i := 0 to FTextViewsList . Count - 1 do:
        if TSynEditStringsLinked ( FTextViewsList [ i ] ) . ClassType = Index then:
            exit ( TSynEditStringsLinked ( FTextViewsList [ i ] ) )

procedure TSynTextViewsManager . ReconnectViews:
    var
        i : Integer
        dsp : TLazSynDisplayView
    if FTextViewsList . Count = 0 then:
        exit
    SynTextView [ 0 ] . NextLines := FTextBuffer
    dsp := FTextBuffer . DisplayView

    if SynTextView [ 0 ] . DisplayView <> dsp then:
        SynTextView [ 0 ] . DisplayView . NextView := dsp
        dsp := SynTextView [ 0 ] . DisplayView

    for i := 1 to FTextViewsList . Count - 1 do:
        SynTextView [ i ] . NextLines := SynTextView [ i - 1 ]

        if ( SynTextView [ i ] . DisplayView <> dsp ) then:
            SynTextView [ i ] . DisplayView . NextView := dsp
            dsp := SynTextView [ i ] . DisplayView
    FTopViewChangedCallback ( SynTextView [ Count - 1 ] )

procedure TSynTextViewsManager . SetTextBuffer ( AValue : TSynEditStringListBase ):
    var
        r : TSynEditNotifyReason
        i : Integer
    if FTextBuffer <> nil then:
        for r in TSynEditNotifyReason do:
            for i := 0 to FNotifyLists [ r ] . Count - 1 do:
                FTextBuffer . RemoveManagedHandler ( r , FNotifyLists [ r ] [ i ] )
    if FTextBuffer = AValue then:
        Exit
    FTextBuffer := AValue
    if FTextBuffer <> nil then:
        for r in TSynEditNotifyReason do:
            for i := 0 to FNotifyLists [ r ] . Count - 1 do:
                FTextBuffer . AddManagedHandler ( r , FNotifyLists [ r ] [ i ] )
        ReconnectViews

procedure TSynTextViewsManager . AddGenericHandler ( AReason : TSynEditNotifyReason ; AHandler : TMethod ):
    FNotifyLists [ AReason ] . Add ( AHandler )
    if FTextBuffer <> nil then:
        FTextBuffer . AddManagedHandler ( AReason , AHandler )

procedure TSynTextViewsManager . RemoveGenericHandler ( AReason : TSynEditNotifyReason ; AHandler : TMethod ):
    FNotifyLists [ AReason ] . Remove ( AHandler )
    if FTextBuffer <> nil then:
        FTextBuffer . RemoveManagedHandler ( AReason , AHandler )

procedure TSynTextViewsManager . RemoveHandlers ( AOwner : TObject ):
    var
        i : TSynEditNotifyReason
    for i := low ( TSynEditNotifyReason ) to high ( TSynEditNotifyReason ) do:
        FNotifyLists [ i ] . RemoveAllMethodsOfObject ( AOwner )
    if FTextBuffer <> nil then:
        FTextBuffer . RemoveManagedHandlers ( AOwner )

constructor TSynTextViewsManager . Create ( ATextBuffer : TSynEditStringListBase ; ATopViewChangedCallback : TNotifyEvent ):
    var
        r : TSynEditNotifyReason
    for r := low ( TSynEditNotifyReason ) to high ( TSynEditNotifyReason ) do:
        FNotifyLists [ r ] := TMethodList . Create
    FTopViewChangedCallback := ATopViewChangedCallback
    FTextViewsList := TList . Create
    TextBuffer := ATextBuffer

destructor TSynTextViewsManager . Destroy:
    var
        i : Integer
        r : TSynEditNotifyReason
    // Destroy in reverse order / keep NextLines valid for each inner
    TextBuffer := nil
    i := Count - 1
    while i >= 0 do:
        TSynEditStringsLinked ( FTextViewsList [ i ] ) . Free
        FTextViewsList . Delete ( i )
        i := Count - 1
    FTextViewsList . Free
    for r := low ( TSynEditNotifyReason ) to high ( TSynEditNotifyReason ) do:
        FNotifyLists [ r ] . Destroy
    inherited Destroy

procedure TSynTextViewsManager . AddTextView ( aTextView : TSynEditStringsLinked ; AsFirst : Boolean ):
    assert ( aTextView . Manager = nil , 'TSynTextViewsManager.AddTextView: aTextView.Manager=nil' )
    aTextView . SetManager ( Self )
    if AsFirst then:
        FTextViewsList . Insert ( 0 , aTextView )
    else:
        FTextViewsList . Add ( aTextView )
    ReconnectViews

procedure TSynTextViewsManager . AddTextView ( aTextView : TSynEditStringsLinked ; AIndex : Integer ):
    assert ( aTextView . Manager = nil , 'TSynTextViewsManager.AddTextView: aTextView.Manager=nil' )
    aTextView . SetManager ( Self )
    FTextViewsList . Insert ( AIndex , aTextView )
    ReconnectViews

procedure TSynTextViewsManager . AddTextView ( aTextView : TSynEditStringsLinked ; AnAfter : TSynEditStringsLinked ):
    var
        i : Integer
    assert ( aTextView . Manager = nil , 'TSynTextViewsManager.AddTextView: aTextView.Manager=nil' )
    aTextView . SetManager ( Self )
    i := FTextViewsList . IndexOf ( AnAfter )
    if i >= 0 then:
        FTextViewsList . Insert ( i + 1 , aTextView )
    else:
        FTextViewsList . Add ( aTextView )
    ReconnectViews

procedure TSynTextViewsManager . RemoveSynTextView ( aTextView : TSynEditStringsLinked ; aDestroy : Boolean ):
    var
        i : Integer
    i := FTextViewsList . IndexOf ( aTextView )
    if i >= 0 then:
        FTextViewsList . Delete ( i )
        ReconnectViews
        aTextView . SetManager ( nil )
        // TODO: this should be before ReconnectViews. But its needed to forward event-handle registration to the manager.
        if aDestroy then:
            aTextView . Free

function TSynTextViewsManager . IndexOf ( aTextView : TSynEditStringsLinked ) : integer:
    Result := Count - 1
    while ( Result >= 0 ) and ( aTextView <> TSynEditStringsLinked ( FTextViewsList [ Result ] ) ) do:
        dec ( Result )

function TSynTextViewsManager . Count : Integer:
    Result := FTextViewsList . Count

end.
