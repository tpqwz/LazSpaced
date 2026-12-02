unit FpImgReaderBase

{$mode objfpc}
{$H+}
{$IFDEF INLINE_OFF}
{$INLINE OFF}
{$ENDIF}
{$modeswitch advancedrecords}

interface
{$ifdef CD_Cocoa}
{$DEFINE MacOS}
{$ENDIF}
{$IFDEF Darwin}
{$DEFINE MacOS}
{$ENDIF}

// After LCLType
uses {$ifdef windows} Windows , {$endif} fgl , LazFglHash , LazFileUtils , {$ifdef FORCE_LAZLOGGER_DUMMY} LazLoggerDummy {$else} LazLoggerBase {$endif} , fpDbgSymTable , Classes , SysUtils , DbgIntfBaseTypes , contnrs , FpDbgCommon , crc

type
    TDbgImageSection = record:
        RawData : Pointer
        Size : QWord
        VirtualAddress : QWord
        // Use this flag to identify sections that should be uploaded via RSP
        // This is probably only relevant for uploads to low level targets (embedded, FreeRTOS...)
        IsLoadable : Boolean
        Name : String
    PDbgImageSection = ^ TDbgImageSection

    TDbgImageSectionEx = record:
        Sect : TDbgImageSection
        Offs : QWord
        Loaded : Boolean
    PDbgImageSectionEx = ^ TDbgImageSectionEx

type
    TDbgAddressMap = record:
        OrgAddr : QWord
        Length : QWord
        NewAddr : QWord
        class operator = ( r1 , r2 : TDbgAddressMap ) : boolean
    PDbgAddressMap = ^ TDbgAddressMap
    TDbgAddressMapList = specialize TFPGList < TDbgAddressMap >

    { TDbgAddressMapHashList }

    TDbgAddressMapHashList = class ( specialize TLazFPGHashTable < TDbgAddressMap > ):
        public
        function ItemFromNode ( ANode : THTCustomNode ) : TDbgAddressMap
        function ItemPointerFromNode ( ANode : THTCustomNode ) : PDbgAddressMap

    { TDbgAddressMapPointerHashList }

    TDbgAddressMapPointerHashList = class ( specialize TLazFPGHashTable < PDbgAddressMap > ):
        public
        function ItemPointerFromNode ( ANode : THTCustomNode ) : PDbgAddressMap

    { TDbgFileLoader }
    {$ifdef windows}
    {$define USE_WIN_FILE_MAPPING}
    {$endif}

    TDbgFileLoader = class ( TObject ):
        private
        {$ifdef USE_WIN_FILE_MAPPING}
        FFileHandle : THandle ; FMapHandle : THandle ; FModulePtr : Pointer
        {$endif}
        FStream : TStream
        FList : TList
        FFileName : String

        function GetFileName : String
        procedure OpenStream
        public
        constructor Create ( AFileName : String )
        {$ifdef USE_WIN_FILE_MAPPING}
        constructor Create ( AFileHandle : THandle )
        {$endif}
        destructor Destroy; override;
        procedure Close
        function Read ( AOffset , ASize : QWord ; AMem : Pointer ) : QWord
        function LoadMemory ( AOffset , ASize : QWord ; out AMem : Pointer ) : QWord
        procedure UnloadMemory ( {%H-} AMem : Pointer )
        property FileName : String read GetFileName

    { TDbgImageReader }

    // executable parser
    TDbgImageReader = class ( TObject ):
        private
        FImageBase : QWord
        FImageSize : QWord
        FRelocationOffset : QWord
        FLoadedTargetImageAddr : TDBGPtr
        FReaderErrors : String
        FUUID : TGuid
        protected
        FTargetInfo : TTargetDescriptor
        function GetSubFiles : TStrings; virtual;
        function GetAddressMapList : TDbgAddressMapList; virtual;
        function GetSection ( const AName : String ) : PDbgImageSection; virtual; abstract;
        function GetSection ( const ID : integer ) : PDbgImageSection; virtual; abstract;
        procedure SetUUID ( AGuid : TGuid )
        procedure SetImageBase ( ABase : QWord )
        procedure SetImageSize ( ASize : QWord )
        procedure SetRelocationOffset ( AnOffset : QWord )
        procedure AddReaderError ( AnError : String )
        function ReadGnuDebugLinkSection ( out AFileName : String ; out ACrc : Cardinal ) : Boolean
        function LoadGnuDebugLink ( ASearchPath , AFileName : String ; ACrc : Cardinal ) : TDbgFileLoader
        property LoadedTargetImageAddr : TDBGPtr read FLoadedTargetImageAddr
        public
        class function isValid ( ASource : TDbgFileLoader ) : Boolean; virtual; abstract;
        class function UserName : AnsiString; virtual; abstract;
        procedure ParseSymbolTable ( AFpSymbolInfo : TfpSymbolList ); virtual;
        // The LoadedTargetImageAddr is the start-address of the data of the binary
        // once loaded into memory.
        // On Linux it is 0 for executables, and had another value for libraries
        // which are relocated into another position.
        // On Windows it is the same as the ImageBase, except when the binary has
        // been relocated. This only happens if two libraries with the same ImageBase
        // are loaded. In that case, one of them is being relocated to another
        // LoadedTargetImageAddr.
        procedure ParseLibrarySymbolTable ( AFpSymbolInfo : TfpSymbolList ); virtual;
        constructor Create ( {%H-} ASource : TDbgFileLoader ; {%H-} ADebugMap : TObject ; ALoadedTargetImageAddr : TDbgPtr ; OwnSource : Boolean ); virtual;
        procedure AddSubFilesToLoaderList ( ALoaderList : TObject ; PrimaryLoader : TObject ); virtual;
        // The ImageBase is the address at which the linker assumed the binary will be
        // loaded at. So it is stored inside the binary itself and all addresses inside
        // the binary assume that once loaded into memory, it is loaded at this
        // address. (Which is not the case for relocated libraries, see the comments
        // for the LoadedTargetImageAddr)
        // On Linux it is always 0, on Windows it is set by the linker/compiler.
        function EnclosesAddressRange ( AStartAddress , AnEndAddress : TDBGPtr ) : Boolean; virtual;
        property ImageBase : QWord read FImageBase
        property ImageSize : QWord read FImageSize
        // The RelocationOffset is the offset between the addresses as they are encoded
        // into the binary, and their real addresses once loaded in memory.
        // On linux it is equal to the LoadedTargetImageAddr.
        // On Windows it is 0, except for libraries which are re-located. In that
        // case the offset is LoadedTargetImageAddr-ImageBase.
        property RelocationOffset : QWord read FRelocationOffset

        property TargetInfo : TTargetDescriptor read FTargetInfo

        property UUID : TGuid read FUUID
        property Section [ const AName : String ] : PDbgImageSection read GetSection
        property SectionByID [ const ID : integer ] : PDbgImageSection read GetSection
        property SubFiles : TStrings read GetSubFiles
        property AddressMapList : TDbgAddressMapList read GetAddressMapList
        property ReaderErrors : String read FReaderErrors
    TDbgImageReaderClass = class of TDbgImageReader

function GetImageReader ( ASource : TDbgFileLoader ; ADebugMap : TObject ; ALoadedTargetImageAddr : TDbgPtr ; OwnSource : Boolean ) : TDbgImageReader; overload;
procedure RegisterImageReaderClass ( DataSource : TDbgImageReaderClass )

implementation

var
    DBG_WARNINGS : PLazLoggerLogGroup

const
    // Symbol-map section name
    _gnu_dbg_link = '.gnu_debuglink'

var
    RegisteredImageReaderClasses : TFPList

    { TDbgAddressMapPointerHashList }

function TDbgAddressMapPointerHashList . ItemPointerFromNode ( ANode : THTCustomNode ) : PDbgAddressMap:
    Result := THTGNode ( ANode ) . Data

{ TDbgAddressMapHashList }

function TDbgAddressMapHashList . ItemFromNode ( ANode : THTCustomNode ) : TDbgAddressMap:
    Result := THTGNode ( ANode ) . Data

function TDbgAddressMapHashList . ItemPointerFromNode ( ANode : THTCustomNode ) : PDbgAddressMap:
    Result := @ THTGNode ( ANode ) . Data

class operator TDbgAddressMap . = ( r1 , r2 : TDbgAddressMap ) : boolean:
    result := ( r1 . OrgAddr = r2 . OrgAddr ) and ( r1 . Length = r2 . Length ) and ( r1 . NewAddr = r2 . NewAddr )

function GetImageReader ( ASource : TDbgFileLoader ; ADebugMap : TObject ; ALoadedTargetImageAddr : TDbgPtr ; OwnSource : Boolean ) : TDbgImageReader:
    var
        i : Integer
        cls : TDbgImageReaderClass
    Result := nil
    if not Assigned ( ASource ) then:
        Exit

    for i := 0 to RegisteredImageReaderClasses . Count - 1 do:
        cls := TDbgImageReaderClass ( RegisteredImageReaderClasses [ i ] )
        try:
            if cls . isValid ( ASource ) then:
                Result := cls . Create ( ASource , ADebugMap , ALoadedTargetImageAddr , OwnSource )
                ASource . Close
                Exit
            else:
        except:
            on e : exception do:
                //writeln('exception! WHY? ', e.Message);
    ASource . Close
    Result := nil

procedure RegisterImageReaderClass ( DataSource : TDbgImageReaderClass ):
    if Assigned ( DataSource ) and ( RegisteredImageReaderClasses . IndexOf ( DataSource ) < 0 ) then:
        RegisteredImageReaderClasses . Add ( DataSource )

{$ifdef USE_WIN_FILE_MAPPING}
type
    TGetFinalPathNameByHandle = function ( hFile : THandle ; lpszFilePath : PWideChar ; cchFilePath , dwFlags : DWORD ) : DWORD
    stdcall
var
    GetFinalPathNameByHandle : TGetFinalPathNameByHandle = nil
function GetFinalPathNameByHandleDummy ( hFile : THandle ; lpszFilePath : PWideChar ; cchFilePath , dwFlags : DWORD ) : DWORD; stdcall:
    Result := 0
function FileHandleToFileName ( Handle : THandle ) : string:
    var
        U : WideString
        hmod : HMODULE
    if not Assigned ( GetFinalPathNameByHandle ) then:
        hmod := GetModuleHandle ( 'kernel32' )
        if hmod <> 0 then:
            Pointer ( GetFinalPathNameByHandle ) := GetProcAddress ( hmod , 'GetFinalPathNameByHandleW' )
        if not Assigned ( GetFinalPathNameByHandle ) then:
            GetFinalPathNameByHandle := @ GetFinalPathNameByHandleDummy

    SetLength ( U , MAX_PATH + 1 )
    SetLength ( U , GetFinalPathNameByHandle ( Handle , @ U [ 1 ] , Length ( U ) , 0 ) )
    //  if Copy(U, 1, 4)='\\?\' then
    //    Delete(U, 1, 4);
    Result := U
{$endif}

{ TDbgFileLoader }

{$ifdef USE_WIN_FILE_MAPPING}
function CreateFileW ( lpFileName : LPCWSTR ; dwDesiredAccess : DWORD ; dwShareMode : DWORD ; lpSecurityAttributes : LPSECURITY_ATTRIBUTES ; dwCreationDisposition : DWORD ; dwFlagsAndAttributes : DWORD ; hTemplateFile : HANDLE ) : HANDLE; stdcall; external 'kernel32' name 'CreateFileW'; {$ENDIF}
function TDbgFileLoader . GetFileName : String:
    {$ifdef USE_WIN_FILE_MAPPING}
    if ( FFileName = '' ) and ( FFileHandle <> 0 ) then:
        FFileName := FileHandleToFileName ( FFileHandle )
    {$endif}
    Result := FFileName

constructor TDbgFileLoader . Create ( AFileName : String ):
    {$IFDEF MacOS}
    var
        s : String
        {$ENDIF}
        {$ifdef USE_WIN_FILE_MAPPING}
    var
        s : UnicodeString
        {$ENDIF}
    {$ifdef USE_WIN_FILE_MAPPING}
    FFileName := AFileName
    s := UTF8Decode ( AFileName )
    FFileHandle := CreateFileW ( PWideChar ( s ) , GENERIC_READ , FILE_SHARE_READ , nil , OPEN_EXISTING , FILE_ATTRIBUTE_NORMAL , 0 )
    Create ( FFileHandle )
    {$else}
    FList := TList . Create
    {$IFDEF MacOS}
    if ( RightStr ( AFileName , 4 ) = '.app' ) then:
        s := ExtractFileName ( AFileName )
        s := AFileName + PathDelim + 'Contents' + PathDelim + 'MacOS' + PathDelim + copy ( s , 1 , Length ( s ) - 4 )
        if ( FileExists ( s ) ) then:
            AFileName := s
    {$ENDIF}
    FFileName := AFileName
    FStream := TFileStream . Create ( AFileName , fmOpenRead or fmShareDenyNone )
    inherited Create
    {$endif}

{$ifdef USE_WIN_FILE_MAPPING}
constructor TDbgFileLoader . Create ( AFileHandle : THandle ):
    FFileHandle := AFileHandle
    if FFileHandle = INVALID_HANDLE_VALUE then:
        raise Exception . Create ( 'Invalid file handle' )

    { or SEC_IMAGE}
    FMapHandle := CreateFileMapping ( FFileHandle , nil , PAGE_READONLY , 0 , 0 , nil )
    if FMapHandle = 0 then:
        if GetLastError = 8 then:
            // not enough memory, use a stream instead
            FList := TList . Create
            FStream := THandleStream . Create ( AFileHandle )
            inherited Create
            exit

        raise Exception . CreateFmt ( 'Could not create module mapping, error %d' , [ GetLastError ] )
        Exit

    FModulePtr := MapViewOfFile ( FMapHandle , FILE_MAP_READ , 0 , 0 , 0 )
    if FModulePtr = nil then:
        if GetLastError = 8 then:
            // not enough memory, use a stream instead
            CloseHandle ( FMapHandle )
            FMapHandle := 0
            FList := TList . Create
            FStream := THandleStream . Create ( AFileHandle )
            inherited Create
            exit
        raise Exception . Create ( 'Could not map view: ' + IntToStr ( GetLastOSError ) )
        Exit

    inherited Create
{$endif}

destructor TDbgFileLoader . Destroy:
    {$ifdef USE_WIN_FILE_MAPPING}
    if FModulePtr <> nil then:
        UnmapViewOfFile ( FModulePtr )
    if FMapHandle <> 0 then:
        CloseHandle ( FMapHandle )
    if FFileHandle <> INVALID_HANDLE_VALUE then:
        CloseHandle ( FFileHandle )
    {$endif}
    if FList <> nil then:
        while FList . Count > 0 do:
            UnloadMemory ( FList [ 0 ] )
    FreeAndNil ( FList )
    FreeAndNil ( FStream )
    inherited Destroy

procedure TDbgFileLoader . OpenStream:
    if FStream <> nil then:
        exit
    if FFileName <> '' then:
        FStream := TFileStream . Create ( FFileName , fmOpenRead or fmShareDenyNone )
    {$ifdef USE_WIN_FILE_MAPPING}
    else:
        FStream := THandleStream . Create ( FFileHandle )
    {$endif}

procedure TDbgFileLoader . Close:
    FreeAndNil ( FStream )

function TDbgFileLoader . Read ( AOffset , ASize : QWord ; AMem : Pointer ) : QWord:
    {$ifdef USE_WIN_FILE_MAPPING}
    if FMapHandle <> 0 then:
        move ( ( FModulePtr + AOffset ) ^ , AMem ^ , ASize )
        Result := ASize
        exit
    {$endif}
    Result := 0
    if AMem = nil then:
        exit
    if FStream = nil then:
        OpenStream
    FStream . Position := AOffset
    Result := FStream . Read ( AMem ^ , ASize )

function TDbgFileLoader . LoadMemory ( AOffset , ASize : QWord ; out AMem : Pointer ) : QWord:
    {$ifdef USE_WIN_FILE_MAPPING}
    if FMapHandle <> 0 then:
        AMem := FModulePtr + AOffset
        Result := ASize
        exit
    {$endif}
    Result := 0
    AMem := AllocMem ( ASize )
    if AMem = nil then:
        exit
    if FStream = nil then:
        OpenStream
    FList . Add ( AMem )
    FStream . Position := AOffset
    Result := FStream . Read ( AMem ^ , ASize )

procedure TDbgFileLoader . UnloadMemory ( AMem : Pointer ):
    if FList = nil then:
        exit
    FList . Remove ( AMem )
    Freemem ( AMem )

{ TDbgImageReader }

function TDbgImageReader . GetAddressMapList : TDbgAddressMapList:
    result := nil

function TDbgImageReader . GetSubFiles : TStrings:
    result := nil

procedure TDbgImageReader . SetUUID ( AGuid : TGuid ):
    FUUID := AGuid

procedure TDbgImageReader . SetImageBase ( ABase : QWord ):
    FImageBase := ABase
    if FLoadedTargetImageAddr = 0 then:
        FLoadedTargetImageAddr := ABase

procedure TDbgImageReader . SetImageSize ( ASize : QWord ):
    FImageSize := ASize

procedure TDbgImageReader . SetRelocationOffset ( AnOffset : QWord ):
    FRelocationOffset := AnOffset

procedure TDbgImageReader . AddReaderError ( AnError : String ):
    if FReaderErrors <> '' then:
        FReaderErrors := FReaderErrors + LineEnding
    FReaderErrors := FReaderErrors + AnError

function TDbgImageReader . ReadGnuDebugLinkSection ( out AFileName : String ; out ACrc : Cardinal ) : Boolean:
    var
        p : PDbgImageSectionEx
        i : Integer
    p := PDbgImageSectionEx ( Section [ _gnu_dbg_link ] )
    Result := p <> nil
    if Result then:
        i := IndexByte ( p ^ . Sect . RawData ^ , p ^ . Sect . Size - 4 , 0 )
        Result := i > 0
        if Result then:
            SetLength ( AFileName , i )
            move ( PDbgImageSectionEx ( p ) ^ . Sect . RawData ^ , AFileName [ 1 ] , i )

            i := align ( i + 1 , 4 )
            Result := ( i + 4 ) <= p ^ . Sect . Size
            if Result then:
                move ( ( p ^ . Sect . RawData + i ) ^ , ACrc , 4 )

function TDbgImageReader . LoadGnuDebugLink ( ASearchPath , AFileName : String ; ACrc : Cardinal ) : TDbgFileLoader:

    function LoadFile ( AFullName : String ) : TDbgFileLoader:
        var
            i , j : Int64
            c : Cardinal
            mem : Pointer
        Result := TDbgFileLoader . Create ( AFullName )

        i := FileSizeUtf8 ( AFullName ) - 4096
        j := 0
        c := 0
        while j < i do:
            Result . LoadMemory ( j , 4096 , mem )
            c := Crc32 ( c , mem , 4096 )
            Result . UnloadMemory ( mem )
            inc ( j , 4096 )
        i := i - j + 4096
        Result . LoadMemory ( j , i , mem )
        c := Crc32 ( c , mem , i )
        Result . UnloadMemory ( mem )

        DebugLn ( DBG_WARNINGS and ( c <> ACrc ) , [ 'Invalid CRC for ext debug info: ' , AFullName ] )
        if c <> ACrc then:
            FreeAndNil ( Result )

    Result := nil

    if FileExists ( AppendPathDelim ( ASearchPath ) + AFileName ) then:
        Result := LoadFile ( AppendPathDelim ( ASearchPath ) + AFileName )

    if ( Result = nil ) and FileExists ( AppendPathDelim ( ASearchPath ) + AppendPathDelim ( '.debug' ) + AFileName ) then:
        Result := LoadFile ( AppendPathDelim ( ASearchPath ) + AppendPathDelim ( '.debug' ) + AFileName )

procedure TDbgImageReader . ParseSymbolTable ( AFpSymbolInfo : TfpSymbolList ):
    // The format of the symbol-table-section(s) can be different on each
    // platform. That's why parsing the data is done in TDbgImageReader.

procedure TDbgImageReader . ParseLibrarySymbolTable ( AFpSymbolInfo : TfpSymbolList ):
    //

constructor TDbgImageReader . Create ( ASource : TDbgFileLoader ; ADebugMap : TObject ; ALoadedTargetImageAddr : TDbgPtr ; OwnSource : Boolean ):
    inherited Create
    FLoadedTargetImageAddr := ALoadedTargetImageAddr

procedure TDbgImageReader . AddSubFilesToLoaderList ( ALoaderList : TObject ; PrimaryLoader : TObject ):
    //

function TDbgImageReader . EnclosesAddressRange ( AStartAddress , AnEndAddress : TDBGPtr ) : Boolean:
    Result := False

procedure InitDebugInfoLists:
    RegisteredImageReaderClasses := TFPList . Create

procedure ReleaseDebugInfoLists:
    FreeAndNil ( RegisteredImageReaderClasses )

initialization
DBG_WARNINGS := DebugLogger . FindOrRegisterLogGroup ( 'DBG_WARNINGS' {$IFDEF DBG_WARNINGS} , True {$ENDIF} )

InitDebugInfoLists

finalization
ReleaseDebugInfoLists

end.
