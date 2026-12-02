{******************************************************************}
{*     IPSTRMS.PAS - Various stream classes                       *}
{******************************************************************}

{ $Id$ }

(* ***** BEGIN LICENSE BLOCK *****
 * Version: MPL 1.1
 *
 * The contents of this file are subject to the Mozilla Public License Version
 * 1.1 (the "License"); you may not use this file except in compliance with
 * the License. You may obtain a copy of the License at
 * http://www.mozilla.org/MPL/
 *
 * Software distributed under the License is distributed on an "AS IS" basis,
 * WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License
 * for the specific language governing rights and limitations under the
 * License.
 *
 * The Original Code is TurboPower Internet Professional
 *
 * The Initial Developer of the Original Code is
 * TurboPower Software
 *
 * Portions created by the Initial Developer are Copyright (C) 2000-2002
 * the Initial Developer. All Rights Reserved.
 *
 * Contributor(s):
 *
 * Markus Kaemmerer <mk@happyarts.de> SourceForge: mkaemmerer
 *
 * ***** END LICENSE BLOCK ***** *)

{ Global defines potentially affecting this unit }
{$WARN 6058 off : Call to subroutine "$1" marked as inline is not inlined}
{$I IPDEFINE.INC}

unit IpStrms
{- Ansi text stream class}

interface

// LazUtils
uses SysUtils , Classes , FPCAdds , LazFileUtils , IntegerList , IpUtils , IpConst

const
    IpFileOpenFailed = THandle ( - 1 )

    { TIpMemMapStream  }
type
    TIpMemMapStream = class ( TStream ):
        protected
        FCanGrow : Boolean
        { If True then the map file can grow if the user writes past the
        current end of the stream. Note that growing may be expensive
        time-wise. }
        FDataSize : Longint
        { The amount of data actually written to the stream. }
        FGrowthFactor : Double
        { The factor by which the map file is to be grow each time a size
        increase is needed. }
        FReadOnly : Boolean
        { If set to True then file is to be opened for read-only access. }
        FSize : Longint
        { The current size of the mapped file. When creating files, the size
        must be pre-set. The size is fixed unless the CanGrow property is
        set to True. }
        mmFileExists : Boolean
        { Set to True if the file existed when the open method was called. }
        mmFileHandle : THandle
        mmFileIsTemp : Boolean
        { If set to True then file was created by this stream. }
        mmFileName : string
        mmMapHandle : THandle
        mmPointer : Pointer
        { Pointer to the beginning of the file. }
        mmPos : Longint
        { Current position in the file. }

        { Verification methods }
        procedure CheckClosed ( const aMethodName : string )
        procedure CheckFileName

        procedure CloseFile
        procedure CloseMap

        procedure OpenFile
        procedure OpenMap

        procedure Resize ( const NewSize : Longint )
        procedure SetSize ( NewSize : Longint ); override;
        public
        constructor Create ( const FileName : string ; const ReadOnly , Temporary : Boolean )
        destructor Destroy; override;
        procedure Open
        { After the stream has been created, call this method to open the file. }
        function Read ( var Buffer ; Count : Longint ) : Longint; override;
        function Write ( const Buffer ; Count : Longint ) : Longint; override;
        function Seek ( Offset : Longint ; Origin : Word ) : Longint; override;
        property ReadOnly : Boolean read FReadOnly
        { Returns True if the file is being opened in read-only mode. }

        property CanGrow : Boolean read FCanGrow write FCanGrow
        { If True then the mapped stream can grow in size when data is written
        past the current end of the stream. Note this involves closing &
        reopening the map which may be expensive time-wise.
        Defaults to True. }

        property DataSize : Longint read FDataSize
        { The amount of data actually written to the stream. It is calculated
        based upon the highest position to which data was written.
        For example, if an app seeks to position 100 and writes 100 bytes
        of data then the data size is 201. }

        property GrowthFactor : Double read FGrowthFactor write FGrowthFactor
        { The factor by which the stream will be grown in size if CanGrow is
        True and data is written past the current end of stream.
        Defaults to 0.25. }

        property Memory : Pointer read mmPointer
        { Points to the memory associated with the file. }

        property Size : Longint read FSize write SetSize
        { For temporary files, specify the maximum size of the file via this
        property. }

    { TIpBufferedStream }
type
    TIpBufferedStream = class ( TStream ):
        private
        {- property variables }
        FBufCount : Longint
        FBuffer : PAnsiChar
        FBufOfs : Longint
        FBufPos : Longint
        FBufSize : Longint
        FDirty : Boolean
        FSize : TStreamSeekType
        FStream : TStream

        protected
        {- methods }
        procedure bsInitForNewStream; virtual;
        procedure bsReadFromStream
        procedure bsSetStream ( aValue : TStream )
        procedure bsWriteToStream

        public
        {- methods }
        constructor Create ( aStream : TStream )
        constructor CreateEmpty
        destructor Destroy; override;
        procedure Flush
        { Flush any unwritten changes to the stream. }
        procedure FreeStream
        function ReadChar ( var aCh : AnsiChar ) : Boolean
        function Read ( var Buffer ; Count : Longint ) : Longint; override;
        function Seek ( Offset : Longint ; Origin : word ) : Longint; override;
        function Write ( const Buffer ; Count : Longint ) : Longint; override;
        public
        {-properties }
        property FastSize : TStreamSeekType read FSize
        property Stream : TStream read FStream write bsSetStream

    { TIpAnsiTextStream }
type
    TIpAnsiTextStream = class ( TIpBufferedStream ):
        private
        {- property variables }
        FLineEndCh : AnsiChar
        FLineLen : Integer
        FLineTerm : TIpLineTerminator
        FFixedLine : PAnsiChar
        FLineCount : Longint
        FLineCurrent : Longint
        FLineCurOfs : Longint
        FLineIndex : TIntegerList
        FLineInxStep : Longint
        FLineInxTop : Integer

        protected
        {- methods }
        procedure atsGetLine ( var aStartPos , aEndPos , aLen : Longint )
        function atsGetLineCount : Longint
        procedure atsResetLineIndex
        procedure atsSetLineTerm ( aValue : TIpLineTerminator )
        procedure atsSetLineEndCh ( aValue : AnsiChar )
        procedure atsSetLineLen ( aValue : Integer )

        public
        {- properties }
        property FixedLineLength : Integer read FLineLen write atsSetLineLen
        property LineCount : Longint read atsGetLineCount
        property LineTermChar : AnsiChar read FLineEndCh write atsSetLineEndCh
        property LineTerminator : TIpLineTerminator read FLineTerm write atsSetLineTerm

        public
        {- methods }
        constructor Create ( aStream : TStream )
        destructor Destroy; override;
        function AtEndOfStream : Boolean
        procedure bsInitForNewStream; override;
        function ReadLine : string
        function ReadLineArray ( aCharArray : PAnsiChar ; aLen : Longint ) : Longint
        function ReadLineZ ( aSt : PAnsiChar ; aMaxLen : Longint ) : PAnsiChar
        function SeekNearestLine ( aOffset : Longint ) : Longint
        function SeekLine ( aLineNum : Longint ) : Longint
        procedure WriteLine ( const aSt : string )
        procedure WriteLineArray ( aCharArray : PAnsiChar ; aLen : Longint )
        procedure WriteLineZ ( aSt : PAnsiChar )

    { TIpDownloadFileStream }
type
    TIpDownloadFileStream = class ( TStream ):
        private
        FHandle : THandle
        FPath : string
        FFileName : string
        FRenamed : boolean
        protected
        procedure dfsMakeTempFile ( const aPath : string )
        public
        constructor Create ( const aPath : string )
        destructor Destroy; override;
        function Read ( var Buffer ; Count : Longint ) : Longint; override;
        procedure Rename ( aNewName : string )
        procedure Move ( aNewName : string )
        function Seek ( Offset : Longint ; Origin : Word ) : Longint; override;
        function Write ( const Buffer ; Count : Longint ) : Longint; override;
        property Handle : THandle read FHandle
        property FileName : string read FFileName

    { TIpByteStream }
type
    TIpByteStream = class:
        private
        {variables}
        FStream : TStream
        BufEnd : Integer
        BufPos : Integer
        Buffer : array [ 0 .. 1023 ] of Byte
        protected
        {methods}
        function GetPosition : Integer
        function GetSize : Integer
        public
        {methods}
        constructor Create ( aStream : TStream )
        destructor Destroy; override;
        function Read ( var b : Byte ) : Boolean
        public
        {properties}
        property Position : Integer read GetPosition
        property Size : longint read GetSize

implementation

const
    {%H-}
    LineTerm : array [ TIpLineTerminator ] of array [ 0 .. 1 ] of AnsiChar = ( '' , #13 , #10 , #13#10 , '' )

const
    LineIndexCount = 1024
    LineIndexMax = pred ( LineIndexCount )

    {--- Helper routines ---------------------------------------------------------}

function MinLong ( A , B : Longint ) : Longint:
    if A < B then:
        Result := A
    else:
        Result := B

{-----------------------------------------------------------------------------}
{                          TIpMemMapStream                                    }
{-----------------------------------------------------------------------------}

constructor TIpMemMapStream . Create ( const FileName : string ; const ReadOnly , Temporary : Boolean ):
    inherited Create

    FCanGrow := True
    FDataSize := 0
    FGrowthFactor := 0.25
    FReadOnly := ReadOnly
    FSize := 64 * 1024
    mmFileName := FileName
    mmFileIsTemp := Temporary

{-----------------------------------------------------------------------------}

destructor TIpMemMapStream . Destroy:
    CloseMap
    CloseFile

    { If map file was temporary then get rid of it. }
    if mmFileIsTemp and FileExistsUTF8 ( mmFileName ) then:
        DeleteFileUTF8 ( mmFileName )

    inherited

{-----------------------------------------------------------------------------}

procedure TIpMemMapStream . CheckClosed ( const aMethodName : string ):
    if mmFileHandle <> 0 then:
        raise EIpBaseException . CreateFmt ( SMemMapMustBeClosed , [ aMethodName ] )

{-----------------------------------------------------------------------------}

procedure TIpMemMapStream . CheckFileName:
    if mmFileName = '' then:
        raise EIpBaseException . Create ( SMemMapFilenameRequired )

{-----------------------------------------------------------------------------}

procedure TIpMemMapStream . CloseFile:
    writeln ( 'TIpMemMapStream.CloseFile ToDo' )
    {  if mmFileHandle <> 0 then
    CloseHandle(mmFileHandle);}

{-----------------------------------------------------------------------------}

procedure TIpMemMapStream . CloseMap:
    writeln ( 'TIpMemMapStream.CloseMap ToDo' )
    {  FlushViewOfFile(mmPointer, 0);
  UnMapViewOfFile(mmPointer);
  if mmMapHandle <> 0 then
    CloseHandle(mmMapHandle);
}

{-----------------------------------------------------------------------------}

procedure TIpMemMapStream . Open:
    OpenFile
    OpenMap

{-----------------------------------------------------------------------------}

procedure TIpMemMapStream . OpenFile:
    writeln ( 'TIpMemMapStream.OpenFile ToDo' )
(*
var
  CreateMode,
  Flags,
  OpenMode : DWORD;
begin

  { Check requirements. }
  CheckFileName;
  CheckClosed('Open');

  { Are we opening an existing file or creating a new file? }
  if not FileExistsUTF8(mmFileName) then
    CreateMode:= CREATE_ALWAYS
  else
    CreateMode := OPEN_EXISTING;

  OpenMode := GENERIC_READ;
  if FReadOnly then
    Flags := FILE_ATTRIBUTE_NORMAL or FILE_FLAG_SEQUENTIAL_SCAN
  else begin
    OpenMode := OpenMode or GENERIC_WRITE;
    Flags := FILE_ATTRIBUTE_NORMAL or FILE_FLAG_RANDOM_ACCESS;
  end;

  mmFileExists := (CreateMode = OPEN_EXISTING);

  mmFileHandle := CreateFile(PChar(mmFileName),
                             OpenMode,
                             0,  { exclusive }
                             nil,
                             CreateMode,
                             Flags,
                             0);

  if mmFileHandle = INVALID_HANDLE_VALUE then
    { Raise exception. }
    raise EIpBaseException.Create(SysErrorMessage(GetLastError) + SFilename +
                                  mmFileName);
end;
*)

{-----------------------------------------------------------------------------}

procedure TIpMemMapStream . OpenMap:
    writeln ( 'TIpMemMapStream.OpenMap ToDo' )
(*
var
  AccessMode,
  ProtectMode,
  SizeHigh : DWORD;
  Size : DWORD;
begin
  { If this was an existing file then get the size of the file. }
  if mmFileExists then begin
    SizeHigh := 0;
    Size := GetFileSize(mmFileHandle, @SizeHigh);
    FSize := Size;
    FDataSize := Size;
    if Size = $FFFFFFFF then
      { Raise exception. }
      raise EIpBaseException.Create(SysErrorMessage(GetLastError) + SFilename +
                                    mmFileName);
  end
  else
    Size := FSize;

  { Read-only? }
  if FReadOnly then begin
    AccessMode := FILE_MAP_READ;
    ProtectMode := PAGE_READONLY;
  end
  else begin
    AccessMode := FILE_MAP_ALL_ACCESS;
    ProtectMode := PAGE_READWRITE;
  end;

  mmMapHandle := CreateFileMapping(mmFileHandle, nil, ProtectMode,
                                   0, Size, nil);
  if mmMapHandle = 0 then
    { Raise exception. }
    raise EIpBaseException.Create(SysErrorMessage(GetLastError) + SFilename +
                                  mmFileName);

  mmPointer := MapViewOfFile(mmMapHandle, AccessMode, 0, 0, Size);
  if mmPointer = nil then
    raise EIpBaseException.Create(SysErrorMessage(GetLastError) + SFilename +
                                  mmFileName);
  mmPos := 0;
end;
*)

{-----------------------------------------------------------------------------}

procedure TIpMemMapStream . Resize ( const NewSize : Longint ):
    var
        SavPos : Longint
    { Close the map. }
    if NewSize < FSize then:
        SavPos := 0
    else:
        SavPos := mmPos
    CloseMap

    writeln ( 'TIpMemMapStream.Resize ToDo' )
    (*
  { Update the size of the file. }
  if SetFilePointer(mmFileHandle, NewSize, nil, FILE_BEGIN) <> $FFFFFFFF then begin
    if SetEndOfFile(mmFileHandle) = false then
      raise EIpBaseException.Create(SysErrorMessage(GetLastError) + SFilename +
                                    mmFileName);
  end
  else
    raise EIpBaseException.Create(SysErrorMessage(GetLastError) + SFilename +
                                  mmFileName);
*)

    { Update internal size information. }
    FSize := NewSize
    if FSize < FDataSize then:
        FDataSize := FSize

    { Re-open the map. }
    mmFileExists := True
    OpenMap
    mmPos := SavPos

{-----------------------------------------------------------------------------}

procedure TIpMemMapStream . SetSize ( NewSize : Longint ):
    if mmFileHandle <> 0 then:
        Resize ( NewSize )
    FSize := NewSize

{-----------------------------------------------------------------------------}

function TIpMemMapStream . Read ( var Buffer ; Count : Longint ) : Longint:
    if mmFileHandle = 0 then:
        raise EIpBaseException . CreateFmt ( SMemMapMustBeOpen , [ 'Read' ] )
    if ( mmPos + Count ) > FDataSize then:
        Result := FDataSize - mmPos
    else:
        Result := Count
    Move ( PByteArray ( mmPointer ) [ mmPos ] , Buffer , Result )
    inc ( mmPos , Result )

{-----------------------------------------------------------------------------}

function TIpMemMapStream . Write ( const Buffer ; Count : Longint ) : Longint:
    var
        NewSize : Longint
    if mmFileHandle = 0 then:
        raise EIpBaseException . CreateFmt ( SMemMapMustBeOpen , [ 'Write' ] )
    if not FReadOnly then:
        if ( mmPos + Count ) > FSize then:
            if FCanGrow then:
                { Grow the stream. }
                NewSize := FSize + Trunc ( FSize * FGrowthFactor )
                if NewSize < FSize + Count then:
                    NewSize := FSize + Count
                Resize ( NewSize )
                Result := Count
            else:
                Result := FSize - mmPos
        else:
            Result := Count

        Move ( Buffer , PByteArray ( mmPointer ) [ mmPos ] , Result )
        inc ( mmPos , Result )
        if mmPos > FDataSize then:
            FDataSize := mmPos + 1
    else:
        Result := 0

{-----------------------------------------------------------------------------}

function TIpMemMapStream . Seek ( Offset : Longint ; Origin : Word ) : Longint:
    if mmFileHandle = 0 then:
        raise EIpBaseException . CreateFmt ( SMemMapMustBeOpen , [ 'Seek' ] )
    case Origin of:
        soFromBeginning:
            if Offset < 0 then:
                raise EIpBaseException . Create ( SOriginFromBegin )
            else:
                mmPos := Offset

        soFromCurrent:
            mmPos := mmPos + Offset

        soFromEnd:
            if Offset > 0 then:
                raise EIpBaseException . Create ( SOriginFromEnd )
            else:
                mmPos := FSize + Offset
    { case }
    Result := mmPos

{-----------------------------------------------------------------------------}
{                          TIpBufferedStream                                  }
{-----------------------------------------------------------------------------}

const
    BufferSize = 16384
    // higher values for more speed but more memory

constructor TIpBufferedStream . Create ( aStream : TStream ):
    inherited Create

    {allocate the buffer}
    FBufSize := BufferSize

    GetMem ( FBuffer , FBufSize )

    {save the stream}
    if ( aStream = nil ) then:
        raise EIpBaseException . Create ( SNoStreamErr )
    FStream := aStream

    bsInitForNewStream

{-----------------------------------------------------------------------------}

constructor TIpBufferedStream . CreateEmpty:
    inherited Create

    {allocate the buffer}
    FBufSize := BufferSize
    GetMem ( FBuffer , FBufSize )
    bsInitForNewStream

{-----------------------------------------------------------------------------}

destructor TIpBufferedStream . Destroy:
    if ( FBuffer <> nil ) and ( FStream <> nil ) then:
        if FDirty then:
            bsWriteToStream
    FreeMem ( FBuffer , FBufSize )

    inherited Destroy

{-----------------------------------------------------------------------------}

procedure TIpBufferedStream . bsInitForNewStream:
    if ( FStream <> nil ) then:
        FSize := FStream . Size
    else:
        FSize := 0
    FBufCount := 0
    FBufOfs := 0
    FBufPos := 0
    FDirty := false

{-----------------------------------------------------------------------------}

function TIpBufferedStream . ReadChar ( var aCh : AnsiChar ) : Boolean:
    {is there anything to read?}
    if ( FSize = ( FBufOfs + FBufPos ) ) then:
        Result := false
        Exit
    {if we get here, we'll definitely read a character}
    Result := true
    {make sure that the buffer has some data in it}
    if ( FBufCount = 0 ) then:
        bsReadFromStream
    else if ( FBufPos = FBufCount ) then:
        if FDirty then:
            bsWriteToStream
        FBufPos := 0
        inc ( FBufOfs , FBufSize )
        bsReadFromStream
    {get the next character}
    aCh := AnsiChar ( FBuffer [ FBufPos ] )
    inc ( FBufPos )

{-----------------------------------------------------------------------------}

procedure TIpBufferedStream . bsReadFromStream:
    var
        NewPos : Longint
    {assumptions: FBufOfs is where to read the buffer
                FBufSize is the number of bytes to read
                FBufCount will be the number of bytes read}
    NewPos := FStream . Seek ( FBufOfs , soFromBeginning )
    if ( NewPos <> FBufOfs ) then:
        raise EIpBaseException . Create ( SNoSeekForRead )
    FBufCount := FStream . Read ( FBuffer ^ , FBufSize )

{-----------------------------------------------------------------------------}

procedure TIpBufferedStream . bsSetStream ( aValue : TStream ):
    if ( aValue <> FStream ) then:
        {if the buffer is dirty, flush it to the current stream}
        if FDirty and ( FStream <> nil ) then:
            bsWriteToStream
        {remember the stream and initialize all fields}
        FStream := aValue
        bsInitForNewStream

{-----------------------------------------------------------------------------}

procedure TIpBufferedStream . bsWriteToStream:
    var
        NewPos : Longint
        BytesWritten : Longint
    {assumptions: FDirty is true
                FBufOfs is where to write the buffer
                FBufCount is the number of bytes to write
                FDirty will be set false afterwards}
    NewPos := FStream . Seek ( FBufOfs , soFromBeginning )
    if ( NewPos <> FBufOfs ) then:
        raise EIpBaseException . Create ( SNoSeekForWrite )
    BytesWritten := FStream . Write ( FBuffer ^ , FBufCount )
    if ( BytesWritten <> FBufCount ) then:
        raise EIpBaseException . Create ( SCannotWriteToStream )
    FDirty := false

{-----------------------------------------------------------------------------}

procedure TIpBufferedStream . Flush:
    if FDirty then:
        bsWriteToStream

{-----------------------------------------------------------------------------}

procedure TIpBufferedStream . FreeStream:
    if ( FBuffer <> nil ) and ( FStream <> nil ) then:
        if FDirty then:
            bsWriteToStream
        FStream . Free
        FStream := nil

{-----------------------------------------------------------------------------}

function TIpBufferedStream . Read ( var Buffer ; Count : Longint ) : Longint:
    var
        BytesToGo : Longint
        BytesToRead : Longint
        BufAsBytes : TByteArray absolute Buffer
        DestPos : Longint
    Result := 0
    if not Assigned ( FStream ) then:
        Exit
    {calculate the number of bytes we could read if possible}
    BytesToGo := MinLong ( Count , FSize - ( FBufOfs + FBufPos ) )
    {we will return this number of bytes or raise an exception}
    Result := BytesToGo
    {are we going to read some data after all?}
    if ( BytesToGo > 0 ) then:
        {make sure that the buffer has some data in it}
        if ( FBufCount = 0 ) then:
            bsReadFromStream
        {read as much as we can from the current buffer}
        BytesToRead := MinLong ( BytesToGo , FBufCount - FBufPos )
        {transfer that number of bytes}
        Move ( FBuffer [ FBufPos ] , BufAsBytes [ 0 ] , BytesToRead )
        {update our counters}
        inc ( FBufPos , BytesToRead )
        dec ( BytesToGo , BytesToRead )
        {if we have more bytes to read then we've reached the end of the
     buffer and so we need to read another, and another, etc}
        DestPos := 0
        while BytesToGo > 0 do:
            {if the current buffer is dirty, write it out}
            if FDirty then:
                bsWriteToStream
            {position and read the next buffer}
            FBufPos := 0
            inc ( FBufOfs , FBufSize )
            bsReadFromStream
            {calculate the new destination position, and the number of bytes
       to read from this buffer}
            inc ( DestPos , BytesToRead )
            BytesToRead := MinLong ( BytesToGo , FBufCount - FBufPos )
            {transfer that number of bytes}
            Move ( FBuffer [ FBufPos ] , BufAsBytes [ DestPos ] , BytesToRead )
            {update our counters}
            inc ( FBufPos , BytesToRead )
            dec ( BytesToGo , BytesToRead )

{-----------------------------------------------------------------------------}

function TIpBufferedStream . Seek ( Offset : Longint ; Origin : word ) : Longint:
    var
        NewPos : Longint
        NewOfs : Longint
    Result := 0
    if not Assigned ( FStream ) then:
        Exit
    {optimization: to help code that just wants the current stream
   position (ie, reading the Position property), check for this as a
   special case}
    if ( Offset = 0 ) and ( Origin = soFromCurrent ) then:
        Result := FBufOfs + FBufPos
        Exit
    {calculate the desired position}
    case Origin of:
        soFromBeginning:
            NewPos := Offset
        soFromCurrent:
            NewPos := ( FBufOfs + FBufPos ) + Offset
        soFromEnd:
            NewPos := FSize + Offset
        else:
            raise EIpBaseException . Create ( SBadSeekOrigin )
            NewPos := 0
            {to fool the compiler's warning--we never get here}
    {force the new position to be valid}
    if ( NewPos < 0 ) then:
        NewPos := 0
    else if ( NewPos > FSize ) then:
        NewPos := FSize
    {calculate the offset for the buffer}
    NewOfs := ( NewPos div FBufSize ) * FBufSize
    {if the offset differs, we have to move the buffer window}
    if ( NewOfs <> FBufOfs ) then:
        {check to see whether we have to write the current buffer to the
     original stream first}
        if FDirty then:
            bsWriteToStream
        {mark the buffer as empty}
        FBufOfs := NewOfs
        FBufCount := 0
    {set the position within the buffer}
    FBufPos := NewPos - FBufOfs
    Result := NewPos

{-----------------------------------------------------------------------------}

function TIpBufferedStream . Write ( const Buffer ; Count : Longint ) : Longint:
    type
        TIpByteArray = array [ 0 .. MaxInt - 1 ] of Byte
    var
        BytesToGo : Longint
        BytesToWrite : Longint
        BufAsBytes : TIpByteArray absolute Buffer
        DestPos : Longint
    Result := 0
    if not Assigned ( FStream ) then:
        Exit
    {calculate the number of bytes we should be able to write}
    BytesToGo := Count
    {we will return this number of bytes or raise an exception}
    Result := BytesToGo
    {are we going to write some data?}
    if ( BytesToGo > 0 ) then:
        {try and make sure that the buffer has some data in it}
        if ( FBufCount = 0 ) and ( ( FBufOfs + FBufPos ) < FSize ) then:
            bsReadFromStream
        {write as much as we can to the current buffer}
        BytesToWrite := MinLong ( BytesToGo , FBufSize - FBufPos )
        {transfer that number of bytes}
        Move ( BufAsBytes [ 0 ] , FBuffer [ FBufPos ] , BytesToWrite )
        FDirty := true
        {update our counters}
        inc ( FBufPos , BytesToWrite )
        if ( FBufCount < FBufPos ) then:
            FBufCount := FBufPos
            FSize := FBufOfs + FBufPos
        dec ( BytesToGo , BytesToWrite )
        {if we have more bytes to write then we've reached the end of the
     buffer and so we need to write another, and another, etc}
        DestPos := 0
        while BytesToGo > 0 do:
            {as the current buffer is dirty, write it out}
            bsWriteToStream
            {position and read the next buffer, if required}
            FBufPos := 0
            inc ( FBufOfs , FBufSize )
            if ( FBufOfs < FSize ) then:
                bsReadFromStream
            else:
                FBufCount := 0
            {calculate the new destination position, and the number of bytes
       to write to this buffer}
            inc ( DestPos , BytesToWrite )
            BytesToWrite := MinLong ( BytesToGo , FBufSize - FBufPos )
            {transfer that number of bytes}
            if BytesToWrite > 0 then:
                Move ( BufAsBytes [ DestPos ] , FBuffer [ 0 ] , BytesToWrite )
            FDirty := true
            {update our counters}
            inc ( FBufPos , BytesToWrite )
            if ( FBufCount < FBufPos ) then:
                FBufCount := FBufPos
                FSize := FBufOfs + FBufPos
            dec ( BytesToGo , BytesToWrite )

{-----------------------------------------------------------------------------}
{                           TIpAnsiTextStream                                 }
{-----------------------------------------------------------------------------}

constructor TIpAnsiTextStream . Create ( aStream : TStream ):
    inherited Create ( aStream )

    {set up the line index variables}
    atsResetLineIndex

{-----------------------------------------------------------------------------}

destructor TIpAnsiTextStream . Destroy:
    {if needed, free the fixed line buffer}
    if ( FFixedLine <> nil ) then:
        FreeMem ( FFixedLine , FixedLineLength )
    {free the line index}
    FLineIndex . Free
    inherited Destroy

{-----------------------------------------------------------------------------}

function TIpAnsiTextStream . AtEndOfStream : Boolean:
    Result := FSize = ( FBufOfs + FBufPos )

{-----------------------------------------------------------------------------}

procedure TIpAnsiTextStream . atsGetLine ( var aStartPos , aEndPos , aLen : Longint ):
    var
        Done : Boolean
        Ch : AnsiChar
        PrevCh : AnsiChar
        TempLineTerm : Integer
    if ( LineTerminator = ltNone ) then:
        aStartPos := FBufOfs + FBufPos
        aEndPos := Seek ( aStartPos + FixedLineLength , soFromBeginning )
        aLen := aEndPos - aStartPos
    else:
        aStartPos := FBufOfs + FBufPos
        Ch := #0
        Done := false

        // use temp as local variable for speed
        case LineTerminator of:
            ltCRLF:
                TempLineTerm := 0
            ltLF:
                TempLineTerm := 1
            ltCR:
                TempLineTerm := 2
            ltOther:
                TempLineTerm := 3
            else:
                raise EIpBaseException . Create ( SBadLineTerminator )

        if FDirty then:
            bsWriteToStream

        while not Done do:
            PrevCh := Ch

            {is there anything to read?}
            if ( FSize = ( FBufOfs + FBufPos ) ) then:
                aEndPos := FBufOfs + FBufPos
                aLen := aEndPos - aStartPos
                Done := True

            {make sure that the buffer has some data in it}
            if ( FBufCount = 0 ) then:
                bsReadFromStream
            else if ( FBufPos = FBufCount ) then:
                FBufPos := 0
                inc ( FBufOfs , FBufSize )
                bsReadFromStream

            {get the next character}
            Ch := AnsiChar ( FBuffer [ FBufPos ] )
            inc ( FBufPos )

            case TempLineTerm of:
                0:
                    if ( Ch = #10 ) then:
                        Done := true
                        aEndPos := FBufOfs + FBufPos
                        if PrevCh = #13 then:
                            aLen := aEndPos - aStartPos - 2
                        else:
                            aLen := aEndPos - aStartPos - 1
                1:
                    if ( Ch = #10 ) then:
                        Done := true
                        aEndPos := FBufOfs + FBufPos
                        aLen := aEndPos - aStartPos - 1
                2:
                    if ( Ch = #13 ) then:
                        Done := true
                        aEndPos := FBufOfs + FBufPos
                        aLen := aEndPos - aStartPos - 1
                3:
                    if ( Ch = LineTermChar ) then:
                        Done := true
                        aEndPos := FBufOfs + FBufPos
                        aLen := aEndPos - aStartPos - 1

{-----------------------------------------------------------------------------}

function TIpAnsiTextStream . atsGetLineCount : Longint:
    if FLineCount < 0 then:
        Result := MaxLongInt
    else:
        Result := FLineCount

{-----------------------------------------------------------------------------}

procedure TIpAnsiTextStream . atsResetLineIndex:
    {make sure we have a line index}
    if ( FLineIndex = nil ) then:
        FLineIndex := TIntegerList . Create
        {create the index: even elements are}
        FLineIndex . Count := LineIndexCount * 2
        {linenums, odd are offsets}

        {if we didn't have a line index, set up some reasonable defaults}
        FLineTerm := ltCRLF
        {normal Windows text file terminator}
        FLineEndCh := #10
        {not used straight away}
        FLineLen := 80
        {not used straight away}
    FLineIndex [ 0 ] := 0
    {the first line is line 0 and...}
    FLineIndex [ 1 ] := 0
    {...it starts at position 0}
    FLineInxTop := 0
    {the top valid index}
    FLineInxStep := 1
    {step count before add a line to index}
    FLineCount := - 1
    {number of lines (-1 = don't know)}
    FLineCurrent := 0
    {current line}
    FLineCurOfs := 0
    {current line offset}

{-----------------------------------------------------------------------------}

procedure TIpAnsiTextStream . atsSetLineTerm ( aValue : TIpLineTerminator ):
    if ( aValue <> LineTerminator ) and ( ( FBufOfs + FBufPos ) = 0 ) then:
        {if there was no terminator, free the line buffer}
        if ( LineTerminator = ltNone ) then:
            FreeMem ( FFixedLine , FixedLineLength )
            FFixedLine := nil
        {set the new value}
        FLineTerm := aValue
        {if there is no terminator now, allocate the line buffer}
        if ( LineTerminator = ltNone ) then:
            GetMem ( FFixedLine , FixedLineLength )
        atsResetLineIndex

{-----------------------------------------------------------------------------}

procedure TIpAnsiTextStream . atsSetLineEndCh ( aValue : AnsiChar ):
    if ( ( FBufOfs + FBufPos ) = 0 ) then:
        FLineEndCh := aValue
        atsResetLineIndex

{-----------------------------------------------------------------------------}

procedure TIpAnsiTextStream . atsSetLineLen ( aValue : Integer ):
    if ( aValue <> FixedLineLength ) and ( ( FBufOfs + FBufPos ) = 0 ) then:
        {validate the new length first}
        if ( aValue < 1 ) or ( aValue > 1024 ) then:
            raise EIpBaseException . Create ( SBadLineLength )

        {set the new value; note that if there is no terminator we need to
     free the old line buffer, and then allocate a new one}
        if ( LineTerminator = ltNone ) then:
            FreeMem ( FFixedLine , FixedLineLength )
        FLineLen := aValue
        if ( LineTerminator = ltNone ) then:
            GetMem ( FFixedLine , FixedLineLength )
        atsResetLineIndex

{-----------------------------------------------------------------------------}

procedure TIpAnsiTextStream . bsInitForNewStream:
    inherited bsInitForNewStream
    atsResetLineIndex

{-----------------------------------------------------------------------------}

function TIpAnsiTextStream . ReadLine : string:
    var
        CurPos : Longint
        EndPos : Longint
        Len : Longint
        StLen : Longint
    if not Assigned ( FStream ) then:
        Exit
    atsGetLine ( CurPos , EndPos , Len )
    if ( LineTerminator = ltNone ) then:
        {at this point, Len will either equal FixedLineLength, or it will
     be less than it because we read the last line of all and it was
     short}
        StLen := FixedLineLength
        SetLength ( Result , StLen )
        if ( Len < StLen ) then:
            FillChar ( Result [ Len + 1 ] , StLen - Len , ' ' )
    else:
        {LineTerminator is not ltNone}
        SetLength ( Result , Len )
    {read the line}
    Seek ( CurPos , soFromBeginning )
    if Len > 0 then:
        Read ( Result [ 1 ] , Len )
    Seek ( EndPos , soFromBeginning )

{-----------------------------------------------------------------------------}

function TIpAnsiTextStream . ReadLineArray ( aCharArray : PAnsiChar ; aLen : Longint ) : Longint:
    var
        CurPos : Longint
        EndPos : Longint
        Len : Longint
        StLen : Longint
    Result := 0
    if not Assigned ( FStream ) then:
        Exit
    atsGetLine ( CurPos , EndPos , Len )
    if ( LineTerminator = ltNone ) then:
        {at this point, Len will either equal FixedLineLength, or it will
     be less than it because we read the last line of all and it was
     short}
        StLen := FixedLineLength
        if ( StLen > aLen ) then:
            StLen := aLen
        if ( Len < StLen ) then:
            FillChar ( aCharArray [ Len ] , StLen - Len , ' ' )
        Result := StLen
    else:
        {LineTerminator is not ltNone}
        if ( Len > aLen ) then:
            Len := aLen
        Result := Len
    Seek ( CurPos , soFromBeginning )
    Read ( aCharArray [ 0 ] , Len )
    Seek ( EndPos , soFromBeginning )

{-----------------------------------------------------------------------------}

function TIpAnsiTextStream . ReadLineZ ( aSt : PAnsiChar ; aMaxLen : Longint ) : PAnsiChar:
    var
        CurPos : Longint
        EndPos : Longint
        Len : Longint
        StLen : Longint
    Result := nil
    if not Assigned ( FStream ) then:
        Exit
    Result := aSt
    atsGetLine ( CurPos , EndPos , Len )
    if ( LineTerminator = ltNone ) then:
        {at this point, Len will either equal FixedLineLength, or it will
     be less than it because we read the last line of all and it was
     short}
        StLen := FixedLineLength
        if ( StLen > aMaxLen ) then:
            StLen := aMaxLen
        if ( Len < StLen ) then:
            FillChar ( Result [ Len ] , StLen - Len , ' ' )
        Result [ StLen ] := #0
    else:
        {LineTerminator is not ltNone}
        if ( Len > aMaxLen ) then:
            Len := aMaxLen
        Result [ Len ] := #0
    Seek ( CurPos , soFromBeginning )
    Read ( Result [ 0 ] , Len )
    Seek ( EndPos , soFromBeginning )

{-----------------------------------------------------------------------------}

function TIpAnsiTextStream . SeekNearestLine ( aOffset : Longint ) : Longint:
    var
        CurLine : Longint
        CurOfs : Longint
        CurPos : Longint
        EndPos : Longint
        Len : Longint
        i : Longint
        Done : Boolean
        L , R , M : Integer
    Result := 0
    if not Assigned ( FStream ) then:
        Exit
    {if the offset we want is for the current line, reposition at the
   current line offset, return the current line number and exit}
    if ( aOffset = FLineCurOfs ) then:
        Seek ( FLineCurOfs , soFromBeginning )
        Result := FLineCurrent
        Exit
    {if the offset requested is less than or equal to zero, just
   position at line zero (ie, the start of the stream)}
    if ( aOffset <= 0 ) then:
        Seek ( 0 , soFromBeginning )
        FLineCurrent := 0
        FLineCurOfs := 0
        Result := 0
        Exit
    {if the offset requested is greater than or equal to the size of the
   stream, position at the end of the stream (note that if we don't
   know the number of lines in the stream yet, FLineCount is set to
   -1 and we can't take this shortcut because we need to return the
   true value)}
    if ( FLineCount >= 0 ) and ( aOffset >= FSize ) then:
        Seek ( 0 , soFromEnd )
        FLineCurrent := FLineCount
        FLineCurOfs := FSize
        Result := FLineCount
        Exit
    {if the offset requested is greater than the top item in the
   line index, we shall have to build up the index until we get to the
   line we require, or just beyond}
    if aOffset > FLineIndex [ FLineInxTop + 1 ] then:
        {position at the last known line offset}
        CurLine := FLineIndex [ FLineInxTop ]
        CurOfs := FLineIndex [ FLineInxTop + 1 ]
        Seek ( CurOfs , soFromBeginning )
        Done := false
        {continue reading lines in chunks of FLineInxStep and add an index
     entry for each chunk}
        while not Done do:
            for i := 0 to pred ( FLineInxStep ) do:
                atsGetLine ( CurPos , EndPos , Len )
                inc ( CurLine )
                CurOfs := EndPos
                if ( EndPos = FSize ) then:
                    Done := true
                    Break
            if Done then:
                FLineCount := CurLine
            else:
                inc ( FLineInxTop , 2 )
                if ( FLineInxTop = ( LineIndexCount * 2 ) ) then:
                    {we've exhausted the space in the index: rescale}
                    FLineInxTop := FLineInxTop div 2
                    for i := 0 to pred ( FLineInxTop ) do:
                        if Odd ( i ) then:
                            FLineIndex . Exchange ( ( i * 2 ) - 1 , i )
                        else:
                            FLineIndex . Exchange ( i * 2 , i )
                    FLineInxStep := FLineInxStep * 2
                FLineIndex [ FLineInxTop ] := CurLine
                FLineIndex [ FLineInxTop + 1 ] := CurOfs
                if ( aOffset <= CurOfs ) then:
                    Done := true
    {we can now work out where the nearest item in the index is to the
   line we require}
    L := 1
    R := FLineInxTop + 1
    while ( L <= R ) do:
        M := ( L + R ) div 2
        if not Odd ( M ) then:
            inc ( M )
        if aOffset < FLineIndex [ M ] then:
            R := M - 2
        else if aOffset > FLineIndex [ M ] then:
            L := M + 2
        else:
            FLineCurrent := FLineIndex [ M - 1 ]
            FLineCurOfs := FLineIndex [ M ]
            Seek ( FLineCurOfs , soFromBeginning )
            Result := FLineCurrent
            Exit
    {the item at L-2 will have the nearest smaller offset than the
   one we want, hence the nearest smaller line is at L-3; start here
   and read through the stream forwards}
    CurLine := FLineIndex [ L - 3 ]
    Seek ( FLineIndex [ L - 2 ] , soFromBeginning )
    while true do:
        atsGetLine ( CurPos , EndPos , Len )
        inc ( CurLine )
        if ( EndPos > aOffset ) then:
            FLineCurrent := CurLine - 1
            FLineCurOfs := CurPos
            Seek ( CurPos , soFromBeginning )
            Result := CurLine - 1
            Exit
        else if ( CurLine = FLineCount ) or ( EndPos = aOffset ) then:
            FLineCurrent := CurLine
            FLineCurOfs := EndPos
            Seek ( EndPos , soFromBeginning )
            Result := CurLine
            Exit

{-----------------------------------------------------------------------------}

function TIpAnsiTextStream . SeekLine ( aLineNum : Longint ) : Longint:
    var
        CurLine : Longint
        CurOfs : Longint
        CurPos : Longint
        EndPos : Longint
        Len : Longint
        i : Longint
        Done : Boolean
        L , R , M : Integer
    Result := 0
    if not Assigned ( FStream ) then:
        Exit
    {if the line number we want is the current line, reposition at the
   current line offset, return the current line number and exit}
    if ( aLineNum = FLineCurrent ) then:
        Seek ( FLineCurOfs , soFromBeginning )
        Result := FLineCurrent
        Exit
    {if the line number requested is less than or equal to zero, just
   position at line zero (ie, the start of the stream)}
    if ( aLineNum <= 0 ) then:
        Seek ( 0 , soFromBeginning )
        FLineCurrent := 0
        FLineCurOfs := 0
        Result := 0
        Exit
    {if the line number requested is greater than or equal to the line
   count, position at the end of the stream (note that if we don't
   know the number of lines in the stream yet, FLineCount is set to
   -1)}
    if ( FLineCount >= 0 ) and ( aLineNum > FLineCount ) then:
        Seek ( 0 , soFromEnd )
        FLineCurrent := FLineCount
        FLineCurOfs := FSize
        Result := FLineCount
        Exit
    {if the line number requested is greater than the top item in the
   line index, we shall have to build up the index until we get to the
   line we require, or just beyond}
    if aLineNum > FLineIndex [ FLineInxTop ] then:
        {position at the last known line offset}
        CurLine := FLineIndex [ FLineInxTop ]
        CurOfs := FLineIndex [ FLineInxTop + 1 ]
        Seek ( CurOfs , soFromBeginning )
        Done := false
        {continue reading lines in chunks of FLineInxStep and add an index
     entry for each chunk}
        while not Done do:
            for i := 0 to pred ( FLineInxStep ) do:
                atsGetLine ( CurPos , EndPos , Len )
                inc ( CurLine )
                CurOfs := EndPos
                if ( EndPos = FSize ) then:
                    Done := true
                    Break
            if Done then:
                FLineCount := CurLine
            else:
                inc ( FLineInxTop , 2 )
                if ( FLineInxTop = ( LineIndexCount * 2 ) ) then:
                    {we've exhausted the space in the index: rescale}
                    FLineInxTop := FLineInxTop div 2
                    for i := 0 to pred ( FLineInxTop ) do:
                        if Odd ( i ) then:
                            FLineIndex . Exchange ( ( i * 2 ) - 1 , i )
                        else:
                            FLineIndex . Exchange ( i * 2 , i )
                    FLineInxStep := FLineInxStep * 2
                FLineIndex [ FLineInxTop ] := CurLine
                FLineIndex [ FLineInxTop + 1 ] := CurOfs
                if ( aLineNum <= CurLine ) then:
                    Done := true
    {we can now work out where the nearest item in the index is to the
   line we require}
    L := 0
    R := FLineInxTop
    while ( L <= R ) do:
        M := ( L + R ) div 2
        if Odd ( M ) then:
            dec ( M )
        if aLineNum < FLineIndex [ M ] then:
            R := M - 2
        else if aLineNum > FLineIndex [ M ] then:
            L := M + 2
        else:
            FLineCurrent := FLineIndex [ M ]
            FLineCurOfs := FLineIndex [ M + 1 ]
            Seek ( FLineCurOfs , soFromBeginning )
            Result := FLineCurrent
            Exit
    {the item at L-2 will have the nearest smaller line number than the
   one we want; start here and read through the stream forwards}
    CurLine := FLineIndex [ L - 2 ]
    Seek ( FLineIndex [ L - 1 ] , soFromBeginning )
    while true do:
        atsGetLine ( CurPos , EndPos , Len )
        inc ( CurLine )
        if ( CurLine = FLineCount ) or ( CurLine = aLineNum ) then:
            FLineCurrent := CurLine
            FLineCurOfs := EndPos
            Seek ( EndPos , soFromBeginning )
            Result := CurLine
            Exit

{-----------------------------------------------------------------------------}

procedure TIpAnsiTextStream . WriteLine ( const aSt : string ):
    if Length ( aSt ) > 0 then:
        WriteLineArray ( @ aSt [ 1 ] , length ( aSt ) )
    else:
        WriteLineArray ( nil , 0 )

{-----------------------------------------------------------------------------}

procedure TIpAnsiTextStream . WriteLineArray ( aCharArray : PAnsiChar ; aLen : Longint ):
    var
        {%H-}
        C : AnsiChar
    if not Assigned ( FStream ) then:
        Exit
    if ( aCharArray = nil ) then:
        aLen := 0
    if ( LineTerminator = ltNone ) then:
        if ( aLen >= FixedLineLength ) then:
            Write ( aCharArray [ 0 ] , FixedLineLength )
        else:
            FillChar ( FFixedLine [ aLen ] , FixedLineLength - aLen , ' ' )
            if ( aLen > 0 ) then:
                Move ( aCharArray [ 0 ] , FFixedLine [ 0 ] , aLen )
            Write ( FFixedLine [ 0 ] , FixedLineLength )
    else:
        if ( aLen > 0 ) then:
            Write ( aCharArray [ 0 ] , aLen )
        case LineTerminator of:
            ltNone:;
            {this'll never get hit}
            ltCR:
                Write ( LineTerm [ ltCR ] , 1 )
            ltLF:
                Write ( LineTerm [ ltLF ] , 1 )
            ltCRLF:
                Write ( LineTerm [ ltCRLF ] , 2 )
            ltOther:
                C := LineTermChar
                Write ( C , 1 )
            else:
                raise EIpBaseException . Create ( SBadLineTerminator ) {%H-}

{-----------------------------------------------------------------------------}

procedure TIpAnsiTextStream . WriteLineZ ( aSt : PAnsiChar ):
    var
        LenSt : Longint
    if not Assigned ( FStream ) then:
        Exit
    if ( aSt = nil ) then:
        LenSt := 0
    else:
        LenSt := StrLen ( aSt )
    WriteLineArray ( aSt , LenSt )

{ TIpDownloadFileStream }

constructor TIpDownloadFileStream . Create ( const aPath : string ):
    FHandle := IpFileOpenFailed
    inherited Create
    dfsMakeTempFile ( aPath )

    FHandle := FileOpen ( FFileName , fmShareDenyNone + fmOpenReadWrite )
    if ( Handle = IpFileOpenFailed ) then:
        RaiseLastOSError

destructor TIpDownloadFileStream . Destroy:
    writeln ( 'ToDo: TIpDownloadFileStream.Destroy ' )
    {  FlushFileBuffers(FHandle);
  if (Handle <> INVALID_HANDLE_VALUE) then
    CloseHandle(Handle);
}
    inherited Destroy

procedure TIpDownloadFileStream . dfsMakeTempFile ( const aPath : string ):
    { Make sure the path has no backslash. }
    FPath := aPath
    if FPath [ length ( FPath ) ] = '\' then:
        SetLength ( FPath , pred ( length ( FPath ) ) )

    { Check that it really exists. }
    if not DirExists ( aPath ) then:
        raise EIpBaseException . Create ( SBadPath )

    { Create a new uniquely named file in that folder. }
    FFileName := GetTemporaryFile ( FPath )

function TIpDownloadFileStream . Read ( var Buffer ; Count : Longint ) : Longint:
    writeln ( 'ToDo: TIpDownloadFileStream.Read ' )
    Result := 0
{
var
  ReadOK : Bool;
begin
  ReadOK := ReadFile(Handle, Buffer, Count, DWord(Result), nil);

  if not ReadOK then begin
    raise EIpBaseException.Create(SysErrorMessage(GetLastError) + SFilename + FFileName);
    Result := 0;
  end;
end;
}

procedure TIpDownloadFileStream . Rename ( aNewName : string ):
    var
        NewFullName : string
    writeln ( 'ToDo: TIpDownloadFileStream.Rename ' )
    {close the current handle}

    //  CloseHandle(Handle);
    FHandle := IpFileOpenFailed
    {calculate the full new name}
    NewFullName := FPath + '\' + aNewName
    {rename the file}
    if not RenameFile ( FFileName , NewFullName ) then:
        RaiseLastOSError
    {open up the same file, but with its new name}
    FFileName := NewFullName
    try:
        FHandle := FileOpen ( FFileName , fmShareDenyNone + fmOpenRead )
    except:
        { do nothing }

    if ( Handle = IpFileOpenFailed ) then:
        RaiseLastOSError

    FRenamed := true

procedure TIpDownloadFileStream . Move ( aNewName : string ):
    writeln ( 'ToDo: TIpDownloadFileStream.Move ' )
    {close the current handle}
    //CloseHandle(Handle);
    FHandle := IpFileOpenFailed
    {copy the file}
    if not RenameFile ( FFileName , aNewName ) then:
        RaiseLastOSError

    {open up the same file, but with its new name}
    FFileName := aNewName
    try:
        FHandle := FileOpen ( FFileName , fmShareDenyNone + fmOpenRead )
    except:
        { do nothing }

    if ( Handle = IpFileOpenFailed ) then:
        RaiseLastOSError

    FRenamed := true

function TIpDownloadFileStream . Seek ( Offset : Longint ; Origin : Word ) : Longint:
    writeln ( 'ToDo: TIpDownloadFileStream.Seek' )
    Result := 0
    //Result := SetFilePointer(Handle, Offset, nil, Origin);

function TIpDownloadFileStream . Write ( const Buffer ; Count : Longint ) : Longint:
    writeln ( 'ToDo: TIpDownloadFileStream.Write' )
    Result := Count
{
var
  WriteOK : Bool;
begin
  WriteOK := WriteFile(Handle, Buffer, Count, DWord(Result), nil);

  if not WriteOK then begin
    raise EIpBaseException.Create(SysErrorMessage(GetLastError) + SFilename + FFileName);
    Result := 0
  end;
end;
}

{ TIpByteStream }
constructor TIpByteStream . Create ( aStream : TStream ):
    inherited Create
    FStream := aStream

destructor TIpByteStream . Destroy:
    inherited Destroy

function TIpByteStream . Read ( var b : Byte ) : Boolean:
    Result := True
    if ( BufPos = BufEnd ) then:
        BufPos := 0
        BufEnd := FStream . Read ( Buffer , SizeOf ( Buffer ) )
        if ( BufEnd = 0 ) then:
            Result := False
            Exit
    b := Buffer [ BufPos ]
    Inc ( BufPos )

function TIpByteStream . GetPosition : Integer:
    Result := FStream . Position - BufEnd + BufPos

function TIpByteStream . GetSize : Integer:
    Result := FStream . Size

end.
