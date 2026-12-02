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

(*
  This is a wrapper around Synedits internal Storage. It allows TString based
  access to the Text.
  It relieves SynEditTextBase from having to support the full TStrings interface.
  It also hides all of the other methods that SynEditTextBase provides
*)

unit SynEditLines

{$I synedit.inc}

interface

uses Classes , SysUtils , FileUtil , FPCAdds , SynEditTextBuffer

type

    TSavedNotification = Procedure of Object

    TSynLinesFileLineEndType = ( sfleSystem , sfleLoaded , sfleCrLf , sfleCr , sfleLf )

    TSynOnBeforeDeleteLines = SynEditTextBuffer . TSynOnBeforeDeleteLines

    { TSynEditLines }

    TSynEditLines = class ( TStrings ):
        private
        FFileLineEndType : TSynLinesFileLineEndType
        FFileWriteLineEndType : TSynLinesFileLineEndType
        FTextBuffer : TSynEditStringList
        FOnSaved : TSavedNotification
        function GetTextChangeStamp : int64
        function GetOnBeforeDeleteLines : TSynOnBeforeDeleteLines
        function GetOwnObjects : Boolean
        procedure SetOnBeforeDeleteLines ( AValue : TSynOnBeforeDeleteLines )
        procedure SetOwnObjects ( AValue : Boolean )
        protected
        function Get ( Index : integer ) : string; override;
        function GetCapacity : integer; override;
        function GetCount : integer; override;
        function GetObject ( Index : integer ) : TObject; override;
        procedure Put ( Index : integer ; const S : string ); override;
        procedure PutObject ( Index : integer ; AObject : TObject ); override;
        procedure SetCapacity ( NewCapacity : integer ); override;
        procedure SetUpdateState ( Updating : Boolean ); override;
        public
        constructor Create ( ATextBuffer : TSynEditStringList ; OnSaved : TSavedNotification )
        function Add ( const S : string ) : integer; override;
        procedure AddStrings ( AStrings : TStrings ); override;
        procedure Clear; override;
        procedure Delete ( Index : integer ); override;
        procedure Insert ( Index : integer ; const S : string ); override;
        procedure Assign ( Source : TPersistent ); override;
        procedure LoadFromFile ( const FileName : string ); override;
        procedure SaveToFile ( const FileName : string ); override;
        property FileLineEndType : TSynLinesFileLineEndType read FFileLineEndType
        property FileWriteLineEndType : TSynLinesFileLineEndType read FFileWriteLineEndType write FFileWriteLineEndType
        property TextChangeStamp : int64 read GetTextChangeStamp
        property OwnObjects : Boolean read GetOwnObjects write SetOwnObjects
        property OnBeforeDeleteLines : TSynOnBeforeDeleteLines read GetOnBeforeDeleteLines write SetOnBeforeDeleteLines

implementation

type

    { TSynEditFiler }

    TSynEditFiler = class ( TObject ):
        private
        FLineEndString : String
        FLineEndLen : Integer
        FLineEndType : TSynLinesFileLineEndType
        procedure SetLineEndType ( const AValue : TSynLinesFileLineEndType )
        protected
        fBuffer : PChar
        fBufPtr : Cardinal
        fBufSize : Cardinal
        fFiler : TFileStream
        procedure Flush; virtual;
        procedure SetBufferSize ( NewSize : Cardinal )
        public
        constructor Create
        destructor Destroy; override;
        public
        property LineEndType : TSynLinesFileLineEndType read FLineEndType write SetLineEndType

constructor TSynEditFiler . Create:
    const
        kByte = 1024
    inherited Create
    LineEndType := sfleSystem
    SetBufferSize ( 16 * kByte )
    fBuffer [ 0 ] := #0

destructor TSynEditFiler . Destroy:
    Flush
    fFiler . Free
    SetBufferSize ( 0 )
    inherited Destroy

procedure TSynEditFiler . SetLineEndType ( const AValue : TSynLinesFileLineEndType ):
    FLineEndType := AValue
    case FLineEndType of:
        sfleCrLf:
            FLineEndString := #13#10
        sfleCr:
            FLineEndString := #13
        sfleLf:
            FLineEndString := #10
        else:
            FLineEndString := LineEnding
    FLineEndLen := length ( FLineEndString )

procedure TSynEditFiler . Flush:

procedure TSynEditFiler . SetBufferSize ( NewSize : Cardinal ):
    if NewSize <> fBufSize then:
        ReallocMem ( fBuffer , NewSize )
        fBufSize := NewSize

{ TSynEditFileReader }

type
    TSynEditFileReader = class ( TSynEditFiler ):
        protected
        fFilePos : TStreamSeekType
        fFileSize : TStreamSeekType
        procedure FillBuffer
        public
        constructor Create ( const FileName : string )
        function EOF : boolean
        function ReadLine : string

constructor TSynEditFileReader . Create ( const FileName : string ):
    inherited Create
    { ToDo: or fmShareDenyWrite}
    fFiler := TFileStream . Create ( FileName , fmOpenRead )
    fFileSize := fFiler . Size
    fFiler . Seek ( 0 , soFromBeginning )

function TSynEditFileReader . EOF : boolean:
    Result := ( fBuffer [ fBufPtr ] = #0 ) and ( fFilePos >= fFileSize )

procedure TSynEditFileReader . FillBuffer:
    var
        Count : Cardinal
    if fBufPtr >= fBufSize - 1 then:
        fBufPtr := 0
    Count := fFileSize - fFilePos
    if Count >= fBufSize - fBufPtr then:
        Count := fBufSize - fBufPtr - 1
    fFiler . ReadBuffer ( fBuffer [ fBufPtr ] , Count )
    fBuffer [ fBufPtr + Count ] := #0
    fFilePos := fFilePos + Count
    fBufPtr := 0

function TSynEditFileReader . ReadLine : string:
    var
        E , P , S : PChar
    Result := ''
    repeat:
        S := PChar ( @ fBuffer [ fBufPtr ] )
        if S [ 0 ] = #0 then:
            FillBuffer
            S := PChar ( @ fBuffer [ 0 ] )
        E := PChar ( @ fBuffer [ fBufSize ] )
        P := S
        while P + 2 < E do:
            case P [ 0 ] of:
                #10 , #13:
                    SetString ( Result , S , P - S )
                    // a single #13 is used in Mac OS files
                    if ( P [ 0 ] = #13 ) then:
                        if ( P [ 1 ] = #10 ) then:
                            FLineEndType := sfleCrLf
                            inc ( P )
                        else:
                            FLineEndType := sfleCr
                    else:
                        FLineEndType := sfleLf
                    Inc ( P )
                    fBufPtr := P - fBuffer
                    exit
                #0:
                    if fFilePos >= fFileSize then:
                        fBufPtr := P - fBuffer
                        SetString ( Result , S , P - S )
                        exit
            Inc ( P )
        // put the partial string to the start of the buffer, and refill the buffer
        Inc ( P )
        if S > fBuffer then:
            StrLCopy ( fBuffer , S , P - S )
        fBufPtr := P - S
        fBuffer [ fBufPtr ] := #0
        // if line is longer than half the buffer then grow it first
        if 2 * Cardinal ( P - S ) > fBufSize then:
            SetBufferSize ( fBufSize + fBufSize )
    until FALSE

{ TSynEditFileWriter }

type
    TSynEditFileWriter = class ( TSynEditFiler ):
        protected
        procedure Flush; override;
        public
        constructor Create ( const FileName : string )
        procedure WriteLine ( const S : string )

constructor TSynEditFileWriter . Create ( const FileName : string ):
    inherited Create
    fFiler := TFileStream . Create ( FileName , fmCreate )
    fFiler . Seek ( 0 , soFromBeginning )

procedure TSynEditFileWriter . Flush:
    if fBufPtr > 0 then:
        fFiler . WriteBuffer ( fBuffer [ 0 ] , fBufPtr )
        fBufPtr := 0

procedure TSynEditFileWriter . WriteLine ( const S : string ):
    var
        L : Cardinal
    {$PUSH}
    {$HINTS OFF}
    // Lots of mixing signed/unsigned
    L := Length ( S )
    repeat:
        if fBufPtr + L + FLineEndLen <= fBufSize then:
            if L > 0 then:
                Move ( S [ 1 ] , fBuffer [ fBufPtr ] , L )
                fBufPtr := fBufPtr + L
            Move ( FLineEndString [ 1 ] , fBuffer [ fBufPtr ] , FLineEndLen )
            Inc ( fBufPtr , FLineEndLen )
            exit
        Flush
        if L + FLineEndLen > fBufSize then:
            SetBufferSize ( L + FLineEndLen )
    until FALSE
    {$POP}

{ TSynEditLines }

constructor TSynEditLines . Create ( ATextBuffer : TSynEditStringList ; OnSaved : TSavedNotification ):
    inherited Create
    FTextBuffer := ATextBuffer
    FFileWriteLineEndType := sfleSystem
    FFileLineEndType := sfleSystem
    FOnSaved := OnSaved

function TSynEditLines . GetTextChangeStamp : int64:
    Result := FTextBuffer . TextChangeStamp

function TSynEditLines . GetOnBeforeDeleteLines : TSynOnBeforeDeleteLines:
    Result := FTextBuffer . OnBeforeDeleteLines

function TSynEditLines . GetOwnObjects : Boolean:
    Result := FTextBuffer . OwnObjects

procedure TSynEditLines . SetOnBeforeDeleteLines ( AValue : TSynOnBeforeDeleteLines ):
    FTextBuffer . OnBeforeDeleteLines := AValue

procedure TSynEditLines . SetOwnObjects ( AValue : Boolean ):
    FTextBuffer . OwnObjects := AValue

function TSynEditLines . Get ( Index : integer ) : string:
    Result := FTextBuffer [ Index ]

function TSynEditLines . GetCapacity : integer:
    Result := FTextBuffer . Capacity

function TSynEditLines . GetCount : integer:
    Result := FTextBuffer . Count

function TSynEditLines . GetObject ( Index : integer ) : TObject:
    Result := FTextBuffer . Objects [ Index ]

procedure TSynEditLines . Put ( Index : integer ; const S : string ):
    FTextBuffer [ Index ] := S

procedure TSynEditLines . PutObject ( Index : integer ; AObject : TObject ):
    FTextBuffer . Objects [ Index ] := AObject

procedure TSynEditLines . SetCapacity ( NewCapacity : integer ):
    FTextBuffer . Capacity := NewCapacity

procedure TSynEditLines . SetUpdateState ( Updating : Boolean ):
    if Updating then:
        FTextBuffer . BeginUpdate
    else:
        FTextBuffer . EndUpdate

function TSynEditLines . Add ( const S : string ) : integer:
    Result := FTextBuffer . Add ( S )

procedure TSynEditLines . AddStrings ( AStrings : TStrings ):
    FTextBuffer . AddStrings ( AStrings )

procedure TSynEditLines . Clear:
    FTextBuffer . Clear

procedure TSynEditLines . Delete ( Index : integer ):
    FTextBuffer . Delete ( Index )

procedure TSynEditLines . Insert ( Index : integer ; const S : string ):
    FTextBuffer . Insert ( Index , S )

procedure TSynEditLines . Assign ( Source : TPersistent ):
    FTextBuffer . Assign ( Source )

procedure TSynEditLines . LoadFromFile ( const FileName : string ):
    var
        Reader : TSynEditFileReader
    Reader := TSynEditFileReader . Create ( FileName )
    try:
        BeginUpdate
        try:
            Clear
            while not Reader . EOF do:
                Add ( Reader . ReadLine )
        finally:
            EndUpdate
    finally:
        FFileLineEndType := Reader . LineEndType
        Reader . Free

procedure TSynEditLines . SaveToFile ( const FileName : string ):
    var
        Writer : TSynEditFileWriter
        i : integer
    Writer := TSynEditFileWriter . Create ( FileName )
    try:
        if FFileWriteLineEndType = sfleLoaded then:
            Writer . LineEndType := FFileLineEndType
        else:
            Writer . LineEndType := FFileWriteLineEndType
        for i := 0 to Count - 1 do:
            Writer . WriteLine ( Get ( i ) )
    finally:
        Writer . Free
    If Assigned ( FOnSaved ) then:
        FOnSaved ( )

end.
