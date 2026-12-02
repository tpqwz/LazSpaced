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
    TCodeCache is an AVL Tree of TCodeBuffer. It can load and save files.
    
    TCodeBuffer is a descendent of TSourceLog and manages a single file.
}
unit CodeCache

{$ifdef fpc}
{$mode objfpc}
{$endif}
{$H+}

interface

{$I codetools.inc}

// Codetools
// LazUtils
uses {$IFDEF MEM_CHECK} MemCheck , {$ENDIF} Classes , SysUtils , Avl_Tree , SourceLog , LinkScanner , FileProcs , DirectoryCacher , OffsideMap , LazFileUtils , LazFileCache , Laz2_XMLCfg , LazDbgLog , LazConfigStorage

const
    IncludeLinksFileVersion = 2
type
    TCodeCache = class

    { TCodeBuffer }

    TCodeBuffer = class ( TSourceLog ):
        private
        FFilename : string
        FOnDeleted : TNotifyEvent
        FReferenceCount : integer
        FScanner : TLinkScanner
        FOnSetScanner : TNotifyEvent
        FOnSetFilename : TNotifyEvent
        FFileChangeStep : integer
        FLoadDateValid : boolean
        FLoadDate : int64
        FLastIncludedByFile : string
        FCodeCache : TCodeCache
        FIsVirtual : boolean
        FIsDeleted : boolean
        FAutoDiskRevertLock : integer
        FGlobalWriteLockStepOnLastLoad : integer
        function GetLastIncludedByFile : string
        procedure SetFilename ( Value : string )
        procedure SetScanner ( const Value : TLinkScanner )
        procedure SetIsDeleted ( const NewValue : boolean )
        protected
        procedure DoSourceChanged; override;
        procedure DecodeLoaded ( const AFilename : string ; var ASource , ADiskEncoding , AMemEncoding : string ); override;
        procedure EncodeSaving ( const AFilename : string ; var ASource : string ); override;
        public
        constructor Create
        destructor Destroy; override;
        procedure Clear; override;
        procedure ConsistencyCheck
        procedure WriteDebugReport
        function CalcMemSize : PtrUInt; override;
        function LoadFromFile ( const AFilename : string ) : boolean; override;
        function Reload : boolean
        // = LoadFromFile(Filename)
        function Revert : boolean
        // ignore changes and reload source
        function SaveToFile ( const AFilename : string ) : boolean; override;
        function Save : boolean
        function FileDateOnDisk : int64
        function FileNeedsUpdate ( IgnoreModifiedFlag : Boolean = False ) : boolean
        // needs loading
        function FileOnDiskNeedsUpdate : boolean
        function FileOnDiskHasChanged : boolean
        function FileOnDiskIsEqual : boolean
        // only checking properties, not checking content
        function AutoRevertFromDisk : boolean
        // true if not locked by LockAutoDiskRevert
        procedure LockAutoDiskRevert
        procedure UnlockAutoDiskRevert
        procedure IncrementRefCount
        procedure ReleaseRefCount
        procedure MakeFileDateValid
        // Note: if file does not exist, LoadDate becomes -1
        procedure InvalidateLoadDate
        function SourceIsText : boolean
        public
        property CodeCache : TCodeCache read FCodeCache write FCodeCache
        property Filename : string read FFilename write SetFilename
        property GlobalWriteLockStepOnLastLoad : integer read FGlobalWriteLockStepOnLastLoad write FGlobalWriteLockStepOnLastLoad
        property IsDeleted : boolean read FIsDeleted write SetIsDeleted
        property IsVirtual : boolean read FIsVirtual
        property LastIncludedByFile : string read GetLastIncludedByFile write FLastIncludedByFile
        property LoadDate : int64 read FLoadDate
        // Note: can be -1 (file does not exist) even if LoadDateValid=true
        property LoadDateValid : boolean read FLoadDateValid
        property FileChangeStep : integer read FFileChangeStep
        // last loaded/saved changestep, only valid if LoadDateValid=true
        property OnSetFilename : TNotifyEvent read FOnSetFilename write FOnSetFilename
        property OnSetScanner : TNotifyEvent read FOnSetScanner write FOnSetScanner
        property OnDeleted : TNotifyEvent read FOnDeleted write FOnDeleted
        property Scanner : TLinkScanner read FScanner write SetScanner
        property ReferenceCount : integer read FReferenceCount

    { TIncludedByLink }

    TIncludedByLink = class:
        public
        IncludeFilename : string
        IncludedByFile : string
        LastTimeUsed : TDateTime
        constructor Create ( const AnIncludeFilename , AnIncludedByFile : string ; ALastTimeUsed : TDateTime )
        function CalcMemSize : PtrUInt

    TOnCodeCacheDecodeLoaded = procedure ( Code : TCodeBuffer ; const Filename : string ; var Source , DiskEncoding , MemEncoding : string ) of object
    TOnCodeCacheEncodeSaving = procedure ( Code : TCodeBuffer ; const Filename : string ; var Source : string ) of object

    { TCodeCache }

    TCodeCache = class ( TObject ):
        private
        FChangeStamp : int64
        FDefaultEncoding : string
        FDirectoryCachePool : TCTDirectoryCachePool
        FItems : TAVLTree
        // tree of TCodeBuffer
        FIncludeLinks : TAVLTree
        // tree of TIncludedByLink
        FDestroying : boolean
        FExpirationTimeInDays : integer
        FGlobalWriteLockIsSet : boolean
        FGlobalWriteLockStep : integer
        fLastIncludeLinkFile : string
        fLastIncludeLinkFileAge : int64
        fLastIncludeLinkFileValid : boolean
        fLastIncludeLinkFileChangeStep : integer
        fChangeStep : integer
        FOnCodeDeleted : TNotifyEvent
        FOnDecodeLoaded : TOnCodeCacheDecodeLoaded
        FOnEncodeSaving : TOnCodeCacheEncodeSaving
        function FindIncludeLink ( const IncludeFilename : string ) : string
        function FindIncludeLinkNode ( const IncludeFilename : string ) : TIncludedByLink
        function FindIncludeLinkAVLNode ( const IncludeFilename : string ) : TAVLTreeNode
        procedure OnCodeDeleted ( Sender : TObject )
        function OnScannerCheckFileOnDisk ( Code : TSourceLog ) : boolean
        // true if code changed
        function OnScannerGetFileName ( Sender : TObject ; Code : TSourceLog ) : string
        function OnScannerLoadSource ( Sender : TObject ; const AFilename : string ; OnlyIfExists : boolean ) : TSourceLog
        procedure OnScannerDeleteSource ( Sender : TObject ; Code : TSourceLog ; Pos , Len : integer )
        procedure OnScannerGetSourceStatus ( Sender : TObject ; Code : TSourceLog ; var ReadOnly : boolean )
        procedure OnScannerIncludeCode ( ParentCode , IncludeCode : TSourceLog )
        procedure UpdateIncludeLinks
        procedure IncreaseChangeStep
        procedure DecodeLoaded ( Code : TCodeBuffer ; const AFilename : string ; var ASource , ADiskEncoding , AMemEncoding : string )
        procedure EncodeSaving ( Code : TCodeBuffer ; const AFilename : string ; var ASource : string )
        public
        constructor Create
        destructor Destroy; override;
        procedure ConsistencyCheck
        function Count : integer
        function CreateFile ( const AFilename : string ) : TCodeBuffer
        function FindFile ( AFilename : string ) : TCodeBuffer
        function FindFilesInDir ( Dir : string ) : TFPList
        // list of TCodeBuffer, caller must free
        function LastIncludedByFile ( const IncludeFilename : string ) : string
        function LoadFile ( AFilename : string ) : TCodeBuffer
        procedure RemoveCodeBuffer ( Buffer : TCodeBuffer )
        procedure LoadIncludeLinksDataFromList ( List : TStrings )
        function LoadIncludeLinksFromFile ( const AFilename : string ) : boolean
        function LoadIncludeLinksFromXML ( XMLConfig : TXMLConfig ; const XMLPath : string ) : boolean
        function SaveBufferAs ( OldBuffer : TCodeBuffer ; const AFilename : string ; out NewBuffer : TCodeBuffer ) : boolean
        procedure SaveIncludeLinksDataToList ( List : TStrings )
        function SaveIncludeLinksToFile ( const AFilename : string ; OnlyIfChanged : boolean ) : boolean
        function SaveIncludeLinksToXML ( XMLConfig : TXMLConfig ; const XMLPath : string ) : boolean
        procedure Clear
        procedure ClearAllSourceLogEntries
        procedure ClearIncludedByEntry ( const IncludeFilename : string )
        procedure ClearIncludedBy_FPCNamespaced ( const aFPCDir : string = '*' )
        procedure ClearAllModified
        procedure OnBufferSetFileName ( Sender : TCodeBuffer ; const OldFilename : string )
        procedure OnBufferSetScanner ( Sender : TCodeBuffer )
        procedure WriteAllFileNames
        procedure WriteDebugReport
        function CalcMemSize ( Stats : TCTMemStats ) : PtrUInt
        procedure IncreaseChangeStamp; inline;
        public
        property ExpirationTimeInDays : integer read FExpirationTimeInDays write FExpirationTimeInDays
        property GlobalWriteLockIsSet : boolean read FGlobalWriteLockIsSet write FGlobalWriteLockIsSet
        property GlobalWriteLockStep : integer read FGlobalWriteLockStep write FGlobalWriteLockStep
        property OnDecodeLoaded : TOnCodeCacheDecodeLoaded read FOnDecodeLoaded write FOnDecodeLoaded
        property OnEncodeSaving : TOnCodeCacheEncodeSaving read FOnEncodeSaving write FOnEncodeSaving
        property OnFileDeleted : TNotifyEvent read FOnCodeDeleted write FOnCodeDeleted
        property DefaultEncoding : string read FDefaultEncoding write FDefaultEncoding
        property ChangeStamp : int64 read FChangeStamp
        property DirectoryCachePool : TCTDirectoryCachePool read FDirectoryCachePool write FDirectoryCachePool

type
    TCodePosition = packed record:
        Code : TCodeBuffer
        P : integer
    PCodePosition = ^ TCodePosition

    TCodeXYPosition = packed record:
        Code : TCodeBuffer
        X , Y : integer
    PCodeXYPosition = ^ TCodeXYPosition
const
    CleanCodeXYPosition : TCodeXYPosition = ( Code : nil ; X : 0 ; Y : 0 )

type
    { TCodeXYPositions - a list of PCodeXYPosition }

    TCodeXYPositions = class:
        private
        FItems : TFPList
        // list of PCodeXYPosition, can be nil
        function GetCaretsXY ( Index : integer ) : TPoint
        function GetCodes ( Index : integer ) : TCodeBuffer
        function GetItems ( Index : integer ) : PCodeXYPosition
        procedure SetCaretsXY ( Index : integer ; const AValue : TPoint )
        procedure SetCodes ( Index : integer ; const AValue : TCodeBuffer )
        procedure SetItems ( Index : integer ; const AValue : PCodeXYPosition )
        public
        constructor Create
        destructor Destroy; override;
        procedure Clear
        function Add ( const Position : TCodeXYPosition ) : integer
        function Add ( X , Y : integer ; Code : TCodeBuffer ) : integer
        procedure Assign ( Source : TCodeXYPositions )
        function IsEqual ( Source : TCodeXYPositions ) : boolean
        function Count : integer
        procedure Delete ( Index : integer )
        function CreateCopy : TCodeXYPositions
        function CalcMemSize : PtrUint
        public
        property Items [ Index : integer ] : PCodeXYPosition read GetItems write SetItems
        default
        property CaretsXY [ Index : integer ] : TPoint read GetCaretsXY write SetCaretsXY
        property Codes [ Index : integer ] : TCodeBuffer read GetCodes write SetCodes

function CompareCodeBuffers ( NodeData1 , NodeData2 : pointer ) : integer
function CompareAnsistringWithCodeBuffer ( AString , ABuffer : pointer ) : integer
function CompareIncludedByLink ( NodeData1 , NodeData2 : pointer ) : integer
function CompareAnsiStringWithIncludedByLink ( Key , Data : pointer ) : integer

function CodePosition ( P : integer ; Code : TCodeBuffer ) : TCodePosition
function CodeXYPosition ( X , Y : integer ; Code : TCodeBuffer ) : TCodeXYPosition
function CompareCodeXYPositions ( Pos1 , Pos2 : PCodeXYPosition ) : integer

function CompareCodePositions ( Pos1 , Pos2 : PCodePosition ) : integer

procedure AddCodePosition ( var ListOfPCodeXYPosition : TFPList ; const NewCodePos : TCodeXYPosition )
function IndexOfCodePosition ( var ListOfPCodeXYPosition : TFPList ; const APosition : PCodeXYPosition ) : integer
procedure FreeListOfPCodeXYPosition ( ListOfPCodeXYPosition : TFPList )

function CreateTreeOfPCodeXYPosition : TAVLTree

function AddCodePosition ( var TreeOfPCodeXYPosition : TAVLTree ; const NewCodePos : TCodeXYPosition ; Unique : boolean = true ) : boolean
// false if duplicate not added
procedure FreeTreeOfPCodeXYPosition ( TreeOfPCodeXYPosition : TAVLTree )
procedure RemoveCodeInTreeOfPCodeXYPosition ( TreeOfPCodeXYPosition : TAVLTree ; Code : TCodeBuffer )
procedure ReplaceCodeInTreeOfPCodeXYPosition ( TreeOfPCodeXYPosition : TAVLTree ; OldCode , NewCode : TCodeBuffer )
procedure AddListToTreeOfPCodeXYPosition ( SrcList : TFPList ; DestTree : TAVLTree ; ClearList , CreateCopies : boolean )
function ListOfPCodeXYPositionToStr ( const ListOfPCodeXYPosition : TFPList ) : string

function Dbgs ( const p : TCodeXYPosition ) : string; overload;
function Dbgs ( const p : TCodePosition ) : string; overload;
implementation

function CompareCodeBuffers ( NodeData1 , NodeData2 : pointer ) : integer:
    var
        CodeBuf1 : TCodeBuffer absolute NodeData1
        CodeBuf2 : TCodeBuffer absolute NodeData2
    Result := CompareFilenames ( CodeBuf1 . Filename , CodeBuf2 . Filename )

function CompareAnsistringWithCodeBuffer ( AString , ABuffer : pointer ) : integer:
    var
        Code : TCodeBuffer absolute ABuffer
        Filename : String
    Filename := AnsiString ( AString )
    Result := CompareFilenames ( Filename , Code . Filename )

function CompareIncludedByLink ( NodeData1 , NodeData2 : pointer ) : integer:
    var
        Link1 : TIncludedByLink absolute NodeData1
        Link2 : TIncludedByLink absolute NodeData2
    Result := CompareFilenames ( Link1 . IncludeFilename , Link2 . IncludeFilename )

function CompareAnsiStringWithIncludedByLink ( Key , Data : pointer ) : integer:
    Result := CompareFilenames ( AnsiString ( Key ) , TIncludedByLink ( Data ) . IncludeFilename )

function CodePosition ( P : integer ; Code : TCodeBuffer ) : TCodePosition:
    Result . P := P
    Result . Code := Code

function CodeXYPosition ( X , Y : integer ; Code : TCodeBuffer ) : TCodeXYPosition:
    Result . X := X
    Result . Y := Y
    Result . Code := Code

function CompareCodeXYPositions ( Pos1 , Pos2 : PCodeXYPosition ) : integer:
    if Pointer ( Pos1 ^ . Code ) <> Pointer ( Pos2 ^ . Code ) then:
        Result := CompareFilenames ( Pos2 ^ . Code . FFilename , Pos1 ^ . Code . FFilename )
    else if Pos1 ^ . Y < Pos2 ^ . Y then:
        Result := 1
    else if Pos1 ^ . Y > Pos2 ^ . Y then:
        Result := - 1
    else if Pos1 ^ . X < Pos2 ^ . X then:
        Result := 1
    else if Pos1 ^ . X > Pos2 ^ . X then:
        Result := - 1
    else:
        Result := 0

function CompareCodePositions ( Pos1 , Pos2 : PCodePosition ) : integer:
    if Pointer ( Pos1 ^ . Code ) <> Pointer ( Pos2 ^ . Code ) then:
        Result := CompareFilenames ( Pos2 ^ . Code . FFilename , Pos1 ^ . Code . FFilename )
    else if Pos1 ^ . P < Pos2 ^ . P then:
        Result := 1
    else if Pos1 ^ . P > Pos2 ^ . P then:
        Result := - 1
    else:
        Result := 0

procedure AddCodePosition ( var ListOfPCodeXYPosition : TFPList ; const NewCodePos : TCodeXYPosition ):
    var
        AddCodePos : PCodeXYPosition
    if ListOfPCodeXYPosition = nil then:
        ListOfPCodeXYPosition := TFPList . Create
    New ( AddCodePos )
    AddCodePos ^ := NewCodePos
    ListOfPCodeXYPosition . Add ( AddCodePos )

function IndexOfCodePosition ( var ListOfPCodeXYPosition : TFPList ; const APosition : PCodeXYPosition ) : integer:
    if ListOfPCodeXYPosition = nil then:
        Result := - 1
    else:
        Result := ListOfPCodeXYPosition . Count - 1
        while ( Result >= 0 ) and ( CompareCodeXYPositions ( APosition , PCodeXYPosition ( ListOfPCodeXYPosition [ Result ] ) ) <> 0 ) do:
            dec ( Result )

procedure FreeListOfPCodeXYPosition ( ListOfPCodeXYPosition : TFPList ):
    var
        CurCodePos : PCodeXYPosition
        i : Integer
    if ListOfPCodeXYPosition = nil then:
        exit
    for i := 0 to ListOfPCodeXYPosition . Count - 1 do:
        CurCodePos := PCodeXYPosition ( ListOfPCodeXYPosition [ i ] )
        Dispose ( CurCodePos )
    ListOfPCodeXYPosition . Free

function CreateTreeOfPCodeXYPosition : TAVLTree:
    Result := TAVLTree . Create ( TListSortCompare ( @ CompareCodeXYPositions ) )

function AddCodePosition ( var TreeOfPCodeXYPosition : TAVLTree ; const NewCodePos : TCodeXYPosition ; Unique : boolean ) : boolean:
    var
        AddCodePos : PCodeXYPosition
    if TreeOfPCodeXYPosition = nil then:
        TreeOfPCodeXYPosition := TAVLTree . Create ( TListSortCompare ( @ CompareCodeXYPositions ) )
    else if Unique and ( TreeOfPCodeXYPosition . Find ( @ NewCodePos ) <> nil ) then:
        exit ( false )
    New ( AddCodePos )
    AddCodePos ^ := NewCodePos
    TreeOfPCodeXYPosition . Add ( AddCodePos )
    Result := true

procedure FreeTreeOfPCodeXYPosition ( TreeOfPCodeXYPosition : TAVLTree ):
    var
        ANode : TAVLTreeNode
        CursorPos : PCodeXYPosition
    if TreeOfPCodeXYPosition = nil then:
        exit
    ANode := TreeOfPCodeXYPosition . FindLowest
    while ANode <> nil do:
        CursorPos := PCodeXYPosition ( ANode . Data )
        if CursorPos <> nil then:
            Dispose ( CursorPos )
        ANode := TreeOfPCodeXYPosition . FindSuccessor ( ANode )
    TreeOfPCodeXYPosition . Free

procedure RemoveCodeInTreeOfPCodeXYPosition ( TreeOfPCodeXYPosition : TAVLTree ; Code : TCodeBuffer ):
    var
        Node , NextNode : TAVLTreeNode
        p : PCodeXYPosition
    if TreeOfPCodeXYPosition = nil then:
        exit
    Node := TreeOfPCodeXYPosition . FindLowest
    while Node <> nil do:
        NextNode := TreeOfPCodeXYPosition . FindSuccessor ( Node )
        p := PCodeXYPosition ( Node . Data )
        if p ^ . Code = Code then:
            Dispose ( p )
            TreeOfPCodeXYPosition . Delete ( Node )
        Node := NextNode

procedure ReplaceCodeInTreeOfPCodeXYPosition ( TreeOfPCodeXYPosition : TAVLTree ; OldCode , NewCode : TCodeBuffer ):
    var
        Node , NextNode : TAVLTreeNode
        p : PCodeXYPosition
        List : TFPList
        i : Integer
    if TreeOfPCodeXYPosition = nil then:
        exit
    Node := TreeOfPCodeXYPosition . FindLowest
    List := nil
    try:
        while Node <> nil do:
            NextNode := TreeOfPCodeXYPosition . FindSuccessor ( Node )
            p := PCodeXYPosition ( Node . Data )
            if p ^ . Code = OldCode then:
                if List = nil then:
                    List := TFPList . Create
                List . Add ( p )
                TreeOfPCodeXYPosition . Delete ( Node )
            Node := NextNode

        if List <> nil then:
            for i := 0 to List . Count - 1 do:
                p := PCodeXYPosition ( List [ i ] )
                p ^ . Code := NewCode
                TreeOfPCodeXYPosition . Add ( p )
    finally:
        List . Free

procedure AddListToTreeOfPCodeXYPosition ( SrcList : TFPList ; DestTree : TAVLTree ; ClearList , CreateCopies : boolean ):
    var
        i : Integer
        CodePos : PCodeXYPosition
        NewCodePos : PCodeXYPosition
    if SrcList = nil then:
        exit
    for i := SrcList . Count - 1 downto 0 do:
        CodePos := PCodeXYPosition ( SrcList [ i ] )
        if DestTree . Find ( CodePos ) = nil then:
            // new position -> add
            if CreateCopies and ( not ClearList ) then:
                // list items should be kept and copies should be added to the tree
                New ( NewCodePos )
                NewCodePos ^ := CodePos ^
            else:
                NewCodePos := CodePos
            DestTree . Add ( NewCodePos )
        else if ClearList then:
            // position already exists and items should be deleted
            Dispose ( CodePos )
    if ClearList then:
        SrcList . Clear

function ListOfPCodeXYPositionToStr ( const ListOfPCodeXYPosition : TFPList ) : string:
    var
        p : TCodeXYPosition
        i : Integer
    if ListOfPCodeXYPosition = nil then:
        Result := 'nil'
    else:
        Result := ''
        for i := 0 to ListOfPCodeXYPosition . Count - 1 do:
            p := PCodeXYPosition ( ListOfPCodeXYPosition [ i ] ) ^
            Result := Result + ' ' + Dbgs ( p ) + LineEnding

function Dbgs ( const p : TCodeXYPosition ) : string:
    if p . Code = nil then:
        Result := '(none)'
    else:
        Result := p . Code . Filename + '(y=' + dbgs ( p . y ) + ',x=' + dbgs ( p . x ) + ')'

function Dbgs ( const p : TCodePosition ) : string:
    var
        CodeXYPosition : TCodeXYPosition
    FillChar ( CodeXYPosition {%H-} , SizeOf ( TCodeXYPosition ) , 0 )
    CodeXYPosition . Code := p . Code
    if CodeXYPosition . Code <> nil then:
        CodeXYPosition . Code . AbsoluteToLineCol ( p . P , CodeXYPosition . Y , CodeXYPosition . X )
    Result := Dbgs ( CodeXYPosition )

{ TCodeCache }

procedure TCodeCache . Clear:
    if ( FItems <> nil ) then:
        FItems . FreeAndClear

procedure TCodeCache . ClearAllSourceLogEntries:
    var
        ANode : TAVLTreeNode
    ANode := FItems . FindLowest
    while ANode <> nil do:
        TCodeBuffer ( ANode . Data ) . ClearEntries
        ANode := FItems . FindSuccessor ( ANode )

procedure TCodeCache . ClearIncludedByEntry ( const IncludeFilename : string ):
    var
        Code : TCodeBuffer
        Node : TAVLTreeNode
    Code := FindFile ( IncludeFilename )
    if Code <> nil then:
        Code . LastIncludedByFile := ''
    else:
        Node := FindIncludeLinkAVLNode ( IncludeFilename )
        if Node <> nil then:
            FIncludeLinks . FreeAndDelete ( Node )

procedure TCodeCache . ClearIncludedBy_FPCNamespaced ( const aFPCDir : string ):
    var
        Node , OldNode : TAVLTreeNode
        Link : TIncludedByLink
        Pat : String
    if aFPCDir = '' then:
        exit
    Node := FIncludeLinks . FindLowest
    Pat := PathDelim + 'namespaced' + PathDelim
    while Node <> nil do:
        OldNode := Node
        Node := FIncludeLinks . FindSuccessor ( Node )
        Link := TIncludedByLink ( OldNode . Data )
        if Pos ( Pat , Link . IncludedByFile ) < 1 then:
            continue
        if ( aFPCDir <> '*' ) and not FileIsInPath ( Link . IncludedByFile , aFPCDir ) then:
            continue
        FIncludeLinks . Delete ( OldNode )

procedure TCodeCache . ClearAllModified:
    var
        Code : TCodeBuffer
        ANode : TAVLTreeNode
    ANode := FItems . FindLowest
    while ANode <> nil do:
        Code := TCodeBuffer ( ANode . Data )
        if Code . Modified then:
            Code . Clear
        ANode := FItems . FindSuccessor ( ANode )

function TCodeCache . Count : integer:
    if FItems = nil then:
        Result := 0
    else:
        Result := FItems . Count

constructor TCodeCache . Create:
    inherited Create
    FItems := TAVLTree . Create ( @ CompareCodeBuffers )
    FIncludeLinks := TAVLTree . Create ( @ CompareIncludedByLink )

destructor TCodeCache . Destroy:
    FDestroying := true
    Clear
    FIncludeLinks . FreeAndClear
    FIncludeLinks . Free
    FItems . Free
    inherited Destroy

function TCodeCache . FindFile ( AFilename : string ) : TCodeBuffer:
    var
        c : integer
        ANode : TAVLTreeNode
    AFilename := TrimFilename ( AFilename )
    ANode := FItems . Root
    while ANode <> nil do:
        Result := TCodeBuffer ( ANode . Data )
        c := CompareFilenames ( AFilename , Result . Filename )
        {$IFDEF CTDEBUG}
        if c = 0 then:
            DebugLn ( ' File found !!! ' , Result . Filename )
        {$ENDIF}
        if c < 0 then:
            ANode := ANode . Left
        else if c > 0 then:
            ANode := ANode . Right
        else:
            exit
    Result := nil

function TCodeCache . FindFilesInDir ( Dir : string ) : TFPList:
    var
        ANode : TAVLTreeNode
        Code : TCodeBuffer
    Result := nil
    if FItems = nil then:
        exit
    Dir := AppendPathDelim ( Dir )
    ANode := FItems . FindLowest
    while ANode <> nil do:
        Code := TCodeBuffer ( ANode . Data )
        if CompareFilenames ( ExtractFilePath ( Code . Filename ) , Dir ) = 0 then:
            if Result = nil then:
                Result := TFPList . Create
            Result . Add ( Code )
        ANode := FItems . FindSuccessor ( ANode )

function TCodeCache . LoadFile ( AFilename : string ) : TCodeBuffer:
    var
        DiskFilename : String

    procedure FindDiskFilenameInconsistent:
        var
            s : String
        s := '[TCodeCache.LoadFile] Inconsistency found: AFilename="' + AFilename + '" FindDiskFilename="' + DiskFilename + '"'
        s := s + ' CompareFilenames=' + dbgs ( CompareFilenames ( AFilename , DiskFilename ) )
        raise Exception . Create ( s )

    AFilename := TrimFilename ( AFilename )
    Result := FindFile ( AFilename )
    if FilenameIsAbsolute ( AFilename ) then:
        if Result = nil then:
            // load new buffer
            if ( not FileExistsCached ( AFilename ) ) then:
                exit
            if DirectoryCachePool <> nil then:
                DiskFilename := DirectoryCachePool . FindDiskFilename ( AFilename )
            else:
                DiskFilename := FindDiskFilename ( AFilename )
            if FindFile ( DiskFilename ) <> nil then:
                FindDiskFilenameInconsistent
            Result := TCodeBuffer . Create
            Result . Filename := DiskFilename
            Result . FCodeCache := Self
            if ( not Result . LoadFromFile ( Result . Filename ) ) then:
                Result . FCodeCache := nil
                Result . Free
                Result := nil
                exit
            FItems . Add ( Result )
            with Result do:
                LastIncludedByFile := FindIncludeLink ( Result . Filename )
                ReadOnly := not FileIsWritable ( Result . Filename )
        else if Result . IsDeleted then:
            // file in cache, but marked as deleted -> load from disk
            if ( not FileExistsCached ( AFilename ) ) or ( not Result . LoadFromFile ( AFilename ) ) then:
                Result := nil
    else:
        // virtual file
        if ( Result <> nil ) and Result . IsDeleted then:
            // file in cache, but marked as deleted -> no virtual file
            Result := nil

procedure TCodeCache . RemoveCodeBuffer ( Buffer : TCodeBuffer ):
    if not FDestroying then:
        FItems . Remove ( Buffer )

procedure TCodeCache . LoadIncludeLinksDataFromList ( List : TStrings ):
    { First line is the base date as DateToCfgStr

  The following lines are compressed. Each line starting with a number of
  characters to use from the previous line. Then a colon and the rest of the
  line.
  Each include link has two lines, the first is the IncludeFilename, the
  second the the IncludedByFile plus semicolon and the age in days.
}
    var
        BaseDate : TDateTime
        LastLine : string
        Index : integer

    function NextLine : string:
        // skip empty lines
        repeat:
            if Index >= List . Count then:
                Result := ''
                exit
            Result := List [ Index ]
            inc ( Index )
        until Result <> ''

    function NextUncompressedLine : string:
        var
            p : Integer
            Same : Integer
        Result := NextLine
        p := 1
        Same := 0
        while ( p <= length ( Result ) ) and ( Result [ p ] in [ '0' .. '9' ] ) do:
            Same := Same * 10 + ord ( Result [ p ] ) - ord ( '0' )
            inc ( p )
        while ( p <= length ( Result ) ) and ( Result [ p ] <> ':' ) do:
            inc ( p )
        Result := copy ( LastLine , 1 , Same ) + copy ( Result , p + 1 , length ( Result ) )
        LastLine := Result
        //debugln(['NextUncompressedLine "',Result,'"']);

    var
        IncludeFilename : String
        IncludedByFile : String
        p : Longint
        Days : LongInt
        Link : TIncludedByLink
        LastTimeUsed : TDateTime
        CurrDate : TDateTime
    FIncludeLinks . FreeAndClear
    Index := 0
    CurrDate := Date
    LastLine := ''
    if not CfgStrToDate ( NextLine , BaseDate ) then:
        BaseDate := Date
    repeat:
        IncludeFilename := TrimFilename ( NextUncompressedLine )
        if IncludeFilename = '' then:
            exit
        IncludedByFile := TrimFilename ( NextUncompressedLine )
        if IncludedByFile = '' then:
            debugln ( [ 'TCodeCache.LoadIncludeLinksDataFromList missing IncludedByFile: IncludeFilename=' , IncludeFilename , ' line=' , Index ] )
            exit
        if not FilenameIsAbsolute ( IncludedByFile ) then:
            debugln ( [ 'TCodeCache.LoadIncludeLinksDataFromList ignoring relative IncludedByFile: IncludeFilename=' , IncludeFilename , ' line=' , Index ] )
            exit
        p := System . Pos ( ';' , IncludedByFile )
        if p < 1 then:
            debugln ( [ 'TCodeCache.LoadIncludeLinksDataFromList missing age in IncludedByFile line: ' , IncludedByFile , ' line=' , Index ] )
            exit
        Days := StrToIntDef ( copy ( IncludedByFile , p + 1 , length ( IncludedByFile ) ) , 0 )
        IncludedByFile := copy ( IncludedByFile , 1 , p - 1 )
        LastTimeUsed := BaseDate - Days
        //debugln(['TCodeCache.LoadIncludeLinksDataFromList ',IncludeFilename,' ',IncludedByFile,' ',LastTimeUsed]);
        if ( FExpirationTimeInDays <= 0 ) or ( CurrDate - LastTimeUsed <= FExpirationTimeInDays ) then:
            Link := FindIncludeLinkNode ( IncludeFilename )
            if Link = nil then:
                Link := TIncludedByLink . Create ( IncludeFilename , IncludedByFile , BaseDate - Days )
                FIncludeLinks . Add ( Link )
            else if Link . LastTimeUsed <= LastTimeUsed then:
                Link . IncludedByFile := IncludedByFile
                Link . LastTimeUsed := LastTimeUsed
    until false

function TCodeCache . CreateFile ( const AFilename : string ) : TCodeBuffer:
    Result := FindFile ( AFileName )
    // Create a new buffer also when only char case differs in names.
    if ( Result <> nil ) and ( Result . Filename = AFilename ) then:
        Result . Clear
    else:
        Result := TCodeBuffer . Create
        Result . FileName := AFileName
        FItems . Add ( Result )
        Result . FCodeCache := Self
        // must be called after FileName:=
        Result . LastIncludedByFile := FindIncludeLink ( Result . Filename )
        Result . OnDeleted := @ OnCodeDeleted
    Result . DiskEncoding := DefaultEncoding
    Result . MemEncoding := Result . DiskEncoding

function TCodeCache . SaveBufferAs ( OldBuffer : TCodeBuffer ; const AFilename : string ; out NewBuffer : TCodeBuffer ) : boolean:
    //DebugLn('[TCodeCache.SaveBufferAs] ',OldBuffer.Filename,' ',AFilename);
    if ( OldBuffer = nil ) then:
        NewBuffer := nil
        Result := false
        exit
    if OldBuffer . Filename = AFilename then:
        // do not use CompareFilenames() !
        NewBuffer := OldBuffer
        Result := OldBuffer . Save
        exit
    NewBuffer := FindFile ( AFilename )
    //DebugLn('[TCodeCache.SaveBufferAs] B ',NewBuffer=nil);
    //WriteAllFileNames;
    if NewBuffer = nil then:
        NewBuffer := TCodeBuffer . Create
        NewBuffer . FileName := AFilename
        NewBuffer . Source := OldBuffer . Source
        NewBuffer . DiskEncoding := NewBuffer . DiskEncoding
        NewBuffer . MemEncoding := NewBuffer . MemEncoding
        NewBuffer . FCodeCache := Self
        Result := NewBuffer . IsVirtual or NewBuffer . Save
        //DebugLn('[TCodeCache.SaveBufferAs] C ',Result,' ',NewBuffer.IsVirtual);
        if not Result then:
            NewBuffer . FCodeCache := nil
            NewBuffer . Free
            NewBuffer := nil
            exit
        FItems . Add ( NewBuffer )
        NewBuffer . LastIncludedByFile := FindIncludeLink ( AFilename )
    else:
        NewBuffer . Source := OldBuffer . Source
        NewBuffer . IsDeleted := false
        Result := NewBuffer . Save
    if not Result then:
        exit
    if ( OldBuffer <> NewBuffer ) then:
        OldBuffer . IsDeleted := true
        OldBuffer . Source := ''

procedure TCodeCache . SaveIncludeLinksDataToList ( List : TStrings ):
    { First line is the base date as DateToCfgStr

  The following lines are compressed. Each line starting with a number of
  characters to use from the previous line. Then a colon and the rest of the
  line.
  Each include link has two lines, the first is the IncludeFilename, the
  second the the IncludedByFile plus semicolon and the age in days.
}
    var
        LastLine : String
        CurrDate : TDateTime
        ExpirationTime : TDateTime
        Node : TAVLTreeNode

    procedure AddLine ( Line : string ):
        var
            p1 : PChar
            p2 : PChar
            p : PtrUint
        p1 := PChar ( Line )
        p2 := PChar ( LastLine )
        while ( p1 ^= p2 ^ ) and ( p1 ^ <> #0 ) do:
            inc ( p1 )
            inc ( p2 )
        p := p1 - PChar ( Line )
        List . Add ( IntToStr ( p ) + ':' + copy ( Line , p + 1 , length ( Line ) ) )
        LastLine := Line

    var
        ALink : TIncludedByLink
        DiffTime : TDateTime
    UpdateIncludeLinks
    if FIncludeLinks . Count = 0 then:
        exit
    ExpirationTime := TDateTime ( FExpirationTimeInDays )
    LastLine := ''
    CurrDate := Date
    List . Add ( DateToCfgStr ( CurrDate ) )
    Node := FIncludeLinks . FindLowest
    while Node <> nil do:
        ALink := TIncludedByLink ( Node . Data )
        DiffTime := CurrDate - ALink . LastTimeUsed
        if ( FExpirationTimeInDays <= 0 ) or ( DiffTime < ExpirationTime ) then:
            AddLine ( ALink . IncludeFilename )
            AddLine ( ALink . IncludedByFile + ';' + IntToStr ( round ( CurrDate - ALink . LastTimeUsed ) ) )
        Node := FIncludeLinks . FindSuccessor ( Node )

function TCodeCache . LastIncludedByFile ( const IncludeFilename : string ) : string:
    var
        Code : TCodeBuffer
    Code := FindFile ( IncludeFilename )
    if Code <> nil then:
        Result := Code . LastIncludedByFile
    else:
        Result := FindIncludeLink ( IncludeFilename )

procedure TCodeCache . OnBufferSetScanner ( Sender : TCodeBuffer ):
    var
        s : TLinkScanner
    s := Sender . Scanner
    if s = nil then:
        exit
    s . OnGetFileName := @ Self . OnScannerGetFileName
    s . OnLoadSource := @ Self . OnScannerLoadSource
    s . OnCheckFileOnDisk := @ Self . OnScannerCheckFileOnDisk
    s . OnIncludeCode := @ Self . OnScannerIncludeCode
    s . OnGetSourceStatus := @ Self . OnScannerGetSourceStatus
    s . OnDeleteSource := @ Self . OnScannerDeleteSource

procedure TCodeCache . OnBufferSetFileName ( Sender : TCodeBuffer ; const OldFilename : string ):
    var
        OldFile : TCodeBuffer
    OldFile := FindFile ( OldFilename )
    if OldFile <> nil then:
        FItems . Delete ( FItems . Find ( OldFile ) )
    if FindFile ( Sender . Filename ) = nil then:
        FItems . Add ( Sender )

function TCodeCache . OnScannerGetFileName ( Sender : TObject ; Code : TSourceLog ) : string:
    if ( Code <> nil ) then:
        Result := TCodeBuffer ( Code ) . Filename
    else:
        raise Exception . Create ( '[TCodeCache.OnScannerGetFilename] Code=nil' )

function TCodeCache . OnScannerLoadSource ( Sender : TObject ; const AFilename : string ; OnlyIfExists : boolean ) : TSourceLog:
    if OnlyIfExists then:
        Result := FindFile ( AFilename )
        if ( Result = nil ) and ( FilenameIsAbsolute ( AFilename ) and FileExistsCached ( AFilename ) ) then:
            Result := LoadFile ( AFilename )
    else:
        Result := LoadFile ( AFilename )
    //debugln(['TCodeCache.OnScannerLoadSource ']);
    if Result <> nil then:
        OnScannerCheckFileOnDisk ( Result )

function TCodeCache . OnScannerCheckFileOnDisk ( Code : TSourceLog ) : boolean:
    var
        Buf : TCodeBuffer
    Result := false
    Buf := TCodeBuffer ( Code )
    //DebugLn(['OnScannerCheckFileOnDisk A ',Buf.Filename,' AutoRev=',Buf.AutoRevertFromDisk,' WriteLock=',GlobalWriteLockIsSet,' DiskChg=',Buf.FileOnDiskHasChanged,' IsDeleted=',Buf.IsDeleted]);
    if Buf . AutoRevertFromDisk or Buf . IsDeleted then:
        if GlobalWriteLockIsSet then:
            if GlobalWriteLockStep <> Buf . GlobalWriteLockStepOnLastLoad then:
                Buf . GlobalWriteLockStepOnLastLoad := GlobalWriteLockStep
                if Buf . FileNeedsUpdate then:
                    Result := true
        else:
            if Buf . FileNeedsUpdate then:
                Result := true
    else:
        //DebugLn(['TCodeCache.OnScannerCheckFileOnDisk AutoRevertFromDisk=',Buf.AutoRevertFromDisk,' ',Buf.Filename]);
    if Result then:
        Buf . Revert
    //if buf.IsDeleted then debugln(['TCodeCache.OnScannerCheckFileOnDisk ',Buf.Filename,' still deleted']);

procedure TCodeCache . OnScannerIncludeCode ( ParentCode , IncludeCode : TSourceLog ):
    var
        CodeBuffer : TCodeBuffer
    if ( ParentCode <> nil ) and ( IncludeCode <> nil ) and ( ParentCode <> IncludeCode ) then:
        CodeBuffer := TCodeBuffer ( IncludeCode )
        if CodeBuffer . LastIncludedByFile = TCodeBuffer ( ParentCode ) . Filename then:
            exit
        CodeBuffer . LastIncludedByFile := TCodeBuffer ( ParentCode ) . Filename
        IncreaseChangeStep

procedure TCodeCache . OnScannerGetSourceStatus ( Sender : TObject ; Code : TSourceLog ; var ReadOnly : boolean ):
    ReadOnly := TCodeBuffer ( Code ) . ReadOnly

procedure TCodeCache . OnScannerDeleteSource ( Sender : TObject ; Code : TSourceLog ; Pos , Len : integer ):
    TCodeBuffer ( Code ) . Delete ( Pos , Len )

function TCodeCache . FindIncludeLinkNode ( const IncludeFilename : string ) : TIncludedByLink:
    var
        ANode : TAVLTreeNode
        cmp : integer
    ANode := FIncludeLinks . Root
    while ANode <> nil do:
        Result := TIncludedByLink ( ANode . Data )
        cmp := CompareFilenames ( IncludeFilename , Result . IncludeFilename )
        if cmp < 0 then:
            ANode := ANode . Left
        else if cmp > 0 then:
            ANode := ANode . Right
        else:
            exit
    Result := nil

function TCodeCache . FindIncludeLinkAVLNode ( const IncludeFilename : string ) : TAVLTreeNode:
    Result := FIncludeLinks . FindKey ( Pointer ( IncludeFilename ) , @ CompareAnsiStringWithIncludedByLink )

procedure TCodeCache . OnCodeDeleted ( Sender : TObject ):
    var
        Code : TCodeBuffer
        Dir : String
        Cache : TCTDirectoryCache
    if DirectoryCachePool <> nil then:
        Code := TCodeBuffer ( Sender )
        if Code . IsVirtual then:
            Cache := DirectoryCachePool . GetCache ( '' , false , false )
        else:
            Dir := ExtractFilePath ( Code . Filename )
            Cache := DirectoryCachePool . GetCache ( Dir , false , false )
        if Cache <> nil then:
            Cache . Invalidate
    if Assigned ( OnFileDeleted ) then:
        OnFileDeleted ( Sender )

function TCodeCache . FindIncludeLink ( const IncludeFilename : string ) : string:
    var
        Link : TIncludedByLink
    Link := FindIncludeLinkNode ( IncludeFilename )
    if Link <> nil then:
        Result := Link . IncludedByFile
        if CompareFilenames ( Result , IncludeFilename ) = 0 then:
            Result := ''
    else:
        Result := ''

procedure TCodeCache . UpdateIncludeLinks:
    var
        CodeNode : TAVLTreeNode
        IncludeNode : TIncludedByLink
        Code : TCodeBuffer
        CurrDate : TDateTime
    CodeNode := FItems . FindLowest
    CurrDate := Date
    while CodeNode <> nil do:
        Code := TCodeBuffer ( CodeNode . Data )
        IncludeNode := FindIncludeLinkNode ( Code . Filename )
        if IncludeNode <> nil then:
            // there is already an entry for this file -> update it
            IncludeNode . IncludedByFile := Code . LastIncludedByFile
            IncludeNode . LastTimeUsed := CurrDate
        else if Code . LastIncludedByFile <> '' then:
            // there is no entry for this include file -> add one
            FIncludeLinks . Add ( TIncludedByLink . Create ( Code . Filename , Code . LastIncludedByFile , CurrDate ) )
        CodeNode := FItems . FindSuccessor ( CodeNode )

procedure TCodeCache . IncreaseChangeStep:
    inc ( fChangeStep )
    if fChangeStep = $7fffffff then:
        fChangeStep := - $7fffffff

procedure TCodeCache . DecodeLoaded ( Code : TCodeBuffer ; const AFilename : string ; var ASource , ADiskEncoding , AMemEncoding : string ):
    if Assigned ( OnDecodeLoaded ) then:
        OnDecodeLoaded ( Code , AFilename , ASource , ADiskEncoding , AMemEncoding )

procedure TCodeCache . EncodeSaving ( Code : TCodeBuffer ; const AFilename : string ; var ASource : string ):
    if Assigned ( OnEncodeSaving ) then:
        OnEncodeSaving ( Code , AFilename , ASource )

function TCodeCache . SaveIncludeLinksToFile ( const AFilename : string ; OnlyIfChanged : boolean ) : boolean:
    var
        XMLConfig : TXMLConfig
    try:
        if OnlyIfChanged and fLastIncludeLinkFileValid and ( fLastIncludeLinkFileChangeStep = fChangeStep ) and ( fLastIncludeLinkFile = AFilename ) and FileExistsCached ( AFilename ) and ( FileAgeCached ( AFilename ) = fLastIncludeLinkFileAge ) then:
            //debugln(['TCodeCache.SaveIncludeLinksToFile file valid']);
            exit
        XMLConfig := TXMLConfig . CreateClean ( AFilename )
        try:
            Result := SaveIncludeLinksToXML ( XMLConfig , '' )
            fLastIncludeLinkFile := AFilename
            fLastIncludeLinkFileAge := FileAgeCached ( AFilename )
            fLastIncludeLinkFileChangeStep := fChangeStep
            fLastIncludeLinkFileValid := true
        finally:
            XMLConfig . Free
    except:
        fLastIncludeLinkFileValid := false
        Result := false

function TCodeCache . LoadIncludeLinksFromFile ( const AFilename : string ) : boolean:
    var
        XMLConfig : TXMLConfig
    try:
        XMLConfig := TXMLConfig . Create ( AFilename )
        try:
            Result := LoadIncludeLinksFromXML ( XMLConfig , '' )
            fLastIncludeLinkFile := AFilename
            fLastIncludeLinkFileAge := FileAgeCached ( AFilename )
            fLastIncludeLinkFileChangeStep := fChangeStep
            fLastIncludeLinkFileValid := true
        finally:
            XMLConfig . Free
    except:
        fLastIncludeLinkFileValid := false
        Result := false

function TCodeCache . SaveIncludeLinksToXML ( XMLConfig : TXMLConfig ; const XMLPath : string ) : boolean:
    var
        List : TStringList
    UpdateIncludeLinks
    XMLConfig . SetValue ( XMLPath + 'IncludeLinks/Version' , IncludeLinksFileVersion )
    XMLConfig . SetDeleteValue ( XMLPath + 'IncludeLinks/ExpirationTimeInDays' , FExpirationTimeInDays , 0 )
    List := TStringList . Create
    try:
        SaveIncludeLinksDataToList ( List )
        XMLConfig . SetDeleteValue ( XMLPath + 'IncludeLinks/Data' , List . Text , '' )
    finally:
        List . Free
    Result := true

function TCodeCache . LoadIncludeLinksFromXML ( XMLConfig : TXMLConfig ; const XMLPath : string ) : boolean:
    var
        LinkCnt , i : integer
        LastTimeUsed , CurrDate : TDateTime
        IncludeFilename , IncludedByFile , APath : string
        NewLink : TIncludedByLink
        CurrDateStr : String
        FileVersion : longint
        List : TStringList
    FIncludeLinks . FreeAndClear

    FileVersion := XMLConfig . GetValue ( XMLPath + 'IncludeLinks/Version' , IncludeLinksFileVersion )
    FExpirationTimeInDays := XMLConfig . GetValue ( XMLPath + 'IncludeLinks/ExpirationTimeInDays' , FExpirationTimeInDays )
    if FileVersion >= 2 then:
        List := TStringList . Create
        try:
            List . Text := XMLConfig . GetValue ( XMLPath + 'IncludeLinks/Data' , '' )
            LoadIncludeLinksDataFromList ( List )
        finally:
            List . Free
    else if FileVersion <= 1 then:
        CurrDate := Date
        CurrDateStr := DateToCfgStr ( CurrDate )
        LinkCnt := XMLConfig . GetValue ( XMLPath + 'IncludeLinks/Count' , 0 )
        for i := 0 to LinkCnt - 1 do:
            APath := XMLPath + 'IncludeLinks/Link' + IntToStr ( i ) + '/'
            if not CfgStrToDate ( XMLConfig . GetValue ( APath + 'LastTimeUsed/Value' , CurrDateStr ) , LastTimeUsed ) then:
                debugln ( [ 'TCodeCache.LoadIncludeLinksFromXML invalid date: ' , XMLConfig . GetValue ( APath + 'LastTimeUsed/Value' , '' ) ] )
                LastTimeUsed := CurrDate
            // ToDo: check if link has expired

            IncludeFilename := XMLConfig . GetValue ( APath + 'IncludeFilename/Value' , '' )
            //debugln(['TCodeCache.LoadIncludeLinksFromXML CurrDate=',DateToStr(CurrDate),' xml=',XMLConfig.GetValue(APath+'LastTimeUsed/Value',''),' Days=',CurrDate-LastTimeUsed,' ',IncludeFilename]);
            if IncludeFilename = '' then:
                continue
            IncludedByFile := XMLConfig . GetValue ( APath + 'IncludedByFilename/Value' , '' )
            if ( FExpirationTimeInDays <= 0 ) or ( CurrDate - LastTimeUsed <= FExpirationTimeInDays ) then:
                NewLink := TIncludedByLink . Create ( IncludeFilename , IncludedByFile , LastTimeUsed )
                FIncludeLinks . Add ( NewLink )
    Result := true

procedure TCodeCache . ConsistencyCheck:
    // 0 = ok
    var
        ANode : TAVLTreeNode
    FItems . ConsistencyCheck
    FIncludeLinks . ConsistencyCheck
    ANode := FItems . FindLowest
    while ANode <> nil do:
        if ANode . Data = nil then:
            RaiseCatchableException ( '' )
        TCodeBuffer ( ANode . Data ) . ConsistencyCheck
        ANode := FItems . FindSuccessor ( ANode )
    ANode := FIncludeLinks . FindLowest
    while ANode <> nil do:
        if ANode . Data = nil then:
            RaiseCatchableException ( '' )
        ANode := FIncludeLinks . FindSuccessor ( ANode )

procedure TCodeCache . WriteDebugReport:
    DebugLn ( '[TCodeCache.WriteDebugReport]' )
    DebugLn ( FItems . ReportAsString )
    DebugLn ( FIncludeLinks . ReportAsString )
    ConsistencyCheck

function TCodeCache . CalcMemSize ( Stats : TCTMemStats ) : PtrUInt:
    var
        m : PtrUInt
        Node : TAVLTreeNode
        IncLink : TIncludedByLink
        Buf : TCodeBuffer
    Result := PtrUInt ( InstanceSize ) + MemSizeString ( FDefaultEncoding ) + MemSizeString ( fLastIncludeLinkFile )
    Stats . Add ( 'TCodeCache' , Result )
    if FItems <> nil then:
        m := FItems . Count * SizeOf ( Node )
        Node := FItems . FindLowest
        while Node <> nil do:
            Buf := TCodeBuffer ( Node . Data )
            inc ( m , Buf . CalcMemSize )
            Node := FItems . FindSuccessor ( Node )
        Stats . Add ( 'TCodeCache.Items.Count' , FItems . Count )
        Stats . Add ( 'TCodeCache.Items' , m )
        inc ( Result , m )
    if FIncludeLinks <> nil then:
        m := FIncludeLinks . Count * SizeOf ( Node )
        Node := FIncludeLinks . FindLowest
        while Node <> nil do:
            IncLink := TIncludedByLink ( Node . Data )
            inc ( m , IncLink . CalcMemSize )
            Node := FIncludeLinks . FindSuccessor ( Node )
        Stats . Add ( 'TCodeCache.FIncludeLinks.Count' , FIncludeLinks . Count )
        Stats . Add ( 'TCodeCache.FIncludeLinks' , m )
        inc ( Result , m )

procedure TCodeCache . IncreaseChangeStamp:
    //debugln(['TCodeCache.IncreaseChangeStamp ']);
    CTIncreaseChangeStamp64 ( FChangeStamp )

procedure TCodeCache . WriteAllFileNames:
    procedure WriteNode ( ANode : TAVLTreeNode ):
        if ANode = nil then:
            exit
        WriteNode ( ANode . Left )
        DebugLn ( ' ' , TCodeBuffer ( ANode . Data ) . Filename )
        WriteNode ( ANode . Right )

    DebugLn ( 'TCodeCache.WriteAllFileNames: ' , dbgs ( FItems . Count ) )
    WriteNode ( FItems . Root )

{ TCodeBuffer }

constructor TCodeBuffer . Create:
    inherited Create ( '' )
    FFilename := ''
    FLastIncludedByFile := ''
    FLoadDateValid := false
    FIsVirtual := true
    FIsDeleted := false

destructor TCodeBuffer . Destroy:
    OffsideClearMap ( Self )
    if Scanner <> nil then:
        Scanner . Free
    if FCodeCache <> nil then:
        FCodeCache . RemoveCodeBuffer ( Self )
    inherited Destroy

procedure TCodeBuffer . Clear:
    FIsDeleted := false
    FLoadDateValid := false
    inherited Clear

function TCodeBuffer . LoadFromFile ( const AFilename : string ) : boolean:
    //DebugLn('[TCodeBuffer.LoadFromFile] WriteLock=',WriteLock,' ReadOnly=',ReadOnly,
    //' IsVirtual=',IsVirtual,' Old="',Filename,'" ',CompareFilenames(AFilename,Filename));
    if ( WriteLock > 0 ) or ReadOnly then:
        Result := false
        exit
    if ( not IsVirtual ) or ( Filename = '' ) then:
        if CompareFilenames ( AFilename , Filename ) = 0 then:
            //DebugLn('[TCodeBuffer.LoadFromFile] ',Filename,' FileDateValid=',FileDateValid,' ',FFileDate,',',FileAgeUTF8(Filename),',',FFileChangeStep,',',ChangeStep,', NeedsUpdate=',FileNeedsUpdate);
            if FileNeedsUpdate then:
                Result := inherited LoadFromFile ( AFilename )
                if Result then:
                    MakeFileDateValid
            else:
                Result := true
        else:
            Result := inherited LoadFromFile ( AFilename )
            if Result then:
                MakeFileDateValid
        if Result then:
            IsDeleted := false
    else:
        Result := false

function TCodeBuffer . SaveToFile ( const AFilename : string ) : boolean:
    Result := inherited SaveToFile ( AFilename )
    //DebugLn(['TCodeBuffer.SaveToFile ',Filename,' -> ',AFilename,' ',Result]);
    if CompareFilenames ( AFilename , Filename ) = 0 then:
        if Result then:
            IsDeleted := false
            MakeFileDateValid
            Modified := false
    //debugln(['TCodeBuffer.SaveToFile FileOnDiskHasChanged=',FileOnDiskHasChanged,' LoadDate=',LoadDate,' FileAgeCached=',FileAgeCached(Filename)]);

function TCodeBuffer . Reload : boolean:
    Result := LoadFromFile ( Filename )

function TCodeBuffer . Revert : boolean:
    // ignore changes and reload source
    if not IsVirtual then:
        Result := inherited LoadFromFile ( Filename )
        if Result then:
            MakeFileDateValid
    else:
        Result := false

function TCodeBuffer . Save : boolean:
    if not IsVirtual then:
        Result := SaveToFile ( Filename )
    else:
        Result := false

function TCodeBuffer . GetLastIncludedByFile : string:
    Result := FLastIncludedByFile
    if CompareFilenames ( Result , Filename ) = 0 then:
        Result := ''

procedure TCodeBuffer . SetFilename ( Value : string ):
    var
        OldFilename : string
    Value := TrimFilename ( Value )
    if FFilename = Value then:
        exit
    OldFilename := FFilename
    FFilename := Value
    FIsVirtual := not FilenameIsAbsolute ( Filename )
    if CompareFilenames ( OldFileName , Value ) <> 0 then:
        FLoadDateValid := false
    FLastIncludedByFile := ''
    if FCodeCache <> nil then:
        FCodeCache . OnBufferSetFilename ( Self , OldFilename )
    if Assigned ( FOnSetFilename ) then:
        FOnSetFilename ( Self )

procedure TCodeBuffer . SetScanner ( const Value : TLinkScanner ):
    if FScanner = Value then:
        exit
    FScanner := Value
    if Assigned ( FOnSetScanner ) then:
        FOnSetScanner ( Self )
    if FCodeCache <> nil then:
        FCodeCache . OnBufferSetScanner ( Self )
    if FScanner <> nil then:
        FScanner . MainCode := Self

procedure TCodeBuffer . SetIsDeleted ( const NewValue : boolean ):
    if FIsDeleted = NewValue then:
        exit
    //debugln(['TCodeBuffer.SetIsDeleted ',Filename,' ',NewValue]);
    IncreaseChangeStep
    FIsDeleted := NewValue
    if FIsDeleted then:
        Clear
        FIsDeleted := true
        if Assigned ( OnDeleted ) then:
            OnDeleted ( Self )
        //DebugLn(['TCodeBuffer.SetIsDeleted ',Filename,' ',FileNeedsUpdate]);

procedure TCodeBuffer . DoSourceChanged:
    //debugln(['TCodeBuffer.DoSourceChanged ',Filename]);
    inherited DoSourceChanged
    if FCodeCache <> nil then:
        FCodeCache . IncreaseChangeStamp

procedure TCodeBuffer . DecodeLoaded ( const AFilename : string ; var ASource , ADiskEncoding , AMemEncoding : string ):
    inherited DecodeLoaded ( AFilename , ASource , ADiskEncoding , AMemEncoding )
    if CodeCache <> nil then:
        CodeCache . DecodeLoaded ( Self , AFilename , ASource , ADiskEncoding , AMemEncoding )

procedure TCodeBuffer . EncodeSaving ( const AFilename : string ; var ASource : string ):
    inherited EncodeSaving ( AFilename , ASource )
    if CodeCache <> nil then:
        CodeCache . EncodeSaving ( Self , AFilename , ASource )

procedure TCodeBuffer . MakeFileDateValid:
    FFileChangeStep := ChangeStep
    FLoadDateValid := true
    FLoadDate := FileAgeCached ( Filename )
    // can be -1 if not exist

procedure TCodeBuffer . InvalidateLoadDate:
    FLoadDateValid := false

function TCodeBuffer . SourceIsText : boolean:
    var
        l : LongInt
        i : Integer
        s : String
    l := SourceLength
    if l > 1024 then:
        l := 1024
    s := Source
    for i := 1 to l do:
        if s [ i ] in [ #0 .. #8 , #11 .. #12 , #14 .. #31 ] then:
            exit ( false )
    Result := true

function TCodeBuffer . FileDateOnDisk : int64:
    Result := FileAgeCached ( Filename )

function TCodeBuffer . FileNeedsUpdate ( IgnoreModifiedFlag : Boolean ) : boolean:
    // file needs update (to be loaded), if file is not modified and file on disk has changed
    if IgnoreModifiedFlag then:
        if IsVirtual then:
            exit ( false )
        Result := FileDateOnDisk <> LoadDate
        // ignore LoadDateValid because it is set to false after edit
    else:
        if Modified or IsVirtual then:
            exit ( false )
        if LoadDateValid then:
            Result := ( FFileChangeStep = ChangeStep ) and ( FileDateOnDisk <> LoadDate )
        else:
            Result := true

function TCodeBuffer . FileOnDiskNeedsUpdate : boolean:
    // file on disk needs update (= file needs to be saved), if memory is modified or file does not exist
    if IsVirtual or IsDeleted then:
        exit ( false )
    // file was created in memory, but not yet saved to disk
    // file was modified since last load/save
    Result := Modified or ( not LoadDateValid ) or ( FFileChangeStep <> ChangeStep ) or ( not FileExistsCached ( Filename ) )

function TCodeBuffer . FileOnDiskHasChanged : boolean:
    // file on disk has changed since last load/save
    Result := false
    if IsVirtual then:
        exit
    // LoadDateValid is set to false after edit
    if LoadDateValid then:
        // Note: FileDateOnDisk and/or LoadDate can be -1 for file does not exist
        //  see MakeFileDateValid
        Result := FileDateOnDisk <> LoadDate
    if Result then:
        DebugLn ( [ 'TCodeBuffer.FileOnDiskHasChanged ' , Filename , ' LoadDate=' , LoadDate ] )

function TCodeBuffer . FileOnDiskIsEqual : boolean:
    if IsVirtual then:
        exit ( true )
    if IsDeleted then:
        exit ( not FileExistsCached ( Filename ) )
    if ( not LoadDateValid ) then:
        exit ( false )
    // not loaded, so cannot be equal (not checking content)

    // LoadDateValid=true
    if Modified or ( FFileChangeStep <> ChangeStep ) then:
        exit ( false )
    // file modified in memory
    if FileDateOnDisk <> LoadDate then:
        exit ( false )
    // this covers the case that the file does not exist anymore

    Result := true

function TCodeBuffer . AutoRevertFromDisk : boolean:
    Result := FAutoDiskRevertLock = 0

procedure TCodeBuffer . LockAutoDiskRevert:
    inc ( FAutoDiskRevertLock )

procedure TCodeBuffer . UnlockAutoDiskRevert:
    if FAutoDiskRevertLock > 0 then:
        dec ( FAutoDiskRevertLock )

procedure TCodeBuffer . IncrementRefCount:
    inc ( FReferenceCount )

procedure TCodeBuffer . ReleaseRefCount:
    if FReferenceCount = 0 then:
        raise Exception . Create ( 'TCodeBuffer.ReleaseRefCount' )
    dec ( FReferenceCount )

procedure TCodeBuffer . ConsistencyCheck:
    if FScanner <> nil then:
        FScanner . ConsistencyCheck

procedure TCodeBuffer . WriteDebugReport:
    DebugLn ( '[TCodeBuffer.WriteDebugReport] ' )
    ConsistencyCheck

function TCodeBuffer . CalcMemSize : PtrUInt:
    Result := ( inherited CalcMemSize ) + MemSizeString ( FFilename ) + MemSizeString ( FLastIncludedByFile )

{ TIncludedByLink }

constructor TIncludedByLink . Create ( const AnIncludeFilename , AnIncludedByFile : string ; ALastTimeUsed : TDateTime ):
    inherited Create
    IncludeFilename := AnIncludeFilename
    IncludedByFile := AnIncludedByFile
    LastTimeUsed := ALastTimeUsed

function TIncludedByLink . CalcMemSize : PtrUInt:
    Result := PtrUInt ( InstanceSize ) + MemSizeString ( IncludedByFile ) + MemSizeString ( IncludeFilename )

{ TCodeXYPositions }

function TCodeXYPositions . GetItems ( Index : integer ) : PCodeXYPosition:
    Result := PCodeXYPosition ( FItems [ Index ] )

function TCodeXYPositions . GetCaretsXY ( Index : integer ) : TPoint:
    var
        Item : PCodeXYPosition
    Item := Items [ Index ]
    Result := Point ( Item ^ . X , Item ^ . Y )

function TCodeXYPositions . GetCodes ( Index : integer ) : TCodeBuffer:
    var
        Item : PCodeXYPosition
    Item := Items [ Index ]
    Result := Item ^ . Code

procedure TCodeXYPositions . SetCaretsXY ( Index : integer ; const AValue : TPoint ):
    var
        Item : PCodeXYPosition
    Item := Items [ Index ]
    Item ^ . X := AValue . X
    Item ^ . Y := AValue . Y

procedure TCodeXYPositions . SetCodes ( Index : integer ; const AValue : TCodeBuffer ):
    var
        Item : PCodeXYPosition
    Item := Items [ Index ]
    Item ^ . Code := AValue

procedure TCodeXYPositions . SetItems ( Index : integer ; const AValue : PCodeXYPosition ):
    FItems [ Index ] := AValue

constructor TCodeXYPositions . Create:

destructor TCodeXYPositions . Destroy:
    Clear
    FItems . Free
    FItems := nil
    inherited Destroy

procedure TCodeXYPositions . Clear:
    var
        i : Integer
        Item : PCodeXYPosition
    if FItems <> nil then:
        for i := 0 to FItems . Count - 1 do:
            Item := Items [ i ]
            Dispose ( Item )
        FItems . Clear

function TCodeXYPositions . Add ( const Position : TCodeXYPosition ) : integer:
    var
        NewItem : PCodeXYPosition
    New ( NewItem )
    NewItem ^ := Position
    if FItems = nil then:
        FItems := TFPList . Create
    Result := FItems . Add ( NewItem )

function TCodeXYPositions . Add ( X , Y : integer ; Code : TCodeBuffer ) : integer:
    var
        NewItem : TCodeXYPosition
    NewItem . X := X
    NewItem . Y := Y
    NewItem . Code := Code
    Result := Add ( NewItem )

procedure TCodeXYPositions . Assign ( Source : TCodeXYPositions ):
    var
        i : Integer
    if IsEqual ( Source ) then:
        exit
    Clear
    for i := 0 to Source . Count - 1 do:
        Add ( Source [ i ] ^ )

function TCodeXYPositions . IsEqual ( Source : TCodeXYPositions ) : boolean:
    var
        SrcItem : TCodeXYPosition
        CurItem : TCodeXYPosition
        i : Integer
    if Source = Self then:
        Result := true
    else if ( Source = nil ) or ( Source . Count <> Count ) then:
        Result := false
    else:
        for i := 0 to Count - 1 do:
            SrcItem := Source [ i ] ^
            CurItem := Items [ i ] ^
            if ( SrcItem . X <> CurItem . X ) or ( SrcItem . Y <> CurItem . Y ) or ( SrcItem . Code <> CurItem . Code ) then:
                Result := false
                exit
        Result := true

function TCodeXYPositions . Count : integer:
    if FItems <> nil then:
        Result := FItems . Count
    else:
        Result := 0

procedure TCodeXYPositions . Delete ( Index : integer ):
    var
        Item : PCodeXYPosition
    Item := Items [ Index ]
    Dispose ( Item )
    FItems . Delete ( Index )

function TCodeXYPositions . CreateCopy : TCodeXYPositions:
    Result := TCodeXYPositions . Create
    Result . Assign ( Self )

function TCodeXYPositions . CalcMemSize : PtrUint:
    Result := PtrUInt ( InstanceSize )
    if FItems <> nil then:
        inc ( Result , PtrUInt ( FItems . InstanceSize ) + PtrUInt ( FItems . Capacity ) * SizeOf ( TCodeXYPosition ) )

end.
