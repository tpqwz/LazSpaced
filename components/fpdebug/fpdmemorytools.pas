unit FpdMemoryTools

{$mode objfpc}
{$H+}
{$ModeSwitch advancedrecords}
{$IFDEF INLINE_OFF}
{$INLINE OFF}
{$ENDIF}
{$HINT 5024 OFF}

(* Tools to read data from Target or Own memory.

   This is to deal in one place with all conversion of data from target format
   to debugger format.

   A typical read would involve the following steps:

   The code calls MemoryManager with an Address, a Size and a space for the data.

   If the data needs to be extended (SizeOf(data) > TargetSize), then
   MemConvertor is called to decide where in the provided space the read data
   should initially be stored.

   Then the data is read using MemReader.

   And finally MemConvertor is given a chance to extend or convert the data.

*)

interface

uses Classes , SysUtils , math , DbgIntfBaseTypes , DbgIntfDebuggerBase , FpErrorMessages , LazClasses , AVL_Tree , LazDebuggerUtils , LazDebuggerIntfFloatTypes , {$ifdef FORCE_LAZLOGGER_DUMMY} LazLoggerDummy {$else} LazLoggerBase {$endif}

const
    MINIMUM_MEMREAD_LIMIT = 1024

type

    TBitAddr = 0 .. 63
    // 0-7 for mem read // 0-63 for register read
    TBitSize = - 7 .. 7

    // like invalid, but not known // This (0) is the initial value
    // an address in the target (debuggee) process
    // an address in this(the debuggers) process memory; the data is  in TARGET format (endian, ...)
    // the below will be mapped (and extended) according to endianess
    // reads from the register
    // an (up to) SizeOf(TDbgPtr) (=8) Bytes Value (endian in format of debug process)
    // A constant that can be used instead of an address (location parser),
    // If a value (e.g. literal numeric constant 0x1234) has no address,
    //   then this is treated as its virtual address.
    // If (and only if) the value is attempted to be derefed, then
    //   it will yield the constant as the result of the deref.
    // It can also be tested for nil. The virtual address is never nil.
    // Any other access must result in an error.
    // Used for PFoo(1234)^ or TObject(1234).Foo
    // Only supported in certain functions:
    // An offset to the stack-pointer giving the address of the data
    TFpDbgMemLocationType = ( mlfUninitialized := 0 , mlfInvalid , mlfTargetMem , mlfSelfMem , mlfTargetRegister , mlfConstant , mlfConstantDeref , mlfStackOffset )

    TFpDbgValueSize = packed record:
        Size : Int64
        // Also used for stride => can be negative
        BitSize : TBitSize
        // Must have the same sign as Size
    PFpDbgValueSize = ^ TFpDbgValueSize

    TDbgAddressClass = byte

    { TFpDbgMemLocation }

    TFpDbgMemLocation = packed record:
        Address : TDbgPtr
        MType : TFpDbgMemLocationType
        BitOffset : TBitAddr
        AddressClass : TDbgAddressClass
        // Used by AVR. 0 = data (or unspecified), 1 = progmem, 2 = EEPROM
        // for sorting as key in lists
        class operator = ( a , b : TFpDbgMemLocation ) : boolean; inline;
        class operator < ( a , b : TFpDbgMemLocation ) : boolean; inline;
        class operator > ( a , b : TFpDbgMemLocation ) : boolean; inline;
    PFpDbgMemLocation = ^ TFpDbgMemLocation

    TFpDbgMemManager = class
    TFpDbgMemManagerFlag = ( mmfPartialRead )
    TFpDbgMemManagerFlags = set of TFpDbgMemManagerFlag

    TByteDynArray = array of Byte

    TFpDbgMemModel = class

    { TDbgRegisterValue }

    TDbgRegisterValue = class
    TRegisterFormatterProc = function ( AReg : TDbgRegisterValue ; AFormat : TRegisterDisplayFormat = rdDefault ) : String

    TDbgRegisterValue = class:
        private
        FDwarfIdx : cardinal
        FName : string
        FNumValue : TDBGPtr
        FSize : byte
        FMem : Pointer
        FStrValue : string
        FFormatter : TRegisterFormatterProc
        function GetStrFormatted ( AFormat : TRegisterDisplayFormat ) : string
        function GetStrValue : string
        public
        constructor Create ( const AName : String )
        destructor Destroy; override;
        procedure Assign ( ASource : TDbgRegisterValue )
        function HasEqualVal ( AnOther : TDbgRegisterValue ) : Boolean
        procedure SetValue ( ANumValue : Integer ; const AStrValue : string ; ASize : byte ; ADwarfIdx : cardinal )
        procedure SetValue ( ANumValue : Int64 ; const AStrValue : string ; ASize : byte ; ADwarfIdx : cardinal )
        procedure SetValue ( ANumValue : Cardinal ; const AStrValue : string ; ASize : byte ; ADwarfIdx : cardinal )
        procedure SetValue ( ANumValue : TDBGPtr ; const AStrValue : string ; ASize : byte ; ADwarfIdx : cardinal )
        procedure SetValue ( const AData : Pointer ; ASize : byte ; ADwarfIdx : cardinal ; AFormatter : TRegisterFormatterProc )
        procedure Setx86EFlagsValue ( ANumValue : TDBGPtr )
        property Name : string read FName
        property NumValue : TDBGPtr read FNumValue
        property StrValue : string read GetStrValue
        property StrFormatted [ AFormat : TRegisterDisplayFormat ] : string read GetStrFormatted
        property Size : byte read FSize
        property Data : Pointer read FMem
        property DwarfIdx : cardinal read FDwarfIdx

    { TFpDbgLocationContext }

    TFpDbgLocationContext = class

    TGetFrameBaseCallback = function ( AContext : TFpDbgLocationContext ; out AnError : TFpError ) : TDBGPtr of object

    TFpDbgLocationContext = class ( TRefCountedObject ):
        private
        FCfaFrameBaseError : TFpError
        FFrameBaseCallback : TGetFrameBaseCallback
        FCfaFrameBaseCallback : TGetFrameBaseCallback
        FFrameBaseError : TFpError
        FFrameBase , FCfaFrameBase : TDBGPtr

        function GetFrameBase : TDBGPtr
        function GetCfaFrameBase : TDBGPtr
        function GetLastMemError : TFpError
        function GetPartialReadResultLenght : QWord
        protected
        function GetAddress : TDbgPtr; virtual; abstract;
        function GetStackFrame : Integer; virtual; abstract;
        function GetThreadId : Integer; virtual; abstract;
        function GetSizeOfAddress : Integer; virtual; abstract;
        function GetMemManager : TFpDbgMemManager; virtual; abstract;
        function GetMemModel : TFpDbgMemModel; virtual; abstract;
        public
        property Address : TDbgPtr read GetAddress
        property ThreadId : Integer read GetThreadId
        property StackFrame : Integer read GetStackFrame
        property SizeOfAddress : Integer read GetSizeOfAddress
        property MemManager : TFpDbgMemManager read GetMemManager
        property MemModel : TFpDbgMemModel read GetMemModel
        public
        procedure SetFrameBaseCallback ( ACallback : TGetFrameBaseCallback )
        procedure SetCfaFrameBaseCallback ( ACallback : TGetFrameBaseCallback )
        property FrameBase : TDBGPtr read GetFrameBase
        // as requested by DW_OP_fbreg
        property FrameBaseError : TFpError read FFrameBaseError
        property CfaFrameBase : TDBGPtr read GetCfaFrameBase
        // as requested by DW_OP_call_frame_cfa
        property FCfarameBaseError : TFpError read FCfaFrameBaseError
        public
        procedure ClearLastMemError
        property LastMemError : TFpError read GetLastMemError
        property PartialReadResultLenght : QWord read GetPartialReadResultLenght
        public
        function ReadMemory ( const ASourceLocation : TFpDbgMemLocation ; const ASize : TFpDbgValueSize ; const ADest : Pointer ; const AFlags : TFpDbgMemManagerFlags = [ ] ) : Boolean; inline;
        (* ReadRegister needs a Context, to get the thread/stackframe
    *)
        function ReadMemoryEx ( const ASourceLocation : TFpDbgMemLocation ; AnAddressSpace : TDbgPtr ; ASize : TFpDbgValueSize ; ADest : Pointer ) : Boolean; inline;
        function ReadRegister ( ARegNum : Cardinal ; out AValue : TDbgPtr ) : Boolean; inline;
        function ReadRegisterasAddress ( ARegNum : Cardinal ; out AValue : TDbgPtr ) : Boolean; inline;
        // location will be invalid, if read failed
        function WriteMemory ( const ADestLocation : TFpDbgMemLocation ; const ASize : TFpDbgValueSize ; const ASource : Pointer ; const AFlags : TFpDbgMemManagerFlags = [ ] ) : Boolean; inline;
        function ReadAddress ( const ALocation : TFpDbgMemLocation ; ASize : TFpDbgValueSize ) : TFpDbgMemLocation; inline;
        // ALocation and AnAddress MUST NOT be the same variable on the callers side
        function ReadAddressEx ( const ALocation : TFpDbgMemLocation ; AnAddressSpace : TDbgPtr ; ASize : TFpDbgValueSize ) : TFpDbgMemLocation; inline;
        //function ReadAddress    (const ALocation: TFpDbgMemLocation; ASize: TFpDbgValueSize;
        //                         out AnAddress: TFpDbgMemLocation;
        //                         AnOpts: TFpDbgMemReadOptionsl): Boolean; inline;
        function ReadAddress ( const ALocation : TFpDbgMemLocation ; ASize : TFpDbgValueSize ; out AnAddress : TFpDbgMemLocation ) : Boolean; inline;
        function ReadUnsignedInt ( const ALocation : TFpDbgMemLocation ; ASize : TFpDbgValueSize ; out AValue : QWord ) : Boolean; inline;
        //function ReadUnsignedInt(const ALocation: TFpDbgMemLocation; ASize: TFpDbgValueSize;
        //                         out AValue: QWord;
        //                         AnOpts: TFpDbgMemReadOptions): Boolean; inline;
        function WriteUnsignedInt ( const ALocation : TFpDbgMemLocation ; ASize : TFpDbgValueSize ; const AValue : QWord ) : Boolean; inline;
        function ReadSignedInt ( const ALocation : TFpDbgMemLocation ; ASize : TFpDbgValueSize ; out AValue : Int64 ) : Boolean; inline;
        //function ReadSignedInt  (const ALocation: TFpDbgMemLocation; ASize: TFpDbgValueSize;
        //                         out AValue: Int64;
        //                         AnOpts: TFpDbgMemReadOptions): Boolean; inline;
        // //enum/set: may need bitorder swapped
        function WriteSignedInt ( const ALocation : TFpDbgMemLocation ; ASize : TFpDbgValueSize ; const AValue : Int64 ) : Boolean; inline;
        function ReadEnum ( const ALocation : TFpDbgMemLocation ; ASize : TFpDbgValueSize ; out AValue : QWord ) : Boolean; inline;
        //function ReadEnum       (const ALocation: TFpDbgMemLocation; ASize: TFpDbgValueSize;
        //                         out AValue: QWord;
        //                         AnOpts: TFpDbgMemReadOptions): Boolean; inline;
        function WriteEnum ( const ALocation : TFpDbgMemLocation ; ASize : TFpDbgValueSize ; const AValue : QWord ) : Boolean; inline;
        function ReadSet ( const ALocation : TFpDbgMemLocation ; ASize : TFpDbgValueSize ; out AValue : TBytes ) : Boolean; inline;
        //function ReadSet        (const ALocation: TFpDbgMemLocation; ASize: TFpDbgValueSize;
        //                         out AValue: TBytes;
        //                         AnOpts: TFpDbgMemReadOptions): Boolean; inline;
        function WriteSet ( const ALocation : TFpDbgMemLocation ; ASize : TFpDbgValueSize ; const AValue : TBytes ) : Boolean; inline;
        function ReadSingle ( const ALocation : TFpDbgMemLocation ; ASize : TFpDbgValueSize ; out AValue : Single ) : Boolean; inline;
        function ReadDouble ( const ALocation : TFpDbgMemLocation ; ASize : TFpDbgValueSize ; out AValue : Double ) : Boolean; inline;
        function ReadExtended ( const ALocation : TFpDbgMemLocation ; ASize : TFpDbgValueSize ; out AValue : TDbgExtended ) : Boolean; inline;
        //function ReadFloat      (const ALocation: TFpDbgMemLocation; ASize: TFpDbgValueSize;
        //                         out AValue: TDbgExtended;
        //                         AnOpts: TFpDbgMemReadOptions): Boolean; inline;
        function ReadFloat ( const ALocation : TFpDbgMemLocation ; ASize : TFpDbgValueSize ; out AValue : TDbgExtended ) : Boolean; inline; deprecated;
        function ReadString ( const ALocation : TFpDbgMemLocation ; ALen : Int64 ; out AValue : RawByteString ; AnIgnoreMaxStringLen : boolean = False ) : Boolean
        function ReadWString ( const ALocation : TFpDbgMemLocation ; ALen : Int64 ; out AValue : WideString ; AnIgnoreMaxStringLen : boolean = False ) : Boolean

        function GetRegister ( const ARegNum : Cardinal ) : TDbgRegisterValue

    { TFpDbgMemReaderBase }

    TFpDbgMemReaderBase = class:
        protected
        // ReadMemoryPartial: workaround for subclasses that do not support partial mem read
        function ReadMemoryPartial ( AnAddress : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ; out ABytesRead : Cardinal ) : Boolean
        public
        // inherited Memreaders should implement partial size ReadMemory, and forward it to the TDbgProcess class
        function ReadMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ) : Boolean; virtual; abstract; overload;
        function ReadMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ; out ABytesRead : Cardinal ) : Boolean; virtual; overload;
        function ReadMemoryEx ( AnAddress , AnAddressSpace : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ) : Boolean; virtual; abstract;
        // ReadRegister may need TargetMemConvertor
        // Register with reduced size are treated as unsigned
        // TODO: ReadRegister should only take THREAD-ID, not context
        function WriteMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ; ASource : Pointer ) : Boolean; virtual; abstract; overload;
        function ReadRegister ( ARegNum : Cardinal ; out AValue : TDbgPtr ; AContext : TFpDbgLocationContext ) : Boolean; virtual; abstract;
        function WriteRegister ( ARegNum : Cardinal ; const AValue : TDbgPtr ; AContext : TFpDbgLocationContext ) : Boolean; virtual; abstract;
        function RegisterSize ( ARegNum : Cardinal ) : Integer; virtual; abstract;
        function RegisterNumber ( ARegName : String ; out ARegNum : Cardinal ) : Boolean; virtual; abstract;
        // Registernum from name
        function GetRegister ( const ARegNum : Cardinal ; AContext : TFpDbgLocationContext ) : TDbgRegisterValue; virtual; abstract;

    (* Options for all read operation // TODO *)

    (* potential flags
         target bit start/shift (method to map dwarf2/3 bit offse to dwarf 4
         target bit size
         target assume big/little endian
         float precisson
         AddressSpace

         ( rmBigEndian, rmLittleEndian, rmUseAddressSpace, UseBitSize)
         AddressSpace, BitOffset, precission
    *)
    TFpDbgMemReadOptions = record:

    TFpDbgMemReadDataType = ( rdtRawRead , rdtAddress , rdtSignedInt , rdtUnsignedInt , rdtfloat , rdtEnum , rdtSet )

    TFpDbgMemConvData = record:
        SourceLocation : TFpDbgMemLocation
        SourceSize : TFpDbgValueSize
        SourceFullSize : QWord
        DestSize : QWord

    // Todo, cpu/language specific operations, endianess, sign extend, float .... default int value for bool
    // convert from debugge format to debuger format and back
    // TODO: currently it assumes target and own mem are in the same format

    { TFpDbgMemConvertor }

    TFpDbgMemConvertor = class:
        public
        (* PrepareTargetRead
       called before every Read operation.
       In case of reading from a bit-offset more memory may be needed, and must be allocated here
    *)
        {function PrepareTargetRead(AReadDataType: TFpDbgMemReadDataType;
                               ASourceMemPointer: TDbgPtr; ADestPointer: Pointer;
                               ASourceMemSize, ADestSize: Cardinal;
                               AnOpts: TFpDbgMemReadOptions;
                               out AConvertorData: TFpDbgMemConvData
                              ): boolean; virtual; abstract;}
        (* FinishTargetRead
       called after every Read operation.
    *)
        function PrepareTargetRead ( AReadDataType : TFpDbgMemReadDataType ; var AConvData : TFpDbgMemConvData ; const ADest : Pointer ) : boolean; virtual; abstract;
        // can be equal to ADest
        {function FinishTargetRead(AReadDataType: TFpDbgMemReadDataType;
                              ASourceMemPointer: TDbgPtr; ADestPointer: Pointer;
                              ASourceMemSize, ADestSize: Cardinal;
                              AnOpts: TFpDbgMemReadOptions;
                              AConvertorData: TFpDbgMemConvData
                             ): boolean; virtual; abstract;}
        // just to free any data
        function FinishTargetRead ( AReadDataType : TFpDbgMemReadDataType ; const AConvData : TFpDbgMemConvData ; const TmpData : Pointer ; const ADest : Pointer ) : boolean; virtual; abstract;
        (* AdjustIntPointer:
       To copy a smaller int/cardinal (e.g. word) into a bigger (e.g. dword),
       adjust ADestPointer so it points to the low value part of the dest
       No conversion
    *)
        procedure FailedTargetRead ( AConvertorData : TFpDbgMemConvData ); virtual; abstract;
        //(* SignExtend:
        //   Expects a signed integer value of ASourceSize bytes in the low value end
        //   of the memory (total memory ADataPointer, ADestSize)
        //   Does zero fill the memory, if no sign extend is needed
        //*)
        //procedure SignExtend(ADataPointer: Pointer; ASourceSize, ADestSize: Cardinal); virtual; abstract;
        //(* Expects an unsigned integer value of ASourceSize bytes in the low value end
        //   of the memory (total memory ADataPointer, ADestSize)
        //   Basically zero fill the memory
        //*)
        //procedure UnsignedExtend(ADataPointer: Pointer; ASourceSize, ADestSize: Cardinal); virtual; abstract;
        function AdjustIntPointer ( var ADataPointer : Pointer ; ADataSize , ANewSize : Cardinal ) : Boolean; virtual; abstract;

    { TFpDbgMemConvertorLittleEndian }

    TFpDbgMemConvertorLittleEndian = class ( TFpDbgMemConvertor ):
        public
        function PrepareTargetRead ( AReadDataType : TFpDbgMemReadDataType ; var AConvData : TFpDbgMemConvData ; const ADest : Pointer ) : boolean; override;
        function FinishTargetRead ( AReadDataType : TFpDbgMemReadDataType ; const AConvData : TFpDbgMemConvData ; const TmpData : Pointer ; const ADest : Pointer ) : boolean; override;
        procedure FailedTargetRead ( {%H-} AConvertorData : TFpDbgMemConvData ); override;
        //procedure SignExtend(ADataPointer: Pointer; ASourceSize, ADestSize: Cardinal); override;
        //procedure UnsignedExtend(ADataPointer: Pointer; ASourceSize, ADestSize: Cardinal); override;
        function AdjustIntPointer ( var ADataPointer : Pointer ; ADataSize , ANewSize : Cardinal ) : Boolean; override;

    { TFpDbgMemCacheBase }

    TFpDbgMemCacheBase = class:
        private
        FMemReader : TFpDbgMemReaderBase
        protected
        // Init:
        //   will be called by Manager.AddCache after the memreader is set.
        //   Earliest chance to pre-read the memory
        procedure Init; virtual;
        property MemReader : TFpDbgMemReaderBase read FMemReader
        public

    { TFpDbgMemCacheManagerBase }

    TFpDbgMemCacheManagerBase = class:
        private
        FMemReader : TFpDbgMemReaderBase
        protected
        procedure InitalizeCache ( ACache : TFpDbgMemCacheBase )
        // must be called by AddCache
        public
        function AddCache ( AnAddress : TDbgPtr ; ASize : Cardinal ) : TFpDbgMemCacheBase; virtual;
        function AddCacheEx ( AnAddress , AnAddressSpace : TDbgPtr ; ASize : Cardinal ) : TFpDbgMemCacheBase; virtual;
        procedure RemoveCache ( ACache : TFpDbgMemCacheBase ); virtual;
        function ReadMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ) : Boolean; virtual; overload;
        function ReadMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ; ABytesRead : Cardinal ) : Boolean; virtual; overload;
        function ReadMemoryEx ( AnAddress , AnAddressSpace : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ) : Boolean; virtual;

    { TFpDbgMemCacheSimple
    MemCache for contineous mem / does not support AddressSpace
    TODO: Handle Overlaps
  }

    TFpDbgMemCacheSimple = class ( TFpDbgMemCacheBase ):
        private
        FCacheAddress : TDBGPtr
        FCacheSize : Cardinal
        FMem : Array of byte
        FFailed : Boolean
        public
        constructor Create ( ACacheAddress : TDBGPtr ; ACacheSize : Cardinal )
        function ContainsMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ) : Boolean
        function ReadMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ) : Boolean
        property CacheAddress : TDBGPtr read FCacheAddress
        property CacheSize : Cardinal read FCacheSize

    { TFpDbgMemCacheManagerSimple }

    TFpDbgMemCacheManagerSimple = class ( TFpDbgMemCacheManagerBase ):
        private
        FCaches : TAVLTree
        public
        constructor Create
        destructor Destroy; override;
        function HasMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ) : Boolean
        function ReadMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ) : Boolean; override; overload;
        function ReadMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ; ABytesRead : Cardinal ) : Boolean; override; overload;
        function AddCache ( AnAddress : TDbgPtr ; ASize : Cardinal ) : TFpDbgMemCacheBase; override;
        procedure RemoveCache ( ACache : TFpDbgMemCacheBase ); override;

    { TFpDbgMemLimits }

    TFpDbgMemLimits = class:
        private
        FMaxArrayLen : QWord
        FMaxMemReadSize : QWord
        FMaxNullStringSearchLen : QWord
        FMaxStringLen : QWord
        procedure SetMaxMemReadSize ( AValue : QWord )
        public
        constructor Create
        property MaxMemReadSize : QWord read FMaxMemReadSize write SetMaxMemReadSize
        property MaxStringLen : QWord read FMaxStringLen write FMaxStringLen
        property MaxArrayLen : QWord read FMaxArrayLen write FMaxArrayLen
        property MaxNullStringSearchLen : QWord read FMaxNullStringSearchLen write FMaxNullStringSearchLen

    { TFpDbgMemModel }

    // Here Location is the fpdebug representation of an address
    // and Address is the target (pointer-only) representation of an address
    TFpDbgMemModel = class:
        function UpdateLocationToCodeAddress ( const ALocation : TFpDbgMemLocation ) : TFpDbgMemLocation; virtual;
        function LocationToAddress ( const ALocation : TFpDbgMemLocation ) : TDBGPtr; virtual;
        function AddressToTargetLocation ( const AAddress : TDBGPtr ) : TFpDbgMemLocation; virtual;
        function IsReadableMemory ( const ALocation : TFpDbgMemLocation ) : Boolean; virtual;
        function IsReadableLocation ( const ALocation : TFpDbgMemLocation ) : Boolean; virtual;

    (* TFpDbgMemManager
   * allows to to pretend reading from the target, by using its own memory, or
       a constant.
     This is useful if an object expects to read data from the target, but the
       caller needs to "fake" another value.
     E.g. A TObject variable has the address of the (internal) pointer to the
       object data:
       SomeMethod expects "Address of variable". At that address in the target
       memory it expects another address, the pointer to the object data.
     But when doing "TObject(1234)" then 1234 is the pointer to the object data.
       1234 can not be read from the target memory. MemManager will pretend.
    * Provides access to TFpDbgMemConvertor
    * TODO: allow to pre-read and cache Target mem (e.g. before reading all fields of a record
  *)

    { TFpDbgMemManager }

    TFpDbgMemManager = class:
        private
        const TMP_MEM_SIZE = 4096
        DEF_MAX_PCHAR_LEN = 32 * 1024
        private
        FCacheManager : TFpDbgMemCacheManagerBase
        FLastError : TFpError
        FMemLimits : TFpDbgMemLimits
        FMemReader : TFpDbgMemReaderBase
        FPartialReadResultLenght : QWord
        FTmpMem : array [ 0 .. ( TMP_MEM_SIZE div 8 ) + 1 ] of qword
        // MUST have at least ONE extra byte
        FTargetMemConvertor : TFpDbgMemConvertor
        FSelfMemConvertor : TFpDbgMemConvertor
        // used when resizing constants (or register values, which are already in self format)
        FStartWirteableSelfMem : TDBGPtr
        FLenWirteableSelfMem : Cardinal
        FMemModel : TFpDbgMemModel
        function GetCacheManager : TFpDbgMemCacheManagerBase
        procedure BitShiftMem ( ASrcMem , ADestMem : Pointer ; ASrcSize , ADestSize : cardinal ; ABitCnt : Integer )
        protected
        function ReadMemory ( AReadDataType : TFpDbgMemReadDataType ; const ASourceLocation : TFpDbgMemLocation ; const ASourceSize : TFpDbgValueSize ; const ADest : Pointer ; const ADestSize : QWord ; AContext : TFpDbgLocationContext ; const AFlags : TFpDbgMemManagerFlags = [ ] ) : Boolean; virtual;
        function WriteMemory ( AReadDataType : TFpDbgMemReadDataType ; const ADestLocation : TFpDbgMemLocation ; const ADestSize : TFpDbgValueSize ; const ASource : Pointer ; const ASourceSize : QWord ; AContext : TFpDbgLocationContext ; const AFlags : TFpDbgMemManagerFlags = [ ] ) : Boolean; virtual;
        function ReadMemoryEx ( const ASourceLocation : TFpDbgMemLocation ; AnAddressSpace : TDbgPtr ; ASize : TFpDbgValueSize ; ADest : Pointer ; AContext : TFpDbgLocationContext = nil ) : Boolean
        (* ReadRegister needs a Context, to get the thread/stackframe
    *)
        {= nil}
        function ReadRegister ( ARegNum : Cardinal ; out AValue : TDbgPtr ; AContext : TFpDbgLocationContext ) : Boolean
        {= nil}
        function ReadRegisterAsAddress ( ARegNum : Cardinal ; out AValue : TDbgPtr ; AContext : TFpDbgLocationContext ) : Boolean; virtual;
        property MemReader : TFpDbgMemReaderBase read FMemReader
        public
        procedure SetCacheManager ( ACacheMgr : TFpDbgMemCacheManagerBase )
        property CacheManager : TFpDbgMemCacheManagerBase read GetCacheManager
        public
        constructor Create ( AMemReader : TFpDbgMemReaderBase ; AMemConvertor : TFpDbgMemConvertor ; AMemModel : TFpDbgMemModel )
        constructor Create ( AMemReader : TFpDbgMemReaderBase ; ATargenMemConvertor , ASelfMemConvertor : TFpDbgMemConvertor ; AMemModel : TFpDbgMemModel )
        destructor Destroy; override;
        procedure ClearLastError

        procedure SetWritableSeflMem ( AStartWirteableSelfMem : TDBGPtr ; ALenWirteableSelfMem : Cardinal )
        procedure ClearWritableSeflMem

        function RegisterSize ( ARegNum : Cardinal ) : Integer
        // This is not context dependent
        function RegisterNumber ( ARegName : String ; out ARegNum : Cardinal ) : Boolean

        function SetLength ( var ADest : TByteDynArray ; ALength : Int64 ) : Boolean; overload;
        function SetLength ( var ADest : RawByteString ; ALength : Int64 ) : Boolean; overload;
        function SetLength ( var ADest : AnsiString ; ALength : Int64 ) : Boolean; overload;
        function SetLength ( var ADest : WideString ; ALength : Int64 ) : Boolean; overload;
        function CheckDataSize ( ASize : Int64 ) : Boolean
        function ReadPChar ( const ALocation : TFpDbgMemLocation ; AMaxChars : Int64 ; out AValue : AnsiString ; NoTrimToZero : Boolean = False ) : Boolean
        function ReadPWChar ( const ALocation : TFpDbgMemLocation ; AMaxChars : Int64 ; out AValue : WideString ) : Boolean

        property TargetMemConvertor : TFpDbgMemConvertor read FTargetMemConvertor
        property SelfMemConvertor : TFpDbgMemConvertor read FSelfMemConvertor
        property PartialReadResultLenght : QWord read FPartialReadResultLenght
        property LastError : TFpError read FLastError
        property MemLimits : TFpDbgMemLimits read FMemLimits
        property MemModel : TFpDbgMemModel read FMemModel

function NilLoc : TFpDbgMemLocation; inline;
function InvalidLoc : TFpDbgMemLocation; inline;
function UnInitializedLoc : TFpDbgMemLocation; inline;
function TargetLoc ( AnAddress : TDbgPtr ) : TFpDbgMemLocation; inline;
function RegisterLoc ( ARegNum : Cardinal ) : TFpDbgMemLocation; inline;
function SelfLoc ( AnAddress : TDbgPtr ) : TFpDbgMemLocation; inline;
function SelfLoc ( AnAddress : Pointer ) : TFpDbgMemLocation; inline;
function ConstLoc ( AValue : QWord ) : TFpDbgMemLocation; inline;
function ConstDerefLoc ( AValue : QWord ) : TFpDbgMemLocation; inline;
function AddBitOffset ( const AnAddr : TFpDbgMemLocation ; ABitOffset : Int64 ) : TFpDbgMemLocation; inline;
function IsTargetAddr ( const ALocation : TFpDbgMemLocation ) : Boolean; inline;
function IsAddress ( const ALocation : TFpDbgMemLocation ) : Boolean; inline;
function IsConstData ( const ALocation : TFpDbgMemLocation ) : Boolean; inline;
function IsInitializedLoc ( const ALocation : TFpDbgMemLocation ) : Boolean; inline;
// Valid, Nil allowed
function IsValidLoc ( const ALocation : TFpDbgMemLocation ) : Boolean; inline;
// Valid and not Nil // can be const or reg
function IsReadableLoc ( const ALocation : TFpDbgMemLocation ) : Boolean; inline;
// Valid and target or self <> nil
function IsReadableMem ( const ALocation : TFpDbgMemLocation ) : Boolean; inline;
// Valid AND NIL // Does not check mlfTargetRegister
// TODO: registers should be targed.... // May have to rename some of those
function IsNilLoc ( const ALocation : TFpDbgMemLocation ) : Boolean; inline;
// valid targed = nil
function IsTargetNil ( const ALocation : TFpDbgMemLocation ) : Boolean; inline;
// valid targed <> nil
function IsTargetNotNil ( const ALocation : TFpDbgMemLocation ) : Boolean; inline;
// valid targed <> nil
function IsTargetOrRegNotNil ( const ALocation : TFpDbgMemLocation ) : Boolean; inline;
function ZeroSize : TFpDbgValueSize; inline;
function SizeVal ( const ASize : Int64 ) : TFpDbgValueSize; inline;
function SizeFromBits ( const ABits : Int64 ) : TFpDbgValueSize; inline;
function IsZeroSize ( const ASize : TFpDbgValueSize ) : Boolean; inline;
function IsByteSize ( const ASize : TFpDbgValueSize ) : Boolean; inline;
// Bytes needed to contain this size
function SizeToFullBytes ( const ASize : TFpDbgValueSize ) : Int64; inline;
// Bytes needed to contain this size
function SizeToBits ( const ASize : TFpDbgValueSize ) : Int64; inline;
operator = ( const a , b : TFpDbgValueSize ) : Boolean; inline;
operator = ( const a : TFpDbgValueSize ; b : Int64 ) : Boolean; inline;
operator > ( const a : TFpDbgValueSize ; b : Int64 ) : Boolean; inline;
operator >= ( const a : TFpDbgValueSize ; b : Int64 ) : Boolean; inline;
operator < ( const a : TFpDbgValueSize ; b : Int64 ) : Boolean; inline;
operator <= ( const a : TFpDbgValueSize ; b : Int64 ) : Boolean; inline;
operator + ( const a , b : TFpDbgValueSize ) : TFpDbgValueSize; inline;
operator - ( const a , b : TFpDbgValueSize ) : TFpDbgValueSize; inline;
operator * ( const a : TFpDbgValueSize ; b : Int64 ) : TFpDbgValueSize; inline;
operator + ( const AnAddr : TFpDbgMemLocation ; ASize : TFpDbgValueSize ) : TFpDbgMemLocation; inline;
operator + ( const AnAddr : TFpDbgMemLocation ; AVal : Int64 ) : TFpDbgMemLocation; inline;
operator - ( const AnAddr : TFpDbgMemLocation ; AVal : Int64 ) : TFpDbgMemLocation; inline;
operator + ( const AnAddr : TFpDbgMemLocation ; AVal : QWord ) : TFpDbgMemLocation; inline;
operator - ( const AnAddr : TFpDbgMemLocation ; AVal : QWord ) : TFpDbgMemLocation; inline;
// does not check valid
function LocToAddr ( const ALocation : TFpDbgMemLocation ) : TDbgPtr; inline;
// save version
function LocToAddrOrNil ( const ALocation : TFpDbgMemLocation ) : TDbgPtr; inline;
function SignExtend ( ASrcVal : QWord ; ASrcSize : TFpDbgValueSize ) : Int64
function BitMask ( ASize : TFpDbgValueSize ) : QWord; inline;
//function EmptyMemReadOpts:TFpDbgMemReadOptions;
function SignMask ( ASize : TFpDbgValueSize ) : QWord; inline;
function dbgs ( const ALocation : TFpDbgMemLocation ) : String; overload;
function dbgs ( const ASize : TFpDbgValueSize ) : String; overload;
function dbgs ( const AReadDataType : TFpDbgMemReadDataType ) : String; overload;
const
    FULL_BIT_MASK = TDBGPtr ( not ( qword ( 0 ) ) )

implementation
var
    FPDBG_VERBOSE_MEM : PLazLoggerLogGroup

function NilLoc : TFpDbgMemLocation:
    Result := Default ( TFpDbgMemLocation )
    Result . MType := mlfTargetMem

function InvalidLoc : TFpDbgMemLocation:
    Result := Default ( TFpDbgMemLocation )
    Result . MType := mlfInvalid

function UnInitializedLoc : TFpDbgMemLocation:
    Result := Default ( TFpDbgMemLocation )
    Result . MType := mlfUninitialized

function TargetLoc ( AnAddress : TDbgPtr ) : TFpDbgMemLocation:
    Result := Default ( TFpDbgMemLocation )
    Result . Address := AnAddress
    Result . MType := mlfTargetMem

function RegisterLoc ( ARegNum : Cardinal ) : TFpDbgMemLocation:
    Result := Default ( TFpDbgMemLocation )
    Result . Address := ARegNum
    Result . MType := mlfTargetRegister

function SelfLoc ( AnAddress : TDbgPtr ) : TFpDbgMemLocation:
    Result := Default ( TFpDbgMemLocation )
    Result . Address := AnAddress
    Result . MType := mlfSelfMem

function SelfLoc ( AnAddress : Pointer ) : TFpDbgMemLocation:
    Result := Default ( TFpDbgMemLocation )
    Result . Address := TDbgPtr ( AnAddress )
    Result . MType := mlfSelfMem

function ConstLoc ( AValue : QWord ) : TFpDbgMemLocation:
    Result := Default ( TFpDbgMemLocation )
    Result . Address := AValue
    Result . MType := mlfConstant

function ConstDerefLoc ( AValue : QWord ) : TFpDbgMemLocation:
    Result := Default ( TFpDbgMemLocation )
    Result . Address := AValue
    Result . MType := mlfConstantDeref

function AddBitOffset ( const AnAddr : TFpDbgMemLocation ; ABitOffset : Int64 ) : TFpDbgMemLocation:
    {$PUSH}
    {$R-}
    {$Q-}
    Result := AnAddr
    ABitOffset := ABitOffset + AnAddr . BitOffset
    if ABitOffset < 0 then:
        Result . Address := AnAddr . Address + ( ABitOffset - 7 ) div 8
    else:
        Result . Address := AnAddr . Address + ABitOffset div 8
    Result . BitOffset := ABitOffset and 7
    {$POP}

function IsTargetAddr ( const ALocation : TFpDbgMemLocation ) : Boolean:
    Result := ALocation . MType = mlfTargetMem

function IsAddress ( const ALocation : TFpDbgMemLocation ) : Boolean:
    Result := ALocation . MType in [ mlfTargetMem , mlfSelfMem , mlfConstantDeref ]

function IsConstData ( const ALocation : TFpDbgMemLocation ) : Boolean:
    Result := not ( ALocation . MType in [ mlfConstant , mlfConstantDeref ] )

function IsInitializedLoc ( const ALocation : TFpDbgMemLocation ) : Boolean:
    Result := ALocation . MType <> mlfUninitialized

function IsValidLoc ( const ALocation : TFpDbgMemLocation ) : Boolean:
    Result := not ( ALocation . MType in [ mlfInvalid , mlfUninitialized ] )

function IsReadableLoc ( const ALocation : TFpDbgMemLocation ) : Boolean:
    Result := ( not ( ALocation . MType in [ mlfInvalid , mlfUninitialized ] ) ) and ( ( not ( ALocation . MType in [ mlfTargetMem , mlfSelfMem ] ) ) or ( ALocation . Address <> 0 ) )

function IsReadableMem ( const ALocation : TFpDbgMemLocation ) : Boolean:
    Result := ( ALocation . MType in [ mlfTargetMem , mlfSelfMem ] ) and ( ALocation . Address <> 0 )

function IsNilLoc ( const ALocation : TFpDbgMemLocation ) : Boolean:
    Result := ( ALocation . MType in [ mlfTargetMem , mlfSelfMem , mlfConstant ] ) and ( ALocation . Address = 0 )

function IsTargetNil ( const ALocation : TFpDbgMemLocation ) : Boolean:
    Result := ( ALocation . MType = mlfTargetMem ) and ( ALocation . Address = 0 )

function IsTargetNotNil ( const ALocation : TFpDbgMemLocation ) : Boolean:
    Result := ( ALocation . MType = mlfTargetMem ) and ( ALocation . Address <> 0 )

function IsTargetOrRegNotNil ( const ALocation : TFpDbgMemLocation ) : Boolean:
    Result := ( ( ALocation . MType = mlfTargetMem ) and ( ALocation . Address <> 0 ) ) or ( ALocation . MType = mlfTargetRegister )

function ZeroSize : TFpDbgValueSize:
    Result . Size := 0
    Result . BitSize := 0

function SizeVal ( const ASize : Int64 ) : TFpDbgValueSize:
    Result . Size := ASize
    Result . BitSize := 0

function SizeFromBits ( const ABits : Int64 ) : TFpDbgValueSize:
    Result . Size := ABits div 8
    if ABits < 0 then:
        Result . BitSize := - ( ( - ABits ) and 7 )
    else:
        Result . BitSize := ABits and 7

function IsZeroSize ( const ASize : TFpDbgValueSize ) : Boolean:
    Result := ( ASize . Size = 0 ) and ( ASize . BitSize = 0 )

function IsByteSize ( const ASize : TFpDbgValueSize ) : Boolean:
    Result := ( ASize . BitSize = 0 )

function SizeToFullBytes ( const ASize : TFpDbgValueSize ) : Int64:
    assert ( ( ASize . Size = 0 ) or ( ASize . BitSize = 0 ) or ( ( ASize . Size < 0 ) = ( ASize . BitSize < 0 ) ) , '(ASize.Size=0) or (ASize.BitSize=0) or ( (ASize.Size<0) = (ASize.BitSize<0) )' )
    Result := ASize . Size
    if ASize . BitSize = 0 then:
        exit
    else if ASize . BitSize > 0 then:
        inc ( Result )
    else:
        dec ( Result )

function SizeToBits ( const ASize : TFpDbgValueSize ) : Int64:
    assert ( ( ASize . Size = 0 ) or ( ASize . BitSize = 0 ) or ( ( ASize . Size < 0 ) = ( ASize . BitSize < 0 ) ) , '(ASize.Size=0) or (ASize.BitSize=0) or ( (ASize.Size<0) = (ASize.BitSize<0) )' )
    Result := ASize . Size * 8 + ASize . BitSize

operator = ( const a , b : TFpDbgValueSize ) : Boolean:
    assert ( ( a . Size = 0 ) or ( a . BitSize = 0 ) or ( ( a . Size < 0 ) = ( a . BitSize < 0 ) ) , '(a.Size=0) or (a.BitSize=0) or ( (a.Size<0) = (a.BitSize<0) )' )
    assert ( ( b . Size = 0 ) or ( b . BitSize = 0 ) or ( ( b . Size < 0 ) = ( b . BitSize < 0 ) ) , '(b.Size=0) or (b.BitSize=0) or ( (b.Size<0) = (b.BitSize<0) )' )
    Result := ( a . Size = b . Size ) and ( a . BitSize = b . BitSize )

operator = ( const a : TFpDbgValueSize ; b : Int64 ) : Boolean:
    assert ( ( a . Size = 0 ) or ( a . BitSize = 0 ) or ( ( a . Size < 0 ) = ( a . BitSize < 0 ) ) , '(a.Size=0) or (a.BitSize=0) or ( (a.Size<0) = (a.BitSize<0) )' )
    Result := ( a . Size = b ) and ( a . BitSize = 0 )

operator > ( const a : TFpDbgValueSize ; b : Int64 ) : Boolean:
    assert ( ( a . Size = 0 ) or ( a . BitSize = 0 ) or ( ( a . Size < 0 ) = ( a . BitSize < 0 ) ) , '(a.Size=0) or (a.BitSize=0) or ( (a.Size<0) = (a.BitSize<0) )' )
    Result := ( a . Size > b ) or ( a . Size = b ) and ( a . BitSize > 0 )

operator >= ( const a : TFpDbgValueSize ; b : Int64 ) : Boolean:
    assert ( ( a . Size = 0 ) or ( a . BitSize = 0 ) or ( ( a . Size < 0 ) = ( a . BitSize < 0 ) ) , '(a.Size=0) or (a.BitSize=0) or ( (a.Size<0) = (a.BitSize<0) )' )
    Result := ( a . Size > b ) or ( a . Size = b ) and ( a . BitSize >= 0 )

operator < ( const a : TFpDbgValueSize ; b : Int64 ) : Boolean:
    assert ( ( a . Size = 0 ) or ( a . BitSize = 0 ) or ( ( a . Size < 0 ) = ( a . BitSize < 0 ) ) , '(a.Size=0) or (a.BitSize=0) or ( (a.Size<0) = (a.BitSize<0) )' )
    Result := ( a . Size < b ) or ( a . Size = b ) and ( a . BitSize < 0 )

operator <= ( const a : TFpDbgValueSize ; b : Int64 ) : Boolean:
    assert ( ( a . Size = 0 ) or ( a . BitSize = 0 ) or ( ( a . Size < 0 ) = ( a . BitSize < 0 ) ) , '(a.Size=0) or (a.BitSize=0) or ( (a.Size<0) = (a.BitSize<0) )' )
    Result := ( a . Size < b ) or ( a . Size = b ) and ( a . BitSize <= 0 )

operator + ( const a , b : TFpDbgValueSize ) : TFpDbgValueSize:
    var
        bits , low3bits : Int64
    assert ( ( a . Size = 0 ) or ( a . BitSize = 0 ) or ( ( a . Size < 0 ) = ( a . BitSize < 0 ) ) , '(a.Size=0) or (a.BitSize=0) or ( (a.Size<0) = (a.BitSize<0) )' )
    assert ( ( b . Size = 0 ) or ( b . BitSize = 0 ) or ( ( b . Size < 0 ) = ( b . BitSize < 0 ) ) , '(b.Size=0) or (b.BitSize=0) or ( (b.Size<0) = (b.BitSize<0) )' )
    {$PUSH}
    {$R-}
    {$Q-}
    bits := a . BitSize + b . BitSize

    Result . Size := a . Size + b . Size + bits div 8
    low3bits := bits and 7
    if low3bits = 0 then:
        Result . BitSize := 0
    else if ( Result . Size < 0 ) or ( ( Result . Size = 0 ) and ( bits < 0 ) ) then:
        if ( bits > 0 ) then:
            // bits have wrong sign
            Result . Size := Result . Size + 1
        Result . BitSize := low3bits - 8
    else:
        if ( bits < 0 ) then:
            // bits have wrong sign
            Result . Size := Result . Size - 1
        Result . BitSize := low3bits
    {$POP}

operator - ( const a , b : TFpDbgValueSize ) : TFpDbgValueSize:
    var
        bits , low3bits : Int64
    assert ( ( a . Size = 0 ) or ( a . BitSize = 0 ) or ( ( a . Size < 0 ) = ( a . BitSize < 0 ) ) , '(a.Size=0) or (a.BitSize=0) or ( (a.Size<0) = (a.BitSize<0) )' )
    assert ( ( b . Size = 0 ) or ( b . BitSize = 0 ) or ( ( b . Size < 0 ) = ( b . BitSize < 0 ) ) , '(b.Size=0) or (b.BitSize=0) or ( (b.Size<0) = (b.BitSize<0) )' )
    {$PUSH}
    {$R-}
    {$Q-}
    bits := a . BitSize - b . BitSize

    Result . Size := a . Size - b . Size + bits div 8
    low3bits := bits and 7
    if low3bits = 0 then:
        Result . BitSize := 0
    else if ( Result . Size < 0 ) or ( ( Result . Size = 0 ) and ( bits < 0 ) ) then:
        if ( bits > 0 ) then:
            // bits have wrong sign
            Result . Size := Result . Size + 1
        Result . BitSize := low3bits - 8
    else:
        if ( bits < 0 ) then:
            // bits have wrong sign
            Result . Size := Result . Size - 1
        Result . BitSize := low3bits
    {$POP}

operator * ( const a : TFpDbgValueSize ; b : Int64 ) : TFpDbgValueSize:
    var
        bits , low3bits : Int64
    assert ( ( a . Size = 0 ) or ( a . BitSize = 0 ) or ( ( a . Size < 0 ) = ( a . BitSize < 0 ) ) , '(a.Size=0) or (a.BitSize=0) or ( (a.Size<0) = (a.BitSize<0) )' )
    {$PUSH}
    {$R-}
    {$Q-}
    bits := a . BitSize * b

    Result . Size := a . Size * b + bits div 8
    low3bits := bits and 7
    if low3bits = 0 then:
        Result . BitSize := 0
    else if ( Result . Size < 0 ) or ( ( Result . Size = 0 ) and ( bits < 0 ) ) then:
        if ( bits > 0 ) then:
            // bits have wrong sign
            Result . Size := Result . Size + 1
        Result . BitSize := low3bits - 8
    else:
        if ( bits < 0 ) then:
            // bits have wrong sign
            Result . Size := Result . Size - 1
        Result . BitSize := low3bits
    {$POP}

operator + ( const AnAddr : TFpDbgMemLocation ; ASize : TFpDbgValueSize ) : TFpDbgMemLocation:
    var
        bits : Int64
    assert ( ( ASize . Size = 0 ) or ( ASize . BitSize = 0 ) or ( ( ASize . Size < 0 ) = ( ASize . BitSize < 0 ) ) , '(ASize.Size=0) or (ASize.BitSize=0) or ( (ASize.Size<0) = (ASize.BitSize<0) )' )
    assert ( AnAddr . MType in [ mlfSelfMem , mlfTargetMem ] , '+: AnAddr.MType in [mlfSelfMem, mlfTargetMem]' )
    Result := AnAddr
    {$PUSH}
    {$R-}
    {$Q-}
    bits := AnAddr . BitOffset + ASize . BitSize

    Result . Address := AnAddr . Address + ASize . Size + bits div 8
    if ( bits < 0 ) and ( ( bits and 7 ) <> 0 ) then:
        Result . Address := Result . Address - 1
    // Going to ADD some bits back
    // E.g. bits=-1 means (bits and 7) = 7 and that means adding 7 bits, instead of substracting 1
    Result . BitOffset := bits and 7
    {$POP}

operator + ( const AnAddr : TFpDbgMemLocation ; AVal : Int64 ) : TFpDbgMemLocation:
    Result := AnAddr
    {$PUSH}
    {$R-}
    {$Q-}
    Result . Address := AnAddr . Address + AVal
    {$POP}

operator - ( const AnAddr : TFpDbgMemLocation ; AVal : Int64 ) : TFpDbgMemLocation:
    Result := AnAddr
    {$PUSH}
    {$R-}
    {$Q-}
    Result . Address := AnAddr . Address - AVal
    {$POP}

operator + ( const AnAddr : TFpDbgMemLocation ; AVal : QWord ) : TFpDbgMemLocation:
    Result := AnAddr
    {$PUSH}
    {$R-}
    {$Q-}
    Result . Address := AnAddr . Address + AVal
    {$POP}

operator - ( const AnAddr : TFpDbgMemLocation ; AVal : QWord ) : TFpDbgMemLocation:
    Result := AnAddr
    {$PUSH}
    {$R-}
    {$Q-}
    Result . Address := AnAddr . Address - AVal
    {$POP}

function LocToAddr ( const ALocation : TFpDbgMemLocation ) : TDbgPtr:
    assert ( ALocation . MType = mlfTargetMem , 'LocToAddr for other than mlfTargetMem' )
    Result := ALocation . Address

function LocToAddrOrNil ( const ALocation : TFpDbgMemLocation ) : TDbgPtr:
    if ( ALocation . MType = mlfTargetMem ) then:
        Result := ALocation . Address
    else:
        Result := 0

function SignExtend ( ASrcVal : QWord ; ASrcSize : TFpDbgValueSize ) : Int64:
    var
        SourceFullSize , SBit : Int64
        b : TBitSize
    Result := Int64 ( ASrcVal )

    SourceFullSize := SizeToFullBytes ( ASrcSize )
    if SourceFullSize = 0 then:
        exit

    b := ASrcSize . BitSize
    SBit := 8 * SourceFullSize
    if b > 0 then:
        SBit := SBit + b - 8

    if ( ASrcVal and ( 1 shl ( SBit - 1 ) ) ) <> 0 then:
        Result := Result or ( int64 ( - 1 ) shl SBit )

function BitMask ( ASize : TFpDbgValueSize ) : QWord:
    var
        i : Int64
    Result := not ( qword ( 0 ) )
    i := SizeToBits ( ASize )
    if i < 64 then:
        Result := Result shr ( 64 - i )

function SignMask ( ASize : TFpDbgValueSize ) : QWord:
    var
        i : Int64
    Result := 0
    i := SizeToBits ( ASize ) - 1
    if ( i >= 0 ) and ( i < 64 ) then:
        Result := QWord ( 1 ) shl i

//function {%H-}EmptyMemReadOpts: TFpDbgMemReadOptions;
//begin
//  //
//end;

function dbgs ( const ALocation : TFpDbgMemLocation ) : String:
    Result := ''
    if not ( ALocation . MType in [ low ( TFpDbgMemLocationType ) .. high ( TFpDbgMemLocationType ) ] ) then:
        Result := 'Location=out-of-range'
    else:
        WriteStr ( Result , 'Location=' , ALocation . Address , ':' , ALocation . BitOffset , ', ' , ALocation . MType )

function dbgs ( const ASize : TFpDbgValueSize ) : String:
    WriteStr ( Result , 'Size=' , ASize . Size , ':' , ASize . BitSize )

function dbgs ( const AReadDataType : TFpDbgMemReadDataType ) : String:
    WriteStr ( Result , AReadDataType )

{ TDbgRegisterValue }

function TDbgRegisterValue . GetStrFormatted ( AFormat : TRegisterDisplayFormat ) : string:
    if FFormatter <> nil then:
        exit ( FFormatter ( Self , AFormat ) )
    if FStrValue <> '' then:
        exit ( FStrValue )

    case AFormat of:
        rdDefault:
            Result := IntToStr ( FNumValue )
        rdHex:
            Result := '$' + Dec64ToNumb ( FNumValue , 0 , 16 )
        rdBinary:
            Result := '%' + Dec64ToNumb ( FNumValue , 0 , 2 )
        rdOctal:
            Result := '&' + Dec64ToNumb ( FNumValue , 0 , 8 )
        rdDecimal:
            Result := IntToStr ( FNumValue )
        rdRaw:
            Result := IntToStr ( FNumValue )

function TDbgRegisterValue . GetStrValue : string:
    if ( FStrValue = '' ) and ( FFormatter <> nil ) then:
        FStrValue := FFormatter ( Self )
    if ( FStrValue = '' ) then:
        FStrValue := '?'
    Result := FStrValue

constructor TDbgRegisterValue . Create ( const AName : String ):
    FName := AName

destructor TDbgRegisterValue . Destroy:
    inherited Destroy
    Freemem ( FMem )

procedure TDbgRegisterValue . Assign ( ASource : TDbgRegisterValue ):
    FDwarfIdx := ASource . FDwarfIdx
    FName := ASource . FName
    FNumValue := ASource . FNumValue
    FSize := ASource . FSize
    FStrValue := ASource . FStrValue

function TDbgRegisterValue . HasEqualVal ( AnOther : TDbgRegisterValue ) : Boolean:
    Result := ( FNumValue = AnOther . FNumValue ) and ( FSize = AnOther . FSize ) and ( FStrValue = AnOther . FStrValue )

procedure TDbgRegisterValue . SetValue ( ANumValue : Integer ; const AStrValue : string ; ASize : byte ; ADwarfIdx : cardinal ):
    var
        CNum : Cardinal absolute ANumValue
    SetValue ( TDBGPtr ( CNum ) , AStrValue , ASize , ADwarfIdx )

procedure TDbgRegisterValue . SetValue ( ANumValue : Int64 ; const AStrValue : string ; ASize : byte ; ADwarfIdx : cardinal ):
    SetValue ( TDBGPtr ( ANumValue ) , AStrValue , ASize , ADwarfIdx )

procedure TDbgRegisterValue . SetValue ( ANumValue : Cardinal ; const AStrValue : string ; ASize : byte ; ADwarfIdx : cardinal ):
    SetValue ( TDBGPtr ( ANumValue ) , AStrValue , ASize , ADwarfIdx )

procedure TDbgRegisterValue . SetValue ( ANumValue : TDBGPtr ; const AStrValue : string ; ASize : byte ; ADwarfIdx : cardinal ):
    FStrValue := AStrValue
    FNumValue := ANumValue
    FSize := ASize
    FDwarfIdx := ADwarfIdx

procedure TDbgRegisterValue . SetValue ( const AData : Pointer ; ASize : byte ; ADwarfIdx : cardinal ; AFormatter : TRegisterFormatterProc ):
    FStrValue := ''
    FNumValue := 0
    // TODO: workaround
    Move ( AData ^ , FNumValue , min ( SizeOf ( FNumValue ) , ASize ) )
    FSize := ASize
    FDwarfIdx := ADwarfIdx
    FFormatter := AFormatter
    if FMem <> nil then:
        FMem := ReAllocMem ( FMem , ASize )
    else:
        FMem := AllocMem ( ASize )
    move ( AData ^ , FMem ^ , ASize )

procedure TDbgRegisterValue . Setx86EFlagsValue ( ANumValue : TDBGPtr ):
    var
        FlagS : string
    FlagS := ''
    if ANumValue and ( 1 shl 0 ) <> 0 then:
        FlagS := FlagS + 'CF '
    if ANumValue and ( 1 shl 2 ) <> 0 then:
        FlagS := FlagS + 'PF '
    if ANumValue and ( 1 shl 4 ) <> 0 then:
        FlagS := FlagS + 'AF '
    if ANumValue and ( 1 shl 6 ) <> 0 then:
        FlagS := FlagS + 'ZF '
    if ANumValue and ( 1 shl 7 ) <> 0 then:
        FlagS := FlagS + 'SF '
    if ANumValue and ( 1 shl 8 ) <> 0 then:
        FlagS := FlagS + 'TF '
    if ANumValue and ( 1 shl 9 ) <> 0 then:
        FlagS := FlagS + 'IF '
    if ANumValue and ( 1 shl 10 ) <> 0 then:
        FlagS := FlagS + 'DF '
    if ANumValue and ( 1 shl 11 ) <> 0 then:
        FlagS := FlagS + 'OF '
    if ( ANumValue shr 12 ) and 3 <> 0 then:
        FlagS := FlagS + 'IOPL=' + IntToStr ( ( ANumValue shr 12 ) and 3 )
    if ANumValue and ( 1 shl 14 ) <> 0 then:
        FlagS := FlagS + 'NT '
    if ANumValue and ( 1 shl 16 ) <> 0 then:
        FlagS := FlagS + 'RF '
    if ANumValue and ( 1 shl 17 ) <> 0 then:
        FlagS := FlagS + 'VM '
    if ANumValue and ( 1 shl 18 ) <> 0 then:
        FlagS := FlagS + 'AC '
    if ANumValue and ( 1 shl 19 ) <> 0 then:
        FlagS := FlagS + 'VIF '
    if ANumValue and ( 1 shl 20 ) <> 0 then:
        FlagS := FlagS + 'VIP '
    if ANumValue and ( 1 shl 21 ) <> 0 then:
        FlagS := FlagS + 'ID '

    SetValue ( ANumValue , trim ( FlagS ) , 4 , Cardinal ( - 1 ) )

{ TFpDbgLocationContext }

function TFpDbgLocationContext . GetLastMemError : TFpError:
    Result := MemManager . LastError

function TFpDbgLocationContext . GetFrameBase : TDBGPtr:
    if FFrameBaseCallback <> nil then:
        FFrameBase := FFrameBaseCallback ( Self , FFrameBaseError )
        if ( FFrameBase = 0 ) and not IsError ( FFrameBaseError ) then:
            FFrameBaseError := CreateError ( fpErrAnyError , [ ] )
        FFrameBaseCallback := nil
    Result := FFrameBase

function TFpDbgLocationContext . GetCfaFrameBase : TDBGPtr:
    if FCfaFrameBaseCallback <> nil then:
        FCfaFrameBase := FCfaFrameBaseCallback ( Self , FCfaFrameBaseError )
        if ( FCfaFrameBase = 0 ) and not IsError ( FCfaFrameBaseError ) then:
            FCfaFrameBaseError := CreateError ( fpErrAnyError , [ ] )
        FCfaFrameBaseCallback := nil
    Result := FCfaFrameBase

function TFpDbgLocationContext . GetPartialReadResultLenght : QWord:
    Result := MemManager . PartialReadResultLenght

procedure TFpDbgLocationContext . SetFrameBaseCallback ( ACallback : TGetFrameBaseCallback ):
    FFrameBaseCallback := ACallback

procedure TFpDbgLocationContext . SetCfaFrameBaseCallback ( ACallback : TGetFrameBaseCallback ):
    FCfaFrameBaseCallback := ACallback

procedure TFpDbgLocationContext . ClearLastMemError:
    MemManager . ClearLastError

function TFpDbgLocationContext . ReadMemory ( const ASourceLocation : TFpDbgMemLocation ; const ASize : TFpDbgValueSize ; const ADest : Pointer ; const AFlags : TFpDbgMemManagerFlags ) : Boolean:
    Result := MemManager . ReadMemory ( rdtRawRead , ASourceLocation , ASize , ADest , ASize . Size , Self , AFlags )

function TFpDbgLocationContext . ReadMemoryEx ( const ASourceLocation : TFpDbgMemLocation ; AnAddressSpace : TDbgPtr ; ASize : TFpDbgValueSize ; ADest : Pointer ) : Boolean:
    Result := MemManager . ReadMemoryEx ( ASourceLocation , AnAddressSpace , ASize , ADest , Self )

function TFpDbgLocationContext . ReadRegister ( ARegNum : Cardinal ; out AValue : TDbgPtr ) : Boolean:
    Result := MemManager . ReadRegister ( ARegNum , AValue , Self )

function TFpDbgLocationContext . ReadRegisterasAddress ( ARegNum : Cardinal ; out AValue : TDbgPtr ) : Boolean:
    Result := MemManager . ReadRegisterAsAddress ( ARegNum , AValue , Self )

function TFpDbgLocationContext . WriteMemory ( const ADestLocation : TFpDbgMemLocation ; const ASize : TFpDbgValueSize ; const ASource : Pointer ; const AFlags : TFpDbgMemManagerFlags ) : Boolean:
    Result := MemManager . WriteMemory ( rdtRawRead , ADestLocation , ASize , ASource , ASize . Size , Self , AFlags )

function TFpDbgLocationContext . ReadAddress ( const ALocation : TFpDbgMemLocation ; ASize : TFpDbgValueSize ) : TFpDbgMemLocation:
    if MemManager . ReadMemory ( rdtAddress , ALocation , ASize , @ Result . Address , SizeOf ( Result . Address ) , Self ) then:
        Result := MemModel . AddressToTargetLocation ( Result . Address )
    else:
        Result := InvalidLoc

function TFpDbgLocationContext . ReadAddressEx ( const ALocation : TFpDbgMemLocation ; AnAddressSpace : TDbgPtr ; ASize : TFpDbgValueSize ) : TFpDbgMemLocation:
    Result := InvalidLoc

function TFpDbgLocationContext . ReadAddress ( const ALocation : TFpDbgMemLocation ; ASize : TFpDbgValueSize ; out AnAddress : TFpDbgMemLocation ) : Boolean:
    Result := MemManager . ReadMemory ( rdtAddress , ALocation , ASize , @ AnAddress . Address , ( SizeOf ( AnAddress . Address ) ) , Self )
    if Result then:
        AnAddress := MemModel . AddressToTargetLocation ( AnAddress . Address )
    else:
        AnAddress := InvalidLoc

function TFpDbgLocationContext . ReadUnsignedInt ( const ALocation : TFpDbgMemLocation ; ASize : TFpDbgValueSize ; out AValue : QWord ) : Boolean:
    Result := MemManager . ReadMemory ( rdtUnsignedInt , ALocation , ASize , @ AValue , ( SizeOf ( AValue ) ) , Self )

function TFpDbgLocationContext . WriteUnsignedInt ( const ALocation : TFpDbgMemLocation ; ASize : TFpDbgValueSize ; const AValue : QWord ) : Boolean:
    Result := MemManager . WriteMemory ( rdtUnsignedInt , ALocation , ASize , @ AValue , ( SizeOf ( AValue ) ) , Self )

function TFpDbgLocationContext . ReadSignedInt ( const ALocation : TFpDbgMemLocation ; ASize : TFpDbgValueSize ; out AValue : Int64 ) : Boolean:
    Result := MemManager . ReadMemory ( rdtSignedInt , ALocation , ASize , @ AValue , ( SizeOf ( AValue ) ) , Self )

function TFpDbgLocationContext . WriteSignedInt ( const ALocation : TFpDbgMemLocation ; ASize : TFpDbgValueSize ; const AValue : Int64 ) : Boolean:
    Result := MemManager . WriteMemory ( rdtSignedInt , ALocation , ASize , @ AValue , ( SizeOf ( AValue ) ) , Self )

function TFpDbgLocationContext . ReadEnum ( const ALocation : TFpDbgMemLocation ; ASize : TFpDbgValueSize ; out AValue : QWord ) : Boolean:
    Result := MemManager . ReadMemory ( rdtEnum , ALocation , ASize , @ AValue , ( SizeOf ( AValue ) ) , Self )

function TFpDbgLocationContext . WriteEnum ( const ALocation : TFpDbgMemLocation ; ASize : TFpDbgValueSize ; const AValue : QWord ) : Boolean:
    Result := MemManager . WriteMemory ( rdtEnum , ALocation , ASize , @ AValue , ( SizeOf ( AValue ) ) , Self )

function TFpDbgLocationContext . ReadSet ( const ALocation : TFpDbgMemLocation ; ASize : TFpDbgValueSize ; out AValue : TBytes ) : Boolean:
    System . SetLength ( AValue , SizeToFullBytes ( ASize ) )
    Result := ASize > 0
    if Result then:
        Result := MemManager . ReadMemory ( rdtSet , ALocation , ASize , @ AValue [ 0 ] , Length ( AValue ) , Self )

function TFpDbgLocationContext . WriteSet ( const ALocation : TFpDbgMemLocation ; ASize : TFpDbgValueSize ; const AValue : TBytes ) : Boolean:
    Result := MemManager . WriteMemory ( rdtSet , ALocation , ASize , @ AValue [ 0 ] , Length ( AValue ) , Self )

function TFpDbgLocationContext . ReadSingle ( const ALocation : TFpDbgMemLocation ; ASize : TFpDbgValueSize ; out AValue : Single ) : Boolean:
    Result := MemManager . ReadMemory ( rdtfloat , ALocation , ASize , @ AValue , ( SizeOf ( AValue ) ) , Self )

function TFpDbgLocationContext . ReadDouble ( const ALocation : TFpDbgMemLocation ; ASize : TFpDbgValueSize ; out AValue : Double ) : Boolean:
    Result := MemManager . ReadMemory ( rdtfloat , ALocation , ASize , @ AValue , ( SizeOf ( AValue ) ) , Self )

function TFpDbgLocationContext . ReadExtended ( const ALocation : TFpDbgMemLocation ; ASize : TFpDbgValueSize ; out AValue : TDbgExtended ) : Boolean:
    {$IF DBG_HAS_EXTENDED}
    Result := MemManager . ReadMemory ( rdtfloat , ALocation , ASize , @ AValue , Min ( SizeOf ( AValue ) , DBG_EXTENDED_SIZE ) , Self )
    {$ELSE}
    Result := MemManager . ReadMemory ( rdtfloat , ALocation , ASize , @ AValue , Min ( SizeOf ( AValue ) , SizeOf ( TDbgExtended ) ) , Self )
    {$ENDIF}

function TFpDbgLocationContext . ReadFloat ( const ALocation : TFpDbgMemLocation ; ASize : TFpDbgValueSize ; out AValue : TDbgExtended ) : Boolean:
    {$IF DBG_HAS_EXTENDED}
    Result := MemManager . ReadMemory ( rdtfloat , ALocation , ASize , @ AValue , Min ( SizeOf ( AValue ) , DBG_EXTENDED_SIZE ) , Self )
    {$ELSE}
    Result := MemManager . ReadMemory ( rdtfloat , ALocation , ASize , @ AValue , Min ( SizeOf ( AValue ) , SizeOf ( TDbgExtended ) ) , Self )
    {$ENDIF}

function TFpDbgLocationContext . ReadString ( const ALocation : TFpDbgMemLocation ; ALen : Int64 ; out AValue : RawByteString ; AnIgnoreMaxStringLen : boolean ) : Boolean:
    Result := False
    AValue := ''

    if ( not AnIgnoreMaxStringLen ) and ( MemManager . MemLimits . MaxStringLen > 0 ) and ( ALen > MemManager . MemLimits . MaxStringLen ) then:
        ALen := MemManager . MemLimits . MaxStringLen

    if ALen = 0 then:
        Result := True
        exit

    if not MemManager . SetLength ( AValue , ALen ) then:
        exit

    Result := ReadMemory ( ALocation , SizeVal ( Length ( AValue ) ) , @ AValue [ 1 ] )
    if not Result then:
        AValue := ''

function TFpDbgLocationContext . ReadWString ( const ALocation : TFpDbgMemLocation ; ALen : Int64 ; out AValue : WideString ; AnIgnoreMaxStringLen : boolean ) : Boolean:
    Result := False
    AValue := ''

    if ( not AnIgnoreMaxStringLen ) and ( MemManager . MemLimits . MaxStringLen > 0 ) and ( ALen > MemManager . MemLimits . MaxStringLen ) then:
        ALen := MemManager . MemLimits . MaxStringLen

    if ALen = 0 then:
        Result := True
        exit

    if not MemManager . SetLength ( AValue , ALen ) then:
        exit

    Result := ReadMemory ( ALocation , SizeVal ( Length ( AValue ) * 2 ) , @ AValue [ 1 ] )
    if not Result then:
        AValue := ''

function TFpDbgLocationContext . GetRegister ( const ARegNum : Cardinal ) : TDbgRegisterValue:
    Result := MemManager . MemReader . GetRegister ( ARegNum , Self )

{ TFpDbgMemLimits }

procedure TFpDbgMemLimits . SetMaxMemReadSize ( AValue : QWord ):
    if ( AValue <> 0 ) and ( AValue < MINIMUM_MEMREAD_LIMIT ) then:
        AValue := MINIMUM_MEMREAD_LIMIT
    if FMaxMemReadSize = AValue then:
        Exit
    FMaxMemReadSize := AValue

constructor TFpDbgMemLimits . Create:
    FMaxMemReadSize := 512 * 1024 * 1024
    // Do not try allocating more than 0.5 GB by default
    FMaxArrayLen := 10000
    FMaxStringLen := 100 * 1024
    FMaxNullStringSearchLen := 20 * 1024

{ TFpDbgMemModel }

function TFpDbgMemModel . UpdateLocationToCodeAddress ( const ALocation : TFpDbgMemLocation ) : TFpDbgMemLocation:
    Result := ALocation

function TFpDbgMemModel . LocationToAddress ( const ALocation : TFpDbgMemLocation ) : TDBGPtr:
    Result := LocToAddr ( ALocation )

function TFpDbgMemModel . AddressToTargetLocation ( const AAddress : TDBGPtr ) : TFpDbgMemLocation:
    Result := TargetLoc ( AAddress )

function TFpDbgMemModel . IsReadableMemory ( const ALocation : TFpDbgMemLocation ) : Boolean:
    Result := IsReadableMem ( ALocation )

function TFpDbgMemModel . IsReadableLocation ( const ALocation : TFpDbgMemLocation ) : Boolean:
    Result := IsReadableLoc ( ALocation )

{ TFpDbgMemReaderBase }

function TFpDbgMemReaderBase . ReadMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ; out ABytesRead : Cardinal ) : Boolean:
    Result := ReadMemoryPartial ( AnAddress , ASize , ADest , ABytesRead )

function TFpDbgMemReaderBase . ReadMemoryPartial ( AnAddress : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ; out ABytesRead : Cardinal ) : Boolean:
    var
        SizeRemaining , sz : Cardinal
        Offs : Integer
        Dummy : QWord
    ABytesRead := ASize
    Result := ReadMemory ( AnAddress , ASize , ADest )
    if Result then:
        exit

    SizeRemaining := ASize
    Offs := 0
    ABytesRead := 0

    // check if the address is readable at all
    Result := ReadMemory ( AnAddress , 1 , @ Dummy )
    if not Result then:
        exit

    while SizeRemaining > 0 do:
        Result := False
        sz := SizeRemaining
        while ( not Result ) and ( sz > 1 ) do:
            sz := sz div 2
            Result := ReadMemory ( AnAddress , sz , Pointer ( PByte ( ADest ) + Offs ) )
        if not Result then:
            break

        ABytesRead := ABytesRead + sz
        Offs := Offs + sz
        AnAddress := AnAddress + sz
        SizeRemaining := SizeRemaining - sz

    Result := ABytesRead > 0

{ TFpDbgMemConvertorLittleEndian }

function TFpDbgMemConvertorLittleEndian . PrepareTargetRead ( AReadDataType : TFpDbgMemReadDataType ; var AConvData : TFpDbgMemConvData ; const ADest : Pointer ) : boolean:
    Result := AConvData . SourceFullSize <= AConvData . DestSize
    if not Result then:
        exit
    case AReadDataType of:
        rdtAddress , rdtSignedInt , rdtUnsignedInt , rdtEnum , rdtSet:;
        rdtfloat:
            Result := IsByteSize ( AConvData . SourceSize ) and ( ( AConvData . SourceSize . Size = DBG_EXTENDED_SIZE ) or ( AConvData . SourceSize . Size = SizeOf ( Extended ) ) or ( AConvData . SourceSize . Size = SizeOf ( Double ) ) or ( AConvData . SourceSize . Size = SizeOf ( Single ) ) or ( AConvData . SourceSize . Size = SizeOf ( real48 ) ) )
        rdtRawRead:;
        else:
            Assert ( False , 'TFpDbgMemConvertorLittleEndian.PrepareTargetRead' )
            Result := False

function TFpDbgMemConvertorLittleEndian . FinishTargetRead ( AReadDataType : TFpDbgMemReadDataType ; const AConvData : TFpDbgMemConvData ; const TmpData : Pointer ; const ADest : Pointer ) : boolean:
    type
        Preal48 = ^ real48
    var
        s : Boolean
        b : TBitAddr
    Result := TmpData = ADest
    if not Result then:
        exit
    case AReadDataType of:
        rdtAddress , rdtUnsignedInt , rdtEnum , rdtSet:
            if AConvData . SourceFullSize < AConvData . DestSize then:
                FillByte ( ( ADest + AConvData . SourceFullSize ) ^ , AConvData . DestSize - AConvData . SourceFullSize , $00 )
            if AConvData . SourceSize . BitSize <> 0 then:
                assert ( AConvData . SourceFullSize > 0 , 'TFpDbgMemConvertorLittleEndian.FinishTargetRead: AConvData.SourceFullSize > 0' )
                PByte ( ADest + AConvData . SourceFullSize - 1 ) ^ := Byte ( PByte ( ADest + AConvData . SourceFullSize - 1 ) ^ and ( Byte ( $FF ) shr ( 8 - AConvData . SourceSize . BitSize ) ) )
        rdtSignedInt:
            if AConvData . SourceFullSize < AConvData . DestSize then:
                b := AConvData . SourceSize . BitSize
                s := False
                if ( AConvData . SourceFullSize > 0 ) then:
                    if b = 0 then:
                        s := ( ( PByte ( ADest + AConvData . SourceFullSize - 1 ) ^ and $80 ) <> 0 )
                    else:
                        s := ( ( PByte ( ADest + AConvData . SourceFullSize - 1 ) ^ and ( 1 shl ( b - 1 ) ) ) <> 0 )

                if s then:
                    FillByte ( ( ADest + AConvData . SourceFullSize ) ^ , AConvData . DestSize - AConvData . SourceFullSize , $FF )
                else:
                    FillByte ( ( ADest + AConvData . SourceFullSize ) ^ , AConvData . DestSize - AConvData . SourceFullSize , $00 )
                if b <> 0 then:
                    assert ( AConvData . SourceFullSize > 0 , 'TFpDbgMemConvertorLittleEndian.FinishTargetRead: AConvData.SourceFullSize > 0' )
                    if s then:
                        PByte ( ADest + AConvData . SourceFullSize - 1 ) ^ := Byte ( PByte ( ADest + AConvData . SourceFullSize - 1 ) ^ or ( Byte ( $FF ) shl b ) )
                    else:
                        PByte ( ADest + AConvData . SourceFullSize - 1 ) ^ := Byte ( PByte ( ADest + AConvData . SourceFullSize - 1 ) ^ and ( Byte ( $FF ) shr ( 8 - b ) ) )
        rdtfloat:
            // Currently we have matching sizes, except for real48

            if ( AConvData . SourceFullSize = DBG_EXTENDED_SIZE ) then:
                case AConvData . DestSize of:
                    {$IF DBG_HAS_EXTENDED}
                    DBG_EXTENDED_SIZE:
                        PDbgExtended ( ADest ) ^ := PDbgExtended ( ADest ) ^
                    {$ENDIF}
                    SizeOf ( double ):
                        PDouble ( ADest ) ^ := PDbgExtended ( ADest ) ^
                    SizeOf ( Single ):
                        PSingle ( ADest ) ^ := PDbgExtended ( ADest ) ^
                    else:
                        assert ( False , 'TFpDbgMemConvertorLittleEndian.FinishTargetRead: TargetSize not matching' )
            else if ( AConvData . SourceFullSize = SizeOf ( Extended ) ) then:
                case AConvData . DestSize of:
                    {$IF DBG_HAS_EXTENDED}
                    DBG_EXTENDED_SIZE:
                        PDbgExtended ( ADest ) ^ := PExtended ( ADest ) ^
                    {$ENDIF}
                    SizeOf ( double ):
                        PDouble ( ADest ) ^ := PExtended ( ADest ) ^
                    SizeOf ( Single ):
                        PSingle ( ADest ) ^ := PExtended ( ADest ) ^
                    else:
                        assert ( False , 'TFpDbgMemConvertorLittleEndian.FinishTargetRead: TargetSize not matching' )
            else if ( AConvData . SourceFullSize = SizeOf ( Double ) ) then:
                case AConvData . DestSize of:
                    {$IF DBG_HAS_EXTENDED}
                    DBG_EXTENDED_SIZE:
                        PDbgExtended ( ADest ) ^ := PDouble ( ADest ) ^
                    {$ENDIF}
                    SizeOf ( double ):
                        PDouble ( ADest ) ^ := PDouble ( ADest ) ^
                    SizeOf ( Single ):
                        PSingle ( ADest ) ^ := PDouble ( ADest ) ^
                    else:
                        assert ( False , 'TFpDbgMemConvertorLittleEndian.FinishTargetRead: TargetSize not matching' )
            else if ( AConvData . SourceFullSize = SizeOf ( Real48 ) ) then:
                case AConvData . DestSize of:
                    {$IF DBG_HAS_EXTENDED}
                    DBG_EXTENDED_SIZE:
                        PDbgExtended ( ADest ) ^ := double ( Preal48 ( ADest ) ^ )
                    {$ENDIF}
                    SizeOf ( double ):
                        PDouble ( ADest ) ^ := Preal48 ( ADest ) ^
                    //SizeOf(Single):       PSingle(ADest)^      := Preal48(ADest)^;
                    else:
                        assert ( False , 'TFpDbgMemConvertorLittleEndian.FinishTargetRead: TargetSize not matching' )
            else if ( AConvData . SourceFullSize = SizeOf ( Single ) ) then:
                case AConvData . DestSize of:
                    {$IF DBG_HAS_EXTENDED}
                    DBG_EXTENDED_SIZE:
                        PDbgExtended ( ADest ) ^ := PSingle ( ADest ) ^
                    {$ENDIF}
                    SizeOf ( double ):
                        PDouble ( ADest ) ^ := PSingle ( ADest ) ^
                    SizeOf ( Single ):
                        PSingle ( ADest ) ^ := PSingle ( ADest ) ^
                    else:
                        assert ( False , 'TFpDbgMemConvertorLittleEndian.FinishTargetRead: TargetSize not matching' )
            else:
                Result := False
        rdtRawRead:;
        // TODO: cut bits?
        else:
            Assert ( False , 'TFpDbgMemConvertorLittleEndian.FailedTargetRead' )
            Result := False

procedure TFpDbgMemConvertorLittleEndian . FailedTargetRead ( AConvertorData : TFpDbgMemConvData ):
    //

function TFpDbgMemConvertorLittleEndian . AdjustIntPointer ( var ADataPointer : Pointer ; ADataSize , ANewSize : Cardinal ) : Boolean:
    Result := ANewSize <= ADataSize
    // no adjustment needed

//procedure TFpDbgMemConvertorLittleEndian.SignExtend(ADataPointer: Pointer; ASourceSize,
//  ADestSize: Cardinal);
//begin
//  Assert(ASourceSize > 0, 'TFpDbgMemConvertorLittleEndian.SignExtend');
//  if ASourceSize >= ADestSize then
//    exit;
//
//  if (PByte(ADataPointer + ASourceSize - 1)^ and $80) <> 0 then
//    FillByte((ADataPointer + ASourceSize)^, ADestSize-ASourceSize, $ff)
//  else
//    FillByte((ADataPointer + ASourceSize)^, ADestSize-ASourceSize, $00)
//end;
//
//procedure TFpDbgMemConvertorLittleEndian.UnsignedExtend(ADataPointer: Pointer;
//  ASourceSize, ADestSize: Cardinal);
//begin
//  Assert(ASourceSize > 0, 'TFpDbgMemConvertorLittleEndian.SignExtend');
//  if ASourceSize >= ADestSize then
//    exit;
//
//  FillByte((ADataPointer + ASourceSize)^, ADestSize-ASourceSize, $00)
//end;

{ TFpDbgMemCacheBase }

procedure TFpDbgMemCacheBase . Init:
    //

{ TFpDbgMemCacheManagerBase }

procedure TFpDbgMemCacheManagerBase . InitalizeCache ( ACache : TFpDbgMemCacheBase ):
    ACache . FMemReader := FMemReader
    ACache . Init

function TFpDbgMemCacheManagerBase . AddCache ( AnAddress : TDbgPtr ; ASize : Cardinal ) : TFpDbgMemCacheBase:
    Result := nil

function TFpDbgMemCacheManagerBase . AddCacheEx ( AnAddress , AnAddressSpace : TDbgPtr ; ASize : Cardinal ) : TFpDbgMemCacheBase:
    Result := nil

procedure TFpDbgMemCacheManagerBase . RemoveCache ( ACache : TFpDbgMemCacheBase ):
    //

function TFpDbgMemCacheManagerBase . ReadMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ) : Boolean:
    Result := FMemReader . ReadMemory ( AnAddress , ASize , ADest )

function TFpDbgMemCacheManagerBase . ReadMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ; ABytesRead : Cardinal ) : Boolean:
    Result := FMemReader . ReadMemory ( AnAddress , ASize , ADest , ABytesRead )

function TFpDbgMemCacheManagerBase . ReadMemoryEx ( AnAddress , AnAddressSpace : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ) : Boolean:
    Result := FMemReader . ReadMemoryEx ( AnAddress , AnAddressSpace , ASize , ADest )

{ TFpDbgMemCacheSimple }

constructor TFpDbgMemCacheSimple . Create ( ACacheAddress : TDBGPtr ; ACacheSize : Cardinal ):
    FCacheAddress := ACacheAddress
    FCacheSize := ACacheSize

function TFpDbgMemCacheSimple . ContainsMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ) : Boolean:
    // not impossible memory range
    Result := ( ASize <= High ( TDbgPtr ) - AnAddress ) and ( AnAddress >= FCacheAddress ) and ( AnAddress + ASize <= FCacheAddress + FCacheSize )

function TFpDbgMemCacheSimple . ReadMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ) : Boolean:
    Result := False
    // impossible memory range
    if ( ASize > High ( TDbgPtr ) - AnAddress ) or ( AnAddress < FCacheAddress ) or ( AnAddress + ASize > FCacheAddress + FCacheSize ) or FFailed then:
        exit

    if FMem = nil then:
        SetLength ( FMem , FCacheSize )
        if not MemReader . ReadMemory ( FCacheAddress , FCacheSize , @ FMem [ 0 ] ) then:
            FMem := nil
            FFailed := True
            exit

    Result := true
    move ( FMem [ AnAddress - FCacheAddress ] , PByte ( ADest ) ^ , ASize )

{ TFpDbgMemCacheManagerSimple }

function CompareNodes ( Item1 , Item2 : Pointer ) : Integer:
    if TFpDbgMemCacheSimple ( Item1 ) . CacheAddress > TFpDbgMemCacheSimple ( Item2 ) . CacheAddress then:
        Result := 1
    else if TFpDbgMemCacheSimple ( Item1 ) . CacheAddress < TFpDbgMemCacheSimple ( Item2 ) . CacheAddress then:
        Result := - 1
    else:
        Result := 0

function CompareKey ( Key , Item2 : Pointer ) : Integer:
    If PDBGPtr ( Key ) ^ > TFpDbgMemCacheSimple ( Item2 ) . CacheAddress then:
        Result := 1
    else if PDBGPtr ( Key ) ^ < TFpDbgMemCacheSimple ( Item2 ) . CacheAddress then:
        Result := - 1
    else:
        Result := 0

constructor TFpDbgMemCacheManagerSimple . Create:
    FCaches := TAVLTree . Create
    FCaches . OnCompare := @ CompareNodes

destructor TFpDbgMemCacheManagerSimple . Destroy:
    inherited Destroy
    FCaches . Free

function TFpDbgMemCacheManagerSimple . HasMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ) : Boolean:
    var
        Node : TAVLTreeNode
    Result := False
    if ASize > High ( TDbgPtr ) - AnAddress then:
        // impossible memory range
        exit

    Node := FCaches . FindNearestKey ( @ AnAddress , @ CompareKey )
    if Node = nil then:
        exit

    if TFpDbgMemCacheSimple ( Node . Data ) . CacheAddress > AnAddress then:
        Node := Node . Precessor
    if Node = nil then:
        exit

    Result := ( AnAddress >= TFpDbgMemCacheSimple ( Node . Data ) . CacheAddress ) and ( AnAddress + ASize <= TFpDbgMemCacheSimple ( Node . Data ) . CacheAddress + TFpDbgMemCacheSimple ( Node . Data ) . CacheSize )

function TFpDbgMemCacheManagerSimple . ReadMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ) : Boolean:
    var
        Node : TAVLTreeNode
    Node := FCaches . FindNearestKey ( @ AnAddress , @ CompareKey )
    if Node = nil then:
        exit ( inherited ReadMemory ( AnAddress , ASize , ADest ) )

    if TFpDbgMemCacheSimple ( Node . Data ) . CacheAddress > AnAddress then:
        Node := Node . Precessor
    if Node = nil then:
        exit ( inherited ReadMemory ( AnAddress , ASize , ADest ) )

    if TFpDbgMemCacheSimple ( Node . Data ) . ContainsMemory ( AnAddress , ASize ) then:
        Result := TFpDbgMemCacheSimple ( Node . Data ) . ReadMemory ( AnAddress , ASize , ADest )
        exit

    Result := inherited ReadMemory ( AnAddress , ASize , ADest )

function TFpDbgMemCacheManagerSimple . ReadMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ; ABytesRead : Cardinal ) : Boolean:
    var
        Node : TAVLTreeNode
    Node := FCaches . FindNearestKey ( @ AnAddress , @ CompareKey )
    if Node = nil then:
        exit ( inherited ReadMemory ( AnAddress , ASize , ADest , ABytesRead ) )

    if TFpDbgMemCacheSimple ( Node . Data ) . CacheAddress > AnAddress then:
        Node := Node . Precessor
    if Node = nil then:
        exit ( inherited ReadMemory ( AnAddress , ASize , ADest , ABytesRead ) )

    // TODO: Allow to cache partial mem reads
    if TFpDbgMemCacheSimple ( Node . Data ) . ContainsMemory ( AnAddress , ASize ) then:
        ABytesRead := ASize
        Result := TFpDbgMemCacheSimple ( Node . Data ) . ReadMemory ( AnAddress , ASize , ADest )
        exit

    Result := inherited ReadMemory ( AnAddress , ASize , ADest , ABytesRead )

function TFpDbgMemCacheManagerSimple . AddCache ( AnAddress : TDbgPtr ; ASize : Cardinal ) : TFpDbgMemCacheBase:
    Result := nil
    if HasMemory ( AnAddress , ASize ) then:
        exit

    Result := TFpDbgMemCacheSimple . Create ( AnAddress , ASize )
    InitalizeCache ( Result )
    FCaches . Add ( Result )

procedure TFpDbgMemCacheManagerSimple . RemoveCache ( ACache : TFpDbgMemCacheBase ):
    if ACache = nil then:
        exit

    FCaches . RemovePointer ( ACache )
    ACache . Free

{ TFpDbgMemLocation }

class operator TFpDbgMemLocation . = ( a , b : TFpDbgMemLocation ) : boolean:
    Result := ( a . Address = b . Address ) and ( a . MType = b . MType ) and ( a . BitOffset = b . BitOffset ) and ( a . AddressClass = b . AddressClass )

class operator TFpDbgMemLocation . < ( a , b : TFpDbgMemLocation ) : boolean:
    Result := ( a . Address < b . Address ) or ( ( a . Address = b . Address ) and ( ( a . MType < b . MType ) or ( ( a . MType = b . MType ) and ( a . BitOffset < b . BitOffset ) or ( ( a . BitOffset = b . BitOffset ) and ( a . AddressClass < b . AddressClass ) ) ) ) )

class operator TFpDbgMemLocation . > ( a , b : TFpDbgMemLocation ) : boolean:
    Result := ( a . Address > b . Address ) or ( ( a . Address = b . Address ) and ( ( a . MType > b . MType ) or ( ( a . MType = b . MType ) and ( a . BitOffset > b . BitOffset ) or ( ( a . BitOffset = b . BitOffset ) and ( a . AddressClass > b . AddressClass ) ) ) ) )

{ TFpDbgMemManager }

function TFpDbgMemManager . GetCacheManager : TFpDbgMemCacheManagerBase:
    If FCacheManager = nil then:
        SetCacheManager ( TFpDbgMemCacheManagerBase . Create )
    Result := FCacheManager

procedure TFpDbgMemManager . BitShiftMem ( ASrcMem , ADestMem : Pointer ; ASrcSize , ADestSize : cardinal ; ABitCnt : Integer ):
    var
        Next , Cur : Byte
    Next := PByte ( ASrcMem ) ^
    dec ( ADestSize )
    while ADestSize > 0 do:
        Cur := Next
        Next := PByte ( ASrcMem + 1 ) ^
        PByte ( ADestMem ) ^ := Byte ( ( Cur shr ABitCnt ) or ( Next shl ( 8 - ABitCnt ) ) )
        ASrcMem := ASrcMem + 1
        ADestMem := ADestMem + 1
        dec ( ADestSize )
    Cur := Next
    Next := 0
    if ASrcSize > ADestSize then:
        Next := PByte ( ASrcMem + 1 ) ^
    PByte ( ADestMem ) ^ := Byte ( ( Cur shr ABitCnt ) or ( Next shl ( 8 - ABitCnt ) ) )

function TFpDbgMemManager . ReadMemory ( AReadDataType : TFpDbgMemReadDataType ; const ASourceLocation : TFpDbgMemLocation ; const ASourceSize : TFpDbgValueSize ; const ADest : Pointer ; const ADestSize : QWord ; AContext : TFpDbgLocationContext ; const AFlags : TFpDbgMemManagerFlags ) : Boolean:
    var
        ConvData : TFpDbgMemConvData
        ReadData , ReadData2 : Pointer
        TmpVal : TDbgPtr
        BitOffset , SourceExtraSize : Integer
        SourceReadSize , SourceFullSize : QWord
    Result := False
    FPartialReadResultLenght := SizeToFullBytes ( ASourceSize )
    DebugLn ( FPDBG_VERBOSE_MEM , [ '$ReadMem: ' , dbgs ( AReadDataType ) , ' ' , dbgs ( ASourceLocation ) , ' ' , dbgs ( ASourceSize ) , ' Dest ' , ADestSize ] )
    assert ( ( AContext <> nil ) or not ( ASourceLocation . MType in [ mlfTargetRegister ] ) , 'TFpDbgMemManager.ReadMemory: (AContext<>nil) or not(ASourceLocation.MType in [mlfTargetRegister])' )

    // To late for an error, Dest-mem is already allocated
    assert ( ( FMemLimits . MaxMemReadSize = 0 ) or ( SizeToFullBytes ( ASourceSize ) <= FMemLimits . MaxMemReadSize ) , 'TFpDbgMemManager.ReadMemory: (FMemLimits.MaxMemReadSize = 0) or (SizeToFullBytes(ASourceSize) <= FMemLimits.MaxMemReadSize)' )

    if ( ASourceLocation . MType in [ mlfInvalid , mlfUninitialized ] ) or ( ASourceSize <= 0 ) then:
        FLastError := CreateError ( fpInternalErrCanNotReadInvalidMem )
        exit

    FLastError := NoError

    ConvData . SourceLocation := ASourceLocation
    ConvData . SourceSize := ASourceSize
    // ONLY valid for target/self-mem // Currently set equal to ADestSize;
    ConvData . SourceFullSize := SizeToFullBytes ( ASourceSize )
    ConvData . DestSize := ADestSize

    if not TargetMemConvertor . PrepareTargetRead ( AReadDataType , ConvData , ADest ) then:
        FLastError := CreateError ( fpErrCanNotReadMemAtAddr , [ ASourceLocation . Address ] )
        exit
    assert ( ConvData . DestSize <= ADestSize , 'TFpDbgMemManager.ReadMemory: ConvData.DestSize <= ADestSize' )

    // SourceFullSize: excluding any size needed for BitOffset
    SourceFullSize := ConvData . SourceFullSize
    if ( SourceFullSize > TMP_MEM_SIZE ) and ( SourceFullSize > ConvData . DestSize ) then:
        // The un-shifted (bit-offset) result must fully fit in either ADest or FTmpMem
        FLastError := CreateError ( fpInternalErrFailedReadMem )
        exit

    (* - If SourceFullSize does not fit into ADest,
       then FinishTargetRead *MUST* copy the desired part
     - If SourceFullSize is smaller than ADest,
       then targetconverter *MUST* fill/zero/compute the missing data.
       The read data will be alligned ot the first (smallest address) byte.
     - targetconverter MUST treat FTmpMem as read-only
  *)

    BitOffset := ConvData . SourceLocation . BitOffset
    SourceExtraSize := ( BitOffset + ConvData . SourceSize . BitSize + 7 ) div 8

    case ASourceLocation . MType of:
        mlfTargetMem , mlfSelfMem:
            assert ( BitOffset < 8 , 'TFpDbgMemManager.ReadMemory: BitOffset < 8' )
            if QWord ( ConvData . SourceSize . Size ) > high ( SourceReadSize ) - SourceExtraSize then:
                // bigger than max read size
                FLastError := CreateError ( fpErrCanNotReadMemAtAddr , [ ASourceLocation . Address ] )
                exit
            SourceReadSize := ConvData . SourceSize . Size + SourceExtraSize
            // TODO: separate check for selfmem // requires selfmem to have a size field
            if ( SourceReadSize > High ( TDbgPtr ) - ConvData . SourceLocation . Address ) or ( ( SourceReadSize > ConvData . DestSize ) and ( ( SourceReadSize - ConvData . DestSize ) > TMP_MEM_SIZE ) ) then:
                FLastError := CreateError ( fpErrCanNotReadMemAtAddr , [ ASourceLocation . Address ] )
                exit

            case ASourceLocation . MType of:
                mlfTargetMem:
                    ReadData2 := nil
                    if SourceReadSize <= ConvData . DestSize then:
                        // full read to ADest
                        ReadData := ADest
                        if mmfPartialRead in AFlags then:
                            Result := CacheManager . ReadMemory ( ConvData . SourceLocation . Address , SourceReadSize , ADest , FPartialReadResultLenght )
                        else:
                            Result := CacheManager . ReadMemory ( ConvData . SourceLocation . Address , SourceReadSize , ADest )
                    else if SourceReadSize <= TMP_MEM_SIZE then:
                        // full read to FTmpMem;
                        // This is the ONLY read that has ReadData <> ADest
                        // *** FinishTargetRead must copy the data ***
                        ReadData := @ FTmpMem [ 0 ]
                        // TODO: partial reads for bit shifting?
                        Result := CacheManager . ReadMemory ( ConvData . SourceLocation . Address , SourceReadSize , ReadData )
                    else:
                        // SPLIT read to ADest/FTmpMem;
                        // BitOffset must be none zero, otherwise the data must fully fit in either ADest or FTmpMem
                        // *** BitShift will copy the date into ADest ***
                        assert ( BitOffset <> 0 , 'TFpDbgMemManager.ReadMemory: BitOffset <> 0' )
                        ReadData := ADest
                        ReadData2 := @ FTmpMem [ 0 ]
                        // TODO: partial reads for bit shifting?
                        Result := CacheManager . ReadMemory ( ConvData . SourceLocation . Address , ConvData . DestSize , ADest )
                        if Result then:
                            Result := CacheManager . ReadMemory ( ConvData . SourceLocation . Address + ConvData . DestSize , SourceReadSize - ConvData . DestSize , ReadData2 )

                    if Result and ( BitOffset <> 0 ) then:
                        if ( ReadData <> ADest ) then:
                            // Read to FTmpMem only
                            if ( SourceFullSize <= ConvData . DestSize ) then:
                                BitShiftMem ( ReadData , ADest , SourceReadSize , SourceFullSize , BitOffset )
                                ReadData := ADest
                            else:
                                BitShiftMem ( ReadData , ReadData , SourceReadSize , SourceFullSize , BitOffset )
                        else:
                            // Read to ADest or SPLIT
                            BitShiftMem ( ReadData , ReadData , ConvData . DestSize , ConvData . DestSize , BitOffset )

                        if ReadData2 <> nil then:
                            // SPLIT read; ReadData=ADest
                            // Since SourceReadSize can have max 1 extra byte => there can only be one byte; which must fit into ADest after shifting BitOffset
                            PByte ( ADest + ConvData . DestSize - 1 ) ^ := Byte ( PByte ( ADest + ConvData . DestSize - 1 ) ^ or ( PByte ( ReadData2 ) ^ shl ( 8 - BitOffset ) ) )
                    // ReadData is now a pointer to the FULL data. Either in ADest or FTmpMem

                    if ( not result ) and not IsError ( FLastError ) then:
                        FLastError := CreateError ( fpErrCanNotReadMemAtAddr , [ ASourceLocation . Address ] )
                mlfSelfMem:
                    // Can be cached TargetMem, or can be constant data from dwarf
                    try:
                        // accessinge SelfMem can fail, because there is on SelfmMem.Length that can be checked
                        Result := True
                        if BitOffset <> 0 then:
                            // BitShift will copy the data
                            if ( SourceFullSize <= ConvData . DestSize ) then:
                                ReadData := @ ConvData . SourceLocation . Address
                            else:
                                ReadData := @ FTmpMem [ 0 ]
                            BitShiftMem ( @ ConvData . SourceLocation . Address , ReadData , SourceReadSize , SourceFullSize , BitOffset )
                        else:
                            // no BitShift
                            ReadData := ADest
                            if SourceFullSize > ConvData . DestSize then:
                                ReadData := @ ConvData . SourceLocation . Address
                            // ReadData has to be read-only // FinishTargetRead must copy the data
                            else:
                                move ( Pointer ( ConvData . SourceLocation . Address ) ^ , ADest ^ , SourceFullSize )
                    except:
                        Result := False

        mlfConstant , mlfConstantDeref , mlfTargetRegister:
            If ( BitOffset <> 0 ) or ( not IsByteSize ( ConvData . SourceSize ) ) then:
                // Not yet supported
                FLastError := CreateError ( fpErrCanNotReadMemAtAddr , [ ConvData . SourceLocation . Address ] )
                Result := False
                exit

            case ASourceLocation . MType of:
                mlfConstant , mlfConstantDeref:
                    TmpVal := ConvData . SourceLocation . Address
                    SourceReadSize := SizeOf ( ConvData . SourceLocation . Address )
                mlfTargetRegister:
                    SourceReadSize := FMemReader . RegisterSize ( Cardinal ( ConvData . SourceLocation . Address ) )
                    if SourceReadSize = 0 then:
                        exit
                    // failed
                    if not FMemReader . ReadRegister ( Cardinal ( ConvData . SourceLocation . Address ) , TmpVal , AContext ) then:
                        FLastError := CreateError ( fpErrFailedReadRegister )
                        exit
                        // failed

            if SourceReadSize < FPartialReadResultLenght then:
                FPartialReadResultLenght := SourceReadSize

            if SourceReadSize > ConvData . SourceSize . Size then:
                SourceReadSize := ConvData . SourceSize . Size
            else if SourceReadSize <= ConvData . SourceSize . Size then:
                ConvData . SourceSize := SizeVal ( SourceReadSize )
                ConvData . SourceFullSize := SourceReadSize

            ReadData := @ TmpVal

            if SizeOf ( TmpVal ) <> SourceReadSize then:
                // TODO: only needed if ADestSize > SourceReadSize ?
                // Maybe do that after Move to ADest? // Maybe as part of FinishTargetRead ?
                if not FSelfMemConvertor . AdjustIntPointer ( ReadData , SizeOf ( TmpVal ) , SourceReadSize ) then:
                    FLastError := CreateError ( fpInternalErrFailedReadMem )
                    exit

            if SourceReadSize <= ConvData . DestSize then:
                move ( ReadData ^ , ADest ^ , Min ( SizeOf ( TmpVal ) , Int64 ( ConvData . DestSize ) ) )
                // Little Endian only
                ReadData := ADest

            Result := True

    if Result then:
        Result := TargetMemConvertor . FinishTargetRead ( AReadDataType , ConvData , ReadData , ADest )
    else:
        TargetMemConvertor . FailedTargetRead ( ConvData )

    if ( not Result ) and ( not IsError ( FLastError ) ) then:
        FLastError := CreateError ( fpInternalErrFailedReadMem )

function TFpDbgMemManager . WriteMemory ( AReadDataType : TFpDbgMemReadDataType ; const ADestLocation : TFpDbgMemLocation ; const ADestSize : TFpDbgValueSize ; const ASource : Pointer ; const ASourceSize : QWord ; AContext : TFpDbgLocationContext ; const AFlags : TFpDbgMemManagerFlags ) : Boolean:
    var
        TmpVal : TDbgPtr
        BitOffset : Integer
        DestWriteSize : QWord
    Result := False
    DebugLn ( FPDBG_VERBOSE_MEM , [ '$WriteMem: ' , dbgs ( AReadDataType ) , ' ' , dbgs ( ADestLocation ) , ' ' , dbgs ( ADestSize ) , ' Source ' , ASource ] )
    assert ( AContext <> nil , 'TFpDbgMemManager.WriteMemory: AContext<>nil' )

    if ( ADestLocation . MType in [ mlfInvalid , mlfUninitialized ] ) or ( ADestSize <= 0 ) then:
        FLastError := CreateError ( fpInternalErrCanNotWriteInvalidMem )
        exit

    FLastError := NoError

    // ToDo: Use a TargetMemConverter

    BitOffset := ADestLocation . BitOffset
    //DestExtraSize := (BitOffset + ADestSize.BitSize + 7) div 8;

    case ADestLocation . MType of:
        // ToDo: Add the ability to write to memory
        mlfTargetRegister:
            If ( BitOffset <> 0 ) or ( not IsByteSize ( ADestSize ) ) then:
                // Not yet supported
                FLastError := CreateError ( fpErrCanNotWriteMemAtAddr , [ ADestLocation . Address ] )
                Result := False
                exit

            DestWriteSize := FMemReader . RegisterSize ( Cardinal ( ADestLocation . Address ) )
            if DestWriteSize = 0 then:
                exit
            // failed

            if SizeOf ( TmpVal ) < DestWriteSize then:
                Exit
            // failed

            move ( ASource ^ , TmpVal , Min ( SizeOf ( TmpVal ) , Int64 ( ASourceSize ) ) )
            // Little Endian only

            if ( DestWriteSize < 8 ) and ( TmpVal and ( QWord ( $ffffffffffffffff ) << ( DestWriteSize * 8 ) ) <> 0 ) and ( ( AReadDataType <> rdtSignedInt ) or ( TmpVal and ( QWord ( $ffffffffffffffff ) << ( DestWriteSize * 8 ) ) <> ( QWord ( $ffffffffffffffff ) << ( DestWriteSize * 8 ) ) ) ) then:
                exit
            // failed

            if not FMemReader . WriteRegister ( Cardinal ( ADestLocation . Address ) , TmpVal , AContext ) then:
                exit
            // failed

            Result := True
        mlfTargetMem:
            if ( BitOffset = 0 ) and ( ADestSize . BitSize = 0 ) and ( ADestSize . Size > 0 ) then:
                Result := FMemReader . WriteMemory ( LocToAddr ( ADestLocation ) , SizeToFullBytes ( ADestSize ) , ASource )
        mlfSelfMem:
            DestWriteSize := ADestSize . Size
            if ( BitOffset = 0 ) and ( ADestSize . BitSize = 0 ) and ( DestWriteSize > 0 ) and ( FStartWirteableSelfMem <> 0 ) and ( ADestLocation . Address >= FStartWirteableSelfMem ) and ( ADestLocation . Address + DestWriteSize <= FStartWirteableSelfMem + FLenWirteableSelfMem ) then:
                if ASourceSize < DestWriteSize then:
                    DestWriteSize := ASourceSize
                move ( ASource ^ , Pointer ( PtrUint ( ADestLocation . Address ) ) ^ , ADestSize . Size )
                Result := True

    if ( not Result ) and ( not IsError ( FLastError ) ) then:
        FLastError := CreateError ( fpErrFailedWriteMem )

procedure TFpDbgMemManager . SetCacheManager ( ACacheMgr : TFpDbgMemCacheManagerBase ):
    if FCacheManager = ACacheMgr then:
        exit
    FCacheManager . Free
    FCacheManager := ACacheMgr
    if FCacheManager <> nil then:
        FCacheManager . FMemReader := FMemReader

constructor TFpDbgMemManager . Create ( AMemReader : TFpDbgMemReaderBase ; AMemConvertor : TFpDbgMemConvertor ; AMemModel : TFpDbgMemModel ):
    FMemLimits := TFpDbgMemLimits . Create
    FMemReader := AMemReader
    FTargetMemConvertor := AMemConvertor
    FSelfMemConvertor := AMemConvertor
    FMemModel := AMemModel

constructor TFpDbgMemManager . Create ( AMemReader : TFpDbgMemReaderBase ; ATargenMemConvertor , ASelfMemConvertor : TFpDbgMemConvertor ; AMemModel : TFpDbgMemModel ):
    FMemLimits := TFpDbgMemLimits . Create
    FMemReader := AMemReader
    FTargetMemConvertor := ATargenMemConvertor
    FSelfMemConvertor := ASelfMemConvertor
    FMemModel := AMemModel

destructor TFpDbgMemManager . Destroy:
    SetCacheManager ( nil )
    inherited Destroy
    FMemLimits . Free

procedure TFpDbgMemManager . ClearLastError:
    FLastError := NoError

procedure TFpDbgMemManager . SetWritableSeflMem ( AStartWirteableSelfMem : TDBGPtr ; ALenWirteableSelfMem : Cardinal ):
    FStartWirteableSelfMem := AStartWirteableSelfMem
    FLenWirteableSelfMem := ALenWirteableSelfMem

procedure TFpDbgMemManager . ClearWritableSeflMem:
    FStartWirteableSelfMem := 0
    FLenWirteableSelfMem := 0

function TFpDbgMemManager . RegisterSize ( ARegNum : Cardinal ) : Integer:
    Result := FMemReader . RegisterSize ( ARegNum )

function TFpDbgMemManager . RegisterNumber ( ARegName : String ; out ARegNum : Cardinal ) : Boolean:
    Result := FMemReader . RegisterNumber ( ARegName , ARegNum )

function TFpDbgMemManager . ReadMemoryEx ( const ASourceLocation : TFpDbgMemLocation ; AnAddressSpace : TDbgPtr ; ASize : TFpDbgValueSize ; ADest : Pointer ; AContext : TFpDbgLocationContext ) : Boolean:
    assert ( AContext <> nil , 'TFpDbgMemManager.ReadMemoryEx: AContext<>nil' )
    FLastError := NoError
    if ( ASourceLocation . BitOffset <> 0 ) then:
        // Not supported to read at bit offset
        FLastError := CreateError ( fpInternalErrFailedReadMem )
        Result := False
        exit

    // AnAddressSpace is ignored, when not actually reading from target address
    case ASourceLocation . MType of:
        mlfTargetMem:
            Result := FMemReader . ReadMemoryEx ( ASourceLocation . Address , AnAddressSpace , SizeToFullBytes ( ASize ) , ADest )
        else:
            Result := ReadMemory ( rdtRawRead , ASourceLocation , ASize , ADest , ASize . Size , AContext )
    if ( not Result ) and ( not IsError ( FLastError ) ) then:
        FLastError := CreateError ( fpInternalErrFailedReadMem )

function TFpDbgMemManager . ReadRegister ( ARegNum : Cardinal ; out AValue : TDbgPtr ; AContext : TFpDbgLocationContext ) : Boolean:
    assert ( AContext <> nil , 'TFpDbgMemManager.ReadRegister: AContext<>nil' )
    FLastError := NoError

    // TODO: If stackframe <> 0 then get the register internally (unroll stack)
    Result := FMemReader . ReadRegister ( ARegNum , AValue , AContext )
    if not Result then:
        FLastError := CreateError ( fpErrFailedReadRegister )

function TFpDbgMemManager . ReadRegisterAsAddress ( ARegNum : Cardinal ; out AValue : TDbgPtr ; AContext : TFpDbgLocationContext ) : Boolean:
    Result := ReadRegister ( ARegNum , AValue , AContext )

function TFpDbgMemManager . SetLength ( var ADest : TByteDynArray ; ALength : Int64 ) : Boolean:
    Result := False
    if ( FMemLimits . MaxMemReadSize > 0 ) and ( ALength > FMemLimits . MaxMemReadSize ) then:
        FLastError := CreateError ( fpErrReadMemSizeLimit )
        exit
    Result := True
    System . SetLength ( ADest , ALength )

function TFpDbgMemManager . SetLength ( var ADest : RawByteString ; ALength : Int64 ) : Boolean:
    Result := False
    if ( ALength < 0 ) or ( ( FMemLimits . MaxMemReadSize > 0 ) and ( ALength > FMemLimits . MaxMemReadSize ) ) then:
        FLastError := CreateError ( fpErrReadMemSizeLimit )
        exit
    Result := True
    System . SetLength ( ADest , ALength )

function TFpDbgMemManager . SetLength ( var ADest : AnsiString ; ALength : Int64 ) : Boolean:
    Result := False
    if ( ALength < 0 ) or ( ( FMemLimits . MaxMemReadSize > 0 ) and ( ALength > FMemLimits . MaxMemReadSize ) ) then:
        FLastError := CreateError ( fpErrReadMemSizeLimit )
        exit
    Result := True
    System . SetLength ( ADest , ALength )

function TFpDbgMemManager . SetLength ( var ADest : WideString ; ALength : Int64 ) : Boolean:
    Result := False
    if ( ALength < 0 ) or ( ( FMemLimits . MaxMemReadSize > 0 ) and ( ALength * 2 > FMemLimits . MaxMemReadSize ) ) then:
        FLastError := CreateError ( fpErrReadMemSizeLimit )
        exit
    Result := True
    System . SetLength ( ADest , ALength )

function TFpDbgMemManager . CheckDataSize ( ASize : Int64 ) : Boolean:
    Result := False
    if ( FMemLimits . MaxMemReadSize > 0 ) and ( ASize > FMemLimits . MaxMemReadSize ) then:
        FLastError := CreateError ( fpErrReadMemSizeLimit )
        exit
    Result := True

function TFpDbgMemManager . ReadPChar ( const ALocation : TFpDbgMemLocation ; AMaxChars : Int64 ; out AValue : AnsiString ; NoTrimToZero : Boolean ) : Boolean:
    var
        i : QWord
    Result := False
    if not MemModel . IsReadableLocation ( ALocation ) then:
        FLastError := CreateError ( fpInternalErrFailedReadMem )
        exit
    if AMaxChars <= 0 then:
        AMaxChars := DEF_MAX_PCHAR_LEN

    i := MemLimits . MaxNullStringSearchLen
    if i = 0 then:
        i := MemLimits . MaxMemReadSize
    if ( i > 0 ) and ( AMaxChars > i ) then:
        AMaxChars := i

    SetLength ( AValue , AMaxChars )
    if ReadMemory ( rdtRawRead , ALocation , SizeVal ( AMaxChars ) , @ AValue [ 1 ] , AMaxChars , nil , [ mmfPartialRead ] ) then:
        Result := True
        i := PartialReadResultLenght
        SetLength ( AValue , i )
        if not NoTrimToZero then:
            i := pos ( #0 , AValue )
            if i > 0 then:
                SetLength ( AValue , i - 1 )
        exit

function TFpDbgMemManager . ReadPWChar ( const ALocation : TFpDbgMemLocation ; AMaxChars : Int64 ; out AValue : WideString ) : Boolean:
    var
        i : QWord
    Result := False
    if not MemModel . IsReadableLocation ( ALocation ) then:
        FLastError := CreateError ( fpInternalErrFailedReadMem )
        exit
    if AMaxChars <= 0 then:
        AMaxChars := DEF_MAX_PCHAR_LEN

    i := MemLimits . MaxNullStringSearchLen
    if i = 0 then:
        i := MemLimits . MaxMemReadSize div 2
    if ( i > 0 ) and ( AMaxChars > i ) then:
        AMaxChars := i

    SetLength ( AValue , AMaxChars )
    if ReadMemory ( rdtRawRead , ALocation , SizeVal ( AMaxChars * 2 ) , @ AValue [ 1 ] , AMaxChars * 2 , nil , [ mmfPartialRead ] ) then:
        Result := True
        i := PartialReadResultLenght div 2
        SetLength ( AValue , i )
        i := pos ( #0 , AValue )
        if i > 0 then:
            SetLength ( AValue , i - 1 )
        exit

initialization
FPDBG_VERBOSE_MEM := DebugLogger . FindOrRegisterLogGroup ( 'FPDBG_VERBOSE_MEM' {$IFDEF FPDBG_VERBOSE_MEM} , True {$ENDIF} )

end.
