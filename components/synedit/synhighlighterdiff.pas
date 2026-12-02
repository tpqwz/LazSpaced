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

This file was added to the Lazarus branch of SynEdit.
The original Author is M Friebe
}

{ This unit provide Highlighting for diff files
  Currently supported formats: Context, Unified
  //Todo: support original diff
}

unit SynHighlighterDiff

{$I SynEdit.inc}

interface

uses Classes , Graphics , math , SynEditStrConst , SynEditHighlighter , SynEditHighlighterFoldBase , LazEditTextAttributes , LazEditHighlighter

type
    // File Header
    // Chunk Header
    // Lines
    TtkTokenKind = ( tkNull , tkUnknown , tkSpace , tkFileOrigMark , tkFileNewMark , tkFileOrig , tkFileNew , tkChunkSeparator , tkChunkMixedMark , tkChunkOrigMark , tkChunkNewMark , tkChunkMixed , tkChunkOrig , tkChunkNew , tkLineRemovedMark , tkLineAddedMark , tkLineChangedMark , tkLineContextMark , tkLineRemoved , tkLineAdded , tkLineChanged , tkLineContext )

    // Context
    // Unified
    TRangeState = ( rsUnknown , rsCtxFirst , rsCtxUnknown , rsCtxFileOrig , rsCtxFileNew , rsCtxChunkHeader , rsCtxChunkOrig , rsCtxChunkNew , rsCtxLineRemoved , rsCtxLineAdded , rsCtxLineChanged , rsCtxLineContext , rsCtxLast , rsUniFirst , rsUniUnknown , rsUniFileOrig , rsUniFileNew , rsUniChunkHeader , rsUniLineRemoved , rsUniLineAdded , rsUniLineContext , rsUniLast )

    TDiffCodeFoldBlockType = ( cfbtDiffFile , cfbtDiffChunk , cfbtDiffChunkSect , cfbtDiffNone )

    TProcTableProc = procedure of object

const
    CountDiffCodeFoldBlockOffset : Pointer = Pointer ( PtrInt ( Integer ( high ( TDiffCodeFoldBlockType ) ) + 1 ) )

type

    { TSynDiffSyn }

    TSynDiffSyn = class ( TSynCustomFoldHighlighter ):
        private
        type
            TSynPasAttribute = ( attribUnknown , attribSpace , attribOrigFile , attribNewFile , attribChunkMarker , attribChunkNew , attribChunkOld , attribChunkMixed , attribLineAdded , attribLineRemoved , attribLineChanged , attribLineContext )
        private
        fRange : TRangeState
        Run : LongInt
        fTokenPos : Integer
        FTokenID : TtkTokenKind
        private
        fProcTable : array [ #0 .. #255 ] of TProcTableProc
        procedure MakeMethodTables
        procedure CRProc
        procedure LFProc
        procedure NullProc
        procedure LineProc
        procedure UnknownProc
        procedure AsteriskProc
        procedure MinusProc
        procedure PlusProc
        procedure ExclamationProc
        procedure AtProc
        procedure SpaceProc
        private
        FChunkMarkerAttri : TLazEditHighlighterAttributes
        FChunkMixedAttri : TLazEditHighlighterAttributes
        FChunkNewAttri : TLazEditHighlighterAttributes
        FChunkOldAttri : TLazEditHighlighterAttributes
        FLineAddedAttri : TLazEditHighlighterAttributes
        FLineChangedAttri : TLazEditHighlighterAttributes
        FLineContextAttri : TLazEditHighlighterAttributes
        FLineRemovedAttri : TLazEditHighlighterAttributes
        FNewFileAttri : TLazEditHighlighterAttributes
        FOrigFileAttri : TLazEditHighlighterAttributes
        FSpaceAttri : TLazEditHighlighterAttributes
        FUnknownAttri : TLazEditHighlighterAttributes
        procedure SetAttribute ( AnIndex : TSynPasAttribute ; AValue : TLazEditHighlighterAttributes )
        protected
        function GetSampleSource : String; override;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        function GetToken : String; override;
        procedure GetTokenEx ( out TokenStart : PChar ; out TokenLength : integer ); override;
        function GetTokenAttribute : TLazEditTextAttribute; override;
        function GetTokenKind : integer; override;
        function GetTokenPos : Integer; override;
        function GetTokenID : TtkTokenKind

        procedure Next; override;
        function GetEol : Boolean; override;
        procedure InitForScanningLine; override;
        function GetRange : Pointer; override;
        procedure SetRange ( Value : Pointer ); override;
        procedure ResetRange; override;
        class function GetLanguageName : string; override;
        protected
        // folding
        procedure CreateRootCodeFoldBlock; override;
        function StartDiffCodeFoldBlock ( ABlockType : TDiffCodeFoldBlockType ) : Boolean
        procedure EndDiffCodeFoldBlock
        function TopDiffCodeFoldBlockType ( DownIndex : Integer = 0 ) : TDiffCodeFoldBlockType

        function GetFoldConfigInstance ( Index : Integer ) : TSynCustomFoldConfig; override;
        function GetFoldConfigCount : Integer; override;
        function GetFoldConfigInternalCount : Integer; override;
        published
        property UnknownAttri : TLazEditHighlighterAttributes index attribUnknown read FUnknownAttri write SetAttribute
        property SpaceAttri : TLazEditHighlighterAttributes index attribSpace read FSpaceAttri write SetAttribute
        property OrigFileAttri : TLazEditHighlighterAttributes index attribOrigFile read FOrigFileAttri write SetAttribute
        property NewFileAttri : TLazEditHighlighterAttributes index attribNewFile read FNewFileAttri write SetAttribute
        property ChunkMarkerAttri : TLazEditHighlighterAttributes index attribChunkMarker read FChunkMarkerAttri write SetAttribute
        property ChunkNewAttri : TLazEditHighlighterAttributes index attribChunkNew read FChunkNewAttri write SetAttribute
        property ChunkOldAttri : TLazEditHighlighterAttributes index attribChunkOld read FChunkOldAttri write SetAttribute
        property ChunkMixedAttri : TLazEditHighlighterAttributes index attribChunkMixed read FChunkMixedAttri write SetAttribute
        property LineAddedAttri : TLazEditHighlighterAttributes index attribLineAdded read FLineAddedAttri write SetAttribute
        property LineRemovedAttri : TLazEditHighlighterAttributes index attribLineRemoved read FLineRemovedAttri write SetAttribute
        property LineChangedAttri : TLazEditHighlighterAttributes index attribLineChanged read FLineChangedAttri write SetAttribute
        property LineContextAttri : TLazEditHighlighterAttributes index attribLineContext read FLineContextAttri write SetAttribute

implementation

{ TSynDiffSyn }

procedure TSynDiffSyn . MakeMethodTables:
    var
        I : Char
    for I := #0 to #255 do:
        case I of:
            #13:
                fProcTable [ I ] := @ CRProc
            #10:
                fProcTable [ I ] := @ LFProc
            #0:
                fProcTable [ I ] := @ NullProc
            '*':
                fProcTable [ I ] := @ AsteriskProc
            '-':
                fProcTable [ I ] := @ MinusProc
            '+':
                fProcTable [ I ] := @ PlusProc
            '!':
                fProcTable [ I ] := @ ExclamationProc
            '@':
                fProcTable [ I ] := @ AtProc
            ' ':
                fProcTable [ I ] := @ SpaceProc
            else:
                fProcTable [ I ] := @ UnknownProc

procedure TSynDiffSyn . CRProc:
    fTokenID := tkSpace
    Inc ( Run )
    if ( LinePtr [ Run ] = #10 ) then:
        Inc ( Run )

procedure TSynDiffSyn . LFProc:
    fTokenID := tkSpace
    inc ( Run )

procedure TSynDiffSyn . NullProc:
    fTokenID := tkNull

procedure TSynDiffSyn . LineProc:
    var
        l : Integer
    case fRange of:
        rsCtxFileOrig , rsUniFileOrig:
            FTokenID := tkFileOrig
        rsCtxFileNew , rsUniFileNew:
            FTokenID := tkFileNew
        rsCtxChunkNew:
            l := length ( LinePtr )
            if LinePtr [ Run ] = '-' then:
                FTokenID := tkChunkNewMark
                while ( Run < l - 1 ) and ( LinePtr [ Run ] = '-' ) do:
                    inc ( Run )
            else:
                FTokenID := tkChunkNew
                while ( Run < l - 1 ) and ( LinePtr [ Run ] <> '-' ) do:
                    inc ( Run )
        rsCtxChunkOrig:
            l := length ( LinePtr )
            if LinePtr [ Run ] = '*' then:
                FTokenID := tkChunkOrigMark
                while ( Run < l - 1 ) and ( LinePtr [ Run ] = '*' ) do:
                    inc ( Run )
            else:
                FTokenID := tkChunkOrig
                while ( Run < l - 1 ) and ( LinePtr [ Run ] <> '*' ) do:
                    inc ( Run )
        rsUniChunkHeader:
            l := length ( LinePtr )
            if LinePtr [ Run ] = '@' then:
                FTokenID := tkChunkMixedMark
                while ( Run < l - 1 ) and ( LinePtr [ Run ] = '@' ) do:
                    inc ( Run )
            else:
                FTokenID := tkChunkMixed
                while ( Run < l - 1 ) and ( LinePtr [ Run ] <> '@' ) do:
                    inc ( Run )
        rsCtxLineRemoved , rsUniLineRemoved:
            FTokenID := tkLineRemoved
        rsCtxLineAdded , rsUniLineAdded:
            FTokenID := tkLineAdded
        rsCtxLineChanged:
            FTokenID := tkLineChanged
        rsCtxLineContext , rsUniLineContext:
            FTokenID := tkLineContext
        else:
            FTokenID := tkUnknown
    Run := length ( LinePtr )
    // #0 NullProc

procedure TSynDiffSyn . UnknownProc:
    if ( fRange in [ rsCtxFirst .. rsCtxLast ] ) then:
        fRange := rsCtxUnknown
    else if ( fRange in [ rsUniFirst .. rsUniLast ] ) then:
        fRange := rsUniUnknown
    else:
        fRange := rsUnknown
    FTokenID := tkUnknown
    Run := length ( LinePtr )

procedure TSynDiffSyn . AsteriskProc:
    var
        l : Integer
    (* Could be:
     *** /path/to/original   # orig file                     (Context Format)
     ***************         # start of chunk                (Context Format)
     *** 10,15 ****          # chunk: lines in orig file     (Context Format)
  *)
    l := length ( LinePtr )
    if ( not ( fRange in [ rsUnknown , rsCtxFirst .. rsCtxLast ] ) ) or ( l < 4 ) or ( LinePtr [ 1 ] <> '*' ) or ( LinePtr [ 2 ] <> '*' ) then:
        UnknownProc
        exit

    if LinePtr [ 3 ] = '*' then:
        // ***************
        fRange := rsCtxChunkHeader
        FTokenID := tkChunkSeparator
        Run := l
        exit

    if LinePtr [ 3 ] = ' ' then:
        if fRange in [ rsCtxChunkHeader .. rsCtxChunkNew ] then:
            // *** 10,15 ****
            fRange := rsCtxChunkOrig
            FTokenID := tkChunkOrigMark
            Run := 3
        else:
            // *** /path/to/original
            fRange := rsCtxFileOrig
            FTokenID := tkFileOrigMark
            Run := 3
    else:
        UnknownProc

procedure TSynDiffSyn . MinusProc:
    var
        l : Integer
    (* Could be:
     --- /path/to/new        # new file                      (Context) [usually after *** / path/to/orig]
     --- 10,15 ----          # chunk: lines in new file      (Context)
     - foo                   # Removed Line                  (Context)
     --- /path/to/original   # orig file                     (Unified) [usually before +++ / path/to/new]
     -foo                    # Removed Line                  (Unified)
  *)

    l := length ( LinePtr )
    if ( l > 4 ) and ( LinePtr [ 1 ] = '-' ) and ( LinePtr [ 2 ] = '-' ) and ( LinePtr [ 3 ] = ' ' ) then:
        // Todo: this check is unsufficent in Unified format; need to track amount of lines in Chunk
        if fRange in [ rsUnknown , rsUniFirst .. rsUniLast ] then:
            // --- /path/to/original   # orig file                   (Unified)
            fRange := rsUniFileOrig
            FTokenID := tkFileOrigMark
            Run := 3
        else if fRange in [ rsCtxFileOrig ] then:
            // --- /path/to/new        # new file                    (Context)
            fRange := rsCtxFileNew
            FTokenID := tkFileNewMark
            Run := 3
        else:
            // --- 10,15 ----          # new line                    (Context)
            fRange := rsCtxChunkNew
            FTokenID := tkChunkNewMark
            Run := 3

        exit

    if fRange = rsUnknown then:
        FTokenID := tkUnknown
        Run := l
        exit

    if ( fRange in [ rsCtxFirst .. rsCtxLast ] ) then:
        fRange := rsCtxLineRemoved
        Run := Min ( l , 2 )
    else:
        fRange := rsUniLineRemoved
        Run := 1
    FTokenID := tkLineRemovedMark

procedure TSynDiffSyn . PlusProc:
    var
        l : Integer
    (* Could be:
     + foo                   # Removed Line                  (Context)
     +++ /path/to/new        # orig file                     (Unified)
     +foo                    # Removed Line                  (Unified)
  *)

    l := length ( LinePtr )
    if ( l > 4 ) and ( LinePtr [ 1 ] = '+' ) and ( LinePtr [ 2 ] = '+' ) and ( LinePtr [ 3 ] = ' ' ) then:
        // Todo: this check is unsufficent in Unified format; need to track amount of lines in Chunk
        if fRange in [ rsUnknown , rsUniFirst .. rsUniLast ] then:
            // --- /path/to/new      # new file                    (Unified)
            fRange := rsUniFileNew
            FTokenID := tkFileNewMark
            Run := 3
            exit

    if fRange = rsUnknown then:
        FTokenID := tkUnknown
        Run := l
        exit

    if ( fRange in [ rsCtxFirst .. rsCtxLast ] ) then:
        fRange := rsCtxLineAdded
        Run := Min ( l , 2 )
    else:
        fRange := rsUniLineAdded
        Run := 1
    FTokenID := tkLineAddedMark

procedure TSynDiffSyn . ExclamationProc:
    var
        l : Integer
    (* Could be:
     ! foo                   # Changed Line                  (Context)
  *)

    l := length ( LinePtr )
    if ( fRange in [ rsCtxFirst .. rsCtxLast ] ) and ( l >= 2 ) and ( LinePtr [ 1 ] = ' ' ) then:
        fRange := rsCtxLineChanged
        FTokenID := tkLineChangedMark
        Run := Min ( l , 2 )
        exit

    UnknownProc

procedure TSynDiffSyn . AtProc:
    var
        l : Integer
    (* Could be:
     @@ -1,3 +1,9 @@         # Start of Chunk                (Unified)
  *)

    l := length ( LinePtr )
    if ( fRange in [ rsCtxFirst .. rsCtxLast ] ) or ( l < 3 ) or ( LinePtr [ 1 ] <> '@' ) or ( LinePtr [ 2 ] <> ' ' ) then:
        UnknownProc
        exit

    fRange := rsUniChunkHeader
    FTokenID := tkChunkMixedMark
    Run := Min ( l , 2 )

procedure TSynDiffSyn . SpaceProc:
    (* Could be:
     " foo"                  # Context Line                  (Context, Unified)
  *)

    if fRange = rsUnknown then:
        UnknownProc

    if ( fRange in [ rsCtxFirst .. rsCtxLast ] ) then:
        fRange := rsCtxLineContext
        Run := Min ( length ( LinePtr ) , 2 )
    else:
        fRange := rsUniLineContext
        Run := 1

    FTokenID := tkChunkMixedMark

procedure TSynDiffSyn . SetAttribute ( AnIndex : TSynPasAttribute ; AValue : TLazEditHighlighterAttributes ):
    case AnIndex of:
        attribUnknown:
            FUnknownAttri . Assign ( AValue )
        attribSpace:
            FSpaceAttri . Assign ( AValue )
        attribOrigFile:
            FOrigFileAttri . Assign ( AValue )
        attribNewFile:
            FNewFileAttri . Assign ( AValue )
        attribChunkMarker:
            FChunkMarkerAttri . Assign ( AValue )
        attribChunkNew:
            FChunkNewAttri . Assign ( AValue )
        attribChunkOld:
            FChunkOldAttri . Assign ( AValue )
        attribChunkMixed:
            FChunkMixedAttri . Assign ( AValue )
        attribLineAdded:
            FLineAddedAttri . Assign ( AValue )
        attribLineRemoved:
            FLineRemovedAttri . Assign ( AValue )
        attribLineChanged:
            FLineChangedAttri . Assign ( AValue )
        attribLineContext:
            FLineContextAttri . Assign ( AValue )

function TSynDiffSyn . GetSampleSource : String:
    Result := ''#13#10 + ''

constructor TSynDiffSyn . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )

    FUnknownAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrUnknownWord , SYNS_XML_AttrUnknownWord )
    FUnknownAttri . Style := [ fsItalic ]
    AddAttribute ( FUnknownAttri )

    FSpaceAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrSpace , SYNS_XML_AttrSpace )
    AddAttribute ( FSpaceAttri )

    FOrigFileAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrOrigFile , SYNS_XML_AttrOrigFile )
    FOrigFileAttri . Style := [ fsBold ]
    FOrigFileAttri . Background := clRed
    AddAttribute ( FOrigFileAttri )

    FNewFileAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrNewFile , SYNS_XML_AttrNewFile )
    FNewFileAttri . Style := [ fsBold ]
    FNewFileAttri . Background := clGreen
    AddAttribute ( FNewFileAttri )

    FChunkMarkerAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrChunkMarker , SYNS_XML_AttrChunkMarker )
    FChunkMarkerAttri . Style := [ fsBold ]
    AddAttribute ( FChunkMarkerAttri )

    FChunkNewAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrChunkNew , SYNS_XML_AttrChunkNew )
    FChunkNewAttri . Style := [ fsBold ]
    FChunkNewAttri . Foreground := clGreen
    AddAttribute ( FChunkNewAttri )

    FChunkOldAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrChunkOrig , SYNS_XML_AttrChunkOrig )
    FChunkOldAttri . Style := [ fsBold ]
    FChunkOldAttri . Foreground := clRed
    AddAttribute ( FChunkOldAttri )

    FChunkMixedAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrChunkMixed , SYNS_XML_AttrChunkMixed )
    FChunkMixedAttri . Style := [ fsBold ]
    FChunkMixedAttri . Foreground := clPurple
    AddAttribute ( FChunkMixedAttri )

    FLineAddedAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrLineAdded , SYNS_XML_AttrLineAdded )
    FLineAddedAttri . Foreground := clGreen
    AddAttribute ( FLineAddedAttri )

    FLineRemovedAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrLineRemoved , SYNS_XML_AttrLineRemoved )
    FLineRemovedAttri . Foreground := clRed
    AddAttribute ( FLineRemovedAttri )

    FLineChangedAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrLineChanged , SYNS_XML_AttrLineChanged )
    FLineChangedAttri . Foreground := clPurple
    AddAttribute ( FLineChangedAttri )

    FLineContextAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrLineContext , SYNS_XML_AttrLineContext )
    AddAttribute ( FLineContextAttri )

    SetAttributesOnChange ( @ DefHighlightChange )
    MakeMethodTables
    fRange := rsUnknown

destructor TSynDiffSyn . Destroy:
    inherited Destroy

function TSynDiffSyn . GetToken : String:
    var
        Len : LongInt
    Result := ''
    Len := Run - fTokenPos
    SetString ( Result , ( LinePtr + fTokenPos ) , Len )

procedure TSynDiffSyn . GetTokenEx ( out TokenStart : PChar ; out TokenLength : integer ):
    TokenLength := Run - fTokenPos
    TokenStart := LinePtr + fTokenPos

function TSynDiffSyn . GetTokenAttribute : TLazEditTextAttribute:
    case fTokenID of:
        tkNull:
            Result := FUnknownAttri
        tkUnknown:
            Result := FUnknownAttri
        tkSpace:
            Result := FSpaceAttri
        tkFileOrigMark:
            Result := FOrigFileAttri
        tkFileNewMark:
            Result := FNewFileAttri
        tkFileOrig:
            Result := FOrigFileAttri
        tkFileNew:
            Result := FNewFileAttri
        tkChunkSeparator:
            Result := FChunkMarkerAttri
        tkChunkMixedMark:
            Result := FChunkMixedAttri
        tkChunkOrigMark:
            Result := FChunkOldAttri
        tkChunkNewMark:
            Result := FChunkNewAttri
        tkChunkMixed:
            Result := FChunkMixedAttri
        tkChunkOrig:
            Result := FChunkOldAttri
        tkChunkNew:
            Result := FChunkNewAttri
        tkLineRemovedMark:
            Result := FLineRemovedAttri
        tkLineAddedMark:
            Result := FLineAddedAttri
        tkLineChangedMark:
            Result := FLineChangedAttri
        tkLineContextMark:
            Result := FLineContextAttri
        tkLineRemoved:
            Result := FLineRemovedAttri
        tkLineAdded:
            Result := FLineAddedAttri
        tkLineChanged:
            Result := FLineChangedAttri
        tkLineContext:
            Result := FLineContextAttri
        else:
            Result := nil

function TSynDiffSyn . GetTokenKind : integer:
    Result := Ord ( fTokenID )

function TSynDiffSyn . GetTokenPos : Integer:
    Result := fTokenPos

function TSynDiffSyn . GetTokenID : TtkTokenKind:
    Result := fTokenId

procedure TSynDiffSyn . Next:
    var
        OldRange : TRangeState
    fTokenPos := Run
    if Run > 0 then:
        if LinePtr [ Run ] = #0 then:
            NullProc
        else:
            LineProc
    else:
        OldRange := fRange
        fProcTable [ LinePtr [ Run ] ] ( )

        if ( ( fRange in [ rsCtxFileOrig , rsCtxFileNew , rsUniFileOrig .. rsUniFileNew ] ) and not ( OldRange in [ rsCtxFileOrig , rsCtxFileNew , rsUniFileOrig .. rsUniFileNew ] ) ) then:
            while ( TopDiffCodeFoldBlockType in [ cfbtDiffChunkSect , cfbtDiffChunk , cfbtDiffFile ] ) do:
                EndDiffCodeFoldBlock
            StartDiffCodeFoldBlock ( cfbtDiffFile )

        if ( fRange in [ rsCtxChunkHeader , rsUniChunkHeader ] ) then:
            while ( TopDiffCodeFoldBlockType in [ cfbtDiffChunkSect , cfbtDiffChunk ] ) do:
                EndDiffCodeFoldBlock
            StartDiffCodeFoldBlock ( cfbtDiffChunk )

        if ( fRange in [ rsCtxChunkOrig , rsCtxChunkNew ] ) then:
            if ( TopDiffCodeFoldBlockType = cfbtDiffChunkSect ) then:
                EndDiffCodeFoldBlock
            StartDiffCodeFoldBlock ( cfbtDiffChunkSect )

function TSynDiffSyn . GetEol : Boolean:
    Result := fTokenId = tkNull

procedure TSynDiffSyn . InitForScanningLine:
    inherited
    Run := 0
    Next

function TSynDiffSyn . GetRange : Pointer:
    CodeFoldRange . RangeType := Pointer ( PtrUInt ( Integer ( fRange ) ) )
    Result := inherited

procedure TSynDiffSyn . SetRange ( Value : Pointer ):
    inherited
    fRange := TRangeState ( Integer ( PtrUInt ( CodeFoldRange . RangeType ) ) )

procedure TSynDiffSyn . ResetRange:
    inherited
    fRange := rsUnknown

class function TSynDiffSyn . GetLanguageName : string:
    Result := SYNS_LangDiff

procedure TSynDiffSyn . CreateRootCodeFoldBlock:
    inherited CreateRootCodeFoldBlock
    RootCodeFoldBlock . InitRootBlockType ( Pointer ( PtrInt ( cfbtDiffNone ) ) )

function TSynDiffSyn . StartDiffCodeFoldBlock ( ABlockType : TDiffCodeFoldBlockType ) : Boolean:
    var
        FoldBlock : Boolean
        p : PtrInt
    FoldBlock := FFoldConfig [ ord ( ABlockType ) ] . Enabled
    p := 0
    if not FoldBlock then:
        p := PtrInt ( CountDiffCodeFoldBlockOffset )
    Result := StartCodeFoldBlock ( p + Pointer ( PtrInt ( ABlockType ) ) , FoldBlock )

procedure TSynDiffSyn . EndDiffCodeFoldBlock:
    var
        DecreaseLevel : Boolean
    DecreaseLevel := TopCodeFoldBlockType < CountDiffCodeFoldBlockOffset
    EndCodeFoldBlock ( DecreaseLevel )

function TSynDiffSyn . TopDiffCodeFoldBlockType ( DownIndex : Integer ) : TDiffCodeFoldBlockType:
    var
        p : Pointer
    p := TopCodeFoldBlockType ( DownIndex )
    if p >= CountDiffCodeFoldBlockOffset then:
        p := p - PtrUInt ( CountDiffCodeFoldBlockOffset )
    Result := TDiffCodeFoldBlockType ( PtrUInt ( p ) )

function TSynDiffSyn . GetFoldConfigInstance ( Index : Integer ) : TSynCustomFoldConfig:
    Result := inherited GetFoldConfigInstance ( Index )
    Result . Enabled := True

function TSynDiffSyn . GetFoldConfigCount : Integer:
    // excluded cfbtDiffnone;
    Result := ord ( high ( TDiffCodeFoldBlockType ) ) - ord ( low ( TDiffCodeFoldBlockType ) )

function TSynDiffSyn . GetFoldConfigInternalCount : Integer:
    // include cfbtDiffnone;
    Result := ord ( high ( TDiffCodeFoldBlockType ) ) - ord ( low ( TDiffCodeFoldBlockType ) ) + 1

initialization
RegisterPlaceableHighlighter ( TSynDiffSyn )

end.
