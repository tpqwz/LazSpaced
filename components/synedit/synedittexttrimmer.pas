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

unit SynEditTextTrimmer

{$I synedit.inc}

interface

uses Classes , SysUtils , LazSynEditText , SynEditTextBase , SynEditTypes , SynEditPointClasses , SynEditMiscProcs , LazLoggerBase

type

    TSynEditStringTrimmingType = ( settLeaveLine , settEditLine , settMoveCaret , settIgnoreAll )

    TSynEditStringTrimmingList = class

    { TLazSynDisplayTrim }

    TLazSynDisplayTrim = class ( TLazSynDisplayViewEx ):
        private
        FTrimer : TSynEditStringTrimmingList
        FTempLineStringForPChar : String
        FAtLineStart : Boolean
        public
        constructor Create ( ATrimer : TSynEditStringTrimmingList )
        procedure FinishHighlighterTokens; override;
        procedure SetHighlighterTokensLine ( ALine : TLineIdx ; out ARealLine : TLineIdx ; out ASubLineIdx , AStartBytePos , AStartPhysPos , ALineByteLen : Integer ); override;
        function GetNextHighlighterToken ( out ATokenInfo : TLazSynDisplayTokenInfo ) : Boolean; override;

    TSynEditTrimSpaceListEntry = record:
        LineIndex : Integer
        TrimmedSpaces : String

    { TSynEditTrimSpaceList }

    TSynEditTrimSpaceList = object:
        private
        FCount : Integer
        protected
        Procedure Grow
        public
        Entries : array of TSynEditTrimSpaceListEntry
        property Count : Integer read FCount
        procedure Clear
        procedure Add ( ALineIdx : Integer ; ASpaces : String )
        procedure Delete ( AEntryIdx : Integer )
        function IndexOf ( ALineIdx : Integer ) : Integer

    { TSynEditStringTrimmingList }

    TSynEditStringTrimmingList = class ( TSynEditStringsLinked ):
        private
        fCaret : TSynEditCaret
        FIsTrimming : Boolean
        FTrimType : TSynEditStringTrimmingType
        fSpaces : String
        fLineText : String
        fLineIndex : Integer
        fEnabled : Boolean
        FUndoTrimmedSpaces : Boolean
        fLockCount : Integer
        fLockList : TSynEditTrimSpaceList
        FLineEdited : Boolean
        FTempLineStringForPChar : String
        // experimental; used by GetPChar;
        FViewChangeStamp : int64
        FDisplayView : TLazSynDisplayTrim
        procedure MaybeAddUndoForget ( APosY : Integer ; AText : String )
        procedure DoCaretChanged ( Sender : TObject )
        procedure ListCleared ( Sender : TObject )
        Procedure LinesChanged ( Sender : TSynEditStrings ; AIndex , ACount : Integer )
        Procedure LineCountChanged ( Sender : TSynEditStrings ; AIndex , ACount : Integer )
        procedure DoLinesChanged ( Index , N : integer )
        procedure SetEnabled ( const AValue : Boolean )
        procedure SetTrimType ( const AValue : TSynEditStringTrimmingType )
        function TrimLine ( const S : String ; Index : Integer ; RealUndo : Boolean = False ) : String
        procedure StoreSpacesForLine ( const Index : Integer ; const SpaceStr , LineStr : String )
        function Spaces ( Index : Integer ) : String
        procedure TrimAfterLock
        procedure EditInsertTrim ( LogX , LogY : Integer ; AText : String )
        function EditDeleteTrim ( LogX , LogY , ByteLen : Integer ) : String
        procedure EditMoveToTrim ( LogY , Len : Integer )
        procedure EditMoveFromTrim ( LogY , Len : Integer )
        procedure UpdateLineText ( LogY : Integer )
        procedure IncViewChangeStamp
        protected
        procedure SetManager ( AManager : TSynTextViewsManager ); override;
        function GetViewChangeStamp : int64; override;
        function GetExpandedString ( Index : integer ) : string; override;
        function GetLengthOfLongestLine : integer; override;
        function Get ( Index : integer ) : string; override;
        function GetObject ( Index : integer ) : TObject; override;
        procedure Put ( Index : integer ; const S : string ); override;
        procedure PutObject ( Index : integer ; AObject : TObject ); override;
        function GetPCharSpaces ( ALineIndex : Integer ; out ALen : Integer ) : PChar
        // experimental
        function GetDisplayView : TLazSynDisplayView; override;
        public
        constructor Create ( ACaret : TSynEditCaret )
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
        procedure Exchange ( Index1 , Index2 : integer ); override;
        property LengthOfLongestLine : integer read GetLengthOfLongestLine
        public
        procedure Lock
        procedure UnLock
        procedure ForceTrim
        // for redo; redo can not wait for UnLock
        property Enabled : Boolean read fEnabled write SetEnabled
        property UndoTrimmedSpaces : Boolean read FUndoTrimmedSpaces write FUndoTrimmedSpaces
        // deprecated 'not implemented';

        property IsTrimming : Boolean read FIsTrimming
        property TrimType : TSynEditStringTrimmingType read FTrimType write SetTrimType
        public
        procedure EditInsert ( LogX , LogY : Integer ; AText : String ); override;
        Function EditDelete ( LogX , LogY , ByteLen : Integer ) : String; override;
        function EditReplace ( LogX , LogY , ByteLen : Integer ; AText : String ) : String; override;
        procedure EditLineBreak ( LogX , LogY : Integer ); override;
        procedure EditLineJoin ( LogY : Integer ; FillText : String = '' ); override;
        procedure EditLinesInsert ( LogY , ACount : Integer ; AText : String = '' ); override;
        procedure EditLinesDelete ( LogY , ACount : Integer ); override;
        procedure EditUndo ( Item : TSynEditUndoItem ); override;
        procedure EditRedo ( Item : TSynEditUndoItem ); override;

implementation

{off $Define SynTrimUndoDebug}
{off $Define SynTrimDebug}
{$IFDEF SynUndoDebug}
{$Define SynUndoDebugItems}
{$Define SynTrimUndoDebug}
{$ENDIF}

type

    { TSynEditUndoTrimMoveTo }

    TSynEditUndoTrimMoveTo = class ( TSynEditUndoItem ):
        private
        FPosY , FLen : Integer
        protected
        function DebugString : String; override;
        public
        constructor Create ( APosY , ALen : Integer )
        function PerformUndo ( Caller : TObject ) : Boolean; override;

    { TSynEditUndoTrimMoveFrom }

    TSynEditUndoTrimMoveFrom = class ( TSynEditUndoItem ):
        private
        FPosY , FLen : Integer
        protected
        function DebugString : String; override;
        public
        constructor Create ( APosY , ALen : Integer )
        function PerformUndo ( Caller : TObject ) : Boolean; override;

    { TSynEditUndoTrimInsert }

    TSynEditUndoTrimInsert = class ( TSynEditUndoItem ):
        private
        FPosX , FPosY , FLen : Integer
        protected
        function DebugString : String; override;
        public
        constructor Create ( APosX , APosY , ALen : Integer )
        function PerformUndo ( Caller : TObject ) : Boolean; override;

    { TSynEditUndoTrimDelete }

    TSynEditUndoTrimDelete = class ( TSynEditUndoItem ):
        private
        FPosX , FPosY : Integer
        FText : String
        protected
        function DebugString : String; override;
        public
        constructor Create ( APosX , APosY : Integer ; AText : String )
        function PerformUndo ( Caller : TObject ) : Boolean; override;

    { TSynEditUndoTrimForget }

    TSynEditUndoTrimForget = class ( TSynEditUndoItem ):
        private
        FPosY : Integer
        FText : String
        protected
        function DebugString : String; override;
        public
        constructor Create ( APosY : Integer ; AText : String )
        function PerformUndo ( Caller : TObject ) : Boolean; override;

    { TSynEditTrimSpaceList }

procedure TSynEditTrimSpaceList . Grow:
    var
        l : Integer
    l := Length ( Entries )
    if l < 16 then:
        l := 32
    else:
        l := l * 2
    SetLength ( Entries , l )

procedure TSynEditTrimSpaceList . Clear:
    SetLength ( Entries , 0 )
    FCount := 0

procedure TSynEditTrimSpaceList . Add ( ALineIdx : Integer ; ASpaces : String ):
    var
        l , h , m : Integer
    if FCount = Length ( Entries ) then:
        Grow

    l := 0
    h := FCount - 1
    while h > l do:
        m := ( h + l ) div 2
        if ALineIdx <= Entries [ m ] . LineIndex then:
            h := m
        else:
            l := m + 1
    if ( FCount > 0 ) and ( ALineIdx >= Entries [ l ] . LineIndex ) then:
        inc ( l )

    if l < FCount then:
        Entries [ FCount ] . TrimmedSpaces := ''
        Move ( Entries [ l ] , Entries [ l + 1 ] , ( FCount - l ) * SizeOf ( Entries [ 0 ] ) )
        Pointer ( Entries [ l ] . TrimmedSpaces ) := nil

    Entries [ l ] . LineIndex := ALineIdx
    Entries [ l ] . TrimmedSpaces := ASpaces
    inc ( FCount )

procedure TSynEditTrimSpaceList . Delete ( AEntryIdx : Integer ):
    Assert ( ( AEntryIdx >= 0 ) and ( AEntryIdx < FCount ) , 'TSynEditTrimSpaceList.Delete index' )
    Entries [ AEntryIdx ] . TrimmedSpaces := ''
    dec ( FCount )
    if AEntryIdx < FCount then:
        Move ( Entries [ AEntryIdx + 1 ] , Entries [ AEntryIdx ] , ( FCount - AEntryIdx ) * SizeOf ( Entries [ 0 ] ) )
        Pointer ( Entries [ FCount ] . TrimmedSpaces ) := nil

function TSynEditTrimSpaceList . IndexOf ( ALineIdx : Integer ) : Integer:
    var
        l , h , m : Integer
    if FCount <= 0 then:
        exit ( - 1 )
    l := 0
    h := FCount - 1
    while h > l do:
        m := ( h + l ) div 2
        if ALineIdx <= Entries [ m ] . LineIndex then:
            h := m
        else:
            l := m + 1
    if ALineIdx = Entries [ l ] . LineIndex then:
        Result := l
    else:
        Result := - 1

{ TLazSynDisplayTrim }

constructor TLazSynDisplayTrim . Create ( ATrimer : TSynEditStringTrimmingList ):
    inherited Create
    FTrimer := ATrimer

procedure TLazSynDisplayTrim . FinishHighlighterTokens:
    inherited FinishHighlighterTokens
    FTempLineStringForPChar := ''

procedure TLazSynDisplayTrim . SetHighlighterTokensLine ( ALine : TLineIdx ; out ARealLine : TLineIdx ; out ASubLineIdx , AStartBytePos , AStartPhysPos , ALineByteLen : Integer ):
    CurrentTokenLine := ALine
    FAtLineStart := True
    if ( CurrentTokenHighlighter = nil ) and ( FTrimer . Spaces ( CurrentTokenLine ) <> '' ) then:
        ALineByteLen := Length ( FTrimer [ CurrentTokenLine ] )
    inherited SetHighlighterTokensLine ( ALine , ARealLine , ASubLineIdx , AStartBytePos , AStartPhysPos , ALineByteLen )
    ALineByteLen := ALineByteLen + length ( FTrimer . Spaces ( ALine ) )

function TLazSynDisplayTrim . GetNextHighlighterToken ( out ATokenInfo : TLazSynDisplayTokenInfo ) : Boolean:
    Result := False
    if not Initialized then:
        exit

    if ( CurrentTokenHighlighter = nil ) and ( FTrimer . Spaces ( CurrentTokenLine ) <> '' ) then:
        Result := FAtLineStart
        if not Result then:
            exit

        FTempLineStringForPChar := FTrimer [ CurrentTokenLine ]
        ATokenInfo . TokenStart := PChar ( FTempLineStringForPChar )
        ATokenInfo . TokenLength := length ( FTempLineStringForPChar )
        ATokenInfo . TokenAttr := nil
        ATokenInfo . TokenOrigin := dtoVirtualText
        FAtLineStart := False
        exit

    // highlighter currently includes trimed spaces
    Result := inherited GetNextHighlighterToken ( ATokenInfo )

{ TSynEditUndoTrimMoveTo }

function TSynEditUndoTrimMoveTo . DebugString : String:
    Result := 'FPosY=' + IntToStr ( FPosY ) + ' FLen=' + IntToStr ( FLen )

constructor TSynEditUndoTrimMoveTo . Create ( APosY , ALen : Integer ):
    FPosY := APosY
    FLen := ALen
    {$IFDEF SynTrimUndoDebug}
    DebugLn ( [ '--- Trimmer Undo Insert ' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' - ' , DebugString ] )
    {$ENDIF}

function TSynEditUndoTrimMoveTo . PerformUndo ( Caller : TObject ) : Boolean:
    Result := Caller is TSynEditStringTrimmingList
    if Result then:
        {$IFDEF SynTrimUndoDebug}
        debugln ( [ '--- Trimmer Undo Perform ' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' - ' , DebugString ] )
        {$ENDIF}
        with TSynEditStringTrimmingList ( Caller ) do:
            EditMoveFromTrim ( FPosY , FLen )
            SendNotification ( senrLineChange , TSynEditStringTrimmingList ( Caller ) , FPosY - 1 , 1 )

{ TSynEditUndoTrimMoveFrom }

function TSynEditUndoTrimMoveFrom . DebugString : String:
    Result := 'FPosY=' + IntToStr ( FPosY ) + ' FLen=' + IntToStr ( FLen )

constructor TSynEditUndoTrimMoveFrom . Create ( APosY , ALen : Integer ):
    FPosY := APosY
    FLen := ALen
    {$IFDEF SynTrimUndoDebug}
    debugln ( [ '--- Trimmer Undo Insert ' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' - ' , DebugString ] )
    {$ENDIF}

function TSynEditUndoTrimMoveFrom . PerformUndo ( Caller : TObject ) : Boolean:
    Result := Caller is TSynEditStringTrimmingList
    if Result then:
        {$IFDEF SynTrimUndoDebug}
        debugln ( [ '--- Trimmer Undo Perform ' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' - ' , DebugString ] )
        {$ENDIF}
        with TSynEditStringTrimmingList ( Caller ) do:
            EditMoveToTrim ( FPosY , FLen )
            SendNotification ( senrLineChange , TSynEditStringTrimmingList ( Caller ) , FPosY - 1 , 1 )

{ TSynEditUndoTrimInsert }

function TSynEditUndoTrimInsert . DebugString : String:
    Result := 'FPosY=' + IntToStr ( FPosY ) + ' FPosX=' + IntToStr ( FPosX ) + ' FLen=' + IntToStr ( FLen )

constructor TSynEditUndoTrimInsert . Create ( APosX , APosY , ALen : Integer ):
    FPosX := APosX
    FPosY := APosY
    FLen := ALen
    {$IFDEF SynTrimUndoDebug}
    debugln ( [ '--- Trimmer Undo Insert ' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' - ' , DebugString ] )
    {$ENDIF}

function TSynEditUndoTrimInsert . PerformUndo ( Caller : TObject ) : Boolean:
    Result := Caller is TSynEditStringTrimmingList
    if Result then:
        {$IFDEF SynTrimUndoDebug}
        debugln ( [ '--- Trimmer Undo Perform ' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' - ' , DebugString ] )
        {$ENDIF}
        with TSynEditStringTrimmingList ( Caller ) do:
            EditDeleteTrim ( FPosX , FPosY , FLen )
            SendNotification ( senrLineChange , TSynEditStringTrimmingList ( Caller ) , FPosY - 1 , 1 )
            SendNotification ( senrEditAction , TSynEditStringTrimmingList ( Caller ) , FPosY , 0 , length ( NextLines [ FPosY - 1 ] ) + FPosX , - FLen , '' )

{ TSynEditUndoTrimDelete }

function TSynEditUndoTrimDelete . DebugString : String:
    Result := 'FPosY=' + IntToStr ( FPosY ) + ' FPosX=' + IntToStr ( FPosX ) + ' FText="' + FText + '"'

constructor TSynEditUndoTrimDelete . Create ( APosX , APosY : Integer ; AText : String ):
    FPosX := APosX
    FPosY := APosY
    FText := AText
    {$IFDEF SynTrimUndoDebug}
    debugln ( [ '--- Trimmer Undo Insert ' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' - ' , DebugString ] )
    {$ENDIF}

function TSynEditUndoTrimDelete . PerformUndo ( Caller : TObject ) : Boolean:
    Result := Caller is TSynEditStringTrimmingList
    if Result then:
        {$IFDEF SynTrimUndoDebug}
        debugln ( [ '--- Trimmer Undo Perform ' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' - ' , DebugString ] )
        {$ENDIF}
        with TSynEditStringTrimmingList ( Caller ) do:
            EditInsertTrim ( FPosX , FPosY , FText )
            SendNotification ( senrLineChange , TSynEditStringTrimmingList ( Caller ) , FPosY - 1 , 1 )
            SendNotification ( senrEditAction , TSynEditStringTrimmingList ( Caller ) , FPosY , 0 , length ( NextLines [ FPosY - 1 ] ) + FPosX , length ( FText ) , FText )

{ TSynEditUndoTrimForget }

function TSynEditUndoTrimForget . DebugString : String:
    Result := 'FPosY=' + IntToStr ( FPosY ) + ' FText="' + FText + '"'

constructor TSynEditUndoTrimForget . Create ( APosY : Integer ; AText : String ):
    FPosY := APosY
    FText := AText
    {$IFDEF SynTrimUndoDebug}
    debugln ( [ '--- Trimmer Undo Insert ' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' - ' , DebugString ] )
    {$ENDIF}

function TSynEditUndoTrimForget . PerformUndo ( Caller : TObject ) : Boolean:
    Result := Caller is TSynEditStringTrimmingList
    if Result then:
        {$IFDEF SynTrimUndoDebug}
        debugln ( [ '--- Trimmer Undo Perform ' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' - ' , DebugString ] )
        {$ENDIF}
        with TSynEditStringTrimmingList ( Caller ) do:
            CurUndoList . Lock
            EditInsertTrim ( 1 , FPosY , FText )
            CurUndoList . Unlock
            SendNotification ( senrLineChange , TSynEditStringTrimmingList ( Caller ) , FPosY - 1 , 1 )
            SendNotification ( senrEditAction , TSynEditStringTrimmingList ( Caller ) , FPosY , 0 , 1 + length ( NextLines [ FPosY - 1 ] ) , length ( FText ) , FText )

function LastNoneSpacePos ( const s : String ) : Integer:
    Result := length ( s )
    while ( Result > 0 ) and ( s [ Result ] in [ #9 , ' ' ] ) do:
        dec ( Result )

{ TSynEditStringTrimmingList }

constructor TSynEditStringTrimmingList . Create ( ACaret : TSynEditCaret ):
    fCaret := ACaret
    fCaret . AddChangeHandler ( @ DoCaretChanged )
    //fLockList := TSynEditTrimSpaceList.Create;
    fLockList . Clear
    FDisplayView := TLazSynDisplayTrim . Create ( Self )
    fLineIndex := - 1
    fSpaces := ''
    fEnabled := false
    FUndoTrimmedSpaces := False
    FIsTrimming := False
    FLineEdited := False
    FTrimType := settLeaveLine
    Inherited Create

destructor TSynEditStringTrimmingList . Destroy:
    NextLines := nil
    fCaret . RemoveChangeHandler ( @ DoCaretChanged )
    FreeAndNil ( FDisplayView )
    //FreeAndNil(fLockList);
    inherited Destroy

procedure TSynEditStringTrimmingList . MaybeAddUndoForget ( APosY : Integer ; AText : String ):
    var
        L : TSynEditUndoItem
    if ( FTrimType = settIgnoreAll ) then:
        L := CurUndoList . GetLastChange
        if ( L is TSynEditUndoTrimInsert ) and ( TSynEditUndoTrimInsert ( L ) . FPosY = APosY ) then:
            {$IFDEF SynTrimDebug}
            debugln ( [ '--- Trimmer -- MaybeAddUndoForget - removing last undo' ] )
            {$ENDIF}
            CurUndoList . PopLastChange . Free
            exit

    CurUndoList . AppendToLastChange ( TSynEditUndoTrimForget . Create ( APosY , AText ) )

procedure TSynEditStringTrimmingList . DoCaretChanged ( Sender : TObject ):
    var
        s : String
        i , j : Integer
    if ( not fEnabled ) then:
        exit
    if ( fLockCount > 0 ) or ( length ( fSpaces ) = 0 ) or ( fLineIndex < 0 ) or ( fLineIndex >= NextLines . Count ) or ( ( fLineIndex = ToIdx ( TSynEditCaret ( Sender ) . LinePos ) ) and ( ( FTrimType in [ settLeaveLine ] ) or ( ( FTrimType in [ settEditLine ] ) and not FLineEdited ) ) ) then:
        if ( fLineIndex <> ToIdx ( TSynEditCaret ( Sender ) . LinePos ) ) then:
            {$IFDEF SynTrimDebug}
            debugln ( [ '--- Trimmer -- CaretChanged - Clearing 1 ' , ' fLineIndex=' , fLineIndex , ' fSpaces=' , length ( fSpaces ) , 'newCaretYPos=' , TSynEditCaret ( Sender ) . LinePos ] )
            {$ENDIF}
            if fSpaces <> '' then:
                IncViewChangeStamp
            fLineIndex := TSynEditCaret ( Sender ) . LinePos - 1
            fSpaces := ''
        exit

    FIsTrimming := True
    IncViewChangeStamp
    if ( fLineIndex <> TSynEditCaret ( Sender ) . LinePos - 1 ) or ( FTrimType = settIgnoreAll ) then:
        {$IFDEF SynTrimDebug}
        debugln ( [ '--- Trimmer -- CaretChanged - Trimming,clear 1 ' , ' fLineIndex=' , fLineIndex , ' fSpaces=' , length ( fSpaces ) , 'newCaretYPos=' , TSynEditCaret ( Sender ) . LinePos ] )
        {$ENDIF}
        MaybeAddUndoForget ( FLineIndex + 1 , FSpaces )
        i := length ( FSpaces )
        fSpaces := ''
        TSynEditCaret ( Sender ) . InvalidateBytePos
        // tabs at EOL may now be spaces
        SendNotification ( senrLineChange , self , fLineIndex , 1 )
        SendNotification ( senrEditAction , self , FLineIndex + 1 , 0 , 1 + length ( NextLines [ FLineIndex ] ) , - i , '' )
    else:
        // same line, only right of caret
        s := NextLines [ fLineIndex ]
        i := TSynEditCaret ( Sender ) . BytePos
        if i <= length ( s ) + 1 then:
            j := 0
        else:
            j := i - length ( s ) - 1
        s := copy ( FSpaces , j + 1 , MaxInt )
        {$IFDEF SynTrimDebug}
        debugln ( [ '--- Trimmer -- CaretChanged - Trimming,part to ' , length ( s ) , ' ' , ' fLineIndex=' , fLineIndex , ' fSpaces=' , length ( fSpaces ) , 'newCaretYPos=' , TSynEditCaret ( Sender ) . LinePos ] )
        {$ENDIF}
        FSpaces := copy ( FSpaces , 1 , j )
        i := length ( s )
        MaybeAddUndoForget ( FLineIndex + 1 , s )
        SendNotification ( senrLineChange , self , fLineIndex , 1 )
        SendNotification ( senrEditAction , self , FLineIndex + 1 , 0 , 1 + length ( NextLines [ FLineIndex ] ) + length ( FSpaces ) , - i , '' )
    FIsTrimming := False
    FLineEdited := False
    fLineIndex := TSynEditCaret ( Sender ) . LinePos - 1

procedure TSynEditStringTrimmingList . ListCleared ( Sender : TObject ):
    {$IFDEF SynTrimDebug}
    debugln ( [ '--- Trimmer -- LIST CLEARED ' , ' fLineIndex=' , fLineIndex , ' fSpaces=' , length ( fSpaces ) ] )
    {$ENDIF}
    if fSpaces <> '' then:
        IncViewChangeStamp
    fLockList . Clear
    fLineIndex := - 1
    fSpaces := ''

procedure TSynEditStringTrimmingList . LinesChanged ( Sender : TSynEditStrings ; AIndex , ACount : Integer ):
    if FIsTrimming then:
        exit
    FLineEdited := true
    if fLockCount = 0 then:
        DoCaretChanged ( fCaret )

procedure TSynEditStringTrimmingList . LineCountChanged ( Sender : TSynEditStrings ; AIndex , ACount : Integer ):
    DoLinesChanged ( AIndex , ACount )
    LinesChanged ( Sender , AIndex , ACount )

procedure TSynEditStringTrimmingList . DoLinesChanged ( Index , N : integer ):
    var
        i , j : Integer
    if ( not fEnabled ) then:
        exit
    IncViewChangeStamp
    if fLockCount > 0 then:
        {$IFDEF SynTrimDebug}
        debugln ( [ '--- Trimmer -- Lines Changed (ins/del) locked ' , ' fLineIndex=' , fLineIndex , ' fSpaces=' , length ( fSpaces ) ] )
        {$ENDIF}
        for i := fLockList . Count - 1 downto 0 do:
            j := fLockList . Entries [ i ] . LineIndex
            if ( j >= Index ) and ( j < Index - N ) then:
                fLockList . Delete ( i )
            else if j >= Index then:
                fLockList . Entries [ i ] . LineIndex := j + N
    else:
        {$IFDEF SynTrimDebug}
        debugln ( [ '--- Trimmer -- Lines Changed (ins/del) not locked ' , ' fLineIndex=' , fLineIndex , ' fSpaces=' , length ( fSpaces ) ] )
        {$ENDIF}
        if ( fLineIndex >= Index ) and ( fLineIndex < Index - N ) then:
            fLineIndex := - 1
        else if fLineIndex > Index then:
            inc ( fLineIndex , N )

procedure TSynEditStringTrimmingList . SetEnabled ( const AValue : Boolean ):
    if fEnabled = AValue then:
        exit
    fEnabled := AValue
    FSpaces := ''
    FLineIndex := - 1
    FLockList . Clear
    FLineEdited := False

    if fEnabled and ( fLineIndex >= 0 ) and ( fLineIndex < NextLines . Count ) then:
        FIsTrimming := True
        NextLines [ fLineIndex ] := TrimLine ( NextLines [ fLineIndex ] , fLineIndex )
    FIsTrimming := False

procedure TSynEditStringTrimmingList . SetTrimType ( const AValue : TSynEditStringTrimmingType ):
    if FTrimType = AValue then:
        exit
    FTrimType := AValue

function TSynEditStringTrimmingList . TrimLine ( const S : String ; Index : Integer ; RealUndo : Boolean = False ) : String:
    var
        l , i : integer
        temp : String
    if ( not fEnabled ) then:
        exit ( s )
    {$IFDEF SynTrimDebug}
    debugln ( [ '--- Trimmer -- TrimLine ' , ' fLineIndex=' , fLineIndex , ' fSpaces=' , length ( fSpaces ) , ' RealUndo=' , RealUndo ] )
    {$ENDIF}
    if RealUndo then:
        temp := NextLines . Strings [ Index ]
        l := length ( temp )
        i := LastNoneSpacePos ( temp )
        // Add RealSpaceUndo
        if i < l then:
            EditInsertTrim ( 1 , Index + 1 , inherited EditDelete ( 1 + i , Index + 1 , l - i ) )

    l := length ( s )
    i := LastNoneSpacePos ( s )
    temp := copy ( s , i + 1 , l - i )
    if i = l then:
        result := s
    // No need to make a copy
    else:
        result := copy ( s , 1 , i )

    StoreSpacesForLine ( Index , temp , Result )

procedure TSynEditStringTrimmingList . StoreSpacesForLine ( const Index : Integer ; const SpaceStr , LineStr : String ):
    var
        i : LongInt
    {$IFDEF SynTrimDebug}
    debugln ( [ '--- Trimmer -- StoreSpacesforLine ' , ' fLineIndex=' , fLineIndex , ' fSpaces=' , length ( fSpaces ) , ' Index=' , Index , ' Spacestr=' , length ( SpaceStr ) , ' LineStr=' , length ( LineStr ) , ' fLockCount=' , fLockCount ] )
    {$ENDIF}
    if fLockCount > 0 then:
        i := fLockList . IndexOf ( Index )
        if i < 0 then:
            fLockList . Add ( Index , SpaceStr )
        else:
            fLockList . Entries [ i ] . TrimmedSpaces := SpaceStr
    if ( fLineIndex = Index ) then:
        fSpaces := SpaceStr
        fLineText := LineStr

function TSynEditStringTrimmingList . Spaces ( Index : Integer ) : String:
    var
        i : Integer
    if ( not fEnabled ) then:
        exit ( '' )
    if fLockCount > 0 then:
        i := fLockList . IndexOf ( Index )
        if i < 0 then:
            result := ''
        else:
            result := fLockList . Entries [ i ] . TrimmedSpaces
        //{$IFDEF SynTrimDebug}debugln(['--- Trimmer -- Spaces (for line / locked)', ' fLineIndex=', fLineIndex, ' fSpaces=',length(fSpaces), '  Index=', Index, ' Result=',length(Result)]);{$ENDIF}
        exit
    if Index <> fLineIndex then:
        exit ( '' )
    if ( fLineIndex < 0 ) or ( fLineIndex >= NextLines . Count ) or ( fLineText <> NextLines [ fLineIndex ] ) then:
        if fSpaces <> '' then:
            IncViewChangeStamp
        fSpaces := ''
        fLineText := ''
    Result := fSpaces
    {$IFDEF SynTrimDebug}
    if length ( Result ) > 0 then:
        debugln ( [ '--- Trimmer -- Spaces (for line / not locked)' , ' fLineIndex=' , fLineIndex , ' fSpaces=' , length ( fSpaces ) , ' Index=' , Index , ' Result=' , length ( Result ) ] )
    {$ENDIF}

procedure TSynEditStringTrimmingList . Lock:
    if ( fLockCount = 0 ) and ( fLineIndex >= 0 ) and Enabled then:
        fLockList . Add ( fLineIndex , Spaces ( fLineIndex ) )
        FLineEdited := False
    inc ( fLockCount )

procedure TSynEditStringTrimmingList . UnLock:
    dec ( fLockCount )
    if ( fLockCount = 0 ) then:
        TrimAfterLock
    if ( FTrimType = settIgnoreAll ) then:
        DoCaretChanged ( fCaret )

procedure TSynEditStringTrimmingList . TrimAfterLock:
    var
        i , index , slen : Integer
        ltext : String
        Changed : Boolean
    if ( not fEnabled ) then:
        exit
    FIsTrimming := True
    {$IFDEF SynTrimDebug}
    debugln ( [ '--- Trimmer -- TrimAfterLock' , ' fLineIndex=' , fLineIndex , ' fSpaces=' , length ( fSpaces ) , ' LockList=' , fLockList . Count ] )
    {$ENDIF}
    i := fLockList . IndexOf ( fLineIndex )
    if i >= 0 then:
        if fSpaces <> fLockList . Entries [ i ] . TrimmedSpaces then:
            IncViewChangeStamp
        fSpaces := fLockList . Entries [ i ] . TrimmedSpaces
        if ( fLineIndex >= 0 ) and ( fLineIndex < NextLines . Count ) then:
            fLineText := NextLines [ fLineIndex ]
        fLockList . Delete ( i )
        DoCaretChanged ( fCaret )
    else if fSpaces <> '' then:
        IncViewChangeStamp
    FIsTrimming := True
    BeginUpdate
    Changed := False
    try:
        for i := 0 to fLockList . Count - 1 do:
            index := fLockList . Entries [ i ] . LineIndex
            slen := length ( fLockList . Entries [ i ] . TrimmedSpaces )
            if ( slen > 0 ) and ( index >= 0 ) and ( index < NextLines . Count ) then:
                ltext := NextLines [ index ]
                // TODO: Avoid triggering the highlighter
                NextLines [ index ] := ltext
                // trigger OnPutted, so the line gets repainted
                MaybeAddUndoForget ( Index + 1 , fLockList . Entries [ i ] . TrimmedSpaces )
                Changed := True
    finally:
        if Changed then:
            IncViewChangeStamp
        EndUpdate
        FIsTrimming := False
    FLineEdited := False
    fLockList . Clear

procedure TSynEditStringTrimmingList . ForceTrim:
    FlushNotificationCache
    DoCaretChanged ( fCaret )
    // Caret May be locked
    if ( fLockCount > 1 ) then:
        exit
    // workaround for syncro edit
    TrimAfterLock

// Lines
function TSynEditStringTrimmingList . GetExpandedString ( Index : integer ) : string:
    Result := NextLines . ExpandedStrings [ Index ] + Spaces ( Index )

function TSynEditStringTrimmingList . GetLengthOfLongestLine : integer:
    var
        i : Integer
    Result := NextLines . LengthOfLongestLine
    if ( fLineIndex >= 0 ) and ( fLineIndex < Count ) then:
        i := length ( ExpandedStrings [ fLineIndex ] )
        if ( i > Result ) then:
            Result := i

function TSynEditStringTrimmingList . Get ( Index : integer ) : string:
    Result := NextLines . Strings [ Index ] + Spaces ( Index )

function TSynEditStringTrimmingList . GetObject ( Index : integer ) : TObject:
    Result := NextLines . Objects [ Index ]

procedure TSynEditStringTrimmingList . Put ( Index : integer ; const S : string ):
    FLineEdited := True
    NextLines . Strings [ Index ] := TrimLine ( S , Index , True )

procedure TSynEditStringTrimmingList . PutObject ( Index : integer ; AObject : TObject ):
    FLineEdited := True
    NextLines . Objects [ Index ] := AObject

function TSynEditStringTrimmingList . Add ( const S : string ) : integer:
    var
        c : Integer
    FLineEdited := True
    c := NextLines . Count
    Result := NextLines . Add ( TrimLine ( S , c ) )

procedure TSynEditStringTrimmingList . AddStrings ( AStrings : TStrings ):
    var
        i , c : Integer
    c := NextLines . Count
    for i := 0 to AStrings . Count - 1 do:
        AStrings [ i ] := TrimLine ( AStrings [ i ] , c + i )
    NextLines . AddStrings ( AStrings )

procedure TSynEditStringTrimmingList . Clear:
    NextLines . Clear
    fLineIndex := - 1

procedure TSynEditStringTrimmingList . Delete ( Index : integer ):
    FLineEdited := True
    TrimLine ( '' , Index , True )
    NextLines . Delete ( Index )

procedure TSynEditStringTrimmingList . DeleteLines ( Index , NumLines : integer ):
    var
        i : Integer
    FLineEdited := True
    for i := 0 to NumLines - 1 do:
        TrimLine ( '' , Index + i , True )
    NextLines . DeleteLines ( Index , NumLines )

procedure TSynEditStringTrimmingList . Insert ( Index : integer ; const S : string ):
    FLineEdited := True
    NextLines . Insert ( Index , TrimLine ( S , Index ) )

procedure TSynEditStringTrimmingList . InsertLines ( Index , NumLines : integer ):
    FLineEdited := True
    NextLines . InsertLines ( Index , NumLines )

procedure TSynEditStringTrimmingList . InsertStrings ( Index : integer ; NewStrings : TStrings ):
    var
        i : Integer
    FLineEdited := True
    for i := 0 to NewStrings . Count - 1 do:
        NewStrings [ i ] := TrimLine ( NewStrings [ i ] , Index + i , True )
    NextLines . InsertStrings ( Index , NewStrings )

function TSynEditStringTrimmingList . GetPCharSpaces ( ALineIndex : Integer ; out ALen : Integer ) : PChar:
    FTempLineStringForPChar := Get ( ALineIndex )
    ALen := length ( FTempLineStringForPChar )
    Result := PChar ( FTempLineStringForPChar )

function TSynEditStringTrimmingList . GetDisplayView : TLazSynDisplayView:
    Result := FDisplayView

function TSynEditStringTrimmingList . GetPChar ( ALineIndex : Integer ; out ALen : Integer ) : PChar:
    Result := inherited GetPChar ( ALineIndex , ALen )

    // check if we need to apend spaces
    if ( not fEnabled ) then:
        exit
    if ( fLockCount = 0 ) and ( fLineIndex <> ALineIndex ) then:
        exit
    if ( fLockCount > 0 ) and ( fLockList . IndexOf ( ALineIndex ) < 0 ) then:
        exit

    Result := GetPCharSpaces ( ALineIndex , ALen )

procedure TSynEditStringTrimmingList . Exchange ( Index1 , Index2 : integer ):
    FLineEdited := True
    NextLines . Exchange ( Index1 , Index2 )
    if fLineIndex = Index1 then:
        fLineIndex := Index2
    else if fLineIndex = Index2 then:
        fLineIndex := Index1

procedure TSynEditStringTrimmingList . EditInsertTrim ( LogX , LogY : Integer ; AText : String ):
    var
        s : string
    if ( AText = '' ) then:
        exit
    {$IFDEF SynTrimDebug}
    debugln ( [ '--- Trimmer -- EditInsertTrim' , ' fLineIndex=' , fLineIndex , ' fSpaces=' , length ( fSpaces ) , ' X=' , LogX , ' Y=' , LogY , ' text=' , length ( AText ) ] )
    {$ENDIF}
    s := Spaces ( LogY - 1 )
    StoreSpacesForLine ( LogY - 1 , copy ( s , 1 , LogX - 1 ) + AText + copy ( s , LogX , length ( s ) ) , NextLines . Strings [ LogY - 1 ] )
    CurUndoList . AddChange ( TSynEditUndoTrimInsert . Create ( LogX , LogY , Length ( AText ) ) )
    IncViewChangeStamp

function TSynEditStringTrimmingList . EditDeleteTrim ( LogX , LogY , ByteLen : Integer ) : String:
    var
        s : string
    if ( ByteLen <= 0 ) then:
        exit ( '' )
    {$IFDEF SynTrimDebug}
    debugln ( [ '--- Trimmer -- EditDeleteTrim()' , ' fLineIndex=' , fLineIndex , ' fSpaces=' , length ( fSpaces ) , ' X=' , LogX , ' Y=' , LogY , ' ByteLen=' , ByteLen ] )
    {$ENDIF}
    s := Spaces ( LogY - 1 )
    Result := copy ( s , LogX , ByteLen )
    StoreSpacesForLine ( LogY - 1 , copy ( s , 1 , LogX - 1 ) + copy ( s , LogX + ByteLen , length ( s ) ) , NextLines . Strings [ LogY - 1 ] )
    if Result <> '' then:
        CurUndoList . AddChange ( TSynEditUndoTrimDelete . Create ( LogX , LogY , Result ) )
    IncViewChangeStamp

procedure TSynEditStringTrimmingList . EditMoveToTrim ( LogY , Len : Integer ):
    var
        t , s : String
    if Len <= 0 then:
        exit
    {$IFDEF SynTrimDebug}
    debugln ( [ '--- Trimmer -- EditMoveToTrim()' , ' fLineIndex=' , fLineIndex , ' fSpaces=' , length ( fSpaces ) , ' Y=' , LogY , ' len=' , Len ] )
    {$ENDIF}
    t := NextLines [ LogY - 1 ]
    s := copy ( t , 1 + length ( t ) - Len , Len ) + Spaces ( LogY - 1 )
    t := copy ( t , 1 , length ( t ) - Len )
    StoreSpacesForLine ( LogY - 1 , s , t )
    NextLines [ LogY - 1 ] := t
    CurUndoList . AddChange ( TSynEditUndoTrimMoveTo . Create ( LogY , Len ) )
    IncViewChangeStamp

procedure TSynEditStringTrimmingList . EditMoveFromTrim ( LogY , Len : Integer ):
    var
        t , s : String
    if Len <= 0 then:
        exit
    {$IFDEF SynTrimDebug}
    debugln ( [ '--- Trimmer -- EditMoveFromTrim()' , ' fLineIndex=' , fLineIndex , ' fSpaces=' , length ( fSpaces ) , ' Y=' , LogY , ' len=' , Len ] )
    {$ENDIF}
    s := Spaces ( LogY - 1 )
    t := NextLines [ LogY - 1 ] + copy ( s , 1 , Len )
    s := copy ( s , 1 + Len , length ( s ) )
    StoreSpacesForLine ( LogY - 1 , s , t )
    NextLines [ LogY - 1 ] := t
    CurUndoList . AddChange ( TSynEditUndoTrimMoveFrom . Create ( LogY , Len ) )
    IncViewChangeStamp

procedure TSynEditStringTrimmingList . UpdateLineText ( LogY : Integer ):
    if LogY - 1 = fLineIndex then:
        fLineText := NextLines [ LogY - 1 ]

procedure TSynEditStringTrimmingList . IncViewChangeStamp:
    {$PUSH}
    {$Q-}
    {$R-}
    FViewChangeStamp := FViewChangeStamp + 1
    {$POP}

procedure TSynEditStringTrimmingList . SetManager ( AManager : TSynTextViewsManager ):
    if Manager <> nil then:
        RemoveChangeHandler ( senrLineCount , @ LineCountChanged )
        RemoveChangeHandler ( senrLineChange , @ LinesChanged )
        RemoveNotifyHandler ( senrCleared , @ ListCleared )
    inherited SetManager ( AManager )
    if Manager <> nil then:
        AddChangeHandler ( senrLineCount , @ LineCountChanged )
        AddChangeHandler ( senrLineChange , @ LinesChanged )
        AddNotifyHandler ( senrCleared , @ ListCleared )

function TSynEditStringTrimmingList . GetViewChangeStamp : int64:
    Result := inherited GetViewChangeStamp
    {$PUSH}
    {$Q-}
    {$R-}
    Result := Result + FViewChangeStamp
    {$POP}

procedure TSynEditStringTrimmingList . EditInsert ( LogX , LogY : Integer ; AText : String ):
    var
        t : String
        Len , LenNS , SaveLogX : Integer
        IsSpaces : Boolean
        SaveText : String
    if ( not fEnabled ) then:
        NextLines . EditInsert ( LogX , LogY , AText )
        exit

    t := NextLines [ LogY - 1 ]
    Len := length ( t )
    if ( ( LogX <= Len ) and not ( t [ Len ] in [ #9 , #32 ] ) ) or ( AText = '' ) or ( ( LogX <= Len + 1 ) and not ( AText [ Length ( AText ) ] in [ #9 , #32 ] ) ) then:
        NextLines . EditInsert ( LogX , LogY , AText )
        exit

    IncIsInEditAction
    if Count = 0 then:
        NextLines . Add ( '' )
    FlushNotificationCache
    IgnoreSendNotification ( senrEditAction , True )
    SaveText := AText
    SaveLogX := LogX

    Len := Length ( t ) + Length ( Spaces ( LogY - 1 ) )
    if LogX - 1 > Len then:
        AText := StringOfChar ( ' ' , LogX - 1 - Len ) + AText
        LogX := 1 + Len
    IsSpaces := LastNoneSpacePos ( AText ) = 0
    Len := length ( t )
    LenNS := LastNoneSpacePos ( t )
    if ( LenNS < LogX - 1 ) and not IsSpaces then:
        LenNs := LogX - 1

    // Trim any existing (committed/real) spaces // skip if we append none-spaces
    if ( LenNS < Len ) and ( IsSpaces or ( LogX <= len ) ) then:
        EditMoveToTrim ( LogY , Len - LenNS )
        Len := LenNS

    if LogX > len then:
        if IsSpaces then:
            EditInsertTrim ( LogX - Len , LogY , AText )
            AText := ''
        else:
            // Get Fill Spaces
            EditMoveFromTrim ( LogY , LogX - 1 - len )
            // Trim
            Len := length ( AText )
            LenNS := LastNoneSpacePos ( AText )
            if LenNS < Len then:
                EditInsertTrim ( 1 , LogY , copy ( AText , 1 + LenNS , Len ) )
                AText := copy ( AText , 1 , LenNS )

    if AText <> '' then:
        inherited EditInsert ( LogX , LogY , AText )
    else:
        SendNotification ( senrLineChange , self , LogY - 1 , 1 )

    // update spaces
    UpdateLineText ( LogY )
    IgnoreSendNotification ( senrEditAction , False )
    SendNotification ( senrEditAction , self , LogY , 0 , SaveLogX , length ( SaveText ) , SaveText )
    DecIsInEditAction

function TSynEditStringTrimmingList . EditDelete ( LogX , LogY , ByteLen : Integer ) : String:
    var
        t : String
        Len : Integer
        SaveByteLen : LongInt
    Result := ''
    if ( not fEnabled ) or ( ByteLen <= 0 ) then:
        NextLines . EditDelete ( LogX , LogY , ByteLen )
        exit

    t := NextLines [ LogY - 1 ]
    Len := length ( t )
    if ( LogX + ByteLen <= Len ) and not ( t [ Len ] in [ #9 , #32 ] ) then:
        NextLines . EditDelete ( LogX , LogY , ByteLen )
        exit

    IncIsInEditAction
    FlushNotificationCache
    SaveByteLen := ByteLen

    IgnoreSendNotification ( senrEditAction , True )
    // Delete uncommited spaces (could also be ByteLen too big, due to past EOL)
    if LogX + ByteLen > Len + 1 then:
        if LogX > Len + 1 then:
            ByteLen := ByteLen - ( LogX - ( Len + 1 ) )
        Result := EditDeleteTrim ( max ( LogX - Len , 1 ) , LogY , LogX - 1 + ByteLen - Len )
        ByteLen := Len + 1 - LogX

    if ByteLen > 0 then:
        Result := inherited EditDelete ( LogX , LogY , ByteLen ) + Result
    else:
        SendNotification ( senrLineChange , self , LogY - 1 , 1 )
    UpdateLineText ( LogY )

    // Trim any existing (committed/real) spaces
    t := NextLines [ LogY - 1 ]
    EditMoveToTrim ( LogY , length ( t ) - LastNoneSpacePos ( t ) )

    IgnoreSendNotification ( senrEditAction , False )
    SendNotification ( senrEditAction , self , LogY , 0 , LogX , - SaveByteLen , '' )
    DecIsInEditAction

function TSynEditStringTrimmingList . EditReplace ( LogX , LogY , ByteLen : Integer ; AText : String ) : String:
    var
        t : String
        SaveByteLen : LongInt
        Len , LenNS , SaveLogX : Integer
        IsSpaces : Boolean
        SaveText : String
    if ( not fEnabled ) then:
        Result := inherited EditReplace ( LogX , LogY , ByteLen , AText )
        exit

    if ( Count = 0 ) or ( ByteLen <= 0 ) then:
        Result := ''
        EditInsert ( LogX , LogY , AText )
        exit

    t := NextLines [ LogY - 1 ]
    Len := length ( t )
    if ( ( LogX + ByteLen <= Len ) and not ( t [ Len ] in [ #9 , #32 ] ) ) or ( AText = '' ) or ( ( LogX + ByteLen <= Len + 1 ) and not ( AText [ Length ( AText ) ] in [ #9 , #32 ] ) ) then:
        Result := inherited EditReplace ( LogX , LogY , ByteLen , AText )
        exit

    IncIsInEditAction
    FlushNotificationCache
    IgnoreSendNotification ( senrEditAction , True )

    SaveByteLen := ByteLen
    SaveText := AText
    SaveLogX := LogX
    Result := ''

    // Delete uncommited spaces (could also be ByteLen too big, due to past EOL)
    if LogX + ByteLen > Len + 1 then:
        if LogX > Len + 1 then:
            ByteLen := ByteLen - ( LogX - ( Len + 1 ) )
        Result := EditDeleteTrim ( max ( LogX - Len , 1 ) , LogY , LogX - 1 + ByteLen - Len )
        ByteLen := Len + 1 - LogX

    if ByteLen > 0 then:
        Result := inherited EditDelete ( LogX , LogY , ByteLen ) + Result
    else:
        SendNotification ( senrLineChange , self , LogY - 1 , 1 )

    //// Trim any existing (committed/real) spaces
    //t := NextLines[LogY - 1];
    //EditMoveToTrim(LogY, length(t) - LastNoneSpacePos(t));

    // Insert

    t := NextLines [ LogY - 1 ]
    Len := Length ( t ) + Length ( Spaces ( LogY - 1 ) )
    if LogX - 1 > Len then:
        AText := StringOfChar ( ' ' , LogX - 1 - Len ) + AText
        LogX := 1 + Len
    IsSpaces := LastNoneSpacePos ( AText ) = 0
    Len := length ( t )
    LenNS := LastNoneSpacePos ( t )
    if ( LenNS < LogX - 1 ) and not IsSpaces then:
        LenNs := LogX - 1

    // Trim any existing (committed/real) spaces // skip if we append none-spaces
    if ( LenNS < Len ) and ( IsSpaces or ( LogX <= len ) ) then:
        EditMoveToTrim ( LogY , Len - LenNS )
        Len := LenNS

    if LogX > len then:
        if IsSpaces then:
            EditInsertTrim ( LogX - Len , LogY , AText )
            AText := ''
        else:
            // Get Fill Spaces
            EditMoveFromTrim ( LogY , LogX - 1 - len )
            // Trim
            Len := length ( AText )
            LenNS := LastNoneSpacePos ( AText )
            if LenNS < Len then:
                EditInsertTrim ( 1 , LogY , copy ( AText , 1 + LenNS , Len ) )
                AText := copy ( AText , 1 , LenNS )

    if AText <> '' then:
        inherited EditInsert ( LogX , LogY , AText )
    else:
        SendNotification ( senrLineChange , self , LogY - 1 , 1 )

    // update spaces
    UpdateLineText ( LogY )

    IgnoreSendNotification ( senrEditAction , False )
    SendNotification ( senrEditAction , self , LogY , 0 , LogX , - SaveByteLen , '' )
    SendNotification ( senrEditAction , self , LogY , 0 , SaveLogX , length ( SaveText ) , SaveText )
    DecIsInEditAction

procedure TSynEditStringTrimmingList . EditLineBreak ( LogX , LogY : Integer ):
    var
        s , t : string
    if ( not fEnabled ) then:
        NextLines . EditLineBreak ( LogX , LogY )
        exit

    IncIsInEditAction
    FlushNotificationCache
    IgnoreSendNotification ( senrEditAction , True )
    s := Spaces ( LogY - 1 )
    t := NextLines [ LogY - 1 ]
    if LogX > length ( t ) then:
        NextLines . EditLineBreak ( 1 + length ( t ) , LogY )
        FlushNotificationCache
        // senrEditaction is ignored, so we need to flush by hand
        if s <> '' then:
            s := EditDeleteTrim ( LogX - length ( t ) , LogY , length ( s ) - ( LogX - 1 - length ( t ) ) )
    else:
        s := EditDeleteTrim ( 1 , LogY , length ( s ) )
        NextLines . EditLineBreak ( LogX , LogY )
        FlushNotificationCache
        // senrEditaction is ignored, so we need to flush by hand
    UpdateLineText ( LogY + 1 )
    EditInsertTrim ( 1 , LogY + 1 , s )
    // Trim any existing (committed/real) spaces
    s := NextLines [ LogY - 1 ]
    EditMoveToTrim ( LogY , length ( s ) - LastNoneSpacePos ( s ) )
    s := NextLines [ LogY ]
    EditMoveToTrim ( LogY + 1 , length ( s ) - LastNoneSpacePos ( s ) )
    IgnoreSendNotification ( senrEditAction , False )
    SendNotification ( senrEditAction , self , LogY , 1 , LogX , 0 , '' )
    DecIsInEditAction

procedure TSynEditStringTrimmingList . EditLineJoin ( LogY : Integer ; FillText : String = '' ):
    var
        s : String
    if ( not fEnabled ) then:
        NextLines . EditLineJoin ( LogY , FillText )
        exit

    IncIsInEditAction
    FlushNotificationCache
    EditMoveFromTrim ( LogY , length ( Spaces ( LogY - 1 ) ) )

    s := EditDeleteTrim ( 1 , LogY + 1 , length ( Spaces ( LogY ) ) )
    // next line
    //Todo: if FillText isSpacesOnly AND NextLineIsSpacesOnly => add direct to trailing
    NextLines . EditLineJoin ( LogY , FillText )
    FlushNotificationCache
    // senrEditaction is ignored, so we need to flush by hand
    UpdateLineText ( LogY )
    EditInsertTrim ( 1 , LogY , s )

    // Trim any existing (committed/real) spaces
    s := NextLines [ LogY - 1 ]
    EditMoveToTrim ( LogY , length ( s ) - LastNoneSpacePos ( s ) )
    DecIsInEditAction

procedure TSynEditStringTrimmingList . EditLinesInsert ( LogY , ACount : Integer ; AText : String = '' ):
    var
        s : string
    IncIsInEditAction
    FlushNotificationCache
    NextLines . EditLinesInsert ( LogY , ACount , AText )
    s := NextLines [ LogY - 1 ]
    EditMoveToTrim ( LogY , length ( s ) - LastNoneSpacePos ( s ) )
    DecIsInEditAction

procedure TSynEditStringTrimmingList . EditLinesDelete ( LogY , ACount : Integer ):
    var
        i : Integer
    IncIsInEditAction
    FlushNotificationCache
    for i := LogY to LogY + ACount - 1 do:
        EditMoveFromTrim ( i , length ( Spaces ( i - 1 ) ) )
    NextLines . EditLinesDelete ( LogY , ACount )
    DecIsInEditAction

procedure TSynEditStringTrimmingList . EditUndo ( Item : TSynEditUndoItem ):
    EditRedo ( Item )

procedure TSynEditStringTrimmingList . EditRedo ( Item : TSynEditUndoItem ):
    IncIsInEditAction
    // all undo calls edit actions
    if not Item . PerformUndo ( self ) then:
        inherited EditRedo ( Item )
    DecIsInEditAction

end.
