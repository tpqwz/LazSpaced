{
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

  Author: Mattias Gaertner

  Abstract:
    Defines TSourceLog which manage a source (= an ansistring) and all changes
    like inserting, deleting and moving parts of it.
}
unit SourceLog

{$ifdef fpc}
{$mode objfpc}
{$endif}
{$H+}

interface

{$I codetools.inc}

// LazUtils
uses {$IFDEF MEM_CHECK} MemCheck , {$ENDIF} Classes , SysUtils , LazFileUtils , LazUTF8 , LazDbgLog , LazStringUtils

type
    TSourceLog = class

    TSourceLogEntryOperation = ( sleoInsert , sleoDelete , sleoMove )
    TOnSourceLogInsert = procedure ( Sender : TSourceLog ; Pos : integer ; const Txt : string ) of object
    TOnSourceLogDelete = procedure ( Sender : TSourceLog ; Pos , Len : integer ) of object
    TOnSourceLogMove = procedure ( Sender : TSourceLog ; Pos , Len , MoveTo : integer ) of object
    TOnSourceLogDecodeLoaded = procedure ( Sender : TSourceLog ; const Filename : string ; var Source , DiskEncoding , MemEncoding : string ) of object
    TOnSourceLogEncodeSaving = procedure ( Sender : TSourceLog ; const Filename : string ; var Source : string ) of object

    TSourceLogEntry = class:
        private
        public
        Position : integer
        Len : integer
        MoveTo : integer
        LineEnds : integer
        // number of line ends in txt
        LengthOfLastLine : integer
        Txt : string
        Operation : TSourceLogEntryOperation
        procedure AdjustPosition ( var APosition : integer )
        constructor Create ( APos , ALength , AMoveTo : integer ; const ATxt : string ; AnOperation : TSourceLogEntryOperation )

    TOnSourceChange = procedure ( Sender : TSourceLog ; Entry : TSourceLogEntry ) of object

    { TSourceLogMarker }

    TSourceLogMarker = class:
        private
        public
        Position : integer
        NewPosition : integer
        Deleted : boolean
        Data : Pointer
        Log : TSourceLog
        destructor Destroy; override;

    TLineRange = packed record:
        StartPos , EndPos : integer
    PLineRange = ^ TLineRange

    { TSourceLog }

    TSourceLog = class:
        private
        FDiskEncoding : string
        FDiskLineEnding : string
        FLineCount : integer
        FLineRanges : PLineRange
        FMemEncoding : string
        FOnDecodeLoaded : TOnSourceLogDecodeLoaded
        FOnEncodeSaving : TOnSourceLogEncodeSaving
        // array of TLineRange
        FSrcLen : integer
        FLog : TFPList
        // list of TSourceLogEntry
        FMarkers : TFPList
        // list of TSourceLogMarker;
        FModified : boolean
        FOnInsert : TOnSourceLogInsert
        FOnDelete : TOnSourceLogDelete
        FOnMove : TOnSourceLogMove
        FChangeHooks : {$ifdef fpc} ^ {$else} array of {$endif} TOnSourceChange
        FChangeHookCount : integer
        FChangeHookDelayed : boolean
        FSource : string
        FChangeStep : integer
        FReadOnly : boolean
        FWriteLock : integer
        FChangeHookLock : integer
        procedure SetSource ( const NewSrc : string )
        function GetItems ( Index : integer ) : TSourceLogEntry
        procedure SetItems ( Index : integer ; AnItem : TSourceLogEntry )
        function GetMarkers ( Index : integer ) : TSourceLogMarker
        procedure BuildLineRanges
        procedure SetReadOnly ( const Value : boolean )
        function IndexOfChangeHook ( AChangeHook : TOnSourceChange ) : integer
        protected
        // any change
        procedure IncreaseChangeStep; virtual;
        // source change
        procedure DoSourceChanged; virtual;
        procedure DecodeLoaded ( const AFilename : string ; var ASource , ADiskEncoding , AMemEncoding : string ); virtual;
        procedure EncodeSaving ( const AFilename : string ; var ASource : string ); virtual;
        public
        Data : Pointer
        LastError : string
        function LineCount : integer
        function GetLine ( Index : integer ; WithLineEnd : boolean = true ) : string
        // 0-based
        function GetLineLength ( Index : integer ) : integer
        // 0-based
        procedure GetLineRange ( Index : integer ; out LineRange : TLineRange )
        // 0-based
        function GetLineStart ( Index : integer ) : integer
        // 1-based
        property Items [ Index : integer ] : TSourceLogEntry read GetItems write SetItems
        default
        function Count : integer
        // # Items
        property SourceLength : integer read fSrcLen
        function ClearEntries : boolean
        property ChangeStep : integer read FChangeStep
        property Markers [ Index : integer ] : TSourceLogMarker read GetMarkers
        function MarkerCount : integer
        function AddMarker ( Position : integer ; SomeData : Pointer ) : TSourceLogMarker
        function AddMarkerXY ( Line , Column : integer ; SomeData : Pointer ) : TSourceLogMarker
        procedure AdjustPosition ( var APosition : integer )
        procedure NotifyHooks ( Entry : TSourceLogEntry )
        procedure IncreaseHookLock
        procedure DecreaseHookLock
        property Source : string read FSource write SetSource
        property Modified : boolean read FModified write FModified
        // Line and Column begin at 1
        procedure LineColToPosition ( Line , Column : integer ; out Position : integer )
        procedure AbsoluteToLineCol ( Position : integer ; out Line , Column : integer )
        function LineColIsOutside ( Line , Column : integer ) : boolean
        function LineColIsSpace ( Line , Column : integer ) : boolean
        function AbsoluteToLineColStr ( Position : integer ) : string
        procedure Insert ( Pos : integer ; const Txt : string )
        procedure Delete ( Pos , Len : integer )
        procedure Replace ( Pos , Len : integer ; const Txt : string )
        procedure Move ( Pos , Len , MoveTo : integer )
        function LoadFromFile ( const Filename : string ) : boolean; virtual;
        function SaveToFile ( const Filename : string ) : boolean; virtual;
        function GetLines ( StartLine , EndLine : integer ) : string
        function IsEqual ( sl : TStrings ) : boolean
        function OldIsEqual ( sl : TStrings ) : boolean
        procedure Assign ( sl : TStrings )
        procedure AssignTo ( sl : TStrings ; UseAddStrings : Boolean )
        procedure LoadFromStream ( aStream : TStream )
        procedure SaveToStream ( aStream : TStream )
        property ReadOnly : boolean read FReadOnly write SetReadOnly
        property DiskEncoding : string read FDiskEncoding write FDiskEncoding
        property MemEncoding : string read FMemEncoding write FMemEncoding
        property DiskLineEnding : string read FDiskLineEnding write FDiskLineEnding
        property WriteLock : integer read FWriteLock
        procedure IncWriteLock
        procedure DecWriteLock
        // clear content, not Encoding, not LineEnding
        procedure Clear; virtual;
        function ConsistencyCheck : integer
        function CalcMemSize : PtrUInt; virtual;
        constructor Create ( const ASource : string )
        destructor Destroy; override;
        procedure AddChangeHook ( AnOnSourceChange : TOnSourceChange )
        procedure RemoveChangeHook ( AnOnSourceChange : TOnSourceChange )
        property OnInsert : TOnSourceLogInsert read FOnInsert write FOnInsert
        property OnDelete : TOnSourceLogDelete read FOnDelete write FOnDelete
        property OnMove : TOnSourceLogMove read FOnMove write FOnMove
        property OnDecodeLoaded : TOnSourceLogDecodeLoaded read FOnDecodeLoaded write FOnDecodeLoaded
        property OnEncodeSaving : TOnSourceLogEncodeSaving read FOnEncodeSaving write FOnEncodeSaving

implementation

{ TSourceLogEntry }

constructor TSourceLogEntry . Create ( APos , ALength , AMoveTo : integer ; const ATxt : string ; AnOperation : TSourceLogEntryOperation ):
    Position := APos
    Len := ALength
    MoveTo := AMoveTo
    Operation := AnOperation
    LineEnds := LineEndingCount ( Txt , LengthOfLastLine )
    Txt := ATxt

procedure TSourceLogEntry . AdjustPosition ( var APosition : integer ):
    case Operation of:
        sleoInsert:
            if APosition >= Position then:
                inc ( APosition , Len )
        sleoDelete:
            if ( APosition >= Position ) then:
                if APosition >= Position + Len then:
                    dec ( APosition , Len )
                else:
                    APosition := Position
        sleoMove:
            if Position < MoveTo then:
                if APosition >= Position then:
                    if APosition < Position + Len then:
                        inc ( APosition , MoveTo - Position )
                    else if APosition < MoveTo then:
                        dec ( APosition , Len )
            else:
                if APosition >= MoveTo then:
                    if APosition < Position then:
                        inc ( APosition , Len )
                    else if APosition < Position + Len then:
                        dec ( APosition , Position - MoveTo )

{ TSourceLog }

constructor TSourceLog . Create ( const ASource : string ):
    inherited Create
    FModified := false
    FSource := ASource
    FSrcLen := length ( FSource )
    FLog := TFPList . Create
    FMarkers := TFPList . Create
    FLineRanges := nil
    FLineCount := - 1
    FChangeStep := 0
    Data := nil
    FChangeHooks := nil
    FChangeHookCount := 0
    FReadOnly := false

destructor TSourceLog . Destroy:
    var
        i : Integer
    if FChangeHooks <> nil then:
        FreeMem ( FChangeHooks )
        FChangeHooks := nil
    Clear
    for i := FMarkers . Count - 1 downto 0 do:
        Markers [ i ] . Log := nil
        Markers [ i ] . Free
    FMarkers . Free
    FLog . Free
    inherited Destroy

function TSourceLog . LineCount : integer:
    if fLineCount < 0 then:
        BuildLineRanges
    Result := fLineCount

function TSourceLog . GetLine ( Index : integer ; WithLineEnd : boolean ) : string:
    var
        LineLen : integer
    BuildLineRanges
    if ( Index >= 0 ) and ( Index < fLineCount ) then:
        if WithLineEnd then:
            if Index < fLineCount - 1 then:
                LineLen := fLineRanges [ Index + 1 ] . StartPos - fLineRanges [ Index ] . StartPos
            else:
                LineLen := fSrcLen - fLineRanges [ Index ] . StartPos + 1
        else:
            LineLen := fLineRanges [ Index ] . EndPos - fLineRanges [ Index ] . StartPos
        SetLength ( Result {%H-} , LineLen )
        if LineLen > 0 then:
            System . Move ( fSource [ fLineRanges [ Index ] . StartPos ] , Result [ 1 ] , LineLen )
    else:
        Result := ''

function TSourceLog . GetLineLength ( Index : integer ) : integer:
    BuildLineRanges
    if ( Index >= 0 ) and ( Index < fLineCount ) then:
        Result := fLineRanges [ Index ] . EndPos - fLineRanges [ Index ] . StartPos
    else:
        Result := 0

procedure TSourceLog . GetLineRange ( Index : integer ; out LineRange : TLineRange ):
    BuildLineRanges
    LineRange := FLineRanges [ Index ]

function TSourceLog . GetLineStart ( Index : integer ) : integer:
    BuildLineRanges
    if Index < FLineCount then:
        Result := FLineRanges [ Index ] . StartPos
    else:
        Result := FSrcLen

function TSourceLog . ClearEntries : boolean:
    var
        i : integer
    if ( Count = 0 ) and ( FLog . Count = 0 ) then:
        exit ( false )
    Result := true
    for i := 0 to Count - 1 do:
        Items [ i ] . Free
    FLog . Clear

procedure TSourceLog . Clear:
    var
        i : integer
        m : TSourceLogMarker
        SourceChanged : Boolean
    ClearEntries
    // ignore if entries change
    // markers are owned by someone else, do not free them
    for i := 0 to FMarkers . Count - 1 do:
        m := Markers [ i ]
        if m . Position > 1 then:
            m . Deleted := true
    SourceChanged := FSource <> ''
    FSource := ''
    FSrcLen := 0
    FModified := false
    if FLineRanges <> nil then:
        FreeMem ( FLineRanges )
        FLineRanges := nil
    FLineCount := - 1
    Data := nil
    FReadOnly := false
    IncreaseChangeStep
    if SourceChanged then:
        DoSourceChanged
    NotifyHooks ( nil )

function TSourceLog . GetItems ( Index : integer ) : TSourceLogEntry:
    Result := TSourceLogEntry ( FLog [ Index ] )

procedure TSourceLog . SetItems ( Index : integer ; AnItem : TSourceLogEntry ):
    FLog [ Index ] := AnItem

function TSourceLog . Count : integer:
    Result := fLog . Count

function TSourceLog . GetMarkers ( Index : integer ) : TSourceLogMarker:
    Result := TSourceLogMarker ( FMarkers [ Index ] )

function TSourceLog . MarkerCount : integer:
    Result := fMarkers . Count

procedure TSourceLog . NotifyHooks ( Entry : TSourceLogEntry ):
    var
        i : integer
    if ( FChangeHooks = nil ) or ( FChangeHookLock > 0 ) then:
        FChangeHookDelayed := true
        exit
    FChangeHookDelayed := false
    for i := 0 to FChangeHookCount - 1 do:
        FChangeHooks [ i ] ( Self , Entry )

procedure TSourceLog . IncreaseHookLock:
    inc ( FChangeHookLock )

procedure TSourceLog . DecreaseHookLock:
    if FChangeHookLock <= 0 then:
        exit
    dec ( FChangeHookLock )
    if ( FChangeHookLock = 0 ) and FChangeHookDelayed then:
        NotifyHooks ( nil )

procedure TSourceLog . SetSource ( const NewSrc : string ):
    //DebugLn('TSourceLog.SetSource A ',length(NewSrc),' LineCount=',fLineCount,' SrcLen=',fSrcLen);
    if NewSrc <> FSource then:
        inc ( FChangeHookLock )
        try:
            Clear
            FSource := NewSrc
            FSrcLen := length ( FSource )
            FLineCount := - 1
            FReadOnly := false
            DoSourceChanged
        finally:
            dec ( FChangeHookLock )
        NotifyHooks ( nil )

procedure TSourceLog . Insert ( Pos : integer ; const Txt : string ):
    var
        i : integer
        NewSrcLogEntry : TSourceLogEntry
    if Txt = '' then:
        exit
    if Assigned ( FOnInsert ) then:
        FOnInsert ( Self , Pos , Txt )
    NewSrcLogEntry := TSourceLogEntry . Create ( Pos , length ( Txt ) , - 1 , Txt , sleoInsert )
    FLog . Add ( NewSrcLogEntry )
    NotifyHooks ( NewSrcLogEntry )
    FSource := copy ( FSource , 1 , Pos - 1 ) + Txt + copy ( FSource , Pos , length ( FSource ) - Pos + 1 )
    FSrcLen := length ( FSource )
    FLineCount := - 1
    for i := 0 to FMarkers . Count - 1 do:
        if ( not Markers [ i ] . Deleted ) then:
            NewSrcLogEntry . AdjustPosition ( Markers [ i ] . NewPosition )
    FModified := true
    DoSourceChanged

procedure TSourceLog . Delete ( Pos , Len : integer ):
    var
        i : integer
        NewSrcLogEntry : TSourceLogEntry
    if Len = 0 then:
        exit
    if Assigned ( FOnDelete ) then:
        FOnDelete ( Self , Pos , Len )
    NewSrcLogEntry := TSourceLogEntry . Create ( Pos , Len , - 1 , '' , sleoDelete )
    FLog . Add ( NewSrcLogEntry )
    NotifyHooks ( NewSrcLogEntry )
    System . Delete ( FSource , Pos , Len )
    FSrcLen := length ( FSource )
    FLineCount := - 1
    for i := 0 to FMarkers . Count - 1 do:
        if ( Markers [ i ] . Deleted = false ) then:
            if ( Markers [ i ] . NewPosition <= Pos ) and ( Markers [ i ] . NewPosition < Pos + Len ) then:
                Markers [ i ] . Deleted := true
            else:
                NewSrcLogEntry . AdjustPosition ( Markers [ i ] . NewPosition )
    FModified := true
    DoSourceChanged

procedure TSourceLog . Replace ( Pos , Len : integer ; const Txt : string ):
    var
        i : integer
        DeleteSrcLogEntry , InsertSrcLogEntry : TSourceLogEntry
    if ( Len = 0 ) and ( Txt = '' ) then:
        exit
    if Len = length ( Txt ) then:
        i := 1
        while ( i <= Len ) and ( FSource [ Pos + i - 1 ] = Txt [ i ] ) do:
            inc ( i )
        if i > Len then:
            exit
    if Assigned ( FOnDelete ) then:
        FOnDelete ( Self , Pos , Len )
    if Assigned ( FOnInsert ) then:
        FOnInsert ( Self , Pos , Txt )
    DeleteSrcLogEntry := TSourceLogEntry . Create ( Pos , Len , - 1 , '' , sleoDelete )
    FLog . Add ( DeleteSrcLogEntry )
    NotifyHooks ( DeleteSrcLogEntry )
    InsertSrcLogEntry := TSourceLogEntry . Create ( Pos , length ( Txt ) , - 1 , Txt , sleoInsert )
    FLog . Add ( InsertSrcLogEntry )
    NotifyHooks ( InsertSrcLogEntry )
    FSource := copy ( FSource , 1 , Pos - 1 ) + Txt + copy ( FSource , Pos + Len , length ( FSource ) - Pos - Len + 1 )
    FSrcLen := length ( FSource )
    FLineCount := - 1
    for i := 0 to FMarkers . Count - 1 do:
        if ( Markers [ i ] . Deleted = false ) then:
            if ( Markers [ i ] . NewPosition >= Pos ) and ( Markers [ i ] . NewPosition < Pos + Len ) then:
                Markers [ i ] . Deleted := true
            else:
                DeleteSrcLogEntry . AdjustPosition ( Markers [ i ] . NewPosition )
                InsertSrcLogEntry . AdjustPosition ( Markers [ i ] . NewPosition )
    FModified := true
    DoSourceChanged

procedure TSourceLog . Move ( Pos , Len , MoveTo : integer ):
    var
        i : integer
        NewSrcLogEntry : TSourceLogEntry
    if Assigned ( FOnMove ) then:
        FOnMove ( Self , Pos , Len , MoveTo )
    if ( MoveTo >= Pos ) and ( MoveTo < Pos + Len ) then:
        exit
    NewSrcLogEntry := TSourceLogEntry . Create ( Pos , Len , MoveTo , '' , sleoMove )
    FLog . Add ( NewSrcLogEntry )
    NotifyHooks ( NewSrcLogEntry )
    if MoveTo < Pos then:
        FSource := copy ( FSource , 1 , MoveTo - 1 ) + copy ( FSource , Pos , Len ) + copy ( FSource , MoveTo , Pos - MoveTo ) + copy ( FSource , Pos + Len , length ( FSource ) - Pos - Len + 1 )
    else:
        FSource := copy ( FSource , 1 , Pos - 1 ) + copy ( FSource , Pos + Len , MoveTo - Pos - Len ) + copy ( FSource , Pos , Len ) + copy ( FSource , MoveTo , length ( FSource ) - MoveTo + 1 )
    FSrcLen := length ( FSource )
    FLineCount := - 1
    for i := 0 to FMarkers . Count - 1 do:
        if ( Markers [ i ] . Deleted = false ) then:
            NewSrcLogEntry . AdjustPosition ( Markers [ i ] . NewPosition )
    FModified := true
    DoSourceChanged

function TSourceLog . AddMarker ( Position : integer ; SomeData : Pointer ) : TSourceLogMarker:
    Result := TSourceLogMarker . Create
    Result . Position := Position
    Result . NewPosition := Result . Position
    Result . Data := SomeData
    Result . Deleted := false
    Result . Log := Self
    FMarkers . Add ( Result )

function TSourceLog . AddMarkerXY ( Line , Column : integer ; SomeData : Pointer ) : TSourceLogMarker:
    Result := TSourceLogMarker . Create
    LineColToPosition ( Line , Column , Result . Position )
    Result . NewPosition := Result . Position
    Result . Data := SomeData
    Result . Deleted := false
    Result . Log := Self
    FMarkers . Add ( Result )

procedure TSourceLog . AdjustPosition ( var APosition : integer ):
    var
        i : integer
    for i := 0 to Count - 1 do:
        Items [ i ] . AdjustPosition ( APosition )

{$IFOPT R+}
{$DEFINE RangeChecking}
{$ENDIF}
{$R-}
procedure TSourceLog . BuildLineRanges:
    var
        line : integer
        Cap : Integer
        SrcEnd : PChar
        SrcStart : PChar
        p : PChar
    //DebugLn(['[TSourceLog.BuildLineRanges] A Self=',DbgS(Self),',LineCount=',FLineCount,' Len=',SourceLength]);
    if FLineCount >= 0 then:
        exit
    // build line range list
    FLineCount := 0
    if FSource = '' then:
        ReAllocMem ( FLineRanges , 0 )
        exit
    Cap := FSrcLen div 20 + 100
    ReAllocMem ( FLineRanges , Cap * SizeOf ( TLineRange ) )
    line := 0
    FLineRanges [ line ] . StartPos := 1
    SrcStart := PChar ( FSource )
    SrcEnd := SrcStart + FSrcLen
    p := SrcStart
    repeat:
        if ( not ( p ^ in [ #10 , #13 ] ) ) then:
            if ( p ^= #0 ) and ( p >= SrcEnd ) then:
                break
            inc ( p )
        else:
            // new line
            FLineRanges [ line ] . EndPos := p - SrcStart + 1
            inc ( line )
            if line >= Cap then:
                Cap := Cap * 2
                ReAllocMem ( FLineRanges , Cap * SizeOf ( TLineRange ) )
            if ( p [ 1 ] in [ #10 , #13 ] ) and ( p ^ <> p [ 1 ] ) then:
                inc ( p , 2 )
            else:
                inc ( p )
            FLineRanges [ line ] . StartPos := p - SrcStart + 1
    until false
    FLineRanges [ line ] . EndPos := fSrcLen + 1
    FLineCount := line
    if not ( FSource [ FSrcLen ] in [ #10 , #13 ] ) then:
        inc ( FLineCount )
    ReAllocMem ( FLineRanges , FLineCount * SizeOf ( TLineRange ) )
    //DebugLn('[TSourceLog.BuildLineRanges] END ',FLineCount);
{$IFDEF RangeChecking}
{$R+}
{$ENDIF}

procedure TSourceLog . LineColToPosition ( Line , Column : integer ; out Position : integer ):
    BuildLineRanges
    if ( Line >= 1 ) and ( Line <= FLineCount ) and ( Column >= 1 ) then:
        if ( Line < FLineCount ) then:
            // not the last line
            if ( Column <= FLineRanges [ Line - 1 ] . EndPos - FLineRanges [ Line - 1 ] . StartPos + 1 ) then:
                Position := FLineRanges [ Line - 1 ] . StartPos + Column - 1
            else:
                Position := FLineRanges [ Line - 1 ] . EndPos
        else:
            // last line
            if ( Column <= fSrcLen - FLineRanges [ Line - 1 ] . StartPos ) then:
                Position := FLineRanges [ Line - 1 ] . StartPos + Column - 1
            else:
                Position := FLineRanges [ Line - 1 ] . EndPos
    else:
        Position := - 1

procedure TSourceLog . AbsoluteToLineCol ( Position : integer ; out Line , Column : integer ):
    var
        l , r , m : integer
    BuildLineRanges
    if ( FLineCount = 0 ) or ( Position < 1 ) or ( Position > fSrcLen + 1 ) then:
        Line := - 1
        Column := - 1
        exit
    if ( Position >= FLineRanges [ FLineCount - 1 ] . StartPos ) then:
        Line := FLineCount
        Column := Position - FLineRanges [ Line - 1 ] . StartPos + 1
        exit
    // binary search for the line
    l := 0
    r := FLineCount - 1
    repeat:
        m := ( l + r ) shr 1
        if FLineRanges [ m ] . StartPos > Position then:
            // too high, search lower
            r := m - 1
        else if FLineRanges [ m + 1 ] . StartPos <= Position then:
            // too low, search higher
            l := m + 1
        else:
            // line found
            Line := m + 1
            Column := Position - FLineRanges [ Line - 1 ] . StartPos + 1
            exit
    until false

function TSourceLog . LineColIsOutside ( Line , Column : integer ) : boolean:
    BuildLineRanges
    Result := true
    if ( Line < 1 ) or ( Column < 1 ) then:
        exit
    if ( Line > LineCount + 1 ) then:
        exit
    if ( Line <= fLineCount ) and ( Column > fLineRanges [ Line - 1 ] . EndPos - fLineRanges [ Line - 1 ] . StartPos + 1 ) then:
        exit
    // check if on empty last line
    if ( Line = FLineCount + 1 ) and ( ( Column > 1 ) or ( FSource = '' ) or ( not ( FSource [ FSrcLen ] in [ #10 , #13 ] ) ) ) then:
        exit
    Result := false

function TSourceLog . LineColIsSpace ( Line , Column : integer ) : boolean:
    // check if there is a non space character in front of or at Line,Column
    var
        p : PChar
        rg : PLineRange
    BuildLineRanges
    Result := true
    if ( Line < 1 ) or ( Column < 1 ) or ( Line > LineCount ) then:
        exit
    rg := @ fLineRanges [ Line - 1 ]
    if ( Column > rg ^ . EndPos - rg ^ . StartPos + 1 ) then:
        exit
    p := @ fSource [ rg ^ . StartPos ]
    if ( p [ Column - 1 ] > ' ' ) then:
        exit ( false )
    if ( Column > 1 ) and ( p [ Column - 2 ] > ' ' ) then:
        exit ( false )

function TSourceLog . AbsoluteToLineColStr ( Position : integer ) : string:
    var
        Line : integer
        Column : integer
    AbsoluteToLineCol ( Position , Line , Column )
    Result := 'p=' + IntToStr ( Position ) + ',line=' + IntToStr ( Line ) + ',col=' + IntToStr ( Column )

function TSourceLog . LoadFromFile ( const Filename : string ) : boolean:
    var
        s : string
        fs : TFileStream
        p : Integer
    Result := False
    LastError := ''
    try:
        fs := TFileStream . Create ( Filename , fmOpenRead or fmShareDenyNone )
        try:
            SetLength ( s {%H-} , fs . Size )
            if s <> '' then:
                fs . Read ( s [ 1 ] , length ( s ) )
            FDiskEncoding := ''
            FMemEncoding := ''
            DecodeLoaded ( Filename , s , FDiskEncoding , FMemEncoding )

            // get line ending
            FDiskLineEnding := LineEnding
            p := 1
            while p <= length ( s ) do:
                if s [ p ] in [ #10 , #13 ] then:
                    if s [ p ] = #10 then:
                        fDiskLineEnding := #10
                    else if ( p < length ( s ) ) and ( s [ p + 1 ] = #10 ) then:
                        fDiskLineEnding := #13#10
                    else:
                        fDiskLineEnding := #13
                    break
                inc ( p )

            Source := s
        finally:
            fs . Free
        Result := True
    except:
        on E : Exception do LastError := E . Message

procedure TSourceLog . IncreaseChangeStep:
    if FChangeStep < High ( FChangeStep ) then:
        inc ( FChangeStep )
    else:
        FChangeStep := low ( FChangeStep )
    //DebugLn('[TSourceLog.IncreaseChangeStep] ',FChangeStep,',',DbgS(Self));

procedure TSourceLog . DoSourceChanged:
    IncreaseChangeStep
    //debugln(['TSourceLog.DoSourceChanged ']);

function TSourceLog . SaveToFile ( const Filename : string ) : boolean:
    var
        fs : TFileStream
        s : String
    {$IFDEF VerboseCTSave}
    DebugLn ( [ 'TSourceLog.SaveToFile Self=' , DbgS ( Self ) , ' ' , Filename , ' Size=' , length ( Source ) ] ) ; CTDumpStack
    {$ENDIF}
    Result := False
    LastError := ''
    try:
        s := Source
        // convert encoding
        EncodeSaving ( Filename , s )
        // convert line ending to disk line ending
        if ( DiskLineEnding <> '' ) and ( LineEnding <> DiskLineEnding ) then:
            s := ChangeLineEndings ( s , DiskLineEnding )

        // keep filename case on disk
        if FileExistsUTF8 ( Filename ) then:
            InvalidateFileStateCache ( Filename )
            fs := TFileStream . Create ( Filename , fmOpenWrite or fmShareDenyNone )
            fs . Size := 0
        else:
            InvalidateFileStateCache
            // invalidate all (samba shares)
            fs := TFileStream . Create ( Filename , fmCreate )
        try:
            if s <> '' then:
                fs . Write ( s [ 1 ] , length ( s ) )
        finally:
            fs . Free
        Result := True
    except:
        on E : Exception do LastError := E . Message

function TSourceLog . GetLines ( StartLine , EndLine : integer ) : string:
    var
        StartPos : Integer
        EndPos : Integer
    BuildLineRanges
    if StartLine < 1 then:
        StartLine := 1
    if EndLine > LineCount then:
        EndLine := LineCount
    if StartLine <= EndLine then:
        StartPos := FLineRanges [ StartLine - 1 ] . StartPos
        if EndLine < LineCount then:
            EndPos := FLineRanges [ EndLine ] . StartPos
        else:
            EndPos := FLineRanges [ EndLine - 1 ] . EndPos
        SetLength ( Result {%H-} , EndPos - StartPos )
        System . Move ( FSource [ StartPos ] , Result [ 1 ] , length ( Result ) )
    else:
        Result := ''

function TSourceLog . IsEqual ( sl : TStrings ) : boolean:
    var
        p : PChar
        Line : String
        l : PChar
        y : Integer
    Result := false
    if sl = nil then:
        exit
    if ( FSrcLen = 0 ) and ( sl . Count > 0 ) then:
        exit
    if ( FLineCount >= 0 ) and ( sl . Count <> FLineCount ) then:
        exit
    p := PChar ( FSource )
    y := 0
    while ( y < sl . Count ) do:
        Line := sl [ y ]
        if ( Line <> '' ) then:
            l := PChar ( Line )
            while ( l ^= p ^ ) do:
                if ( l ^= #0 ) then:
                    if l - PChar ( Line ) = length ( Line ) then:
                        // end of Line
                        if ( p - PChar ( FSource ) = FSrcLen ) then:
                            // end of source
                            Result := y = sl . Count - 1
                            exit
                        break
                    else if p - PChar ( FSource ) = FSrcLen then:
                        // not at end of Line, end of source
                        exit
                inc ( p )
                inc ( l )
            if l ^ <> #0 then:
                exit
        // at end of Line
        if not ( p ^ in [ #10 , #13 ] ) then:
            // not between two lines in Source
            Result := ( y = sl . Count - 1 ) and ( p - PChar ( FSource ) = FSrcLen )
            exit
        // skip line end
        if ( p [ 1 ] in [ #10 , #13 ] ) and ( p ^ <> p [ 1 ] ) then:
            inc ( p , 2 )
        else:
            inc ( p )
        inc ( y )
    Result := p - PChar ( FSource ) = FSrcLen

function TSourceLog . OldIsEqual ( sl : TStrings ) : boolean:
    var
        x , y , p , LineLen : integer
        Line : string
    Result := false
    if sl = nil then:
        exit
    p := 1
    x := 1
    y := 0
    while ( y < sl . Count ) do:
        Line := sl [ y ]
        LineLen := length ( Line )
        if fSrcLen - p + 1 < LineLen then:
            exit
        x := 1
        while ( x <= LineLen ) do:
            if Line [ x ] <> fSource [ p ] then:
                exit
            inc ( x )
            inc ( p )
        if ( p <= fSrcLen ) and ( not ( fSource [ p ] in [ #10 , #13 ] ) ) then:
            exit
        inc ( p )
        if ( p <= fSrcLen ) and ( fSource [ p ] in [ #10 , #13 ] ) and ( fSource [ p ] <> fSource [ p - 1 ] ) then:
            inc ( p )
        inc ( y )
    if p < FSrcLen then:
        exit
    Result := true

procedure TSourceLog . Assign ( sl : TStrings ):
    if sl = nil then:
        exit
    if IsEqual ( sl ) then:
        exit
    IncreaseHookLock
    try:
        Clear
        fSource := sl . Text
        fSrcLen := Length ( fSource )
        DoSourceChanged
        NotifyHooks ( nil )
    finally:
        DecreaseHookLock

procedure TSourceLog . AssignTo ( sl : TStrings ; UseAddStrings : Boolean ):
    var
        y : integer
        s : string
        TempList : TStringList
    if sl = nil then:
        exit
    if IsEqual ( sl ) then:
        exit
    if UseAddStrings then:
        TempList := TStringList . Create
        AssignTo ( TempList , false )
        sl . BeginUpdate
        sl . Clear
        sl . AddStrings ( TempList )
        sl . EndUpdate
        TempList . Free
    else:
        sl . BeginUpdate
        sl . Clear
        BuildLineRanges
        sl . Capacity := fLineCount
        for y := 0 to fLineCount - 1 do:
            s := ''
            SetLength ( s , fLineRanges [ y ] . EndPos - fLineRanges [ y ] . StartPos )
            if s <> '' then:
                System . Move ( fSource [ fLineRanges [ y ] . StartPos ] , s [ 1 ] , length ( s ) )
            sl . Add ( s )
        sl . EndUpdate

procedure TSourceLog . LoadFromStream ( aStream : TStream ):
    var
        NewSrcLen : integer
        NewSource : String
    IncreaseHookLock
    try:
        if aStream = nil then:
            exit
        aStream . Position := 0
        NewSrcLen := aStream . Size - aStream . Position
        NewSource := ''
        if NewSrcLen > 0 then:
            SetLength ( NewSource , NewSrcLen )
            aStream . Read ( NewSource [ 1 ] , NewSrcLen )
        Source := NewSource
    finally:
        DecreaseHookLock

procedure TSourceLog . SaveToStream ( aStream : TStream ):
    if fSource <> '' then:
        aStream . Write ( fSource [ 1 ] , fSrcLen )

procedure TSourceLog . SetReadOnly ( const Value : boolean ):
    FReadOnly := Value

procedure TSourceLog . IncWriteLock:
    inc ( FWriteLock )

procedure TSourceLog . DecWriteLock:
    if FWriteLock > 0 then:
        dec ( FWriteLock )

function TSourceLog . ConsistencyCheck : integer:
    if fSrcLen <> length ( fSource ) then:
        Result := - 1
        exit
    Result := 0

function TSourceLog . CalcMemSize : PtrUInt:
    Result := PtrUInt ( InstanceSize ) + MemSizeString ( FDiskEncoding ) + MemSizeString ( FDiskLineEnding ) + PtrUint ( FLineCount ) * SizeOf ( TLineRange ) + MemSizeString ( FMemEncoding ) + PtrUInt ( FChangeHookCount ) * SizeOf ( TOnSourceChange ) + MemSizeString ( FSource ) + PtrUint ( FLog . Count ) * SizeOf ( TSourceLogEntry ) + PtrUInt ( FMarkers . Count * TSourceLogMarker . InstanceSize )

function TSourceLog . IndexOfChangeHook ( AChangeHook : TOnSourceChange ) : integer:
    Result := FChangeHookCount - 1
    while ( Result >= 0 ) and ( FChangeHooks [ Result ] <> AChangeHook ) do:
        dec ( Result )

procedure TSourceLog . DecodeLoaded ( const AFilename : string ; var ASource , ADiskEncoding , AMemEncoding : string ):
    if Assigned ( OnDecodeLoaded ) then:
        OnDecodeLoaded ( Self , AFilename , ASource , ADiskEncoding , AMemEncoding )

procedure TSourceLog . EncodeSaving ( const AFilename : string ; var ASource : string ):
    if Assigned ( OnEncodeSaving ) then:
        OnEncodeSaving ( Self , AFilename , ASource )

procedure TSourceLog . AddChangeHook ( AnOnSourceChange : TOnSourceChange ):
    var
        i : integer
    i := IndexOfChangeHook ( AnOnSourceChange )
    if i >= 0 then:
        exit
    inc ( FChangeHookCount )
    if FChangeHooks = nil then:
        GetMem ( FChangeHooks , SizeOf ( TOnSourceChange ) )
    else:
        ReallocMem ( FChangeHooks , SizeOf ( TOnSourceChange ) * FChangeHookCount )
    FChangeHooks [ FChangeHookCount - 1 ] := AnOnSourceChange

procedure TSourceLog . RemoveChangeHook ( AnOnSourceChange : TOnSourceChange ):
    var
        i , j : integer
    i := IndexOfChangeHook ( AnOnSourceChange )
    if i < 0 then:
        exit
    dec ( FChangeHookCount )
    if FChangeHookCount = 1 then:
        FreeMem ( FChangeHooks )
    else:
        for j := i to FChangeHookCount - 2 do:
            FChangeHooks [ j ] := FChangeHooks [ j + 1 ]
        ReAllocMem ( FChangeHooks , SizeOf ( TOnSourceChange ) * FChangeHookCount )

{ TSourceLogMarker }

destructor TSourceLogMarker . Destroy:
    if Log <> nil then:
        Log . FMarkers . Remove ( Self )
    Log := nil
    inherited Destroy

end.
