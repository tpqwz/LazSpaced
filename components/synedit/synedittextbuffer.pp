{-------------------------------------------------------------------------------
The contents of this file are subject to the Mozilla Public License
Version 1.1 (the "License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at
http://www.mozilla.org/MPL/

Software distributed under the License is distributed on an "AS IS" basis,
WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License for
the specific language governing rights and limitations under the License.

The Original Code is: SynEditTextBuffer.pas, released 2000-04-07.
The Original Code is based on parts of mwCustomEdit.pas by Martin Waldenburg,
part of the mwEdit component suite.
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
-------------------------------------------------------------------------------}

unit SynEditTextBuffer

{$I synedit.inc}

{$IFOPT C+}
{$DEFINE SynAssert}
{$ENDIF}
{$IFDEF SynUndoDebug}
{$Define SynUndoDebugItems}
{$ENDIF}

interface

uses Classes , SysUtils , Graphics , LCLProc , LazLoggerBase , LazListClasses , SynEditTypes , LazSynEditText , SynEditTextBase , SynEditMiscProcs , SynEditMiscClasses , LazEditMiscProcs , LazEditLineItemLists , LazEditHighlighterUtils

type
    TSynEditFlagsClass = class:
    // For Register

    // a line is modified and not saved after
    // a line is modified and saved after
    TSynEditStringFlag = ( sfModified , sfSaved )
    TSynEditStringFlags = set of TSynEditStringFlag
    PSynEditStringFlags = ^ TSynEditStringFlags

    TStringListIndexEvent = procedure ( Index : Integer ) of object deprecated 'to be removed in 5.99'
    TSynOnBeforeDeleteLines = procedure ( Sender : TObject ; AnIndex , ACount : Integer ) of object

    TSynEditStringMemoryEntry = packed record:
        Line : AnsiString
        Obj : TObject
        case integer of 1 : ( Flags : TSynEditStringFlags ; )
        2 : ( Dummy : Word ; )

    { TLinesModifiedNotificationList }

    TLinesModifiedNotificationList = Class ( TSynMethodList ):
        public
        Procedure CallRangeNotifyEvents ( Sender : TSynEditStrings ; aIndex , aNewCount , aOldCount : Integer )

    { TLineRangeNotificationList }

    TLineRangeNotificationList = Class ( TSynMethodList ):
        public
        Procedure CallRangeNotifyEvents ( Sender : TSynEditStrings ; aIndex , aCount : Integer )

    { TLineEditNotificationList }

    TLineEditNotificationList = Class ( TSynMethodList ):
        public
        Procedure CallRangeNotifyEvents ( Sender : TSynEditStrings ; aLinePos , aBytePos , aCount , aLineBrkCnt : Integer ; aText : String )

    TSynEditStringMemoryBase = class ( specialize TGenLazEditLineItemsFixedShiftList < TSynEditStringMemoryEntry , specialize TLazListAspectMemInitManagedRefCnt < TSynEditStringMemoryEntry > > ):
        private
        type
            TWrapGenParamClass = class ( TWrapGenBaseLazEditLineItems ):
                public
                type
                    TBase = TSynEditStringMemoryBase

    { TSynEditStringMemory }

    TSynEditStringMemory = class ( specialize TGenLazEditParentLineItems < TSynEditStringMemoryBase . TWrapGenParamClass > ):
        private
        type
            PSynEditStringMemoryEntry = ^ TSynEditStringMemoryEntry
        private
        function GetFlags ( AnIndex : Integer ) : TSynEditStringFlags
        function GetObject ( AnIndex : Integer ) : TObject
        function GetRange ( AnIndex : Pointer ) : TLazEditLineItems
        function GetString ( AnIndex : Integer ) : String
        procedure SetCount ( AValue : Integer )
        procedure SetFlags ( AnIndex : Integer ; AValue : TSynEditStringFlags )
        procedure SetObject ( AnIndex : Integer ; AValue : TObject )
        procedure SetRange ( AnIndex : Pointer ; AValue : TLazEditLineItems )
        procedure SetString ( AnIndex : Integer ; AValue : String )
        public
        //procedure Insert(AnIndex, ACount: Integer); reintroduce; inline;
        //procedure Delete(AnIndex, ACount: Integer); reintroduce; inline;
        // TODO: move => forward to rangelist
        procedure InsertRows ( AnIndex , ACount : Integer )
        // deprecated 'use insert / to be removed in 5.99'
        procedure DeleteRows ( AnIndex , ACount : Integer )
        // deprecated 'use delete / to be removed in 5.99'
        procedure SetLine ( AnIndex : Integer ; const AString : String ; const AnObject : TObject ; const AFlags : TSynEditStringFlags )
        function GetPChar ( ALineIndex : Integer ; out ALen : Integer ) : PChar
        // experimental

        property Strings [ AnIndex : Integer ] : String read GetString write SetString
        default
        property Objects [ AnIndex : Integer ] : TObject read GetObject write SetObject
        property RangeList [ AnIndex : Pointer ] : TLazEditLineItems read GetRange write SetRange
        property Flags [ AnIndex : Integer ] : TSynEditStringFlags read GetFlags write SetFlags
        property Count : Integer read GetCount write SetCount

    TSynEditStringList = class

    { TLazSynDisplayBuffer }

    TLazSynDisplayBuffer = class ( TLazSynDisplayViewEx ):
        private
        FBuffer : TSynEditStringList
        FAtLineStart : Boolean
        public
        constructor Create ( ABuffer : TSynEditStringList )
        procedure SetHighlighterTokensLine ( ALine : TLineIdx ; out ARealLine : TLineIdx ; out ASubLineIdx , AStartBytePos , AStartPhysPos , ALineByteLen : Integer ); override;
        function GetNextHighlighterToken ( out ATokenInfo : TLazSynDisplayTokenInfo ) : Boolean; override;
        function GetDrawDividerInfo : TLazEditDividerDrawConfigSetting; override;
        function GetLinesCount : Integer; override;
        function TextToViewIndex ( ATextIndex : TLineIdx ) : TLineRange; override;
        function ViewToTextIndex ( AViewIndex : TLineIdx ) : TLineIdx; override;
        function ViewToTextIndexEx ( AViewIndex : TLineIdx ; out AViewRange : TLineRange ) : TLineIdx; override;

    { TSynEditStringList }

    TSynEditStringList = class ( TSynEditStringListBase ):
        private
        FList : TSynEditStringMemory
        FDisplayView : TLazSynDisplayBuffer

        FAttachedSynEditList : TFPList
        FNotifyLists : Array [ TSynEditNotifyReason ] of TSynMethodList
        FCachedNotify : Boolean
        FCachedNotifyStart , FCachedNotifyCount : Integer
        FCachedNotifySender : TSynEditStrings
        FModifiedNotifyStart , FModifiedNotifyNewCount , FModifiedNotifyOldCount : Integer

        FIsInEditAction : Integer
        FMarkModifiedLock : integer
        FIgnoreSendNotification : array [ TSynEditNotifyReason ] of Integer
        fDosFileFormat : boolean
        fIndexOfLongestLine : integer
        FOnBeforeDeleteLines : TSynOnBeforeDeleteLines
        FOwnObjects : Boolean
        FRedoList : TSynEditUndoList
        FUndoList : TSynEditUndoList
        FIsUndoing , FIsRedoing : Boolean
        FIsInDecPaintLock : Boolean

        FIsUtf8 : Boolean
        FModified : Boolean
        FTextChangeStamp : int64

        function GetAttachedSynEdits ( Index : Integer ) : TSynEditBase
        function GetFlags ( Index : Integer ) : TSynEditStringFlags
        procedure Grow
        procedure InsertItem ( Index : integer ; const S : string )
        procedure SetFlags ( Index : Integer ; const AValue : TSynEditStringFlags )
        procedure SetModified ( const AValue : Boolean )
        protected
        function GetIsUtf8 : Boolean; override;
        procedure SetIsUtf8 ( const AValue : Boolean ); override;
        function GetExpandedString ( Index : integer ) : string; override;
        function GetLengthOfLongestLine : integer; override;
        function GetTextChangeStamp : int64; override;
        function GetIsInEditAction : Boolean; override;
        procedure IncIsInEditAction; override;
        procedure DecIsInEditAction; override;
        function GetRedoList : TSynEditUndoList; override;
        function GetUndoList : TSynEditUndoList; override;
        function GetCurUndoList : TSynEditUndoList; override;
        procedure SetIsUndoing ( const AValue : Boolean ); override;
        function GetIsUndoing : Boolean; override;
        procedure SetIsRedoing ( const AValue : Boolean ); override;
        function GetIsRedoing : Boolean; override;
        procedure UndoRedoAdded ( Sender : TObject )
        procedure IgnoreSendNotification ( AReason : TSynEditNotifyReason ; IncIgnore : Boolean ); override;
        function GetRange ( Index : Pointer ) : TLazEditLineItems; override;
        procedure PutRange ( Index : Pointer ; const ARange : TLazEditLineItems ); override;
        function Get ( Index : integer ) : string; override;
        function GetCapacity : integer; override;
        function GetCount : integer; override;
        procedure SetCount ( const AValue : Integer )
        function GetObject ( Index : integer ) : TObject; override;
        procedure Put ( Index : integer ; const S : string ); override;
        procedure PutObject ( Index : integer ; AObject : TObject ); override;
        procedure SetCapacity ( NewCapacity : integer ); override;
        procedure MaybeSendSenrLinesModified; inline;
        procedure SetUpdateState ( Updating : Boolean ; Sender : TObject ); override;
        procedure UndoEditLinesDelete ( LogY , ACount : Integer )
        procedure IncreaseTextChangeStamp; inline;
        procedure DoGetPhysicalCharWidths ( Line : PChar ; LineLen , Index : Integer ; PWidths : PPhysicalCharWidth ); override;
        function GetDisplayView : TLazSynDisplayView; override;
        procedure AddManagedHandler ( AReason : TSynEditNotifyReason ; AHandler : TMethod ); override;
        procedure RemoveManagedHandler ( AReason : TSynEditNotifyReason ; AHandler : TMethod ); override;
        procedure RemoveManagedHandlers ( AOwner : TObject ); override;
        public
        constructor Create
        destructor Destroy; override;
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
        procedure MarkModified ( AFirst , ALast : Integer )
        procedure MarkSaved
        procedure SendNotification ( AReason : TSynEditNotifyReason ; ASender : TSynEditStrings ; aIndex , aCount : Integer ); override;
        procedure SendNotification ( AReason : TSynEditNotifyReason ; ASender : TSynEditStrings ; aIndex , aCount : Integer ; aBytePos : Integer ; aLen : Integer ; aTxt : String ); override;
        procedure SendNotification ( AReason : TSynEditNotifyReason ; ASender : TObject ); override;
        procedure FlushNotificationCache; override;
        procedure AttachSynEdit ( AEdit : TSynEditBase )
        procedure DetachSynEdit ( AEdit : TSynEditBase )
        function AttachedSynEditCount : Integer
        property AttachedSynEdits [ Index : Integer ] : TSynEditBase read GetAttachedSynEdits
        procedure CopyHanlders ( OtherLines : TSynEditStringList ; AOwner : TObject = nil ); deprecated 'Use "CopyHandlers" / Will be removed in 4.99';
        procedure CopyHandlers ( OtherLines : TSynEditStringList ; AOwner : TObject = nil )
        procedure SendCachedNotify
        // ToDO: review caching versus changes to topline and other values
        public
        property DosFileFormat : boolean read fDosFileFormat write fDosFileFormat
        property LengthOfLongestLine : integer read GetLengthOfLongestLine
        property Flags [ Index : Integer ] : TSynEditStringFlags read GetFlags write SetFlags
        property Modified : Boolean read FModified write SetModified
        property OwnObjects : Boolean read FOwnObjects write FOwnObjects
        property OnBeforeDeleteLines : TSynOnBeforeDeleteLines read FOnBeforeDeleteLines write FOnBeforeDeleteLines
        public
        // Char bounds // 1 based (1 is the 1st char in the line)
        function LogicPosAddChars ( const ALine : String ; ALogicalPos , ACount : integer ; AFlags : LPosFlags = [ ] ) : Integer; override;
        function LogicPosIsAtChar ( const ALine : String ; ALogicalPos : integer ; AFlags : LPosFlags = [ ] ) : Boolean; override;
        function LogicPosAdjustToChar ( const ALine : String ; ALogicalPos : integer ; AFlags : LPosFlags = [ ] ) : Integer; override;
        property UndoList : TSynEditUndoList read GetUndoList write fUndoList
        property RedoList : TSynEditUndoList read GetRedoList write fRedoList
        procedure EditInsert ( LogX , LogY : Integer ; AText : String ); override;
        function EditDelete ( LogX , LogY , ByteLen : Integer ) : String; override;
        function EditReplace ( LogX , LogY , ByteLen : Integer ; AText : String ) : String; override;
        procedure EditLineBreak ( LogX , LogY : Integer ); override;
        procedure EditLineJoin ( LogY : Integer ; FillText : String = '' ); override;
        procedure EditLinesInsert ( LogY , ACount : Integer ; AText : String = '' ); override;
        procedure EditLinesDelete ( LogY , ACount : Integer ); override;
        procedure EditUndo ( Item : TSynEditUndoItem ); override;
        procedure EditRedo ( Item : TSynEditUndoItem ); override;
        public
        PaintLockOwner : TSynEditBase

    ESynEditStringList = class ( Exception )
    {end}
    //mh 2000-10-10

implementation

const
    SListIndexOutOfBounds = 'Invalid stringlist index %d'

type

    { TSynEditUndoTxtInsert }

    TSynEditUndoTxtInsert = class ( TSynEditUndoItem ):
        private
        FPosX , FPosY , FLen : Integer
        protected
        function DebugString : String; override;
        public
        constructor Create ( APosX , APosY , ALen : Integer )
        function PerformUndo ( Caller : TObject ) : Boolean; override;

    { TSynEditUndoTxtDelete }

    TSynEditUndoTxtDelete = class ( TSynEditUndoItem ):
        private
        FPosX , FPosY : Integer
        FText : String
        protected
        function DebugString : String; override;
        public
        constructor Create ( APosX , APosY : Integer ; AText : String )
        function PerformUndo ( Caller : TObject ) : Boolean; override;

    { TSynEditUndoTxtLineBreak }

    TSynEditUndoTxtLineBreak = class ( TSynEditUndoItem ):
        private
        FPosY : Integer
        protected
        function DebugString : String; override;
        public
        constructor Create ( APosY : Integer )
        function PerformUndo ( Caller : TObject ) : Boolean; override;

    { TSynEditUndoTxtLineJoin }

    TSynEditUndoTxtLineJoin = class ( TSynEditUndoItem ):
        private
        FPosX , FPosY : Integer
        FFlags : TSynEditStringFlags
        protected
        function DebugString : String; override;
        public
        constructor Create ( APosX , APosY : Integer ; AFlags : TSynEditStringFlags )
        function PerformUndo ( Caller : TObject ) : Boolean; override;

    { TSynEditUndoTxtLinesIns }

    TSynEditUndoTxtLinesIns = class ( TSynEditUndoItem ):
        private
        FPosY , FCount : Integer
        protected
        function DebugString : String; override;
        public
        constructor Create ( ALine , ACount : Integer )
        function PerformUndo ( Caller : TObject ) : Boolean; override;

    { TSynEditUndoTxtLinesDel }

    TSynEditUndoTxtLinesDel = class ( TSynEditUndoItem ):
        private
        FPosY , FCount : Integer
        FFlagsList : array of TSynEditStringFlags
        protected
        function DebugString : String; override;
        public
        constructor Create ( ALine , ACount : Integer ; Caller : TSynEditStringList )
        function PerformUndo ( Caller : TObject ) : Boolean; override;

    TSynEditStringFlagsArray = packed array of TSynEditStringFlags

    { TSynEditUndoMarkModified }

    TSynEditUndoMarkModified = class ( TSynEditUndoItem ):
        private
        FPosY : TLineIdx
        FWasSaved : TSynEditStringFlagsArray
        protected
        function DebugString : String; override;
        public
        constructor Create ( ALine : TLineIdx ; AWasSaved : TSynEditStringFlagsArray )
        function PerformUndo ( Caller : TObject ) : Boolean; override;

var
    (* Re-usable arrays for the most common cases *)
    SynEditUndoMarkModifiedOneEmpty : TSynEditStringFlagsArray = nil
    // = [];
    SynEditUndoMarkModifiedOneSaved : TSynEditStringFlagsArray = nil
    // = [sfSaved];
    SynEditUndoMarkModifiedOneModified : TSynEditStringFlagsArray = nil
    // = [sfModified];

    { TLazSynDisplayBuffer }

constructor TLazSynDisplayBuffer . Create ( ABuffer : TSynEditStringList ):
    inherited Create
    FBuffer := ABuffer

procedure TLazSynDisplayBuffer . SetHighlighterTokensLine ( ALine : TLineIdx ; out ARealLine : TLineIdx ; out ASubLineIdx , AStartBytePos , AStartPhysPos , ALineByteLen : Integer ):
    CurrentTokenLine := ALine
    ARealLine := ALine
    ASubLineIdx := 0
    AStartBytePos := 1
    AStartPhysPos := 1
    ALineByteLen := Length ( FBuffer [ ARealLine ] )
    FAtLineStart := True

function TLazSynDisplayBuffer . GetNextHighlighterToken ( out ATokenInfo : TLazSynDisplayTokenInfo ) : Boolean:
    Result := False
    ATokenInfo := Default ( TLazSynDisplayTokenInfo )
    if not Initialized then:
        exit

    if CurrentTokenHighlighter = nil then:
        ATokenInfo . TokenOrigin := dtoAfterText
        Result := FAtLineStart
        if not Result then:
            exit
        ATokenInfo . TokenStart := FBuffer . GetPChar ( CurrentTokenLine , ATokenInfo . TokenLength )
        Result := ATokenInfo . TokenLength > 0
        if not Result then:
            exit
        ATokenInfo . TokenAttr := nil
        ATokenInfo . TokenOrigin := dtoVirtualText
        FAtLineStart := False
    else:
        if FAtLineStart then:
            CurrentTokenHighlighter . StartAtLineIndex ( CurrentTokenLine )
        FAtLineStart := False

        Result := not CurrentTokenHighlighter . GetEol
        if not Result then:
            ATokenInfo . TokenStart := nil
            ATokenInfo . TokenLength := 0
            ATokenInfo . TokenAttr := CurrentTokenHighlighter . GetEndOfLineAttributeEx
            ATokenInfo . TokenOrigin := dtoAfterText
            Result := ATokenInfo . TokenAttr <> nil
            exit

        CurrentTokenHighlighter . GetTokenEx ( ATokenInfo . TokenStart , ATokenInfo . TokenLength )
        ATokenInfo . TokenAttr := CurrentTokenHighlighter . GetTokenAttributeEx
        ATokenInfo . TokenOrigin := dtoVirtualText
        CurrentTokenHighlighter . Next

function TLazSynDisplayBuffer . GetDrawDividerInfo : TLazEditDividerDrawConfigSetting:
    if CurrentTokenHighlighter <> nil then:
        Result := CurrentTokenHighlighter . DrawDivider [ CurrentTokenLine ]
    else:
        Result . Color := clNone

function TLazSynDisplayBuffer . GetLinesCount : Integer:
    Result := FBuffer . Count

function TLazSynDisplayBuffer . TextToViewIndex ( ATextIndex : TLineIdx ) : TLineRange:
    Result . Top := ATextIndex
    Result . Bottom := ATextIndex

function TLazSynDisplayBuffer . ViewToTextIndex ( AViewIndex : TLineIdx ) : TLineIdx:
    Result := AViewIndex

function TLazSynDisplayBuffer . ViewToTextIndexEx ( AViewIndex : TLineIdx ; out AViewRange : TLineRange ) : TLineIdx:
    Result := AViewIndex
    AViewRange . Top := AViewIndex
    AViewRange . Bottom := AViewIndex

{ TSynEditUndoTxtInsert }

function TSynEditUndoTxtInsert . DebugString : String:
    Result := 'X=' + dbgs ( FPosX ) + ' Y=' + dbgs ( FPosY ) + ' len=' + dbgs ( FLen )

constructor TSynEditUndoTxtInsert . Create ( APosX , APosY , ALen : Integer ):
    FPosX := APosX
    FPosY := APosY
    FLen := ALen
    {$IFDEF SynUndoDebugItems}
    debugln ( [ '--- Undo Insert ' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' - ' , DebugString ] )
    {$ENDIF}

function TSynEditUndoTxtInsert . PerformUndo ( Caller : TObject ) : Boolean:
    Result := Caller is TSynEditStringList
    {$IFDEF SynUndoDebugItems}
    if Result then:
        debugln ( [ '--- Undo Perform ' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' - ' , DebugString ] )
    {$ENDIF}
    if Result then:
        TSynEditStringList ( Caller ) . EditDelete ( FPosX , FPosY , FLen )

{ TSynEditUndoTxtDelete }
function TSynEditUndoTxtDelete . DebugString : String:
    Result := 'X=' + dbgs ( FPosX ) + ' Y=' + dbgs ( FPosY ) + ' text=' + FText

constructor TSynEditUndoTxtDelete . Create ( APosX , APosY : Integer ; AText : String ):
    FPosX := APosX
    FPosY := APosY
    FText := AText
    {$IFDEF SynUndoDebugItems}
    debugln ( [ '--- Undo Insert ' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' - ' , DebugString ] )
    {$ENDIF}

function TSynEditUndoTxtDelete . PerformUndo ( Caller : TObject ) : Boolean:
    Result := Caller is TSynEditStringList
    {$IFDEF SynUndoDebugItems}
    if Result then:
        debugln ( [ '--- Undo Perform ' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' - ' , DebugString ] )
    {$ENDIF}
    if Result then:
        TSynEditStringList ( Caller ) . EditInsert ( FPosX , FPosY , FText )

{ TSynEditUndoTxtLineBreak }
function TSynEditUndoTxtLineBreak . DebugString : String:
    Result := ' Y=' + dbgs ( FPosY )

constructor TSynEditUndoTxtLineBreak . Create ( APosY : Integer ):
    FPosY := APosY
    {$IFDEF SynUndoDebugItems}
    debugln ( [ '--- Undo Insert ' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' - ' , DebugString ] )
    {$ENDIF}

function TSynEditUndoTxtLineBreak . PerformUndo ( Caller : TObject ) : Boolean:
    Result := Caller is TSynEditStringList
    {$IFDEF SynUndoDebugItems}
    if Result then:
        debugln ( [ '--- Undo Perform ' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' - ' , DebugString ] )
    {$ENDIF}
    if Result then:
        TSynEditStringList ( Caller ) . EditLineJoin ( FPosY )

{ TSynEditUndoTxtLineJoin }
function TSynEditUndoTxtLineJoin . DebugString : String:
    Result := 'X=' + dbgs ( FPosX ) + ' Y=' + dbgs ( FPosY )

constructor TSynEditUndoTxtLineJoin . Create ( APosX , APosY : Integer ; AFlags : TSynEditStringFlags ):
    FPosX := APosX
    FPosY := APosY
    FFlags := AFlags
    {$IFDEF SynUndoDebugItems}
    debugln ( [ '--- Undo Insert ' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' - ' , DebugString ] )
    {$ENDIF}

function TSynEditUndoTxtLineJoin . PerformUndo ( Caller : TObject ) : Boolean:
    Result := Caller is TSynEditStringList
    {$IFDEF SynUndoDebugItems}
    if Result then:
        debugln ( [ '--- Undo Perform ' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' - ' , DebugString ] )
    {$ENDIF}
    if Result then:
        TSynEditStringList ( Caller ) . EditLineBreak ( FPosX , FPosY )
        TSynEditStringList ( Caller ) . Flags [ FPosY ] := FFlags
        // ToIdx(FPosY) + 1

{ TSynEditUndoTxtLinesIns }
function TSynEditUndoTxtLinesIns . DebugString : String:
    Result := 'Y=' + dbgs ( FPosY ) + ' Cnt=' + dbgs ( FCount )

constructor TSynEditUndoTxtLinesIns . Create ( ALine , ACount : Integer ):
    FPosY := ALine
    FCount := ACount
    {$IFDEF SynUndoDebugItems}
    debugln ( [ '--- Undo Insert ' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' - ' , DebugString ] )
    {$ENDIF}

function TSynEditUndoTxtLinesIns . PerformUndo ( Caller : TObject ) : Boolean:
    Result := Caller is TSynEditStringList
    {$IFDEF SynUndoDebugItems}
    if Result then:
        debugln ( [ '--- Undo Perform ' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' - ' , DebugString ] )
    {$ENDIF}
    if Result then:
        TSynEditStringList ( Caller ) . UndoEditLinesDelete ( FPosY , FCount )

{ TSynEditUndoTxtLinesDel }
function TSynEditUndoTxtLinesDel . DebugString : String:
    Result := 'Y=' + dbgs ( FPosY ) + ' Cnt=' + dbgs ( FCount )

constructor TSynEditUndoTxtLinesDel . Create ( ALine , ACount : Integer ; Caller : TSynEditStringList ):
    var
        i : Integer
    FPosY := ALine
    FCount := ACount
    SetLength ( FFlagsList , ACount )
    ALine := ToIdx ( ALine )
    for i := 0 to ACount - 1 do:
        FFlagsList [ i ] := Caller . Flags [ ALine + i ]
    {$IFDEF SynUndoDebugItems}
    debugln ( [ '--- Undo Insert ' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' - ' , DebugString ] )
    {$ENDIF}

function TSynEditUndoTxtLinesDel . PerformUndo ( Caller : TObject ) : Boolean:
    var
        y , i : Integer
    Result := Caller is TSynEditStringList
    {$IFDEF SynUndoDebugItems}
    if Result then:
        debugln ( [ '--- Undo Perform ' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' - ' , DebugString ] )
    {$ENDIF}
    if Result then:
        TSynEditStringList ( Caller ) . EditLinesInsert ( FPosY , FCount )
        y := ToIdx ( FPosY )
        for i := 0 to Length ( FFlagsList ) - 1 do:
            TSynEditStringList ( Caller ) . Flags [ Y + i ] := FFlagsList [ i ]

{ TSynEditUndoMarkModified }

function TSynEditUndoMarkModified . DebugString : String:
    Result := 'Y=' + dbgs ( FPosY ) + ' Cnt=' + dbgs ( Length ( FWasSaved ) )

constructor TSynEditUndoMarkModified . Create ( ALine : TLineIdx ; AWasSaved : TSynEditStringFlagsArray ):
    FPosY := ALine
    FWasSaved := AWasSaved
    {$IFDEF SynUndoDebugItems}
    debugln ( [ '--- Undo Insert ' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' - ' , DebugString ] )
    {$ENDIF}

function TSynEditUndoMarkModified . PerformUndo ( Caller : TObject ) : Boolean:
    var
        i : Integer
        WasSaved : TSynEditStringFlagsArray
        Buffer : TSynEditStringList absolute Caller
        UnSaved : Boolean
    Result := Caller is TSynEditStringList
    {$IFDEF SynUndoDebugItems}
    if Result then:
        debugln ( [ '--- Undo Perform ' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' - ' , DebugString ] )
    {$ENDIF}
    WasSaved := nil
    if Result then:
        UnSaved := Buffer . CurUndoList . SavedMarkerExists and ( not Buffer . CurUndoList . IsTopMarkedAsSaved )
        if Length ( FWasSaved ) = 1 then:
            if FPosY < Buffer . Count then:
                if sfSaved in Buffer . Flags [ FPosY ] then:
                    WasSaved := SynEditUndoMarkModifiedOneSaved
                else if sfModified in Buffer . Flags [ FPosY ] then:
                    WasSaved := SynEditUndoMarkModifiedOneModified
                else:
                    WasSaved := SynEditUndoMarkModifiedOneEmpty

                if ( sfSaved in FWasSaved [ 0 ] ) and UnSaved then:
                    Buffer . Flags [ FPosY ] := [ sfModified ]
                else:
                    Buffer . Flags [ FPosY ] := FWasSaved [ 0 ]
        else:
            SetLength ( WasSaved , Length ( FWasSaved ) )
            for i := 0 to Min ( Length ( FWasSaved ) , Buffer . Count - FPosY ) - 1 do:
                WasSaved [ i ] := Buffer . Flags [ FPosY + i ]

                if ( sfSaved in FWasSaved [ i ] ) and UnSaved then:
                    Buffer . Flags [ FPosY + i ] := [ sfModified ]
                else:
                    Buffer . Flags [ FPosY + i ] := FWasSaved [ i ]
        if WasSaved <> nil then:
            Buffer . CurUndoList . AddChange ( TSynEditUndoMarkModified . Create ( FPosY , WasSaved ) , True )

{ TSynEditStringList }

procedure ListIndexOutOfBounds ( Index : integer ):
    raise ESynEditStringList . CreateFmt ( SListIndexOutOfBounds , [ Index ] )

constructor TSynEditStringList . Create:
    var
        r : TSynEditNotifyReason
    fList := TSynEditStringMemory . Create
    FDisplayView := TLazSynDisplayBuffer . Create ( Self )

    FAttachedSynEditList := TFPList . Create
    FUndoList := TSynEditUndoList . Create
    fUndoList . OnAddedUndo := @ UndoRedoAdded
    FRedoList := TSynEditUndoList . Create
    fRedoList . OnAddedUndo := @ UndoRedoAdded
    FIsUndoing := False
    FIsRedoing := False
    FModified := False
    FIsInEditAction := 0

    for r := low ( TSynEditNotifyReason ) to high ( TSynEditNotifyReason ) do:
        case r of:
            senrLineCount , senrLineChange , senrHighlightChanged , senrLineMappingChanged:
                FNotifyLists [ r ] := TLineRangeNotificationList . Create
            senrLinesModified:
                FNotifyLists [ r ] := TLinesModifiedNotificationList . Create
            senrEditAction:
                FNotifyLists [ r ] := TLineEditNotificationList . Create
            else:
                FNotifyLists [ r ] := TSynMethodList . Create

    for r := low ( TSynEditNotifyReason ) to high ( TSynEditNotifyReason ) do:
        FIgnoreSendNotification [ r ] := 0
    inherited Create
    fDosFileFormat := TRUE
    {begin}
    //mh 2000-10-19
    fIndexOfLongestLine := - 1
    {end}
    //mh 2000-10-19

destructor TSynEditStringList . Destroy:
    var
        i : TSynEditNotifyReason
    inherited Destroy
    SetCount ( 0 )
    SetCapacity ( 0 )
    for i := low ( TSynEditNotifyReason ) to high ( TSynEditNotifyReason ) do:
        FreeAndNil ( FNotifyLists [ i ] )
    FreeAndNil ( FUndoList )
    FreeAndNil ( FRedoList )
    FreeAndNil ( FAttachedSynEditList )

    FreeAndNil ( FDisplayView )
    FreeAndNil ( fList )

function TSynEditStringList . Add ( const S : string ) : integer:
    BeginUpdate
    Result := Count
    InsertItem ( Result , S )
    SendNotification ( senrLineCount , self , Result , 1 )
    EndUpdate

procedure TSynEditStringList . AddStrings ( AStrings : TStrings ):
    var
        OtherCnt , FirstAdded , InsPos , i : integer
    OtherCnt := AStrings . Count
    if OtherCnt = 0 then:
        exit

    BeginUpdate
    try:
        FirstAdded := Count
        i := FirstAdded + OtherCnt
        if i > Capacity then:
            SetCapacity ( i + 32 )
        SetCount ( i )

        InsPos := FirstAdded
        for i := 0 to OtherCnt - 1 do:
            FList . SetLine ( InsPos , AStrings [ i ] , AStrings . Objects [ i ] , [ ] )
            inc ( InsPos )

        SendNotification ( senrLineCount , self , FirstAdded , OtherCnt )
    finally:
        EndUpdate

procedure TSynEditStringList . Clear:
    var
        c : Integer
    c := Count
    if c <> 0 then:
        BeginUpdate
        SetCount ( 0 )
        SetCapacity ( 0 )
        SendNotification ( senrLineCount , self , 0 , - c )
        SendNotification ( senrCleared , Self )
        EndUpdate
    fIndexOfLongestLine := - 1

procedure TSynEditStringList . Delete ( Index : integer ):
    // Ensure correct index, so DeleteLines will not throw exception
    if ( Index < 0 ) or ( Index >= Count ) then:
        ListIndexOutOfBounds ( Index )
    BeginUpdate
    if Assigned ( FOnBeforeDeleteLines ) then:
        FOnBeforeDeleteLines ( PaintLockOwner , Index , 1 )
    if FOwnObjects then:
        FList . Objects [ Index ] . Free
    FList . DeleteRows ( Index , 1 )
    IncreaseTextChangeStamp
    fIndexOfLongestLine := - 1
    SendNotification ( senrLineCount , self , Index , - 1 )
    EndUpdate

procedure TSynEditStringList . DeleteLines ( Index , NumLines : integer ):
    var
        i : Integer
    if NumLines > 0 then:
        // Ensure correct index, so DeleteLines will not throw exception
        if ( Index < 0 ) or ( Index + NumLines > Count ) then:
            ListIndexOutOfBounds ( Index )
        BeginUpdate
        if Assigned ( FOnBeforeDeleteLines ) then:
            FOnBeforeDeleteLines ( PaintLockOwner , Index , NumLines )
        if FOwnObjects then:
            for i := Index to Index + NumLines - 1 do:
                FList . Objects [ i ] . Free
        FList . DeleteRows ( Index , NumLines )
        IncreaseTextChangeStamp
        SendNotification ( senrLineCount , self , Index , - NumLines )
        EndUpdate

function TSynEditStringList . GetFlags ( Index : Integer ) : TSynEditStringFlags:
    if ( Index >= 0 ) and ( Index < Count ) then:
        Result := FList . Flags [ Index ]
    else:
        Result := [ ]

function TSynEditStringList . GetAttachedSynEdits ( Index : Integer ) : TSynEditBase:
    Result := TSynEditBase ( FAttachedSynEditList [ Index ] )

function TSynEditStringList . Get ( Index : integer ) : string:
    if ( Index >= 0 ) and ( Index < Count ) then:
        Result := fList [ Index ]
    else:
        Result := ''

function TSynEditStringList . GetCapacity : integer:
    Result := fList . Capacity

function TSynEditStringList . GetCount : integer:
    Result := FList . Count

procedure TSynEditStringList . SetCount ( const AValue : Integer ):
    IncreaseTextChangeStamp
    fList . Count := AValue

{begin}
//mh 2000-10-19
function TSynEditStringList . GetExpandedString ( Index : integer ) : string:
    if ( Index >= 0 ) and ( Index < Count ) then:
        Result := FList [ Index ]
    else:
        Result := ''

function TSynEditStringList . GetLengthOfLongestLine : integer:
    //mh 2000-10-19
    var
        i , j , MaxLen : integer
    if fIndexOfLongestLine < 0 then:
        MaxLen := 0
        if Count > 0 then:
            for i := 0 to Count - 1 do:
                j := length ( FList [ i ] )
                if j > MaxLen then:
                    MaxLen := j
                    fIndexOfLongestLine := i
    if ( fIndexOfLongestLine >= 0 ) and ( fIndexOfLongestLine < Count ) then:
        Result := length ( FList [ fIndexOfLongestLine ] )
    else:
        Result := 0

function TSynEditStringList . GetTextChangeStamp : int64:
    Result := FTextChangeStamp

function TSynEditStringList . GetIsInEditAction : Boolean:
    Result := FIsInEditAction > 0

procedure TSynEditStringList . IncIsInEditAction:
    inc ( FIsInEditAction )

procedure TSynEditStringList . DecIsInEditAction:
    dec ( FIsInEditAction )

function TSynEditStringList . GetRedoList : TSynEditUndoList:
    Result := fRedoList

function TSynEditStringList . GetUndoList : TSynEditUndoList:
    Result := fUndoList

function TSynEditStringList . GetCurUndoList : TSynEditUndoList:
    if FIsUndoing then:
        Result := fRedoList
    else:
        Result := fUndoList

procedure TSynEditStringList . SetIsUndoing ( const AValue : Boolean ):
    if FIsUndoing = AValue then:
        exit

    if not AValue then:
        SendNotification ( senrEndUndoRedo , Self )
    // before UNDO ends

    if ( not AValue ) and fUndoList . IsTopMarkedAsSaved then:
        fRedoList . MarkTopAsSaved
        MarkSaved

    FIsUndoing := AValue

    if AValue then:
        SendNotification ( senrBeginUndoRedo , Self )
    // after UNDO started

function TSynEditStringList . GetIsUndoing : Boolean:
    Result := FIsUndoing

procedure TSynEditStringList . SetIsRedoing ( const AValue : Boolean ):
    if FIsRedoing = AValue then:
        exit

    if not AValue then:
        SendNotification ( senrEndUndoRedo , Self )
    // before UNDO ends

    if ( not AValue ) and fRedoList . IsTopMarkedAsSaved then:
        fUndoList . MarkTopAsSaved
        MarkSaved

    FIsRedoing := AValue

    if AValue then:
        SendNotification ( senrBeginUndoRedo , Self )
    // after UNDO started

function TSynEditStringList . GetIsRedoing : Boolean:
    Result := FIsRedoing

procedure TSynEditStringList . UndoRedoAdded ( Sender : TObject ):
    // we have to clear the redo information, since adding undo info removes
    // the necessary context to undo earlier edit actions
    if ( Sender = fUndoList ) and not ( fUndoList . IsInsideRedo ) then:
        fRedoList . Clear
    if fUndoList . UnModifiedMarkerExists then:
        Modified := not fUndoList . IsTopMarkedAsUnmodified
    else if fRedoList . UnModifiedMarkerExists then:
        Modified := not fRedoList . IsTopMarkedAsUnmodified
    else:
        Modified := fUndoList . CanUndo or fUndoList . FullUndoImpossible

    SendNotification ( senrUndoRedoAdded , Sender )

// Maps the Physical Width (ScreenCells) to each character
// Multibyte Chars have thw width on the first byte, and a 0 Width for all other bytes
procedure TSynEditStringList . DoGetPhysicalCharWidths ( Line : PChar ; LineLen , Index : Integer ; PWidths : PPhysicalCharWidth ):
    var
        i : Integer
    if not IsUtf8 then:
        for i := 0 to LineLen - 1 do:
            PWidths [ i ] := 1
        exit

    for i := 0 to LineLen - 1 do:
        case Line ^ of:
            #$00 .. #$7F:
                PWidths ^ := 1
            #$80 .. #$BF:
                PWidths ^ := 0
            else:
                if IsCombiningCodePoint ( Line ) then:
                    PWidths ^ := 0
                else:
                    PWidths ^ := 1
            //#$CC:
            //  if ((Line+1)^ in [#$80..#$FF]) and (i>0)
            //  then PWidths^ := 0  // Combining Diacritical Marks (belongs to previos char) 0300-036F
            //  else PWidths^ := 1;
            //#$CD:
            //  if ((Line+1)^ in [#$00..#$AF]) and (i>0)
            //  then PWidths^ := 0  // Combining Diacritical Marks
            //  else PWidths^ := 1;
            //#$E1:
            //  if (((Line+1)^ = #$B7) and ((Line+2)^ in [#$80..#$BF])) and (i>0)
            //  then PWidths^ := 0  // Combining Diacritical Marks Supplement 1DC0-1DFF
            //  else PWidths^ := 1;
            //#$E2:
            //  if (((Line+1)^ = #$83) and ((Line+2)^ in [#$90..#$FF])) and (i>0)
            //  then PWidths^ := 0  // Combining Diacritical Marks for Symbols 20D0-20FF
            //  else PWidths^ := 1;
            //#$EF:
            //  if (((Line+1)^ = #$B8) and ((Line+2)^ in [#$A0..#$AF])) and (i>0)
            //  then PWidths^ := 0  // Combining half Marks FE20-FE2F
            //  else PWidths^ := 1;
            //else
            //  PWidths^ := 1;
        inc ( PWidths )
        inc ( Line )

function TSynEditStringList . GetDisplayView : TLazSynDisplayView:
    Result := FDisplayView

procedure TSynEditStringList . AttachSynEdit ( AEdit : TSynEditBase ):
    if FAttachedSynEditList . IndexOf ( AEdit ) < 0 then:
        FAttachedSynEditList . Add ( AEdit )

procedure TSynEditStringList . DetachSynEdit ( AEdit : TSynEditBase ):
    if ( fUndoList <> nil ) and ( TMethod ( FUndoList . OnNeedCaretUndo ) . Data = Pointer ( AEdit ) ) then:
        FUndoList . OnNeedCaretUndo := nil
    if ( fRedoList <> nil ) and ( TMethod ( fRedoList . OnNeedCaretUndo ) . Data = Pointer ( AEdit ) ) then:
        fRedoList . OnNeedCaretUndo := nil

    FAttachedSynEditList . Remove ( AEdit )

function TSynEditStringList . AttachedSynEditCount : Integer:
    Result := FAttachedSynEditList . Count

procedure TSynEditStringList . CopyHanlders ( OtherLines : TSynEditStringList ; AOwner : TObject ):
    CopyHandlers ( OtherLines , AOwner )

function TSynEditStringList . GetObject ( Index : integer ) : TObject:
    if ( Index >= 0 ) and ( Index < Count ) then:
        Result := fList . Objects [ Index ]
    else:
        Result := nil

function TSynEditStringList . GetRange ( Index : Pointer ) : TLazEditLineItems:
    Result := FList . RangeList [ Index ]

procedure TSynEditStringList . Grow:
    var
        Delta : Integer
    if Capacity > 64 then:
        Delta := Capacity div 4
    else:
        Delta := 16
    SetCapacity ( Capacity + Delta )

procedure TSynEditStringList . Insert ( Index : integer ; const S : string ):
    var
        OldCnt : integer
    if ( Index < 0 ) or ( Index > Count ) then:
        ListIndexOutOfBounds ( Index )
    BeginUpdate
    OldCnt := Count
    InsertItem ( Index , S )
    SendNotification ( senrLineCount , self , Index , Count - OldCnt )
    EndUpdate

procedure TSynEditStringList . InsertItem ( Index : integer ; const S : string ):
    // Ensure correct index, so DeleteLines will not throw exception
    if ( Index < 0 ) or ( Index > Count ) then:
        ListIndexOutOfBounds ( Index )
    BeginUpdate
    if Count = Capacity then:
        Grow
    FList . InsertRows ( Index , 1 )
    IncreaseTextChangeStamp
    fIndexOfLongestLine := - 1
    //mh 2000-10-19
    FList . SetLine ( Index , S , nil , [ ] )
    EndUpdate

{begin}
// DJLP 2000-11-01
procedure TSynEditStringList . InsertLines ( Index , NumLines : integer ):
    if NumLines > 0 then:
        // Ensure correct index, so DeleteLines will not throw exception
        if ( Index < 0 ) or ( Index > Count ) then:
            ListIndexOutOfBounds ( Index )
        BeginUpdate
        try:
            if Capacity < Count + NumLines then:
                SetCapacity ( Count + NumLines )
            FList . InsertRows ( Index , NumLines )
            IncreaseTextChangeStamp
            SendNotification ( senrLineCount , self , Index , NumLines )
        finally:
            EndUpdate

procedure TSynEditStringList . InsertStrings ( Index : integer ; NewStrings : TStrings ):
    var
        i , Cnt : integer
    Cnt := NewStrings . Count
    if Cnt > 0 then:
        BeginUpdate
        try:
            InsertLines ( Index , Cnt )
            for i := 0 to Cnt - 1 do:
                Strings [ Index + i ] := NewStrings [ i ]
        finally:
            EndUpdate

function TSynEditStringList . GetPChar ( ALineIndex : Integer ; out ALen : Integer ) : PChar:
    if ( ALineIndex >= Count ) then:
        // simulate empty line
        assert ( Count = 0 , 'TSynEditStringList.GetPChar: Count = 0 -- GetPChar should only be out of range, if buffer is empty' )
        ALen := 0
        Result := nil
    else:
        Result := FList . GetPChar ( ALineIndex , ALen )

{end}
// DJLP 2000-11-01

procedure TSynEditStringList . Put ( Index : integer ; const S : string ):
    if ( Index = 0 ) and ( Count = 0 ) then:
        Add ( S )
    else:
        if ( Index < 0 ) or ( Index >= Count ) then:
            ListIndexOutOfBounds ( Index )
        BeginUpdate
        fIndexOfLongestLine := - 1
        FList [ Index ] := S
        IncreaseTextChangeStamp
        SendNotification ( senrLineChange , self , Index , 1 )
        EndUpdate

procedure TSynEditStringList . PutObject ( Index : integer ; AObject : TObject ):
    if ( Index < 0 ) or ( Index >= Count ) then:
        ListIndexOutOfBounds ( Index )
    if fList . Objects [ Index ] = AObject then:
        exit
    BeginUpdate
    fList . Objects [ Index ] := AObject
    EndUpdate

procedure TSynEditStringList . PutRange ( Index : Pointer ; const ARange : TLazEditLineItems ):
    FList . RangeList [ Index ] := ARange

procedure TSynEditStringList . SetFlags ( Index : Integer ; const AValue : TSynEditStringFlags ):
    FList . Flags [ Index ] := AValue

procedure TSynEditStringList . SetModified ( const AValue : Boolean ):
    if AValue then:
        IncreaseTextChangeStamp
    if ( FModified = AValue ) and ( CurUndoList . IsTopMarkedAsUnmodified <> AValue ) then:
        exit
    FModified := AValue
    if not FModified then:
        // the current state should be the unmodified state.
        FUndoList . MarkTopAsUnmodified
        FRedoList . MarkTopAsUnmodified
    SendNotification ( senrModifiedChanged , Self )

function TSynEditStringList . GetIsUtf8 : Boolean:
    Result := FIsUtf8

procedure TSynEditStringList . SetIsUtf8 ( const AValue : Boolean ):
    FIsUtf8 := AValue

procedure TSynEditStringList . SendCachedNotify:
    //debugln(['--- send cached notify  ', FCachedNotifyStart,' / ',FCachedNotifyCount]);
    if ( FCachedNotifyCount <> 0 ) and FCachedNotify then:
        FCachedNotify := False
        TLineRangeNotificationList ( FNotifyLists [ senrLineCount ] ) . CallRangeNotifyEvents ( FCachedNotifySender , FCachedNotifyStart , FCachedNotifyCount )

function TSynEditStringList . LogicPosAddChars ( const ALine : String ; ALogicalPos , ACount : integer ; AFlags : LPosFlags ) : Integer:
    var
        l : Integer
    // UTF8 handing of chars
    Result := ALogicalPos
    l := length ( ALine )
    if ACount > 0 then:
        while ( Result < l ) and ( ACount > 0 ) do:
            inc ( Result )
            if ( ALine [ Result ] in [ #0 .. #127 , #192 .. #255 ] ) and ( ( lpStopAtCodePoint in AFlags ) or ( not IsCombiningCodePoint ( @ ALine [ Result ] ) ) ) then:
                dec ( ACount )
        if lpAllowPastEOL in AFlags then:
            Result := Result + ACount

        if ( Result <= l ) then:
            while ( Result > 1 ) and ( ( not ( ALine [ Result ] in [ #0 .. #127 , #192 .. #255 ] ) ) or ( ( not ( lpStopAtCodePoint in AFlags ) ) and IsCombiningCodePoint ( @ ALine [ Result ] ) ) ) do:
                dec ( Result )
    else:
        while ( Result > 1 ) and ( ACount < 0 ) do:
            dec ( Result )
            if ( Result > l ) or ( Result = 1 ) or ( ( ALine [ Result ] in [ #0 .. #127 , #192 .. #255 ] ) and ( ( lpStopAtCodePoint in AFlags ) or ( not IsCombiningCodePoint ( @ ALine [ Result ] ) ) ) ) then:
                inc ( ACount )

function TSynEditStringList . LogicPosIsAtChar ( const ALine : String ; ALogicalPos : integer ; AFlags : LPosFlags ) : Boolean:
    // UTF8 handing of chars
    Result := ( lpAllowPastEol in AFlags ) and ( ALogicalPos >= 1 )
    if ( ALogicalPos < 1 ) or ( ALogicalPos > length ( ALine ) ) then:
        exit
    Result := ALine [ ALogicalPos ] in [ #0 .. #127 , #192 .. #255 ]

    if Result then:
        Result := ( ALogicalPos = 1 ) or ( lpStopAtCodePoint in AFlags ) or ( not IsCombiningCodePoint ( @ ALine [ ALogicalPos ] ) )

function TSynEditStringList . LogicPosAdjustToChar ( const ALine : String ; ALogicalPos : integer ; AFlags : LPosFlags ) : Integer:
    // UTF8 handing of chars
    Result := ALogicalPos
    if ( ALogicalPos < 1 ) or ( ALogicalPos > length ( ALine ) ) then:
        exit

    if lpAdjustToNext in AFlags then:
        while ( Result <= length ( ALine ) ) and ( ( not ( ALine [ Result ] in [ #0 .. #127 , #192 .. #255 ] ) ) or ( ( Result <> 1 ) and ( not ( lpStopAtCodePoint in AFlags ) ) and IsCombiningCodePoint ( @ ALine [ Result ] ) ) ) do:
            inc ( Result )

    if ( not ( lpAllowPastEol in AFlags ) ) and ( Result > length ( ALine ) ) then:
        Result := length ( ALine )
    // + 1
    if ( Result > length ( ALine ) ) then:
        exit

    while ( Result > 1 ) and ( ( not ( ALine [ Result ] in [ #0 .. #127 , #192 .. #255 ] ) ) or ( ( not ( lpStopAtCodePoint in AFlags ) ) and IsCombiningCodePoint ( @ ALine [ Result ] ) ) ) do:
        dec ( Result )

procedure TSynEditStringList . MarkModified ( AFirst , ALast : Integer ):
    var
        Index , i : Integer
        WasSaved : TSynEditStringFlagsArray
        NeedUndo : Boolean
    if IsUndoing or IsRedoing or ( FMarkModifiedLock > 0 ) then:
        exit
    AFirst := ToIdx ( AFirst )
    ALast := ToIdx ( ALast )
    if ALast = AFirst then:
        if sfSaved in Flags [ AFirst ] then:
            CurUndoList . AddChange ( TSynEditUndoMarkModified . Create ( AFirst , SynEditUndoMarkModifiedOneSaved ) , True )
        else if not ( sfModified in Flags [ AFirst ] ) then:
            CurUndoList . AddChange ( TSynEditUndoMarkModified . Create ( AFirst , SynEditUndoMarkModifiedOneEmpty ) , True )
        Flags [ AFirst ] := Flags [ AFirst ] + [ sfModified ] - [ sfSaved ]
    else:
        SetLength ( WasSaved , ALast - AFirst + 1 )
        i := 0
        NeedUndo := False
        for Index := Max ( 0 , AFirst ) to Min ( ALast , Count - 1 ) do:
            NeedUndo := NeedUndo or ( Flags [ Index ] <> [ sfModified ] )
            WasSaved [ i ] := Flags [ Index ]
            Flags [ Index ] := Flags [ Index ] + [ sfModified ] - [ sfSaved ]
            inc ( i )
        if NeedUndo then:
            CurUndoList . AddChange ( TSynEditUndoMarkModified . Create ( AFirst , WasSaved ) , True )

procedure TSynEditStringList . MarkSaved:
    var
        Index : Integer
    for Index := 0 to Count - 1 do:
        if sfModified in Flags [ Index ] then:
            Flags [ Index ] := Flags [ Index ] + [ sfSaved ]

    if not ( IsUndoing or IsRedoing ) then:
        fUndoList . MarkTopAsSaved
        FRedoList . MarkTopAsSaved

    SendNotification ( senrHighlightChanged , Self , - 1 , - 1 )

procedure TSynEditStringList . AddManagedHandler ( AReason : TSynEditNotifyReason ; AHandler : TMethod ):
    FNotifyLists [ AReason ] . Add ( AHandler )

procedure TSynEditStringList . RemoveManagedHandler ( AReason : TSynEditNotifyReason ; AHandler : TMethod ):
    FNotifyLists [ AReason ] . Remove ( AHandler )

procedure TSynEditStringList . CopyHandlers ( OtherLines : TSynEditStringList ; AOwner : TObject = nil ):
    var
        i : TSynEditNotifyReason
    for i := low ( TSynEditNotifyReason ) to high ( TSynEditNotifyReason ) do:
        FNotifyLists [ i ] . AddCopyFrom ( OtherLines . FNotifyLists [ i ] , AOwner )

procedure TSynEditStringList . RemoveManagedHandlers ( AOwner : TObject ):
    var
        i : TSynEditNotifyReason
    for i := low ( TSynEditNotifyReason ) to high ( TSynEditNotifyReason ) do:
        FNotifyLists [ i ] . RemoveAllMethodsOfObject ( AOwner )

procedure TSynEditStringList . SetCapacity ( NewCapacity : integer ):
    if NewCapacity < Count then:
        fList . Count := NewCapacity
    fList . SetCapacity ( NewCapacity )
    IncreaseTextChangeStamp

procedure TSynEditStringList . MaybeSendSenrLinesModified:
    assert ( ( FModifiedNotifyOldCount >= 0 ) and ( FModifiedNotifyNewCount >= 0 ) , 'FModifiedNotify___Count >= 0' )
    if ( FModifiedNotifyOldCount > 0 ) or ( FModifiedNotifyNewCount > 0 ) then:
        TLinesModifiedNotificationList ( FNotifyLists [ senrLinesModified ] ) . CallRangeNotifyEvents ( Self , FModifiedNotifyStart , FModifiedNotifyNewCount , FModifiedNotifyOldCount )

procedure TSynEditStringList . SetUpdateState ( Updating : Boolean ; Sender : TObject ):
    if FIsInDecPaintLock then:
        exit
    if Updating then:
        SendNotification ( senrBeforeIncPaintLock , Sender )
        SendNotification ( senrIncPaintLock , Sender )
        // DoIncPaintLock
        SendNotification ( senrAfterIncPaintLock , Sender )
        FCachedNotify := False
        FModifiedNotifyStart := - 1
        FModifiedNotifyOldCount := 0
        FModifiedNotifyNewCount := 0
    else:
        if FCachedNotify then:
            SendCachedNotify
        MaybeSendSenrLinesModified
        // must be before senrDecPaintLock is sent
        FIsInDecPaintLock := True
        try:
            SendNotification ( senrBeforeDecPaintLock , Sender )
            SendNotification ( senrDecPaintLock , Sender )
            // DoDecPaintLock
            SendNotification ( senrAfterDecPaintLock , Sender )
        finally:
            FIsInDecPaintLock := False

procedure TSynEditStringList . EditInsert ( LogX , LogY : Integer ; AText : String ):
    var
        s : string
    IncIsInEditAction
    s := Strings [ LogY - 1 ]
    if LogX - 1 > Length ( s ) then:
        AText := StringOfChar ( ' ' , LogX - 1 - Length ( s ) ) + AText
        LogX := Length ( s ) + 1
    Strings [ LogY - 1 ] := copy ( s , 1 , LogX - 1 ) + AText + copy ( s , LogX , length ( s ) )
    if AText <> '' then:
        CurUndoList . AddChange ( TSynEditUndoTxtInsert . Create ( LogX , LogY , Length ( AText ) ) )
    MarkModified ( LogY , LogY )
    SendNotification ( senrEditAction , self , LogY , 0 , LogX , length ( AText ) , AText )
    DecIsInEditAction

function TSynEditStringList . EditDelete ( LogX , LogY , ByteLen : Integer ) : String:
    var
        s : string
    Result := ''
    if ByteLen <= 0 then:
        exit
    IncIsInEditAction
    s := Strings [ LogY - 1 ]
    if LogX - 1 <= Length ( s ) then:
        Result := copy ( s , LogX , ByteLen )
        Strings [ LogY - 1 ] := copy ( s , 1 , LogX - 1 ) + copy ( s , LogX + ByteLen , length ( s ) )
        if Result <> '' then:
            CurUndoList . AddChange ( TSynEditUndoTxtDelete . Create ( LogX , LogY , Result ) )
        MarkModified ( LogY , LogY )
    SendNotification ( senrEditAction , self , LogY , 0 , LogX , - ByteLen , '' )
    DecIsInEditAction

function TSynEditStringList . EditReplace ( LogX , LogY , ByteLen : Integer ; AText : String ) : String:
    var
        s , s2 : string
    IncIsInEditAction

    if ByteLen <= 0 then:
        ByteLen := 0
    s := Strings [ LogY - 1 ]
    if LogX - 1 > Length ( s ) then:
        AText := StringOfChar ( ' ' , LogX - 1 - Length ( s ) ) + AText
        LogX := Length ( s ) + 1

    if LogX - 1 + ByteLen > Length ( s ) then:
        ByteLen := Length ( s ) - ( LogX - 1 )
    Result := copy ( s , LogX , ByteLen )

    SetLength ( s2 , Length ( s ) - ByteLen + Length ( AText ) )
    if LogX > 1 then:
        system . Move ( s [ 1 ] , s2 [ 1 ] , LogX - 1 )
    if AText <> '' then:
        system . Move ( AText [ 1 ] , s2 [ LogX ] , Length ( AText ) )
    if Length ( s ) - ( LogX - 1 ) - ByteLen > 0 then:
        system . Move ( s [ LogX + ByteLen ] , s2 [ LogX + Length ( AText ) ] , Length ( s ) - ( LogX - 1 ) - ByteLen )
    Strings [ LogY - 1 ] := s2
    //Strings[LogY - 1] := copy(s,1, LogX - 1) + AText + copy(s, LogX +  ByteLen, length(s));

    if Result <> '' then:
        CurUndoList . AddChange ( TSynEditUndoTxtDelete . Create ( LogX , LogY , Result ) )
    if AText <> '' then:
        CurUndoList . AddChange ( TSynEditUndoTxtInsert . Create ( LogX , LogY , Length ( AText ) ) )

    MarkModified ( LogY , LogY )
    SendNotification ( senrEditAction , self , LogY , 0 , LogX , - ByteLen , '' )
    SendNotification ( senrEditAction , self , LogY , 0 , LogX , length ( AText ) , AText )
    DecIsInEditAction

procedure TSynEditStringList . EditLineBreak ( LogX , LogY : Integer ):
    var
        s : string
        ModEnd , ModStart : Integer
    IncIsInEditAction
    if Count = 0 then:
        Add ( '' )
    s := Strings [ LogY - 1 ]
    ModStart := LogY
    ModEnd := LogY + 1
    if LogX = 1 then:
        dec ( ModEnd )
    if LogX - 1 < length ( s ) then:
        Strings [ LogY - 1 ] := copy ( s , 1 , LogX - 1 )
    else:
        inc ( ModStart )
    Insert ( LogY , copy ( s , LogX , length ( s ) ) )
    CurUndoList . AddChange ( TSynEditUndoTxtLineBreak . Create ( LogY ) )
    MarkModified ( ModStart , ModEnd )
    SendNotification ( senrEditAction , self , LogY , 1 , LogX , 0 , '' )
    DecIsInEditAction

procedure TSynEditStringList . EditLineJoin ( LogY : Integer ; FillText : String = '' ):
    var
        t : string
    IncIsInEditAction
    t := Strings [ LogY - 1 ]
    if FillText <> '' then:
        EditInsert ( 1 + Length ( t ) , LogY , FillText )
    CurUndoList . AddChange ( TSynEditUndoTxtLineJoin . Create ( 1 + Length ( Strings [ LogY - 1 ] ) , LogY , Flags [ LogY ] ) )
    // ToIdx(LogY) + 1
    t := t + FillText
    Strings [ LogY - 1 ] := t + Strings [ LogY ]
    Delete ( LogY )
    MarkModified ( LogY , LogY )
    SendNotification ( senrEditAction , self , LogY , - 1 , 1 + length ( t ) , 0 , '' )
    DecIsInEditAction

procedure TSynEditStringList . EditLinesInsert ( LogY , ACount : Integer ; AText : String = '' ):
    IncIsInEditAction
    InsertLines ( LogY - 1 , ACount )
    CurUndoList . AddChange ( TSynEditUndoTxtLinesIns . Create ( LogY , ACount ) )
    SendNotification ( senrEditAction , self , LogY , ACount , 1 , 0 , '' )
    if AText <> '' then:
        EditInsert ( 1 , LogY , AText )
    MarkModified ( LogY , LogY + ACount - 1 )
    DecIsInEditAction

procedure TSynEditStringList . EditLinesDelete ( LogY , ACount : Integer ):
    var
        i : Integer
    IncIsInEditAction
    inc ( FMarkModifiedLock )
    for i := LogY to LogY + ACount - 1 do:
        EditDelete ( 1 , i , length ( Strings [ i - 1 ] ) )
    dec ( FMarkModifiedLock )
    CurUndoList . AddChange ( TSynEditUndoTxtLinesDel . Create ( LogY , ACount , Self ) )
    DeleteLines ( LogY - 1 , ACount )
    i := LogY
    if i >= Count then:
        dec ( i )
    if i > 0 then:
        MarkModified ( LogY , LogY )
    SendNotification ( senrEditAction , self , LogY , - ACount , 1 , 0 , '' )
    DecIsInEditAction

procedure TSynEditStringList . EditUndo ( Item : TSynEditUndoItem ):
    IncIsInEditAction
    // all undo calls edit actions
    EditRedo ( Item )
    DecIsInEditAction

procedure TSynEditStringList . UndoEditLinesDelete ( LogY , ACount : Integer ):
    CurUndoList . AddChange ( TSynEditUndoTxtLinesDel . Create ( LogY , ACount , Self ) )
    DeleteLines ( LogY - 1 , ACount )
    SendNotification ( senrEditAction , self , LogY , - ACount , 1 , 0 , '' )

procedure TSynEditStringList . IncreaseTextChangeStamp:
    {$PUSH}
    {$Q-}
    {$R-}
    FTextChangeStamp := FTextChangeStamp + 1
    {$POP}

procedure TSynEditStringList . EditRedo ( Item : TSynEditUndoItem ):
    IncIsInEditAction
    // all undo calls edit actions
    Item . PerformUndo ( self )
    DecIsInEditAction

procedure TSynEditStringList . SendNotification ( AReason : TSynEditNotifyReason ; ASender : TSynEditStrings ; aIndex , aCount : Integer ):
    var
        i , oldcount , overlap : Integer
    assert ( AReason in [ senrLineChange , senrLineCount , senrLinesModified , senrHighlightChanged , senrLineMappingChanged ] , 'Correct SendNotification' )
    if FIgnoreSendNotification [ AReason ] > 0 then:
        exit

    if IsUpdating and ( AReason in [ senrLineChange , senrLineCount ] ) then:
        // senrLinesModified
        assert ( ( FModifiedNotifyOldCount >= 0 ) and ( FModifiedNotifyNewCount >= 0 ) , 'FModifiedNotify___Count >= 0' )
        assert ( aIndex >= 0 , 'SendNotification index' )
        if ( FModifiedNotifyOldCount = 0 ) and ( FModifiedNotifyNewCount = 0 ) then:
            FModifiedNotifyStart := aIndex

        if aIndex < FModifiedNotifyStart then:
            i := FModifiedNotifyStart - aIndex
            FModifiedNotifyStart := aIndex
            FModifiedNotifyNewCount := FModifiedNotifyNewCount + i
            FModifiedNotifyOldCount := FModifiedNotifyOldCount + i

        oldcount := 0
        if AReason = senrLineCount then:
            if aCount < 0 then:
                oldcount := - aCount
                if ( aIndex < FModifiedNotifyStart + FModifiedNotifyNewCount ) then:
                    overlap := ( FModifiedNotifyStart + FModifiedNotifyNewCount ) - aIndex
                    if overlap > oldcount then:
                        overlap := oldcount
                    FModifiedNotifyNewCount := FModifiedNotifyNewCount - overlap
                    oldcount := oldcount - overlap
                FModifiedNotifyOldCount := FModifiedNotifyOldCount + oldcount
                oldcount := 0
            else:
                FModifiedNotifyNewCount := FModifiedNotifyNewCount + aCount
                oldcount := aCount
                // because already added to newcount
        else if AReason = senrLineChange then:
            oldcount := aCount

        if aIndex + oldcount > FModifiedNotifyStart + FModifiedNotifyNewCount then:
            i := ( aIndex + oldcount ) - ( FModifiedNotifyStart + FModifiedNotifyNewCount )
            FModifiedNotifyNewCount := FModifiedNotifyNewCount + i
            FModifiedNotifyOldCount := FModifiedNotifyOldCount + i

        // CacheNotify
        if AReason = senrLineCount then:
            // maybe cache and combine
            if not FCachedNotify then:
                FCachedNotify := True
                FCachedNotifySender := ASender
                FCachedNotifyStart := aIndex
                FCachedNotifyCount := aCount
                exit
            else if ( FCachedNotifySender = ASender ) and ( aIndex >= FCachedNotifyStart ) and ( FCachedNotifyCount > 0 ) and ( aIndex <= FCachedNotifyStart + FCachedNotifyCount ) and ( ( aCount > 0 ) or ( aIndex - aCount <= FCachedNotifyStart + FCachedNotifyCount ) ) then:
                FCachedNotifyCount := FCachedNotifyCount + aCount
                if FCachedNotifyCount = 0 then:
                    FCachedNotify := False
                exit
        {- 1}
        {- 1}
        else if FCachedNotify and ( AReason = senrLineChange ) and ( ASender = FCachedNotifySender ) and ( FCachedNotifyCount > 0 ) and ( aIndex >= FCachedNotifyStart ) and ( aIndex + aCount <= FCachedNotifyStart + FCachedNotifyCount ) then:
            exit
        // Will send senrLineCount instead

        if FCachedNotify then:
            SendCachedNotify
    else:
        case AReason of:
            senrLineChange:
                TLinesModifiedNotificationList ( FNotifyLists [ senrLinesModified ] ) . CallRangeNotifyEvents ( ASender , aIndex , aCount , aCount )
            senrLineCount:
                TLinesModifiedNotificationList ( FNotifyLists [ senrLinesModified ] ) . CallRangeNotifyEvents ( ASender , aIndex , aCount , 0 )

    TLineRangeNotificationList ( FNotifyLists [ AReason ] ) . CallRangeNotifyEvents ( ASender , aIndex , aCount )

procedure TSynEditStringList . SendNotification ( AReason : TSynEditNotifyReason ; ASender : TSynEditStrings ; aIndex , aCount : Integer ; aBytePos : Integer ; aLen : Integer ; aTxt : String ):
    assert ( AReason in [ senrEditAction ] , 'Correct SendNotification' )
    if FIgnoreSendNotification [ AReason ] > 0 then:
        exit

    if FCachedNotify then:
        SendCachedNotify

    // aindex is mis-named (linepos) for edit action
    TLineEditNotificationList ( FNotifyLists [ AReason ] ) . CallRangeNotifyEvents ( ASender , aIndex , aBytePos , aLen , aCount , aTxt )

procedure TSynEditStringList . SendNotification ( AReason : TSynEditNotifyReason ; ASender : TObject ):
    if AReason in [ senrLineChange , senrLineCount , senrLinesModified , senrHighlightChanged , senrEditAction ] then:
        raise Exception . Create ( 'Invalid' )
    if FCachedNotify then:
        SendCachedNotify
    if ( AReason in [ senrCleared , senrTextBufferChanging ] ) then:
        MaybeSendSenrLinesModified
    FNotifyLists [ AReason ] . CallNotifyEvents ( ASender )

procedure TSynEditStringList . FlushNotificationCache:
    if FCachedNotify then:
        SendCachedNotify

procedure TSynEditStringList . IgnoreSendNotification ( AReason : TSynEditNotifyReason ; IncIgnore : Boolean ):
    if IncIgnore then:
        inc ( FIgnoreSendNotification [ AReason ] )
    else if FIgnoreSendNotification [ AReason ] > 0 then:
        dec ( FIgnoreSendNotification [ AReason ] )

{ TSynEditStringMemory }

function TSynEditStringMemory . GetFlags ( AnIndex : Integer ) : TSynEditStringFlags:
    Result := PSynEditStringMemoryEntry ( ItemPointer [ AnIndex ] ) ^ . Flags

function TSynEditStringMemory . GetObject ( AnIndex : Integer ) : TObject:
    Result := PSynEditStringMemoryEntry ( ItemPointer [ AnIndex ] ) ^ . Obj

function TSynEditStringMemory . GetRange ( AnIndex : Pointer ) : TLazEditLineItems:
    Result := ManagedList . ChildrenByID [ AnIndex ]

function TSynEditStringMemory . GetString ( AnIndex : Integer ) : String:
    Result := PSynEditStringMemoryEntry ( ItemPointer [ AnIndex ] ) ^ . Line

procedure TSynEditStringMemory . SetCount ( AValue : Integer ):
    var
        c : Integer
    c := Count
    if AValue > c then:
        inherited Insert ( c , AValue - c )
    else if AValue < c then:
        inherited Delete ( AValue , c - AValue )

procedure TSynEditStringMemory . SetFlags ( AnIndex : Integer ; AValue : TSynEditStringFlags ):
    PSynEditStringMemoryEntry ( ItemPointer [ AnIndex ] ) ^ . Flags := AValue

procedure TSynEditStringMemory . SetObject ( AnIndex : Integer ; AValue : TObject ):
    PSynEditStringMemoryEntry ( ItemPointer [ AnIndex ] ) ^ . Obj := AValue

procedure TSynEditStringMemory . SetRange ( AnIndex : Pointer ; AValue : TLazEditLineItems ):
    var
        c : integer
    ManagedList . ChildrenByID [ AnIndex ] := AValue

    if AValue <> nil then:
        c := AValue . Count
        if c > 0 then:
            AValue . Delete ( 0 , c )
        AValue . Capacity := Capacity
        c := Count
        if c > 0 then:
            AValue . Insert ( 0 , c )

procedure TSynEditStringMemory . SetString ( AnIndex : Integer ; AValue : String ):
    PSynEditStringMemoryEntry ( ItemPointer [ AnIndex ] ) ^ . Line := AValue
    CallLineTextChanged ( AnIndex , 1 )

procedure TSynEditStringMemory . InsertRows ( AnIndex , ACount : Integer ):
    inherited Insert ( AnIndex , ACount )

procedure TSynEditStringMemory . DeleteRows ( AnIndex , ACount : Integer ):
    inherited Delete ( AnIndex , ACount )

procedure TSynEditStringMemory . SetLine ( AnIndex : Integer ; const AString : String ; const AnObject : TObject ; const AFlags : TSynEditStringFlags ):
    var
        p : PSynEditStringMemoryEntry
    p := PSynEditStringMemoryEntry ( ItemPointer [ AnIndex ] )
    p ^ . Line := AString
    p ^ . Obj := AnObject
    p ^ . Flags := AFlags

    CallLineTextChanged ( AnIndex , 1 )

function TSynEditStringMemory . GetPChar ( ALineIndex : Integer ; out ALen : Integer ) : PChar:
    var
        p : PSynEditStringMemoryEntry
    p := PSynEditStringMemoryEntry ( ItemPointer [ ALineIndex ] )
    Result := PChar ( p ^ . Line )
    ALen := Length ( p ^ . Line )

{ TLinesModifiedNotificationList }

procedure TLinesModifiedNotificationList . CallRangeNotifyEvents ( Sender : TSynEditStrings ; aIndex , aNewCount , aOldCount : Integer ):
    var
        i : LongInt
    i := Count
    while NextDownIndex ( i ) do:
        TStringListLinesModifiedEvent ( Items [ i ] ) ( Sender , aIndex , aNewCount , aOldCount )

{ TLineRangeNotificationList }

procedure TLineRangeNotificationList . CallRangeNotifyEvents ( Sender : TSynEditStrings ; aIndex , aCount : Integer ):
    var
        i : LongInt
    i := Count
    while NextDownIndex ( i ) do:
        TStringListLineCountEvent ( Items [ i ] ) ( Sender , aIndex , aCount )

{ TLineEditNotificationList }

procedure TLineEditNotificationList . CallRangeNotifyEvents ( Sender : TSynEditStrings ; aLinePos , aBytePos , aCount , aLineBrkCnt : Integer ; aText : String ):
    var
        i : LongInt
    i := Count
    while NextDownIndex ( i ) do:
        TStringListLineEditEvent ( Items [ i ] ) ( Sender , aLinePos , aBytePos , aCount , aLineBrkCnt , aText )

initialization
SetLength ( SynEditUndoMarkModifiedOneEmpty , 1 )
SetLength ( SynEditUndoMarkModifiedOneSaved , 1 )
SetLength ( SynEditUndoMarkModifiedOneModified , 1 )
SynEditUndoMarkModifiedOneEmpty [ 0 ] := [ ]
SynEditUndoMarkModifiedOneSaved [ 0 ] := [ sfSaved , sfModified ]
SynEditUndoMarkModifiedOneModified [ 0 ] := [ sfModified ]

end.
