unit uPSRuntime
{$I PascalScript.inc}
{

RemObjects Pascal Script III
Copyright (C) 2000-2009 by Carlo Kok (ck@carlo-kok.com)

}

interface
uses SysUtils , uPSUtils {$IFDEF DELPHI6UP} , variants {$ENDIF} {$IFDEF MACOS} , uPSCMac {$ELSE} {$IFNDEF PS_NOIDISPATCH} {$IFDEF DELPHI3UP} , ActiveX , Windows {$ELSE} , Ole2 {$ENDIF} {$ENDIF} {$ENDIF}

type
    TPSExec = class
    TPSStack = class
    TPSRuntimeAttributes = class
    TPSRuntimeAttribute = class

    TPSError = ( ErNoError , erCannotImport , erInvalidType , ErInternalError , erInvalidHeader , erInvalidOpcode , erInvalidOpcodeParameter , erNoMainProc , erOutOfGlobalVarsRange , erOutOfProcRange , ErOutOfRange , erOutOfStackRange , ErTypeMismatch , erUnexpectedEof , erVersionError , ErDivideByZero , ErMathError , erCouldNotCallProc , erOutofRecordRange , erOutOfMemory , erException , erNullPointerException , erNullVariantError , erInterfaceNotSupported , erCustomError )

    TPSStatus = ( isNotLoaded , isLoaded , isRunning , isPaused )

    PByteArray = ^ TByteArray

    TByteArray = array [ 0 .. 1023 ] of Byte

    PDWordArray = ^ TDWordArray

    TDWordArray = array [ 0 .. 1023 ] of Cardinal
    {@link(TPSProcRec)
  PIFProcRec is a pointer to a TIProcRec record}
    TPSProcRec = class
    TIFProcRec = TPSProcRec
    TPSExternalProcRec = class
    TIFPSExternalProcRec = TPSExternalProcRec
    TIFExternalProcRec = TPSExternalProcRec
    PIFProcRec = TPSProcRec
    PProcRec = ^ TProcRec

    TPSProcPtr = function ( Caller : TPSExec ; p : TPSExternalProcRec ; Global , Stack : TPSStack ) : Boolean

    TPSFreeProc = procedure ( Caller : TPSExec ; p : PProcRec )

    TPSProcRec = class:
        private
        FAttributes : TPSRuntimeAttributes
        public

        constructor Create ( Owner : TPSExec )

        destructor Destroy; override;
        property Attributes : TPSRuntimeAttributes read FAttributes

    TPSExternalProcRec = class ( TPSProcRec ):
        private
        FExt1 : Pointer
        FExt2 : Pointer
        FName : tbtstring
        FProcPtr : TPSProcPtr
        FDecl : tbtstring
        public

        property Name : tbtstring read FName write FName

        property Decl : tbtstring read FDecl write FDecl

        property Ext1 : Pointer read FExt1 write FExt1

        property Ext2 : Pointer read FExt2 write FExt2

        property ProcPtr : TPSProcPtr read FProcPtr write FProcPtr

    TPSInternalProcRec = class ( TPSProcRec ):
        private
        FData : PByteArray
        FLength : Cardinal
        FExportNameHash : Longint
        FExportDecl : tbtstring
        FExportName : tbtstring
        public

        property Data : PByteArray read FData

        property Length : Cardinal read FLength

        property ExportNameHash : Longint read FExportNameHash

        property ExportName : tbtstring read FExportName write FExportName

        property ExportDecl : tbtstring read FExportDecl write FExportDecl

        destructor Destroy; override;

    TProcRec = record:
        Name : ShortString

        Hash : Longint

        ProcPtr : TPSProcPtr

        FreeProc : TPSFreeProc

        Ext1 , Ext2 : Pointer

    PBTReturnAddress = ^ TBTReturnAddress

    TBTReturnAddress = packed record:
        ProcNo : TPSInternalProcRec

        Position , StackBase : Cardinal

    TPSTypeRec = class:
        private
        FExportNameHash : Longint
        FExportName : tbtstring
        FBaseType : TPSBaseType
        FAttributes : TPSRuntimeAttributes
        protected
        FRealSize : Cardinal
        public

        property RealSize : Cardinal read FRealSize

        property BaseType : TPSBaseType read FBaseType write FBaseType

        property ExportName : tbtstring read FExportName write FExportName

        property ExportNameHash : Longint read FExportNameHash write FExportNameHash

        property Attributes : TPSRuntimeAttributes read FAttributes write FAttributes

        procedure CalcSize; virtual;
        constructor Create ( Owner : TPSExec )
        destructor Destroy; override;

    TPSTypeRec_ProcPtr = class ( TPSTypeRec ):
        private
        FParamInfo : tbtstring
        public

        property ParamInfo : tbtstring read FParamInfo write FParamInfo
        procedure CalcSize; override;
    PIFTypeRec = TPSTypeRec

    TPSTypeRec_Class = class ( TPSTypeRec ):
        private
        FCN : tbtstring
        public

        property CN : tbtstring read FCN write FCN
    {$IFNDEF PS_NOINTERFACES}

    TPSTypeRec_Interface = class ( TPSTypeRec ):
        private
        FGuid : TGUID
        public

        property Guid : TGUID read FGuid write FGuid
    {$ENDIF}

    TPSTypeRec_Array = class ( TPSTypeRec ):
        private
        FArrayType : TPSTypeRec
        public

        property ArrayType : TPSTypeRec read FArrayType write FArrayType
        procedure CalcSize; override;

    TPSTypeRec_StaticArray = class ( TPSTypeRec_Array ):
        private
        FSize : Longint
        FStartOffset : LongInt
        public

        property Size : Longint read FSize write FSize
        property StartOffset : LongInt read FStartOffset write FStartOffset

        procedure CalcSize; override;

    TPSTypeRec_Set = class ( TPSTypeRec ):
        private
        FBitSize : Longint
        FByteSize : Longint
        public
        {The number of bytes this would require (same as realsize)}
        property aByteSize : Longint read FByteSize write FByteSize
        property aBitSize : Longint read FBitSize write FBitSize
        procedure CalcSize; override;

    TPSTypeRec_Record = class ( TPSTypeRec ):
        private
        FFieldTypes : TPSList
        FRealFieldOffsets : TPSList
        public

        property FieldTypes : TPSList read FFieldTypes

        property RealFieldOffsets : TPSList read FRealFieldOffsets

        procedure CalcSize; override;
        constructor Create ( Owner : TPSExec )
        destructor Destroy; override;

    PPSVariant = ^ TPSVariant

    PIFVariant = PPSVariant

    TPSVariant = packed record:
        FType : TPSTypeRec

    PPSVariantData = ^ TPSVariantData

    TPSVariantData = packed record:
        VI : TPSVariant
        Data : array [ 0 .. 0 ] of Byte

    PPSVariantU8 = ^ TPSVariantU8

    TPSVariantU8 = packed record:
        VI : TPSVariant
        Data : tbtU8

    PPSVariantS8 = ^ TPSVariantS8

    TPSVariantS8 = packed record:
        VI : TPSVariant
        Data : tbts8

    PPSVariantU16 = ^ TPSVariantU16

    TPSVariantU16 = packed record:
        VI : TPSVariant
        Data : tbtU16

    PPSVariantS16 = ^ TPSVariantS16

    TPSVariantS16 = packed record:
        VI : TPSVariant
        Data : tbts16

    PPSVariantU32 = ^ TPSVariantU32

    TPSVariantU32 = packed record:
        VI : TPSVariant
        Data : tbtU32

    PPSVariantS32 = ^ TPSVariantS32

    TPSVariantS32 = packed record:
        VI : TPSVariant
        Data : tbts32
    {$IFNDEF PS_NOINT64}

    PPSVariantS64 = ^ TPSVariantS64

    TPSVariantS64 = packed record:
        VI : TPSVariant
        Data : tbts64
    {$ENDIF}

    PPSVariantAChar = ^ TPSVariantAChar

    TPSVariantAChar = packed record:
        VI : TPSVariant
        Data : tbtChar

    {$IFNDEF PS_NOWIDESTRING}

    PPSVariantWChar = ^ TPSVariantWChar

    TPSVariantWChar = packed record:
        VI : TPSVariant
        Data : tbtWideChar
    {$ENDIF}

    PPSVariantAString = ^ TPSVariantAString

    TPSVariantAString = packed record:
        VI : TPSVariant
        Data : tbtString

    {$IFNDEF PS_NOWIDESTRING}

    PPSVariantWString = ^ TPSVariantWString

    TPSVariantWString = {$IFNDEF DELPHI2009UP} packed {$ENDIF} record:
        VI : TPSVariant
        Data : tbtWideString

    PPSVariantUString = ^ TPSVariantUString

    TPSVariantUString = {$IFNDEF DELPHI2009UP} packed {$ENDIF} record:
        VI : TPSVariant
        Data : tbtunicodestring

    {$ENDIF}

    PPSVariantSingle = ^ TPSVariantSingle

    TPSVariantSingle = packed record:
        VI : TPSVariant
        Data : tbtsingle

    PPSVariantDouble = ^ TPSVariantDouble

    TPSVariantDouble = packed record:
        VI : TPSVariant
        Data : tbtDouble

    PPSVariantExtended = ^ TPSVariantExtended

    TPSVariantExtended = packed record:
        VI : TPSVariant
        Data : tbtExtended

    PPSVariantCurrency = ^ TPSVariantCurrency

    TPSVariantCurrency = packed record:
        VI : TPSVariant
        Data : tbtCurrency

    PPSVariantSet = ^ TPSVariantSet

    TPSVariantSet = packed record:
        VI : TPSVariant
        Data : array [ 0 .. 0 ] of Byte

    {$IFNDEF PS_NOINTERFACES}

    PPSVariantInterface = ^ TPSVariantInterface

    TPSVariantInterface = packed record:
        VI : TPSVariant
        Data : IUnknown
    {$ENDIF}

    PPSVariantClass = ^ TPSVariantClass

    TPSVariantClass = packed record:
        VI : TPSVariant
        Data : TObject

    PPSVariantRecord = ^ TPSVariantRecord

    TPSVariantRecord = packed record:
        VI : TPSVariant
        data : array [ 0 .. 0 ] of byte

    PPSVariantDynamicArray = ^ TPSVariantDynamicArray

    TPSVariantDynamicArray = packed record:
        VI : TPSVariant
        Data : Pointer

    PPSVariantStaticArray = ^ TPSVariantStaticArray

    TPSVariantStaticArray = packed record:
        VI : TPSVariant
        data : array [ 0 .. 0 ] of byte

    PPSVariantPointer = ^ TPSVariantPointer

    TPSVariantPointer = packed record:
        VI : TPSVariant
        DataDest : Pointer
        DestType : TPSTypeRec
        FreeIt : LongBool

    PPSVariantReturnAddress = ^ TPSVariantReturnAddress

    TPSVariantReturnAddress = packed record:
        VI : TPSVariant
        Addr : TBTReturnAddress

    PPSVariantVariant = ^ TPSVariantVariant

    TPSVariantVariant = packed record:
        VI : TPSVariant
        Data : Variant

    PPSVariantProcPtr = ^ TPSVariantProcPtr
    TPSVariantProcPtr = packed record:
        VI : TPSVariant
        ProcNo : Cardinal
        Self : Pointer
        Ptr : Pointer
        {
      ProcNo = 0  means Self/Ptr become active (Ptr = nil means it's nil)
    }

    TPSVarFreeType = ( vtNone , vtTempVar )

    TPSResultData = packed record:
        P : Pointer
        aType : TPSTypeRec
        FreeType : TPSVarFreeType

    PPSResource = ^ TPSResource

    TPSResource = record:
        Proc : Pointer
        P : Pointer

    TPSAttributeUseProc = function ( Sender : TPSExec ; const AttribType : tbtstring ; Attr : TPSRuntimeAttribute ) : Boolean

    TPSAttributeType = class:
        private
        FTypeName : tbtstring
        FUseProc : TPSAttributeUseProc
        FTypeNameHash : Longint
        public

        property UseProc : TPSAttributeUseProc read FUseProc write FUseProc

        property TypeName : tbtstring read FTypeName write FTypeName

        property TypeNameHash : Longint read FTypeNameHash write FTypeNameHash

    PClassItem = ^ TClassItem

    TClassItem = record:
        FName : tbtstring

        FNameHash : Longint

        b : byte
        case byte of 0 : ( Ptr : Pointer )
        1 : ( PointerInList : Pointer )
        3 : ( FReadFunc , FWriteFunc : Pointer )
        {Property Helper}
        4 : ( Ptr2 : Pointer )
        5 : ( PointerInList2 : Pointer )
        6 : ( )
        {Property helper, like 3}
        7 : ( )
        {Property helper that will pass it's name}
        8 : ( ProcPtr : TPSProcPtr ; Ext1 , Ext2 : Pointer )
        9 : ( ReadProcPtr , WriteProcPtr : TPSProcPtr ; ExtRead1 , ExtRead2 , ExtWrite1 , ExtWrite2 : Pointer )
        {Property Helper}

    PPSVariantIFC = ^ TPSVariantIFC
    {Temporary variant into record}
    TPSVariantIFC = packed record:
        Dta : Pointer
        aType : TPSTypeRec
        VarParam : Boolean
    PIFPSVariantIFC = PPSVariantIFC
    TIFPSVariantIFC = TPSVariantIFC

    TPSRuntimeAttribute = class ( TObject ):
        private
        FValues : TPSStack
        FAttribType : tbtstring
        FOwner : TPSRuntimeAttributes
        FAttribTypeHash : Longint
        function GetValue ( I : Longint ) : PIFVariant
        function GetValueCount : Longint
        public

        property Owner : TPSRuntimeAttributes read FOwner

        property AttribType : tbtstring read FAttribType write FAttribType

        property AttribTypeHash : Longint read FAttribTypeHash write FAttribTypeHash

        property ValueCount : Longint read GetValueCount

        property Value [ I : Longint ] : PIFVariant read GetValue

        function AddValue ( aType : TPSTypeRec ) : PPSVariant

        procedure DeleteValue ( i : Longint )

        procedure AdjustSize

        constructor Create ( Owner : TPSRuntimeAttributes )

        destructor Destroy; override;

    TPSRuntimeAttributes = class ( TObject ):
        private
        FAttributes : TPSList
        FOwner : TPSExec
        function GetCount : Longint
        function GetItem ( I : Longint ) : TPSRuntimeAttribute
        public

        property Owner : TPSExec read FOwner

        property Count : Longint read GetCount

        property Items [ I : Longint ] : TPSRuntimeAttribute read GetItem
        default

        procedure Delete ( I : Longint )

        function Add : TPSRuntimeAttribute

        function FindAttribute ( const Name : tbtstring ) : TPSRuntimeAttribute

        constructor Create ( AOwner : TPSExec )

        destructor Destroy; override;
    TPSOnGetNVariant = function ( Sender : TPSExec ; const Name : tbtstring ) : Variant
    TPSOnSetNVariant = procedure ( Sender : TPSExec ; const Name : tbtstring ; V : Variant )

    TPSOnLineEvent = procedure ( Sender : TPSExec )

    TPSOnSpecialProcImport = function ( Sender : TPSExec ; p : TPSExternalProcRec ; Tag : Pointer ) : Boolean

    TPSOnException = procedure ( Sender : TPSExec ; ExError : TPSError ; const ExParam : tbtstring ; ExObject : TObject ; ProcNo , Position : Cardinal )

    TPSExec = class ( TObject ):
        private
        FOnGetNVariant : TPSOnGetNVariant
        FOnSetNVariant : TPSOnSetNVariant
        FId : Pointer
        FJumpFlag : Boolean
        FCallCleanup : Boolean
        FOnException : TPSOnException
        function ReadData ( var Data ; Len : Cardinal ) : Boolean
        function ReadLong ( var b : Cardinal ) : Boolean
        function DoCalc ( var1 , Var2 : Pointer ; var1Type , var2type : TPSTypeRec ; CalcType : Cardinal ) : Boolean
        function DoBooleanCalc ( var1 , Var2 , into : Pointer ; var1Type , var2type , intotype : TPSTypeRec ; Cmd : Cardinal ) : Boolean
        function SetVariantValue ( dest , Src : Pointer ; desttype , srctype : TPSTypeRec ) : Boolean
        function ReadVariable ( var Dest : TPSResultData ; UsePointer : Boolean ) : Boolean
        function DoBooleanNot ( Dta : Pointer ; aType : TPSTypeRec ) : Boolean
        function DoMinus ( Dta : Pointer ; aType : TPSTypeRec ) : Boolean
        function DoIntegerNot ( Dta : Pointer ; aType : TPSTypeRec ) : Boolean
        procedure RegisterStandardProcs
        protected

        FReturnAddressType : TPSTypeRec

        FVariantType : TPSTypeRec

        FVariantArrayType : TPSTypeRec

        FAttributeTypes : TPSList

        FExceptionStack : TPSList

        FResources : TPSList

        FExportedVars : TPSList

        FTypes : TPSList

        FProcs : TPSList

        FGlobalVars : TPSStack

        FTempVars : TPSStack

        FStack : TPSStack

        FMainProc : Cardinal

        FStatus : TPSStatus

        FCurrProc : TPSInternalProcRec

        FData : PByteArray

        FDataLength : Cardinal

        FCurrentPosition : Cardinal

        FCurrStackBase : Cardinal

        FOnRunLine : TPSOnLineEvent

        FSpecialProcList : TPSList

        FRegProcs : TPSList

        ExObject : TObject

        ExProc : Cardinal

        ExPos : Cardinal

        ExEx : TPSError

        ExParam : tbtstring

        function InvokeExternalMethod ( At : TPSTypeRec_ProcPtr ; Slf , Ptr : Pointer ) : Boolean

        function InnerfuseCall ( _Self , Address : Pointer ; CallingConv : TPSCallingConvention ; Params : TPSList ; res : PPSVariantIFC ) : Boolean

        procedure RunLine; virtual;
        function ImportProc ( const Name : ShortString ; proc : TPSExternalProcRec ) : Boolean; Virtual;
        procedure ExceptionProc ( proc , Position : Cardinal ; Ex : TPSError ; const s : tbtstring ; NewObject : TObject ); Virtual;
        function FindSpecialProcImport ( P : TPSOnSpecialProcImport ) : pointer
        public
        function LastEx : TPSError
        function LastExParam : tbtstring
        function LastExProc : Integer
        function LastExPos : Integer
        function LastExObject : TObject
        procedure CMD_Err ( EC : TPSError )

        procedure CMD_Err2 ( EC : TPSError ; const Param : tbtstring )

        procedure CMD_Err3 ( EC : TPSError ; const Param : tbtstring ; ExObject : TObject )

        property Id : Pointer read FID write FID

        class function About : tbtstring

        function RunProc ( Params : TPSList ; ProcNo : Cardinal ) : Boolean

        function RunProcP ( const Params : array of Variant ; const Procno : Cardinal ) : Variant
        function RunProcPVar ( var Params : array of Variant ; const Procno : Cardinal ) : Variant

        function RunProcPN ( const Params : array of Variant ; const ProcName : tbtstring ) : Variant

        function FindType ( StartAt : Cardinal ; BaseType : TPSBaseType ; var l : Cardinal ) : PIFTypeRec

        function FindType2 ( BaseType : TPSBaseType ) : PIFTypeRec

        function GetTypeNo ( l : Cardinal ) : PIFTypeRec

        function GetType ( const Name : tbtstring ) : Cardinal

        function GetProc ( const Name : tbtstring ) : Cardinal

        function GetVar ( const Name : tbtstring ) : Cardinal

        function GetVar2 ( const Name : tbtstring ) : PIFVariant

        function GetVarNo ( C : Cardinal ) : PIFVariant

        function GetProcNo ( C : Cardinal ) : PIFProcRec

        function GetProcCount : Cardinal

        function GetVarCount : Longint

        function GetTypeCount : Longint

        constructor Create

        destructor Destroy; Override;
        function RunScript : Boolean

        function LoadData ( const s : tbtstring ) : Boolean; virtual;
        procedure Clear; Virtual;
        procedure Cleanup; Virtual;
        procedure Stop; Virtual;
        procedure Pause; Virtual;
        property CallCleanup : Boolean read FCallCleanup write FCallCleanup

        property Status : TPSStatus Read FStatus

        property OnRunLine : TPSOnLineEvent Read FOnRunLine Write FOnRunLine

        procedure ClearspecialProcImports

        procedure AddSpecialProcImport ( const FName : tbtstring ; P : TPSOnSpecialProcImport ; Tag : Pointer )

        function RegisterFunctionName ( const Name : tbtstring ; ProcPtr : TPSProcPtr ; Ext1 , Ext2 : Pointer ) : PProcRec

        procedure RegisterDelphiFunction ( ProcPtr : Pointer ; const Name : tbtstring ; CC : TPSCallingConvention )

        procedure RegisterDelphiMethod ( Slf , ProcPtr : Pointer ; const Name : tbtstring ; CC : TPSCallingConvention )

        function GetProcAsMethod ( const ProcNo : Cardinal ) : TMethod

        function GetProcAsMethodN ( const ProcName : tbtstring ) : TMethod

        procedure RegisterAttributeType ( useproc : TPSAttributeUseProc ; const TypeName : tbtstring )

        procedure ClearFunctionList

        property ExceptionProcNo : Cardinal Read ExProc

        property ExceptionPos : Cardinal Read ExPos

        property ExceptionCode : TPSError Read ExEx

        property ExceptionString : tbtstring read ExParam

        property ExceptionObject : TObject read ExObject write ExObject

        procedure AddResource ( Proc , P : Pointer )

        function IsValidResource ( Proc , P : Pointer ) : Boolean

        procedure DeleteResource ( P : Pointer )

        function FindProcResource ( Proc : Pointer ) : Pointer

        function FindProcResource2 ( Proc : Pointer ; var StartAt : Longint ) : Pointer

        procedure RaiseCurrentException

        property OnException : TPSOnException read FOnException write FOnException
        property OnGetNVariant : TPSOnGetNVariant read FOnGetNVariant write FOnGetNVariant
        property OnSetNVariant : TPSOnSetNVariant read FOnSetNVariant write FOnSetNVariant

    TPSStack = class ( TPSList ):
        private
        FDataPtr : Pointer
        FCapacity , FLength : Longint
        function GetItem ( I : Longint ) : PPSVariant
        procedure SetCapacity ( const Value : Longint )
        procedure AdjustLength
        public

        property DataPtr : Pointer read FDataPtr

        property Capacity : Longint read FCapacity write SetCapacity

        property Length : Longint read FLength

        constructor Create

        destructor Destroy; override;
        procedure Clear; {$IFDEF DELPHI5UP} reintroduce; {$ELSE} override; {$ENDIF}
        function Push ( TotalSize : Longint ) : PPSVariant

        function PushType ( aType : TPSTypeRec ) : PPSVariant

        procedure Pop
        function GetInt ( ItemNo : Longint ) : Longint
        function GetUInt ( ItemNo : Longint ) : Cardinal
        {$IFNDEF PS_NOINT64}
        function GetInt64 ( ItemNo : Longint ) : Int64
        {$ENDIF}
        function GetString ( ItemNo : Longint ) : string
        // calls the native method
        function GetAnsiString ( ItemNo : Longint ) : tbtstring
        {$IFNDEF PS_NOWIDESTRING}
        function GetWideString ( ItemNo : Longint ) : tbtWideString
        function GetUnicodeString ( ItemNo : Longint ) : tbtunicodestring
        {$ENDIF}
        function GetReal ( ItemNo : Longint ) : Extended
        function GetCurrency ( ItemNo : Longint ) : Currency
        function GetBool ( ItemNo : Longint ) : Boolean
        function GetClass ( ItemNo : Longint ) : TObject

        procedure SetInt ( ItemNo : Longint ; const Data : Longint )
        procedure SetUInt ( ItemNo : Longint ; const Data : Cardinal )
        {$IFNDEF PS_NOINT64}
        procedure SetInt64 ( ItemNo : Longint ; const Data : Int64 )
        {$ENDIF}
        procedure SetString ( ItemNo : Longint ; const Data : string )
        procedure SetAnsiString ( ItemNo : Longint ; const Data : tbtstring )
        {$IFNDEF PS_NOWIDESTRING}
        procedure SetWideString ( ItemNo : Longint ; const Data : tbtWideString )
        procedure SetUnicodeString ( ItemNo : Longint ; const Data : tbtunicodestring )
        {$ENDIF}
        procedure SetReal ( ItemNo : Longint ; const Data : Extended )
        procedure SetCurrency ( ItemNo : Longint ; const Data : Currency )
        procedure SetBool ( ItemNo : Longint ; const Data : Boolean )
        procedure SetClass ( ItemNo : Longint ; const Data : TObject )

        property Items [ I : Longint ] : PPSVariant read GetItem
        default

function PSErrorToString ( x : TPSError ; const Param : tbtstring ) : tbtstring
function TIFErrorToString ( x : TPSError ; const Param : tbtstring ) : tbtstring
function CreateHeapVariant ( aType : TPSTypeRec ) : PPSVariant
procedure DestroyHeapVariant ( v : PPSVariant )

procedure FreePIFVariantList ( l : TPSList )
procedure FreePSVariantList ( l : TPSList )

const
    ENoError = ERNoError

function PIFVariantToVariant ( Src : PIFVariant ; var Dest : Variant ) : Boolean
function VariantToPIFVariant ( Exec : TPSExec ; const Src : Variant ; Dest : PIFVariant ) : Boolean

function PSGetRecField ( const avar : TPSVariantIFC ; Fieldno : Longint ) : TPSVariantIFC
function PSGetArrayField ( const avar : TPSVariantIFC ; Fieldno : Longint ) : TPSVariantIFC
function NewTPSVariantRecordIFC ( avar : PPSVariant ; Fieldno : Longint ) : TPSVariantIFC

function NewTPSVariantIFC ( avar : PPSVariant ; varparam : boolean ) : TPSVariantIFC

function NewPPSVariantIFC ( avar : PPSVariant ; varparam : boolean ) : PPSVariantIFC

procedure DisposePPSVariantIFC ( aVar : PPSVariantIFC )

procedure DisposePPSVariantIFCList ( list : TPSList )

function PSGetObject ( Src : Pointer ; aType : TPSTypeRec ) : TObject
function PSGetUInt ( Src : Pointer ; aType : TPSTypeRec ) : Cardinal
{$IFNDEF PS_NOINT64}
function PSGetInt64 ( Src : Pointer ; aType : TPSTypeRec ) : Int64
{$ENDIF}
function PSGetReal ( Src : Pointer ; aType : TPSTypeRec ) : Extended
function PSGetCurrency ( Src : Pointer ; aType : TPSTypeRec ) : Currency
function PSGetInt ( Src : Pointer ; aType : TPSTypeRec ) : Longint
function PSGetString ( Src : Pointer ; aType : TPSTypeRec ) : string
function PSGetAnsiString ( Src : Pointer ; aType : TPSTypeRec ) : tbtString
{$IFNDEF PS_NOWIDESTRING}
function PSGetWideString ( Src : Pointer ; aType : TPSTypeRec ) : tbtWideString
function PSGetUnicodeString ( Src : Pointer ; aType : TPSTypeRec ) : tbtunicodestring
{$ENDIF}

procedure PSSetObject ( Src : Pointer ; aType : TPSTypeRec ; var Ok : Boolean ; Const val : TObject )
procedure PSSetUInt ( Src : Pointer ; aType : TPSTypeRec ; var Ok : Boolean ; const Val : Cardinal )
{$IFNDEF PS_NOINT64}
procedure PSSetInt64 ( Src : Pointer ; aType : TPSTypeRec ; var Ok : Boolean ; const Val : Int64 )
{$ENDIF}
procedure PSSetReal ( Src : Pointer ; aType : TPSTypeRec ; var Ok : Boolean ; const Val : Extended )
procedure PSSetCurrency ( Src : Pointer ; aType : TPSTypeRec ; var Ok : Boolean ; const Val : Currency )
procedure PSSetInt ( Src : Pointer ; aType : TPSTypeRec ; var Ok : Boolean ; const Val : Longint )
procedure PSSetString ( Src : Pointer ; aType : TPSTypeRec ; var Ok : Boolean ; const Val : String )
procedure PSSetAnsiString ( Src : Pointer ; aType : TPSTypeRec ; var Ok : Boolean ; const Val : tbtString )
{$IFNDEF PS_NOWIDESTRING}
procedure PSSetWideString ( Src : Pointer ; aType : TPSTypeRec ; var Ok : Boolean ; const Val : tbtWideString )
procedure PSSetUnicodeString ( Src : Pointer ; aType : TPSTypeRec ; var Ok : Boolean ; const Val : tbtunicodestring )
{$ENDIF}

procedure VNSetPointerTo ( const Src : TPSVariantIFC ; Data : Pointer ; aType : TPSTypeRec )

function VNGetUInt ( const Src : TPSVariantIFC ) : Cardinal
{$IFNDEF PS_NOINT64}
function VNGetInt64 ( const Src : TPSVariantIFC ) : Int64
{$ENDIF}
function VNGetReal ( const Src : TPSVariantIFC ) : Extended
function VNGetCurrency ( const Src : TPSVariantIFC ) : Currency
function VNGetInt ( const Src : TPSVariantIFC ) : Longint
function VNGetString ( const Src : TPSVariantIFC ) : String
function VNGetAnsiString ( const Src : TPSVariantIFC ) : tbtString
{$IFNDEF PS_NOWIDESTRING}
function VNGetWideString ( const Src : TPSVariantIFC ) : tbtWideString
function VNGetUnicodeString ( const Src : TPSVariantIFC ) : tbtunicodestring
{$ENDIF}

procedure VNSetUInt ( const Src : TPSVariantIFC ; const Val : Cardinal )
{$IFNDEF PS_NOINT64}
procedure VNSetInt64 ( const Src : TPSVariantIFC ; const Val : Int64 )
{$ENDIF}
procedure VNSetReal ( const Src : TPSVariantIFC ; const Val : Extended )
procedure VNSetCurrency ( const Src : TPSVariantIFC ; const Val : Currency )
procedure VNSetInt ( const Src : TPSVariantIFC ; const Val : Longint )
procedure VNSetString ( const Src : TPSVariantIFC ; const Val : String )
procedure VNSetAnsiString ( const Src : TPSVariantIFC ; const Val : tbtString )
{$IFNDEF PS_NOWIDESTRING}
procedure VNSetWideString ( const Src : TPSVariantIFC ; const Val : tbtWideString )
procedure VNSetUnicodeString ( const Src : TPSVariantIFC ; const Val : tbtunicodestring )
{$ENDIF}

function VGetUInt ( const Src : PIFVariant ) : Cardinal
{$IFNDEF PS_NOINT64}
function VGetInt64 ( const Src : PIFVariant ) : Int64
{$ENDIF}
function VGetReal ( const Src : PIFVariant ) : Extended
function VGetCurrency ( const Src : PIFVariant ) : Currency
function VGetInt ( const Src : PIFVariant ) : Longint
function VGetString ( const Src : PIFVariant ) : String
function VGetAnsiString ( const Src : PIFVariant ) : tbtString
{$IFNDEF PS_NOWIDESTRING}
function VGetWideString ( const Src : PIFVariant ) : tbtWideString
function VGetUnicodeString ( const Src : PIFVariant ) : tbtunicodestring
{$ENDIF}

procedure VSetPointerTo ( const Src : PIFVariant ; Data : Pointer ; aType : TPSTypeRec )
procedure VSetUInt ( const Src : PIFVariant ; const Val : Cardinal )
{$IFNDEF PS_NOINT64}
procedure VSetInt64 ( const Src : PIFVariant ; const Val : Int64 )
{$ENDIF}
procedure VSetReal ( const Src : PIFVariant ; const Val : Extended )
procedure VSetCurrency ( const Src : PIFVariant ; const Val : Currency )
procedure VSetInt ( const Src : PIFVariant ; const Val : Longint )
procedure VSetString ( const Src : PIFVariant ; const Val : string )
procedure VSetAnsiString ( const Src : PIFVariant ; const Val : tbtString )
{$IFNDEF PS_NOWIDESTRING}
procedure VSetWideString ( const Src : PIFVariant ; const Val : tbtWideString )
procedure VSetUnicodeString ( const Src : PIFVariant ; const Val : tbtunicodestring )
{$ENDIF}

type

    EPSException = class ( Exception ):
        private
        FProcPos : Cardinal
        FProcNo : Cardinal
        FExec : TPSExec
        public

        constructor Create ( const Error : tbtstring ; Exec : TPSExec ; Procno , ProcPos : Cardinal )

        property ProcNo : Cardinal read FProcNo

        property ProcPos : Cardinal read FProcPos

        property Exec : TPSExec read FExec

    TPSRuntimeClass = class:
        protected
        FClassName : tbtstring
        FClassNameHash : Longint

        FClassItems : TPSList
        FClass : TClass

        FEndOfVmt : Longint
        public

        procedure RegisterConstructor ( ProcPtr : Pointer ; const Name : tbtstring )

        procedure RegisterVirtualConstructor ( ProcPtr : Pointer ; const Name : tbtstring )

        procedure RegisterMethod ( ProcPtr : Pointer ; const Name : tbtstring )

        procedure RegisterMethodName ( const Name : tbtstring ; ProcPtr : TPSProcPtr ; Ext1 , Ext2 : Pointer )

        procedure RegisterVirtualMethod ( ProcPtr : Pointer ; const Name : tbtstring )

        procedure RegisterVirtualAbstractMethod ( ClassDef : TClass ; ProcPtr : Pointer ; const Name : tbtstring )

        procedure RegisterPropertyHelper ( ReadFunc , WriteFunc : Pointer ; const Name : tbtstring )

        procedure RegisterPropertyHelperName ( ReadFunc , WriteFunc : Pointer ; const Name : tbtstring )

        procedure RegisterPropertyNameHelper ( const Name : tbtstring ; ProcPtr : TPSProcPtr ; ExtRead1 , ExtRead2 , ExtWrite1 , ExtWrite2 : Pointer ); overload;
        procedure RegisterPropertyNameHelper ( const Name : tbtstring ; ProcReadPtr , ProcWritePtr : TPSProcPtr ; ExtRead1 , ExtRead2 , ExtWrite1 , ExtWrite2 : Pointer ); overload;
        procedure RegisterEventPropertyHelper ( ReadFunc , WriteFunc : Pointer ; const Name : tbtstring )

        constructor Create ( aClass : TClass ; const AName : tbtstring )

        destructor Destroy; override;

    TPSRuntimeClassImporter = class:
        private
        FClasses : TPSList
        public

        constructor Create

        constructor CreateAndRegister ( Exec : TPSExec ; AutoFree : Boolean )

        destructor Destroy; override;
        function Add ( aClass : TClass ) : TPSRuntimeClass

        function Add2 ( aClass : TClass ; const Name : tbtstring ) : TPSRuntimeClass

        procedure Clear

        function FindClass ( const Name : tbtstring ) : TPSRuntimeClass
    TIFPSRuntimeClassImporter = TPSRuntimeClassImporter
    TPSResourceFreeProc = procedure ( Sender : TPSExec ; P : TPSRuntimeClassImporter )

procedure RegisterClassLibraryRuntime ( SE : TPSExec ; Importer : TPSRuntimeClassImporter )

procedure SetVariantToClass ( V : PIFVariant ; Cl : TObject )
{$IFNDEF PS_NOINTERFACES}
procedure SetVariantToInterface ( V : PIFVariant ; Cl : IUnknown )
{$ENDIF}

procedure MyAllMethodsHandler

function GetMethodInfoRec ( SE : TPSExec ; ProcNo : Cardinal ) : Pointer

function MkMethod ( FSE : TPSExec ; No : Cardinal ) : TMethod

type
    TIFInternalProcRec = TPSInternalProcRec
    TIFError = TPSError
    TIFStatus = TPSStatus
    TIFPSExec = TPSExec
    TIFPSStack = TPSStack
    TIFTypeRec = TPSTypeRec

    TPSCallingConvention = uPSUtils . TPSCallingConvention
const

    cdRegister = uPSUtils . cdRegister

    cdPascal = uPSUtils . cdPascal

    cdCdecl = uPSUtils . cdCdecl

    cdStdCall = uPSUtils . cdStdCall

    InvalidVal = Cardinal ( - 1 )

function PSDynArrayGetLength ( arr : Pointer ; aType : TPSTypeRec ) : Longint
procedure PSDynArraySetLength ( var arr : Pointer ; aType : TPSTypeRec ; NewLength : Longint )

function GetPSArrayLength ( Arr : PIFVariant ) : Longint
procedure SetPSArrayLength ( Arr : PIFVariant ; NewLength : Longint )

function PSVariantToString ( const p : TPSVariantIFC ; const ClassProperties : tbtstring ) : tbtstring
function MakeString ( const s : tbtstring ) : tbtstring
{$IFNDEF PS_NOWIDESTRING}
function MakeWString ( const s : tbtunicodestring ) : tbtstring
{$ENDIF}

{$IFNDEF PS_NOIDISPATCH}
function IDispatchInvoke ( Self : IDispatch ; PropertySet : Boolean ; const Name : tbtString ; const Par : array of Variant ) : Variant
{$ENDIF}

implementation
uses TypInfo {$IFDEF DELPHI3UP} {$IFNDEF FPC} {$IFNDEF KYLIX} , ComObj {$ENDIF} {$ENDIF} {$ENDIF} {$IFDEF PS_FPC_HAS_COM} , ComObj {$ENDIF} {$IFDEF DELPHI_TOKYO_UP} , AnsiStrings {$ENDIF}

{$IFDEF DELPHI3UP }
resourcestring
    {$ELSE }
const
    {$ENDIF }

    RPS_UnknownIdentifier = 'Unknown Identifier'
    RPS_Exception = 'Exception: %s'
    RPS_Invalid = '[Invalid]'

    //- PSErrorToString
    RPS_NoError = 'No Error'
    RPS_CannotImport = 'Cannot Import %s'
    RPS_InvalidType = 'Invalid Type'
    RPS_InternalError = 'Internal error'
    RPS_InvalidHeader = 'Invalid Header'
    RPS_InvalidOpcode = 'Invalid Opcode'
    RPS_InvalidOpcodeParameter = 'Invalid Opcode Parameter'
    RPS_NoMainProc = 'no Main Proc'
    RPS_OutOfGlobalVarsRange = 'Out of Global Vars range'
    RPS_OutOfProcRange = 'Out of Proc Range'
    RPS_OutOfRange = 'Out Of Range'
    RPS_OutOfStackRange = 'Out Of Stack Range'
    RPS_TypeMismatch = 'Type Mismatch'
    RPS_UnexpectedEof = 'Unexpected End Of File'
    RPS_VersionError = 'Version error'
    RPS_DivideByZero = 'divide by Zero'
    RPS_MathError = 'Math error'
    RPS_CouldNotCallProc = 'Could not call proc'
    RPS_OutofRecordRange = 'Out of Record Fields Range'
    RPS_NullPointerException = 'Null Pointer Exception'
    RPS_NullVariantError = 'Null variant error'
    RPS_OutOfMemory = 'Out Of Memory'
    RPS_InterfaceNotSupported = 'Interface not supported'
    RPS_UnknownError = 'Unknown error'

    RPS_InvalidVariable = 'Invalid variable'
    RPS_InvalidArray = 'Invalid array'
    RPS_OLEError = 'OLE error %.8x'
    RPS_UnknownProcedure = 'Unknown procedure'
    RPS_NotEnoughParameters = 'Not enough parameters'
    RPS_InvalidParameter = 'Invalid parameter'
    RPS_TooManyParameters = 'Too many parameters'
    RPS_OutOfStringRange = 'Out of string range'
    RPS_CannotCastInterface = 'Cannot cast an interface'
    RPS_CannotCastObject = 'Cannot cast an object'
    RPS_CapacityLength = 'Capacity < Length'
    RPS_CanOnlySendLastItem = 'Can only remove last item from stack'
    RPS_NILInterfaceException = 'Nil interface'
    RPS_UnknownMethod = 'Unknown method'

type
    PPSExportedVar = ^ TPSExportedVar
    TPSExportedVar = record:
        FName : tbtstring
        FNameHash : Longint
        FVarNo : Cardinal
    PRaiseFrame = ^ TRaiseFrame
    TRaiseFrame = record:
        NextRaise : PRaiseFrame
        ExceptAddr : Pointer
        ExceptObject : TObject
        ExceptionRecord : Pointer
    TPSExceptionHandler = class:
        CurrProc : TPSInternalProcRec
        BasePtr , StackSize : Cardinal
        FinallyOffset , ExceptOffset , Finally2Offset , EndOfBlock : Cardinal
        ExceptionData : TPSError
        ExceptionObject : TObject
        ExceptionParam : tbtString
        destructor Destroy; override;
    TPSHeader = packed record:
        HDR : Cardinal
        PSBuildNo : Cardinal
        TypeCount : Cardinal
        ProcCount : Cardinal
        VarCount : Cardinal
        MainProcNo : Cardinal
        ImportTableSize : Cardinal

    TPSExportItem = packed record:
        ProcNo : Cardinal
        NameLength : Cardinal
        DeclLength : Cardinal

    TPSType = packed record:
        BaseType : TPSBaseType
    TPSProc = packed record:
        Flags : Byte

    TPSVar = packed record:
        TypeNo : Cardinal
        Flags : Byte
    PSpecialProc = ^ TSpecialProc
    TSpecialProc = record:
        P : TPSOnSpecialProcImport
        namehash : Longint
        Name : tbtstring
        tag : pointer

destructor TPSExceptionHandler . Destroy:
    ExceptionObject . Free
    inherited

procedure P_CM_A:
procedure P_CM_CA:
procedure P_CM_P:
procedure P_CM_PV:
procedure P_CM_PO:
procedure P_CM_C:
procedure P_CM_G:
procedure P_CM_CG:
procedure P_CM_CNG:
procedure P_CM_R:
procedure P_CM_ST:
procedure P_CM_PT:
procedure P_CM_CO:
procedure P_CM_CV:
procedure P_CM_SP:
procedure P_CM_BN:
procedure P_CM_VM:
procedure P_CM_SF:
procedure P_CM_FG:
procedure P_CM_PUEXH:
procedure P_CM_POEXH:
procedure P_CM_IN:
procedure P_CM_SPB:
procedure P_CM_INC:
procedure P_CM_DEC:

function IntPIFVariantToVariant ( Src : pointer ; aType : TPSTypeRec ; var Dest : Variant ) : Boolean; forward;
procedure Set_Union ( Dest , Src : PByteArray ; ByteSize : Integer ):
    var
        i : Longint
    for i := ByteSize - 1 downto 0 do:
        Dest ^ [ i ] := Dest ^ [ i ] or Src ^ [ i ]

procedure Set_Diff ( Dest , Src : PByteArray ; ByteSize : Integer ):
    var
        i : Longint
    for i := ByteSize - 1 downto 0 do:
        Dest ^ [ i ] := Dest ^ [ i ] and not Src ^ [ i ]

procedure Set_Intersect ( Dest , Src : PByteArray ; ByteSize : Integer ):
    var
        i : Longint
    for i := ByteSize - 1 downto 0 do:
        Dest ^ [ i ] := Dest ^ [ i ] and Src ^ [ i ]

procedure Set_Subset ( Dest , Src : PByteArray ; ByteSize : Integer ; var Val : Boolean ):
    var
        i : Integer
    for i := ByteSize - 1 downto 0 do:
        if not ( Src ^ [ i ] and Dest ^ [ i ] = Dest ^ [ i ] ) then:
            Val := False
            exit
    Val := True

procedure Set_Equal ( Dest , Src : PByteArray ; ByteSize : Integer ; var Val : Boolean ):
    var
        i : Longint
    for i := ByteSize - 1 downto 0 do:
        if Dest ^ [ i ] <> Src ^ [ i ] then:
            Val := False
            exit
    val := True

procedure Set_membership ( Item : Longint ; Src : PByteArray ; var Val : Boolean ):
    Val := ( Src ^ [ Item shr 3 ] and ( 1 shl ( Item and 7 ) ) ) <> 0

procedure RCIFreeProc ( Sender : TPSExec ; P : TPSRuntimeClassImporter ):
    p . Free

function Trim ( const s : tbtstring ) : tbtstring:
    Result := s
    while ( Length ( result ) > 0 ) and ( Result [ 1 ] = #32 ) do:
        Delete ( Result , 1 , 1 )
    while ( Length ( result ) > 0 ) and ( Result [ Length ( Result ) ] = #32 ) do:
        Delete ( Result , Length ( Result ) , 1 )
(*function FloatToStr(E: Extended): tbtstring;
begin
  Result := Sysutils.FloatToStr(e);
end;*)

//-------------------------------------------------------------------

function Padl ( s : tbtstring ; i : longInt ) : tbtstring:
    result := StringOfChar ( tbtchar ( ' ' ) , i - length ( s ) ) + s
//-------------------------------------------------------------------

function Padz ( s : tbtString ; i : longInt ) : tbtString:
    result := StringOfChar ( tbtchar ( '0' ) , i - length ( s ) ) + s
//-------------------------------------------------------------------

function Padr ( s : tbtString ; i : longInt ) : tbtString:
    result := s + StringOfChar ( tbtchar ( ' ' ) , i - Length ( s ) )
//-------------------------------------------------------------------

{$IFNDEF PS_NOWIDESTRING}
function wPadl ( s : tbtwidestring ; i : longInt ) : tbtwidestring:
    result := StringOfChar ( tbtwidechar ( ' ' ) , i - length ( s ) ) + s
//-------------------------------------------------------------------

function wPadz ( s : tbtwidestring ; i : longInt ) : tbtwidestring:
    result := StringOfChar ( tbtwidechar ( '0' ) , i - length ( s ) ) + s
//-------------------------------------------------------------------

function wPadr ( s : tbtwidestring ; i : longInt ) : tbtwidestring:
    result := s + StringOfChar ( tbtwidechar ( ' ' ) , i - Length ( s ) )

function uPadl ( s : tbtunicodestring ; i : longInt ) : tbtunicodestring:
    result := StringOfChar ( tbtwidechar ( ' ' ) , i - length ( s ) ) + s
//-------------------------------------------------------------------

function uPadz ( s : tbtunicodestring ; i : longInt ) : tbtunicodestring:
    result := StringOfChar ( tbtwidechar ( '0' ) , i - length ( s ) ) + s
//-------------------------------------------------------------------

function uPadr ( s : tbtunicodestring ; i : longInt ) : tbtunicodestring:
    result := s + StringOfChar ( tbtwidechar ( ' ' ) , i - Length ( s ) )

{$ENDIF}
{$IFNDEF PS_NOWIDESTRING}
function MakeWString ( const s : tbtunicodestring ) : tbtString:
    var
        i : Longint
        e : tbtString
        b : boolean
    Result := tbtString ( s )
    i := 1
    b := false
    while i <= length ( result ) do:
        if Result [ i ] = '''' then:
            if not b then:
                b := true
                Insert ( '''' , Result , i )
                inc ( i )
            Insert ( '''' , Result , i )
            inc ( i , 2 )
        else if ( Result [ i ] < #32 ) or ( Result [ i ] > #255 ) then:
            e := '#' + inttostr ( ord ( Result [ i ] ) )
            Delete ( Result , i , 1 )
            if b then:
                b := false
                Insert ( '''' , Result , i )
                inc ( i )
            Insert ( e , Result , i )
            inc ( i , length ( e ) )
        else:
            if not b then:
                b := true
                Insert ( '''' , Result , i )
                inc ( i , 2 )
            else:
                inc ( i )
    if b then:
        Result := Result + ''''
    if Result = '' then:
        Result := ''''''
{$ENDIF}
function MakeString ( const s : tbtString ) : tbtString:
    var
        i : Longint
        e : tbtString
        b : boolean
    Result := s
    i := 1
    b := false
    while i <= length ( result ) do:
        if Result [ i ] = '''' then:
            if not b then:
                b := true
                Insert ( '''' , Result , i )
                inc ( i )
            Insert ( '''' , Result , i )
            inc ( i , 2 )
        else if ( Result [ i ] < #32 ) then:
            e := '#' + inttostr ( ord ( Result [ i ] ) )
            Delete ( Result , i , 1 )
            if b then:
                b := false
                Insert ( '''' , Result , i )
                inc ( i )
            Insert ( e , Result , i )
            inc ( i , length ( e ) )
        else:
            if not b then:
                b := true
                Insert ( '''' , Result , i )
                inc ( i , 2 )
            else:
                inc ( i )
    if b then:
        Result := Result + ''''
    if Result = '' then:
        Result := ''''''

function SafeStr ( const s : tbtString ) : tbtString:
    var
        i : Longint
    Result := s
    for i := 1 to length ( s ) do:
        if s [ i ] in [ #0 .. #31 ] then:
            Result := Copy ( s , 1 , i - 1 )
            exit

function PropertyToString ( Instance : TObject ; PName : tbtString ) : tbtString:
    var
        s : tbtString
        i : Longint
        PP : PPropInfo
    if PName = '' then:
        Result := tbtString ( Instance . ClassName )
        exit
    while Length ( PName ) > 0 do:
        i := pos ( tbtChar ( '.' ) , pname )
        if i = 0 then:
            s := Trim ( PNAme )
            pname := ''
        else:
            s := trim ( Copy ( PName , 1 , i - 1 ) )
            Delete ( PName , 1 , i )
        pp := GetPropInfo ( PTypeInfo ( Instance . ClassInfo ) , string ( s ) )
        if pp = nil then:
            Result := tbtstring ( RPS_UnknownIdentifier )
            exit

        case pp ^ . PropType ^ . Kind of:
            tkInteger:
                Result := IntToStr ( GetOrdProp ( Instance , pp ) )
                exit
            tkChar:
                Result := '#' + IntToStr ( GetOrdProp ( Instance , pp ) )
                exit
            tkEnumeration:
                Result := tbtstring ( GetEnumName ( pp ^ . PropType {$IFNDEF FPC} {$IFDEF DELPHI3UP} ^ {$ENDIF} {$ENDIF} , GetOrdProp ( Instance , pp ) ) )
                exit
            tkFloat:
                Result := FloatToStr ( GetFloatProp ( Instance , PP ) )
                exit
            tkString , tkLString:
                Result := '''' + tbtString ( GetStrProp ( Instance , PP ) ) + ''''
                exit
            tkSet:
                Result := '[Set]'
                exit
            tkClass:
                Instance := TObject ( GetOrdProp ( Instance , pp ) )
            tkMethod:
                Result := '[Method]'
                exit
            tkVariant:
                Result := '[Variant]'
                exit
            {$IFDEF DELPHI6UP}
            {$IFNDEF PS_NOWIDESTRING}
            tkWString:
                Result := '''' + tbtString ( GetWideStrProp ( Instance , pp ) ) + ''''
                exit
            {$IFDEF DELPHI2009UP}
            tkUString:
                Result := '''' + tbtString ( {$IFDEF DELPHI_TOKYO_UP} GetStrProp {$ELSE} GetUnicodeStrProp {$ENDIF} ( Instance , pp ) ) + ''''
                exit
            {$ENDIF}
            {$ENDIF}
            {$ENDIF}
            else:
                Result := '[Unknown]'
                exit
        if Instance = nil then:
            result := 'nil'
            exit
    Result := tbtstring ( Instance . ClassName )

function ClassVariantInfo ( const pvar : TPSVariantIFC ; const PropertyName : tbtString ) : tbtString:
    if pvar . aType . BaseType = btClass then:
        if TObject ( pvar . Dta ^ ) = nil then:
            Result := 'nil'
        else:
            Result := PropertyToString ( TObject ( pvar . Dta ^ ) , PropertyName )
    else if pvar . atype . basetype = btInterface then:
        Result := 'Interface'
    else:
        Result := tbtstring ( RPS_InvalidType )

function PSVariantToString ( const p : TPSVariantIFC ; const ClassProperties : tbtString ) : tbtString:
    var
        i , n : Longint
    if p . Dta = nil then:
        Result := 'nil'
        exit
    if ( p . aType . BaseType = btVariant ) then:
        try:
            if TVarData ( p . Dta ^ ) . VType = varDispatch then:
                Result := 'Variant(IDispatch)'
            else if TVarData ( p . Dta ^ ) . VType = varNull then:
                REsult := 'Null'
            else if ( TVarData ( p . Dta ^ ) . VType = varOleStr ) then:
                {$IFDEF PS_NOWIDESTRING}
                Result := MakeString ( Variant ( p . Dta ^ ) )
                {$ELSE}
                Result := MakeWString ( variant ( p . dta ^ ) )
                {$ENDIF}
            else if TVarData ( p . Dta ^ ) . VType = varString then:
                Result := MakeString ( tbtstring ( variant ( p . Dta ^ ) ) )
            else:
                Result := tbtstring ( Variant ( p . Dta ^ ) )
        except:
            on e : Exception do Result := tbtstring ( Format ( RPS_Exception , [ e . Message ] ) )
        exit
    case p . aType . BaseType of:
        btProcptr:
            Result := 'Proc: ' + inttostr ( tbtu32 ( p . Dta ^ ) )
        btU8:
            str ( tbtu8 ( p . dta ^ ) , Result )
        btS8:
            str ( tbts8 ( p . dta ^ ) , Result )
        btU16:
            str ( tbtu16 ( p . dta ^ ) , Result )
        btS16:
            str ( tbts16 ( p . dta ^ ) , Result )
        btU32:
            str ( tbtu32 ( p . dta ^ ) , Result )
        btS32:
            str ( tbts32 ( p . dta ^ ) , Result )
        btSingle:
            str ( tbtsingle ( p . dta ^ ) , Result )
        btDouble:
            str ( tbtdouble ( p . dta ^ ) , Result )
        btExtended:
            str ( tbtextended ( p . dta ^ ) , Result )
        btString:
            Result := makestring ( tbtString ( p . dta ^ ) )
        btPChar:
            if PansiChar ( p . dta ^ ) = nil then:
                Result := 'nil'
            else:
                Result := MakeString ( PAnsiChar ( p . dta ^ ) )
        btchar:
            Result := MakeString ( tbtchar ( p . dta ^ ) )
        {$IFNDEF PS_NOWIDESTRING}
        btwidechar:
            Result := MakeWString ( tbtwidechar ( p . dta ^ ) )
        btWideString:
            Result := MakeWString ( tbtwidestring ( p . dta ^ ) )
        btUnicodeString:
            Result := MakeWString ( tbtUnicodeString ( p . dta ^ ) )
        {$ENDIF}
        {$IFNDEF PS_NOINT64}
        btS64:
            str ( tbts64 ( p . dta ^ ) , Result )
        {$ENDIF}
        btStaticArray , btArray:
            Result := ''
            if p . aType . BaseType = btStaticArray then:
                n := TPSTypeRec_StaticArray ( p . aType ) . Size
            else:
                n := PSDynArrayGetLength ( Pointer ( p . dta ^ ) , p . aType )
            for i := 0 to n - 1 do:
                if Result <> '' then:
                    Result := Result + ', '
                Result := Result + PSVariantToString ( PSGetArrayField ( p , i ) , '' )
            Result := '[' + Result + ']'
        btRecord:
            Result := ''
            n := TPSTypeRec_Record ( p . aType ) . FFieldTypes . Count
            for i := 0 to n - 1 do:
                if Result <> '' then:
                    Result := Result + ', '
                Result := Result + PSVariantToString ( PSGetRecField ( p , i ) , '' )
            Result := '(' + Result + ')'
        btPointer:
            Result := 'Nil'
        btClass , btInterface:
            Result := ClassVariantInfo ( p , ClassProperties )
        else:
            Result := tbtString ( RPS_Invalid )

function TIFErrorToString ( x : TPSError ; const Param : tbtString ) : tbtString:
    Result := PSErrorToString ( x , param )

function PSErrorToString ( x : TPSError ; const Param : tbtString ) : tbtString:
    case x of:
        ErNoError:
            Result := tbtString ( RPS_NoError )
        erCannotImport:
            Result := tbtString ( Format ( RPS_CannotImport , [ Safestr ( Param ) ] ) )
        erInvalidType:
            Result := tbtString ( RPS_InvalidType )
        ErInternalError:
            Result := tbtString ( RPS_InternalError )
        erInvalidHeader:
            Result := tbtString ( RPS_InvalidHeader )
        erInvalidOpcode:
            Result := tbtString ( RPS_InvalidOpcode )
        erInvalidOpcodeParameter:
            Result := tbtString ( RPS_InvalidOpcodeParameter )
        erNoMainProc:
            Result := tbtString ( RPS_NoMainProc )
        erOutOfGlobalVarsRange:
            Result := tbtString ( RPS_OutOfGlobalVarsRange )
        erOutOfProcRange:
            Result := tbtString ( RPS_OutOfProcRange )
        ErOutOfRange:
            Result := tbtString ( RPS_OutOfRange )
        erOutOfStackRange:
            Result := tbtString ( RPS_OutOfStackRange )
        ErTypeMismatch:
            Result := tbtString ( RPS_TypeMismatch )
        erUnexpectedEof:
            Result := tbtString ( RPS_UnexpectedEof )
        erVersionError:
            Result := tbtString ( RPS_VersionError )
        ErDivideByZero:
            Result := tbtString ( RPS_DivideByZero )
        erMathError:
            Result := tbtString ( RPS_MathError )
        erCouldNotCallProc:
            Result := tbtString ( RPS_CouldNotCallProc )
            if ( Param <> '' ) then:
                Result := result + ' (' + Param + ')'
        erOutofRecordRange:
            Result := tbtString ( RPS_OutofRecordRange )
        erNullPointerException:
            Result := tbtString ( RPS_NullPointerException )
        erNullVariantError:
            Result := tbtString ( RPS_NullVariantError )
        erOutOfMemory:
            Result := tbtString ( RPS_OutOfMemory )
        erException:
            Result := tbtString ( Format ( RPS_Exception , [ Param ] ) )
        erInterfaceNotSupported:
            Result := tbtString ( RPS_InterfaceNotSupported )
        erCustomError:
            Result := Param
        else:
            Result := tbtString ( RPS_UnknownError )
    //

procedure TPSTypeRec . CalcSize:
    case BaseType of:
        btVariant:
            FRealSize := sizeof ( Variant )
        btChar , bts8 , btU8:
            FrealSize := 1
        {$IFNDEF PS_NOWIDESTRING}
        btWideChar , {$ENDIF} bts16 , btU16:
            FrealSize := 2
        {$IFNDEF PS_NOWIDESTRING}
        btWideString , btUnicodeString , {$ENDIF} {$IFNDEF PS_NOINTERFACES} btInterface , {$ENDIF} btclass , btPChar , btString:
            FrealSize := PointerSize
        btSingle , bts32 , btU32:
            FRealSize := 4
        btProcPtr:
            FRealSize := 3 * sizeof ( Pointer )
        btCurrency:
            FrealSize := Sizeof ( Currency )
        btPointer:
            FRealSize := 3 * sizeof ( Pointer )
        // ptr, type, freewhendone
        btDouble {$IFNDEF PS_NOINT64} , bts64 {$ENDIF}:
            FrealSize := 8
        btExtended:
            FrealSize := SizeOf ( Extended )
        btReturnAddress:
            FrealSize := Sizeof ( TBTReturnAddress )
        else:
            FrealSize := 0

constructor TPSTypeRec . Create ( Owner : TPSExec ):
    inherited Create
    FAttributes := TPSRuntimeAttributes . Create ( Owner )

destructor TPSTypeRec . Destroy:
    FAttributes . Free
    inherited destroy

{ TPSTypeRec_Record }

procedure TPSTypeRec_Record . CalcSize:
    inherited
    FrealSize := TPSTypeRec ( FFieldTypes [ FFieldTypes . Count - 1 ] ) . RealSize + IPointer ( RealFieldOffsets [ RealFieldOffsets . Count - 1 ] )

constructor TPSTypeRec_Record . Create ( Owner : TPSExec ):
    inherited Create ( Owner )
    FRealFieldOffsets := TPSList . Create
    FFieldTypes := TPSList . Create

destructor TPSTypeRec_Record . Destroy:
    FFieldTypes . Free
    FRealFieldOffsets . Free
    inherited Destroy

const
    RTTISize = sizeof ( TPSVariant )

procedure InitializeVariant ( p : Pointer ; aType : TPSTypeRec ):
    var
        t : TPSTypeRec
        i : Longint
    case aType . BaseType of:
        btChar , bts8 , btU8:
            tbtu8 ( p ^ ) := 0
        {$IFNDEF PS_NOWIDESTRING}
        btWideChar , {$ENDIF} bts16 , btU16:
            tbtu16 ( p ^ ) := 0
        btSingle:
            TbtSingle ( P ^ ) := 0
        bts32 , btU32:
            TbtU32 ( P ^ ) := 0
        btPChar , btString , {$IFNDEF PS_NOWIDESTRING} btUnicodeString , btWideString , {$ENDIF} btClass , btInterface , btArray:
            Pointer ( P ^ ) := nil
        btPointer:
            Pointer ( p ^ ) := nil
            Pointer ( Pointer ( IPointer ( p ) + PointerSize ) ^ ) := nil
            Pointer ( Pointer ( IPointer ( p ) + ( 2 * PointerSize ) ) ^ ) := nil
        btProcPtr:
            Longint ( p ^ ) := 0
            Pointer ( Pointer ( IPointer ( p ) + PointerSize ) ^ ) := nil
            Pointer ( Pointer ( IPointer ( p ) + ( 2 * PointerSize ) ) ^ ) := nil
        btCurrency:
            tbtCurrency ( P ^ ) := 0
        btDouble {$IFNDEF PS_NOINT64} , bts64 {$ENDIF}:
            {$IFNDEF PS_NOINT64}
            tbtS64 ( P ^ ) := 0
            {$ELSE}
            tbtdouble ( p ^ ) := 0
            {$ENDIF}
        btExtended:
            tbtExtended ( p ^ ) := 0
        btVariant:
            Initialize ( Variant ( p ^ ) )
        btReturnAddress:;
        // there is no point in initializing a return address
        btRecord:
            for i := 0 to TPSTypeRec_Record ( aType ) . FFieldTypes . Count - 1 do:
                t := TPSTypeRec_Record ( aType ) . FieldTypes [ i ]
                InitializeVariant ( P , t )
                p := Pointer ( IPointer ( p ) + t . FrealSize )
        btStaticArray:
            t := TPSTypeRec_Array ( aType ) . ArrayType
            for i := 0 to TPSTypeRec_StaticArray ( aType ) . Size - 1 do:
                InitializeVariant ( p , t )
                p := Pointer ( IPointer ( p ) + t . RealSize )
        btSet:
            FillChar ( p ^ , TPSTypeRec_Set ( aType ) . RealSize , 0 )

procedure DestroyHeapVariant2 ( v : Pointer ; aType : TPSTypeRec ); forward;
const
    NeedFinalization = [ btStaticArray , btRecord , btArray , btPointer , btVariant {$IFNDEF PS_NOINTERFACES} , btInterface {$ENDIF} , btString {$IFNDEF PS_NOWIDESTRING} , btUnicodestring , btWideString {$ENDIF} ]

type
    TDynArrayRecHeader = packed record {$ifdef FPC}:
        // Delphi XE2+ expects 16 byte align
        /// dynamic array reference count (basic garbage memory mechanism)
        /// length in element count
        // - size in bytes = length*ElemSize
        refCnt : ptrint ; high : tdynarrayindex ; {$else} {$ifdef CPUX64} _Padding : LongInt ; {$endif} refCnt : Longint ; length : IPointer
        {$endif}
    TDynArrayRec = packed record:
        header : TDynArrayRecHeader
        datas : pointer
    PDynArrayRec = ^ TDynArrayRec

procedure FinalizeVariant ( p : Pointer ; aType : TPSTypeRec ):
    var
        t : TPSTypeRec
        elsize : Cardinal
        i , l : Longint
        darr : PDynArrayRec
    case aType . BaseType of:
        btString:
            tbtString ( p ^ ) := ''
        {$IFNDEF PS_NOWIDESTRING}
        btWideString:
            tbtwidestring ( p ^ ) := ''
        btUnicodeString:
            tbtunicodestring ( p ^ ) := ''
        {$ENDIF}
        {$IFNDEF PS_NOINTERFACES}
        btInterface:
            {$IFNDEF DELPHI3UP}
            if IUnknown ( p ^ ) <> nil then:
                IUnknown ( p ^ ) . Release
            {$ENDIF}
            IUnknown ( p ^ ) := nil
        {$ENDIF}
        btVariant:
            try:
                Finalize ( Variant ( p ^ ) )
            except:
        btPointer:
            if Pointer ( Pointer ( IPointer ( p ) + PointerSize2 ) ^ ) <> nil then:
                DestroyHeapVariant2 ( Pointer ( p ^ ) , Pointer ( Pointer ( IPointer ( p ) + PointerSize ) ^ ) )
                Pointer ( p ^ ) := nil
        btArray:
            if IPointer ( P ^ ) = 0 then:
                exit
            darr := PDynArrayRec ( IPointer ( p ^ ) - sizeof ( TDynArrayRecHeader ) )
            if darr ^ . header . refCnt < 0 then:
                exit
            // refcount < 0 means don't free
            Dec ( darr ^ . header . refCnt )
            if darr ^ . header . refCnt <> 0 then:
                exit
            t := TPSTypeRec_Array ( aType ) . ArrayType
            elsize := t . RealSize
            {$IFDEF FPC}
            l := darr ^ . header . high + 1
            {$ELSE}
            l := darr ^ . header . length
            {$ENDIF FPC}
            darr := @ darr ^ . datas
            case t . BaseType of:
                btString , {$IFNDEF PS_NOWIDESTRING} btUnicodeString , btWideString , {$ENDIF} {$IFNDEF PS_NOINTERFACES} btInterface , {$ENDIF} btArray , btStaticArray , btRecord , btPointer , btVariant:
                    for i := 0 to l - 1 do:
                        FinalizeVariant ( darr , t )
                        darr := Pointer ( IPointer ( darr ) + elsize )
            FreeMem ( Pointer ( IPointer ( p ^ ) - SizeOf ( TDynArrayRecHeader ) ) , IPointer ( Cardinal ( l ) * elsize ) + SizeOf ( TDynArrayRecHeader ) )
            Pointer ( P ^ ) := nil
        btRecord:
            for i := 0 to TPSTypeRec_Record ( aType ) . FFieldTypes . Count - 1 do:
                t := TPSTypeRec_Record ( aType ) . FieldTypes [ i ]
                case t . BaseType of:
                    btString , {$IFNDEF PS_NOWIDESTRING} btUnicodeString , btWideString , {$ENDIF} {$IFNDEF PS_NOINTERFACES} btInterface , {$ENDIF} btArray , btStaticArray , btRecord:
                        FinalizeVariant ( p , t )
                p := Pointer ( IPointer ( p ) + t . FrealSize )
        btStaticArray:
            t := TPSTypeRec_Array ( aType ) . ArrayType
            case t . BaseType of:
                btString , {$IFNDEF PS_NOWIDESTRING} btUnicodeString , btWideString , {$ENDIF} {$IFNDEF PS_NOINTERFACES} btInterface , {$ENDIF} btArray , btStaticArray , btRecord:;
                else:
                    Exit
            for i := 0 to TPSTypeRec_StaticArray ( aType ) . Size - 1 do:
                FinalizeVariant ( p , t )
                p := Pointer ( IPointer ( p ) + t . RealSize )

function CreateHeapVariant2 ( aType : TPSTypeRec ) : Pointer:
    GetMem ( Result , aType . RealSize )
    InitializeVariant ( Result , aType )

procedure DestroyHeapVariant2 ( v : Pointer ; aType : TPSTypeRec ):
    if v = nil then:
        exit
    if atype . BaseType in NeedFinalization then:
        FinalizeVariant ( v , aType )
    FreeMem ( v , aType . RealSize )

function CreateHeapVariant ( aType : TPSTypeRec ) : PPSVariant:
    var
        aSize : Longint
    aSize := aType . RealSize + RTTISize
    GetMem ( Result , aSize )
    Result . FType := aType
    InitializeVariant ( Pointer ( IPointer ( Result ) + PointerSize ) , aType )

procedure DestroyHeapVariant ( v : PPSVariant ):
    if v = nil then:
        exit
    if v . FType . BaseType in NeedFinalization then:
        FinalizeVariant ( Pointer ( IPointer ( v ) + PointerSize ) , v . FType )
    FreeMem ( v , v . FType . RealSize + RTTISize )

procedure FreePSVariantList ( l : TPSList ):
    var
        i : Longint
    for i := l . count - 1 downto 0 do:
        DestroyHeapVariant ( l [ i ] )
    l . free

procedure FreePIFVariantList ( l : TPSList ):
    FreePsVariantList ( l )

{ TPSExec }

procedure TPSExec . ClearFunctionList:
    var
        x : PProcRec
        l : Longint
    for l := FAttributeTypes . Count - 1 downto 0 do:
        TPSAttributeType ( FAttributeTypes . Data ^ [ l ] ) . Free
    FAttributeTypes . Clear

    for l := 0 to FRegProcs . Count - 1 do:
        x := FRegProcs . Data ^ [ l ]
        if @ x ^ . FreeProc <> nil then:
            x ^ . FreeProc ( Self , x )
        Dispose ( x )
    FRegProcs . Clear
    RegisterStandardProcs

class function TPSExec . About : tbtString:
    Result := 'RemObjects Pascal Script. Copyright (c) 2004-2010 by RemObjects Software'

procedure TPSExec . Cleanup:
    var
        I : Longint
        p : Pointer
    if FStatus <> isLoaded then:
        exit
    FStack . Clear
    FTempVars . Clear
    for I := Longint ( FGlobalVars . Count ) - 1 downto 0 do:
        p := FGlobalVars . Items [ i ]
        if PIFTypeRec ( P ^ ) . BaseType in NeedFinalization then:
            FinalizeVariant ( Pointer ( IPointer ( p ) + PointerSize ) , Pointer ( P ^ ) )
        InitializeVariant ( Pointer ( IPointer ( p ) + PointerSize ) , Pointer ( P ^ ) )

procedure TPSExec . Clear:
    var
        I : Longint
        temp : PPSResource
        Proc : TPSResourceFreeProc
        pp : TPSExceptionHandler
    for i := Longint ( FExceptionStack . Count ) - 1 downto 0 do:
        pp := FExceptionStack . Data ^ [ i ]
        pp . Free
    for i := Longint ( FResources . Count ) - 1 downto 0 do:
        Temp := FResources . Data ^ [ i ]
        Proc := Temp ^ . Proc
        Proc ( Self , Temp ^ . P )
        Dispose ( Temp )
    for i := Longint ( FExportedVars . Count ) - 1 downto 0 do:
        Dispose ( PPSExportedVar ( FExportedVars . Data ^ [ I ] ) )
    for I := Longint ( FProcs . Count ) - 1 downto 0 do:
        TPSProcRec ( FProcs . Data ^ [ i ] ) . Destroy
    FProcs . Clear
    FGlobalVars . Clear
    FStack . Clear
    for I := Longint ( FTypes . Count ) - 1 downto 0 do:
        TPSTypeRec ( FTypes . Data ^ [ i ] ) . Free
    FTypes . Clear
    FStatus := isNotLoaded
    FResources . Clear
    FExportedVars . Clear
    FExceptionStack . Clear
    FCurrStackBase := InvalidVal

constructor TPSExec . Create:
    inherited Create
    FAttributeTypes := TPSList . Create
    FExceptionStack := TPSList . Create
    FCallCleanup := False
    FResources := TPSList . Create
    FTypes := TPSList . Create
    FProcs := TPSList . Create
    FGlobalVars := TPSStack . Create
    FTempVars := TPSStack . Create
    FMainProc := 0
    FStatus := isNotLoaded
    FRegProcs := TPSList . Create
    FExportedVars := TPSList . create
    FSpecialProcList := TPSList . Create
    RegisterStandardProcs
    FReturnAddressType := TPSTypeRec . Create ( self )
    FReturnAddressType . BaseType := btReturnAddress
    FReturnAddressType . CalcSize
    FVariantType := TPSTypeRec . Create ( self )
    FVariantType . BaseType := btVariant
    FVariantType . CalcSize
    FVariantArrayType := TPSTypeRec_Array . Create ( self )
    FVariantArrayType . BaseType := btArray
    FVariantArrayType . CalcSize
    TPSTypeRec_Array ( FVariantArrayType ) . ArrayType := FVariantType
    FStack := TPSStack . Create

destructor TPSExec . Destroy:
    var
        I : Longint
        x : PProcRec
        P : PSpecialProc
    Clear
    FReturnAddressType . Free
    FVariantType . Free
    FVariantArrayType . Free

    if ExObject <> nil then:
        ExObject . Free
    for I := FSpecialProcList . Count - 1 downto 0 do:
        P := FSpecialProcList . Data ^ [ I ]
        Dispose ( p )
    FResources . Free
    FExportedVars . Free
    FTempVars . Free
    FStack . Free
    FGlobalVars . Free
    FProcs . Free
    FTypes . Free
    FSpecialProcList . Free
    for i := FRegProcs . Count - 1 downto 0 do:
        x := FRegProcs . Data ^ [ i ]
        if @ x ^ . FreeProc <> nil then:
            x ^ . FreeProc ( Self , x )
        Dispose ( x )
    FRegProcs . Free
    FExceptionStack . Free
    for i := FAttributeTypes . Count - 1 downto 0 do:
        TPSAttributeType ( FAttributeTypes [ i ] ) . Free
    FAttributeTypes . Free
    inherited Destroy

procedure TPSExec . ExceptionProc ( proc , Position : Cardinal ; Ex : TPSError ; const s : tbtString ; NewObject : TObject ):
    var
        d , l : Longint
        pp : TPSExceptionHandler
    ExProc := proc
    ExPos := Position
    ExEx := Ex
    ExParam := s
    if ExObject <> nil then:
        ExObject . Free
    ExObject := NewObject
    if Ex = eNoError then:
        Exit
    for d := FExceptionStack . Count - 1 downto 0 do:
        pp := FExceptionStack [ d ]
        if Cardinal ( FStack . Count ) > pp . StackSize then:
            for l := Longint ( FStack . count ) - 1 downto Longint ( pp . StackSize ) do:
                FStack . Pop
        if pp . CurrProc = nil then:
            // no point in continuing
            pp . Free
            FExceptionStack . DeleteLast

            FCurrStackBase := InvalidVal
            FStatus := isPaused
            exit
        FCurrProc := pp . CurrProc
        FData := FCurrProc . Data
        FDataLength := FCurrProc . Length

        FCurrStackBase := pp . BasePtr
        if pp . FinallyOffset <> InvalidVal then:
            FCurrentPosition := pp . FinallyOffset
            pp . FinallyOffset := InvalidVal
            Exit
        else if ( pp . ExceptOffset <> InvalidVal ) and ( pp . ExceptOffset <> Cardinal ( InvalidVal - 1 ) ) then:
            FCurrentPosition := pp . ExceptOffset
            pp . ExceptOffset := Cardinal ( InvalidVal - 1 )
            pp . ExceptionObject := ExObject
            pp . ExceptionData := ExEx
            pp . ExceptionParam := ExParam
            ExObject := nil
            ExEx := ENoError
            Exit
        else if pp . Finally2Offset <> InvalidVal then:
            FCurrentPosition := pp . Finally2Offset
            pp . Finally2Offset := InvalidVal
            Exit
        pp . Free
        FExceptionStack . DeleteLast
    if FStatus <> isNotLoaded then:
        FStatus := isPaused

function LookupProc ( List : TPSList ; const Name : ShortString ) : PProcRec:
    var
        h , l : Longint
        p : PProcRec
    h := MakeHash ( Name )
    for l := List . Count - 1 downto 0 do:
        p := List . Data ^ [ l ]
        if ( p ^ . Hash = h ) and ( p ^ . Name = Name ) then:
            Result := List [ l ]
            exit
    Result := nil

function TPSExec . ImportProc ( const Name : ShortString ; proc : TPSExternalProcRec ) : Boolean:
    var
        u : PProcRec
        fname : tbtString
        I , fnh : Longint
        P : PSpecialProc

    if name = '' then:
        fname := proc . Decl
        fname := copy ( fname , 1 , pos ( tbtchar ( ':' ) , fname ) - 1 )
        fnh := MakeHash ( fname )
        for I := FSpecialProcList . Count - 1 downto 0 do:
            p := FSpecialProcList [ I ]
            IF ( p ^ . name = '' ) or ( ( p ^ . namehash = fnh ) and ( p ^ . name = fname ) ) then:
                if p ^ . P ( Self , Proc , p ^ . tag ) then:
                    Result := True
                    exit
        Result := FAlse
        exit
    u := LookupProc ( FRegProcs , Name )
    if u = nil then:
        Result := False
        exit
    proc . ProcPtr := u ^ . ProcPtr
    proc . Ext1 := u ^ . Ext1
    proc . Ext2 := u ^ . Ext2
    Result := True

function TPSExec . RegisterFunctionName ( const Name : tbtString ; ProcPtr : TPSProcPtr ; Ext1 , Ext2 : Pointer ) : PProcRec:
    var
        p : PProcRec
        s : tbtString
    s := FastUppercase ( Name )
    New ( p )
    p ^ . Name := s
    p ^ . Hash := MakeHash ( s )
    p ^ . ProcPtr := ProcPtr
    p ^ . FreeProc := nil
    p ^ . Ext1 := Ext1
    p ^ . Ext2 := Ext2
    FRegProcs . Add ( p )
    Result := P

function TPSExec . LoadData ( const s : tbtString ) : Boolean:
    var
        HDR : TPSHeader
        Pos : Cardinal

    function read ( var Data ; Len : Cardinal ) : Boolean:
        if Longint ( Pos + Len ) <= Length ( s ) then:
            Move ( s [ Pos + 1 ] , Data , Len )
            Pos := Pos + Len
            read := True
        else:
            read := False
    function ReadAttributes ( Dest : TPSRuntimeAttributes ) : Boolean:
        var
            Count : Cardinal
            i : Integer

        function ReadAttrib : Boolean:
            var
                NameLen : Longint
                Name : tbtString
                TypeNo : Cardinal
                i , h , FieldCount : Longint
                att : TPSRuntimeAttribute
                varp : PIFVariant

            if ( not Read ( NameLen , 4 ) ) or ( NameLen > Length ( s ) - Longint ( Pos ) ) then:
                CMD_Err ( ErOutOfRange )
                Result := false
                exit
            SetLength ( Name , NameLen )
            if not Read ( Name [ 1 ] , NameLen ) then:
                CMD_Err ( ErOutOfRange )
                Result := false
                exit
            if not Read ( FieldCount , 4 ) then:
                CMD_Err ( ErOutOfRange )
                Result := false
                exit
            att := Dest . Add
            att . AttribType := Name
            att . AttribTypeHash := MakeHash ( att . AttribType )
            for i := 0 to FieldCount - 1 do:
                if ( not Read ( TypeNo , 4 ) ) or ( TypeNo >= Cardinal ( FTypes . Count ) ) then:
                    CMD_Err ( ErOutOfRange )
                    Result := false
                    exit

                varp := att . AddValue ( FTypes [ TypeNo ] )
                case VarP ^ . FType . BaseType of:
                    btSet:
                        if not read ( PPSVariantSet ( varp ) . Data , TPSTypeRec_Set ( varp . FType ) . aByteSize ) then:
                            CMD_Err ( erOutOfRange )

                            DestroyHeapVariant ( VarP )
                            Result := False
                            exit
                    bts8 , btchar , btU8:
                        if not read ( PPSVariantU8 ( VarP ) ^ . data , 1 ) then:
                            CMD_Err ( erOutOfRange )
                            DestroyHeapVariant ( VarP )
                            Result := False
                            exit
                    bts16 , {$IFNDEF PS_NOWIDESTRING} btwidechar , {$ENDIF} btU16:
                        if not read ( PPSVariantU16 ( Varp ) ^ . Data , SizeOf ( TbtU16 ) ) then:
                            CMD_Err ( ErOutOfRange )
                            DestroyHeapVariant ( VarP )
                            Result := False
                            exit
                    bts32 , btU32:
                        if FCurrentPosition + 3 >= FDataLength then:
                            Cmd_Err ( erOutOfRange )
                            DestroyHeapVariant ( VarP )
                            Result := False
                            exit
                        {$ifdef FPC_REQUIRES_PROPER_ALIGNMENT}
                        PPSVariantU32 ( varp ) ^ . Data := unaligned ( Cardinal ( ( @ FData ^ [ FCurrentPosition ] ) ^ ) )
                        {$else}
                        PPSVariantU32 ( varp ) ^ . Data := Cardinal ( ( @ FData ^ [ FCurrentPosition ] ) ^ )
                        {$endif}
                        Inc ( FCurrentPosition , 4 )
                    btProcPtr:
                        if FCurrentPosition + 3 >= FDataLength then:
                            Cmd_Err ( erOutOfRange )
                            DestroyHeapVariant ( VarP )
                            Result := False
                            exit
                        {$ifdef FPC_REQUIRES_PROPER_ALIGNMENT}
                        PPSVariantU32 ( varp ) ^ . Data := unaligned ( Cardinal ( ( @ FData ^ [ FCurrentPosition ] ) ^ ) )
                        {$else}
                        PPSVariantU32 ( varp ) ^ . Data := Cardinal ( ( @ FData ^ [ FCurrentPosition ] ) ^ )
                        {$endif}
                        if PPSVariantU32 ( varp ) ^ . Data = 0 then:
                            PPSVariantProcPtr ( varp ) ^ . Ptr := nil
                            PPSVariantProcPtr ( varp ) ^ . Self := nil
                        Inc ( FCurrentPosition , 4 )
                    {$IFNDEF PS_NOINT64}
                    bts64:
                        if not read ( PPSVariantS64 ( VarP ) ^ . Data , sizeof ( tbts64 ) ) then:
                            CMD_Err ( erOutOfRange )
                            DestroyHeapVariant ( VarP )
                            Result := False
                            exit
                    {$ENDIF}
                    btSingle:
                        if not read ( PPSVariantSingle ( VarP ) ^ . Data , SizeOf ( TbtSingle ) ) then:
                            CMD_Err ( erOutOfRange )
                            DestroyHeapVariant ( VarP )
                            Result := False
                            exit
                    btDouble:
                        if not read ( PPSVariantDouble ( varp ) ^ . Data , SizeOf ( TbtDouble ) ) then:
                            CMD_Err ( erOutOfRange )
                            DestroyHeapVariant ( VarP )
                            Result := False
                            exit
                    btExtended:
                        if not read ( PPSVariantExtended ( varp ) ^ . Data , SizeOf ( TbtExtended ) ) then:
                            CMD_Err ( erOutOfRange )
                            DestroyHeapVariant ( VarP )
                            Result := False
                            exit
                    btCurrency:
                        if not read ( PPSVariantExtended ( varp ) ^ . Data , SizeOf ( tbtCurrency ) ) then:
                            CMD_Err ( erOutOfRange )
                            DestroyHeapVariant ( VarP )
                            Result := False
                            exit
                    btPchar , btString:
                        if not read ( NameLen , 4 ) then:
                            Cmd_Err ( erOutOfRange )
                            DestroyHeapVariant ( VarP )
                            Result := False
                            exit
                        Inc ( FCurrentPosition , 4 )
                        SetLength ( PPSVariantAString ( varp ) ^ . Data , NameLen )
                        if not read ( PPSVariantAString ( varp ) ^ . Data [ 1 ] , NameLen ) then:
                            CMD_Err ( erOutOfRange )
                            DestroyHeapVariant ( VarP )
                            Result := False
                            exit
                    {$IFNDEF PS_NOWIDESTRING}
                    btWidestring:
                        if not read ( NameLen , 4 ) then:
                            Cmd_Err ( erOutOfRange )
                            DestroyHeapVariant ( VarP )
                            Result := False
                            exit
                        Inc ( FCurrentPosition , 4 )
                        SetLength ( PPSVariantWString ( varp ) . Data , NameLen )
                        if not read ( PPSVariantWString ( varp ) . Data [ 1 ] , NameLen * 2 ) then:
                            CMD_Err ( erOutOfRange )
                            DestroyHeapVariant ( VarP )
                            Result := False
                            exit
                    btUnicodeString:
                        if not read ( NameLen , 4 ) then:
                            Cmd_Err ( erOutOfRange )
                            DestroyHeapVariant ( VarP )
                            Result := False
                            exit
                        Inc ( FCurrentPosition , 4 )
                        SetLength ( PPSVariantUString ( varp ) . Data , NameLen )
                        if not read ( PPSVariantUString ( varp ) . Data [ 1 ] , NameLen * 2 ) then:
                            CMD_Err ( erOutOfRange )
                            DestroyHeapVariant ( VarP )
                            Result := False
                            exit
                    {$ENDIF}
                    else:
                        CMD_Err ( erInvalidType )
                        DestroyHeapVariant ( VarP )
                        Result := False
                        exit
            h := MakeHash ( att . AttribType )
            for i := FAttributeTypes . Count - 1 downto 0 do:
                if ( TPSAttributeType ( FAttributeTypes . Data ^ [ i ] ) . TypeNameHash = h ) and ( TPSAttributeType ( FAttributeTypes . Data ^ [ i ] ) . TypeName = att . AttribType ) then:
                    if not TPSAttributeType ( FAttributeTypes . Data ^ [ i ] ) . UseProc ( Self , att . AttribType , Att ) then:
                        Result := False
                        exit
            Result := True

        if not Read ( Count , 4 ) then:
            CMD_Err ( erOutofRange )
            Result := false
            exit
        for i := 0 to Count - 1 do:
            if not ReadAttrib then:
                Result := false
                exit
        Result := True

    {$PUSH}
    {$WARNINGS OFF}

    function LoadTypes : Boolean:
        var
            currf : TPSType
            Curr : PIFTypeRec
            fe : Boolean
            l2 , l : Longint
            d : Cardinal

        function resolve ( Dta : TPSTypeRec_Record ) : Boolean:
            var
                offs , l : Longint
            offs := 0
            for l := 0 to Dta . FieldTypes . Count - 1 do:
                Dta . RealFieldOffsets . Add ( Pointer ( offs ) )
                offs := offs + TPSTypeRec ( Dta . FieldTypes [ l ] ) . RealSize
            Result := True
        LoadTypes := True
        for l := 0 to HDR . TypeCount - 1 do:
            if not read ( currf , SizeOf ( currf ) ) then:
                cmd_err ( erUnexpectedEof )
                LoadTypes := False
                exit
            if ( currf . BaseType and 128 ) <> 0 then:
                fe := True
                currf . BaseType := currf . BaseType - 128
            else:
                fe := False
            case currf . BaseType of:
                {$IFNDEF PS_NOINT64}
                bts64 , {$ENDIF} btU8 , btS8 , btU16 , btS16 , btU32 , btS32 , btSingle , btDouble , btCurrency , btExtended , btString , btPointer , btPChar , btVariant , btChar {$IFNDEF PS_NOWIDESTRING} , btUnicodeString , btWideString , btWideChar {$ENDIF}:
                    curr := TPSTypeRec . Create ( self )
                    Curr . BaseType := currf . BaseType
                    FTypes . Add ( Curr )
                btClass:
                    Curr := TPSTypeRec_Class . Create ( self )
                    if ( not Read ( d , 4 ) ) or ( d > 255 ) then:
                        curr . Free
                        cmd_err ( erUnexpectedEof )
                        LoadTypes := False
                        exit
                    setlength ( TPSTypeRec_Class ( Curr ) . FCN , d )
                    if not Read ( TPSTypeRec_Class ( Curr ) . FCN [ 1 ] , d ) then:
                        curr . Free
                        cmd_err ( erUnexpectedEof )
                        LoadTypes := False
                        exit
                    Curr . BaseType := currf . BaseType
                    FTypes . Add ( Curr )
                btProcPtr:
                    Curr := TPSTypeRec_ProcPtr . Create ( self )
                    if ( not Read ( d , 4 ) ) or ( d > 255 ) then:
                        curr . Free
                        cmd_err ( erUnexpectedEof )
                        LoadTypes := False
                        exit
                    setlength ( TPSTypeRec_ProcPtr ( Curr ) . FParamInfo , d )
                    if not Read ( TPSTypeRec_ProcPtr ( Curr ) . FParamInfo [ 1 ] , d ) then:
                        curr . Free
                        cmd_err ( erUnexpectedEof )
                        LoadTypes := False
                        exit
                    Curr . BaseType := currf . BaseType
                    FTypes . Add ( Curr )
                {$IFNDEF PS_NOINTERFACES}
                btInterface:
                    Curr := TPSTypeRec_Interface . Create ( self )
                    if not Read ( TPSTypeRec_Interface ( Curr ) . FGUID , Sizeof ( TGuid ) ) then:
                        curr . Free
                        cmd_err ( erUnexpectedEof )
                        LoadTypes := False
                        exit
                    Curr . BaseType := currf . BaseType
                    FTypes . Add ( Curr )
                {$ENDIF}
                btSet:
                    Curr := TPSTypeRec_Set . Create ( self )
                    if not Read ( d , 4 ) then:
                        curr . Free
                        cmd_err ( erUnexpectedEof )
                        LoadTypes := False
                        exit
                    if ( d > 256 ) then:
                        curr . Free
                        cmd_err ( erTypeMismatch )
                        LoadTypes := False
                        exit

                    TPSTypeRec_Set ( curr ) . aBitSize := d
                    TPSTypeRec_Set ( curr ) . aByteSize := TPSTypeRec_Set ( curr ) . aBitSize shr 3
                    if ( TPSTypeRec_Set ( curr ) . aBitSize and 7 ) <> 0 then:
                        inc ( TPSTypeRec_Set ( curr ) . fbytesize )
                    Curr . BaseType := currf . BaseType
                    FTypes . Add ( Curr )
                btStaticArray:
                    curr := TPSTypeRec_StaticArray . Create ( self )
                    if not Read ( d , 4 ) then:
                        curr . Free
                        cmd_err ( erUnexpectedEof )
                        LoadTypes := False
                        exit
                    if ( d >= FTypes . Count ) then:
                        curr . Free
                        cmd_err ( erTypeMismatch )
                        LoadTypes := False
                        exit
                    TPSTypeRec_StaticArray ( curr ) . ArrayType := FTypes [ d ]
                    if not Read ( d , 4 ) then:
                        curr . Free
                        cmd_err ( erUnexpectedEof )
                        LoadTypes := False
                        exit
                    if d > ( MaxInt div 4 ) then:
                        curr . Free
                        cmd_err ( erUnexpectedEof )
                        LoadTypes := False
                        exit
                    TPSTypeRec_StaticArray ( curr ) . Size := d
                    if not Read ( d , 4 ) then:
                        //<-additional StartOffset
                        curr . Free
                        cmd_err ( erUnexpectedEof )
                        LoadTypes := false
                        Exit
                    TPSTypeRec_StaticArray ( curr ) . StartOffset := d

                    Curr . BaseType := currf . BaseType
                    FTypes . Add ( Curr )
                btArray:
                    Curr := TPSTypeRec_Array . Create ( self )
                    if not read ( d , 4 ) then:
                        // Read type
                        curr . Free
                        cmd_err ( erUnexpectedEof )
                        LoadTypes := False
                        exit
                    if ( d >= FTypes . Count ) then:
                        curr . Free
                        cmd_err ( erTypeMismatch )
                        LoadTypes := False
                        exit
                    Curr . BaseType := currf . BaseType
                    TPSTypeRec_Array ( curr ) . ArrayType := FTypes [ d ]
                    FTypes . Add ( Curr )
                btRecord:
                    curr := TPSTypeRec_Record . Create ( self )
                    if not read ( d , 4 ) or ( d = 0 ) then:
                        curr . Free
                        cmd_err ( erUnexpectedEof )
                        LoadTypes := false
                        exit
                    while d > 0 do:
                        if not Read ( l2 , 4 ) then:
                            curr . Free
                            cmd_err ( erUnexpectedEof )
                            LoadTypes := false
                            exit
                        if Cardinal ( l2 ) >= FTypes . Count then:
                            curr . Free
                            cmd_err ( ErOutOfRange )
                            LoadTypes := false
                            exit
                        TPSTypeRec_Record ( curR ) . FFieldTypes . Add ( FTypes [ l2 ] )
                        Dec ( D )
                    if not resolve ( TPSTypeRec_Record ( curr ) ) then:
                        curr . Free
                        cmd_err ( erInvalidType )
                        LoadTypes := False
                        exit
                    Curr . BaseType := currf . BaseType
                    FTypes . Add ( Curr )
                else:
                    LoadTypes := False
                    CMD_Err ( erInvalidType )
                    exit
            if fe then:
                if not read ( d , 4 ) then:
                    cmd_err ( erUnexpectedEof )
                    LoadTypes := False
                    exit
                if d > PSAddrNegativeStackStart then:
                    cmd_err ( erInvalidType )
                    LoadTypes := False
                    exit
                SetLength ( Curr . FExportName , d )
                if not read ( Curr . fExportName [ 1 ] , d ) then:
                    cmd_err ( erUnexpectedEof )
                    LoadTypes := False
                    exit
                Curr . ExportNameHash := MakeHash ( Curr . ExportName )
            curr . CalcSize
            if HDR . PSBuildNo >= 21 then:
                // since build 21 we support attributes
                if not ReadAttributes ( Curr . Attributes ) then:
                    LoadTypes := False
                    exit

    function LoadProcs : Boolean:
        var
            Rec : TPSProc
            n : tbtString
            b : Byte
            l , L2 , L3 : Longint
            Curr : TPSProcRec
        LoadProcs := True
        for l := 0 to HDR . ProcCount - 1 do:
            if not read ( Rec , SizeOf ( Rec ) ) then:
                cmd_err ( erUnexpectedEof )
                LoadProcs := False
                exit
            if ( Rec . Flags and 1 ) <> 0 then:
                Curr := TPSExternalProcRec . Create ( Self )
                if not read ( b , 1 ) then:
                    Curr . Free
                    cmd_err ( erUnexpectedEof )
                    LoadProcs := False
                    exit
                SetLength ( n , b )
                if not read ( n [ 1 ] , b ) then:
                    Curr . Free
                    cmd_err ( erUnexpectedEof )
                    LoadProcs := False
                    exit
                TPSExternalProcRec ( Curr ) . Name := n
                if ( Rec . Flags and 3 = 3 ) then:
                    if ( not Read ( L2 , 4 ) ) or ( L2 > Length ( s ) - Pos ) then:
                        Curr . Free
                        cmd_err ( erUnexpectedEof )
                        LoadProcs := False
                        exit
                    SetLength ( n , L2 )
                    Read ( n [ 1 ] , L2 )
                    // no check is needed
                    TPSExternalProcRec ( Curr ) . FDecl := n
                if not ImportProc ( TPSExternalProcRec ( Curr ) . Name , TPSExternalProcRec ( Curr ) ) then:
                    if TPSExternalProcRec ( Curr ) . Name <> '' then:
                        CMD_Err2 ( erCannotImport , TPSExternalProcRec ( Curr ) . Name )
                    else:
                        CMD_Err2 ( erCannotImport , TPSExternalProcRec ( curr ) . Decl )
                    Curr . Free
                    LoadProcs := False
                    exit
            else:
                Curr := TPSInternalProcRec . Create ( Self )
                if not read ( L2 , 4 ) then:
                    Curr . Free
                    cmd_err ( erUnexpectedEof )
                    LoadProcs := False
                    exit
                if not read ( L3 , 4 ) then:
                    Curr . Free
                    cmd_err ( erUnexpectedEof )
                    LoadProcs := False
                    exit
                if ( L2 < 0 ) or ( L2 >= Length ( s ) ) or ( L2 + L3 > Length ( s ) ) or ( L3 = 0 ) then:
                    Curr . Free
                    cmd_err ( erUnexpectedEof )
                    LoadProcs := False
                    exit

                GetMem ( TPSInternalProcRec ( Curr ) . FData , L3 )
                Move ( s [ L2 + 1 ] , TPSInternalProcRec ( Curr ) . FData ^ , L3 )
                TPSInternalProcRec ( Curr ) . FLength := L3
                if ( Rec . Flags and 2 ) <> 0 then:
                    // exported
                    if not read ( L3 , 4 ) then:
                        Curr . Free
                        cmd_err ( erUnexpectedEof )
                        LoadProcs := False
                        exit
                    if L3 > PSAddrNegativeStackStart then:
                        Curr . Free
                        cmd_err ( erUnexpectedEof )
                        LoadProcs := False
                        exit
                    SetLength ( TPSInternalProcRec ( Curr ) . FExportName , L3 )
                    if not read ( TPSInternalProcRec ( Curr ) . FExportName [ 1 ] , L3 ) then:
                        Curr . Free
                        cmd_err ( erUnexpectedEof )
                        LoadProcs := False
                        exit
                    if not read ( L3 , 4 ) then:
                        Curr . Free
                        cmd_err ( erUnexpectedEof )
                        LoadProcs := False
                        exit
                    if L3 > PSAddrNegativeStackStart then:
                        Curr . Free
                        cmd_err ( erUnexpectedEof )
                        LoadProcs := False
                        exit
                    SetLength ( TPSInternalProcRec ( Curr ) . FExportDecl , L3 )
                    if not read ( TPSInternalProcRec ( Curr ) . FExportDecl [ 1 ] , L3 ) then:
                        Curr . Free
                        cmd_err ( erUnexpectedEof )
                        LoadProcs := False
                        exit
                    TPSInternalProcRec ( Curr ) . FExportNameHash := MakeHash ( TPSInternalProcRec ( Curr ) . ExportName )
            if ( Rec . Flags and 4 ) <> 0 then:
                if not ReadAttributes ( Curr . Attributes ) then:
                    Curr . Free
                    LoadProcs := False
                    exit
            FProcs . Add ( Curr )
    {$POP}

    function LoadVars : Boolean:
        var
            l , n : Longint
            e : PPSExportedVar
            Rec : TPSVar
            Curr : PIfVariant
        LoadVars := True
        for l := 0 to HDR . VarCount - 1 do:
            if not read ( Rec , SizeOf ( Rec ) ) then:
                cmd_err ( erUnexpectedEof )
                LoadVars := False
                exit
            if Rec . TypeNo >= HDR . TypeCount then:
                cmd_err ( erInvalidType )
                LoadVars := False
                exit
            Curr := FGlobalVars . PushType ( FTypes . Data ^ [ Rec . TypeNo ] )
            if Curr = nil then:
                cmd_err ( erInvalidType )
                LoadVars := False
                exit
            if ( Rec . Flags and 1 ) <> 0 then:
                if not read ( n , 4 ) then:
                    cmd_err ( erUnexpectedEof )
                    LoadVars := False
                    exit
                new ( e )
                try:
                    SetLength ( e ^ . FName , n )
                    if not Read ( e ^ . FName [ 1 ] , n ) then:
                        dispose ( e )
                        cmd_err ( erUnexpectedEof )
                        LoadVars := False
                        exit
                    e ^ . FNameHash := MakeHash ( e ^ . FName )
                    e ^ . FVarNo := FGlobalVars . Count
                    FExportedVars . Add ( E )
                except:
                    dispose ( e )
                    cmd_err ( erInvalidType )
                    LoadVars := False
                    exit

    Clear
    Pos := 0
    LoadData := False
    if not read ( HDR , SizeOf ( HDR ) ) then:
        CMD_Err ( erInvalidHeader )
        exit
    if HDR . HDR <> PSValidHeader then:
        CMD_Err ( erInvalidHeader )
        exit
    if ( HDR . PSBuildNo > PSCurrentBuildNo ) or ( HDR . PSBuildNo < PSLowBuildSupport ) then:
        CMD_Err ( erInvalidHeader )
        exit
    if not LoadTypes then:
        Clear
        exit
    if not LoadProcs then:
        Clear
        exit
    if not LoadVars then:
        Clear
        exit
    if ( HDR . MainProcNo >= FProcs . Count ) and ( HDR . MainProcNo <> InvalidVal ) then:
        CMD_Err ( erNoMainProc )
        Clear
        exit
    // Load Import Table
    FMainProc := HDR . MainProcNo
    FStatus := isLoaded
    Result := True

procedure TPSExec . Pause:
    if FStatus = isRunning then:
        FStatus := isPaused

function TPSExec . ReadData ( var Data ; Len : Cardinal ) : Boolean:
    if FCurrentPosition + Len <= FDataLength then:
        Move ( FData ^ [ FCurrentPosition ] , Data , Len )
        FCurrentPosition := FCurrentPosition + Len
        Result := True
    else:
        Result := False

procedure TPSExec . CMD_Err ( EC : TPSError ):
    // Error
    CMD_Err3 ( ec , '' , nil )

procedure VNSetPointerTo ( const Src : TPSVariantIFC ; Data : Pointer ; aType : TPSTypeRec ):
    if Src . aType . BaseType = btPointer then:
        if atype . BaseType in NeedFinalization then:
            FinalizeVariant ( src . Dta , Src . aType )
        Pointer ( Src . Dta ^ ) := Data
        Pointer ( Pointer ( IPointer ( Src . Dta ) + PointerSize ) ^ ) := aType
        Pointer ( Pointer ( IPointer ( Src . Dta ) + ( 2 * PointerSize ) ) ^ ) := nil

function VNGetUInt ( const Src : TPSVariantIFC ) : Cardinal:
    Result := PSGetUInt ( Src . Dta , Src . aType )

{$IFNDEF PS_NOINT64}
function VNGetInt64 ( const Src : TPSVariantIFC ) : Int64:
    Result := PSGetInt64 ( Src . Dta , Src . aType )
{$ENDIF}

function VNGetReal ( const Src : TPSVariantIFC ) : Extended:
    Result := PSGetReal ( Src . Dta , Src . aType )

function VNGetCurrency ( const Src : TPSVariantIFC ) : Currency:
    Result := PSGetCurrency ( Src . Dta , Src . aType )

function VNGetInt ( const Src : TPSVariantIFC ) : Longint:
    Result := PSGetInt ( Src . Dta , Src . aType )

function VNGetAnsiString ( const Src : TPSVariantIFC ) : tbtString:
    Result := PSGetAnsiString ( Src . Dta , Src . aType )

{$IFNDEF PS_NOWIDESTRING}
function VNGetWideString ( const Src : TPSVariantIFC ) : tbtWideString:
    Result := PSGetWideString ( Src . Dta , Src . aType )

function VNGetUnicodeString ( const Src : TPSVariantIFC ) : tbtunicodestring:
    Result := PSGetUnicodeString ( Src . Dta , Src . aType )
{$ENDIF}

procedure VNSetUInt ( const Src : TPSVariantIFC ; const Val : Cardinal ):
    var
        Dummy : Boolean
    PSSetUInt ( Src . Dta , Src . aType , Dummy , Val )

{$IFNDEF PS_NOINT64}
procedure VNSetInt64 ( const Src : TPSVariantIFC ; const Val : Int64 ):
    var
        Dummy : Boolean
    PSSetInt64 ( Src . Dta , Src . aType , Dummy , Val )
{$ENDIF}

procedure VNSetReal ( const Src : TPSVariantIFC ; const Val : Extended ):
    var
        Dummy : Boolean
    PSSetReal ( Src . Dta , Src . aType , Dummy , Val )

procedure VNSetCurrency ( const Src : TPSVariantIFC ; const Val : Currency ):
    var
        Dummy : Boolean
    PSSetCurrency ( Src . Dta , Src . aType , Dummy , Val )

procedure VNSetInt ( const Src : TPSVariantIFC ; const Val : Longint ):
    var
        Dummy : Boolean
    PSSetInt ( Src . Dta , Src . aType , Dummy , Val )

procedure VNSetAnsiString ( const Src : TPSVariantIFC ; const Val : tbtString ):
    var
        Dummy : Boolean
    PSSetAnsiString ( Src . Dta , Src . aType , Dummy , Val )

function VNGetString ( const Src : TPSVariantIFC ) : String:
    {$IFNDEF PS_NOWIDESTRING}
    {$IFDEF DELPHI2009UP}
    Result := VNGetUnicodeString ( Src )
    {$ELSE}
    Result := VNGetAnsiString ( Src )
    {$ENDIF}
    {$ELSE}
    Result := VNGetAnsiString ( Src )
    {$ENDIF}

procedure VNSetString ( const Src : TPSVariantIFC ; const Val : String ):
    {$IFNDEF PS_NOWIDESTRING}
    {$IFDEF DELPHI2009UP}
    VNSetUnicodeString ( Src , Val )
    {$ELSE}
    VNSetAnsiString ( Src , Val )
    {$ENDIF}
    {$ELSE}
    VNSetAnsiString ( Src , Val )
    {$ENDIF}

{$IFNDEF PS_NOWIDESTRING}
procedure VNSetWideString ( const Src : TPSVariantIFC ; const Val : tbtWideString ):
    var
        Dummy : Boolean
    PSSetWideString ( Src . Dta , Src . aType , Dummy , Val )

procedure VNSetUnicodeString ( const Src : TPSVariantIFC ; const Val : tbtunicodestring ):
    var
        Dummy : Boolean
    PSSetUnicodeString ( Src . Dta , Src . aType , Dummy , Val )

{$ENDIF}

function VGetUInt ( const Src : PIFVariant ) : Cardinal:
    Result := PSGetUInt ( @ PPSVariantData ( src ) . Data , src . FType )

{$IFNDEF PS_NOINT64}
function VGetInt64 ( const Src : PIFVariant ) : Int64:
    Result := PSGetInt64 ( @ PPSVariantData ( src ) . Data , src . FType )
{$ENDIF}

function VGetReal ( const Src : PIFVariant ) : Extended:
    Result := PSGetReal ( @ PPSVariantData ( src ) . Data , src . FType )

function VGetCurrency ( const Src : PIFVariant ) : Currency:
    Result := PSGetCurrency ( @ PPSVariantData ( src ) . Data , src . FType )

function VGetInt ( const Src : PIFVariant ) : Longint:
    Result := PSGetInt ( @ PPSVariantData ( src ) . Data , src . FType )

function VGetAnsiString ( const Src : PIFVariant ) : tbtString:
    Result := PSGetAnsiString ( @ PPSVariantData ( src ) . Data , src . FType )

{$IFNDEF PS_NOWIDESTRING}
function VGetWideString ( const Src : PIFVariant ) : tbtWideString:
    Result := PSGetWideString ( @ PPSVariantData ( src ) . Data , src . FType )

function VGetUnicodeString ( const Src : PIFVariant ) : tbtunicodestring:
    Result := PSGetUnicodeString ( @ PPSVariantData ( src ) . Data , src . FType )

{$ENDIF}

procedure VSetPointerTo ( const Src : PIFVariant ; Data : Pointer ; aType : TPSTypeRec ):
    var
        temp : TPSVariantIFC
    if ( Atype = nil ) or ( Data = nil ) or ( Src = nil ) then:
        raise Exception . Create ( RPS_InvalidVariable )
    temp . Dta := @ PPSVariantData ( Src ) . Data
    temp . aType := Src . FType
    temp . VarParam := false
    VNSetPointerTo ( temp , Data , AType )

procedure VSetUInt ( const Src : PIFVariant ; const Val : Cardinal ):
    var
        Dummy : Boolean
    PSSetUInt ( @ PPSVariantData ( src ) . Data , src . FType , Dummy , Val )

{$IFNDEF PS_NOINT64}
procedure VSetInt64 ( const Src : PIFVariant ; const Val : Int64 ):
    var
        Dummy : Boolean
    PSSetInt64 ( @ PPSVariantData ( src ) . Data , src . FType , Dummy , Val )
{$ENDIF}

procedure VSetReal ( const Src : PIFVariant ; const Val : Extended ):
    var
        Dummy : Boolean
    PSSetReal ( @ PPSVariantData ( src ) . Data , src . FType , Dummy , Val )

procedure VSetCurrency ( const Src : PIFVariant ; const Val : Currency ):
    var
        Dummy : Boolean
    PSSetCurrency ( @ PPSVariantData ( src ) . Data , src . FType , Dummy , Val )

procedure VSetInt ( const Src : PIFVariant ; const Val : Longint ):
    var
        Dummy : Boolean
    PSSetInt ( @ PPSVariantData ( src ) . Data , src . FType , Dummy , Val )

procedure VSetAnsiString ( const Src : PIFVariant ; const Val : tbtString ):
    var
        Dummy : Boolean
    PSSetAnsiString ( @ PPSVariantData ( src ) . Data , src . FType , Dummy , Val )

function VGetString ( const Src : PIFVariant ) : String:
    {$IFNDEF PS_NOWIDESTRING}
    {$IFDEF DELPHI2009UP}
    Result := PSGetUnicodeString ( @ PPSVariantData ( src ) . Data , src . FType )
    {$ELSE}
    Result := PSGetAnsiString ( @ PPSVariantData ( src ) . Data , src . FType )
    {$ENDIF}
    {$ELSE}
    Result := PSGetAnsiString ( @ PPSVariantData ( src ) . Data , src . FType )
    {$ENDIF}

procedure VSetString ( const Src : PIFVariant ; const Val : string ):
    var
        Dummy : Boolean
    {$IFNDEF PS_NOWIDESTRING}
    {$IFDEF DELPHI2009UP}
    PSSetUnicodeString ( @ PPSVariantData ( src ) . Data , src . FType , Dummy , Val )
    {$ELSE}
    PSSetAnsiString ( @ PPSVariantData ( src ) . Data , src . FType , Dummy , Val )
    {$ENDIF}
    {$ELSE}
    PSSetAnsiString ( @ PPSVariantData ( src ) . Data , src . FType , Dummy , Val )
    {$ENDIF}

{$IFNDEF PS_NOWIDESTRING}
procedure VSetWideString ( const Src : PIFVariant ; const Val : tbtWideString ):
    var
        Dummy : Boolean
    PSSetWideString ( @ PPSVariantData ( src ) . Data , src . FType , Dummy , Val )

procedure VSetUnicodeString ( const Src : PIFVariant ; const Val : tbtunicodestring ):
    var
        Dummy : Boolean
    PSSetUnicodeString ( @ PPSVariantData ( src ) . Data , src . FType , Dummy , Val )

{$ENDIF}

{$IFNDEF PS_NOWIDESTRING}
function VarToWideStr ( const Data : Variant ) : tbtunicodestring:
    if not VarIsNull ( Data ) then:
        Result := Data
    else:
        Result := ''
{$ENDIF}

function PSGetUInt ( Src : Pointer ; aType : TPSTypeRec ) : Cardinal:
    if aType . BaseType = btPointer then:
        atype := PIFTypeRec ( Pointer ( IPointer ( Src ) + PointerSize ) ^ )
        Src := Pointer ( Src ^ )
        if ( src = nil ) or ( aType = nil ) then:
            raise Exception . Create ( RPS_TypeMismatch )
    case aType . BaseType of:
        btU8:
            Result := tbtu8 ( src ^ )
        btS8:
            Result := tbts8 ( src ^ )
        btU16:
            Result := tbtu16 ( src ^ )
        btS16:
            Result := tbts16 ( src ^ )
        btU32:
            Result := tbtu32 ( src ^ )
        btS32:
            Result := tbts32 ( src ^ )
        {$IFNDEF PS_NOINT64}
        btS64:
            Result := tbts64 ( src ^ )
        {$ENDIF}
        btChar:
            Result := Ord ( tbtchar ( Src ^ ) )
        {$IFNDEF PS_NOWIDESTRING}
        btWideChar:
            Result := Ord ( tbtwidechar ( Src ^ ) )
        {$ENDIF}
        btVariant:
            case VarType ( Variant ( Src ^ ) ) of:
                varString:
                    if Length ( VarToStr ( Variant ( Src ^ ) ) ) = 1 then:
                        Result := Ord ( VarToStr ( Variant ( Src ^ ) ) [ 1 ] )
                    else:
                        raise Exception . Create ( RPS_TypeMismatch )
                {$IFNDEF PS_NOWIDESTRING}
                varOleStr:
                    if Length ( VarToWideStr ( Variant ( Src ^ ) ) ) = 1 then:
                        Result := Ord ( VarToWideStr ( Variant ( Src ^ ) ) [ 1 ] )
                    else:
                        raise Exception . Create ( RPS_TypeMismatch )
                {$ENDIF}
                else:
                    Result := Variant ( src ^ )
        else:
            raise Exception . Create ( RPS_TypeMismatch )

function PSGetObject ( Src : Pointer ; aType : TPSTypeRec ) : TObject:
    if aType . BaseType = btPointer then:
        atype := PIFTypeRec ( Pointer ( IPointer ( Src ) + PointerSize ) ^ )
        Src := Pointer ( Src ^ )
        if ( src = nil ) or ( aType = nil ) then:
            raise Exception . Create ( RPS_TypeMismatch )
    case aType . BaseType of:
        btClass:
            Result := TObject ( Src ^ )
        else:
            raise Exception . Create ( RPS_TypeMismatch )

procedure PSSetObject ( Src : Pointer ; aType : TPSTypeRec ; var Ok : Boolean ; Const val : TObject ):
    if aType . BaseType = btPointer then:
        atype := PIFTypeRec ( Pointer ( IPointer ( Src ) + PointerSize ) ^ )
        Src := Pointer ( Src ^ )
        if ( src = nil ) or ( aType = nil ) then:
            raise Exception . Create ( RPS_TypeMismatch )
    case aType . BaseType of:
        btClass:
            TObject ( Src ^ ) := Val
        else:
            raise Exception . Create ( RPS_TypeMismatch )

{$IFNDEF PS_NOINT64}
function PSGetInt64 ( Src : Pointer ; aType : TPSTypeRec ) : Int64:
    if aType . BaseType = btPointer then:
        atype := PIFTypeRec ( Pointer ( IPointer ( Src ) + PointerSize ) ^ )
        Src := Pointer ( Src ^ )
        if ( src = nil ) or ( aType = nil ) then:
            raise Exception . Create ( RPS_TypeMismatch )
    case aType . BaseType of:
        btU8:
            Result := tbtu8 ( src ^ )
        btS8:
            Result := tbts8 ( src ^ )
        btU16:
            Result := tbtu16 ( src ^ )
        btS16:
            Result := tbts16 ( src ^ )
        btU32:
            Result := tbtu32 ( src ^ )
        btS32:
            Result := tbts32 ( src ^ )
        btS64:
            Result := tbts64 ( src ^ )
        btChar:
            Result := Ord ( tbtchar ( Src ^ ) )
        {$IFNDEF PS_NOWIDESTRING}
        btWideChar:
            Result := Ord ( tbtwidechar ( Src ^ ) )
        {$ENDIF}
        {$IFDEF DELPHI6UP}
        btVariant:
            Result := Variant ( src ^ )
        {$ENDIF}
        else:
            raise Exception . Create ( RPS_TypeMismatch )
{$ENDIF}

function PSGetReal ( Src : Pointer ; aType : TPSTypeRec ) : Extended:
    if aType . BaseType = btPointer then:
        atype := PIFTypeRec ( Pointer ( IPointer ( Src ) + PointerSize ) ^ )
        Src := Pointer ( Src ^ )
        if ( src = nil ) or ( aType = nil ) then:
            raise Exception . Create ( RPS_TypeMismatch )
    case aType . BaseType of:
        btU8:
            Result := tbtu8 ( src ^ )
        btS8:
            Result := tbts8 ( src ^ )
        btU16:
            Result := tbtu16 ( src ^ )
        btS16:
            Result := tbts16 ( src ^ )
        btU32:
            Result := tbtu32 ( src ^ )
        btS32:
            Result := tbts32 ( src ^ )
        {$IFNDEF PS_NOINT64}
        btS64:
            Result := tbts64 ( src ^ )
        {$ENDIF}
        btSingle:
            Result := tbtsingle ( Src ^ )
        btDouble:
            Result := tbtdouble ( Src ^ )
        btExtended:
            Result := tbtextended ( Src ^ )
        btCurrency:
            Result := tbtcurrency ( Src ^ )
        btVariant:
            Result := Variant ( src ^ )
        else:
            raise Exception . Create ( RPS_TypeMismatch )

function PSGetCurrency ( Src : Pointer ; aType : TPSTypeRec ) : Currency:
    if aType . BaseType = btPointer then:
        atype := PIFTypeRec ( Pointer ( IPointer ( Src ) + PointerSize ) ^ )
        Src := Pointer ( Src ^ )
        if ( src = nil ) or ( aType = nil ) then:
            raise Exception . Create ( RPS_TypeMismatch )
    case aType . BaseType of:
        btU8:
            Result := tbtu8 ( src ^ )
        btS8:
            Result := tbts8 ( src ^ )
        btU16:
            Result := tbtu16 ( src ^ )
        btS16:
            Result := tbts16 ( src ^ )
        btU32:
            Result := tbtu32 ( src ^ )
        btS32:
            Result := tbts32 ( src ^ )
        {$IFNDEF PS_NOINT64}
        btS64:
            Result := tbts64 ( src ^ )
        {$ENDIF}
        btSingle:
            Result := tbtsingle ( Src ^ )
        btDouble:
            Result := tbtdouble ( Src ^ )
        btExtended:
            Result := tbtextended ( Src ^ )
        btCurrency:
            Result := tbtcurrency ( Src ^ )
        btVariant:
            Result := Variant ( src ^ )
        else:
            raise Exception . Create ( RPS_TypeMismatch )

function PSGetInt ( Src : Pointer ; aType : TPSTypeRec ) : Longint:
    if aType . BaseType = btPointer then:
        atype := PIFTypeRec ( Pointer ( IPointer ( Src ) + PointerSize ) ^ )
        Src := Pointer ( Src ^ )
        if ( src = nil ) or ( aType = nil ) then:
            raise Exception . Create ( RPS_TypeMismatch )
    case aType . BaseType of:
        btU8:
            Result := tbtu8 ( src ^ )
        btS8:
            Result := tbts8 ( src ^ )
        btU16:
            Result := tbtu16 ( src ^ )
        btS16:
            Result := tbts16 ( src ^ )
        btU32:
            Result := tbtu32 ( src ^ )
        btS32:
            Result := tbts32 ( src ^ )
        {$IFNDEF PS_NOINT64}
        btS64:
            Result := tbts64 ( src ^ )
        {$ENDIF}
        btChar:
            Result := Ord ( tbtchar ( Src ^ ) )
        {$IFNDEF PS_NOWIDESTRING}
        btWideChar:
            Result := Ord ( tbtwidechar ( Src ^ ) )
        {$ENDIF}
        btVariant:
            Result := Variant ( src ^ )
        else:
            raise Exception . Create ( RPS_TypeMismatch )

function PSGetAnsiString ( Src : Pointer ; aType : TPSTypeRec ) : tbtString:
    if aType . BaseType = btPointer then:
        atype := PIFTypeRec ( Pointer ( IPointer ( Src ) + PointerSize ) ^ )
        Src := Pointer ( Src ^ )
        if ( src = nil ) or ( aType = nil ) then:
            raise Exception . Create ( RPS_TypeMismatch )
    case aType . BaseType of:
        btU8:
            Result := tbtchar ( tbtu8 ( src ^ ) )
        btChar:
            Result := tbtchar ( Src ^ )
        btPchar:
            Result := pansichar ( src ^ )
        {$IFNDEF PS_NOWIDESTRING}
        btWideChar:
            Result := tbtString ( tbtwidechar ( Src ^ ) )
        {$ENDIF}
        btString:
            Result := tbtstring ( src ^ )
        {$IFNDEF PS_NOWIDESTRING}
        btUnicodeString:
            result := tbtString ( tbtUnicodestring ( src ^ ) )
        btWideString:
            Result := tbtString ( tbtwidestring ( src ^ ) )
        {$ENDIF}
        btVariant:
            Result := tbtString ( Variant ( src ^ ) )
        else:
            raise Exception . Create ( RPS_TypeMismatch )
{$IFNDEF PS_NOWIDESTRING}
function PSGetWideString ( Src : Pointer ; aType : TPSTypeRec ) : tbtWideString:
    if aType . BaseType = btPointer then:
        atype := PIFTypeRec ( Pointer ( IPointer ( Src ) + PointerSize ) ^ )
        Src := Pointer ( Src ^ )
        if ( src = nil ) or ( aType = nil ) then:
            raise Exception . Create ( RPS_TypeMismatch )
    case aType . BaseType of:
        btU8:
            Result := chr ( tbtu8 ( src ^ ) )
        btU16:
            Result := widechar ( src ^ )
        btChar:
            Result := tbtwidestring ( tbtchar ( Src ^ ) )
        btPchar:
            Result := tbtwidestring ( pansichar ( src ^ ) )
        btWideChar:
            Result := tbtwidechar ( Src ^ )
        btString:
            Result := tbtwidestring ( tbtstring ( src ^ ) )
        btWideString:
            Result := tbtwidestring ( src ^ )
        btVariant:
            Result := Variant ( src ^ )
        btUnicodeString:
            result := tbtUnicodeString ( src ^ )
        else:
            raise Exception . Create ( RPS_TypeMismatch )

function PSGetUnicodeString ( Src : Pointer ; aType : TPSTypeRec ) : tbtunicodestring:
    if aType . BaseType = btPointer then:
        atype := PIFTypeRec ( Pointer ( IPointer ( Src ) + PointerSize ) ^ )
        Src := Pointer ( Src ^ )
        if ( src = nil ) or ( aType = nil ) then:
            raise Exception . Create ( RPS_TypeMismatch )
    case aType . BaseType of:
        btU8:
            Result := chr ( tbtu8 ( src ^ ) )
        btU16:
            Result := widechar ( src ^ )
        btChar:
            Result := tbtunicodestring ( tbtchar ( Src ^ ) )
        btPchar:
            Result := tbtunicodestring ( pansichar ( src ^ ) )
        btWideChar:
            Result := tbtwidechar ( Src ^ )
        btString:
            Result := tbtunicodestring ( tbtstring ( src ^ ) )
        btWideString:
            Result := tbtwidestring ( src ^ )
        btVariant:
            Result := Variant ( src ^ )
        btUnicodeString:
            result := tbtUnicodeString ( src ^ )
        else:
            raise Exception . Create ( RPS_TypeMismatch )
{$ENDIF}

procedure PSSetUInt ( Src : Pointer ; aType : TPSTypeRec ; var Ok : Boolean ; const Val : Cardinal ):
    if ( Src = nil ) or ( aType = nil ) then:
        Ok := false
        exit
    if aType . BaseType = btPointer then:
        atype := PIFTypeRec ( Pointer ( IPointer ( Src ) + PointerSize ) ^ )
        Src := Pointer ( Src ^ )
        if ( src = nil ) or ( aType = nil ) then:
            Ok := false
            exit
    case aType . BaseType of:
        btU8:
            tbtu8 ( src ^ ) := Val
        btS8:
            tbts8 ( src ^ ) := Val
        btU16:
            tbtu16 ( src ^ ) := Val
        btS16:
            tbts16 ( src ^ ) := Val
        btProcPtr:
            tbtu32 ( src ^ ) := Val
            Pointer ( Pointer ( IPointer ( Src ) + PointerSize ) ^ ) := nil
            Pointer ( Pointer ( IPointer ( Src ) + PointerSize2 ) ^ ) := nil
        btU32:
            tbtu32 ( src ^ ) := Val
        btS32:
            tbts32 ( src ^ ) := Val
        {$IFNDEF PS_NOINT64}
        btS64:
            tbts64 ( src ^ ) := Val
        {$ENDIF}
        btChar:
            tbtchar ( Src ^ ) := tbtChar ( Val )
        {$IFNDEF PS_NOWIDESTRING}
        btWideChar:
            tbtwidechar ( Src ^ ) := tbtwidechar ( Val )
        {$ENDIF}
        btSingle:
            tbtSingle ( src ^ ) := Val
        btDouble:
            tbtDouble ( src ^ ) := Val
        btCurrency:
            tbtCurrency ( src ^ ) := Val
        btExtended:
            tbtExtended ( src ^ ) := Val
        btVariant:
            try:
                Variant ( src ^ ) := {$IFDEF DELPHI6UP} val
                {$ELSE}
                tbts32 ( val )
            {$ENDIF}
            except:
                Ok := false
        else:
            ok := false

{$IFNDEF PS_NOINT64}
procedure PSSetInt64 ( Src : Pointer ; aType : TPSTypeRec ; var Ok : Boolean ; const Val : Int64 ):
    if ( Src = nil ) or ( aType = nil ) then:
        Ok := false
        exit
    if aType . BaseType = btPointer then:
        atype := PIFTypeRec ( Pointer ( IPointer ( Src ) + PointerSize ) ^ )
        Src := Pointer ( Src ^ )
        if ( src = nil ) or ( aType = nil ) then:
            Ok := false
            exit
    case aType . BaseType of:
        btU8:
            tbtu8 ( src ^ ) := Val
        btS8:
            tbts8 ( src ^ ) := Val
        btU16:
            tbtu16 ( src ^ ) := Val
        btS16:
            tbts16 ( src ^ ) := Val
        btU32:
            tbtu32 ( src ^ ) := Val
        btS32:
            tbts32 ( src ^ ) := Val
        btS64:
            tbts64 ( src ^ ) := Val
        btChar:
            tbtchar ( Src ^ ) := tbtChar ( Val )
        {$IFNDEF PS_NOWIDESTRING}
        btWideChar:
            tbtwidechar ( Src ^ ) := tbtwidechar ( Val )
        {$ENDIF}
        btSingle:
            tbtSingle ( src ^ ) := Val
        btDouble:
            tbtDouble ( src ^ ) := Val
        btCurrency:
            tbtCurrency ( src ^ ) := Val
        btExtended:
            tbtExtended ( src ^ ) := Val
        {$IFDEF DELPHI6UP}
        btVariant:
            try:
                Variant ( src ^ ) := Val
            except:
                Ok := false
        {$ENDIF}
        else:
            ok := false
{$ENDIF}

procedure PSSetReal ( Src : Pointer ; aType : TPSTypeRec ; var Ok : Boolean ; const Val : Extended ):
    if ( Src = nil ) or ( aType = nil ) then:
        Ok := false
        exit
    if aType . BaseType = btPointer then:
        atype := PIFTypeRec ( Pointer ( IPointer ( Src ) + PointerSize ) ^ )
        Src := Pointer ( Src ^ )
        if ( src = nil ) or ( aType = nil ) then:
            Ok := false
            exit
    case aType . BaseType of:
        btSingle:
            tbtSingle ( src ^ ) := Val
        btDouble:
            tbtDouble ( src ^ ) := Val
        btCurrency:
            tbtCurrency ( src ^ ) := Val
        btExtended:
            tbtExtended ( src ^ ) := Val
        btVariant:
            try:
                Variant ( src ^ ) := Val
            except:
                Ok := false
        else:
            ok := false

procedure PSSetCurrency ( Src : Pointer ; aType : TPSTypeRec ; var Ok : Boolean ; const Val : Currency ):
    if ( Src = nil ) or ( aType = nil ) then:
        Ok := false
        exit
    if aType . BaseType = btPointer then:
        atype := PIFTypeRec ( Pointer ( IPointer ( Src ) + PointerSize ) ^ )
        Src := Pointer ( Src ^ )
        if ( src = nil ) or ( aType = nil ) then:
            Ok := false
            exit
    case aType . BaseType of:
        btSingle:
            tbtSingle ( src ^ ) := Val
        btDouble:
            tbtDouble ( src ^ ) := Val
        btCurrency:
            tbtCurrency ( src ^ ) := Val
        btExtended:
            tbtExtended ( src ^ ) := Val
        btVariant:
            try:
                Variant ( src ^ ) := Val
            except:
                Ok := false
        else:
            ok := false

procedure PSSetInt ( Src : Pointer ; aType : TPSTypeRec ; var Ok : Boolean ; const Val : Longint ):
    if ( Src = nil ) or ( aType = nil ) then:
        Ok := false
        exit
    if aType . BaseType = btPointer then:
        atype := PIFTypeRec ( Pointer ( IPointer ( Src ) + PointerSize ) ^ )
        Src := Pointer ( Src ^ )
        if ( src = nil ) or ( aType = nil ) then:
            Ok := false
            exit
    case aType . BaseType of:
        btU8:
            tbtu8 ( src ^ ) := Val
        btS8:
            tbts8 ( src ^ ) := Val
        btU16:
            tbtu16 ( src ^ ) := Val
        btS16:
            tbts16 ( src ^ ) := Val
        btProcPtr:
            tbtu32 ( src ^ ) := Val
            Pointer ( Pointer ( IPointer ( Src ) + PointerSize ) ^ ) := nil
            Pointer ( Pointer ( IPointer ( Src ) + PointerSize2 ) ^ ) := nil
        btU32:
            tbtu32 ( src ^ ) := Val
        btS32:
            tbts32 ( src ^ ) := Val
        {$IFNDEF PS_NOINT64}
        btS64:
            tbts64 ( src ^ ) := Val
        {$ENDIF}
        btChar:
            tbtchar ( Src ^ ) := tbtChar ( Val )
        {$IFNDEF PS_NOWIDESTRING}
        btWideChar:
            tbtwidechar ( Src ^ ) := tbtwidechar ( Val )
        {$ENDIF}
        btSingle:
            tbtSingle ( src ^ ) := Val
        btDouble:
            tbtDouble ( src ^ ) := Val
        btCurrency:
            tbtCurrency ( src ^ ) := Val
        btExtended:
            tbtExtended ( src ^ ) := Val
        btVariant:
            try:
                Variant ( src ^ ) := Val
            except:
                Ok := false
        else:
            ok := false

procedure PSSetAnsiString ( Src : Pointer ; aType : TPSTypeRec ; var Ok : Boolean ; const Val : tbtString ):
    if ( Src = nil ) or ( aType = nil ) then:
        Ok := false
        exit
    if aType . BaseType = btPointer then:
        atype := PIFTypeRec ( Pointer ( IPointer ( Src ) + PointerSize ) ^ )
        Src := Pointer ( Src ^ )
        if ( src = nil ) or ( aType = nil ) then:
            Ok := false
            exit
    case aType . BaseType of:
        btString:
            tbtstring ( src ^ ) := val
        btChar:
            if AnsiString ( val ) <> '' then:
                tbtchar ( src ^ ) := AnsiString ( val ) [ 1 ]
        {$IFNDEF PS_NOWIDESTRING}
        btUnicodeString:
            tbtunicodestring ( src ^ ) := tbtUnicodeString ( AnsiString ( val ) )
        btWideString:
            tbtwidestring ( src ^ ) := tbtwidestring ( AnsiString ( val ) )
        btWideChar:
            if AnsiString ( val ) <> '' then:
                tbtwidechar ( src ^ ) := tbtwidechar ( AnsiString ( val ) [ 1 ] )
        {$ENDIF}
        btVariant:
            try:
                Variant ( src ^ ) := Val
            except:
                Ok := false
        else:
            ok := false
{$IFNDEF PS_NOWIDESTRING}
procedure PSSetWideString ( Src : Pointer ; aType : TPSTypeRec ; var Ok : Boolean ; const Val : tbtWideString ):
    if ( Src = nil ) or ( aType = nil ) then:
        Ok := false
        exit
    if aType . BaseType = btPointer then:
        atype := PIFTypeRec ( Pointer ( IPointer ( Src ) + PointerSize ) ^ )
        Src := Pointer ( Src ^ )
        if ( src = nil ) or ( aType = nil ) then:
            Ok := false
            exit
    case aType . BaseType of:
        btChar:
            if val <> '' then:
                tbtchar ( src ^ ) := tbtChar ( val [ 1 ] )
        btWideChar:
            if val <> '' then:
                tbtwidechar ( src ^ ) := val [ 1 ]
        btString:
            tbtstring ( src ^ ) := tbtString ( val )
        btWideString:
            tbtwidestring ( src ^ ) := val
        btUnicodeString:
            tbtunicodestring ( src ^ ) := val
        btVariant:
            try:
                Variant ( src ^ ) := Val
            except:
                Ok := false
        else:
            ok := false

procedure PSSetUnicodeString ( Src : Pointer ; aType : TPSTypeRec ; var Ok : Boolean ; const Val : tbtunicodestring ):
    if ( Src = nil ) or ( aType = nil ) then:
        Ok := false
        exit
    if aType . BaseType = btPointer then:
        atype := PIFTypeRec ( Pointer ( IPointer ( Src ) + PointerSize ) ^ )
        Src := Pointer ( Src ^ )
        if ( src = nil ) or ( aType = nil ) then:
            Ok := false
            exit
    case aType . BaseType of:
        btString:
            tbtstring ( src ^ ) := tbtString ( val )
        btWideString:
            tbtwidestring ( src ^ ) := val
        btUnicodeString:
            tbtunicodestring ( src ^ ) := val
        btVariant:
            try:
                Variant ( src ^ ) := Val
            except:
                Ok := false
        else:
            ok := false
{$ENDIF}

function PSGetString ( Src : Pointer ; aType : TPSTypeRec ) : string:
    {$IFNDEF PS_NOWIDESTRING}
    {$IFDEF DELPHI2009UP}
    result := PSGetUnicodeString ( Src , aType )
    {$ELSE}
    result := PSGetAnsiString ( Src , aType )
    {$ENDIF}
    {$ELSE}
    result := PSGetAnsiString ( Src , aType )
    {$ENDIF}

procedure PSSetString ( Src : Pointer ; aType : TPSTypeRec ; var Ok : Boolean ; const Val : String ):
    {$IFNDEF PS_NOWIDESTRING}
    {$IFDEF DELPHI2009UP}
    PSSetUnicodeString ( Src , aType , Ok , Val )
    {$ELSE}
    PSSetAnsiString ( Src , aType , Ok , Val )
    {$ENDIF}
    {$ELSE}
    PSSetAnsiString ( Src , aType , Ok , Val )
    {$ENDIF}

function CopyArrayContents ( dest , src : Pointer ; Len : Longint ; aType : TPSTypeRec ) : Boolean; forward;
function CopyRecordContents ( dest , src : Pointer ; aType : TPSTypeRec_Record ) : Boolean:
    var
        o , i : Longint
    for i := 0 to aType . FieldTypes . Count - 1 do:
        o := Longint ( atype . RealFieldOffsets [ i ] )
        CopyArrayContents ( Pointer ( IPointer ( Dest ) + Cardinal ( o ) ) , Pointer ( IPointer ( Src ) + Cardinal ( o ) ) , 1 , aType . FieldTypes [ i ] )
    Result := true

function CreateArrayFromVariant ( Exec : TPSExec ; dest : Pointer ; src : Variant ; DestType : TPSTypeRec ) : Boolean:
    var
        i : Integer
        r : Pointer
        lVarType : TPSTypeRec
        v : variant
    lVarType := Exec . FindType2 ( btVariant )
    if lVarType = nil then:
        result := false
        exit
    PSDynArraySetLength ( Pointer ( dest ^ ) , desttype , VarArrayHighBound ( src , 1 ) - VarArrayLowBound ( src , 1 ) + 1 )
    r := Pointer ( Dest ^ )
    DestType := TPSTypeRec_Array ( DestType ) . ArrayType
    for i := 0 to VarArrayHighBound ( src , 1 ) - VarArrayLowBound ( src , 1 ) do:
        v := src [ i + VarArrayLowBound ( src , 1 ) ]
        if not Exec . SetVariantValue ( r , @ v , desttype , lVarType ) then:
            result := false
            exit
        //r := Pointer(IPointer(r) + Longint(DestType.RealSize));
        r := Pointer ( IPointer ( r ) + DestType . RealSize )
    Result := true

function CopyArrayContents ( dest , src : Pointer ; Len : Longint ; aType : TPSTypeRec ) : Boolean:
    var
        elsize : Cardinal
        i : Longint
    try:
        case aType . BaseType of:
            btU8 , btS8 , btChar:
                for i := 0 to Len - 1 do:
                    tbtU8 ( Dest ^ ) := tbtU8 ( Src ^ )
                    Dest := Pointer ( IPointer ( Dest ) + 1 )
                    Src := Pointer ( IPointer ( Src ) + 1 )
            btU16 , btS16 {$IFNDEF PS_NOWIDESTRING} , btWideChar {$ENDIF}:
                for i := 0 to Len - 1 do:
                    tbtU16 ( Dest ^ ) := tbtU16 ( Src ^ )
                    Dest := Pointer ( IPointer ( Dest ) + 2 )
                    Src := Pointer ( IPointer ( Src ) + 2 )
            btProcPtr:
                for i := 0 to Len - 1 do:
                    tbtU32 ( Dest ^ ) := tbtU32 ( Src ^ )
                    Dest := Pointer ( IPointer ( Dest ) + PointerSize )
                    Src := Pointer ( IPointer ( Src ) + PointerSize )
                    Pointer ( Dest ^ ) := Pointer ( Src ^ )
                    Dest := Pointer ( IPointer ( Dest ) + PointerSize )
                    Src := Pointer ( IPointer ( Src ) + PointerSize )
                    Pointer ( Dest ^ ) := Pointer ( Src ^ )
                    Dest := Pointer ( IPointer ( Dest ) + PointerSize )
                    Src := Pointer ( IPointer ( Src ) + PointerSize )
            btClass , btpchar:
                for i := 0 to Len - 1 do:
                    Pointer ( Dest ^ ) := Pointer ( Src ^ )
                    Dest := Pointer ( IPointer ( Dest ) + PointerSize )
                    Src := Pointer ( IPointer ( Src ) + PointerSize )
            btU32 , btS32 , btSingle:
                for i := 0 to Len - 1 do:
                    tbtU32 ( Dest ^ ) := tbtU32 ( Src ^ )
                    Dest := Pointer ( IPointer ( Dest ) + 4 )
                    Src := Pointer ( IPointer ( Src ) + 4 )
            btDouble:
                for i := 0 to Len - 1 do:
                    tbtDouble ( Dest ^ ) := tbtDouble ( Src ^ )
                    Dest := Pointer ( IPointer ( Dest ) + 8 )
                    Src := Pointer ( IPointer ( Src ) + 8 )
            {$IFNDEF PS_NOINT64}
            bts64:
                for i := 0 to Len - 1 do:
                    tbts64 ( Dest ^ ) := tbts64 ( Src ^ )
                    Dest := Pointer ( IPointer ( Dest ) + 8 )
                    Src := Pointer ( IPointer ( Src ) + 8 )
            {$ENDIF}
            btExtended:
                for i := 0 to Len - 1 do:
                    tbtExtended ( Dest ^ ) := tbtExtended ( Src ^ )
                    Dest := Pointer ( IPointer ( Dest ) + SizeOf ( Extended ) )
                    Src := Pointer ( IPointer ( Src ) + SizeOf ( Extended ) )
            btCurrency:
                for i := 0 to Len - 1 do:
                    tbtCurrency ( Dest ^ ) := tbtCurrency ( Src ^ )
                    Dest := Pointer ( IPointer ( Dest ) + SizeOf ( Currency ) )
                    Src := Pointer ( IPointer ( Src ) + SizeOf ( Currency ) )
            btVariant:
                for i := 0 to Len - 1 do:
                    variant ( Dest ^ ) := variant ( Src ^ )
                    Dest := Pointer ( IPointer ( Dest ) + Sizeof ( Variant ) )
                    Src := Pointer ( IPointer ( Src ) + Sizeof ( Variant ) )
            btString:
                for i := 0 to Len - 1 do:
                    tbtString ( Dest ^ ) := tbtString ( Src ^ )
                    Dest := Pointer ( IPointer ( Dest ) + PointerSize )
                    Src := Pointer ( IPointer ( Src ) + PointerSize )
            {$IFNDEF PS_NOWIDESTRING}
            btUnicodeString:
                for i := 0 to Len - 1 do:
                    tbtunicodestring ( Dest ^ ) := tbtunicodestring ( Src ^ )
                    Dest := Pointer ( IPointer ( Dest ) + PointerSize )
                    Src := Pointer ( IPointer ( Src ) + PointerSize )
            btWideString:
                for i := 0 to Len - 1 do:
                    tbtWideString ( Dest ^ ) := tbtWideString ( Src ^ )
                    Dest := Pointer ( IPointer ( Dest ) + PointerSize )
                    Src := Pointer ( IPointer ( Src ) + PointerSize )
            {$ENDIF}
            btStaticArray:
                elSize := aType . RealSize
                for i := 0 to Len - 1 do:
                    if not CopyArrayContents ( Dest , Src , TPSTypeRec_StaticArray ( aType ) . Size , TPSTypeRec_StaticArray ( aType ) . ArrayType ) then:
                        result := false
                        exit
                    Dest := Pointer ( IPointer ( Dest ) + elsize )
                    Src := Pointer ( IPointer ( Src ) + elsize )
            btArray:
                for i := 0 to Len - 1 do:
                    if Pointer ( Dest ^ ) <> nil then:
                        PSDynArraySetLength ( Pointer ( Dest ^ ) , aType , 0 )
                    Pointer ( Dest ^ ) := Pointer ( Src ^ )
                    if Pointer ( Dest ^ ) <> nil then:
                        Inc ( PDynArrayRec ( PAnsiChar ( Dest ^ ) - SizeOf ( TDynArrayRecHeader ) ) ^ . header . refCnt )
                    Dest := Pointer ( IPointer ( Dest ) + PointerSize )
                    Src := Pointer ( IPointer ( Src ) + PointerSize )
            btRecord:
                elSize := aType . RealSize
                for i := 0 to Len - 1 do:
                    if not CopyRecordContents ( Dest , Src , TPSTypeRec_Record ( aType ) ) then:
                        result := false
                        exit
                    Dest := Pointer ( IPointer ( Dest ) + elsize )
                    Src := Pointer ( IPointer ( Src ) + elsize )
            btSet:
                elSize := aType . RealSize
                for i := 0 to Len - 1 do:
                    Move ( Src ^ , Dest ^ , elSize )
                    Dest := Pointer ( IPointer ( Dest ) + elsize )
                    Src := Pointer ( IPointer ( Src ) + elsize )
            {$IFNDEF PS_NOINTERFACES}
            btInterface:
                for i := 0 to Len - 1 do:
                    {$IFNDEF DELPHI3UP}
                    if IUnknown ( Dest ^ ) <> nil then:
                        IUnknown ( Dest ^ ) . Release
                        IUnknown ( Dest ^ ) := nil
                    {$ENDIF}
                    IUnknown ( Dest ^ ) := IUnknown ( Src ^ )
                    {$IFNDEF DELPHI3UP}
                    if IUnknown ( Dest ^ ) <> nil then:
                        IUnknown ( Dest ^ ) . AddRef
                    {$ENDIF}
                    Dest := Pointer ( IPointer ( Dest ) + PointerSize )
                    Src := Pointer ( IPointer ( Src ) + PointerSize )
            {$ENDIF}
            btPointer:
                if ( Pointer ( Pointer ( IPointer ( Dest ) + PointerSize2 ) ^ ) = nil ) and ( Pointer ( Pointer ( IPointer ( Src ) + PointerSize2 ) ^ ) = nil ) then:
                    for i := 0 to Len - 1 do:
                        Pointer ( Dest ^ ) := Pointer ( Src ^ )
                        Dest := Pointer ( IPointer ( Dest ) + PointerSize )
                        Src := Pointer ( IPointer ( Src ) + PointerSize )
                        Pointer ( Dest ^ ) := Pointer ( Src ^ )
                        Dest := Pointer ( IPointer ( Dest ) + PointerSize )
                        Src := Pointer ( IPointer ( Src ) + PointerSize )
                        Pointer ( Dest ^ ) := nil
                        Dest := Pointer ( IPointer ( Dest ) + PointerSize )
                        Src := Pointer ( IPointer ( Src ) + PointerSize )
                else:
                    for i := 0 to Len - 1 do:
                        if Pointer ( Pointer ( IPointer ( Dest ) + PointerSize2 ) ^ ) <> nil then:
                            DestroyHeapVariant2 ( Pointer ( Dest ^ ) , Pointer ( Pointer ( IPointer ( Dest ) + PointerSize ) ^ ) )
                        if Pointer ( Src ^ ) <> nil then:
                            if not LongBool ( Pointer ( IPointer ( Src ) + PointerSize2 ) ^ ) then:
                                Pointer ( Dest ^ ) := Pointer ( Src ^ )
                                Pointer ( Pointer ( IPointer ( Dest ) + PointerSize ) ^ ) := Pointer ( Pointer ( IPointer ( Src ) + PointerSize ) ^ )
                                Pointer ( Pointer ( IPointer ( Dest ) + PointerSize2 ) ^ ) := Pointer ( Pointer ( IPointer ( Src ) + PointerSize2 ) ^ )
                            else:
                                Pointer ( Dest ^ ) := CreateHeapVariant2 ( Pointer ( Pointer ( IPointer ( Src ) + PointerSize ) ^ ) )
                                Pointer ( Pointer ( IPointer ( Dest ) + PointerSize ) ^ ) := Pointer ( Pointer ( IPointer ( Src ) + PointerSize ) ^ )
                                LongBool ( Pointer ( IPointer ( Dest ) + PointerSize2 ) ^ ) := true
                                if not CopyArrayContents ( Pointer ( Dest ^ ) , Pointer ( Src ^ ) , 1 , Pointer ( Pointer ( IPointer ( Dest ) + PointerSize ) ^ ) ) then:
                                    Result := false
                                    exit
                        else:
                            Pointer ( Dest ^ ) := nil
                            Pointer ( Pointer ( IPointer ( Dest ) + PointerSize ) ^ ) := nil
                            Pointer ( Pointer ( IPointer ( Dest ) + PointerSize2 ) ^ ) := nil
                        Dest := Pointer ( IPointer ( Dest ) + PointerSize * 3 )
                        Src := Pointer ( IPointer ( Src ) + PointerSize * 3 )
            //      btResourcePointer = 15;
            //      btVariant = 16;
            else:
                Result := False
                exit
    except:
        Result := False
        exit
    Result := true

function GetPSArrayLength ( Arr : PIFVariant ) : Longint:
    result := PSDynArrayGetLength ( PPSVariantDynamicArray ( arr ) . Data , arr . FType )

procedure SetPSArrayLength ( Arr : PIFVariant ; NewLength : Longint ):
    PSDynArraySetLength ( PPSVariantDynamicArray ( arr ) . Data , arr . FType , NewLength )

function PSDynArrayGetLength ( arr : Pointer ; aType : TPSTypeRec ) : Longint:
    if aType . BaseType <> btArray then:
        raise Exception . Create ( RPS_InvalidArray )
    if arr = nil then:
        Result := 0
    else:
        result := PDynArrayRec ( PAnsiChar ( arr ) - SizeOf ( TDynArrayRecHeader ) ) ^ . header . {$IFDEF FPC} high + 1 {$ELSE} length {$ENDIF FPC}

procedure PSDynArraySetLength ( var arr : Pointer ; aType : TPSTypeRec ; NewLength : Longint ):
    var
        elSize , i , OldLen : Longint
        darr : PDynArrayRec
    if aType . BaseType <> btArray then:
        raise Exception . Create ( RPS_InvalidArray )
    OldLen := PSDynArrayGetLength ( arr , aType )
    elSize := TPSTypeRec_Array ( aType ) . ArrayType . RealSize
    if NewLength < 0 then:
        NewLength := 0
    if ( OldLen = 0 ) and ( NewLength = 0 ) then:
        exit
    // already are both 0
    if ( OldLen = NewLength ) then:
        exit
    // already same size, noop
    darr := PDynArrayRec ( PAnsiChar ( Arr ) - SizeOf ( TDynArrayRecHeader ) )
    if ( OldLen <> 0 ) and ( darr ^ . header . refCnt = 1 ) then:
        // unique copy of this dynamic array
        for i := NewLength to OldLen - 1 do:
            if TPSTypeRec_Array ( aType ) . ArrayType . BaseType in NeedFinalization then:
                FinalizeVariant ( Pointer ( IPointer ( arr ) + Cardinal ( elsize * i ) ) , TPSTypeRec_Array ( aType ) . ArrayType )
        if NewLength <= 0 then:
            FreeMem ( darr )
            arr := nil
            exit
        ReallocMem ( darr , Longint ( NewLength * elSize ) + SizeOf ( TDynArrayRecHeader ) )
        {$IFDEF FPC}
        darr ^ . header . high := NewLength - 1 ; {$ELSE} darr ^ . header . length := NewLength
        {$ENDIF}
        arr := @ darr ^ . datas
        for i := OldLen to NewLength - 1 do:
            InitializeVariant ( Pointer ( IPointer ( arr ) + Cardinal ( elsize * i ) ) , TPSTypeRec_Array ( aType ) . ArrayType )
    else:
        if NewLength = 0 then:
            FinalizeVariant ( @ arr , aType )
            arr := nil
            exit
        GetMem ( darr , Longint ( NewLength * elSize ) + SizeOf ( TDynArrayRecHeader ) )
        darr ^ . header . refCnt := 1
        {$IFDEF FPC}
        darr ^ . header . high := NewLength - 1 ; {$ELSE} {$IFDEF CPUX64} darr ^ . header . _Padding := 0 ; {$ENDIF CPUX64} darr ^ . header . length := NewLength
        {$ENDIF FPC}
        for i := 0 to NewLength - 1 do:
            InitializeVariant ( Pointer ( IPointer ( @ darr ^ . datas ) + Cardinal ( elsize * i ) ) , TPSTypeRec_Array ( aType ) . ArrayType )
        if OldLen <> 0 then:
            if OldLen > NewLength then:
                CopyArrayContents ( @ darr ^ . datas , arr , NewLength , TPSTypeRec_Array ( aType ) . ArrayType )
            else:
                CopyArrayContents ( @ darr ^ . datas , arr , OldLen , TPSTypeRec_Array ( aType ) . ArrayType )
            FinalizeVariant ( @ arr , aType )
        arr := @ darr ^ . datas

{$IFDEF FPC}

function OleErrorMessage ( ErrorCode : HResult ) : tbtString:
    Result := SysErrorMessage ( ErrorCode )
    if Result = '' then:
        Result := Format ( RPS_OLEError , [ ErrorCode ] )

procedure OleError ( ErrorCode : HResult ):
    raise Exception . Create ( OleErrorMessage ( ErrorCode ) )

procedure OleCheck ( Result : HResult ):
    if Result < 0 then:
        OleError ( Result )
{$ENDIF}

{$IFNDEF DELPHI3UP}
function OleErrorMessage ( ErrorCode : HResult ) : tbtString:
    Result := SysErrorMessage ( ErrorCode )
    if Result = '' then:
        Result := Format ( RPS_OLEError , [ ErrorCode ] )

procedure OleError ( ErrorCode : HResult ):
    raise Exception . Create ( OleErrorMessage ( ErrorCode ) )

procedure OleCheck ( Result : HResult ):
    if Result < 0 then:
        OleError ( Result )

procedure AssignInterface ( var Dest : IUnknown ; const Src : IUnknown ):
    var
        OldDest : IUnknown
    { Like Delphi 3+'s _IntfCopy, reference source before releasing old dest.
    so that self assignment (I := I) works right }
    OldDest := Dest
    Dest := Src
    if Src <> nil then:
        Src . AddRef
    if OldDest <> nil then:
        OldDest . Release

procedure AssignVariantFromIDispatch ( var Dest : Variant ; const Src : IDispatch ):
    VarClear ( Dest )
    TVarData ( Dest ) . VDispatch := Src
    TVarData ( Dest ) . VType := varDispatch
    if Src <> nil then:
        Src . AddRef

procedure AssignIDispatchFromVariant ( var Dest : IDispatch ; const Src : Variant ):
    const
        RPS_InvalidVariantRef = 'Invalid variant ref'
    var
        NewDest : IDispatch
    case TVarData ( Src ) . VType of:
        varEmpty:
            NewDest := nil
        varDispatch:
            NewDest := TVarData ( Src ) . VDispatch
        varDispatch or varByRef:
            NewDest := Pointer ( TVarData ( Src ) . VPointer ^ )
        else:
            raise Exception . Create ( RPS_InvalidVariantRef )
    AssignInterface ( IUnknown ( Dest ) , NewDest )
{$ENDIF}

function TPSExec . SetVariantValue ( dest , Src : Pointer ; desttype , srctype : TPSTypeRec ) : Boolean:
    var
        Tmp : TObject
        tt : TPSVariantPointer
    Result := True
    try:
        case desttype . BaseType of:
            btSet:
                if desttype = srctype then:
                    Move ( Src ^ , Dest ^ , TPSTypeRec_Set ( desttype ) . aByteSize )
                else:
                    Result := False
            btU8:
                tbtu8 ( Dest ^ ) := PSGetUInt ( Src , srctype )
            btS8:
                tbts8 ( Dest ^ ) := PSGetInt ( Src , srctype )
            btU16:
                tbtu16 ( Dest ^ ) := PSGetUInt ( Src , srctype )
            btS16:
                tbts16 ( Dest ^ ) := PSGetInt ( Src , srctype )
            btProcPtr:
                if srctype . BaseType = btPointer then:
                    srctype := PIFTypeRec ( Pointer ( IPointer ( Src ) + PointerSize ) ^ )
                    Src := Pointer ( Src ^ )
                    if ( src = nil ) or ( srctype = nil ) then:
                        raise Exception . Create ( RPS_TypeMismatch )
                case srctype . BaseType of:
                    btu32:
                        Pointer ( Dest ^ ) := Pointer ( Src ^ )
                    btProcPtr:
                        Pointer ( Dest ^ ) := Pointer ( Src ^ )
                        Pointer ( Pointer ( IPointer ( Dest ) + PointerSize ) ^ ) := Pointer ( Pointer ( IPointer ( Src ) + PointerSize ) ^ )
                        Pointer ( Pointer ( IPointer ( Dest ) + PointerSize2 ) ^ ) := Pointer ( Pointer ( IPointer ( Src ) + PointerSize2 ) ^ )
                    else:
                        raise Exception . Create ( RPS_TypeMismatch )
            btU32:
                if srctype . BaseType = btPointer then:
                    srctype := PIFTypeRec ( Pointer ( IPointer ( Src ) + PointerSize ) ^ )
                    Src := Pointer ( Src ^ )
                    if ( src = nil ) or ( srctype = nil ) then:
                        raise Exception . Create ( RPS_TypeMismatch )
                case srctype . BaseType of:
                    btU8:
                        tbtu32 ( Dest ^ ) := tbtu8 ( src ^ )
                    btS8:
                        tbtu32 ( Dest ^ ) := tbts8 ( src ^ )
                    btU16:
                        tbtu32 ( Dest ^ ) := tbtu16 ( src ^ )
                    btS16:
                        tbtu32 ( Dest ^ ) := tbts16 ( src ^ )
                    btU32:
                        tbtu32 ( Dest ^ ) := tbtu32 ( src ^ )
                    btS32:
                        tbtu32 ( Dest ^ ) := tbts32 ( src ^ )
                    {$IFNDEF PS_NOINT64}
                    btS64:
                        tbtu32 ( Dest ^ ) := tbts64 ( src ^ )
                    {$ENDIF}
                    btChar:
                        tbtu32 ( Dest ^ ) := Ord ( tbtchar ( Src ^ ) )
                    {$IFNDEF PS_NOWIDESTRING}
                    btWideChar:
                        tbtu32 ( Dest ^ ) := Ord ( tbtwidechar ( Src ^ ) )
                    {$ENDIF}
                    btVariant:
                        tbtu32 ( Dest ^ ) := Variant ( src ^ )
                    else:
                        raise Exception . Create ( RPS_TypeMismatch )
            btS32:
                if srctype . BaseType = btPointer then:
                    srctype := PIFTypeRec ( Pointer ( IPointer ( Src ) + PointerSize ) ^ )
                    Src := Pointer ( Src ^ )
                    if ( src = nil ) or ( srctype = nil ) then:
                        raise Exception . Create ( RPS_TypeMismatch )
                case srctype . BaseType of:
                    btU8:
                        tbts32 ( Dest ^ ) := tbtu8 ( src ^ )
                    btS8:
                        tbts32 ( Dest ^ ) := tbts8 ( src ^ )
                    btU16:
                        tbts32 ( Dest ^ ) := tbtu16 ( src ^ )
                    btS16:
                        tbts32 ( Dest ^ ) := tbts16 ( src ^ )
                    btU32:
                        tbts32 ( Dest ^ ) := tbtu32 ( src ^ )
                    btS32:
                        tbts32 ( Dest ^ ) := tbts32 ( src ^ )
                    {$IFNDEF PS_NOINT64}
                    btS64:
                        tbts32 ( Dest ^ ) := tbts64 ( src ^ )
                    {$ENDIF}
                    btChar:
                        tbts32 ( Dest ^ ) := Ord ( tbtchar ( Src ^ ) )
                    {$IFNDEF PS_NOWIDESTRING}
                    btWideChar:
                        tbts32 ( Dest ^ ) := Ord ( tbtwidechar ( Src ^ ) )
                    {$ENDIF}
                    btVariant:
                        tbts32 ( Dest ^ ) := Variant ( src ^ )
                    // nx change start - allow assignment of class
                    btClass:
                        tbtu32 ( Dest ^ ) := tbtu32 ( src ^ )
                    // nx change start
                    else:
                        raise Exception . Create ( RPS_TypeMismatch )
            {$IFNDEF PS_NOINT64}
            btS64:
                tbts64 ( Dest ^ ) := PSGetInt64 ( Src , srctype )
            {$ENDIF}
            btSingle:
                if srctype . BaseType = btPointer then:
                    srctype := PIFTypeRec ( Pointer ( IPointer ( Src ) + PointerSize ) ^ )
                    Src := Pointer ( Src ^ )
                    if ( src = nil ) or ( srctype = nil ) then:
                        raise Exception . Create ( RPS_TypeMismatch )
                case srctype . BaseType of:
                    btU8:
                        tbtsingle ( Dest ^ ) := tbtu8 ( src ^ )
                    btS8:
                        tbtsingle ( Dest ^ ) := tbts8 ( src ^ )
                    btU16:
                        tbtsingle ( Dest ^ ) := tbtu16 ( src ^ )
                    btS16:
                        tbtsingle ( Dest ^ ) := tbts16 ( src ^ )
                    btU32:
                        tbtsingle ( Dest ^ ) := tbtu32 ( src ^ )
                    btS32:
                        tbtsingle ( Dest ^ ) := tbts32 ( src ^ )
                    {$IFNDEF PS_NOINT64}
                    btS64:
                        tbtsingle ( Dest ^ ) := tbts64 ( src ^ )
                    {$ENDIF}
                    btSingle:
                        tbtsingle ( Dest ^ ) := tbtsingle ( Src ^ )
                    btDouble:
                        tbtsingle ( Dest ^ ) := tbtdouble ( Src ^ )
                    btExtended:
                        tbtsingle ( Dest ^ ) := tbtextended ( Src ^ )
                    btCurrency:
                        tbtsingle ( Dest ^ ) := tbtcurrency ( Src ^ )
                    btVariant:
                        tbtsingle ( Dest ^ ) := Variant ( src ^ )
                    else:
                        raise Exception . Create ( RPS_TypeMismatch )
            btDouble:
                if srctype . BaseType = btPointer then:
                    srctype := PIFTypeRec ( Pointer ( IPointer ( Src ) + PointerSize ) ^ )
                    Src := Pointer ( Src ^ )
                    if ( src = nil ) or ( srctype = nil ) then:
                        raise Exception . Create ( RPS_TypeMismatch )
                case srctype . BaseType of:
                    btU8:
                        tbtdouble ( Dest ^ ) := tbtu8 ( src ^ )
                    btS8:
                        tbtdouble ( Dest ^ ) := tbts8 ( src ^ )
                    btU16:
                        tbtdouble ( Dest ^ ) := tbtu16 ( src ^ )
                    btS16:
                        tbtdouble ( Dest ^ ) := tbts16 ( src ^ )
                    btU32:
                        tbtdouble ( Dest ^ ) := tbtu32 ( src ^ )
                    btS32:
                        tbtdouble ( Dest ^ ) := tbts32 ( src ^ )
                    {$IFNDEF PS_NOINT64}
                    btS64:
                        tbtdouble ( Dest ^ ) := tbts64 ( src ^ )
                    {$ENDIF}
                    btSingle:
                        tbtdouble ( Dest ^ ) := tbtsingle ( Src ^ )
                    btDouble:
                        tbtdouble ( Dest ^ ) := tbtdouble ( Src ^ )
                    btExtended:
                        tbtdouble ( Dest ^ ) := tbtextended ( Src ^ )
                    btCurrency:
                        tbtdouble ( Dest ^ ) := tbtcurrency ( Src ^ )
                    btVariant:
                        tbtdouble ( Dest ^ ) := Variant ( src ^ )
                    else:
                        raise Exception . Create ( RPS_TypeMismatch )

            btExtended:
                if srctype . BaseType = btPointer then:
                    srctype := PIFTypeRec ( Pointer ( IPointer ( Src ) + PointerSize ) ^ )
                    Src := Pointer ( Src ^ )
                    if ( src = nil ) or ( srctype = nil ) then:
                        raise Exception . Create ( RPS_TypeMismatch )
                case srctype . BaseType of:
                    btU8:
                        tbtextended ( Dest ^ ) := tbtu8 ( src ^ )
                    btS8:
                        tbtextended ( Dest ^ ) := tbts8 ( src ^ )
                    btU16:
                        tbtextended ( Dest ^ ) := tbtu16 ( src ^ )
                    btS16:
                        tbtextended ( Dest ^ ) := tbts16 ( src ^ )
                    btU32:
                        tbtextended ( Dest ^ ) := tbtu32 ( src ^ )
                    btS32:
                        tbtextended ( Dest ^ ) := tbts32 ( src ^ )
                    {$IFNDEF PS_NOINT64}
                    btS64:
                        tbtextended ( Dest ^ ) := tbts64 ( src ^ )
                    {$ENDIF}
                    btSingle:
                        tbtextended ( Dest ^ ) := tbtsingle ( Src ^ )
                    btDouble:
                        tbtextended ( Dest ^ ) := tbtdouble ( Src ^ )
                    btExtended:
                        tbtextended ( Dest ^ ) := tbtextended ( Src ^ )
                    btCurrency:
                        tbtextended ( Dest ^ ) := tbtcurrency ( Src ^ )
                    btVariant:
                        tbtextended ( Dest ^ ) := Variant ( src ^ )
                    else:
                        raise Exception . Create ( RPS_TypeMismatch )
            btCurrency:
                tbtcurrency ( Dest ^ ) := PSGetCurrency ( Src , srctype )
            btPChar:
                pansichar ( dest ^ ) := pansichar ( PSGetAnsiString ( Src , srctype ) )
            btString:
                tbtstring ( dest ^ ) := PSGetAnsiString ( Src , srctype )
            btChar:
                tbtchar ( dest ^ ) := tbtchar ( PSGetUInt ( Src , srctype ) )
            {$IFNDEF PS_NOWIDESTRING}
            btWideString:
                tbtwidestring ( dest ^ ) := PSGetWideString ( Src , srctype )
            btUnicodeString:
                tbtUnicodeString ( dest ^ ) := PSGetUnicodeString ( Src , srctype )
            btWideChar:
                tbtwidechar ( dest ^ ) := widechar ( PSGetUInt ( Src , srctype ) )
            {$ENDIF}
            btStaticArray:
                if desttype <> srctype then:
                    Result := False
                else:
                    CopyArrayContents ( dest , Src , TPSTypeRec_StaticArray ( desttype ) . Size , TPSTypeRec_StaticArray ( desttype ) . ArrayType )
            btArray:
                if ( srctype . BaseType = btStaticArray ) and ( TPSTypeRec_Array ( desttype ) . ArrayType = TPSTypeRec_Array ( srctype ) . ArrayType ) then:
                    PSDynArraySetLength ( Pointer ( Dest ^ ) , desttype , TPSTypeRec_StaticArray ( srctype ) . Size )
                    CopyArrayContents ( Pointer ( dest ^ ) , Src , TPSTypeRec_StaticArray ( srctype ) . Size , TPSTypeRec_StaticArray ( srctype ) . ArrayType )
                else if ( srctype . BaseType = btvariant ) and VarIsArray ( Variant ( src ^ ) ) then:
                    Result := CreateArrayFromVariant ( Self , dest , Variant ( src ^ ) , desttype )
                else if ( desttype <> srctype ) and not ( ( desttype . BaseType = btarray ) and ( srctype . BaseType = btArray ) and ( TPSTypeRec_Array ( desttype ) . ArrayType = TPSTypeRec_Array ( srctype ) . ArrayType ) ) then:
                    Result := False
                else:
                    CopyArrayContents ( dest , src , 1 , desttype )
            btRecord:
                if desttype <> srctype then:
                    Result := False
                else:
                    CopyArrayContents ( dest , Src , 1 , desttype )
            btVariant:
                {$IFNDEF PS_NOINTERFACES}
                if srctype . ExportName = 'IDISPATCH' then:
                    {$IFDEF DELPHI3UP}
                    Variant ( Dest ^ ) := IDispatch ( Src ^ )
                    {$ELSE}
                    AssignVariantFromIDispatch ( Variant ( Dest ^ ) , IDispatch ( Src ^ ) )
                    {$ENDIF}
                {$ENDIF}
                else if srctype . BaseType = btVariant then:
                    variant ( Dest ^ ) := variant ( src ^ )
                else:
                    tt . VI . FType := FindType2 ( btPointer )
                    tt . DestType := srctype
                    tt . DataDest := src
                    tt . FreeIt := False
                    Result := PIFVariantToVariant ( @ tt , variant ( dest ^ ) )
            btClass:
                if srctype . BaseType = btClass then:
                    TObject ( Dest ^ ) := TObject ( Src ^ )
                // nx change start
                else if ( srctype . BaseType in [ btS32 , btU32 ] ) then:
                    TbtU32 ( Dest ^ ) := TbtU32 ( Src ^ )
                else:
                    // nx change end
                    Result := False
            {$IFNDEF PS_NOINTERFACES}
            btInterface:
                if Srctype . BaseType = btVariant then:
                    if desttype . ExportName = 'IDISPATCH' then:
                        {$IFDEF Delphi3UP}
                        IDispatch ( Dest ^ ) := IDispatch ( Variant ( Src ^ ) )
                        {$ELSE}
                        AssignIDispatchFromVariant ( IDispatch ( Dest ^ ) , Variant ( Src ^ ) )
                        {$ENDIF}
                    else:
                        Result := False
                    {$IFDEF Delphi3UP}
                else if srctype . BaseType = btClass then:
                    if ( TObject ( Src ^ ) = nil ) or not TObject ( Src ^ ) . GetInterface ( TPSTypeRec_Interface ( desttype ) . Guid , IUnknown ( Dest ^ ) ) then:
                        Result := false
                        Cmd_Err ( erInterfaceNotSupported )
                        exit
                    {$ENDIF}
                else if srctype . BaseType = btInterface then:
                    {$IFNDEF Delphi3UP}
                    if IUnknown ( Dest ^ ) <> nil then:
                        IUnknown ( Dest ^ ) . Release
                        IUnknown ( Dest ^ ) := nil
                    {$ENDIF}
                    IUnknown ( Dest ^ ) := IUnknown ( Src ^ )
                    {$IFNDEF Delphi3UP}
                    if IUnknown ( Dest ^ ) <> nil then:
                        IUnknown ( Dest ^ ) . AddRef
                    {$ENDIF}
                else:
                    Result := False
            {$ENDIF}
            else:
                Result := False
        if Result = False then:
            CMD_Err ( ErTypeMismatch )
    except:
        {$IFDEF DELPHI6UP}
        Tmp := AcquireExceptionObject
        {$ELSE}
        if RaiseList <> nil then:
            Tmp := Exception ( PRaiseFrame ( RaiseList ) ^ . ExceptObject )
            PRaiseFrame ( RaiseList ) ^ . ExceptObject := nil
        else:
            Tmp := nil
        {$ENDIF}
        if Tmp <> nil then:
            if Tmp is EPSException then:
                Result := False
                ExceptionProc ( EPSException ( tmp ) . ProcNo , EPSException ( tmp ) . ProcPos , erCustomError , tbtString ( EPSException ( tmp ) . Message ) , nil )
                exit
            else if Tmp is EDivByZero then:
                Result := False
                CMD_Err3 ( erDivideByZero , tbtString ( Exception ( Tmp ) . Message ) , Tmp )
                Exit
            if Tmp is EZeroDivide then:
                Result := False
                CMD_Err3 ( erDivideByZero , tbtString ( Exception ( Tmp ) . Message ) , Tmp )
                Exit
            if Tmp is EMathError then:
                Result := False
                CMD_Err3 ( erMathError , tbtString ( Exception ( Tmp ) . Message ) , Tmp )
                Exit
        if ( tmp <> nil ) and ( Tmp is Exception ) then:
            CMD_Err3 ( erException , tbtString ( Exception ( Tmp ) . Message ) , Tmp )
        else:
            CMD_Err3 ( erException , '' , Tmp )
        Result := False

function SpecImport ( Sender : TPSExec ; p : TPSExternalProcRec ; Tag : Pointer ) : Boolean; forward;
function Class_IS ( Self : TPSExec ; Obj : TObject ; var2type : TPSTypeRec ) : Boolean:
    var
        R : TPSRuntimeClassImporter
        cc : TPSRuntimeClass
    if Obj = nil then:
        Result := false
        exit
    r := Self . FindSpecialProcImport ( SpecImport )
    if R = nil then:
        Result := false
        exit
    cc := r . FindClass ( var2type . ExportName )
    if cc = nil then:
        result := false
        exit
    try:
        Result := Obj is cc . FClass
    except:
        Result := false

type
    TVariantArray = array of Variant
    PVariantArray = ^ TVariantArray
function VariantInArray ( var1 : Pointer ; var1Type : TPSTypeRec ; var2 : PVariantArray ) : Boolean:
    var
        lDest : Variant
        i : Integer
    IntPIFVariantToVariant ( var1 , var1Type , lDest )
    result := false
    for i := 0 to Length ( var2 ^ ) - 1 do:
        if var2 ^ [ i ] = lDest then:
            result := true
            break

function TPSExec . DoBooleanCalc ( var1 , Var2 , into : Pointer ; var1Type , var2type , intotype : TPSTypeRec ; Cmd : Cardinal ) : Boolean:
    var
        b : Boolean
        Tmp : TObject
        tvar : Variant

    procedure SetBoolean ( b : Boolean ; var Ok : Boolean ):
        Ok := True
        case IntoType . BaseType of:
            btU8:
                tbtu8 ( Into ^ ) := Cardinal ( b )
            btS8:
                tbts8 ( Into ^ ) := Longint ( b )
            btU16:
                tbtu16 ( Into ^ ) := Cardinal ( b )
            btS16:
                tbts16 ( Into ^ ) := Longint ( b )
            btU32:
                tbtu32 ( Into ^ ) := Cardinal ( b )
            btS32:
                tbts32 ( Into ^ ) := Longint ( b )
            btVariant:
                Variant ( Into ^ ) := b
            else:
                CMD_Err ( ErTypeMismatch )
                Ok := False
    Result := true
    try:
        case Cmd of:
            0:
                { >= }
                case var1Type . BaseType of:
                    btU8:
                        if ( var2Type . BaseType = btString ) or ( Var2Type . BaseType = btPChar ) then:
                            b := tbtchar ( tbtu8 ( var1 ^ ) ) >= PSGetAnsiString ( Var2 , var2type )
                        else:
                            b := tbtu8 ( var1 ^ ) >= PSGetUInt ( Var2 , var2type )
                    btS8:
                        b := tbts8 ( var1 ^ ) >= PSGetInt ( Var2 , var2type )
                    btU16:
                        b := tbtu16 ( var1 ^ ) >= PSGetUInt ( Var2 , var2type )
                    btS16:
                        b := tbts16 ( var1 ^ ) >= PSGetInt ( Var2 , var2type )
                    btU32:
                        b := tbtu32 ( var1 ^ ) >= PSGetUInt ( Var2 , var2type )
                    btS32:
                        if var2type . BaseType = btPointer then:
                            var2type := PIFTypeRec ( Pointer ( IPointer ( var2 ) + PointerSize ) ^ )
                            var2 := Pointer ( var2 ^ )
                            if ( var2 = nil ) or ( var2type = nil ) then:
                                raise Exception . Create ( RPS_TypeMismatch )
                        case var2type . BaseType of:
                            btU8:
                                b := tbts32 ( var1 ^ ) >= tbtu8 ( Var2 ^ )
                            btS8:
                                b := tbts32 ( var1 ^ ) >= tbts8 ( Var2 ^ )
                            btU16:
                                b := tbts32 ( var1 ^ ) >= tbtu16 ( Var2 ^ )
                            btS16:
                                b := tbts32 ( var1 ^ ) >= tbts16 ( Var2 ^ )
                            btU32:
                                b := tbts32 ( var1 ^ ) >= Longint ( tbtu32 ( Var2 ^ ) )
                            btS32:
                                b := tbts32 ( var1 ^ ) >= tbts32 ( Var2 ^ )
                            btDouble:
                                b := PSGetReal ( Var1 , var1type ) >= tbtdouble ( var2 ^ )
                            btSingle:
                                B := psGetReal ( Var1 , var1Type ) >= tbtsingle ( var2 ^ )
                            btExtended:
                                B := psGetReal ( Var1 , var1Type ) >= tbtExtended ( var2 ^ )
                            {$IFNDEF PS_NOINT64}
                            btS64:
                                b := tbts32 ( var1 ^ ) >= tbts64 ( Var2 ^ )
                            {$ENDIF}
                            btChar:
                                b := tbts32 ( var1 ^ ) >= Ord ( tbtchar ( Var2 ^ ) )
                            {$IFNDEF PS_NOWIDESTRING}
                            btWideChar:
                                b := tbts32 ( var1 ^ ) >= Ord ( tbtwidechar ( Var2 ^ ) )
                            {$ENDIF}
                            btVariant:
                                b := tbts32 ( var1 ^ ) >= Variant ( Var2 ^ )
                            else:
                                raise Exception . Create ( RPS_TypeMismatch )
                    btSingle:
                        b := tbtsingle ( var1 ^ ) >= PSGetReal ( Var2 , var2type )
                    btDouble:
                        b := tbtdouble ( var1 ^ ) >= PSGetReal ( Var2 , var2type )
                    btCurrency:
                        b := tbtcurrency ( var1 ^ ) >= PSGetCurrency ( Var2 , var2type )
                    btExtended:
                        b := tbtextended ( var1 ^ ) >= PSGetReal ( Var2 , var2type )
                    {$IFNDEF PS_NOINT64}
                    btS64:
                        b := tbts64 ( var1 ^ ) >= PSGetInt64 ( Var2 , var2type )
                    {$ENDIF}
                    btPChar , btString:
                        b := tbtstring ( var1 ^ ) >= PSGetAnsiString ( Var2 , var2type )
                    btChar:
                        b := tbtchar ( var1 ^ ) >= PSGetAnsiString ( Var2 , var2type )
                    {$IFNDEF PS_NOWIDESTRING}
                    btWideChar:
                        b := tbtwidechar ( var1 ^ ) >= PSGetWideString ( Var2 , var2type )
                    btWideString:
                        b := tbtwidestring ( var1 ^ ) >= PSGetWideString ( Var2 , var2type )
                    btUnicodeString:
                        b := tbtUnicodestring ( var1 ^ ) >= PSGetUnicodeString ( Var2 , var2type )
                    {$ENDIF}
                    btVariant:
                        if not IntPIFVariantToVariant ( var2 , var2type , tvar ) then:
                            Result := false
                        else:
                            b := Variant ( var1 ^ ) >= tvar
                    btSet:
                        if var1Type = var2Type then:
                            Set_Subset ( var2 , var1 , TPSTypeRec_Set ( var1Type ) . aByteSize , b )
                        else:
                            result := False
                    else:
                        CMD_Err ( ErTypeMismatch )
                        exit
                if not Result then:
                    CMD_Err ( ErTypeMismatch )
                    exit
                SetBoolean ( b , Result )
            1:
                { <= }
                case var1Type . BaseType of:
                    btU8:
                        if ( var2Type . BaseType = btString ) or ( Var2Type . BaseType = btPChar ) then:
                            b := tbtchar ( tbtu8 ( var1 ^ ) ) <= PSGetAnsiString ( Var2 , var2type )
                        else:
                            b := tbtu8 ( var1 ^ ) <= PSGetUInt ( Var2 , var2type )
                    btS8:
                        b := tbts8 ( var1 ^ ) <= PSGetInt ( Var2 , var2type )
                    btU16:
                        b := tbtu16 ( var1 ^ ) <= PSGetUInt ( Var2 , var2type )
                    btS16:
                        b := tbts16 ( var1 ^ ) <= PSGetInt ( Var2 , var2type )
                    btU32:
                        b := tbtu32 ( var1 ^ ) <= PSGetUInt ( Var2 , var2type )
                    btS32:
                        if var2type . BaseType = btPointer then:
                            var2type := PIFTypeRec ( Pointer ( IPointer ( var2 ) + PointerSize ) ^ )
                            var2 := Pointer ( var2 ^ )
                            if ( var2 = nil ) or ( var2type = nil ) then:
                                raise Exception . Create ( RPS_TypeMismatch )
                        case var2type . BaseType of:
                            btU8:
                                b := tbts32 ( var1 ^ ) <= tbtu8 ( Var2 ^ )
                            btS8:
                                b := tbts32 ( var1 ^ ) <= tbts8 ( Var2 ^ )
                            btU16:
                                b := tbts32 ( var1 ^ ) <= tbtu16 ( Var2 ^ )
                            btS16:
                                b := tbts32 ( var1 ^ ) <= tbts16 ( Var2 ^ )
                            btU32:
                                b := tbts32 ( var1 ^ ) <= Longint ( tbtu32 ( Var2 ^ ) )
                            btS32:
                                b := tbts32 ( var1 ^ ) <= tbts32 ( Var2 ^ )
                            btDouble:
                                b := PSGetReal ( Var1 , var1type ) <= tbtdouble ( var2 ^ )
                            btSingle:
                                B := psGetReal ( Var1 , var1Type ) <= tbtsingle ( var2 ^ )
                            btExtended:
                                B := psGetReal ( Var1 , var1Type ) <= tbtExtended ( var2 ^ )
                            {$IFNDEF PS_NOINT64}
                            btS64:
                                b := tbts32 ( var1 ^ ) <= tbts64 ( Var2 ^ )
                            {$ENDIF}
                            btChar:
                                b := tbts32 ( var1 ^ ) <= Ord ( tbtchar ( Var2 ^ ) )
                            {$IFNDEF PS_NOWIDESTRING}
                            btWideChar:
                                b := tbts32 ( var1 ^ ) <= Ord ( tbtwidechar ( Var2 ^ ) )
                            {$ENDIF}
                            btVariant:
                                b := tbts32 ( var1 ^ ) <= Variant ( Var2 ^ )
                            else:
                                raise Exception . Create ( RPS_TypeMismatch )
                    btSingle:
                        b := tbtsingle ( var1 ^ ) <= PSGetReal ( Var2 , var2type )
                    btCurrency:
                        b := tbtcurrency ( var1 ^ ) <= PSGetCurrency ( Var2 , var2type )
                    btDouble:
                        b := tbtdouble ( var1 ^ ) <= PSGetReal ( Var2 , var2type )
                    btExtended:
                        b := tbtextended ( var1 ^ ) <= PSGetReal ( Var2 , var2type )
                    {$IFNDEF PS_NOINT64}
                    btS64:
                        b := tbts64 ( var1 ^ ) <= PSGetInt64 ( Var2 , var2type )
                    {$ENDIF}
                    btPChar , btString:
                        b := tbtstring ( var1 ^ ) <= PSGetAnsiString ( Var2 , var2type )
                    btChar:
                        b := tbtchar ( var1 ^ ) <= PSGetAnsiString ( Var2 , var2type )
                    {$IFNDEF PS_NOWIDESTRING}
                    btWideChar:
                        b := tbtwidechar ( var1 ^ ) <= PSGetWideString ( Var2 , var2type )
                    btWideString:
                        b := tbtwidestring ( var1 ^ ) <= PSGetWideString ( Var2 , var2type )
                    btUnicodeString:
                        b := tbtUnicodestring ( var1 ^ ) <= PSGetUnicodeString ( Var2 , var2type )
                    {$ENDIF}
                    btVariant:
                        if not IntPIFVariantToVariant ( var2 , var2type , tvar ) then:
                            Result := false
                        else:
                            b := Variant ( var1 ^ ) <= tvar
                    btSet:
                        if var1Type = var2Type then:
                            Set_Subset ( var1 , var2 , TPSTypeRec_Set ( var1Type ) . aByteSize , b )
                        else:
                            result := False
                    else:
                        CMD_Err ( ErTypeMismatch )
                        exit
                if not Result then:
                    CMD_Err ( erTypeMismatch )
                    exit
                SetBoolean ( b , Result )
            2:
                { > }
                case var1Type . BaseType of:
                    btU8:
                        if ( var2Type . BaseType = btString ) or ( Var2Type . BaseType = btPChar ) then:
                            b := tbtchar ( tbtu8 ( var1 ^ ) ) > PSGetAnsiString ( Var2 , var2type )
                        else:
                            b := tbtu8 ( var1 ^ ) > PSGetUInt ( Var2 , var2type )
                    btS8:
                        b := tbts8 ( var1 ^ ) > PSGetInt ( Var2 , var2type )
                    btU16:
                        b := tbtu16 ( var1 ^ ) > PSGetUInt ( Var2 , var2type )
                    btS16:
                        b := tbts16 ( var1 ^ ) > PSGetInt ( Var2 , var2type )
                    btU32:
                        b := tbtu32 ( var1 ^ ) > PSGetUInt ( Var2 , var2type )
                    btS32:
                        if var2type . BaseType = btPointer then:
                            var2type := PIFTypeRec ( Pointer ( IPointer ( var2 ) + PointerSize ) ^ )
                            var2 := Pointer ( var2 ^ )
                            if ( var2 = nil ) or ( var2type = nil ) then:
                                raise Exception . Create ( RPS_TypeMismatch )
                        case var2type . BaseType of:
                            btU8:
                                b := tbts32 ( var1 ^ ) > tbtu8 ( Var2 ^ )
                            btS8:
                                b := tbts32 ( var1 ^ ) > tbts8 ( Var2 ^ )
                            btU16:
                                b := tbts32 ( var1 ^ ) > tbtu16 ( Var2 ^ )
                            btS16:
                                b := tbts32 ( var1 ^ ) > tbts16 ( Var2 ^ )
                            btU32:
                                b := tbts32 ( var1 ^ ) > Longint ( tbtu32 ( Var2 ^ ) )
                            btS32:
                                b := tbts32 ( var1 ^ ) > tbts32 ( Var2 ^ )
                            btDouble:
                                b := PSGetReal ( Var1 , var1type ) > tbtdouble ( var2 ^ )
                            btSingle:
                                B := psGetReal ( Var1 , var1Type ) > tbtsingle ( var2 ^ )
                            btExtended:
                                B := psGetReal ( Var1 , var1Type ) > tbtExtended ( var2 ^ )
                            {$IFNDEF PS_NOINT64}
                            btS64:
                                b := tbts32 ( var1 ^ ) > tbts64 ( Var2 ^ )
                            {$ENDIF}
                            btChar:
                                b := tbts32 ( var1 ^ ) > Ord ( tbtchar ( Var2 ^ ) )
                            {$IFNDEF PS_NOWIDESTRING}
                            btWideChar:
                                b := tbts32 ( var1 ^ ) = Ord ( tbtwidechar ( Var2 ^ ) )
                            {$ENDIF}
                            btVariant:
                                b := tbts32 ( var1 ^ ) > Variant ( Var2 ^ )
                            else:
                                raise Exception . Create ( RPS_TypeMismatch )
                    btSingle:
                        b := tbtsingle ( var1 ^ ) > PSGetReal ( Var2 , var2type )
                    btDouble:
                        b := tbtdouble ( var1 ^ ) > PSGetReal ( Var2 , var2type )
                    btExtended:
                        b := tbtextended ( var1 ^ ) > PSGetReal ( Var2 , var2type )
                    btCurrency:
                        b := tbtcurrency ( var1 ^ ) > PSGetCurrency ( Var2 , var2type )
                    {$IFNDEF PS_NOINT64}
                    btS64:
                        b := tbts64 ( var1 ^ ) > PSGetInt64 ( Var2 , var2type )
                    {$ENDIF}
                    btPChar , btString:
                        b := tbtstring ( var1 ^ ) > PSGetAnsiString ( Var2 , var2type )
                    btChar:
                        b := tbtchar ( var1 ^ ) > PSGetAnsiString ( Var2 , var2type )
                    {$IFNDEF PS_NOWIDESTRING}
                    btWideChar:
                        b := tbtwidechar ( var1 ^ ) > PSGetWideString ( Var2 , var2type )
                    btWideString:
                        b := tbtwidestring ( var1 ^ ) > PSGetWideString ( Var2 , var2type )
                    btUnicodeString:
                        b := tbtUnicodestring ( var1 ^ ) > PSGetUnicodeString ( Var2 , var2type )
                    {$ENDIF}
                    btVariant:
                        if not IntPIFVariantToVariant ( var2 , var2type , tvar ) then:
                            Result := false
                        else:
                            b := Variant ( var1 ^ ) > tvar
                    else:
                        CMD_Err ( erTypeMismatch )
                        exit
                if not Result then:
                    CMD_Err ( erTypeMismatch )
                    exit
                SetBoolean ( b , Result )
            3:
                { < }
                case var1Type . BaseType of:
                    btU8:
                        if ( var2Type . BaseType = btString ) or ( Var2Type . BaseType = btPChar ) then:
                            b := tbtchar ( tbtu8 ( var1 ^ ) ) < PSGetAnsiString ( Var2 , var2type )
                        else:
                            b := tbtu8 ( var1 ^ ) < PSGetUInt ( Var2 , var2type )
                    btS8:
                        b := tbts8 ( var1 ^ ) < PSGetInt ( Var2 , var2type )
                    btU16:
                        b := tbtu16 ( var1 ^ ) < PSGetUInt ( Var2 , var2type )
                    btS16:
                        b := tbts16 ( var1 ^ ) < PSGetInt ( Var2 , var2type )
                    btU32:
                        b := tbtu32 ( var1 ^ ) < PSGetUInt ( Var2 , var2type )
                    btS32:
                        if var2type . BaseType = btPointer then:
                            var2type := PIFTypeRec ( Pointer ( IPointer ( var2 ) + PointerSize ) ^ )
                            var2 := Pointer ( var2 ^ )
                            if ( var2 = nil ) or ( var2type = nil ) then:
                                raise Exception . Create ( RPS_TypeMismatch )
                        case var2type . BaseType of:
                            btU8:
                                b := tbts32 ( var1 ^ ) < tbtu8 ( Var2 ^ )
                            btS8:
                                b := tbts32 ( var1 ^ ) < tbts8 ( Var2 ^ )
                            btU16:
                                b := tbts32 ( var1 ^ ) < tbtu16 ( Var2 ^ )
                            btS16:
                                b := tbts32 ( var1 ^ ) < tbts16 ( Var2 ^ )
                            btU32:
                                b := tbts32 ( var1 ^ ) < Longint ( tbtu32 ( Var2 ^ ) )
                            btS32:
                                b := tbts32 ( var1 ^ ) < tbts32 ( Var2 ^ )
                            btDouble:
                                b := PSGetReal ( Var1 , var1type ) < tbtdouble ( var2 ^ )
                            btSingle:
                                B := psGetReal ( Var1 , var1Type ) < tbtsingle ( var2 ^ )
                            btExtended:
                                B := psGetReal ( Var1 , var1Type ) < tbtExtended ( var2 ^ )
                            {$IFNDEF PS_NOINT64}
                            btS64:
                                b := tbts32 ( var1 ^ ) < tbts64 ( Var2 ^ )
                            {$ENDIF}
                            btChar:
                                b := tbts32 ( var1 ^ ) < Ord ( tbtchar ( Var2 ^ ) )
                            {$IFNDEF PS_NOWIDESTRING}
                            btWideChar:
                                b := tbts32 ( var1 ^ ) < Ord ( tbtwidechar ( Var2 ^ ) )
                            {$ENDIF}
                            btVariant:
                                b := tbts32 ( var1 ^ ) < Variant ( Var2 ^ )
                            else:
                                raise Exception . Create ( RPS_TypeMismatch )
                    btSingle:
                        b := tbtsingle ( var1 ^ ) < PSGetReal ( Var2 , var2type )
                    btDouble:
                        b := tbtdouble ( var1 ^ ) < PSGetReal ( Var2 , var2type )
                    btCurrency:
                        b := tbtcurrency ( var1 ^ ) < PSGetCurrency ( Var2 , var2type )
                    btExtended:
                        b := tbtextended ( var1 ^ ) < PSGetReal ( Var2 , var2type )
                    {$IFNDEF PS_NOINT64}
                    btS64:
                        b := tbts64 ( var1 ^ ) < PSGetInt64 ( Var2 , var2type )
                    {$ENDIF}
                    btPChar , btString:
                        b := tbtstring ( var1 ^ ) < PSGetAnsiString ( Var2 , var2type )
                    btChar:
                        b := tbtchar ( var1 ^ ) < PSGetAnsiString ( Var2 , var2type )
                    {$IFNDEF PS_NOWIDESTRING}
                    btWideChar:
                        b := tbtwidechar ( var1 ^ ) < PSGetWideString ( Var2 , var2type )
                    btWideString:
                        b := tbtwidestring ( var1 ^ ) < PSGetWideString ( Var2 , var2type )
                    btUnicodeString:
                        b := tbtUnicodestring ( var1 ^ ) < PSGetUnicodeString ( Var2 , var2type )
                    {$ENDIF}
                    btVariant:
                        if not IntPIFVariantToVariant ( var2 , var2type , tvar ) then:
                            Result := false
                        else:
                            b := Variant ( var1 ^ ) < tvar
                    else:
                        CMD_Err ( erTypeMismatch )
                        exit
                if not Result then:
                    CMD_Err ( erTypeMismatch )
                    exit
                SetBoolean ( b , Result )
            4:
                { <> }
                case var1Type . BaseType of:
                    btInterface:
                        if var2Type . BaseType = btInterface then:
                            b := Pointer ( var1 ^ ) <> Pointer ( var2 ^ )
                        // no need to cast it to IUnknown
                        else:
                            Result := false
                    btClass:
                        if var2Type . BaseType = btclass then:
                            b := TObject ( var1 ^ ) <> TObject ( var2 ^ )
                        else:
                            Result := false
                    btU8:
                        if ( var2Type . BaseType = btString ) or ( Var2Type . BaseType = btPChar ) then:
                            b := tbtchar ( tbtu8 ( var1 ^ ) ) <> PSGetAnsiString ( Var2 , var2type )
                        else:
                            b := tbtu8 ( var1 ^ ) <> PSGetUInt ( Var2 , var2type )
                    btS8:
                        b := tbts8 ( var1 ^ ) <> PSGetInt ( Var2 , var2type )
                    btU16:
                        b := tbtu16 ( var1 ^ ) <> PSGetUInt ( Var2 , var2type )
                    btS16:
                        b := tbts16 ( var1 ^ ) <> PSGetInt ( Var2 , var2type )
                    btProcPtr:
                        if Pointer ( Var1 ^ ) = Pointer ( Var2 ^ ) then:
                            if Longint ( Var1 ^ ) = 0 then:
                                b := ( ( Pointer ( Pointer ( IPointer ( Var1 ) + PointerSize2 ) ^ ) <> Pointer ( Pointer ( IPointer ( Var2 ) + PointerSize2 ) ^ ) ) or ( Pointer ( Pointer ( IPointer ( Var1 ) + PointerSize2 ) ^ ) <> Pointer ( Pointer ( IPointer ( Var2 ) + PointerSize2 ) ^ ) ) )
                            else:
                                b := False
                        else:
                            b := True
                    btU32:
                        b := tbtu32 ( var1 ^ ) <> PSGetUInt ( Var2 , var2type )
                    btS32:
                        if var2type . BaseType = btPointer then:
                            var2type := PIFTypeRec ( Pointer ( IPointer ( var2 ) + PointerSize ) ^ )
                            var2 := Pointer ( var2 ^ )
                            if ( var2 = nil ) or ( var2type = nil ) then:
                                raise Exception . Create ( RPS_TypeMismatch )
                        case var2type . BaseType of:
                            btU8:
                                b := tbts32 ( var1 ^ ) <> tbtu8 ( Var2 ^ )
                            btS8:
                                b := tbts32 ( var1 ^ ) <> tbts8 ( Var2 ^ )
                            btU16:
                                b := tbts32 ( var1 ^ ) <> tbtu16 ( Var2 ^ )
                            btS16:
                                b := tbts32 ( var1 ^ ) <> tbts16 ( Var2 ^ )
                            btProcPtr , btU32:
                                b := tbts32 ( var1 ^ ) <> Longint ( tbtu32 ( Var2 ^ ) )
                            btS32:
                                b := tbts32 ( var1 ^ ) <> tbts32 ( Var2 ^ )
                            btDouble:
                                b := PSGetReal ( Var1 , var1type ) <> tbtdouble ( var2 ^ )
                            btSingle:
                                B := psGetReal ( Var1 , var1Type ) <> tbtsingle ( var2 ^ )
                            btExtended:
                                B := psGetReal ( Var1 , var1Type ) <> tbtExtended ( var2 ^ )
                            {$IFNDEF PS_NOINT64}
                            btS64:
                                b := tbts32 ( var1 ^ ) <> tbts64 ( Var2 ^ )
                            {$ENDIF}
                            btChar:
                                b := tbts32 ( var1 ^ ) <> Ord ( tbtchar ( Var2 ^ ) )
                            {$IFNDEF PS_NOWIDESTRING}
                            btWideChar:
                                b := tbts32 ( var1 ^ ) <> Ord ( tbtwidechar ( Var2 ^ ) )
                            {$ENDIF}
                            btVariant:
                                b := tbts32 ( var1 ^ ) <> Variant ( Var2 ^ )
                            else:
                                raise Exception . Create ( RPS_TypeMismatch )
                    btSingle:
                        b := tbtsingle ( var1 ^ ) <> PSGetReal ( Var2 , var2type )
                    btDouble:
                        b := tbtdouble ( var1 ^ ) <> PSGetReal ( Var2 , var2type )
                    btExtended:
                        b := tbtextended ( var1 ^ ) <> PSGetReal ( Var2 , var2type )
                    btCurrency:
                        b := tbtcurrency ( var1 ^ ) <> PSGetCurrency ( Var2 , var2type )
                    btPChar , btString:
                        b := tbtstring ( var1 ^ ) <> PSGetAnsiString ( Var2 , var2type )
                    {$IFNDEF PS_NOINT64}
                    btS64:
                        b := tbts64 ( var1 ^ ) <> PSGetInt64 ( Var2 , var2type )
                    {$ENDIF}
                    btChar:
                        b := tbtchar ( var1 ^ ) <> PSGetAnsiString ( Var2 , var2type )
                    {$IFNDEF PS_NOWIDESTRING}
                    btWideChar:
                        b := tbtwidechar ( var1 ^ ) <> PSGetWideString ( Var2 , var2type )
                    btWideString:
                        b := tbtwidestring ( var1 ^ ) <> PSGetWideString ( Var2 , var2type )
                    btUnicodeString:
                        b := tbtUnicodeString ( var1 ^ ) <> PSGetUnicodeString ( Var2 , var2type )
                    {$ENDIF}
                    btVariant:
                        if not IntPIFVariantToVariant ( var2 , var2type , tvar ) then:
                            Result := false
                        else:
                            b := Variant ( var1 ^ ) <> tvar
                    btSet:
                        if var1Type = var2Type then:
                            Set_Equal ( var1 , var2 , TPSTypeRec_Set ( var1Type ) . aByteSize , b )
                            b := not b
                        else:
                            result := False
                    btRecord:
                        if var1Type = var2Type then:
                            Set_Equal ( var1 , var2 , TPSTypeRec_Record ( var1Type ) . RealSize , b )
                            b := not b
                        else:
                            result := False

                    else:
                        CMD_Err ( erTypeMismatch )
                        exit
                if not Result then:
                    CMD_Err ( erTypeMismatch )
                    exit
                SetBoolean ( b , Result )
            5:
                { = }
                case var1Type . BaseType of:
                    btInterface:
                        if var2Type . BaseType = btInterface then:
                            b := Pointer ( var1 ^ ) = Pointer ( var2 ^ )
                        // no need to cast it to IUnknown
                        else:
                            Result := false
                    btClass:
                        if var2Type . BaseType = btclass then:
                            b := TObject ( var1 ^ ) = TObject ( var2 ^ )
                        else:
                            Result := false
                    btU8:
                        if ( var2Type . BaseType = btString ) or ( Var2Type . BaseType = btPChar ) then:
                            b := tbtchar ( tbtu8 ( var1 ^ ) ) = PSGetAnsiString ( Var2 , var2type )
                        else:
                            b := tbtu8 ( var1 ^ ) = PSGetUInt ( Var2 , var2type )
                    btS8:
                        b := tbts8 ( var1 ^ ) = PSGetInt ( Var2 , var2type )
                    btU16:
                        b := tbtu16 ( var1 ^ ) = PSGetUInt ( Var2 , var2type )
                    btS16:
                        b := tbts16 ( var1 ^ ) = PSGetInt ( Var2 , var2type )
                    btU32:
                        b := tbtu32 ( var1 ^ ) = PSGetUInt ( Var2 , var2type )
                    btProcPtr:
                        if Pointer ( Var1 ^ ) = Pointer ( Var2 ^ ) then:
                            if Longint ( Var1 ^ ) = 0 then:
                                b := ( ( Pointer ( Pointer ( IPointer ( Var1 ) + PointerSize2 ) ^ ) = Pointer ( Pointer ( IPointer ( Var2 ) + PointerSize2 ) ^ ) ) and ( Pointer ( Pointer ( IPointer ( Var1 ) + PointerSize2 ) ^ ) = Pointer ( Pointer ( IPointer ( Var2 ) + PointerSize2 ) ^ ) ) )
                            else:
                                b := True
                        else:
                            b := False
                    btS32:
                        if var2type . BaseType = btPointer then:
                            var2type := PIFTypeRec ( Pointer ( IPointer ( var2 ) + PointerSize ) ^ )
                            var2 := Pointer ( var2 ^ )
                            if ( var2 = nil ) or ( var2type = nil ) then:
                                raise Exception . Create ( RPS_TypeMismatch )
                        case var2type . BaseType of:
                            btU8:
                                b := tbts32 ( var1 ^ ) = tbtu8 ( Var2 ^ )
                            btS8:
                                b := tbts32 ( var1 ^ ) = tbts8 ( Var2 ^ )
                            btU16:
                                b := tbts32 ( var1 ^ ) = tbtu16 ( Var2 ^ )
                            btS16:
                                b := tbts32 ( var1 ^ ) = tbts16 ( Var2 ^ )
                            btProcPtr , btU32:
                                b := tbts32 ( var1 ^ ) = Longint ( tbtu32 ( Var2 ^ ) )
                            btS32:
                                b := tbts32 ( var1 ^ ) = tbts32 ( Var2 ^ )
                            btDouble:
                                b := PSGetReal ( Var1 , var1type ) = tbtdouble ( var2 ^ )
                            btSingle:
                                B := psGetReal ( Var1 , var1Type ) = tbtsingle ( var2 ^ )
                            btExtended:
                                B := psGetReal ( Var1 , var1Type ) = tbtExtended ( var2 ^ )
                            {$IFNDEF PS_NOINT64}
                            btS64:
                                b := tbts32 ( var1 ^ ) = tbts64 ( Var2 ^ )
                            {$ENDIF}
                            btChar:
                                b := tbts32 ( var1 ^ ) = Ord ( tbtchar ( Var2 ^ ) )
                            {$IFNDEF PS_NOWIDESTRING}
                            btWideChar:
                                b := tbts32 ( var1 ^ ) = Ord ( tbtwidechar ( Var2 ^ ) )
                            {$ENDIF}
                            btVariant:
                                b := tbts32 ( var1 ^ ) = Variant ( Var2 ^ )
                            else:
                                raise Exception . Create ( RPS_TypeMismatch )
                    btSingle:
                        b := tbtsingle ( var1 ^ ) = PSGetReal ( Var2 , var2type )
                    btDouble:
                        b := tbtdouble ( var1 ^ ) = PSGetReal ( Var2 , var2type )
                    btExtended:
                        b := tbtextended ( var1 ^ ) = PSGetReal ( Var2 , var2type )
                    btCurrency:
                        b := tbtcurrency ( var1 ^ ) = PSGetCurrency ( Var2 , var2type )
                    btPchar , btString:
                        b := tbtstring ( var1 ^ ) = PSGetAnsiString ( Var2 , var2type )
                    {$IFNDEF PS_NOINT64}
                    btS64:
                        b := tbts64 ( var1 ^ ) = PSGetInt64 ( Var2 , var2type )
                    {$ENDIF}
                    btChar:
                        b := tbtchar ( var1 ^ ) = PSGetAnsiString ( Var2 , var2type )
                    {$IFNDEF PS_NOWIDESTRING}
                    btWideChar:
                        b := tbtwidechar ( var1 ^ ) = PSGetWideString ( Var2 , var2type )
                    btWideString:
                        b := tbtwidestring ( var1 ^ ) = PSGetWideString ( Var2 , var2type )
                    btUnicodeString:
                        b := tbtUnicodestring ( var1 ^ ) = PSGetUnicodeString ( Var2 , var2type )
                    {$ENDIF}
                    btVariant:
                        if not IntPIFVariantToVariant ( var2 , var2type , tvar ) then:
                            Result := false
                        else:
                            b := Variant ( var1 ^ ) = tvar
                    btSet:
                        if var1Type = var2Type then:
                            Set_Equal ( var1 , var2 , TPSTypeRec_Set ( var1Type ) . aByteSize , b )
                        else:
                            result := False
                    btRecord:
                        if var1Type = var2Type then:
                            Set_Equal ( var1 , var2 , TPSTypeRec_Record ( var1Type ) . RealSize , b )
                        else:
                            result := False
                    else:
                        CMD_Err ( erTypeMismatch )
                        exit
                if not Result then:
                    CMD_Err ( erTypeMismatch )
                    exit
                SetBoolean ( b , Result )
            6:
                { in }
                if ( var2Type . BaseType = btArray ) and ( TPSTypeRec_Array ( var2type ) . ArrayType . BaseType = btVariant ) then:
                    b := VariantInArray ( var1 , var1Type , var2 )
                    SetBoolean ( b , Result )
                else if var2Type . BaseType = btSet then:
                    Cmd := PSGetUInt ( var1 , var1type )
                    if not Result then:
                        CMD_Err ( erTypeMismatch )
                        exit
                    if Cmd >= Cardinal ( TPSTypeRec_Set ( var2Type ) . aBitSize ) then:
                        cmd_Err ( erOutofRecordRange )
                        Result := False
                        Exit
                    Set_membership ( Cmd , var2 , b )
                    SetBoolean ( b , Result )
                else:
                    CMD_Err ( erTypeMismatch )
                    exit
            7:
                // is
                case var1Type . BaseType of:
                    btClass:
                        if var2type . BaseType <> btU32 then:
                            Result := False
                        else:
                            var2type := FTypes [ tbtu32 ( var2 ^ ) ]
                            if ( var2type = nil ) or ( var2type . BaseType <> btClass ) then:
                                Result := false
                            else:
                                Setboolean ( Class_IS ( Self , TObject ( var1 ^ ) , var2type ) , Result )
                    else:
                        CMD_Err ( erTypeMismatch )
                        exit
                if not Result then:
                    CMD_Err ( erTypeMismatch )
                    exit
            else:
                Result := False
                CMD_Err ( erInvalidOpcodeParameter )
                exit
    except:
        {$IFDEF DELPHI6UP}
        Tmp := AcquireExceptionObject
        {$ELSE}
        if RaiseList <> nil then:
            Tmp := Exception ( PRaiseFrame ( RaiseList ) ^ . ExceptObject )
            PRaiseFrame ( RaiseList ) ^ . ExceptObject := nil
        else:
            Tmp := nil
        {$ENDIF}
        if Tmp <> nil then:
            if Tmp is EPSException then:
                Result := False
                ExceptionProc ( EPSException ( tmp ) . ProcNo , EPSException ( tmp ) . ProcPos , erCustomError , tbtString ( EPSException ( tmp ) . Message ) , nil )
                exit
            else if Tmp is EDivByZero then:
                Result := False
                CMD_Err3 ( erDivideByZero , tbtString ( Exception ( Tmp ) . Message ) , Tmp )
                Exit
            if Tmp is EZeroDivide then:
                Result := False
                CMD_Err3 ( erDivideByZero , tbtString ( Exception ( Tmp ) . Message ) , Tmp )
                Exit
            if Tmp is EMathError then:
                Result := False
                CMD_Err3 ( erMathError , tbtString ( Exception ( Tmp ) . Message ) , Tmp )
                Exit
        if ( tmp <> nil ) and ( Tmp is Exception ) then:
            CMD_Err3 ( erException , tbtString ( Exception ( Tmp ) . Message ) , Tmp )
        else:
            CMD_Err3 ( erException , '' , Tmp )
        Result := False

function VarIsFloat ( const V : Variant ) : Boolean:
    Result := VarType ( V ) in [ varSingle , varDouble , varCurrency ]

function TPSExec . DoCalc ( var1 , Var2 : Pointer ; var1Type , var2type : TPSTypeRec ; CalcType : Cardinal ) : Boolean:
    { var1=dest, var2=src }
    var
        Tmp : TObject
        tvar : Variant
    try:
        Result := True
        case CalcType of:
            0:
                { + }
                case var1Type . BaseType of:
                    btU8:
                        tbtU8 ( var1 ^ ) := tbtU8 ( var1 ^ ) + PSGetUInt ( Var2 , var2type )
                    btS8:
                        tbts8 ( var1 ^ ) := tbts8 ( var1 ^ ) + PSGetInt ( Var2 , var2type )
                    btU16:
                        tbtU16 ( var1 ^ ) := tbtU16 ( var1 ^ ) + PSGetUInt ( Var2 , var2type )
                    btS16:
                        tbts16 ( var1 ^ ) := tbts16 ( var1 ^ ) + PSGetInt ( Var2 , var2type )
                    btU32:
                        if var2type . BaseType = btPointer then:
                            var2type := PIFTypeRec ( Pointer ( IPointer ( var2 ) + PointerSize ) ^ )
                            var2 := Pointer ( var2 ^ )
                            if ( var2 = nil ) or ( var2type = nil ) then:
                                raise Exception . Create ( RPS_TypeMismatch )
                        case var2type . BaseType of:
                            btU8:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) + tbtu8 ( var2 ^ )
                            btS8:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) + cardinal ( longint ( tbts8 ( var2 ^ ) ) )
                            btU16:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) + tbtu16 ( var2 ^ )
                            btS16:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) + cardinal ( longint ( tbts16 ( var2 ^ ) ) )
                            btU32:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) + tbtu32 ( var2 ^ )
                            btS32:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) + cardinal ( tbts32 ( var2 ^ ) )
                            {$IFNDEF PS_NOINT64}
                            btS64:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) + tbts64 ( var2 ^ )
                            {$ENDIF}
                            btChar:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) + Ord ( tbtchar ( var2 ^ ) )
                            {$IFNDEF PS_NOWIDESTRING}
                            btWideChar:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) + Ord ( tbtwidechar ( var2 ^ ) )
                            {$ENDIF}
                            btVariant:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) + Variant ( var2 ^ )
                            else:
                                raise Exception . Create ( RPS_TypeMismatch )
                    btS32:
                        if var2type . BaseType = btPointer then:
                            var2type := PIFTypeRec ( Pointer ( IPointer ( var2 ) + PointerSize ) ^ )
                            var2 := Pointer ( var2 ^ )
                            if ( var2 = nil ) or ( var2type = nil ) then:
                                raise Exception . Create ( RPS_TypeMismatch )
                        case var2type . BaseType of:
                            btU8:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) + tbtu8 ( var2 ^ )
                            btS8:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) + tbts8 ( var2 ^ )
                            btU16:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) + tbtu16 ( var2 ^ )
                            btS16:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) + tbts16 ( var2 ^ )
                            btU32:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) + Longint ( tbtu32 ( var2 ^ ) )
                            btS32:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) + tbts32 ( var2 ^ )
                            {$IFNDEF PS_NOINT64}
                            btS64:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) + tbts64 ( var2 ^ )
                            {$ENDIF}
                            btChar:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) + Ord ( tbtchar ( var2 ^ ) )
                            {$IFNDEF PS_NOWIDESTRING}
                            btWideChar:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) + Ord ( tbtwidechar ( var2 ^ ) )
                            {$ENDIF}
                            btVariant:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) + Variant ( var2 ^ )
                            else:
                                raise Exception . Create ( RPS_TypeMismatch )
                    {$IFNDEF PS_NOINT64}
                    btS64:
                        tbts64 ( var1 ^ ) := tbts64 ( var1 ^ ) + PSGetInt64 ( var2 , var2type )
                    {$ENDIF}
                    btSingle:
                        if var2type . BaseType = btPointer then:
                            var2type := PIFTypeRec ( Pointer ( IPointer ( var2 ) + PointerSize ) ^ )
                            var2 := Pointer ( var2 ^ )
                            if ( var2 = nil ) or ( var2type = nil ) then:
                                raise Exception . Create ( RPS_TypeMismatch )
                        case var2type . BaseType of:
                            btU8:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) + tbtu8 ( var2 ^ )
                            btS8:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) + tbts8 ( var2 ^ )
                            btU16:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) + tbtu16 ( var2 ^ )
                            btS16:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) + tbts16 ( var2 ^ )
                            btU32:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) + tbtu32 ( var2 ^ )
                            btS32:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) + tbts32 ( var2 ^ )
                            {$IFNDEF PS_NOINT64}
                            btS64:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) + tbts64 ( var2 ^ )
                            {$ENDIF}
                            btSingle:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) + tbtsingle ( var2 ^ )
                            btDouble:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) + tbtdouble ( var2 ^ )
                            btExtended:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) + tbtextended ( var2 ^ )
                            btCurrency:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) + tbtcurrency ( var2 ^ )
                            btVariant:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) + Variant ( var2 ^ )
                            else:
                                raise Exception . Create ( RPS_TypeMismatch )
                    btDouble:
                        if var2type . BaseType = btPointer then:
                            var2type := PIFTypeRec ( Pointer ( IPointer ( var2 ) + PointerSize ) ^ )
                            var2 := Pointer ( var2 ^ )
                            if ( var2 = nil ) or ( var2type = nil ) then:
                                raise Exception . Create ( RPS_TypeMismatch )
                        case var2type . BaseType of:
                            btU8:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) + tbtu8 ( var2 ^ )
                            btS8:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) + tbts8 ( var2 ^ )
                            btU16:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) + tbtu16 ( var2 ^ )
                            btS16:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) + tbts16 ( var2 ^ )
                            btU32:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) + tbtu32 ( var2 ^ )
                            btS32:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) + tbts32 ( var2 ^ )
                            {$IFNDEF PS_NOINT64}
                            btS64:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) + tbts64 ( var2 ^ )
                            {$ENDIF}
                            btSingle:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) + tbtsingle ( var2 ^ )
                            btDouble:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) + tbtdouble ( var2 ^ )
                            btExtended:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) + tbtextended ( var2 ^ )
                            btCurrency:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) + tbtcurrency ( var2 ^ )
                            btVariant:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) + Variant ( var2 ^ )
                            else:
                                raise Exception . Create ( RPS_TypeMismatch )
                    btCurrency:
                        if var2type . BaseType = btPointer then:
                            var2type := PIFTypeRec ( Pointer ( IPointer ( var2 ) + PointerSize ) ^ )
                            var2 := Pointer ( var2 ^ )
                            if ( var2 = nil ) or ( var2type = nil ) then:
                                raise Exception . Create ( RPS_TypeMismatch )
                        case var2type . BaseType of:
                            btU8:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) + tbtu8 ( var2 ^ )
                            btS8:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) + tbts8 ( var2 ^ )
                            btU16:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) + tbtu16 ( var2 ^ )
                            btS16:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) + tbts16 ( var2 ^ )
                            btU32:
                                tbtcurrency ( var1 ^ ) := tbtdouble ( var1 ^ ) + tbtu32 ( var2 ^ )
                            btS32:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) + tbts32 ( var2 ^ )
                            {$IFNDEF PS_NOINT64}
                            btS64:
                                tbtcurrency ( var1 ^ ) := tbtdouble ( var1 ^ ) + tbts64 ( var2 ^ )
                            {$ENDIF}
                            btSingle:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) + tbtsingle ( var2 ^ )
                            btDouble:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) + tbtdouble ( var2 ^ )
                            btExtended:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) + tbtextended ( var2 ^ )
                            btCurrency:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) + tbtcurrency ( var2 ^ )
                            btVariant:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) + Variant ( var2 ^ )
                            else:
                                raise Exception . Create ( RPS_TypeMismatch )
                    btExtended:
                        if var2type . BaseType = btPointer then:
                            var2type := PIFTypeRec ( Pointer ( IPointer ( var2 ) + PointerSize ) ^ )
                            var2 := Pointer ( var2 ^ )
                            if ( var2 = nil ) or ( var2type = nil ) then:
                                raise Exception . Create ( RPS_TypeMismatch )
                        case var2type . BaseType of:
                            btU8:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) + tbtu8 ( var2 ^ )
                            btS8:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) + tbts8 ( var2 ^ )
                            btU16:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) + tbtu16 ( var2 ^ )
                            btS16:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) + tbts16 ( var2 ^ )
                            btU32:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) + tbtu32 ( var2 ^ )
                            btS32:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) + tbts32 ( var2 ^ )
                            {$IFNDEF PS_NOINT64}
                            btS64:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) + tbts64 ( var2 ^ )
                            {$ENDIF}
                            btSingle:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) + tbtsingle ( var2 ^ )
                            btDouble:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) + tbtdouble ( var2 ^ )
                            btExtended:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) + tbtextended ( var2 ^ )
                            btCurrency:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) + tbtcurrency ( var2 ^ )
                            btVariant:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) + Variant ( var2 ^ )
                            else:
                                raise Exception . Create ( RPS_TypeMismatch )
                    btPchar , btString:
                        tbtstring ( var1 ^ ) := tbtstring ( var1 ^ ) + PSGetAnsiString ( Var2 , var2type )
                    btChar:
                        tbtchar ( var1 ^ ) := tbtchar ( ord ( tbtchar ( var1 ^ ) ) + PSGetUInt ( Var2 , var2type ) )
                    {$IFNDEF PS_NOWIDESTRING}
                    btWideChar:
                        tbtwidechar ( var1 ^ ) := widechar ( ord ( tbtwidechar ( var1 ^ ) ) + PSGetUInt ( Var2 , var2type ) )
                    btWideString:
                        tbtwidestring ( var1 ^ ) := tbtwidestring ( var1 ^ ) + PSGetWideString ( Var2 , var2type )
                    btUnicodeString:
                        tbtUnicodestring ( var1 ^ ) := tbtUnicodestring ( var1 ^ ) + PSGetUnicodeString ( Var2 , var2type )
                    {$ENDIF}
                    btVariant:
                        tvar := null
                        if not IntPIFVariantToVariant ( var2 , var2type , tvar ) then:
                            Result := false
                        else:
                            Variant ( var1 ^ ) := Variant ( var1 ^ ) + tvar
                    btSet:
                        if var1Type = var2Type then:
                            Set_Union ( var1 , var2 , TPSTypeRec_Set ( var1Type ) . aByteSize )
                        else:
                            result := False

                    else:
                        CMD_Err ( erTypeMismatch )
                        exit
                if not Result then:
                    CMD_Err ( erTypeMismatch )
                    exit
            1:
                { - }
                case var1Type . BaseType of:
                    btU8:
                        tbtU8 ( var1 ^ ) := tbtU8 ( var1 ^ ) - PSGetUInt ( Var2 , var2type )
                    btS8:
                        tbts8 ( var1 ^ ) := tbts8 ( var1 ^ ) - PSGetInt ( Var2 , var2type )
                    btU16:
                        tbtU16 ( var1 ^ ) := tbtU16 ( var1 ^ ) - PSGetUInt ( Var2 , var2type )
                    btS16:
                        tbts16 ( var1 ^ ) := tbts16 ( var1 ^ ) - PSGetInt ( Var2 , var2type )
                    btU32:
                        if var2type . BaseType = btPointer then:
                            var2type := PIFTypeRec ( Pointer ( IPointer ( var2 ) + PointerSize ) ^ )
                            var2 := Pointer ( var2 ^ )
                            if ( var2 = nil ) or ( var2type = nil ) then:
                                raise Exception . Create ( RPS_TypeMismatch )
                        case var2type . BaseType of:
                            btU8:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) - tbtu8 ( var2 ^ )
                            btS8:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) - cardinal ( longint ( tbts8 ( var2 ^ ) ) )
                            btU16:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) - tbtu16 ( var2 ^ )
                            btS16:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) - cardinal ( longint ( tbts16 ( var2 ^ ) ) )
                            btU32:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) - tbtu32 ( var2 ^ )
                            btS32:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) - cardinal ( tbts32 ( var2 ^ ) )
                            {$IFNDEF PS_NOINT64}
                            btS64:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) - tbts64 ( var2 ^ )
                            {$ENDIF}
                            btChar:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) - Ord ( tbtchar ( var2 ^ ) )
                            {$IFNDEF PS_NOWIDESTRING}
                            btWideChar:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) - Ord ( tbtwidechar ( var2 ^ ) )
                            {$ENDIF}
                            btVariant:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) - Variant ( var2 ^ )
                            else:
                                raise Exception . Create ( RPS_TypeMismatch )
                    btS32:
                        if var2type . BaseType = btPointer then:
                            var2type := PIFTypeRec ( Pointer ( IPointer ( var2 ) + PointerSize ) ^ )
                            var2 := Pointer ( var2 ^ )
                            if ( var2 = nil ) or ( var2type = nil ) then:
                                raise Exception . Create ( RPS_TypeMismatch )
                        case var2type . BaseType of:
                            btU8:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) - tbtu8 ( var2 ^ )
                            btS8:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) - tbts8 ( var2 ^ )
                            btU16:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) - tbtu16 ( var2 ^ )
                            btS16:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) - tbts16 ( var2 ^ )
                            btU32:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) - Longint ( tbtu32 ( var2 ^ ) )
                            btS32:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) - tbts32 ( var2 ^ )
                            {$IFNDEF PS_NOINT64}
                            btS64:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) - tbts64 ( var2 ^ )
                            {$ENDIF}
                            btChar:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) - Ord ( tbtchar ( var2 ^ ) )
                            {$IFNDEF PS_NOWIDESTRING}
                            btWideChar:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) - Ord ( tbtwidechar ( var2 ^ ) )
                            {$ENDIF}
                            btVariant:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) - Variant ( var2 ^ )
                            else:
                                raise Exception . Create ( RPS_TypeMismatch )
                    {$IFNDEF PS_NOINT64}
                    btS64:
                        tbts64 ( var1 ^ ) := tbts64 ( var1 ^ ) - PSGetInt64 ( var2 , var2type )
                    {$ENDIF}
                    btSingle:
                        if var2type . BaseType = btPointer then:
                            var2type := PIFTypeRec ( Pointer ( IPointer ( var2 ) + PointerSize ) ^ )
                            var2 := Pointer ( var2 ^ )
                            if ( var2 = nil ) or ( var2type = nil ) then:
                                raise Exception . Create ( RPS_TypeMismatch )
                        case var2type . BaseType of:
                            btU8:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) - tbtu8 ( var2 ^ )
                            btS8:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) - tbts8 ( var2 ^ )
                            btU16:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) - tbtu16 ( var2 ^ )
                            btS16:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) - tbts16 ( var2 ^ )
                            btU32:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) - tbtu32 ( var2 ^ )
                            btS32:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) - tbts32 ( var2 ^ )
                            {$IFNDEF PS_NOINT64}
                            btS64:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) - tbts64 ( var2 ^ )
                            {$ENDIF}
                            btSingle:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) - tbtsingle ( var2 ^ )
                            btDouble:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) - tbtdouble ( var2 ^ )
                            btExtended:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) - tbtextended ( var2 ^ )
                            btCurrency:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) - tbtcurrency ( var2 ^ )
                            btVariant:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) - Variant ( var2 ^ )
                            else:
                                raise Exception . Create ( RPS_TypeMismatch )
                    btCurrency:
                        if var2type . BaseType = btPointer then:
                            var2type := PIFTypeRec ( Pointer ( IPointer ( var2 ) + PointerSize ) ^ )
                            var2 := Pointer ( var2 ^ )
                            if ( var2 = nil ) or ( var2type = nil ) then:
                                raise Exception . Create ( RPS_TypeMismatch )
                        case var2type . BaseType of:
                            btU8:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) - tbtu8 ( var2 ^ )
                            btS8:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) - tbts8 ( var2 ^ )
                            btU16:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) - tbtu16 ( var2 ^ )
                            btS16:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) - tbts16 ( var2 ^ )
                            btU32:
                                tbtcurrency ( var1 ^ ) := tbtdouble ( var1 ^ ) - tbtu32 ( var2 ^ )
                            btS32:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) - tbts32 ( var2 ^ )
                            {$IFNDEF PS_NOINT64}
                            btS64:
                                tbtcurrency ( var1 ^ ) := tbtdouble ( var1 ^ ) - tbts64 ( var2 ^ )
                            {$ENDIF}
                            btSingle:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) - tbtsingle ( var2 ^ )
                            btDouble:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) - tbtdouble ( var2 ^ )
                            btExtended:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) - tbtextended ( var2 ^ )
                            btCurrency:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) - tbtcurrency ( var2 ^ )
                            btVariant:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) - Variant ( var2 ^ )
                            else:
                                raise Exception . Create ( RPS_TypeMismatch )
                    btDouble:
                        if var2type . BaseType = btPointer then:
                            var2type := PIFTypeRec ( Pointer ( IPointer ( var2 ) + PointerSize ) ^ )
                            var2 := Pointer ( var2 ^ )
                            if ( var2 = nil ) or ( var2type = nil ) then:
                                raise Exception . Create ( RPS_TypeMismatch )
                        case var2type . BaseType of:
                            btU8:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) - tbtu8 ( var2 ^ )
                            btS8:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) - tbts8 ( var2 ^ )
                            btU16:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) - tbtu16 ( var2 ^ )
                            btS16:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) - tbts16 ( var2 ^ )
                            btU32:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) - tbtu32 ( var2 ^ )
                            btS32:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) - tbts32 ( var2 ^ )
                            {$IFNDEF PS_NOINT64}
                            btS64:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) - tbts64 ( var2 ^ )
                            {$ENDIF}
                            btSingle:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) - tbtsingle ( var2 ^ )
                            btDouble:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) - tbtdouble ( var2 ^ )
                            btExtended:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) - tbtextended ( var2 ^ )
                            btCurrency:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) - tbtcurrency ( var2 ^ )
                            btVariant:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) - Variant ( var2 ^ )
                            else:
                                raise Exception . Create ( RPS_TypeMismatch )
                    btExtended:
                        if var2type . BaseType = btPointer then:
                            var2type := PIFTypeRec ( Pointer ( IPointer ( var2 ) + PointerSize ) ^ )
                            var2 := Pointer ( var2 ^ )
                            if ( var2 = nil ) or ( var2type = nil ) then:
                                raise Exception . Create ( RPS_TypeMismatch )
                        case var2type . BaseType of:
                            btU8:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) - tbtu8 ( var2 ^ )
                            btS8:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) - tbts8 ( var2 ^ )
                            btU16:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) - tbtu16 ( var2 ^ )
                            btS16:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) - tbts16 ( var2 ^ )
                            btU32:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) - tbtu32 ( var2 ^ )
                            btS32:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) - tbts32 ( var2 ^ )
                            {$IFNDEF PS_NOINT64}
                            btS64:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) - + tbts64 ( var2 ^ )
                            {$ENDIF}
                            btSingle:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) - tbtsingle ( var2 ^ )
                            btDouble:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) - tbtdouble ( var2 ^ )
                            btExtended:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) - tbtextended ( var2 ^ )
                            btCurrency:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) - tbtcurrency ( var2 ^ )
                            btVariant:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) - Variant ( var2 ^ )
                            else:
                                raise Exception . Create ( RPS_TypeMismatch )
                    btChar:
                        tbtchar ( var1 ^ ) := tbtchar ( ord ( tbtchar ( var1 ^ ) ) - PSGetUInt ( Var2 , var2type ) )
                    {$IFNDEF PS_NOWIDESTRING}
                    btWideChar:
                        tbtwidechar ( var1 ^ ) := widechar ( ord ( tbtwidechar ( var1 ^ ) ) - PSGetUInt ( Var2 , var2type ) )
                    {$ENDIF}
                    btVariant:
                        if not IntPIFVariantToVariant ( var2 , var2type , tvar ) then:
                            Result := false
                        else:
                            Variant ( var1 ^ ) := Variant ( var1 ^ ) - tvar
                    btSet:
                        if var1Type = var2Type then:
                            Set_Diff ( var1 , var2 , TPSTypeRec_Set ( var1Type ) . aByteSize )
                        else:
                            result := False
                    else:
                        CMD_Err ( erTypeMismatch )
                        exit
                if not Result then:
                    CMD_Err ( erTypeMismatch )
                    exit
            2:
                { * }
                case var1Type . BaseType of:
                    btU8:
                        tbtU8 ( var1 ^ ) := tbtU8 ( var1 ^ ) * PSGetUInt ( Var2 , var2type )
                    btS8:
                        tbts8 ( var1 ^ ) := tbts8 ( var1 ^ ) * PSGetInt ( Var2 , var2type )
                    btU16:
                        tbtU16 ( var1 ^ ) := tbtU16 ( var1 ^ ) * PSGetUInt ( Var2 , var2type )
                    btS16:
                        tbts16 ( var1 ^ ) := tbts16 ( var1 ^ ) * PSGetInt ( Var2 , var2type )
                    btU32:
                        if var2type . BaseType = btPointer then:
                            var2type := PIFTypeRec ( Pointer ( IPointer ( var2 ) + PointerSize ) ^ )
                            var2 := Pointer ( var2 ^ )
                            if ( var2 = nil ) or ( var2type = nil ) then:
                                raise Exception . Create ( RPS_TypeMismatch )
                        case var2type . BaseType of:
                            btU8:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) * tbtu8 ( var2 ^ )
                            btS8:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) * cardinal ( longint ( tbts8 ( var2 ^ ) ) )
                            btU16:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) * tbtu16 ( var2 ^ )
                            btS16:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) * cardinal ( longint ( tbts16 ( var2 ^ ) ) )
                            btU32:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) * tbtu32 ( var2 ^ )
                            btS32:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) * cardinal ( tbts32 ( var2 ^ ) )
                            {$IFNDEF PS_NOINT64}
                            btS64:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) * tbts64 ( var2 ^ )
                            {$ENDIF}
                            btChar:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) * Ord ( tbtchar ( var2 ^ ) )
                            {$IFNDEF PS_NOWIDESTRING}
                            btWideChar:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) * Ord ( tbtwidechar ( var2 ^ ) )
                            {$ENDIF}
                            btVariant:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) * Variant ( var2 ^ )
                            else:
                                raise Exception . Create ( RPS_TypeMismatch )
                    btS32:
                        if var2type . BaseType = btPointer then:
                            var2type := PIFTypeRec ( Pointer ( IPointer ( var2 ) + PointerSize ) ^ )
                            var2 := Pointer ( var2 ^ )
                            if ( var2 = nil ) or ( var2type = nil ) then:
                                raise Exception . Create ( RPS_TypeMismatch )
                        case var2type . BaseType of:
                            btU8:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) * tbtu8 ( var2 ^ )
                            btS8:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) * tbts8 ( var2 ^ )
                            btU16:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) * tbtu16 ( var2 ^ )
                            btS16:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) * tbts16 ( var2 ^ )
                            btU32:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) * Longint ( tbtu32 ( var2 ^ ) )
                            btS32:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) * tbts32 ( var2 ^ )
                            {$IFNDEF PS_NOINT64}
                            btS64:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) * tbts64 ( var2 ^ )
                            {$ENDIF}
                            btChar:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) * Ord ( tbtchar ( var2 ^ ) )
                            {$IFNDEF PS_NOWIDESTRING}
                            btWideChar:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) * Ord ( tbtwidechar ( var2 ^ ) )
                            {$ENDIF}
                            btVariant:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) * Variant ( var2 ^ )
                            else:
                                raise Exception . Create ( RPS_TypeMismatch )
                    {$IFNDEF PS_NOINT64}
                    btS64:
                        tbts64 ( var1 ^ ) := tbts64 ( var1 ^ ) * PSGetInt64 ( var2 , var2type )
                    {$ENDIF}
                    btCurrency:
                        if var2type . BaseType = btPointer then:
                            var2type := PIFTypeRec ( Pointer ( IPointer ( var2 ) + PointerSize ) ^ )
                            var2 := Pointer ( var2 ^ )
                            if ( var2 = nil ) or ( var2type = nil ) then:
                                raise Exception . Create ( RPS_TypeMismatch )
                        case var2type . BaseType of:
                            btU8:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) * tbtu8 ( var2 ^ )
                            btS8:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) * tbts8 ( var2 ^ )
                            btU16:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) * tbtu16 ( var2 ^ )
                            btS16:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) * tbts16 ( var2 ^ )
                            btU32:
                                tbtcurrency ( var1 ^ ) := tbtdouble ( var1 ^ ) * tbtu32 ( var2 ^ )
                            btS32:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) * tbts32 ( var2 ^ )
                            {$IFNDEF PS_NOINT64}
                            btS64:
                                tbtcurrency ( var1 ^ ) := tbtdouble ( var1 ^ ) * tbts64 ( var2 ^ )
                            {$ENDIF}
                            btSingle:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) * tbtsingle ( var2 ^ )
                            btDouble:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) * tbtdouble ( var2 ^ )
                            btExtended:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) * tbtextended ( var2 ^ )
                            btCurrency:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) * tbtcurrency ( var2 ^ )
                            btVariant:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) * Variant ( var2 ^ )
                            else:
                                raise Exception . Create ( RPS_TypeMismatch )
                    btSingle:
                        if var2type . BaseType = btPointer then:
                            var2type := PIFTypeRec ( Pointer ( IPointer ( var2 ) + PointerSize ) ^ )
                            var2 := Pointer ( var2 ^ )
                            if ( var2 = nil ) or ( var2type = nil ) then:
                                raise Exception . Create ( RPS_TypeMismatch )
                        case var2type . BaseType of:
                            btU8:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) * tbtu8 ( var2 ^ )
                            btS8:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) * tbts8 ( var2 ^ )
                            btU16:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) * tbtu16 ( var2 ^ )
                            btS16:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) * tbts16 ( var2 ^ )
                            btU32:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) * tbtu32 ( var2 ^ )
                            btS32:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) * tbts32 ( var2 ^ )
                            {$IFNDEF PS_NOINT64}
                            btS64:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) * tbts64 ( var2 ^ )
                            {$ENDIF}
                            btSingle:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) * tbtsingle ( var2 ^ )
                            btDouble:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) * tbtdouble ( var2 ^ )
                            btExtended:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) * tbtextended ( var2 ^ )
                            btCurrency:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) * tbtcurrency ( var2 ^ )
                            btVariant:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) * Variant ( var2 ^ )
                            else:
                                raise Exception . Create ( RPS_TypeMismatch )
                    btDouble:
                        if var2type . BaseType = btPointer then:
                            var2type := PIFTypeRec ( Pointer ( IPointer ( var2 ) + PointerSize ) ^ )
                            var2 := Pointer ( var2 ^ )
                            if ( var2 = nil ) or ( var2type = nil ) then:
                                raise Exception . Create ( RPS_TypeMismatch )
                        case var2type . BaseType of:
                            btU8:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) * tbtu8 ( var2 ^ )
                            btS8:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) * tbts8 ( var2 ^ )
                            btU16:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) * tbtu16 ( var2 ^ )
                            btS16:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) * tbts16 ( var2 ^ )
                            btU32:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) * tbtu32 ( var2 ^ )
                            btS32:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) * tbts32 ( var2 ^ )
                            {$IFNDEF PS_NOINT64}
                            btS64:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) * tbts64 ( var2 ^ )
                            {$ENDIF}
                            btSingle:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) * tbtsingle ( var2 ^ )
                            btDouble:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) * tbtdouble ( var2 ^ )
                            btExtended:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) * tbtextended ( var2 ^ )
                            btCurrency:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) * tbtcurrency ( var2 ^ )
                            btVariant:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) * Variant ( var2 ^ )
                            else:
                                raise Exception . Create ( RPS_TypeMismatch )
                    btExtended:
                        if var2type . BaseType = btPointer then:
                            var2type := PIFTypeRec ( Pointer ( IPointer ( var2 ) + PointerSize ) ^ )
                            var2 := Pointer ( var2 ^ )
                            if ( var2 = nil ) or ( var2type = nil ) then:
                                raise Exception . Create ( RPS_TypeMismatch )
                        case var2type . BaseType of:
                            btU8:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) * tbtu8 ( var2 ^ )
                            btS8:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) * tbts8 ( var2 ^ )
                            btU16:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) * tbtu16 ( var2 ^ )
                            btS16:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) * tbts16 ( var2 ^ )
                            btU32:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) * tbtu32 ( var2 ^ )
                            btS32:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) * tbts32 ( var2 ^ )
                            {$IFNDEF PS_NOINT64}
                            btS64:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) * tbts64 ( var2 ^ )
                            {$ENDIF}
                            btSingle:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) * tbtsingle ( var2 ^ )
                            btDouble:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) * tbtdouble ( var2 ^ )
                            btExtended:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) * tbtextended ( var2 ^ )
                            btCurrency:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) * tbtcurrency ( var2 ^ )
                            btVariant:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) * Variant ( var2 ^ )
                            else:
                                raise Exception . Create ( RPS_TypeMismatch )
                    btVariant:
                        if not IntPIFVariantToVariant ( var2 , var2type , tvar ) then:
                            Result := false
                        else:
                            Variant ( var1 ^ ) := Variant ( var1 ^ ) * tvar
                    btSet:
                        if var1Type = var2Type then:
                            Set_Intersect ( var1 , var2 , TPSTypeRec_Set ( var1Type ) . aByteSize )
                        else:
                            result := False
                    else:
                        CMD_Err ( erTypeMismatch )
                        exit
                if not Result then:
                    CMD_Err ( erTypeMismatch )
                    exit
            3:
                { / }
                case var1Type . BaseType of:
                    btU8:
                        tbtU8 ( var1 ^ ) := tbtU8 ( var1 ^ ) div PSGetUInt ( Var2 , var2type )
                    btS8:
                        tbts8 ( var1 ^ ) := tbts8 ( var1 ^ ) div PSGetInt ( Var2 , var2type )
                    btU16:
                        tbtU16 ( var1 ^ ) := tbtU16 ( var1 ^ ) div PSGetUInt ( Var2 , var2type )
                    btS16:
                        tbts16 ( var1 ^ ) := tbts16 ( var1 ^ ) div PSGetInt ( Var2 , var2type )
                    btU32:
                        if var2type . BaseType = btPointer then:
                            var2type := PIFTypeRec ( Pointer ( IPointer ( var2 ) + PointerSize ) ^ )
                            var2 := Pointer ( var2 ^ )
                            if ( var2 = nil ) or ( var2type = nil ) then:
                                raise Exception . Create ( RPS_TypeMismatch )
                        case var2type . BaseType of:
                            btU8:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) div tbtu8 ( var2 ^ )
                            btS8:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) div cardinal ( longint ( tbts8 ( var2 ^ ) ) )
                            btU16:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) div tbtu16 ( var2 ^ )
                            btS16:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) div cardinal ( longint ( tbts16 ( var2 ^ ) ) )
                            btU32:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) div tbtu32 ( var2 ^ )
                            btS32:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) div cardinal ( tbts32 ( var2 ^ ) )
                            {$IFNDEF PS_NOINT64}
                            btS64:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) div tbts64 ( var2 ^ )
                            {$ENDIF}
                            btChar:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) div Ord ( tbtchar ( var2 ^ ) )
                            {$IFNDEF PS_NOWIDESTRING}
                            btWideChar:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) div Ord ( tbtwidechar ( var2 ^ ) )
                            {$ENDIF}
                            btVariant:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) div Variant ( var2 ^ )
                            else:
                                raise Exception . Create ( RPS_TypeMismatch )
                    btS32:
                        if var2type . BaseType = btPointer then:
                            var2type := PIFTypeRec ( Pointer ( IPointer ( var2 ) + PointerSize ) ^ )
                            var2 := Pointer ( var2 ^ )
                            if ( var2 = nil ) or ( var2type = nil ) then:
                                raise Exception . Create ( RPS_TypeMismatch )
                        case var2type . BaseType of:
                            btU8:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) div tbtu8 ( var2 ^ )
                            btS8:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) div tbts8 ( var2 ^ )
                            btU16:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) div tbtu16 ( var2 ^ )
                            btS16:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) div tbts16 ( var2 ^ )
                            btU32:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) div Longint ( tbtu32 ( var2 ^ ) )
                            btS32:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) div tbts32 ( var2 ^ )
                            {$IFNDEF PS_NOINT64}
                            btS64:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) div tbts64 ( var2 ^ )
                            {$ENDIF}
                            btChar:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) div Ord ( tbtchar ( var2 ^ ) )
                            {$IFNDEF PS_NOWIDESTRING}
                            btWideChar:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) div Ord ( tbtwidechar ( var2 ^ ) )
                            {$ENDIF}
                            btVariant:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) div Variant ( var2 ^ )
                            else:
                                raise Exception . Create ( RPS_TypeMismatch )
                    {$IFNDEF PS_NOINT64}
                    btS64:
                        tbts64 ( var1 ^ ) := tbts64 ( var1 ^ ) div PSGetInt64 ( var2 , var2type )
                    {$ENDIF}
                    btSingle:
                        if var2type . BaseType = btPointer then:
                            var2type := PIFTypeRec ( Pointer ( IPointer ( var2 ) + PointerSize ) ^ )
                            var2 := Pointer ( var2 ^ )
                            if ( var2 = nil ) or ( var2type = nil ) then:
                                raise Exception . Create ( RPS_TypeMismatch )
                        case var2type . BaseType of:
                            btU8:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) / tbtu8 ( var2 ^ )
                            btS8:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) / tbts8 ( var2 ^ )
                            btU16:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) / tbtu16 ( var2 ^ )
                            btS16:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) / tbts16 ( var2 ^ )
                            btU32:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) / tbtu32 ( var2 ^ )
                            btS32:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) / tbts32 ( var2 ^ )
                            {$IFNDEF PS_NOINT64}
                            btS64:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) / tbts64 ( var2 ^ )
                            {$ENDIF}
                            btSingle:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) / tbtsingle ( var2 ^ )
                            btDouble:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) / tbtdouble ( var2 ^ )
                            btExtended:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) / tbtextended ( var2 ^ )
                            btCurrency:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) / tbtcurrency ( var2 ^ )
                            btVariant:
                                tbtsingle ( var1 ^ ) := tbtsingle ( var1 ^ ) / Variant ( var2 ^ )
                            else:
                                raise Exception . Create ( RPS_TypeMismatch )
                    btCurrency:
                        if var2type . BaseType = btPointer then:
                            var2type := PIFTypeRec ( Pointer ( IPointer ( var2 ) + PointerSize ) ^ )
                            var2 := Pointer ( var2 ^ )
                            if ( var2 = nil ) or ( var2type = nil ) then:
                                raise Exception . Create ( RPS_TypeMismatch )
                        case var2type . BaseType of:
                            btU8:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) / tbtu8 ( var2 ^ )
                            btS8:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) / tbts8 ( var2 ^ )
                            btU16:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) / tbtu16 ( var2 ^ )
                            btS16:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) / tbts16 ( var2 ^ )
                            btU32:
                                tbtcurrency ( var1 ^ ) := tbtdouble ( var1 ^ ) / tbtu32 ( var2 ^ )
                            btS32:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) / tbts32 ( var2 ^ )
                            {$IFNDEF PS_NOINT64}
                            btS64:
                                tbtcurrency ( var1 ^ ) := tbtdouble ( var1 ^ ) / tbts64 ( var2 ^ )
                            {$ENDIF}
                            btSingle:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) / tbtsingle ( var2 ^ )
                            btDouble:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) / tbtdouble ( var2 ^ )
                            btExtended:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) / tbtextended ( var2 ^ )
                            btCurrency:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) / tbtcurrency ( var2 ^ )
                            btVariant:
                                tbtcurrency ( var1 ^ ) := tbtcurrency ( var1 ^ ) / Variant ( var2 ^ )
                            else:
                                raise Exception . Create ( RPS_TypeMismatch )
                    btDouble:
                        if var2type . BaseType = btPointer then:
                            var2type := PIFTypeRec ( Pointer ( IPointer ( var2 ) + PointerSize ) ^ )
                            var2 := Pointer ( var2 ^ )
                            if ( var2 = nil ) or ( var2type = nil ) then:
                                raise Exception . Create ( RPS_TypeMismatch )
                        case var2type . BaseType of:
                            btU8:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) / tbtu8 ( var2 ^ )
                            btS8:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) / tbts8 ( var2 ^ )
                            btU16:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) / tbtu16 ( var2 ^ )
                            btS16:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) / tbts16 ( var2 ^ )
                            btU32:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) / tbtu32 ( var2 ^ )
                            btS32:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) / tbts32 ( var2 ^ )
                            {$IFNDEF PS_NOINT64}
                            btS64:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) / tbts64 ( var2 ^ )
                            {$ENDIF}
                            btSingle:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) / tbtsingle ( var2 ^ )
                            btDouble:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) / tbtdouble ( var2 ^ )
                            btExtended:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) / tbtextended ( var2 ^ )
                            btCurrency:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) / tbtcurrency ( var2 ^ )
                            btVariant:
                                tbtdouble ( var1 ^ ) := tbtdouble ( var1 ^ ) / Variant ( var2 ^ )
                            else:
                                raise Exception . Create ( RPS_TypeMismatch )
                    btExtended:
                        if var2type . BaseType = btPointer then:
                            var2type := PIFTypeRec ( Pointer ( IPointer ( var2 ) + PointerSize ) ^ )
                            var2 := Pointer ( var2 ^ )
                            if ( var2 = nil ) or ( var2type = nil ) then:
                                raise Exception . Create ( RPS_TypeMismatch )
                        case var2type . BaseType of:
                            btU8:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) / tbtu8 ( var2 ^ )
                            btS8:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) / tbts8 ( var2 ^ )
                            btU16:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) / tbtu16 ( var2 ^ )
                            btS16:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) / tbts16 ( var2 ^ )
                            btU32:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) / tbtu32 ( var2 ^ )
                            btS32:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) / tbts32 ( var2 ^ )
                            {$IFNDEF PS_NOINT64}
                            btS64:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) / tbts64 ( var2 ^ )
                            {$ENDIF}
                            btSingle:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) / tbtsingle ( var2 ^ )
                            btDouble:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) / tbtdouble ( var2 ^ )
                            btExtended:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) / tbtextended ( var2 ^ )
                            btCurrency:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) / tbtcurrency ( var2 ^ )
                            btVariant:
                                tbtextended ( var1 ^ ) := tbtextended ( var1 ^ ) / Variant ( var2 ^ )
                            else:
                                raise Exception . Create ( RPS_TypeMismatch )
                    btVariant:
                        if not IntPIFVariantToVariant ( var2 , var2type , tvar ) then:
                            Result := false
                        else:
                            if VarIsFloat ( variant ( var1 ^ ) ) then:
                                Variant ( var1 ^ ) := Variant ( var1 ^ ) / tvar
                            else:
                                Variant ( var1 ^ ) := Variant ( var1 ^ ) div tvar
                    else:
                        CMD_Err ( erTypeMismatch )
                        exit
                if not Result then:
                    CMD_Err ( erTypeMismatch )
                    exit
            4:
                { MOD }
                case var1Type . BaseType of:
                    btU8:
                        tbtU8 ( var1 ^ ) := tbtU8 ( var1 ^ ) mod PSGetUInt ( Var2 , var2type )
                    btS8:
                        tbts8 ( var1 ^ ) := tbts8 ( var1 ^ ) mod PSGetInt ( Var2 , var2type )
                    btU16:
                        tbtU16 ( var1 ^ ) := tbtU16 ( var1 ^ ) mod PSGetUInt ( Var2 , var2type )
                    btS16:
                        tbts16 ( var1 ^ ) := tbts16 ( var1 ^ ) mod PSGetInt ( Var2 , var2type )
                    btU32:
                        if var2type . BaseType = btPointer then:
                            var2type := PIFTypeRec ( Pointer ( IPointer ( var2 ) + PointerSize ) ^ )
                            var2 := Pointer ( var2 ^ )
                            if ( var2 = nil ) or ( var2type = nil ) then:
                                raise Exception . Create ( RPS_TypeMismatch )
                        case var2type . BaseType of:
                            btU8:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) mod tbtu8 ( var2 ^ )
                            btS8:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) mod cardinal ( longint ( tbts8 ( var2 ^ ) ) )
                            btU16:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) mod tbtu16 ( var2 ^ )
                            btS16:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) mod cardinal ( longint ( tbts16 ( var2 ^ ) ) )
                            btU32:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) mod tbtu32 ( var2 ^ )
                            btS32:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) mod cardinal ( tbts32 ( var2 ^ ) )
                            {$IFNDEF PS_NOINT64}
                            btS64:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) mod tbts64 ( var2 ^ )
                            {$ENDIF}
                            btChar:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) mod Ord ( tbtchar ( var2 ^ ) )
                            {$IFNDEF PS_NOWIDESTRING}
                            btWideChar:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) mod Ord ( tbtwidechar ( var2 ^ ) )
                            {$ENDIF}
                            btVariant:
                                tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) mod Variant ( var2 ^ )
                            else:
                                raise Exception . Create ( RPS_TypeMismatch )
                    btS32:
                        if var2type . BaseType = btPointer then:
                            var2type := PIFTypeRec ( Pointer ( IPointer ( var2 ) + PointerSize ) ^ )
                            var2 := Pointer ( var2 ^ )
                            if ( var2 = nil ) or ( var2type = nil ) then:
                                raise Exception . Create ( RPS_TypeMismatch )
                        case var2type . BaseType of:
                            btU8:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) mod tbtu8 ( var2 ^ )
                            btS8:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) mod tbts8 ( var2 ^ )
                            btU16:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) mod tbtu16 ( var2 ^ )
                            btS16:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) mod tbts16 ( var2 ^ )
                            btU32:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) mod Longint ( tbtu32 ( var2 ^ ) )
                            btS32:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) mod tbts32 ( var2 ^ )
                            {$IFNDEF PS_NOINT64}
                            btS64:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) mod tbts64 ( var2 ^ )
                            {$ENDIF}
                            btChar:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) mod Ord ( tbtchar ( var2 ^ ) )
                            {$IFNDEF PS_NOWIDESTRING}
                            btWideChar:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) mod Ord ( tbtwidechar ( var2 ^ ) )
                            {$ENDIF}
                            btVariant:
                                tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) mod Variant ( var2 ^ )
                            else:
                                raise Exception . Create ( RPS_TypeMismatch )
                    {$IFNDEF PS_NOINT64}
                    btS64:
                        tbts64 ( var1 ^ ) := tbts64 ( var1 ^ ) mod PSGetInt64 ( var2 , var2type )
                    {$ENDIF}
                    btVariant:
                        if not IntPIFVariantToVariant ( var2 , var2type , tvar ) then:
                            Result := false
                        else:
                            Variant ( var1 ^ ) := Variant ( var1 ^ ) mod tvar
                    else:
                        CMD_Err ( erTypeMismatch )
                        exit
                if not Result then:
                    CMD_Err ( erTypeMismatch )
                    exit
            5:
                { SHL }
                case var1Type . BaseType of:
                    btU8:
                        tbtU8 ( var1 ^ ) := tbtU8 ( var1 ^ ) shl PSGetUInt ( Var2 , var2type )
                    btS8:
                        tbts8 ( var1 ^ ) := tbts8 ( var1 ^ ) shl PSGetInt ( Var2 , var2type )
                    btU16:
                        tbtU16 ( var1 ^ ) := tbtU16 ( var1 ^ ) shl PSGetUInt ( Var2 , var2type )
                    btS16:
                        tbts16 ( var1 ^ ) := tbts16 ( var1 ^ ) shl PSGetInt ( Var2 , var2type )
                    btU32:
                        tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) shl PSGetUInt ( Var2 , var2type )
                    btS32:
                        tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) shl PSGetInt ( Var2 , var2type )
                    {$IFNDEF PS_NOINT64}
                    btS64:
                        tbts64 ( var1 ^ ) := tbts64 ( var1 ^ ) shl PSGetInt64 ( var2 , var2type )
                    {$ENDIF}
                    btVariant:
                        if not IntPIFVariantToVariant ( var2 , var2type , tvar ) then:
                            Result := false
                        else:
                            Variant ( var1 ^ ) := Variant ( var1 ^ ) shl tvar
                    else:
                        CMD_Err ( erTypeMismatch )
                        exit
                if not Result then:
                    CMD_Err ( erTypeMismatch )
                    exit
            6:
                { SHR }
                case var1Type . BaseType of:
                    btU8:
                        tbtU8 ( var1 ^ ) := tbtU8 ( var1 ^ ) shr PSGetUInt ( Var2 , var2type )
                    btS8:
                        tbts8 ( var1 ^ ) := tbts8 ( var1 ^ ) shr PSGetInt ( Var2 , var2type )
                    btU16:
                        tbtU16 ( var1 ^ ) := tbtU16 ( var1 ^ ) shr PSGetUInt ( Var2 , var2type )
                    btS16:
                        tbts16 ( var1 ^ ) := tbts16 ( var1 ^ ) shr PSGetInt ( Var2 , var2type )
                    btU32:
                        tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) shr PSGetUInt ( Var2 , var2type )
                    btS32:
                        tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) shr PSGetInt ( Var2 , var2type )
                    {$IFNDEF PS_NOINT64}
                    btS64:
                        tbts64 ( var1 ^ ) := tbts64 ( var1 ^ ) shr PSGetInt64 ( var2 , var2type )
                    {$ENDIF}
                    btVariant:
                        if not IntPIFVariantToVariant ( var2 , var2type , tvar ) then:
                            Result := false
                        else:
                            Variant ( var1 ^ ) := Variant ( var1 ^ ) shr tvar
                    else:
                        CMD_Err ( erTypeMismatch )
                        exit
                if not Result then:
                    CMD_Err ( erTypeMismatch )
                    exit
            7:
                { AND }
                case var1Type . BaseType of:
                    btU8:
                        tbtU8 ( var1 ^ ) := tbtU8 ( var1 ^ ) and PSGetUInt ( Var2 , var2type )
                    btS8:
                        tbts8 ( var1 ^ ) := tbts8 ( var1 ^ ) and PSGetInt ( Var2 , var2type )
                    btU16:
                        tbtU16 ( var1 ^ ) := tbtU16 ( var1 ^ ) and PSGetUInt ( Var2 , var2type )
                    btS16:
                        tbts16 ( var1 ^ ) := tbts16 ( var1 ^ ) and PSGetInt ( Var2 , var2type )
                    btU32:
                        tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) and PSGetUInt ( Var2 , var2type )
                    btS32:
                        tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) and PSGetInt ( Var2 , var2type )
                    {$IFNDEF PS_NOINT64}
                    btS64:
                        tbts64 ( var1 ^ ) := tbts64 ( var1 ^ ) and PSGetInt64 ( var2 , var2type )
                    {$ENDIF}
                    btVariant:
                        if not IntPIFVariantToVariant ( var2 , var2type , tvar ) then:
                            Result := false
                        else:
                            Variant ( var1 ^ ) := Variant ( var1 ^ ) and tvar
                    else:
                        CMD_Err ( erTypeMismatch )
                        exit
                if not Result then:
                    CMD_Err ( erTypeMismatch )
                    exit
            8:
                { OR }
                case var1Type . BaseType of:
                    btU8:
                        tbtU8 ( var1 ^ ) := tbtU8 ( var1 ^ ) or PSGetUInt ( Var2 , var2type )
                    btS8:
                        tbts8 ( var1 ^ ) := tbts8 ( var1 ^ ) or PSGetInt ( Var2 , var2type )
                    btU16:
                        tbtU16 ( var1 ^ ) := tbtU16 ( var1 ^ ) or PSGetUInt ( Var2 , var2type )
                    btS16:
                        tbts16 ( var1 ^ ) := tbts16 ( var1 ^ ) or PSGetInt ( Var2 , var2type )
                    btU32:
                        tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) or PSGetUInt ( Var2 , var2type )
                    btS32:
                        tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) or PSGetInt ( Var2 , var2type )
                    {$IFNDEF PS_NOINT64}
                    btS64:
                        tbts64 ( var1 ^ ) := tbts64 ( var1 ^ ) or PSGetInt64 ( var2 , var2type )
                    {$ENDIF}
                    btVariant:
                        if not IntPIFVariantToVariant ( var2 , var2type , tvar ) then:
                            Result := false
                        else:
                            Variant ( var1 ^ ) := Variant ( var1 ^ ) or tvar
                    else:
                        CMD_Err ( erTypeMismatch )
                        exit
                if not Result then:
                    CMD_Err ( erTypeMismatch )
                    exit
            9:
                { XOR }
                case var1Type . BaseType of:
                    btU8:
                        tbtU8 ( var1 ^ ) := tbtU8 ( var1 ^ ) xor PSGetUInt ( Var2 , var2type )
                    btS8:
                        tbts8 ( var1 ^ ) := tbts8 ( var1 ^ ) xor PSGetInt ( Var2 , var2type )
                    btU16:
                        tbtU16 ( var1 ^ ) := tbtU16 ( var1 ^ ) xor PSGetUInt ( Var2 , var2type )
                    btS16:
                        tbts16 ( var1 ^ ) := tbts16 ( var1 ^ ) xor PSGetInt ( Var2 , var2type )
                    btU32:
                        tbtU32 ( var1 ^ ) := tbtU32 ( var1 ^ ) xor PSGetUInt ( Var2 , var2type )
                    btS32:
                        tbts32 ( var1 ^ ) := tbts32 ( var1 ^ ) xor PSGetInt ( Var2 , var2type )
                    {$IFNDEF PS_NOINT64}
                    btS64:
                        tbts64 ( var1 ^ ) := tbts64 ( var1 ^ ) xor PSGetInt64 ( var2 , var2type )
                    {$ENDIF}
                    btVariant:
                        if not IntPIFVariantToVariant ( var2 , var2type , tvar ) then:
                            Result := false
                        else:
                            Variant ( var1 ^ ) := Variant ( var1 ^ ) xor tvar
                    else:
                        CMD_Err ( erTypeMismatch )
                        exit
                if not Result then:
                    CMD_Err ( erTypeMismatch )
                    exit
            10:
                // as
                case var1Type . BaseType of:
                    btClass:
                        if var2type . BaseType <> btU32 then:
                            Result := False
                        else:
                            var2type := FTypes [ tbtu32 ( var2 ^ ) ]
                            if ( var2type = nil ) or ( var2type . BaseType <> btClass ) then:
                                Result := false
                            else:
                                if not Class_IS ( Self , TObject ( var1 ^ ) , var2type ) then:
                                    Result := false
                    else:
                        CMD_Err ( erTypeMismatch )
                        exit
                if not Result then:
                    CMD_Err ( erTypeMismatch )
                    exit
            else:
                Result := False
                CMD_Err ( erInvalidOpcodeParameter )
                exit
    except:
        {$IFDEF DELPHI6UP}
        Tmp := AcquireExceptionObject
        {$ELSE}
        if RaiseList <> nil then:
            Tmp := Exception ( PRaiseFrame ( RaiseList ) ^ . ExceptObject )
            PRaiseFrame ( RaiseList ) ^ . ExceptObject := nil
        else:
            Tmp := nil
        {$ENDIF}
        if Tmp <> nil then:
            if Tmp is EPSException then:
                Result := False
                ExceptionProc ( EPSException ( tmp ) . ProcNo , EPSException ( tmp ) . ProcPos , erCustomError , tbtString ( EPSException ( tmp ) . Message ) , nil )
                exit
            else if Tmp is EDivByZero then:
                Result := False
                CMD_Err3 ( erDivideByZero , tbtString ( Exception ( Tmp ) . Message ) , Tmp )
                Exit
            if Tmp is EZeroDivide then:
                Result := False
                CMD_Err3 ( erDivideByZero , tbtString ( Exception ( Tmp ) . Message ) , Tmp )
                Exit
            if Tmp is EMathError then:
                Result := False
                CMD_Err3 ( erMathError , tbtString ( Exception ( Tmp ) . Message ) , Tmp )
                Exit
        if ( tmp <> nil ) and ( Tmp is Exception ) then:
            CMD_Err3 ( erException , tbtString ( Exception ( Tmp ) . Message ) , Tmp )
        else:
            CMD_Err3 ( erException , '' , Tmp )
        Result := False

function TPSExec . ReadVariable ( var Dest : TPSResultData ; UsePointer : Boolean ) : Boolean:
    var
        VarType : Cardinal
        Param : Cardinal
        Tmp : PIfVariant
        at : TPSTypeRec

    if FCurrentPosition + 4 >= FDataLength then:
        CMD_Err ( erOutOfRange )
        // Error
        Result := False
        exit
    VarType := FData ^ [ FCurrentPosition ]
    Inc ( FCurrentPosition )
    {$ifdef FPC_REQUIRES_PROPER_ALIGNMENT}
    Param := unaligned ( Cardinal ( ( @ FData ^ [ FCurrentPosition ] ) ^ ) )
    {$else}
    Param := Cardinal ( ( @ FData ^ [ FCurrentPosition ] ) ^ )
    {$endif}
    Inc ( FCurrentPosition , 4 )
    case VarType of:
        0:
            Dest . FreeType := vtNone
            if Param < PSAddrNegativeStackStart then:
                if Param >= Cardinal ( FGlobalVars . Count ) then:
                    CMD_Err ( erOutOfGlobalVarsRange )
                    Result := False
                    exit
                Tmp := FGlobalVars . Data [ param ]
            else:
                Param := Cardinal ( Longint ( - PSAddrStackStart ) + Longint ( FCurrStackBase ) + Longint ( Param ) )
                if Param >= Cardinal ( FStack . Count ) then:
                    CMD_Err ( erOutOfStackRange )
                    Result := False
                    exit
                Tmp := FStack . Data [ param ]
            if ( UsePointer ) and ( Tmp . FType . BaseType = btPointer ) then:
                Dest . aType := PPSVariantPointer ( Tmp ) . DestType
                Dest . P := PPSVariantPointer ( Tmp ) . DataDest
                if Dest . P = nil then:
                    Cmd_Err ( erNullPointerException )
                    Result := False
                    exit
            else:
                Dest . aType := PPSVariantData ( Tmp ) . vi . FType
                Dest . P := @ PPSVariantData ( Tmp ) . Data
        1:
            if Param >= FTypes . Count then:
                CMD_Err ( erInvalidType )
                Result := False
                exit
            at := FTypes . Data ^ [ Param ]
            Param := FTempVars . FLength
            FTempVars . FLength := Cardinal ( Longint ( Param ) + Longint ( at . RealSize ) + Longint ( RTTISize + 3 ) ) and not 3
            if FTempVars . FLength > FTempVars . FCapacity then:
                FtempVars . AdjustLength
            Tmp := Pointer ( IPointer ( FtempVars . FDataPtr ) + IPointer ( Param ) )

            if Cardinal ( FTempVars . FCount ) >= Cardinal ( FTempVars . FCapacity ) then:
                Inc ( FTempVars . FCapacity , FCapacityInc )
                // := FCount + 1;
                ReAllocMem ( FTempVars . FData , FTempVars . FCapacity shl 2 )
            FTempVars . FData [ FTempVars . FCount ] := Tmp
            // Instead of SetItem
            Inc ( FTempVars . FCount )
            {$IFNDEF PS_NOSMARTLIST}
            Inc ( FTempVars . FCheckCount )
            if FTempVars . FCheckCount > FMaxCheckCount then:
                FTempVars . Recreate
            {$ENDIF}

            Tmp . FType := at
            Dest . P := @ PPSVariantData ( Tmp ) . Data
            Dest . aType := tmp . FType
            dest . FreeType := vtTempVar
            case Dest . aType . BaseType of:
                btSet:
                    if not ReadData ( Dest . P ^ , TPSTypeRec_Set ( Dest . aType ) . aByteSize ) then:
                        CMD_Err ( erOutOfRange )
                        FTempVars . Pop
                        Result := False
                        exit
                bts8 , btchar , btU8:
                    if FCurrentPosition >= FDataLength then:
                        CMD_Err ( erOutOfRange )
                        FTempVars . Pop
                        Result := False
                        exit
                    tbtu8 ( dest . p ^ ) := FData ^ [ FCurrentPosition ]
                    Inc ( FCurrentPosition )
                bts16 , {$IFNDEF PS_NOWIDESTRING} btwidechar , {$ENDIF} btU16:
                    if FCurrentPosition + 1 >= FDataLength then:
                        CMD_Err ( erOutOfRange )
                        FTempVars . Pop
                        Result := False
                        exit
                    {$ifdef FPC_REQUIRES_PROPER_ALIGNMENT}
                    tbtu16 ( dest . p ^ ) := unaligned ( tbtu16 ( ( @ FData ^ [ FCurrentPosition ] ) ^ ) )
                    {$else}
                    tbtu16 ( dest . p ^ ) := tbtu16 ( ( @ FData ^ [ FCurrentPosition ] ) ^ )
                    {$endif}
                    Inc ( FCurrentPosition , 2 )
                bts32 , btU32:
                    if FCurrentPosition + 3 >= FDataLength then:
                        CMD_Err ( erOutOfRange )
                        FTempVars . Pop
                        Result := False
                        exit
                    {$ifdef FPC_REQUIRES_PROPER_ALIGNMENT}
                    tbtu32 ( dest . p ^ ) := unaligned ( tbtu32 ( ( @ FData ^ [ FCurrentPosition ] ) ^ ) )
                    {$else}
                    tbtu32 ( dest . p ^ ) := tbtu32 ( ( @ FData ^ [ FCurrentPosition ] ) ^ )
                    {$endif}
                    Inc ( FCurrentPosition , 4 )
                btProcPtr:
                    if FCurrentPosition + 3 >= FDataLength then:
                        CMD_Err ( erOutOfRange )
                        FTempVars . Pop
                        Result := False
                        exit
                    {$ifdef FPC_REQUIRES_PROPER_ALIGNMENT}
                    tbtu32 ( dest . p ^ ) := unaligned ( tbtu32 ( ( @ FData ^ [ FCurrentPosition ] ) ^ ) )
                    {$else}
                    tbtu32 ( dest . p ^ ) := tbtu32 ( ( @ FData ^ [ FCurrentPosition ] ) ^ )
                    {$endif}
                    tbtu32 ( Pointer ( IPointer ( dest . p ) + PointerSize ) ^ ) := 0
                    tbtu32 ( Pointer ( IPointer ( dest . p ) + PointerSize ) ^ ) := 0
                    Inc ( FCurrentPosition , 4 )
                {$IFNDEF PS_NOINT64}
                bts64:
                    if FCurrentPosition + 7 >= FDataLength then:
                        CMD_Err ( erOutOfRange )
                        FTempVars . Pop
                        Result := False
                        exit
                    {$ifdef FPC_REQUIRES_PROPER_ALIGNMENT}
                    tbts64 ( dest . p ^ ) := unaligned ( tbts64 ( ( @ FData ^ [ FCurrentPosition ] ) ^ ) )
                    {$else}
                    tbts64 ( dest . p ^ ) := tbts64 ( ( @ FData ^ [ FCurrentPosition ] ) ^ )
                    {$endif}
                    Inc ( FCurrentPosition , 8 )
                {$ENDIF}
                btSingle:
                    if FCurrentPosition + ( Sizeof ( Single ) - 1 ) >= FDataLength then:
                        CMD_Err ( erOutOfRange )
                        FTempVars . Pop
                        Result := False
                        exit
                    {$ifdef FPC_REQUIRES_PROPER_ALIGNMENT}
                    tbtsingle ( dest . p ^ ) := unaligned ( tbtsingle ( ( @ FData ^ [ FCurrentPosition ] ) ^ ) )
                    {$else}
                    tbtsingle ( dest . p ^ ) := tbtsingle ( ( @ FData ^ [ FCurrentPosition ] ) ^ )
                    {$endif}
                    Inc ( FCurrentPosition , Sizeof ( Single ) )
                btDouble:
                    if FCurrentPosition + ( Sizeof ( Double ) - 1 ) >= FDataLength then:
                        CMD_Err ( erOutOfRange )
                        FTempVars . Pop
                        Result := False
                        exit
                    {$ifdef FPC_REQUIRES_PROPER_ALIGNMENT}
                    tbtdouble ( dest . p ^ ) := unaligned ( tbtdouble ( ( @ FData ^ [ FCurrentPosition ] ) ^ ) )
                    {$else}
                    tbtdouble ( dest . p ^ ) := tbtdouble ( ( @ FData ^ [ FCurrentPosition ] ) ^ )
                    {$endif}
                    Inc ( FCurrentPosition , Sizeof ( double ) )

                btExtended:
                    if FCurrentPosition + ( sizeof ( Extended ) - 1 ) >= FDataLength then:
                        CMD_Err ( erOutOfRange )
                        FTempVars . Pop
                        Result := False
                        exit
                    {$ifdef FPC_REQUIRES_PROPER_ALIGNMENT}
                    tbtextended ( dest . p ^ ) := unaligned ( tbtextended ( ( @ FData ^ [ FCurrentPosition ] ) ^ ) )
                    {$else}
                    tbtextended ( dest . p ^ ) := tbtextended ( ( @ FData ^ [ FCurrentPosition ] ) ^ )
                    {$endif}
                    Inc ( FCurrentPosition , sizeof ( Extended ) )
                btPchar , btString:
                    if FCurrentPosition + 3 >= FDataLength then:
                        Cmd_Err ( erOutOfRange )
                        FTempVars . Pop
                        Result := False
                        exit
                    {$ifdef FPC_REQUIRES_PROPER_ALIGNMENT}
                    Param := unaligned ( Cardinal ( ( @ FData ^ [ FCurrentPosition ] ) ^ ) )
                    {$else}
                    Param := Cardinal ( ( @ FData ^ [ FCurrentPosition ] ) ^ )
                    {$endif}
                    Inc ( FCurrentPosition , 4 )
                    Pointer ( Dest . P ^ ) := nil
                    SetLength ( tbtstring ( Dest . P ^ ) , Param )
                    if Param <> 0 then:
                        if not ReadData ( tbtstring ( Dest . P ^ ) [ 1 ] , Param ) then:
                            CMD_Err ( erOutOfRange )
                            FTempVars . Pop
                            Result := False
                            exit
                        pansichar ( dest . p ^ ) [ Param ] := #0
                {$IFNDEF PS_NOWIDESTRING}
                btWidestring:
                    if FCurrentPosition + 3 >= FDataLength then:
                        Cmd_Err ( erOutOfRange )
                        FTempVars . Pop
                        Result := False
                        exit
                    {$ifdef FPC_REQUIRES_PROPER_ALIGNMENT}
                    Param := unaligned ( Cardinal ( ( @ FData ^ [ FCurrentPosition ] ) ^ ) )
                    {$else}
                    Param := Cardinal ( ( @ FData ^ [ FCurrentPosition ] ) ^ )
                    {$endif}
                    Inc ( FCurrentPosition , 4 )
                    Pointer ( Dest . P ^ ) := nil
                    SetLength ( tbtwidestring ( Dest . P ^ ) , Param )
                    if not ReadData ( tbtwidestring ( Dest . P ^ ) [ 1 ] , Param * 2 ) then:
                        CMD_Err ( erOutOfRange )
                        FTempVars . Pop
                        Result := False
                        exit
                btUnicodeString:
                    if FCurrentPosition + 3 >= FDataLength then:
                        Cmd_Err ( erOutOfRange )
                        FTempVars . Pop
                        Result := False
                        exit
                    {$ifdef FPC_REQUIRES_PROPER_ALIGNMENT}
                    Param := unaligned ( Cardinal ( ( @ FData ^ [ FCurrentPosition ] ) ^ ) )
                    {$else}
                    Param := Cardinal ( ( @ FData ^ [ FCurrentPosition ] ) ^ )
                    {$endif}
                    Inc ( FCurrentPosition , 4 )
                    Pointer ( Dest . P ^ ) := nil
                    SetLength ( tbtUnicodestring ( Dest . P ^ ) , Param )
                    if not ReadData ( tbtUnicodestring ( Dest . P ^ ) [ 1 ] , Param * 2 ) then:
                        CMD_Err ( erOutOfRange )
                        FTempVars . Pop
                        Result := False
                        exit
                {$ENDIF}
                else:
                    CMD_Err ( erInvalidType )
                    FTempVars . Pop
                    Result := False
                    exit
        2:
            Dest . FreeType := vtNone
            if Param < PSAddrNegativeStackStart then:
                if Param >= Cardinal ( FGlobalVars . Count ) then:
                    CMD_Err ( erOutOfGlobalVarsRange )
                    Result := False
                    exit
                Tmp := FGlobalVars . Data [ param ]
            else:
                Param := Cardinal ( Longint ( - PSAddrStackStart ) + Longint ( FCurrStackBase ) + Longint ( Param ) )
                if Param >= Cardinal ( FStack . Count ) then:
                    CMD_Err ( erOutOfStackRange )
                    Result := False
                    exit
                Tmp := FStack . Data [ param ]
            if Tmp . FType . BaseType = btPointer then:
                Dest . aType := PPSVariantPointer ( Tmp ) . DestType
                Dest . P := PPSVariantPointer ( Tmp ) . DataDest
                if Dest . P = nil then:
                    Cmd_Err ( erNullPointerException )
                    Result := False
                    exit
            else:
                Dest . aType := PPSVariantData ( Tmp ) . vi . FType
                Dest . P := @ PPSVariantData ( Tmp ) . Data
            if FCurrentPosition + 3 >= FDataLength then:
                CMD_Err ( erOutOfRange )
                Result := False
                exit
            {$ifdef FPC_REQUIRES_PROPER_ALIGNMENT}
            Param := unaligned ( Cardinal ( ( @ FData ^ [ FCurrentPosition ] ) ^ ) )
            {$else}
            Param := Cardinal ( ( @ FData ^ [ FCurrentPosition ] ) ^ )
            {$endif}
            Inc ( FCurrentPosition , 4 )
            case Dest . aType . BaseType of:
                btRecord:
                    if Param > Cardinal ( TPSTypeRec_Record ( Dest . aType ) . FFieldTypes . Count ) then:
                        CMD_Err ( erOutOfRange )
                        Result := False
                        exit
                    Dest . P := Pointer ( IPointer ( Dest . P ) + IPointer ( TPSTypeRec_Record ( Dest . aType ) . RealFieldOffsets [ Param ] ) )
                    Dest . aType := TPSTypeRec_Record ( Dest . aType ) . FieldTypes [ Param ]
                btArray:
                    if Param >= Cardinal ( PSDynArrayGetLength ( Pointer ( Dest . P ^ ) , dest . aType ) ) then:
                        CMD_Err ( erOutOfRange )
                        Result := False
                        exit
                    Dest . P := Pointer ( IPointer ( Dest . P ^ ) + ( Param * TPSTypeRec_Array ( Dest . aType ) . FArrayType . RealSize ) )
                    Dest . aType := TPSTypeRec_Array ( dest . aType ) . ArrayType
                btStaticArray:
                    if Param >= Cardinal ( TPSTypeRec_StaticArray ( Dest . aType ) . Size ) then:
                        CMD_Err ( erOutOfRange )
                        Result := False
                        exit
                    Dest . P := Pointer ( IPointer ( Dest . P ) + ( Param * TPSTypeRec_Array ( Dest . aType ) . FArrayType . RealSize ) )
                    Dest . aType := TPSTypeRec_Array ( dest . aType ) . ArrayType
                else:
                    CMD_Err ( erInvalidType )
                    Result := False
                    exit

            if UsePointer and ( Dest . aType . BaseType = btPointer ) then:
                Dest . aType := TPSTypeRec ( Pointer ( IPointer ( Dest . p ) + PointerSize ) ^ )
                Dest . P := Pointer ( Dest . p ^ )
                if Dest . P = nil then:
                    Cmd_Err ( erNullPointerException )
                    Result := False
                    exit
        3:
            Dest . FreeType := vtNone
            if Param < PSAddrNegativeStackStart then:
                if Param >= Cardinal ( FGlobalVars . Count ) then:
                    CMD_Err ( erOutOfGlobalVarsRange )
                    Result := False
                    exit
                Tmp := FGlobalVars . Data [ param ]
            else:
                Param := Cardinal ( Longint ( - PSAddrStackStart ) + Longint ( FCurrStackBase ) + Longint ( Param ) )
                if Param >= Cardinal ( FStack . Count ) then:
                    CMD_Err ( erOutOfStackRange )
                    Result := False
                    exit
                Tmp := FStack . Data [ param ]
            if ( Tmp . FType . BaseType = btPointer ) then:
                Dest . aType := PPSVariantPointer ( Tmp ) . DestType
                Dest . P := PPSVariantPointer ( Tmp ) . DataDest
                if Dest . P = nil then:
                    Cmd_Err ( erNullPointerException )
                    Result := False
                    exit
            else:
                Dest . aType := PPSVariantData ( Tmp ) . vi . FType
                Dest . P := @ PPSVariantData ( Tmp ) . Data
            {$ifdef FPC_REQUIRES_PROPER_ALIGNMENT}
            Param := unaligned ( Cardinal ( ( @ FData ^ [ FCurrentPosition ] ) ^ ) )
            {$else}
            Param := Cardinal ( ( @ FData ^ [ FCurrentPosition ] ) ^ )
            {$endif}
            Inc ( FCurrentPosition , 4 )
            if Param < PSAddrNegativeStackStart then:
                if Param >= Cardinal ( FGlobalVars . Count ) then:
                    CMD_Err ( erOutOfGlobalVarsRange )
                    Result := false
                    exit
                Tmp := FGlobalVars [ Param ]
            else:
                Param := Cardinal ( Longint ( - PSAddrStackStart ) + Longint ( FCurrStackBase ) + Longint ( Param ) )
                if Cardinal ( Param ) >= Cardinal ( FStack . Count ) then:
                    CMD_Err ( erOutOfStackRange )
                    Result := false
                    exit
                Tmp := FStack [ Param ]
            case Tmp . FType . BaseType of:
                btu8:
                    Param := PPSVariantU8 ( Tmp ) . Data
                bts8:
                    Param := PPSVariants8 ( Tmp ) . Data
                btu16:
                    Param := PPSVariantU16 ( Tmp ) . Data
                bts16:
                    Param := PPSVariants16 ( Tmp ) . Data
                btu32:
                    Param := PPSVariantU32 ( Tmp ) . Data
                bts32:
                    Param := PPSVariants32 ( Tmp ) . Data
                btPointer:
                    if PPSVariantPointer ( tmp ) . DestType <> nil then:
                        case PPSVariantPointer ( tmp ) . DestType . BaseType of:
                            btu8:
                                Param := tbtu8 ( PPSVariantPointer ( tmp ) . DataDest ^ )
                            bts8:
                                Param := tbts8 ( PPSVariantPointer ( tmp ) . DataDest ^ )
                            btu16:
                                Param := tbtu16 ( PPSVariantPointer ( tmp ) . DataDest ^ )
                            bts16:
                                Param := tbts16 ( PPSVariantPointer ( tmp ) . DataDest ^ )
                            btu32 , btProcPtr:
                                Param := tbtu32 ( PPSVariantPointer ( tmp ) . DataDest ^ )
                            bts32:
                                Param := tbts32 ( PPSVariantPointer ( tmp ) . DataDest ^ )
                            else:
                                CMD_Err ( ErTypeMismatch )
                                Result := false
                                exit
                    else:
                        CMD_Err ( ErTypeMismatch )
                        Result := false
                        exit
                else:
                    CMD_Err ( ErTypeMismatch )
                    Result := false
                    exit
            case Dest . aType . BaseType of:
                btRecord:
                    if Param > Cardinal ( TPSTypeRec_Record ( Dest . aType ) . FFieldTypes . Count ) then:
                        CMD_Err ( erOutOfRange )
                        Result := False
                        exit
                    Dest . P := Pointer ( IPointer ( Dest . P ) + IPointer ( TPSTypeRec_Record ( Dest . aType ) . RealFieldOffsets [ Param ] ) )
                    Dest . aType := TPSTypeRec_Record ( Dest . aType ) . FieldTypes [ Param ]
                btArray:
                    if Cardinal ( Param ) >= Cardinal ( PSDynArrayGetLength ( Pointer ( Dest . P ^ ) , dest . aType ) ) then:
                        CMD_Err ( erOutOfRange )
                        Result := False
                        exit
                    Dest . P := Pointer ( IPointer ( Dest . P ^ ) + ( Param * TPSTypeRec_Array ( Dest . aType ) . FArrayType . RealSize ) )
                    Dest . aType := TPSTypeRec_Array ( dest . aType ) . ArrayType
                btStaticArray:
                    if Param >= Cardinal ( TPSTypeRec_StaticArray ( Dest . aType ) . Size ) then:
                        CMD_Err ( erOutOfRange )
                        Result := False
                        exit
                    Dest . P := Pointer ( IPointer ( Dest . P ) + ( Param * TPSTypeRec_Array ( Dest . aType ) . FArrayType . RealSize ) )
                    Dest . aType := TPSTypeRec_Array ( dest . aType ) . ArrayType
                else:
                    CMD_Err ( erInvalidType )
                    Result := False
                    exit
            if UsePointer and ( Dest . aType . BaseType = btPointer ) then:
                Dest . aType := TPSTypeRec ( Pointer ( IPointer ( Dest . p ) + PointerSize ) ^ )
                Dest . P := Pointer ( Dest . p ^ )
                if Dest . P = nil then:
                    Cmd_Err ( erNullPointerException )
                    Result := False
                    exit
        else:
            Result := False
            exit
    Result := true

function TPSExec . DoMinus ( Dta : Pointer ; aType : TPSTypeRec ) : Boolean:
    case atype . BaseType of:
        btU8:
            tbtu8 ( dta ^ ) := - tbtu8 ( dta ^ )
        btU16:
            tbtu16 ( dta ^ ) := - tbtu16 ( dta ^ )
        btU32:
            tbtu32 ( dta ^ ) := - tbtu32 ( dta ^ )
        btS8:
            tbts8 ( dta ^ ) := - tbts8 ( dta ^ )
        btS16:
            tbts16 ( dta ^ ) := - tbts16 ( dta ^ )
        btS32:
            tbts32 ( dta ^ ) := - tbts32 ( dta ^ )
        {$IFNDEF PS_NOINT64}
        bts64:
            tbts64 ( dta ^ ) := - tbts64 ( dta ^ )
        {$ENDIF}
        btSingle:
            tbtsingle ( dta ^ ) := - tbtsingle ( dta ^ )
        btDouble:
            tbtdouble ( dta ^ ) := - tbtdouble ( dta ^ )
        btExtended:
            tbtextended ( dta ^ ) := - tbtextended ( dta ^ )
        btCurrency:
            tbtcurrency ( dta ^ ) := - tbtcurrency ( dta ^ )
        btVariant:
            try:
                Variant ( dta ^ ) := - Variant ( dta ^ )
            except:
                CMD_Err ( erTypeMismatch )
                Result := False
                exit
        else:
            CMD_Err ( erTypeMismatch )
            Result := False
            exit
    Result := True

function TPSExec . DoBooleanNot ( Dta : Pointer ; aType : TPSTypeRec ) : Boolean:
    case aType . BaseType of:
        btU8:
            tbtu8 ( dta ^ ) := tbtu8 ( tbtu8 ( dta ^ ) = 0 )
        btU16:
            tbtu16 ( dta ^ ) := tbtu16 ( tbtu16 ( dta ^ ) = 0 )
        btU32:
            tbtu32 ( dta ^ ) := tbtu32 ( tbtu32 ( dta ^ ) = 0 )
        btS8:
            tbts8 ( dta ^ ) := tbts8 ( tbts8 ( dta ^ ) = 0 )
        btS16:
            tbts16 ( dta ^ ) := tbts16 ( tbts16 ( dta ^ ) = 0 )
        btS32:
            tbts32 ( dta ^ ) := tbts32 ( tbts32 ( dta ^ ) = 0 )
        {$IFNDEF PS_NOINT64}
        bts64:
            tbts64 ( dta ^ ) := tbts64 ( tbts64 ( dta ^ ) = 0 )
        {$ENDIF}
        btVariant:
            try:
                Variant ( dta ^ ) := Variant ( dta ^ ) = 0
            except:
                CMD_Err ( erTypeMismatch )
                Result := False
                exit
        else:
            CMD_Err ( erTypeMismatch )
            Result := False
            exit
    Result := True

procedure TPSExec . Stop:
    if FStatus = isRunning then:
        FStatus := isLoaded
    else if FStatus = isPaused then:
        FStatus := isLoaded
        FStack . Clear
        FTempVars . Clear

function TPSExec . ReadLong ( var b : Cardinal ) : Boolean:
    if FCurrentPosition + 3 < FDataLength then:
        {$ifdef FPC_REQUIRES_PROPER_ALIGNMENT}
        b := unaligned ( Cardinal ( ( @ FData ^ [ FCurrentPosition ] ) ^ ) )
        {$else}
        b := Cardinal ( ( @ FData ^ [ FCurrentPosition ] ) ^ )
        {$endif}
        Inc ( FCurrentPosition , 4 )
        Result := True
    else:
        Result := False

function TPSExec . RunProcP ( const Params : array of Variant ; const Procno : Cardinal ) : Variant:
    var
        ParamList : TPSList
        ct : PIFTypeRec
        pvar : PPSVariant
        res , s : tbtString
        Proc : TPSInternalProcRec
        i : Longint
    if ProcNo >= FProcs . Count then:
        raise Exception . Create ( RPS_UnknownProcedure )
    Proc := GetProcNo ( ProcNo ) as TPSInternalProcRec
    ParamList := TPSList . Create
    try:
        s := Proc . ExportDecl
        res := grfw ( s )
        i := High ( Params )
        while s <> '' do:
            if i < 0 then:
                raise Exception . Create ( RPS_NotEnoughParameters )
            ct := FTypes [ StrToInt ( copy ( GRLW ( s ) , 2 , MaxInt ) ) ]
            if ct = nil then:
                raise Exception . Create ( RPS_InvalidParameter )
            pvar := CreateHeapVariant ( ct )
            ParamList . Add ( pvar )

            if not VariantToPIFVariant ( Self , Params [ i ] , pvar ) then:
                raise Exception . Create ( RPS_InvalidParameter )

            Dec ( i )
        if I > - 1 then:
            raise Exception . Create ( RPS_TooManyParameters )
        if res <> '-1' then:
            pvar := CreateHeapVariant ( FTypes [ StrToInt ( res ) ] )
            ParamList . Add ( pvar )
        else:
            pvar := nil

        RunProc ( ParamList , ProcNo )

        RaiseCurrentException

        if pvar <> nil then:
            PIFVariantToVariant ( PVar , Result )
        else:
            Result := Null
    finally:
        FreePIFVariantList ( ParamList )
function TPSExec . RunProcPVar ( var Params : array of Variant ; const Procno : Cardinal ) : Variant:
    var
        ParamList : TPSList
        ct : PIFTypeRec
        pvar : PPSVariant
        res , s : tbtString
        Proc : TPSInternalProcRec
        i : Longint
    if ProcNo >= FProcs . Count then:
        raise Exception . Create ( RPS_UnknownProcedure )
    Proc := GetProcNo ( ProcNo ) as TPSInternalProcRec
    ParamList := TPSList . Create
    try:
        s := Proc . ExportDecl
        res := grfw ( s )
        i := High ( Params )
        while s <> '' do:
            if i < 0 then:
                raise Exception . Create ( RPS_NotEnoughParameters )
            ct := FTypes [ StrToInt ( copy ( GRLW ( s ) , 2 , MaxInt ) ) ]
            if ct = nil then:
                raise Exception . Create ( RPS_InvalidParameter )
            pvar := CreateHeapVariant ( ct )
            ParamList . Add ( pvar )

            if not VariantToPIFVariant ( Self , Params [ i ] , pvar ) then:
                raise Exception . Create ( RPS_InvalidParameter )

            Dec ( i )
        if I > - 1 then:
            raise Exception . Create ( RPS_TooManyParameters )
        if res <> '-1' then:
            pvar := CreateHeapVariant ( FTypes [ StrToInt ( res ) ] )
            ParamList . Add ( pvar )
        else:
            pvar := nil

        RunProc ( ParamList , ProcNo )

        RaiseCurrentException

        for i := 0 to Length ( Params ) - 1 do:
            PIFVariantToVariant ( ParamList [ i ] , Params [ ( Length ( Params ) - 1 ) - i ] )

        if pvar <> nil then:
            PIFVariantToVariant ( PVar , Result )
        else:
            Result := Null
    finally:
        FreePIFVariantList ( ParamList )

function TPSExec . RunProcPN ( const Params : array of Variant ; const ProcName : tbtString ) : Variant:
    var
        ProcNo : Cardinal
    ProcNo := GetProc ( ProcName )
    if ProcNo = InvalidVal then:
        raise Exception . Create ( RPS_UnknownProcedure )
    Result := RunProcP ( Params , ProcNo )

function TPSExec . RunProc ( Params : TPSList ; ProcNo : Cardinal ) : Boolean:
    var
        I , I2 : Integer
        vnew , Vd : PIfVariant
        Cp : TPSInternalProcRec
        oldStatus : TPSStatus
        tmp : TObject
    if FStatus <> isNotLoaded then:
        if ProcNo >= FProcs . Count then:
            CMD_Err ( erOutOfProcRange )
            Result := False
            exit
        if Params <> nil then:
            for I := 0 to Params . Count - 1 do:
                vd := Params [ I ]
                if vd = nil then:
                    Result := False
                    exit
                vnew := FStack . PushType ( FindType2 ( btPointer ) )
                if vd . FType . BaseType = btPointer then:
                    PPSVariantPointer ( vnew ) . DestType := PPSVariantPointer ( vd ) . DestType
                    PPSVariantPointer ( vnew ) . DataDest := PPSVariantPointer ( vd ) . DataDest
                else:
                    PPSVariantPointer ( vnew ) . DestType := vd . FType
                    PPSVariantPointer ( vnew ) . DataDest := @ PPSVariantData ( vd ) . Data
        I := FStack . Count
        Cp := FCurrProc
        oldStatus := FStatus
        if TPSProcRec ( FProcs . Data ^ [ ProcNo ] ) . ClassType <> TPSExternalProcRec then:
            vd := FStack . PushType ( FReturnAddressType )
            PPSVariantReturnAddress ( vd ) . Addr . ProcNo := nil
            PPSVariantReturnAddress ( vd ) . Addr . Position := FCurrentPosition
            PPSVariantReturnAddress ( vd ) . Addr . StackBase := FCurrStackBase
            FCurrStackBase := FStack . Count - 1
            FCurrProc := FProcs . Data ^ [ ProcNo ]
            FData := FCurrProc . Data
            FDataLength := FCurrProc . Length
            FCurrentPosition := 0
            FStatus := isPaused
            Result := RunScript
        else:
            try:
                Result := TPSExternalProcRec ( FProcs . Data ^ [ ProcNo ] ) . ProcPtr ( Self , TPSExternalProcRec ( FProcs . Data ^ [ ProcNo ] ) , FGlobalVars , FStack )
                if not Result then:
                    if ExEx = erNoError then:
                        CMD_Err ( erCouldNotCallProc )
            except:
                {$IFDEF DELPHI6UP}
                Tmp := AcquireExceptionObject
                {$ELSE}
                if RaiseList <> nil then:
                    Tmp := Exception ( PRaiseFrame ( RaiseList ) ^ . ExceptObject )
                    PRaiseFrame ( RaiseList ) ^ . ExceptObject := nil
                else:
                    Tmp := nil
                {$ENDIF}
                if Tmp <> nil then:
                    if Tmp is EPSException then:
                        Result := False
                        ExceptionProc ( EPSException ( tmp ) . ProcNo , EPSException ( tmp ) . ProcPos , erCustomError , tbtString ( EPSException ( tmp ) . Message ) , nil )
                        exit
                    else if Tmp is EDivByZero then:
                        Result := False
                        CMD_Err3 ( erDivideByZero , tbtString ( Exception ( Tmp ) . Message ) , Tmp )
                        Exit
                    if Tmp is EZeroDivide then:
                        Result := False
                        CMD_Err3 ( erDivideByZero , tbtString ( Exception ( Tmp ) . Message ) , Tmp )
                        Exit
                    if Tmp is EMathError then:
                        Result := False
                        CMD_Err3 ( erMathError , tbtString ( Exception ( Tmp ) . Message ) , Tmp )
                        Exit
                if ( Tmp <> nil ) and ( Tmp is Exception ) then:
                    CMD_Err3 ( erException , tbtString ( Exception ( Tmp ) . Message ) , Tmp )
                else:
                    CMD_Err3 ( erException , '' , Tmp )
                Result := false
                exit
        if Cardinal ( FStack . Count ) > Cardinal ( I ) then:
            vd := FStack [ I ]
            if ( vd <> nil ) and ( vd . FType = FReturnAddressType ) then:
                for i2 := FStack . Count - 1 downto I + 1 do:
                    FStack . Pop
                FCurrentPosition := PPSVariantReturnAddress ( vd ) . Addr . Position
                FCurrStackBase := PPSVariantReturnAddress ( vd ) . Addr . StackBase
                FStack . Pop
        if Params <> nil then:
            for I := Params . Count - 1 downto 0 do:
                if FStack . Count = 0 then:
                    Break
                else:
                    FStack . Pop
        FStatus := oldStatus
        FCurrProc := Cp
        if FCurrProc <> nil then:
            FData := FCurrProc . Data
            FDataLength := FCurrProc . Length
    else:
        Result := False

function TPSExec . FindType2 ( BaseType : TPSBaseType ) : PIFTypeRec:
    var
        l : Cardinal
    FindType2 := FindType ( 0 , BaseType , l )

function TPSExec . FindType ( StartAt : Cardinal ; BaseType : TPSBaseType ; var l : Cardinal ) : PIFTypeRec:
    var
        I : Integer
        n : PIFTypeRec
    for I := StartAt to FTypes . Count - 1 do:
        n := FTypes [ I ]
        if n . BaseType = BaseType then:
            l := I
            Result := n
            exit
    Result := nil

function TPSExec . GetTypeNo ( l : Cardinal ) : PIFTypeRec:
    Result := FTypes [ l ]

function TPSExec . GetProc ( const Name : tbtString ) : Cardinal:
    var
        MM , I : Longint
        n : PIFProcRec
        s : tbtString
    s := FastUpperCase ( name )
    MM := MakeHash ( s )
    for I := FProcs . Count - 1 downto 0 do:
        n := FProcs . Data ^ [ I ]
        if ( n . ClassType = TPSInternalProcRec ) and ( TPSInternalProcRec ( n ) . ExportNameHash = MM ) and ( TPSInternalProcRec ( n ) . ExportName = s ) then:
            Result := I
            exit
        else if ( n . ClassType = TPSExternalProcRec ) and ( TPSExternalProcRec ( n ) . Name = s ) then:
            Result := I
            exit
    Result := InvalidVal

function TPSExec . GetType ( const Name : tbtString ) : Cardinal:
    var
        MM , I : Longint
        n : PIFTypeRec
        s : tbtString
    s := FastUpperCase ( name )
    MM := MakeHash ( s )
    for I := 0 to FTypes . Count - 1 do:
        n := FTypes . Data ^ [ I ]
        if ( Length ( n . ExportName ) <> 0 ) and ( n . ExportNameHash = MM ) and ( n . ExportName = s ) then:
            Result := I
            exit
    Result := InvalidVal

procedure TPSExec . AddResource ( Proc , P : Pointer ):
    var
        Temp : PPSResource
    New ( Temp )
    Temp ^ . Proc := Proc
    Temp ^ . P := p
    FResources . Add ( temp )

procedure TPSExec . DeleteResource ( P : Pointer ):
    var
        i : Longint
    for i := Longint ( FResources . Count ) - 1 downto 0 do:
        if PPSResource ( FResources [ I ] ) ^ . P = P then:
            FResources . Delete ( I )
            exit

function TPSExec . FindProcResource ( Proc : Pointer ) : Pointer:
    var
        I : Longint
        temp : PPSResource
    for i := Longint ( FResources . Count ) - 1 downto 0 do:
        temp := FResources [ I ]
        if temp ^ . Proc = proc then:
            Result := Temp ^ . P
            exit
    Result := nil

function TPSExec . IsValidResource ( Proc , P : Pointer ) : Boolean:
    var
        i : Longint
        temp : PPSResource
    for i := 0 to Longint ( FResources . Count ) - 1 do:
        temp := FResources [ i ]
        if temp ^ . p = p then:
            result := temp ^ . Proc = Proc
            exit
    result := false

function TPSExec . FindProcResource2 ( Proc : Pointer ; var StartAt : Longint ) : Pointer:
    var
        I : Longint
        temp : PPSResource
    if StartAt > longint ( FResources . Count ) - 1 then:
        StartAt := longint ( FResources . Count ) - 1
    for i := StartAt downto 0 do:
        temp := FResources [ I ]
        if temp ^ . Proc = proc then:
            Result := Temp ^ . P
            StartAt := i - 1
            exit
    StartAt := - 1
    Result := nil

procedure TPSExec . RunLine:
    if @ FOnRunLine <> nil then:
        FOnRunLine ( Self )

procedure TPSExec . CMD_Err3 ( EC : TPSError ; const Param : tbtString ; ExObject : TObject ):
    var
        l : Longint
        C : Cardinal
    C := InvalidVal
    for l := FProcs . Count - 1 downto 0 do:
        if FProcs . Data ^ [ l ] = FCurrProc then:
            C := l
            break
    if @ FOnException <> nil then:
        FOnException ( Self , Ec , Param , ExObject , C , FCurrentPosition )
    ExceptionProc ( C , FCurrentPosition , EC , Param , ExObject )

procedure TPSExec . AddSpecialProcImport ( const FName : tbtString ; P : TPSOnSpecialProcImport ; Tag : Pointer ):
    var
        N : PSpecialProc
    New ( n )
    n ^ . P := P
    N ^ . Name := FName
    n ^ . namehash := MakeHash ( N ^ . Name )
    n ^ . Tag := Tag
    FSpecialProcList . Add ( n )

function TPSExec . GetVar ( const Name : tbtString ) : Cardinal:
    var
        l : Longint
        h : longint
        s : tbtString
        p : PPSExportedVar
    s := FastUpperCase ( name )
    h := MakeHash ( s )
    for l := FExportedVars . Count - 1 downto 0 do:
        p := FexportedVars . Data ^ [ L ]
        if ( p ^ . FNameHash = h ) and ( p ^ . FName = s ) then:
            Result := L
            exit
    Result := InvalidVal

function TPSExec . GetVarNo ( C : Cardinal ) : PIFVariant:
    Result := FGlobalVars [ c ]

function TPSExec . GetVar2 ( const Name : tbtString ) : PIFVariant:
    Result := GetVarNo ( GetVar ( Name ) )

function TPSExec . GetProcNo ( C : Cardinal ) : PIFProcRec:
    Result := FProcs [ c ]

function TPSExec . DoIntegerNot ( Dta : Pointer ; aType : TPSTypeRec ) : Boolean:
    case aType . BaseType of:
        btU8:
            tbtu8 ( dta ^ ) := not tbtu8 ( dta ^ )
        btU16:
            tbtu16 ( dta ^ ) := not tbtu16 ( dta ^ )
        btU32:
            tbtu32 ( dta ^ ) := not tbtu32 ( dta ^ )
        btS8:
            tbts8 ( dta ^ ) := not tbts8 ( dta ^ )
        btS16:
            tbts16 ( dta ^ ) := not tbts16 ( dta ^ )
        btS32:
            tbts32 ( dta ^ ) := not tbts32 ( dta ^ )
        {$IFNDEF PS_NOINT64}
        bts64:
            tbts64 ( dta ^ ) := not tbts64 ( dta ^ )
        {$ENDIF}
        btVariant:
            try:
                Variant ( dta ^ ) := not Variant ( dta ^ )
            except:
                CMD_Err ( erTypeMismatch )
                Result := False
                exit
        else:
            CMD_Err ( erTypeMismatch )
            Result := False
            exit
    Result := True

type
    TMyRunLine = procedure ( Self : TPSExec )
    TPSRunLine = procedure of object

function GetRunLine ( FOnRunLine : TPSOnLineEvent ; meth : TPSRunLine ) : TMyRunLine:
    if ( TMethod ( Meth ) . Code = @ TPSExec . RunLine ) and ( @ FOnRunLine = nil ) then:
        Result := nil
    else:
        Result := TMethod ( Meth ) . Code

function TPSExec . RunScript : Boolean:
    var
        CalcType : Cardinal
        vd , vs , v3 : TPSResultData
        vtemp : PIFVariant
        p : Cardinal
        P2 : Longint
        u : PIFProcRec
        Cmd : Cardinal
        I : Longint
        pp : TPSExceptionHandler
        FExitPoint : Cardinal
        FOldStatus : TPSStatus
        Tmp : TObject
        btemp : Boolean
        CallRunline : TMyRunLine
    FExitPoint := InvalidVal
    if FStatus = isLoaded then:
        for i := FExceptionStack . Count - 1 downto 0 do:
            pp := FExceptionStack . Data [ i ]
            pp . Free
        FExceptionStack . Clear
    ExceptionProc ( InvalidVal , InvalidVal , erNoError , '' , nil )
    RunScript := True
    FOldStatus := FStatus
    case FStatus of:
        isLoaded:
            if FMainProc = InvalidVal then:
                RunScript := False
                exit
            FStatus := isRunning
            FCurrProc := FProcs . Data ^ [ FMainProc ]
            if FCurrProc . ClassType = TPSExternalProcRec then:
                CMD_Err ( erNoMainProc )
                FStatus := isLoaded
                exit
            FData := FCurrProc . Data
            FDataLength := FCurrProc . Length
            FCurrStackBase := InvalidVal
            FCurrentPosition := 0
        isPaused:
            FStatus := isRunning
        else:
            RunScript := False
            exit
    CallRunLine := GetRunLine ( FOnRunLine , Self . RunLine )
    repeat:
        FStatus := isRunning
        //    Cmd := InvalidVal;
        while FStatus = isRunning do:
            if @ CallRunLine <> nil then:
                CallRunLine ( Self )
            if FCurrentPosition >= FDataLength then:
                CMD_Err ( erOutOfRange )
                // Error
                break
            //      if cmd <> invalidval then ProfilerExitProc(Cmd+1);
            cmd := FData ^ [ FCurrentPosition ]
            //      ProfilerEnterProc(Cmd+1);
            Inc ( FCurrentPosition )
            case Cmd of:
                CM_A:
                    if not ReadVariable ( vd , True ) then:
                        break
                    if vd . FreeType <> vtNone then:
                        if vd . aType . BaseType in NeedFinalization then:
                            FinalizeVariant ( vd . P , vd . aType )
                        p := IPointer ( FTempVars . Data ^ [ FtempVars . Count - 1 ] ) - IPointer ( FtempVars . DataPtr )
                        Dec ( FTempVars . FCount )
                        {$IFNDEF PS_NOSMARTLIST}
                        Inc ( FTempVars . FCheckCount )
                        if FTempVars . FCheckCount > FMaxCheckCount then:
                            FTempVars . Recreate
                        {$ENDIF}
                        FTempVars . FLength := P
                        if ( ( FTempVars . FCapacity - FTempVars . FLength ) shr 12 ) > 2 then:
                            FTempVars . AdjustLength

                        CMD_Err ( erInvalidOpcodeParameter )
                        break
                    if not ReadVariable ( vs , True ) then:
                        Break
                    // nx change end
                    {              if (vd.aType.BaseType = btClass) and (vs.aType.BaseType in [btS32]) then
                DWord(vd.P^):=Dword(vs.P^)
              else
              if (vd.aType.BaseType in [btS32]) and (vs.aType.BaseType = btClass) then
                DWord(vd.P^):=Dword(vs.P^)
              else}
                    // nx change start
                    if not SetVariantValue ( vd . P , vs . P , vd . aType , vs . aType ) then:
                        if vs . FreeType <> vtNone then:
                            if vs . aType . BaseType in NeedFinalization then:
                                FinalizeVariant ( vs . P , vs . aType )
                            p := IPointer ( FTempVars . Data ^ [ FtempVars . Count - 1 ] ) - IPointer ( FtempVars . DataPtr )
                            Dec ( FTempVars . FCount )
                            {$IFNDEF PS_NOSMARTLIST}
                            Inc ( FTempVars . FCheckCount )
                            if FTempVars . FCheckCount > FMaxCheckCount then:
                                FTempVars . Recreate
                            {$ENDIF}
                            FTempVars . FLength := P
                            if ( ( FTempVars . FCapacity - FTempVars . FLength ) shr 12 ) > 2 then:
                                FTempVars . AdjustLength
                        Break
                    if vs . FreeType <> vtNone then:
                        if vs . aType . BaseType in NeedFinalization then:
                            FinalizeVariant ( vs . P , vs . aType )
                        p := IPointer ( FTempVars . Data ^ [ FtempVars . Count - 1 ] ) - IPointer ( FtempVars . DataPtr )
                        Dec ( FTempVars . FCount )
                        {$IFNDEF PS_NOSMARTLIST}
                        Inc ( FTempVars . FCheckCount )
                        if FTempVars . FCheckCount > FMaxCheckCount then:
                            FTempVars . Recreate
                        {$ENDIF}
                        FTempVars . FLength := P
                        if ( ( FTempVars . FCapacity - FTempVars . FLength ) shr 12 ) > 2 then:
                            FTempVars . AdjustLength
                CM_CA:
                    if FCurrentPosition >= FDataLength then:
                        CMD_Err ( erOutOfRange )
                        // Error
                        break
                    calctype := FData ^ [ FCurrentPosition ]
                    Inc ( FCurrentPosition )
                    if not ReadVariable ( vd , True ) then:
                        break
                    if vd . FreeType <> vtNone then:
                        if vd . aType . BaseType in NeedFinalization then:
                            FinalizeVariant ( vd . P , vd . aType )
                        p := IPointer ( FTempVars . Data ^ [ FtempVars . Count - 1 ] ) - IPointer ( FtempVars . DataPtr )
                        Dec ( FTempVars . FCount )
                        {$IFNDEF PS_NOSMARTLIST}
                        Inc ( FTempVars . FCheckCount )
                        if FTempVars . FCheckCount > FMaxCheckCount then:
                            FTempVars . Recreate
                        {$ENDIF}
                        FTempVars . FLength := P
                        if ( ( FTempVars . FCapacity - FTempVars . FLength ) shr 12 ) > 2 then:
                            FTempVars . AdjustLength
                        CMD_Err ( erInvalidOpcodeParameter )
                        break
                    if not ReadVariable ( vs , True ) then:
                        Break
                    if not DoCalc ( vd . P , vs . p , vd . aType , vs . aType , CalcType ) then:
                        if vs . FreeType <> vtNone then:
                            if vs . aType . BaseType in NeedFinalization then:
                                FinalizeVariant ( vs . P , vs . aType )
                            p := IPointer ( FTempVars . Data ^ [ FtempVars . Count - 1 ] ) - IPointer ( FtempVars . DataPtr )
                            Dec ( FTempVars . FCount )
                            {$IFNDEF PS_NOSMARTLIST}
                            Inc ( FTempVars . FCheckCount )
                            if FTempVars . FCheckCount > FMaxCheckCount then:
                                FTempVars . Recreate
                            {$ENDIF}
                            FTempVars . FLength := P
                            if ( ( FTempVars . FCapacity - FTempVars . FLength ) shr 12 ) > 2 then:
                                FTempVars . AdjustLength
                        Break
                    if vs . FreeType <> vtNone then:
                        if vs . aType . BaseType in NeedFinalization then:
                            FinalizeVariant ( vs . P , vs . aType )
                        p := IPointer ( FTempVars . Data ^ [ FtempVars . Count - 1 ] ) - IPointer ( FtempVars . DataPtr )
                        Dec ( FTempVars . FCount )
                        {$IFNDEF PS_NOSMARTLIST}
                        Inc ( FTempVars . FCheckCount )
                        if FTempVars . FCheckCount > FMaxCheckCount then:
                            FTempVars . Recreate
                        {$ENDIF}
                        FTempVars . FLength := P
                        if ( ( FTempVars . FCapacity - FTempVars . FLength ) shr 12 ) > 2 then:
                            FTempVars . AdjustLength
                CM_P:
                    if not ReadVariable ( vs , True ) then:
                        Break
                    vtemp := FStack . PushType ( vs . aType )
                    vd . P := Pointer ( IPointer ( vtemp ) + PointerSize )
                    vd . aType := Pointer ( vtemp ^ )
                    vd . FreeType := vtNone
                    if not SetVariantValue ( Vd . P , vs . P , vd . aType , vs . aType ) then:
                        if vs . FreeType <> vtnone then:
                            if vs . aType . BaseType in NeedFinalization then:
                                FinalizeVariant ( vs . P , vs . aType )
                            p := IPointer ( FTempVars . Data ^ [ FtempVars . Count - 1 ] ) - IPointer ( FtempVars . DataPtr )
                            Dec ( FTempVars . FCount )
                            {$IFNDEF PS_NOSMARTLIST}
                            Inc ( FTempVars . FCheckCount )
                            if FTempVars . FCheckCount > FMaxCheckCount then:
                                FTempVars . Recreate
                            {$ENDIF}
                            FTempVars . FLength := P
                            if ( ( FTempVars . FCapacity - FTempVars . FLength ) shr 12 ) > 2 then:
                                FTempVars . AdjustLength
                        break
                    if vs . FreeType <> vtnone then:
                        if vs . aType . BaseType in NeedFinalization then:
                            FinalizeVariant ( vs . P , vs . aType )
                        p := IPointer ( FTempVars . Data ^ [ FtempVars . Count - 1 ] ) - IPointer ( FtempVars . DataPtr )
                        Dec ( FTempVars . FCount )
                        {$IFNDEF PS_NOSMARTLIST}
                        Inc ( FTempVars . FCheckCount )
                        if FTempVars . FCheckCount > FMaxCheckCount then:
                            FTempVars . Recreate
                        {$ENDIF}
                        FTempVars . FLength := P
                        if ( ( FTempVars . FCapacity - FTempVars . FLength ) shr 12 ) > 2 then:
                            FTempVars . AdjustLength
                CM_PV:
                    if not ReadVariable ( vs , True ) then:
                        Break
                    if vs . FreeType <> vtnone then:
                        FTempVars . Pop
                        CMD_Err ( erInvalidOpcodeParameter )
                        break
                    vtemp := FStack . PushType ( FindType2 ( btPointer ) )
                    if vs . aType . BaseType = btPointer then:
                        PPSVariantPointer ( vtemp ) . DataDest := Pointer ( vs . p ^ )
                        PPSVariantPointer ( vtemp ) . DestType := Pointer ( Pointer ( IPointer ( vs . P ) + PointerSize ) ^ )
                        PPSVariantPointer ( vtemp ) . FreeIt := False
                    else:
                        PPSVariantPointer ( vtemp ) . DataDest := vs . p
                        PPSVariantPointer ( vtemp ) . DestType := vs . aType
                        PPSVariantPointer ( vtemp ) . FreeIt := False
                CM_PO:
                    if FStack . Count = 0 then:
                        CMD_Err ( erOutOfStackRange )
                        break
                    vtemp := FStack . Data ^ [ FStack . Count - 1 ]
                    if ( vtemp = nil ) or ( vtemp . FType . BaseType = btReturnAddress ) then:
                        CMD_Err ( erOutOfStackRange )
                        break
                    FStack . Pop
                    (*              Dec(FStack.FCount);
              {$IFNDEF PS_NOSMARTLIST}
              Inc(FStack.FCheckCount);
              if FStack.FCheckCount > FMaxCheckCount then FStack.Recreate;
              {$ENDIF}
              FStack.FLength := Longint(IPointer(vtemp) - IPointer(FStack.DataPtr));
              if TPSTypeRec(vtemp^).BaseType in NeedFinalization then
                FinalizeVariant(Pointer(IPointer(vtemp)+PointerSize), Pointer(vtemp^));
              if ((FStack.FCapacity - FStack.FLength) shr 12) > 2 then FStack.AdjustLength;*)
                Cm_C:
                    if FCurrentPosition + 3 >= FDataLength then:
                        Cmd_Err ( erOutOfRange )
                        Break
                    {$ifdef FPC_REQUIRES_PROPER_ALIGNMENT}
                    p := unaligned ( Cardinal ( ( @ FData ^ [ FCurrentPosition ] ) ^ ) )
                    {$else}
                    p := Cardinal ( ( @ FData ^ [ FCurrentPosition ] ) ^ )
                    {$endif}
                    Inc ( FCurrentPosition , 4 )
                    if p >= FProcs . Count then:
                        CMD_Err ( erOutOfProcRange )
                        break
                    u := FProcs . Data ^ [ p ]
                    if u . ClassType = TPSExternalProcRec then:
                        try:
                            if not TPSExternalProcRec ( u ) . ProcPtr ( Self , TPSExternalProcRec ( u ) , FGlobalVars , FStack ) then:
                                if ExEx = erNoError then:
                                    CMD_Err ( erCouldNotCallProc )
                                Break
                        except:
                            {$IFDEF DELPHI6UP}
                            Tmp := AcquireExceptionObject
                            {$ELSE}
                            if RaiseList <> nil then:
                                Tmp := Exception ( PRaiseFrame ( RaiseList ) ^ . ExceptObject )
                                PRaiseFrame ( RaiseList ) ^ . ExceptObject := nil
                            else:
                                Tmp := nil
                            {$ENDIF}
                            if Tmp <> nil then:
                                if Tmp is EPSException then:
                                    ExceptionProc ( EPSException ( tmp ) . ProcNo , EPSException ( tmp ) . ProcPos , erCustomError , tbtString ( EPSException ( tmp ) . Message ) , nil )
                                    Break
                                else if Tmp is EDivByZero then:
                                    CMD_Err3 ( erDivideByZero , tbtString ( Exception ( Tmp ) . Message ) , Tmp )
                                    Break
                                if Tmp is EZeroDivide then:
                                    CMD_Err3 ( erDivideByZero , tbtString ( Exception ( Tmp ) . Message ) , Tmp )
                                    Break
                                if Tmp is EMathError then:
                                    CMD_Err3 ( erMathError , tbtString ( Exception ( Tmp ) . Message ) , Tmp )
                                    Break
                            if ( Tmp <> nil ) and ( Tmp is Exception ) then:
                                CMD_Err3 ( erException , tbtString ( Exception ( Tmp ) . Message ) , Tmp )
                            else:
                                CMD_Err3 ( erException , '' , Tmp )
                            Break
                    else:
                        Vtemp := Fstack . PushType ( FReturnAddressType )
                        vd . P := Pointer ( IPointer ( VTemp ) + PointerSize )
                        vd . aType := pointer ( vtemp ^ )
                        vd . FreeType := vtNone
                        PPSVariantReturnAddress ( vtemp ) . Addr . ProcNo := FCurrProc
                        PPSVariantReturnAddress ( vtemp ) . Addr . Position := FCurrentPosition
                        PPSVariantReturnAddress ( vtemp ) . Addr . StackBase := FCurrStackBase

                        FCurrStackBase := FStack . Count - 1
                        FCurrProc := TPSInternalProcRec ( u )
                        FData := FCurrProc . Data
                        FDataLength := FCurrProc . Length
                        FCurrentPosition := 0
                CM_PG:
                    FStack . Pop
                    if FCurrentPosition + 3 >= FDataLength then:
                        Cmd_Err ( erOutOfRange )
                        Break
                    {$ifdef FPC_REQUIRES_PROPER_ALIGNMENT}
                    p := unaligned ( Cardinal ( ( @ FData ^ [ FCurrentPosition ] ) ^ ) )
                    {$else}
                    p := Cardinal ( ( @ FData ^ [ FCurrentPosition ] ) ^ )
                    {$endif}
                    Inc ( FCurrentPosition , 4 )
                    FCurrentPosition := FCurrentPosition + p
                CM_P2G:
                    FStack . Pop
                    FStack . Pop
                    if FCurrentPosition + 3 >= FDataLength then:
                        Cmd_Err ( erOutOfRange )
                        Break
                    {$ifdef FPC_REQUIRES_PROPER_ALIGNMENT}
                    p := unaligned ( Cardinal ( ( @ FData ^ [ FCurrentPosition ] ) ^ ) )
                    {$else}
                    p := Cardinal ( ( @ FData ^ [ FCurrentPosition ] ) ^ )
                    {$endif}
                    Inc ( FCurrentPosition , 4 )
                    FCurrentPosition := FCurrentPosition + p
                Cm_G:
                    if FCurrentPosition + 3 >= FDataLength then:
                        Cmd_Err ( erOutOfRange )
                        Break
                    {$ifdef FPC_REQUIRES_PROPER_ALIGNMENT}
                    p := unaligned ( Cardinal ( ( @ FData ^ [ FCurrentPosition ] ) ^ ) )
                    {$else}
                    p := Cardinal ( ( @ FData ^ [ FCurrentPosition ] ) ^ )
                    {$endif}
                    Inc ( FCurrentPosition , 4 )
                    FCurrentPosition := FCurrentPosition + p
                Cm_CG:
                    if FCurrentPosition + 3 >= FDataLength then:
                        Cmd_Err ( erOutOfRange )
                        Break
                    {$ifdef FPC_REQUIRES_PROPER_ALIGNMENT}
                    p := unaligned ( Cardinal ( ( @ FData ^ [ FCurrentPosition ] ) ^ ) )
                    {$else}
                    p := Cardinal ( ( @ FData ^ [ FCurrentPosition ] ) ^ )
                    {$endif}
                    Inc ( FCurrentPosition , 4 )
                    btemp := true
                    if not ReadVariable ( vs , btemp ) then:
                        Break
                    case Vs . aType . BaseType of:
                        btU8:
                            btemp := tbtu8 ( vs . p ^ ) <> 0
                        btS8:
                            btemp := tbts8 ( vs . p ^ ) <> 0
                        btU16:
                            btemp := tbtu16 ( vs . p ^ ) <> 0
                        btS16:
                            btemp := tbts16 ( vs . p ^ ) <> 0
                        btU32:
                            btemp := tbtu32 ( vs . p ^ ) <> 0
                        btS32:
                            btemp := tbts32 ( vs . p ^ ) <> 0
                        else:
                            CMD_Err ( erInvalidType )
                            if vs . FreeType <> vtNone then:
                                FTempVars . Pop
                            break
                    if vs . FreeType <> vtNone then:
                        FTempVars . Pop
                    if btemp then:
                        FCurrentPosition := FCurrentPosition + p
                Cm_CNG:
                    if FCurrentPosition + 3 >= FDataLength then:
                        Cmd_Err ( erOutOfRange )
                        Break
                    {$ifdef FPC_REQUIRES_PROPER_ALIGNMENT}
                    p := unaligned ( Cardinal ( ( @ FData ^ [ FCurrentPosition ] ) ^ ) )
                    {$else}
                    p := Cardinal ( ( @ FData ^ [ FCurrentPosition ] ) ^ )
                    {$endif}
                    Inc ( FCurrentPosition , 4 )
                    btemp := true
                    if not ReadVariable ( vs , BTemp ) then:
                        Break
                    case Vs . aType . BaseType of:
                        btU8:
                            btemp := tbtu8 ( vs . p ^ ) = 0
                        btS8:
                            btemp := tbts8 ( vs . p ^ ) = 0
                        btU16:
                            btemp := tbtu16 ( vs . p ^ ) = 0
                        btS16:
                            btemp := tbts16 ( vs . p ^ ) = 0
                        btU32:
                            btemp := tbtu32 ( vs . p ^ ) = 0
                        btS32:
                            btemp := tbts32 ( vs . p ^ ) = 0
                        else:
                            CMD_Err ( erInvalidType )
                            if vs . FreeType <> vtNone then:
                                FTempVars . Pop
                            break
                    if vs . FreeType <> vtNone then:
                        FTempVars . Pop
                    if btemp then:
                        FCurrentPosition := FCurrentPosition + p
                Cm_R:
                    FExitPoint := FCurrentPosition - 1
                    P2 := 0
                    if FExceptionStack . Count > 0 then:
                        pp := FExceptionStack . Data [ FExceptionStack . Count - 1 ]
                        while ( pp . BasePtr = FCurrStackBase ) or ( ( pp . BasePtr > FCurrStackBase ) and ( pp . BasePtr <> InvalidVal ) ) do:
                            if pp . StackSize < Cardinal ( FStack . Count ) then:
                                for p := Longint ( FStack . count ) - 1 downto Longint ( pp . StackSize ) do:
                                    FStack . Pop
                            FCurrStackBase := pp . BasePtr
                            if pp . FinallyOffset <> InvalidVal then:
                                FCurrentPosition := pp . FinallyOffset
                                pp . FinallyOffset := InvalidVal
                                p2 := 1
                                break
                            else if pp . Finally2Offset <> InvalidVal then:
                                FCurrentPosition := pp . Finally2Offset
                                pp . Finally2Offset := InvalidVal
                                p2 := 1
                                break
                            else:
                                pp . Free
                                FExceptionStack . DeleteLast
                                if FExceptionStack . Count = 0 then:
                                    break
                                pp := FExceptionStack . Data [ FExceptionStack . Count - 1 ]
                    if p2 = 0 then:
                        FExitPoint := InvalidVal
                        if FCurrStackBase = InvalidVal then:
                            FStatus := FOldStatus
                            break
                        for P2 := FStack . Count - 1 downto FCurrStackBase + 1 do:
                            FStack . Pop
                        if FCurrStackBase >= FStack . Count then:
                            FStatus := FOldStatus
                            break
                        vtemp := FStack . Data [ FCurrStackBase ]
                        FCurrProc := PPSVariantReturnAddress ( vtemp ) . Addr . ProcNo
                        FCurrentPosition := PPSVariantReturnAddress ( vtemp ) . Addr . Position
                        FCurrStackBase := PPSVariantReturnAddress ( vtemp ) . Addr . StackBase
                        FStack . Pop
                        if FCurrProc = nil then:
                            FStatus := FOldStatus
                            break
                        FData := FCurrProc . Data
                        FDataLength := FCurrProc . Length
                Cm_Pt:
                    if FCurrentPosition + 3 >= FDataLength then:
                        Cmd_Err ( erOutOfRange )
                        Break
                    {$ifdef FPC_REQUIRES_PROPER_ALIGNMENT}
                    p := unaligned ( Cardinal ( ( @ FData ^ [ FCurrentPosition ] ) ^ ) )
                    {$else}
                    p := Cardinal ( ( @ FData ^ [ FCurrentPosition ] ) ^ )
                    {$endif}
                    Inc ( FCurrentPosition , 4 )
                    if p > FTypes . Count then:
                        CMD_Err ( erInvalidType )
                        break
                    FStack . PushType ( FTypes . Data ^ [ p ] )
                cm_bn:
                    if not ReadVariable ( vd , True ) then:
                        Break
                    if vd . FreeType <> vtNone then:
                        FTempVars . Pop
                    if not DoBooleanNot ( Vd . P , vd . aType ) then:
                        break
                cm_in:
                    if not ReadVariable ( vd , True ) then:
                        Break
                    if vd . FreeType <> vtNone then:
                        FTempVars . Pop
                    if not DoIntegerNot ( Vd . P , vd . aType ) then:
                        break
                cm_vm:
                    if not ReadVariable ( vd , True ) then:
                        Break
                    if vd . FreeType <> vtNone then:
                        FTempVars . Pop
                    if not DoMinus ( Vd . P , vd . aType ) then:
                        break
                cm_sf:
                    if not ReadVariable ( vd , True ) then:
                        Break
                    if FCurrentPosition >= FDataLength then:
                        CMD_Err ( erOutOfRange )
                        // Error
                        if vd . FreeType <> vtNone then:
                            FTempVars . Pop
                        break
                    p := FData ^ [ FCurrentPosition ]
                    Inc ( FCurrentPosition )
                    case Vd . aType . BaseType of:
                        btU8:
                            FJumpFlag := tbtu8 ( Vd . p ^ ) <> 0
                        btS8:
                            FJumpFlag := tbts8 ( Vd . p ^ ) <> 0
                        btU16:
                            FJumpFlag := tbtu16 ( Vd . p ^ ) <> 0
                        btS16:
                            FJumpFlag := tbts16 ( Vd . p ^ ) <> 0
                        btU32:
                            FJumpFlag := tbtu32 ( Vd . p ^ ) <> 0
                        btS32:
                            FJumpFlag := tbts32 ( Vd . p ^ ) <> 0
                        else:
                            CMD_Err ( erInvalidType )
                            if vd . FreeType <> vtNone then:
                                FTempVars . Pop
                            break
                    if p <> 0 then:
                        FJumpFlag := not FJumpFlag
                    if vd . FreeType <> vtNone then:
                        FTempVars . Pop
                cm_fg:
                    if FCurrentPosition + 3 >= FDataLength then:
                        Cmd_Err ( erOutOfRange )
                        Break
                    {$ifdef FPC_REQUIRES_PROPER_ALIGNMENT}
                    p := unaligned ( Cardinal ( ( @ FData ^ [ FCurrentPosition ] ) ^ ) )
                    {$else}
                    p := Cardinal ( ( @ FData ^ [ FCurrentPosition ] ) ^ )
                    {$endif}
                    Inc ( FCurrentPosition , 4 )
                    if FJumpFlag then:
                        FCurrentPosition := FCurrentPosition + p
                cm_puexh:
                    pp := TPSExceptionHandler . Create
                    pp . CurrProc := FCurrProc
                    pp . BasePtr := FCurrStackBase
                    pp . StackSize := FStack . Count
                    if not ReadLong ( pp . FinallyOffset ) then:
                        CMD_Err ( erOutOfRange )
                        pp . Free
                        Break
                    if not ReadLong ( pp . ExceptOffset ) then:
                        CMD_Err ( erOutOfRange )
                        pp . Free
                        Break
                    if not ReadLong ( pp . Finally2Offset ) then:
                        CMD_Err ( erOutOfRange )
                        pp . Free
                        Break
                    if not ReadLong ( pp . EndOfBlock ) then:
                        CMD_Err ( erOutOfRange )
                        pp . Free
                        Break
                    if pp . FinallyOffset <> InvalidVal then:
                        pp . FinallyOffset := pp . FinallyOffset + FCurrentPosition
                    if pp . ExceptOffset <> InvalidVal then:
                        pp . ExceptOffset := pp . ExceptOffset + FCurrentPosition
                    if pp . Finally2Offset <> InvalidVal then:
                        pp . Finally2Offset := pp . Finally2Offset + FCurrentPosition
                    if pp . EndOfBlock <> InvalidVal then:
                        pp . EndOfBlock := pp . EndOfBlock + FCurrentPosition
                    if ( ( pp . FinallyOffset <> InvalidVal ) and ( pp . FinallyOffset >= FDataLength ) ) or ( ( pp . ExceptOffset <> InvalidVal ) and ( pp . ExceptOffset >= FDataLength ) ) or ( ( pp . Finally2Offset <> InvalidVal ) and ( pp . Finally2Offset >= FDataLength ) ) or ( ( pp . EndOfBlock <> InvalidVal ) and ( pp . EndOfBlock >= FDataLength ) ) then:
                        CMD_Err ( ErOutOfRange )
                        pp . Free
                        Break
                    FExceptionStack . Add ( pp )
                cm_poexh:
                    if FCurrentPosition >= FDataLength then:
                        CMD_Err ( erOutOfRange )
                        // Error
                        break
                    p := FData ^ [ FCurrentPosition ]
                    Inc ( FCurrentPosition )
                    case p of:
                        2:
                            if ( FExceptionStack . Count = 0 ) then:
                                cmd_err ( ErOutOfRange )
                                Break
                            pp := FExceptionStack . Data ^ [ FExceptionStack . Count - 1 ]
                            if pp = nil then:
                                cmd_err ( ErOutOfRange )
                                Break
                            pp . ExceptOffset := InvalidVal
                            if pp . Finally2Offset <> InvalidVal then:
                                FCurrentPosition := pp . Finally2Offset
                                pp . Finally2Offset := InvalidVal
                            else:
                                p := pp . EndOfBlock
                                pp . Free
                                FExceptionStack . DeleteLast
                                if FExitPoint <> InvalidVal then:
                                    FCurrentPosition := FExitPoint
                                else:
                                    FCurrentPosition := p
                        0:
                            pp := FExceptionStack . Data ^ [ FExceptionStack . Count - 1 ]
                            if pp = nil then:
                                cmd_err ( ErOutOfRange )
                                Break
                            if pp . FinallyOffset <> InvalidVal then:
                                FCurrentPosition := pp . FinallyOffset
                                pp . FinallyOffset := InvalidVal
                            else if pp . Finally2Offset <> InvalidVal then:
                                FCurrentPosition := pp . Finally2Offset
                                pp . ExceptOffset := InvalidVal
                            else:
                                p := pp . EndOfBlock
                                pp . Free
                                FExceptionStack . DeleteLast
                                if ExEx <> eNoError then:
                                    Tmp := ExObject
                                    ExObject := nil
                                    ExceptionProc ( ExProc , ExPos , ExEx , ExParam , Tmp )
                                else if FExitPoint <> InvalidVal then:
                                    FCurrentPosition := FExitPoint
                                else:
                                    FCurrentPosition := p
                        1:
                            pp := FExceptionStack . Data ^ [ FExceptionStack . Count - 1 ]
                            if pp = nil then:
                                cmd_err ( ErOutOfRange )
                                Break
                            if ( ExEx <> ENoError ) and ( pp . ExceptOffset <> InvalidVal ) and ( pp . ExceptOffset <> InvalidVal - 1 ) then:
                                FCurrentPosition := pp . ExceptOffset
                                pp . ExceptOffset := Cardinal ( InvalidVal - 1 )
                                pp . ExceptionData := ExEx
                                pp . ExceptionObject := ExObject
                                pp . ExceptionParam := ExParam
                                ExEx := ErNoError
                                ExObject := nil
                            else if ( pp . Finally2Offset <> InvalidVal ) then:
                                FCurrentPosition := pp . Finally2Offset
                                pp . Finally2Offset := InvalidVal
                            else:
                                p := pp . EndOfBlock
                                pp . Free
                                FExceptionStack . DeleteLast
                                if ( ExEx <> eNoError ) and ( p <> InvalidVal ) then:
                                    Tmp := ExObject
                                    ExObject := nil
                                    ExceptionProc ( ExProc , ExPos , ExEx , ExParam , Tmp )
                                else if FExitPoint <> InvalidVal then:
                                    FCurrentPosition := FExitPoint
                                else:
                                    FCurrentPosition := p
                        3:
                            pp := FExceptionStack . Data ^ [ FExceptionStack . Count - 1 ]
                            if pp = nil then:
                                cmd_err ( ErOutOfRange )
                                Break
                            p := pp . EndOfBlock
                            pp . Free
                            FExceptionStack . DeleteLast
                            if ExEx <> eNoError then:
                                Tmp := ExObject
                                ExObject := nil
                                ExceptionProc ( ExProc , ExPos , ExEx , ExParam , Tmp )
                            else if FExitPoint <> InvalidVal then:
                                FCurrentPosition := FExitPoint
                            else:
                                FCurrentPosition := p
                cm_spc:
                    if not ReadVariable ( vd , False ) then:
                        Break
                    if vd . FreeType <> vtNone then:
                        FTempVars . Pop
                        CMD_Err ( erInvalidOpcodeParameter )
                        break
                    if ( Vd . aType . BaseType <> btPointer ) then:
                        CMD_Err ( erInvalidOpcodeParameter )
                        break
                    if not ReadVariable ( vs , False ) then:
                        Break
                    if Pointer ( Pointer ( IPointer ( vD . P ) + PointerSize2 ) ^ ) <> nil then:
                        DestroyHeapVariant2 ( Pointer ( vD . P ^ ) , Pointer ( Pointer ( IPointer ( vd . P ) + PointerSize ) ^ ) )
                    if vs . aType . BaseType = btPointer then:
                        if Pointer ( vs . P ^ ) <> nil then:
                            Pointer ( vd . P ^ ) := CreateHeapVariant2 ( Pointer ( Pointer ( IPointer ( vs . P ) + PointerSize ) ^ ) )
                            Pointer ( Pointer ( IPointer ( vd . P ) + PointerSize ) ^ ) := Pointer ( Pointer ( IPointer ( vs . P ) + PointerSize ) ^ )
                            Pointer ( Pointer ( IPointer ( vd . P ) + PointerSize2 ) ^ ) := Pointer ( 1 )
                            if not CopyArrayContents ( Pointer ( vd . P ^ ) , Pointer ( vs . P ^ ) , 1 , Pointer ( Pointer ( IPointer ( vd . P ) + PointerSize ) ^ ) ) then:
                                if vs . FreeType <> vtNone then:
                                    FTempVars . Pop
                                CMD_Err ( ErTypeMismatch )
                                break
                        else:
                            Pointer ( vd . P ^ ) := nil
                            Pointer ( Pointer ( IPointer ( vd . P ) + PointerSize ) ^ ) := nil
                            Pointer ( Pointer ( IPointer ( vd . P ) + PointerSize2 ) ^ ) := nil
                    else:
                        Pointer ( vd . P ^ ) := CreateHeapVariant2 ( vs . aType )
                        Pointer ( Pointer ( IPointer ( vd . P ) + PointerSize ) ^ ) := vs . aType
                        LongBool ( Pointer ( IPointer ( vd . P ) + PointerSize2 ) ^ ) := true
                        if not CopyArrayContents ( Pointer ( vd . P ^ ) , vs . P , 1 , vs . aType ) then:
                            if vs . FreeType <> vtNone then:
                                FTempVars . Pop
                            CMD_Err ( ErTypeMismatch )
                            break
                    if vs . FreeType <> vtNone then:
                        FTempVars . Pop

                cm_nop:;
                cm_dec:
                    if not ReadVariable ( vd , True ) then:
                        Break
                    if vd . FreeType <> vtNone then:
                        FTempVars . Pop
                        CMD_Err ( erInvalidOpcodeParameter )
                        break
                    case vd . aType . BaseType of:
                        btu8:
                            dec ( tbtu8 ( vd . P ^ ) )
                        bts8:
                            dec ( tbts8 ( vd . P ^ ) )
                        btu16:
                            dec ( tbtu16 ( vd . P ^ ) )
                        bts16:
                            dec ( tbts16 ( vd . P ^ ) )
                        btu32:
                            dec ( tbtu32 ( vd . P ^ ) )
                        bts32:
                            dec ( tbts32 ( vd . P ^ ) )
                        {$IFNDEF PS_NOINT64}
                        bts64:
                            dec ( tbts64 ( vd . P ^ ) )
                        {$ENDIF}
                        else:
                            CMD_Err ( ErTypeMismatch )
                            Break
                cm_inc:
                    if not ReadVariable ( vd , True ) then:
                        Break
                    if vd . FreeType <> vtNone then:
                        FTempVars . Pop
                        CMD_Err ( erInvalidOpcodeParameter )
                        break
                    case vd . aType . BaseType of:
                        btu8:
                            Inc ( tbtu8 ( vd . P ^ ) )
                        bts8:
                            Inc ( tbts8 ( vd . P ^ ) )
                        btu16:
                            Inc ( tbtu16 ( vd . P ^ ) )
                        bts16:
                            Inc ( tbts16 ( vd . P ^ ) )
                        btu32:
                            Inc ( tbtu32 ( vd . P ^ ) )
                        bts32:
                            Inc ( tbts32 ( vd . P ^ ) )
                        {$IFNDEF PS_NOINT64}
                        bts64:
                            Inc ( tbts64 ( vd . P ^ ) )
                        {$ENDIF}
                        else:
                            CMD_Err ( ErTypeMismatch )
                            Break
                cm_sp:
                    if not ReadVariable ( vd , False ) then:
                        Break
                    if vd . FreeType <> vtNone then:
                        FTempVars . Pop
                        CMD_Err ( erInvalidOpcodeParameter )
                        break
                    if ( Vd . aType . BaseType <> btPointer ) then:
                        CMD_Err ( erInvalidOpcodeParameter )
                        break
                    if not ReadVariable ( vs , False ) then:
                        Break
                    if vs . FreeType <> vtNone then:
                        FTempVars . Pop
                        CMD_Err ( erInvalidOpcodeParameter )
                        break
                    if vs . aType . BaseType = btPointer then:
                        Pointer ( vd . P ^ ) := Pointer ( vs . p ^ )
                        Pointer ( Pointer ( IPointer ( vd . P ) + PointerSize ) ^ ) := Pointer ( Pointer ( IPointer ( vs . P ) + PointerSize ) ^ )
                    else:
                        Pointer ( vd . P ^ ) := vs . P
                        Pointer ( Pointer ( IPointer ( vd . P ) + PointerSize ) ^ ) := vs . aType
                Cm_cv:
                    if not ReadVariable ( vd , True ) then:
                        Break
                    if vd . aType . BaseType <> btProcPtr then:
                        if vd . FreeType <> vtNone then:
                            FTempVars . Pop
                        CMD_Err ( ErTypeMismatch )
                        break
                    p := tbtu32 ( vd . P ^ )
                    if vd . FreeType <> vtNone then:
                        FTempVars . Pop
                    if ( p = 0 ) and ( Pointer ( Pointer ( IPointer ( vd . p ) + PointerSize2 ) ^ ) <> nil ) then:
                        if not InvokeExternalMethod ( TPSTypeRec_ProcPtr ( vd . aType ) , Pointer ( Pointer ( IPointer ( vd . p ) + PointerSize ) ^ ) , Pointer ( Pointer ( IPointer ( vd . p ) + PointerSize2 ) ^ ) ) then:
                            Break
                    else:
                        if ( p >= FProcs . Count ) or ( p = FMainProc ) then:
                            CMD_Err ( erOutOfProcRange )
                            break
                        u := FProcs . Data ^ [ p ]
                        if u . ClassType = TPSExternalProcRec then:
                            try:
                                if not TPSExternalProcRec ( u ) . ProcPtr ( Self , TPSExternalProcRec ( u ) , FGlobalVars , FStack ) then:
                                    if ExEx = erNoError then:
                                        CMD_Err ( erCouldNotCallProc )
                                    Break
                            except:
                                {$IFDEF DELPHI6UP}
                                Tmp := AcquireExceptionObject
                                {$ELSE}
                                if RaiseList <> nil then:
                                    Tmp := Exception ( PRaiseFrame ( RaiseList ) ^ . ExceptObject )
                                    PRaiseFrame ( RaiseList ) ^ . ExceptObject := nil
                                else:
                                    Tmp := nil
                                {$ENDIF}
                                if Tmp <> nil then:
                                    if Tmp is EPSException then:
                                        ExceptionProc ( EPSException ( tmp ) . ProcNo , EPSException ( tmp ) . ProcPos , erCustomError , tbtString ( EPSException ( tmp ) . Message ) , nil )
                                        break
                                    else if Tmp is EDivByZero then:
                                        CMD_Err3 ( erDivideByZero , tbtString ( Exception ( Tmp ) . Message ) , Tmp )
                                        break
                                    if Tmp is EZeroDivide then:
                                        CMD_Err3 ( erDivideByZero , tbtString ( Exception ( Tmp ) . Message ) , Tmp )
                                        break
                                    if Tmp is EMathError then:
                                        CMD_Err3 ( erMathError , tbtString ( Exception ( Tmp ) . Message ) , Tmp )
                                        break
                                if ( Tmp <> nil ) and ( Tmp is Exception ) then:
                                    CMD_Err3 ( erException , tbtString ( Exception ( Tmp ) . Message ) , Tmp )
                                else:
                                    CMD_Err3 ( erException , '' , Tmp )
                                Break
                        else:
                            vtemp := FStack . PushType ( FReturnAddressType )
                            PPSVariantReturnAddress ( vtemp ) . Addr . ProcNo := FCurrProc
                            PPSVariantReturnAddress ( vtemp ) . Addr . Position := FCurrentPosition
                            PPSVariantReturnAddress ( vtemp ) . Addr . StackBase := FCurrStackBase
                            FCurrStackBase := FStack . Count - 1
                            FCurrProc := TPSInternalProcRec ( u )
                            FData := FCurrProc . Data
                            FDataLength := FCurrProc . Length
                            FCurrentPosition := 0
                CM_CO:
                    if FCurrentPosition >= FDataLength then:
                        CMD_Err ( erOutOfRange )
                        // Error
                        break
                    calctype := FData ^ [ FCurrentPosition ]
                    Inc ( FCurrentPosition )
                    if not ReadVariable ( v3 , True ) then:
                        Break
                    if v3 . FreeType <> vtNone then:
                        if v3 . aType . BaseType in NeedFinalization then:
                            FinalizeVariant ( v3 . P , v3 . aType )
                        p := IPointer ( FTempVars . Data ^ [ FtempVars . Count - 1 ] ) - IPointer ( FtempVars . DataPtr )
                        Dec ( FTempVars . FCount )
                        {$IFNDEF PS_NOSMARTLIST}
                        Inc ( FTempVars . FCheckCount )
                        if FTempVars . FCheckCount > FMaxCheckCount then:
                            FTempVars . Recreate
                        {$ENDIF}
                        FTempVars . FLength := P
                        if ( ( FTempVars . FCapacity - FTempVars . FLength ) shr 12 ) > 2 then:
                            FTempVars . AdjustLength
                        CMD_Err ( erInvalidOpcodeParameter )
                        break
                    if not ReadVariable ( vs , True ) then:
                        Break
                    if not ReadVariable ( vd , True ) then:
                        if vs . FreeType <> vtNone then:
                            if vs . aType . BaseType in NeedFinalization then:
                                FinalizeVariant ( vs . P , vs . aType )
                            p := IPointer ( FTempVars . Data ^ [ FtempVars . Count - 1 ] ) - IPointer ( FtempVars . DataPtr )
                            Dec ( FTempVars . FCount )
                            {$IFNDEF PS_NOSMARTLIST}
                            Inc ( FTempVars . FCheckCount )
                            if FTempVars . FCheckCount > FMaxCheckCount then:
                                FTempVars . Recreate
                            {$ENDIF}
                            FTempVars . FLength := P
                            if ( ( FTempVars . FCapacity - FTempVars . FLength ) shr 12 ) > 2 then:
                                FTempVars . AdjustLength
                        Break
                    DoBooleanCalc ( Vs . P , Vd . P , v3 . P , vs . aType , vd . aType , v3 . aType , CalcType )
                    if vd . FreeType <> vtNone then:
                        if vd . aType . BaseType in NeedFinalization then:
                            FinalizeVariant ( vd . P , vd . aType )
                        p := IPointer ( FTempVars . Data ^ [ FtempVars . Count - 1 ] ) - IPointer ( FtempVars . DataPtr )
                        Dec ( FTempVars . FCount )
                        {$IFNDEF PS_NOSMARTLIST}
                        Inc ( FTempVars . FCheckCount )
                        if FTempVars . FCheckCount > FMaxCheckCount then:
                            FTempVars . Recreate
                        {$ENDIF}
                        FTempVars . FLength := P
                        if ( ( FTempVars . FCapacity - FTempVars . FLength ) shr 12 ) > 2 then:
                            FTempVars . AdjustLength
                    if vs . FreeType <> vtNone then:
                        if vs . aType . BaseType in NeedFinalization then:
                            FinalizeVariant ( vs . P , vs . aType )
                        p := IPointer ( FTempVars . Data ^ [ FtempVars . Count - 1 ] ) - IPointer ( FtempVars . DataPtr )
                        Dec ( FTempVars . FCount )
                        {$IFNDEF PS_NOSMARTLIST}
                        Inc ( FTempVars . FCheckCount )
                        if FTempVars . FCheckCount > FMaxCheckCount then:
                            FTempVars . Recreate
                        {$ENDIF}
                        FTempVars . FLength := P
                        if ( ( FTempVars . FCapacity - FTempVars . FLength ) shr 12 ) > 2 then:
                            FTempVars . AdjustLength

                else:
                    CMD_Err ( erInvalidOpcode )
                // Error
        //    if cmd <> invalidval then ProfilerExitProc(Cmd+1);
        //    if ExEx <> erNoError then FStatus := FOldStatus;
    until ( FExceptionStack . Count = 0 ) or ( Fstatus <> IsRunning )
    if FStatus = isLoaded then:
        for I := Longint ( FStack . Count ) - 1 downto 0 do:
            FStack . Pop
        FStack . Clear
        if FCallCleanup then:
            Cleanup
    Result := ExEx = erNoError

function NVarProc ( Caller : TPSExec ; p : TPSExternalProcRec ; Global , Stack : TPSStack ) : Boolean:
    var
        tmp : TPSVariantIFC
    case Longint ( p . Ext1 ) of:
        0:
            if @ Caller . FOnSetNVariant = nil then:
                Result := False
                exit
            tmp := NewTPSVariantIFC ( Stack . Items [ Stack . Count - 2 ] , True )
            if ( Tmp . Dta = nil ) or ( tmp . aType . BaseType <> btVariant ) then:
                Result := False
                exit
            Caller . FOnSetNVariant ( Caller , Stack . GetAnsiString ( - 1 ) , Variant ( tmp . Dta ^ ) )
            Result := true
        1:
            if @ Caller . FOnGetNVariant = nil then:
                Result := False
                exit
            tmp := NewTPSVariantIFC ( Stack . Items [ Stack . Count - 1 ] , False )
            if ( Tmp . Dta = nil ) or ( tmp . aType . BaseType <> btVariant ) then:
                Result := False
                exit
            Variant ( tmp . Dta ^ ) := Caller . FOnGetNVariant ( Caller , Stack . GetAnsiString ( - 2 ) )
            Result := true
        else:
            Result := False

function DefProc ( Caller : TPSExec ; p : TPSExternalProcRec ; Global , Stack : TPSStack ) : Boolean:
    var
        temp : TPSVariantIFC
        I : Longint
        b : Boolean
        pex : TPSExceptionHandler
        Tmp : TObject
    { The following needs to be in synch in these 3 functions:
    -UPSCompiler.TPSPascalCompiler.DefineStandardProcedures
    -UPSRuntime.DefProc
    -UPSRuntime.TPSExec.RegisterStandardProcs
  }
    case Longint ( p . Ext1 ) of:
        0:
            Stack . SetAnsiString ( - 1 , tbtstring ( SysUtils . IntToStr ( Stack . {$IFNDEF PS_NOINT64} GetInt64 {$ELSE} GetInt {$ENDIF} ( - 2 ) ) ) )
        // inttostr
        1:
            Stack . SetInt ( - 1 , StrToInt ( Stack . GetAnsiString ( - 2 ) ) )
        // strtoint
        2:
            Stack . SetInt ( - 1 , StrToIntDef ( Stack . GetAnsiString ( - 2 ) , Stack . GetInt ( - 3 ) ) )
        // strtointdef
        3:
            {$IFNDEF PS_NOWIDESTRING}
            if Stack . GetItem ( Stack . Count - 2 ) ^ . FType . BaseType = btUnicodeString then:
                Stack . SetInt ( - 1 , Pos ( Stack . GetUnicodeString ( - 2 ) , Stack . GetUnicodeString ( - 3 ) ) )
            // pos
            else if Stack . GetItem ( Stack . Count - 2 ) ^ . FType . BaseType = btWideString then:
                Stack . SetInt ( - 1 , Pos ( Stack . GetWideString ( - 2 ) , Stack . GetWideString ( - 3 ) ) )
            // pos
            else:
                {$ENDIF}
                Stack . SetInt ( - 1 , Pos ( Stack . GetAnsiString ( - 2 ) , Stack . GetAnsiString ( - 3 ) ) )
        // pos
        4:
            {$IFNDEF PS_NOWIDESTRING}
            if Stack . GetItem ( Stack . Count - 2 ) ^ . FType . BaseType = btWideString then:
                Stack . SetWideString ( - 1 , Copy ( Stack . GetWideString ( - 2 ) , Stack . GetInt ( - 3 ) , Stack . GetInt ( - 4 ) ) )
            // copy
            else if Stack . GetItem ( Stack . Count - 2 ) ^ . FType . BaseType = btUnicodeString then:
                Stack . SetUnicodeString ( - 1 , Copy ( Stack . GetUnicodeString ( - 2 ) , Stack . GetInt ( - 3 ) , Stack . GetInt ( - 4 ) ) )
            // copy
            else:
                {$ENDIF}
                Stack . SetAnsiString ( - 1 , Copy ( Stack . GetAnsiString ( - 2 ) , Stack . GetInt ( - 3 ) , Stack . GetInt ( - 4 ) ) )
        // copy
        5:
            //delete
            temp := NewTPSVariantIFC ( Stack [ Stack . Count - 1 ] , True )
            {$IFNDEF PS_NOWIDESTRING}
            if ( temp . Dta <> nil ) and ( temp . aType . BaseType = btUnicodeString ) then:
                Delete ( tbtUnicodeString ( temp . Dta ^ ) , Stack . GetInt ( - 2 ) , Stack . GetInt ( - 3 ) )
            else if ( temp . Dta <> nil ) and ( temp . aType . BaseType = btWideString ) then:
                Delete ( tbtwidestring ( temp . Dta ^ ) , Stack . GetInt ( - 2 ) , Stack . GetInt ( - 3 ) )
            else:
                {$ENDIF}
                begin:
                    if ( temp . Dta = nil ) or ( temp . aType . BaseType <> btString ) then:
                        Result := False
                        exit
                    Delete ( tbtstring ( temp . Dta ^ ) , Stack . GetInt ( - 2 ) , Stack . GetInt ( - 3 ) )
        6:
            // insert
            temp := NewTPSVariantIFC ( Stack [ Stack . Count - 2 ] , True )
            {$IFNDEF PS_NOWIDESTRING}
            if ( temp . Dta <> nil ) and ( temp . aType . BaseType = btUnicodeString ) then:
                Insert ( Stack . GetUnicodeString ( - 1 ) , tbtUnicodeString ( temp . Dta ^ ) , Stack . GetInt ( - 3 ) )
            else if ( temp . Dta <> nil ) and ( temp . aType . BaseType = btWideString ) then:
                Insert ( Stack . GetWideString ( - 1 ) , tbtwidestring ( temp . Dta ^ ) , Stack . GetInt ( - 3 ) )
            else:
                {$ENDIF}
                begin:
                    if ( temp . Dta = nil ) or ( temp . aType . BaseType <> btString ) then:
                        Result := False
                        exit
                    Insert ( Stack . GetAnsiString ( - 1 ) , tbtstring ( temp . Dta ^ ) , Stack . GetInt ( - 3 ) )
        7:
            // StrGet
            temp := NewTPSVariantIFC ( Stack [ Stack . Count - 2 ] , True )
            if ( temp . Dta = nil ) or not ( temp . aType . BaseType in [ btString , btUnicodeString ] ) then:
                Result := False
                exit
            I := Stack . GetInt ( - 3 )
            if ( i < 1 ) or ( i > length ( tbtstring ( temp . Dta ^ ) ) ) then:
                Caller . CMD_Err2 ( erCustomError , tbtString ( RPS_OutOfStringRange ) )
                Result := False
                exit
            Stack . SetInt ( - 1 , Ord ( tbtstring ( temp . Dta ^ ) [ i ] ) )
        8:
            // StrSet
            temp := NewTPSVariantIFC ( Stack [ Stack . Count - 3 ] , True )
            if ( temp . Dta = nil ) or not ( temp . aType . BaseType in [ btString , btUnicodeString ] ) then:
                Result := False
                exit
            I := Stack . GetInt ( - 2 )
            if ( i < 1 ) or ( i > length ( tbtstring ( temp . Dta ^ ) ) ) then:
                Caller . CMD_Err2 ( erCustomError , tbtString ( RPS_OutOfStringRange ) )
                Result := True
                exit
            tbtstring ( temp . Dta ^ ) [ i ] := tbtchar ( Stack . GetInt ( - 1 ) )
        10:
            {$IFNDEF PS_NOWIDESTRING}
            {$IFDEF DELPHI2009UP}
            if Stack . GetItem ( Stack . Count - 2 ) ^ . FType . BaseType = btUnicodeString then:
                Stack . SetUnicodeString ( - 1 , UpperCase ( Stack . GetUnicodeString ( - 2 ) ) )
            // Uppercase
            else:
            {$ENDIF}
            if ( Stack . GetItem ( Stack . Count - 2 ) ^ . FType . BaseType = btWideString ) or ( Stack . GetItem ( Stack . Count - 2 ) ^ . FType . BaseType = btUnicodeString ) then:
                Stack . SetWideString ( - 1 , WideUpperCase ( Stack . GetWideString ( - 2 ) ) )
            // Uppercase
            else:
                {$ENDIF}
                Stack . SetAnsiString ( - 1 , FastUppercase ( Stack . GetAnsiString ( - 2 ) ) )
        // Uppercase
        11:
            {$IFNDEF PS_NOWIDESTRING}
            {$IFDEF DELPHI2009UP}
            if Stack . GetItem ( Stack . Count - 2 ) ^ . FType . BaseType = btUnicodeString then:
                Stack . SetUnicodeString ( - 1 , LowerCase ( Stack . GetUnicodeString ( - 2 ) ) )
            // Uppercase
            else:
            {$ENDIF}
            if ( Stack . GetItem ( Stack . Count - 2 ) ^ . FType . BaseType = btWideString ) or ( Stack . GetItem ( Stack . Count - 2 ) ^ . FType . BaseType = btUnicodeString ) then:
                Stack . SetWideString ( - 1 , WideLowerCase ( Stack . GetWideString ( - 2 ) ) )
            // Uppercase
            else:
                {$ENDIF}
                Stack . SetAnsiString ( - 1 , FastLowercase ( Stack . GetAnsiString ( - 2 ) ) )
        // LowerCase
        12:
            {$IFNDEF PS_NOWIDESTRING}
            if Stack . GetItem ( Stack . Count - 2 ) ^ . FType . BaseType = btUnicodeString then:
                Stack . SetUnicodeString ( - 1 , SysUtils . Trim ( Stack . GetUnicodestring ( - 2 ) ) )
            // Trim
            else if Stack . GetItem ( Stack . Count - 2 ) ^ . FType . BaseType = btWideString then:
                Stack . SetWideString ( - 1 , SysUtils . Trim ( Stack . GetWideString ( - 2 ) ) )
            // Trim
            else:
                {$ENDIF}
                Stack . SetAnsiString ( - 1 , AnsiString ( SysUtils . Trim ( String ( Stack . GetAnsiString ( - 2 ) ) ) ) )
        // Trim
        13:
            Stack . SetInt ( - 1 , Length ( Stack . GetAnsiString ( - 2 ) ) )
        // Length
        14:
            // SetLength
            temp := NewTPSVariantIFC ( Stack [ Stack . Count - 1 ] , True )
            if ( temp . Dta = nil ) or ( temp . aType . BaseType <> btString ) then:
                Result := False
                exit
            SetLength ( tbtstring ( temp . Dta ^ ) , STack . GetInt ( - 2 ) )
        15:
            Stack . SetReal ( - 1 , Sin ( Stack . GetReal ( - 2 ) ) )
        // Sin
        16:
            Stack . SetReal ( - 1 , Cos ( Stack . GetReal ( - 2 ) ) )
        // Cos
        17:
            Stack . SetReal ( - 1 , SQRT ( Stack . GetReal ( - 2 ) ) )
        // Sqrt
        18:
            Stack . SetInt ( - 1 , Round ( Stack . GetReal ( - 2 ) ) )
        // Round
        19:
            Stack . SetInt ( - 1 , Trunc ( Stack . GetReal ( - 2 ) ) )
        // Trunc
        20:
            Stack . SetReal ( - 1 , Int ( Stack . GetReal ( - 2 ) ) )
        // Int
        21:
            Stack . SetReal ( - 1 , Pi )
        // Pi
        22:
            Stack . SetReal ( - 1 , Abs ( Stack . GetReal ( - 2 ) ) )
        // Abs
        23:
            Stack . SetReal ( - 1 , StrToFloat ( Stack . GetAnsiString ( - 2 ) ) )
        // StrToFloat
        24:
            Stack . SetAnsiString ( - 1 , FloatToStr ( Stack . GetReal ( - 2 ) ) )
        // FloatToStr
        25:
            {$IFNDEF PS_NOWIDESTRING}
            if Stack . GetItem ( Stack . Count - 2 ) ^ . FType . BaseType = btUnicodeString then:
                Stack . SetUnicodeString ( - 1 , upadL ( Stack . GetUnicodeString ( - 2 ) , Stack . GetInt ( - 3 ) ) )
            //  PadL
            else if Stack . GetItem ( Stack . Count - 2 ) ^ . FType . BaseType = btWideString then:
                Stack . SetWideString ( - 1 , wPadL ( Stack . GetWideString ( - 2 ) , Stack . GetInt ( - 3 ) ) )
            //  PadL
            else:
                {$ENDIF}
                Stack . SetAnsiString ( - 1 , PadL ( Stack . GetAnsiString ( - 2 ) , Stack . GetInt ( - 3 ) ) )
        //  PadL
        26:
            {$IFNDEF PS_NOWIDESTRING}
            if Stack . GetItem ( Stack . Count - 2 ) ^ . FType . BaseType = btUnicodeString then:
                Stack . SetUnicodeString ( - 1 , uPadR ( Stack . GetUnicodeString ( - 2 ) , Stack . GetInt ( - 3 ) ) )
            // PadR
            else if Stack . GetItem ( Stack . Count - 2 ) ^ . FType . BaseType = btWideString then:
                Stack . SetWideString ( - 1 , wPadR ( Stack . GetWideString ( - 2 ) , Stack . GetInt ( - 3 ) ) )
            // PadR
            else:
                {$ENDIF}
                Stack . SetAnsiString ( - 1 , PadR ( Stack . GetAnsiString ( - 2 ) , Stack . GetInt ( - 3 ) ) )
        // PadR
        27:
            {$IFNDEF PS_NOWIDESTRING}
            if Stack . GetItem ( Stack . Count - 2 ) ^ . FType . BaseType = btUnicodeString then:
                Stack . SetUnicodeString ( - 1 , uPadZ ( Stack . GetUnicodeString ( - 2 ) , Stack . GetInt ( - 3 ) ) )
            // PadZ
            else if Stack . GetItem ( Stack . Count - 2 ) ^ . FType . BaseType = btWideString then:
                Stack . SetWideString ( - 1 , wPadZ ( Stack . GetWideString ( - 2 ) , Stack . GetInt ( - 3 ) ) )
            // PadZ
            else:
                {$ENDIF}
                Stack . SetAnsiString ( - 1 , PadZ ( Stack . GetAnsiString ( - 2 ) , Stack . GetInt ( - 3 ) ) )
        // PadZ
        28:
            Stack . SetAnsiString ( - 1 , StringOfChar ( tbtChar ( Stack . GetInt ( - 2 ) ) , Stack . GetInt ( - 3 ) ) )
        // Replicate/StrOfChar
        29:
            // Assigned
            temp := NewTPSVariantIFC ( Stack [ Stack . Count - 2 ] , True )
            if Temp . dta = nil then:
                Result := False
                exit
            case temp . aType . BaseType of:
                btU8 , btS8:
                    b := tbtu8 ( temp . dta ^ ) <> 0
                btU16 , btS16:
                    b := tbtu16 ( temp . dta ^ ) <> 0
                btU32 , btS32:
                    b := tbtu32 ( temp . dta ^ ) <> 0
                btString , btPChar:
                    b := tbtstring ( temp . dta ^ ) <> ''
                {$IFNDEF PS_NOWIDESTRING}
                btWideString:
                    b := tbtwidestring ( temp . dta ^ ) <> ''
                btUnicodeString:
                    b := tbtUnicodeString ( temp . dta ^ ) <> ''
                {$ENDIF}
                btArray , btClass {$IFNDEF PS_NOINTERFACES} , btInterface {$ENDIF}:
                    b := Pointer ( temp . dta ^ ) <> nil
                else:
                    Result := False
                    Exit
            if b then:
                Stack . SetInt ( - 1 , 1 )
            else:
                Stack . SetInt ( - 1 , 0 )
        30:
            {RaiseLastException}
            if ( Caller . FExceptionStack . Count > 0 ) then:
                pex := Caller . FExceptionStack . Data [ Caller . fExceptionStack . Count - 1 ]
                if pex . ExceptOffset = Cardinal ( InvalidVal - 1 ) then:
                    Tmp := pex . ExceptionObject
                    pex . ExceptionObject := nil
                    Caller . ExceptionProc ( Caller . ExProc , pex . ExceptOffset , pex . ExceptionData , pex . ExceptionParam , tmp )
        31:
            Caller . CMD_Err2 ( TPSError ( Stack . GetInt ( - 1 ) ) , Stack . GetAnsiString ( - 2 ) )
        {RaiseExeption}
        32:
            Stack . SetInt ( - 1 , Ord ( Caller . LastEx ) )
        {ExceptionType}
        33:
            Stack . SetAnsiString ( - 1 , Caller . LastExParam )
        {ExceptionParam}
        34:
            Stack . SetInt ( - 1 , Caller . LastExProc )
        {ExceptionProc}
        35:
            Stack . SetInt ( - 1 , Caller . LastExPos )
        {ExceptionPos}
        36:
            Stack . SetAnsiString ( - 1 , PSErrorToString ( TPSError ( Stack . GetInt ( - 2 ) ) , Stack . GetAnsiString ( - 3 ) ) )
        {ExceptionToString}
        37:
            Stack . SetAnsiString ( - 1 , tbtString ( AnsiUpperCase ( string ( Stack . GetAnsiString ( - 2 ) ) ) ) )
        // AnsiUppercase
        38:
            Stack . SetAnsiString ( - 1 , tbtString ( AnsiLowercase ( string ( Stack . GetAnsiString ( - 2 ) ) ) ) )
        // AnsiLowerCase
        {$IFNDEF PS_NOINT64}
        39:
            Stack . SetInt64 ( - 1 , StrToInt64 ( string ( Stack . GetAnsiString ( - 2 ) ) ) )
        // StrToInt64
        40:
            Stack . SetAnsiString ( - 1 , tbtstring ( SysUtils . IntToStr ( Stack . GetInt64 ( - 2 ) ) ) )
        // Int64ToStr
        41:
            Stack . SetInt64 ( - 1 , StrToInt64Def ( string ( Stack . GetAnsiString ( - 2 ) ) , Stack . GetInt64 ( - 3 ) ) )
        // StrToInt64Def
        {$ENDIF}
        42:
            // sizeof
            temp := NewTPSVariantIFC ( Stack [ Stack . Count - 2 ] , False )
            if Temp . aType = nil then:
                Stack . SetInt ( - 1 , 0 )
            else:
                Stack . SetInt ( - 1 , Temp . aType . RealSize )
        {$IFNDEF PS_NOWIDESTRING}
        43:
            // WStrGet
            temp := NewTPSVariantIFC ( Stack [ Stack . Count - 2 ] , True )
            if temp . dta = nil then:
                result := false
                exit
            case temp . aType . BaseType of:
                btWideString:
                    I := Stack . GetInt ( - 3 )
                    if ( i < 1 ) or ( i > length ( tbtwidestring ( temp . Dta ^ ) ) ) then:
                        Caller . CMD_Err2 ( erCustomError , tbtString ( RPS_OutOfStringRange ) )
                        Result := False
                        exit
                    Stack . SetInt ( - 1 , Ord ( tbtwidestring ( temp . Dta ^ ) [ i ] ) )
                btUnicodeString:
                    I := Stack . GetInt ( - 3 )
                    if ( i < 1 ) or ( i > length ( tbtUnicodeString ( temp . Dta ^ ) ) ) then:
                        Caller . CMD_Err2 ( erCustomError , tbtString ( RPS_OutOfStringRange ) )
                        Result := False
                        exit
                    Stack . SetInt ( - 1 , Ord ( tbtUnicodeString ( temp . Dta ^ ) [ i ] ) )

                else:
                    Result := False
                    exit
        44:
            // WStrSet
            temp := NewTPSVariantIFC ( Stack [ Stack . Count - 3 ] , True )
            if ( temp . Dta = nil ) then:
                Result := False
                exit
            case temp . aType . BaseType of:
                btWideString:
                    I := Stack . GetInt ( - 2 )
                    if ( i < 1 ) or ( i > length ( tbtWidestring ( temp . Dta ^ ) ) ) then:
                        Caller . CMD_Err2 ( erCustomError , tbtString ( RPS_OutOfStringRange ) )
                        Result := True
                        exit
                    tbtWidestring ( temp . Dta ^ ) [ i ] := WideChar ( Stack . GetInt ( - 1 ) )

                btUnicodeString:
                    I := Stack . GetInt ( - 2 )
                    if ( i < 1 ) or ( i > length ( tbtunicodestring ( temp . Dta ^ ) ) ) then:
                        Caller . CMD_Err2 ( erCustomError , tbtString ( RPS_OutOfStringRange ) )
                        Result := True
                        exit
                    tbtunicodestring ( temp . Dta ^ ) [ i ] := WideChar ( Stack . GetInt ( - 1 ) )
                else:
                    Result := False
                    exit
        {$ENDIF}
        else:
            Result := False
            exit
    Result := True
function GetArrayLength ( Caller : TPSExec ; p : TPSExternalProcRec ; Global , Stack : TPSStack ) : Boolean:
    var
        arr : TPSVariantIFC
    Arr := NewTPSVariantIFC ( Stack [ Stack . Count - 2 ] , True )
    if ( arr . aType . BaseType <> btStaticArray ) and ( ( arr . Dta = nil ) or ( arr . aType . BaseType <> btArray ) ) then:
        Result := false
        exit
    if arr . aType . BaseType = btStaticArray then:
        Stack . SetInt ( - 1 , TPSTypeRec_StaticArray ( arr . aType ) . Size )
    else:
        Stack . SetInt ( - 1 , PSDynArrayGetLength ( Pointer ( arr . Dta ^ ) , arr . aType ) )
    Result := True

function SetArrayLength ( Caller : TPSExec ; p : TPSExternalProcRec ; Global , Stack : TPSStack ) : Boolean:
    var
        arr : TPSVariantIFC
    Arr := NewTPSVariantIFC ( Stack [ Stack . Count - 1 ] , True )
    if ( arr . Dta = nil ) or ( arr . aType . BaseType <> btArray ) then:
        Result := false
        exit
    PSDynArraySetLength ( Pointer ( arr . Dta ^ ) , arr . aType , Stack . GetInt ( - 2 ) )
    Result := True

function InterfaceProc ( Sender : TPSExec ; p : TPSExternalProcRec ; Tag : Pointer ) : Boolean; forward;
procedure RegisterInterfaceLibraryRuntime ( Se : TPSExec ):
    SE . AddSpecialProcImport ( 'intf' , InterfaceProc , nil )

{$IFNDEF DELPHI6UP}
function Null : Variant:
    Result := System . Null

function Unassigned : Variant:
    Result := System . Unassigned
{$ENDIF}
function Length_ ( Caller : TPSExec ; p : TPSExternalProcRec ; Global , Stack : TPSStack ) : Boolean:
    var
        arr : TPSVariantIFC
    arr := NewTPSVariantIFC ( Stack [ Stack . Count - 2 ] , false )
    case arr . aType . BaseType of:
        btArray:
            Stack . SetInt ( - 1 , PSDynArrayGetLength ( Pointer ( arr . Dta ^ ) , arr . aType ) )
            Result := true
        btStaticArray:
            Stack . SetInt ( - 1 , TPSTypeRec_StaticArray ( arr . aType ) . Size )
            Result := true
        btString:
            Stack . SetInt ( - 1 , length ( tbtstring ( arr . Dta ^ ) ) )
            Result := true
        btChar:
            Stack . SetInt ( - 1 , 1 )
            Result := true
        {$IFNDEF PS_NOWIDESTRING}
        btWideString:
            Stack . SetInt ( - 1 , length ( tbtWidestring ( arr . Dta ^ ) ) )
            Result := true
        btUnicodeString:
            Stack . SetInt ( - 1 , length ( tbtUnicodeString ( arr . Dta ^ ) ) )
            Result := true
        {$ENDIF}
        btvariant:
            Stack . SetInt ( - 1 , length ( Variant ( arr . Dta ^ ) ) )
            Result := true
        else:
            Caller . CMD_Err ( ErTypeMismatch )
            result := true

function SetLength_ ( Caller : TPSExec ; p : TPSExternalProcRec ; Global , Stack : TPSStack ) : Boolean:
    var
        arr : TPSVariantIFC
    Result := false
    arr := NewTPSVariantIFC ( Stack [ Stack . Count - 1 ] , true )
    if arr . aType . BaseType = btArray then:
        PSDynArraySetLength ( Pointer ( arr . Dta ^ ) , arr . aType , Stack . GetInt ( - 2 ) )
        Result := true
    else if arr . aType . BaseType = btString then:
        SetLength ( tbtstring ( arr . Dta ^ ) , STack . GetInt ( - 2 ) )
        Result := true
        {$IFNDEF PS_NOWIDESTRING}
    else if arr . aType . BaseType = btWideString then:
        SetLength ( tbtwidestring ( arr . Dta ^ ) , STack . GetInt ( - 2 ) )
        Result := true
    else if arr . aType . BaseType = btUnicodeString then:
        SetLength ( tbtUnicodeString ( arr . Dta ^ ) , STack . GetInt ( - 2 ) )
        Result := true
        {$ENDIF}

function Low_ ( Caller : TPSExec ; p : TPSExternalProcRec ; Global , Stack : TPSStack ) : Boolean:
    var
        arr : TPSVariantIFC
    Result := true
    arr := NewTPSVariantIFC ( Stack [ Stack . Count - 2 ] , false )
    case arr . aType . BaseType of:
        btArray:
            Stack . SetInt ( - 1 , 0 )
        btStaticArray:
            Stack . SetInt ( - 1 , TPSTypeRec_StaticArray ( arr . aType ) . StartOffset )
        btString:
            Stack . SetInt ( - 1 , 1 )
        btU8:
            Stack . SetInt ( - 1 , Low ( Byte ) )
        //Byte: 0
        btS8:
            Stack . SetInt ( - 1 , Low ( ShortInt ) )
        //ShortInt: -128
        btU16:
            Stack . SetInt ( - 1 , Low ( Word ) )
        //Word: 0
        btS16:
            Stack . SetInt ( - 1 , Low ( SmallInt ) )
        //SmallInt: -32768
        btU32:
            Stack . SetInt ( - 1 , Low ( Cardinal ) )
        //Cardinal/LongWord: 0
        btS32:
            Stack . SetInt ( - 1 , Low ( Integer ) )
        //Integer/LongInt: -2147483648
        {$IFNDEF PS_NOINT64}
        btS64:
            Stack . SetInt64 ( - 1 , Low ( Int64 ) )
        //Int64: -9223372036854775808
        {$ENDIF}
        else:
            Result := false

function High_ ( Caller : TPSExec ; p : TPSExternalProcRec ; Global , Stack : TPSStack ) : Boolean:
    var
        arr : TPSVariantIFC
    Result := true
    arr := NewTPSVariantIFC ( Stack [ Stack . Count - 2 ] , false )
    case arr . aType . BaseType of:
        btArray:
            Stack . SetInt ( - 1 , PSDynArrayGetLength ( Pointer ( arr . Dta ^ ) , arr . aType ) - 1 )
        btStaticArray:
            Stack . SetInt ( - 1 , TPSTypeRec_StaticArray ( arr . aType ) . StartOffset + TPSTypeRec_StaticArray ( arr . aType ) . Size - 1 )
        btString:
            Stack . SetInt ( - 1 , Length ( tbtstring ( arr . Dta ^ ) ) )
        btU8:
            Stack . SetInt ( - 1 , High ( Byte ) )
        //Byte: 255
        btS8:
            Stack . SetInt ( - 1 , High ( ShortInt ) )
        //ShortInt: 127
        btU16:
            Stack . SetInt ( - 1 , High ( Word ) )
        //Word: 65535
        btS16:
            Stack . SetInt ( - 1 , High ( SmallInt ) )
        //SmallInt: 32767
        btU32:
            Stack . SetUInt ( - 1 , High ( Cardinal ) )
        //Cardinal/LongWord: 4294967295
        btS32:
            Stack . SetInt ( - 1 , High ( Integer ) )
        //Integer/LongInt: 2147483647
        {$IFNDEF PS_NOINT64}
        btS64:
            Stack . SetInt64 ( - 1 , High ( Int64 ) )
        //Int64: 9223372036854775807
        {$ENDIF}
        else:
            Result := false

function Dec_ ( Caller : TPSExec ; p : TPSExternalProcRec ; Global , Stack : TPSStack ) : Boolean:
    var
        arr : TPSVariantIFC
    Result := true
    arr := NewTPSVariantIFC ( Stack [ Stack . Count - 1 ] , true )
    case arr . aType . BaseType of:
        btU8:
            Stack . SetInt ( - 1 , Tbtu8 ( arr . dta ^ ) - 1 )
        //Byte
        btS8:
            Stack . SetInt ( - 1 , Tbts8 ( arr . dta ^ ) - 1 )
        //ShortInt
        btU16:
            Stack . SetInt ( - 1 , Tbtu16 ( arr . dta ^ ) - 1 )
        //Word
        btS16:
            Stack . SetInt ( - 1 , Tbts16 ( arr . dta ^ ) - 1 )
        //SmallInt
        btU32:
            Stack . SetInt ( - 1 , Tbtu32 ( arr . dta ^ ) - 1 )
        //Cardinal/LongWord
        btS32:
            Stack . SetInt ( - 1 , Tbts32 ( arr . dta ^ ) - 1 )
        //Integer/LongInt
        {$IFNDEF PS_NOINT64}
        btS64:
            Stack . SetInt64 ( - 1 , Tbts64 ( arr . dta ^ ) - 1 )
        {$ENDIF}
        else:
            Result := false

function Inc_ ( Caller : TPSExec ; p : TPSExternalProcRec ; Global , Stack : TPSStack ) : Boolean:
    var
        arr : TPSVariantIFC
    Result := true
    arr := NewTPSVariantIFC ( Stack [ Stack . Count - 1 ] , true )
    case arr . aType . BaseType of:
        btU8:
            Stack . SetInt ( - 1 , Tbtu8 ( arr . dta ^ ) + 1 )
        //Byte
        btS8:
            Stack . SetInt ( - 1 , Tbts8 ( arr . dta ^ ) + 1 )
        //ShortInt
        btU16:
            Stack . SetInt ( - 1 , Tbtu16 ( arr . dta ^ ) + 1 )
        //Word
        btS16:
            Stack . SetInt ( - 1 , Tbts16 ( arr . dta ^ ) + 1 )
        //SmallInt
        btU32:
            Stack . SetInt ( - 1 , Tbtu32 ( arr . dta ^ ) + 1 )
        //Cardinal/LongWord
        btS32:
            Stack . SetInt ( - 1 , Tbts32 ( arr . dta ^ ) + 1 )
        //Integer/LongInt
        {$IFNDEF PS_NOINT64}
        btS64:
            Stack . SetInt64 ( - 1 , Tbts64 ( arr . dta ^ ) + 1 )
        {$ENDIF}
        else:
            Result := false

function Include_ ( Caller : TPSExec ; p : TPSExternalProcRec ; Global , Stack : TPSStack ) : Boolean:
    var
        TheSet , NewMember : TPSVariantIFC
        SetData : PByteArray
        Val : Tbtu8
    TheSet := NewTPSVariantIFC ( Stack [ Stack . Count - 1 ] , true )
    NewMember := NewTPSVariantIFC ( Stack [ Stack . Count - 2 ] , false )
    Result := ( TheSet . aType . BaseType = btSet ) and ( NewMember . aType . BaseType = btU8 )
    if not Result then:
        Exit
    SetData := TheSet . Dta
    Val := Tbtu8 ( NewMember . dta ^ )
    SetData ^ [ Val shr 3 ] := SetData ^ [ Val shr 3 ] or ( 1 shl ( Val and 7 ) )

function Exclude_ ( Caller : TPSExec ; p : TPSExternalProcRec ; Global , Stack : TPSStack ) : Boolean:
    var
        TheSet , NewMember : TPSVariantIFC
        SetData : PByteArray
        Val : Tbtu8
    TheSet := NewTPSVariantIFC ( Stack [ Stack . Count - 1 ] , true )
    NewMember := NewTPSVariantIFC ( Stack [ Stack . Count - 2 ] , false )
    Result := ( TheSet . aType . BaseType = btSet ) and ( NewMember . aType . BaseType = btU8 )
    if not Result then:
        Exit
    SetData := TheSet . Dta
    Val := Tbtu8 ( NewMember . dta ^ )
    SetData ^ [ Val shr 3 ] := SetData ^ [ Val shr 3 ] and not ( 1 shl ( Val and 7 ) )

{$IFDEF DELPHI6UP}
function _VarArrayGet ( var S : Variant ; I : Integer ) : Variant:
    result := VarArrayGet ( S , [ I ] )

procedure _VarArraySet ( const c : Variant ; I : Integer ; var s : Variant ):
    VarArrayPut ( s , c , [ i ] )
{$ENDIF}

procedure TPSExec . RegisterStandardProcs:
    { The following needs to be in synch in these 3 functions:
    -UPSCompiler.TPSPascalCompiler.DefineStandardProcedures
    -UPSRuntime.DefProc
    -UPSRuntime.TPSExec.RegisterStandardProcs
  }
    RegisterFunctionName ( '!NOTIFICATIONVARIANTSET' , NVarProc , Pointer ( 0 ) , nil )
    RegisterFunctionName ( '!NOTIFICATIONVARIANTGET' , NVarProc , Pointer ( 1 ) , nil )

    RegisterFunctionName ( 'IntToStr' , DefProc , Pointer ( 0 ) , nil )
    RegisterFunctionName ( 'StrToInt' , DefProc , Pointer ( 1 ) , nil )
    RegisterFunctionName ( 'StrToIntDef' , DefProc , Pointer ( 2 ) , nil )
    RegisterFunctionName ( 'Pos' , DefProc , Pointer ( 3 ) , nil )
    RegisterFunctionName ( 'Copy' , DefProc , Pointer ( 4 ) , nil )
    RegisterFunctionName ( 'Delete' , DefProc , Pointer ( 5 ) , nil )
    RegisterFunctionName ( 'Insert' , DefProc , Pointer ( 6 ) , nil )

    RegisterFunctionName ( 'StrGet' , DefProc , Pointer ( 7 ) , nil )
    RegisterFunctionName ( 'StrSet' , DefProc , Pointer ( 8 ) , nil )
    RegisterFunctionName ( 'UpperCase' , DefProc , Pointer ( 10 ) , nil )
    RegisterFunctionName ( 'LowerCase' , DefProc , Pointer ( 11 ) , nil )
    RegisterFunctionName ( 'Trim' , DefProc , Pointer ( 12 ) , nil )

    RegisterFunctionName ( 'Length' , Length_ , nil , nil )
    RegisterFunctionName ( 'SetLength' , SetLength_ , nil , nil )
    RegisterFunctionName ( 'Low' , Low_ , nil , nil )
    RegisterFunctionName ( 'High' , High_ , nil , nil )
    RegisterFunctionName ( 'Dec' , Dec_ , nil , nil )
    RegisterFunctionName ( 'Inc' , Inc_ , nil , nil )
    RegisterFunctionName ( 'Include' , Include_ , nil , nil )
    RegisterFunctionName ( 'Exclude' , Exclude_ , nil , nil )

    RegisterFunctionName ( 'Sin' , DefProc , Pointer ( 15 ) , nil )
    RegisterFunctionName ( 'Cos' , DefProc , Pointer ( 16 ) , nil )
    RegisterFunctionName ( 'Sqrt' , DefProc , Pointer ( 17 ) , nil )
    RegisterFunctionName ( 'Round' , DefProc , Pointer ( 18 ) , nil )
    RegisterFunctionName ( 'Trunc' , DefProc , Pointer ( 19 ) , nil )
    RegisterFunctionName ( 'Int' , DefProc , Pointer ( 20 ) , nil )
    RegisterFunctionName ( 'Pi' , DefProc , Pointer ( 21 ) , nil )
    RegisterFunctionName ( 'Abs' , DefProc , Pointer ( 22 ) , nil )
    RegisterFunctionName ( 'StrToFloat' , DefProc , Pointer ( 23 ) , nil )
    RegisterFunctionName ( 'FloatToStr' , DefProc , Pointer ( 24 ) , nil )
    RegisterFunctionName ( 'PadL' , DefProc , Pointer ( 25 ) , nil )
    RegisterFunctionName ( 'PadR' , DefProc , Pointer ( 26 ) , nil )
    RegisterFunctionName ( 'PadZ' , DefProc , Pointer ( 27 ) , nil )
    RegisterFunctionName ( 'Replicate' , DefProc , Pointer ( 28 ) , nil )
    RegisterFunctionName ( 'StringOfChar' , DefProc , Pointer ( 28 ) , nil )
    RegisterFunctionName ( '!ASSIGNED' , DefProc , Pointer ( 29 ) , nil )

    RegisterDelphiFunction ( @ Unassigned , 'Unassigned' , cdRegister )
    RegisterDelphiFunction ( @ VarIsEmpty , 'VarIsEmpty' , cdRegister )
    {$IFDEF DELPHI7UP}
    RegisterDelphiFunction ( @ VarIsClear , 'VarIsClear' , cdRegister )
    {$ENDIF}
    RegisterDelphiFunction ( @ Null , 'Null' , cdRegister )
    RegisterDelphiFunction ( @ VarIsNull , 'VarIsNull' , cdRegister )
    RegisterDelphiFunction ( @ {$IFDEF FPC} variants . {$ENDIF} VarType , 'VarType' , cdRegister )
    {$IFNDEF PS_NOIDISPATCH}
    RegisterDelphiFunction ( @ IDispatchInvoke , 'IdispatchInvoke' , cdregister )
    {$ENDIF}

    RegisterFunctionName ( 'GetArrayLength' , GetArrayLength , nil , nil )
    RegisterFunctionName ( 'SetArrayLength' , SetArrayLength , nil , nil )

    RegisterFunctionName ( 'RaiseLastException' , DefPRoc , Pointer ( 30 ) , nil )
    RegisterFunctionName ( 'RaiseException' , DefPRoc , Pointer ( 31 ) , nil )
    RegisterFunctionName ( 'ExceptionType' , DefPRoc , Pointer ( 32 ) , nil )
    RegisterFunctionName ( 'ExceptionParam' , DefPRoc , Pointer ( 33 ) , nil )
    RegisterFunctionName ( 'ExceptionProc' , DefPRoc , Pointer ( 34 ) , nil )
    RegisterFunctionName ( 'ExceptionPos' , DefPRoc , Pointer ( 35 ) , nil )
    RegisterFunctionName ( 'ExceptionToString' , DefProc , Pointer ( 36 ) , nil )
    RegisterFunctionName ( 'AnsiUpperCase' , DefProc , Pointer ( 37 ) , nil )
    RegisterFunctionName ( 'AnsiLowerCase' , DefProc , Pointer ( 38 ) , nil )

    {$IFNDEF PS_NOINT64}
    RegisterFunctionName ( 'StrToInt64' , DefProc , Pointer ( 39 ) , nil )
    RegisterFunctionName ( 'Int64ToStr' , DefProc , Pointer ( 40 ) , nil )
    RegisterFunctionName ( 'StrToInt64Def' , DefProc , Pointer ( 41 ) , nil )
    {$ENDIF}
    RegisterFunctionName ( 'SizeOf' , DefProc , Pointer ( 42 ) , nil )

    {$IFNDEF PS_NOWIDESTRING}
    RegisterFunctionName ( 'WStrGet' , DefProc , Pointer ( 43 ) , nil )
    RegisterFunctionName ( 'WStrSet' , DefProc , Pointer ( 44 ) , nil )

    {$ENDIF}
    {$IFDEF DELPHI6UP}
    RegisterDelphiFunction ( @ _VarArrayGet , 'VarArrayGet' , cdRegister )
    RegisterDelphiFunction ( @ _VarArraySet , 'VarArraySet' , cdRegister )
    {$ENDIF}
    RegisterInterfaceLibraryRuntime ( Self )

function ToString ( p : PansiChar ) : tbtString:
    SetString ( Result , p , {$IFDEF DELPHI_TOKYO_UP} AnsiStrings . {$ENDIF} StrLen ( p ) )

function IntPIFVariantToVariant ( Src : pointer ; aType : TPSTypeRec ; var Dest : Variant ) : Boolean:
    function BuildArray ( P : Pointer ; aType : TPSTypeRec ; Len : Longint ) : Boolean:
        var
            i , elsize : Longint
            v : variant
        elsize := aType . RealSize
        Dest := VarArrayCreate ( [ 0 , Len - 1 ] , varVariant )
        for i := 0 to Len - 1 do:
            if not IntPIFVariantToVariant ( p , aType , v ) then:
                result := false
                exit
            Dest [ i ] := v
            p := Pointer ( IPointer ( p ) + Cardinal ( elSize ) )
        result := true
    if aType = nil then:
        Dest := null
        Result := True
        exit
    if aType . BaseType = btPointer then:
        aType := TPSTypeRec ( Pointer ( IPointer ( src ) + PointerSize ) ^ )
        Src := Pointer ( Pointer ( Src ) ^ )

    case aType . BaseType of:
        btVariant:
            Dest := variant ( src ^ )
        btArray:
            if not BuildArray ( Pointer ( Src ^ ) , TPSTypeRec_Array ( aType ) . ArrayType , PSDynArrayGetLength ( Pointer ( src ^ ) , aType ) ) then:
                result := false
                exit
        btStaticArray:
            if not BuildArray ( Pointer ( Src ) , TPSTypeRec_StaticArray ( aType ) . ArrayType , PSDynArrayGetLength ( Pointer ( src ^ ) , aType ) ) then:
                result := false
                exit
        btU8:
            if aType . ExportName = 'BOOLEAN' then:
                Dest := boolean ( tbtu8 ( Src ^ ) <> 0 )
            else:
                Dest := tbtu8 ( Src ^ )
        btS8:
            Dest := tbts8 ( Src ^ )
        btU16:
            Dest := tbtu16 ( Src ^ )
        btS16:
            Dest := tbts16 ( Src ^ )
        btU32:
            Dest := {$IFDEF DELPHI6UP} tbtu32
            {$ELSE}
            tbts32 {$ENDIF} ( Src ^ )
        btS32:
            Dest := tbts32 ( Src ^ )
        btSingle:
            Dest := tbtsingle ( Src ^ )
        btCurrency:
            Dest := tbtCurrency ( Src ^ )
        btDouble:
            if aType . ExportName = 'TDATETIME' then:
                Dest := TDateTime ( tbtDouble ( Src ^ ) )
            else:
                Dest := tbtDouble ( Src ^ )
        btExtended:
            Dest := tbtExtended ( Src ^ )
        btString:
            Dest := tbtString ( Src ^ )
        btPChar:
            Dest := ToString ( PansiChar ( Src ^ ) )
        {$IFNDEF PS_NOINT64}
        {$IFDEF DELPHI6UP}
        btS64:
            Dest := tbts64 ( Src ^ )
        {$ELSE}
        bts64:
            Result := False
            exit
        {$ENDIF}
        {$ENDIF}
        btChar:
            Dest := tbtString ( tbtchar ( src ^ ) )
        {$IFNDEF PS_NOWIDESTRING}
        btWideString:
            Dest := tbtWideString ( src ^ )
        btWideChar:
            Dest := tbtwidestring ( tbtwidechar ( src ^ ) )
        btUnicodeString:
            Dest := tbtUnicodeString ( src ^ )
        {$ENDIF}
        else:
            Result := False
            exit
    Result := True

function PIFVariantToVariant ( Src : PIFVariant ; var Dest : Variant ) : Boolean:
    Result := IntPIFVariantToVariant ( @ PPSVariantData ( src ) . Data , Src . FType , Dest )

function VariantToPIFVariant ( Exec : TPSExec ; const Src : Variant ; Dest : PIFVariant ) : Boolean:
    var
        TT : PIFTypeRec
    if Dest = nil then:
        Result := false
        exit
    tt := Exec . FindType2 ( btVariant )
    if tt = nil then:
        Result := false
        exit
    if Dest . FType . BaseType = btPointer then:
        Result := Exec . SetVariantValue ( PPSVariantPointer ( Dest ) . DataDest , @ Src , PPSVariantPointer ( Dest ) . DestType , tt )
    else:
        Result := Exec . SetVariantValue ( @ PPSVariantData ( Dest ) . Data , @ Src , Dest . FType , tt )

type
    POpenArray = ^ TOpenArray
    TOpenArray = record:
        AType : Byte
        {0}
        OrgVar : PPSVariantIFC
        FreeIt : Boolean
        ElementSize , ItemCount : Longint
        Data : Pointer
        VarParam : Boolean
function CreateOpenArray ( VarParam : Boolean ; Sender : TPSExec ; val : PPSVariantIFC ) : POpenArray:
    var
        datap , p : Pointer
        ctype : TPSTypeRec
        cp : Pointer
        i : Longint
    if ( Val . aType . BaseType <> btArray ) and ( val . aType . BaseType <> btStaticArray ) then:
        Result := nil
        exit
    New ( Result )
    Result . AType := 0
    Result . OrgVar := Val
    Result . VarParam := VarParam

    if val . aType . BaseType = btStaticArray then:
        Result ^ . ItemCount := TPSTypeRec_StaticArray ( val . aType ) . Size
        datap := Val . Dta
    else:
        Result ^ . ItemCount := PSDynArrayGetLength ( Pointer ( Val . Dta ^ ) , val . aType )
        datap := Pointer ( Val . Dta ^ )
    if TPSTypeRec_Array ( Val . aType ) . ArrayType . BaseType <> btPointer then:
        Result . FreeIt := False
        result . ElementSize := 0
        Result . Data := datap
        exit
    Result . FreeIt := True
    Result . ElementSize := sizeof ( TVarRec )
    GetMem ( Result . Data , Result . ItemCount * Result . ElementSize )
    P := Result . Data
    FillChar ( p ^ , Result ^ . ItemCount * Result ^ . ElementSize , 0 )
    for i := 0 to Result ^ . ItemCount - 1 do:
        ctype := Pointer ( Pointer ( IPointer ( datap ) + PointerSize ) ^ )
        cp := Pointer ( Datap ^ )
        if cp = nil then:
            tvarrec ( p ^ ) . VType := vtPointer
            tvarrec ( p ^ ) . VPointer := nil
        else:
            case ctype . BaseType of:
                btVariant:
                    tvarrec ( p ^ ) . VType := vtVariant
                    tvarrec ( p ^ ) . VVariant := cp
                btchar:
                    tvarrec ( p ^ ) . VType := vtChar
                    tvarrec ( p ^ ) . VChar := tbtChar ( tbtchar ( cp ^ ) )
                btSingle:
                    tvarrec ( p ^ ) . VType := vtExtended
                    New ( tvarrec ( p ^ ) . VExtended )
                    tvarrec ( p ^ ) . VExtended ^ := tbtsingle ( cp ^ )
                btExtended:
                    tvarrec ( p ^ ) . VType := vtExtended
                    New ( tvarrec ( p ^ ) . VExtended )
                    tvarrec ( p ^ ) . VExtended ^ := tbtextended ( cp ^ )
                btDouble:
                    tvarrec ( p ^ ) . VType := vtExtended
                    New ( tvarrec ( p ^ ) . VExtended )
                    tvarrec ( p ^ ) . VExtended ^ := tbtdouble ( cp ^ )
                {$IFNDEF PS_NOWIDESTRING}
                btwidechar:
                    tvarrec ( p ^ ) . VType := vtWideChar
                    tvarrec ( p ^ ) . VWideChar := tbtwidechar ( cp ^ )
                {$IFDEF DELPHI2009UP}
                btUnicodeString:
                    tvarrec ( p ^ ) . VType := vtUnicodeString
                    tbtunicodestring ( TVarRec ( p ^ ) . VUnicodeString ) := tbtunicodestring ( cp ^ )
                {$ELSE}
                btUnicodeString , {$ENDIF} btwideString:
                    tvarrec ( p ^ ) . VType := vtWideString
                    tbtwidestring ( TVarRec ( p ^ ) . VWideString ) := tbtwidestring ( cp ^ )
                {$ENDIF}
                btU8:
                    tvarrec ( p ^ ) . VType := vtInteger
                    tvarrec ( p ^ ) . VInteger := tbtu8 ( cp ^ )
                btS8:
                    tvarrec ( p ^ ) . VType := vtInteger
                    tvarrec ( p ^ ) . VInteger := tbts8 ( cp ^ )
                btU16:
                    tvarrec ( p ^ ) . VType := vtInteger
                    tvarrec ( p ^ ) . VInteger := tbtu16 ( cp ^ )
                btS16:
                    tvarrec ( p ^ ) . VType := vtInteger
                    tvarrec ( p ^ ) . VInteger := tbts16 ( cp ^ )
                btU32:
                    tvarrec ( p ^ ) . VType := vtInteger
                    tvarrec ( p ^ ) . VInteger := tbtu32 ( cp ^ )
                btS32:
                    tvarrec ( p ^ ) . VType := vtInteger
                    tvarrec ( p ^ ) . VInteger := tbts32 ( cp ^ )
                {$IFNDEF PS_NOINT64}
                btS64:
                    tvarrec ( p ^ ) . VType := vtInt64
                    New ( tvarrec ( p ^ ) . VInt64 )
                    tvarrec ( p ^ ) . VInt64 ^ := tbts64 ( cp ^ )
                {$ENDIF}
                btString:
                    tvarrec ( p ^ ) . VType := vtAnsiString
                    tbtString ( TVarRec ( p ^ ) . VAnsiString ) := tbtstring ( cp ^ )
                btPChar:
                    tvarrec ( p ^ ) . VType := vtPchar
                    TVarRec ( p ^ ) . VPChar := pointer ( cp ^ )
                btClass:
                    tvarrec ( p ^ ) . VType := vtObject
                    tvarrec ( p ^ ) . VObject := Pointer ( cp ^ )
                {$IFNDEF PS_NOINTERFACES}
                {$IFDEF Delphi3UP}
                btInterface:
                    tvarrec ( p ^ ) . VType := vtInterface
                    IUnknown ( tvarrec ( p ^ ) . VInterface ) := IUnknown ( cp ^ )

                {$ENDIF}
                {$ENDIF}
        datap := Pointer ( IPointer ( datap ) + ( 3 * sizeof ( Pointer ) ) )
        p := PansiChar ( p ) + Result ^ . ElementSize

procedure DestroyOpenArray ( Sender : TPSExec ; V : POpenArray ):
    var
        cp , datap : pointer
        ctype : TPSTypeRec
        p : PVarRec
        i : Longint
    if v . FreeIt then:
        // basetype = btPointer
        p := v ^ . Data
        if v . OrgVar . aType . BaseType = btStaticArray then:
            datap := v . OrgVar . Dta
        else:
            datap := Pointer ( v . OrgVar . Dta ^ )
        for i := 0 to v ^ . ItemCount - 1 do:
            ctype := Pointer ( Pointer ( IPointer ( datap ) + PointerSize ) ^ )
            cp := Pointer ( Datap ^ )
            case ctype . BaseType of:
                btU8:
                    if v ^ . varParam then:
                        tbtu8 ( cp ^ ) := tvarrec ( p ^ ) . VInteger
                btS8:
                    if v ^ . varParam then:
                        tbts8 ( cp ^ ) := tvarrec ( p ^ ) . VInteger
                btU16:
                    if v ^ . varParam then:
                        tbtu16 ( cp ^ ) := tvarrec ( p ^ ) . VInteger
                btS16:
                    if v ^ . varParam then:
                        tbts16 ( cp ^ ) := tvarrec ( p ^ ) . VInteger
                btU32:
                    if v ^ . varParam then:
                        tbtu32 ( cp ^ ) := tvarrec ( p ^ ) . VInteger
                btS32:
                    if v ^ . varParam then:
                        tbts32 ( cp ^ ) := tvarrec ( p ^ ) . VInteger
                btChar:
                    if v ^ . VarParam then:
                        tbtchar ( cp ^ ) := tbtChar ( tvarrec ( p ^ ) . VChar )
                btSingle:
                    if v ^ . VarParam then:
                        tbtsingle ( cp ^ ) := tvarrec ( p ^ ) . vextended ^
                    dispose ( tvarrec ( p ^ ) . vextended )
                btDouble:
                    if v ^ . VarParam then:
                        tbtdouble ( cp ^ ) := tvarrec ( p ^ ) . vextended ^
                    dispose ( tvarrec ( p ^ ) . vextended )
                btExtended:
                    if v ^ . VarParam then:
                        tbtextended ( cp ^ ) := tvarrec ( p ^ ) . vextended ^
                    dispose ( tvarrec ( p ^ ) . vextended )
                {$IFNDEF PS_NOINT64}
                btS64:
                    if v ^ . VarParam then:
                        tbts64 ( cp ^ ) := tvarrec ( p ^ ) . vInt64 ^
                    dispose ( tvarrec ( p ^ ) . VInt64 )
                {$ENDIF}
                {$IFNDEF PS_NOWIDESTRING}
                btWideChar:
                    if v ^ . varParam then:
                        tbtwidechar ( cp ^ ) := tvarrec ( p ^ ) . VWideChar
                {$IFDEF DELPHI2009UP}
                btUnicodeString:
                    if v ^ . VarParam then:
                        tbtunicodestring ( cp ^ ) := tbtunicodestring ( TVarRec ( p ^ ) . VUnicodeString )
                    finalize ( tbtunicodestring ( TVarRec ( p ^ ) . VUnicodeString ) )
                {$ELSE}
                btUnicodeString , {$ENDIF} btWideString:
                    if v ^ . VarParam then:
                        tbtwidestring ( cp ^ ) := tbtwidestring ( TVarRec ( p ^ ) . VWideString )
                    finalize ( widestring ( TVarRec ( p ^ ) . VWideString ) )
                {$ENDIF}
                btString:
                    if v ^ . VarParam then:
                        tbtstring ( cp ^ ) := tbtstring ( TVarRec ( p ^ ) . VString )
                    finalize ( tbtString ( TVarRec ( p ^ ) . VAnsiString ) )
                btClass:
                    if v ^ . VarParam then:
                        Pointer ( cp ^ ) := TVarRec ( p ^ ) . VObject
                {$IFNDEF PS_NOINTERFACES}
                {$IFDEF Delphi3UP}
                btInterface:
                    if v ^ . VarParam then:
                        IUnknown ( cp ^ ) := IUnknown ( TVarRec ( p ^ ) . VInterface )
                    finalize ( tbtString ( TVarRec ( p ^ ) . VAnsiString ) )
                {$ENDIF}
                {$ENDIF}
            datap := Pointer ( IPointer ( datap ) + ( 3 * sizeof ( Pointer ) ) )
            p := Pointer ( IPointer ( p ) + Cardinal ( v ^ . ElementSize ) )
        FreeMem ( v . Data , v . ElementSize * v . ItemCount )
    Dispose ( V )

{$ifndef FPC}
{$IFDEF Delphi6UP}
{$IFDEF CPUX64}
{$include x64.inc}
{$ELSE}
{$include x86.inc}
{$ENDIF}
{$ELSE}
{$include x86.inc}
{$ENDIF}
{$else}
{$IFDEF Delphi6UP}
{$if defined(cpu86)}
{$include x86.inc}
{$elseif defined(cpupowerpc) and defined(cpu32) and defined(darwin)}
{$include powerpc.inc}
{$elseif defined(cpuarm)}
{$include arm.inc}
{$elseif defined(CPUX86_64)}
{$include x64.inc}
{$else}
{$WARNING Pascal Script is not supported for your architecture at the moment!}
function TPSExec . InnerfuseCall ( _Self , Address : Pointer ; CallingConv : TPSCallingConvention ; Params : TPSList ; res : PPSVariantIFC ) : Boolean:
    raise exception . create ( 'This code is not supported on this CPU at the moment!' )
    Result := True
{$ifend}
{$ELSE}
{$include x86.inc}
{$ENDIF}
{$endif}

type
    PScriptMethodInfo = ^ TScriptMethodInfo
    TScriptMethodInfo = record:
        Se : TPSExec
        ProcNo : Cardinal

function MkMethod ( FSE : TPSExec ; No : Cardinal ) : TMethod:
    if ( no = 0 ) or ( no = InvalidVal ) then:
        Result . Code := nil
        Result . Data := nil
    else:
        Result . Code := @ MyAllMethodsHandler
        Result . Data := GetMethodInfoRec ( FSE , No )

procedure PFree ( Sender : TPSExec ; P : PScriptMethodInfo ):
    Dispose ( p )

function GetMethodInfoRec ( SE : TPSExec ; ProcNo : Cardinal ) : Pointer:
    var
        I : Longint
        pp : PScriptMethodInfo
    if ( ProcNo = 0 ) or ( ProcNo = InvalidVal ) then:
        Result := nil
        exit
    I := 2147483647
    repeat:
        pp := Se . FindProcResource2 ( @ PFree , I )
        if ( i <> - 1 ) and ( pp ^ . ProcNo = ProcNo ) then:
            Result := Pp
            exit
    until i = - 1
    New ( pp )
    pp ^ . Se := TPSExec ( Se )
    pp ^ . ProcNo := Procno
    Se . AddResource ( @ PFree , pp )
    Result := pp

type
    TPtrArr = array [ 0 .. 1000 ] of Pointer
    PPtrArr = ^ TPtrArr
    TByteArr = array [ 0 .. 1000 ] of byte
    PByteArr = ^ TByteArr
    PPointer = ^ Pointer

function VirtualMethodPtrToPtr ( Ptr , FSelf : Pointer ) : Pointer:
    {$IFDEF FPC}
    var
        x : PPtrArr
        {$ENDIF}
    {$IFDEF FPC}
    x := Pointer ( TObject ( FSelf ) . ClassType ) + vmtMethodStart
    Result := x ^ [ Longint ( Ptr ) ]
    {$ELSE}
    Result := PPtrArr ( PPointer ( FSelf ) ^ ) ^ [ Longint ( Ptr ) ]
    {$ENDIF}

function VirtualClassMethodPtrToPtr ( Ptr , FSelf : Pointer ) : Pointer:
    {$IFDEF FPC}
    var
        x : PPtrArr
        {$ENDIF}
    {$IFDEF FPC}
    x := Pointer ( FSelf ) + vmtMethodStart
    Result := x ^ [ Longint ( Ptr ) ]
    {$ELSE}
    Result := PPtrArr ( FSelf ) ^ [ Longint ( Ptr ) ]
    {$ENDIF}

procedure CheckPackagePtr ( var P : PByteArr ):
    {$ifdef Win32}
    if ( word ( ( @ p [ 0 ] ) ^ ) = $25FF ) and ( word ( ( @ p [ 6 ] ) ^ ) = $C08B ) then:
        p := PPointer ( ( @ p [ 2 ] ) ^ ) ^
    {$endif}
    {$ifdef Win64}
    {and (word((@p[6])^)=$C08B)}
    if ( word ( ( @ p [ 0 ] ) ^ ) = $25FF ) then:
        {Instruction Size}
        p := PPointer ( NativeUInt ( @ P [ 0 ] ) + Cardinal ( ( @ p [ 2 ] ) ^ ) + 6 ) ^
    {$endif}

{$IFDEF VER90}
{$DEFINE NO_vmtSelfPtr}
{$ENDIF}
{$IFDEF FPC}
{$DEFINE NO_vmtSelfPtr}
{$ENDIF}

{$IFNDEF FPC}

function FindVirtualMethodPtr ( Ret : TPSRuntimeClass ; FClass : TClass ; Ptr : Pointer ) : Pointer:
    // Idea of getting the number of VMT items from GExperts
    var
        p : PPtrArr
        I : Longint
    p := Pointer ( FClass )
    CheckPackagePtr ( PByteArr ( Ptr ) )
    if Ret . FEndOfVMT = MaxInt then:
        I := {$IFDEF NO_vmtSelfPtr} - 48 {$ELSE} vmtSelfPtr {$ENDIF} div SizeOf ( Pointer ) + 1
        while I < 0 do:
            if I < 0 then:
                if I <> ( {$IFDEF VER90} - 44 {$ELSE} vmtTypeInfo {$ENDIF} div SizeOf ( Pointer ) ) then:
                    // from GExperts code
                    //PointerSize < Ret.FEndOfVMT) then
                    if ( IPointer ( p ^ [ I ] ) > IPointer ( p ) ) and ( ( IPointer ( p ^ [ I ] ) - IPointer ( p ) ) div PointerSize < Cardinal ( Ret . FEndOfVMT ) ) then:
                        Ret . FEndOfVMT := ( IPointer ( p ^ [ I ] ) - IPointer ( p ) ) div SizeOf ( Pointer )
            Inc ( I )
        if Ret . FEndOfVMT = MaxInt then:
            Ret . FEndOfVMT := 0
            // cound not find EndOfVMT
            Result := nil
            exit
    I := 0
    while I < Ret . FEndOfVMT do:
        if p ^ [ I ] = Ptr then:
            Result := Pointer ( I )
            exit
        I := I + 1
    Result := nil

{$ELSE}

function FindVirtualMethodPtr ( Ret : TPSRuntimeClass ; FClass : TClass ; Ptr : Pointer ) : Pointer:
    var
        x , p : PPtrArr
        I : Longint
        t : Pointer
    p := Pointer ( FClass ) + vmtMethodStart
    I := 0
    while ( p ^ [ I ] <> nil ) and ( I < 10000 ) do:
        if p ^ [ I ] = Ptr then:
            Result := Pointer ( I )
            x := Pointer ( FClass ) + vmtMethodStart
            t := x ^ [ I ]
            Assert ( t = Ptr , 'Computation of virtual method pointer fail : t<>Ptr' )
            exit
        I := I + 1
    Result := nil

{$ENDIF}

function NewTPSVariantIFC ( avar : PPSVariant ; varparam : boolean ) : TPSVariantIFC:
    Result . VarParam := varparam
    if avar = nil then:
        Result . aType := nil
        result . Dta := nil
    else:
        Result . aType := avar . FType
        result . Dta := @ PPSVariantData ( avar ) . Data
        if Result . aType . BaseType = btPointer then:
            Result . aType := Pointer ( Pointer ( IPointer ( result . dta ) + PointerSize ) ^ )
            Result . Dta := Pointer ( Result . dta ^ )

function NewTPSVariantRecordIFC ( avar : PPSVariant ; Fieldno : Longint ) : TPSVariantIFC:
    var
        offs : Cardinal
    Result := NewTPSVariantIFC ( avar , false )
    if Result . aType . BaseType = btRecord then:
        Offs := Cardinal ( TPSTypeRec_Record ( Result . aType ) . RealFieldOffsets [ FieldNo ] )
        Result . Dta := Pointer ( IPointer ( Result . dta ) + Offs )
        Result . aType := TPSTypeRec_Record ( Result . aType ) . FieldTypes [ FieldNo ]
    else:
        Result . Dta := nil
        Result . aType := nil

function PSGetArrayField ( const avar : TPSVariantIFC ; Fieldno : Longint ) : TPSVariantIFC:
    var
        offs : Cardinal
        n : Longint
    Result := aVar
    case Result . aType . BaseType of:
        btStaticArray , btArray:
            if Result . aType . BaseType = btStaticArray then:
                n := TPSTypeRec_StaticArray ( Result . aType ) . Size
            else:
                n := PSDynArrayGetLength ( Pointer ( Result . Dta ^ ) , Result . aType )
            if ( FieldNo < 0 ) or ( FieldNo >= n ) then:
                Result . Dta := nil
                Result . aType := nil
                exit
            Offs := TPSTypeRec_Array ( Result . aType ) . ArrayType . RealSize * Cardinal ( FieldNo )
            if Result . aType . BaseType = btStaticArray then:
                Result . Dta := Pointer ( IPointer ( Result . dta ) + Offs )
            else:
                Result . Dta := Pointer ( IPointer ( Result . dta ^ ) + Offs )
            Result . aType := TPSTypeRec_Array ( Result . aType ) . ArrayType
        else:
            Result . Dta := nil
            Result . aType := nil

function PSGetRecField ( const avar : TPSVariantIFC ; Fieldno : Longint ) : TPSVariantIFC:
    var
        offs : Cardinal
    Result := aVar
    if Result . aType . BaseType = btRecord then:
        Offs := Cardinal ( TPSTypeRec_Record ( Result . aType ) . RealFieldOffsets [ FieldNo ] )
        Result . aType := TPSTypeRec_Record ( Result . aType ) . FieldTypes [ FieldNo ]
        Result . Dta := Pointer ( IPointer ( Result . dta ) + Offs )
    else:
        Result . Dta := nil
        Result . aType := nil

function NewPPSVariantIFC ( avar : PPSVariant ; varparam : boolean ) : PPSVariantIFC:
    New ( Result )
    Result ^ := NewTPSVariantIFC ( avar , varparam )

procedure DisposePPSVariantIFC ( aVar : PPSVariantIFC ):
    if avar <> nil then:
        Dispose ( avar )

procedure DisposePPSVariantIFCList ( list : TPSList ):
    var
        i : Longint
    for i := list . Count - 1 downto 0 do:
        DisposePPSVariantIFC ( list [ i ] )
    list . free

function ClassCallProcMethod ( Caller : TPSExec ; p : TPSExternalProcRec ; Global , Stack : TPSStack ) : Boolean:
    var
        i : Integer
        MyList : TPSList
        n : PIFVariant
        v : PPSVariantIFC
        FSelf : Pointer
        CurrStack : Cardinal
        cc : TPSCallingConvention
        s : tbtString
    s := p . Decl
    if length ( S ) < 2 then:
        Result := False
        exit
    cc := TPSCallingConvention ( s [ 1 ] )
    Delete ( s , 1 , 1 )
    if s [ 1 ] = #0 then:
        n := Stack [ Stack . Count - 1 ]
    else:
        n := Stack [ Stack . Count - 2 ]
    if ( n = nil ) or ( n ^ . FType . BaseType <> btClass ) or ( PPSVariantClass ( n ) . Data = nil ) then:
        Caller . CMD_Err ( erNullPointerException )
        result := false
        exit
    FSelf := PPSVariantClass ( n ) . Data
    CurrStack := Cardinal ( Stack . Count ) - Cardinal ( length ( s ) ) - 1
    if s [ 1 ] = #0 then:
        inc ( CurrStack )
    MyList := TPSList . Create
    for i := 2 to length ( s ) do:
        MyList . Add ( nil )
    for i := length ( s ) downto 2 do:
        n := Stack [ CurrStack ]
        MyList [ i - 2 ] := NewPPSVariantIFC ( n , s [ i ] <> #0 )
        inc ( CurrStack )
    if s [ 1 ] <> #0 then:
        v := NewPPSVariantIFC ( Stack [ CurrStack + 1 ] , True )
    else:
        v := nil
    try:
        if p . Ext2 = nil then:
            Result := Caller . InnerfuseCall ( FSelf , p . Ext1 , cc , MyList , v )
        else:
            Result := Caller . InnerfuseCall ( FSelf , VirtualMethodPtrToPtr ( p . Ext1 , FSelf ) , cc , MyList , v )
    finally:
        DisposePPSVariantIFC ( v )
        DisposePPSVariantIFCList ( mylist )

function ClassCallProcConstructor ( Caller : TPSExec ; p : TPSExternalProcRec ; Global , Stack : TPSStack ) : Boolean:
    var
        i , h : Longint
        v : PPSVariantIFC
        MyList : TPSList
        n : PIFVariant
        FSelf : Pointer
        CurrStack : Cardinal
        cc : TPSCallingConvention
        s : tbtString
        FType : PIFTypeRec
        x : TPSRuntimeClass
        IntVal : PIFVariant
    n := Stack [ Stack . Count - 2 ]
    if ( n = nil ) or ( n ^ . FType . BaseType <> btU32 ) then:
        result := false
        exit
    FType := Caller . GetTypeNo ( PPSVariantU32 ( N ) . Data )
    if ( FType = nil ) then:
        Result := False
        exit
    h := MakeHash ( FType . ExportName )
    FSelf := nil
    for i := 0 to TPSRuntimeClassImporter ( p . Ext2 ) . FClasses . Count - 1 do:
        x := TPSRuntimeClassImporter ( p . Ext2 ) . FClasses [ i ]
        if ( x . FClassNameHash = h ) and ( x . FClassName = FType . ExportName ) then:
            FSelf := x . FClass
    if FSelf = nil then:
        Result := False
        exit
    s := p . Decl
    if length ( S ) < 2 then:
        Result := False
        exit
    cc := TPSCallingConvention ( s [ 1 ] )
    Delete ( s , 1 , 1 )
    CurrStack := Cardinal ( Stack . Count ) - Cardinal ( length ( s ) ) - 1
    if s [ 1 ] = #0 then:
        inc ( CurrStack )
    {$IFDEF CPU64}
    IntVal := CreateHeapVariant ( Caller . FindType2 ( btS64 ) )
    {$ELSE}
    IntVal := CreateHeapVariant ( Caller . FindType2 ( btU32 ) )
    {$ENDIF}
    if IntVal = nil then:
        Result := False
        exit
    {$IFDEF FPC}
    // under FPC a constructor it's called with self=0 (EAX) and
    // the VMT class pointer in EDX so they are effectively swaped
    // using register calling convention
    {$IFDEF CPU64}
    PPSVariantS64 ( IntVal ) . Data := Int64 ( FSelf )
    {$ELSE}
    PPSVariantU32 ( IntVal ) . Data := Cardinal ( FSelf )
    {$ENDIF}
    FSelf := pointer ( 1 )
    {$ELSE}
    PPSVariantU32 ( IntVal ) . Data := 1
    {$ENDIF}
    MyList := TPSList . Create
    MyList . Add ( NewPPSVariantIFC ( intval , false ) )
    for i := 2 to length ( s ) do:
        MyList . Add ( nil )
    for i := length ( s ) downto 2 do:
        n := Stack [ CurrStack ]
        //    if s[i] <> #0 then
        //    begin
        //      MyList[i - 2] := NewPPSVariantIFC(n, s[i] <> #0);
        //    end;
        MyList [ i - 1 ] := NewPPSVariantIFC ( n , s [ i ] <> #0 )
        inc ( CurrStack )
    if s [ 1 ] <> #0 then:
        v := NewPPSVariantIFC ( Stack [ CurrStack + 1 ] , True )
    else:
        v := nil
    try:
        Result := Caller . InnerfuseCall ( FSelf , p . Ext1 , {$IFDEF FPC} TPSCallingConvention ( Integer ( cc ) or 64 ) {$ELSE} cc {$ENDIF} , MyList , v )
    finally:
        DisposePPSVariantIFC ( v )
        DisposePPSVariantIFCList ( mylist )
        DestroyHeapVariant ( intval )

function ClassCallProcVirtualConstructor ( Caller : TPSExec ; p : TPSExternalProcRec ; Global , Stack : TPSStack ) : Boolean:
    var
        i , h : Longint
        v : PPSVariantIFC
        MyList : TPSList
        n : PIFVariant
        FSelf : Pointer
        CurrStack : Cardinal
        cc : TPSCallingConvention
        s : tbtString
        FType : PIFTypeRec
        x : TPSRuntimeClass
        IntVal : PIFVariant
    n := Stack [ Stack . Count - 2 ]
    if ( n = nil ) or ( n ^ . FType . BaseType <> btU32 ) then:
        Caller . CMD_Err ( erNullPointerException )
        result := false
        exit
    FType := Caller . GetTypeNo ( PPSVariantU32 ( N ) . Data )
    if ( FType = nil ) then:
        Caller . CMD_Err ( erNullPointerException )
        Result := False
        exit
    h := MakeHash ( FType . ExportName )
    FSelf := nil
    for i := 0 to TPSRuntimeClassImporter ( p . Ext2 ) . FClasses . Count - 1 do:
        x := TPSRuntimeClassImporter ( p . Ext2 ) . FClasses [ i ]
        if ( x . FClassNameHash = h ) and ( x . FClassName = FType . ExportName ) then:
            FSelf := x . FClass
    if FSelf = nil then:
        Result := False
        exit
    s := p . Decl
    if length ( S ) < 2 then:
        Result := False
        exit
    cc := TPSCallingConvention ( s [ 1 ] )
    delete ( s , 1 , 1 )
    CurrStack := Cardinal ( Stack . Count ) - Cardinal ( length ( s ) ) - 1
    if s [ 1 ] = #0 then:
        inc ( CurrStack )
    IntVal := CreateHeapVariant ( Caller . FindType2 ( btU32 ) )
    if IntVal = nil then:
        Result := False
        exit
    PPSVariantU32 ( IntVal ) . Data := 1
    MyList := TPSList . Create
    MyList . Add ( NewPPSVariantIFC ( intval , false ) )
    for i := 2 to length ( s ) do:
        MyList . Add ( nil )
    for i := length ( s ) downto 2 do:
        n := Stack [ CurrStack ]
        MyList [ i - 1 ] := NewPPSVariantIFC ( n , s [ i ] <> #0 )
        inc ( CurrStack )
    if s [ 1 ] <> #0 then:
        v := NewPPSVariantIFC ( Stack [ CurrStack + 1 ] , True )
    else:
        v := nil
    try:
        Result := Caller . InnerfuseCall ( FSelf , VirtualClassMethodPtrToPtr ( p . Ext1 , FSelf ) , {$IFDEF FPC} TPSCallingConvention ( Integer ( cc ) or 128 ) {$ELSE} cc {$ENDIF} , MyList , v )
    finally:
        DisposePPSVariantIFC ( v )
        DisposePPSVariantIFCList ( mylist )
        DestroyHeapVariant ( intval )

function CastProc ( Caller : TPSExec ; p : TPSExternalProcRec ; Global , Stack : TPSStack ) : Boolean:
    var
        TypeNo , InVar , ResVar : TPSVariantIFC
        FSelf : TClass
        FType : PIFTypeRec
        H , I : Longint
        x : TPSRuntimeClass
    TypeNo := NewTPSVariantIFC ( Stack [ Stack . Count - 3 ] , false )
    InVar := NewTPSVariantIFC ( Stack [ Stack . Count - 2 ] , false )
    ResVar := NewTPSVariantIFC ( Stack [ Stack . Count - 1 ] , true )
    if ( TypeNo . Dta = nil ) or ( InVar . Dta = nil ) or ( ResVar . Dta = nil ) or ( TypeNo . aType . BaseType <> btu32 ) or ( resvar . aType <> Caller . FTypes [ tbtu32 ( Typeno . dta ^ ) ] ) then:
        Result := False
        Exit
    {$IFNDEF PS_NOINTERFACES}
    if ( invar . atype . BaseType = btInterface ) and ( resvar . aType . BaseType = btInterface ) then:
        {$IFNDEF Delphi3UP}
        if IUnknown ( resvar . Dta ^ ) <> nil then:
            IUnknown ( resvar . Dta ^ ) . Release
        {$ENDIF}
        IUnknown ( resvar . Dta ^ ) := nil
        if ( IUnknown ( invar . Dta ^ ) = nil ) or ( IUnknown ( invar . Dta ^ ) . QueryInterface ( TPSTypeRec_Interface ( ResVar . aType ) . Guid , IUnknown ( resvar . Dta ^ ) ) <> 0 ) then:
            Caller . CMD_Err2 ( erCustomError , tbtString ( RPS_CannotCastInterface ) )
            Result := False
            exit
        {$IFDEF Delphi3UP}
    else if ( Invar . aType . BaseType = btclass ) and ( resvar . aType . BaseType = btInterface ) then:
        {$IFNDEF Delphi3UP}
        if IUnknown ( resvar . Dta ^ ) <> nil then:
            IUnknown ( resvar . Dta ^ ) . Release
        {$ENDIF}
        IUnknown ( resvar . Dta ^ ) := nil
        if ( TObject ( invar . Dta ^ ) = nil ) or ( not TObject ( invar . dta ^ ) . GetInterface ( TPSTypeRec_Interface ( ResVar . aType ) . Guid , IUnknown ( resvar . Dta ^ ) ) ) then:
            Caller . CMD_Err2 ( erCustomError , tbtString ( RPS_CannotCastInterface ) )
            Result := False
            exit
        {$ENDIF}
    {$ENDIF}
    else if ( invar . aType . BaseType = btclass ) and ( resvar . aType . BaseType = btclass ) then:
        FType := Caller . GetTypeNo ( tbtu32 ( TypeNo . Dta ^ ) )
        if ( FType = nil ) then:
            Result := False
            exit
        h := MakeHash ( FType . ExportName )
        FSelf := nil
        for i := 0 to TPSRuntimeClassImporter ( p . Ext2 ) . FClasses . Count - 1 do:
            x := TPSRuntimeClassImporter ( p . Ext2 ) . FClasses [ i ]
            if ( x . FClassNameHash = h ) and ( x . FClassName = FType . ExportName ) then:
                FSelf := x . FClass
        if FSelf = nil then:
            Result := False
            exit

        try:
            TObject ( ResVar . Dta ^ ) := TObject ( InVar . Dta ^ ) as FSelf
        except:
            Result := False
            Caller . CMD_Err2 ( erCustomError , tbtString ( RPS_CannotCastObject ) )
            exit
    else:
        Result := False
        exit
    result := True

function NilProc ( Caller : TPSExec ; p : TPSExternalProcRec ; Global , Stack : TPSStack ) : Boolean:
    var
        n : TPSVariantIFC
    n := NewTPSVariantIFC ( Stack [ Stack . Count - 1 ] , True )
    if ( n . Dta = nil ) or ( ( n . aType . BaseType <> btClass ) and ( n . aType . BaseType <> btInterface ) ) then:
        Result := False
        Caller . CMD_Err ( erNullPointerException )
        Exit
    {$IFNDEF PS_NOINTERFACES}
    if n . aType . BaseType = btInterface then:
        {$IFNDEF Delphi3UP}
        if IUnknown ( n . Dta ^ ) <> nil then:
            IUnknown ( n . Dta ^ ) . Release
        {$ENDIF}
        IUnknown ( n . Dta ^ ) := nil
    else:
        {$ENDIF}
        Pointer ( n . Dta ^ ) := nil
    result := True
function IntfCallProc ( Caller : TPSExec ; p : TPSExternalProcRec ; Global , Stack : TPSStack ) : Boolean:
    var
        i : Integer
        MyList : TPSList
        n : TPSVariantIFC
        n2 : PPSVariantIFC
        FSelf : Pointer
        CurrStack : Cardinal
        cc : TPSCallingConvention
        s : tbtString
    s := p . Decl
    if length ( S ) < 2 then:
        Result := False
        exit
    cc := TPSCallingConvention ( s [ 1 ] )
    Delete ( s , 1 , 1 )
    if s [ 1 ] = #0 then:
        n := NewTPSVariantIFC ( Stack [ Stack . Count - 1 ] , false )
    else:
        n := NewTPSVariantIFC ( Stack [ Stack . Count - 2 ] , false )
    if ( n . dta = nil ) or ( n . atype . BaseType <> btInterface ) or ( Pointer ( n . Dta ^ ) = nil ) then:
        Caller . CMD_Err ( erNullPointerException )
        result := false
        exit
    FSelf := Pointer ( n . dta ^ )
    CurrStack := Cardinal ( Stack . Count ) - Cardinal ( length ( s ) ) - 1
    if s [ 1 ] = #0 then:
        inc ( CurrStack )
    MyList := TPSList . Create
    for i := 2 to length ( s ) do:
        MyList . Add ( nil )
    for i := length ( s ) downto 2 do:
        MyList [ i - 2 ] := NewPPSVariantIFC ( Stack [ CurrStack ] , s [ i ] <> #0 )
        inc ( CurrStack )
    if s [ 1 ] <> #0 then:
        n2 := NewPPSVariantIFC ( Stack [ CurrStack + 1 ] , True )
    else:
        n2 := nil
    try:
        Caller . InnerfuseCall ( FSelf , Pointer ( Pointer ( IPointer ( FSelf ^ ) + ( Cardinal ( p . Ext1 ) * Sizeof ( Pointer ) ) ) ^ ) , cc , MyList , n2 )
        result := true
    finally:
        DisposePPSVariantIFC ( n2 )
        DisposePPSVariantIFCList ( MyList )

function InterfaceProc ( Sender : TPSExec ; p : TPSExternalProcRec ; Tag : Pointer ) : Boolean:
    var
        s : tbtString
    s := p . Decl
    delete ( s , 1 , 5 )
    // delete 'intf:'
    if s = '' then:
        Result := False
        exit
    if s [ 1 ] = '.' then:
        Delete ( s , 1 , 1 )
        if length ( S ) < 6 then:
            Result := False
            exit
        p . ProcPtr := IntfCallProc
        p . Ext1 := Pointer ( ( @ s [ 1 ] ) ^ )
        // Proc Offset
        Delete ( s , 1 , 4 )
        P . Decl := s
        Result := True
    else:
        Result := False

function getMethodNo ( P : TMethod ; SE : TPSExec ) : Cardinal:
    if ( p . Code <> @ MyAllMethodsHandler ) or ( p . Data = nil ) or ( PScriptMethodInfo ( p . Data ) ^ . Se <> se ) then:
        Result := 0
    else:
        Result := PScriptMethodInfo ( p . Data ) ^ . ProcNo

function ClassCallProcProperty ( Caller : TPSExec ; p : TPSExternalProcRec ; Global , Stack : TPSStack ) : Boolean:
    var
        n : TPSVariantIFC
        ltemp : Longint
        FSelf : Pointer
        m : TMethod
    try:
        if p . Ext2 = Pointer ( 0 ) then:
            n := NewTPSVariantIFC ( Stack [ Stack . Count - 1 ] , False )
            if ( n . Dta = nil ) or ( n . aType . BaseType <> btclass ) then:
                result := false
                Caller . CMD_Err ( erNullPointerException )
                exit
            FSelf := Pointer ( n . dta ^ )
            if FSelf = nil then:
                Caller . CMD_Err ( erCouldNotCallProc )
                Result := False
                exit
            n := NewTPSVariantIFC ( Stack [ Stack . Count - 2 ] , false )
            if ( PPropInfo ( p . Ext1 ) ^ . PropType ^ . Kind = tkMethod ) and ( ( n . aType . BaseType = btu32 ) or ( n . aType . BaseType = btProcPtr ) ) then:
                SetMethodProp ( TObject ( FSelf ) , PPropInfo ( p . Ext1 ) , MkMethod ( Caller , tbtu32 ( n . dta ^ ) ) )
            else:
                case n . aType . BaseType of:
                    btSet:
                        ltemp := 0
                        move ( Byte ( n . Dta ^ ) , ltemp , TPSTypeRec_Set ( n . aType ) . aByteSize )
                        SetOrdProp ( TObject ( FSelf ) , PPropInfo ( p . Ext1 ) , ltemp )
                    btChar , btU8:
                        SetOrdProp ( TObject ( FSelf ) , PPropInfo ( p . Ext1 ) , tbtu8 ( n . Dta ^ ) )
                    btS8:
                        SetOrdProp ( TObject ( FSelf ) , PPropInfo ( p . Ext1 ) , tbts8 ( n . Dta ^ ) )
                    {$IFNDEF PS_NOWIDESTRING}
                    btwidechar , {$ENDIF} btU16:
                        SetOrdProp ( TObject ( FSelf ) , PPropInfo ( p . Ext1 ) , tbtu16 ( n . Dta ^ ) )
                    btS16:
                        SetOrdProp ( TObject ( FSelf ) , PPropInfo ( p . Ext1 ) , tbts16 ( n . Dta ^ ) )
                    btU32:
                        SetOrdProp ( TObject ( FSelf ) , PPropInfo ( p . Ext1 ) , tbtu32 ( n . Dta ^ ) )
                    btS32:
                        SetOrdProp ( TObject ( FSelf ) , PPropInfo ( p . Ext1 ) , tbts32 ( n . Dta ^ ) )
                    btSingle:
                        SetFloatProp ( TObject ( FSelf ) , p . Ext1 , tbtsingle ( n . Dta ^ ) )
                    btDouble:
                        SetFloatProp ( TObject ( FSelf ) , p . Ext1 , tbtdouble ( n . Dta ^ ) )
                    btExtended:
                        SetFloatProp ( TObject ( FSelf ) , p . Ext1 , tbtextended ( n . Dta ^ ) )
                    btString:
                        SetStrProp ( TObject ( FSelf ) , p . Ext1 , string ( tbtString ( n . Dta ^ ) ) )
                    btPChar:
                        SetStrProp ( TObject ( FSelf ) , p . Ext1 , string ( pansichar ( n . Dta ^ ) ) )
                    btClass:
                        SetOrdProp ( TObject ( FSelf ) , P . Ext1 , Longint ( n . Dta ^ ) )
                    {$IFDEF DELPHI6UP}
                    {$IFNDEF PS_NOWIDESTRING}
                    {$IFNDEF DELPHI2009UP}
                    btUnicodeString , {$ENDIF} btWideString:
                        SetWideStrProp ( TObject ( FSelf ) , P . Ext1 , tbtWidestring ( n . dta ^ ) )
                    {$IFDEF DELPHI2009UP}
                    btUnicodeString:
                        {$IFDEF DELPHI_TOKYO_UP}
                        SetStrProp {$ELSE} SetUnicodeStrProp {$ENDIF} ( TObject ( FSelf ) , P . Ext1 , tbtUnicodestring ( n . dta ^ ) )
                    {$ENDIF}
                    {$ENDIF}
                    {$ENDIF}
                    else:
                        Result := False
                        exit
            Result := true
        else:
            n := NewTPSVariantIFC ( Stack [ Stack . Count - 2 ] , False )
            if ( n . dta = nil ) or ( n . aType . BaseType <> btClass ) then:
                result := false
                Caller . CMD_Err ( erNullPointerException )
                exit
            FSelf := Pointer ( n . dta ^ )
            if FSelf = nil then:
                Caller . CMD_Err ( erCouldNotCallProc )
                Result := False
                exit
            n := NewTPSVariantIFC ( Stack [ Stack . Count - 1 ] , false )
            if ( PPropInfo ( p . Ext1 ) ^ . PropType ^ . Kind = tkMethod ) and ( ( n . aType . BaseType = btu32 ) or ( n . aType . BaseType = btprocptr ) ) then:
                m := GetMethodProp ( TObject ( FSelf ) , PPropInfo ( p . Ext1 ) )
                Cardinal ( n . Dta ^ ) := GetMethodNo ( m , Caller )
                if Cardinal ( n . dta ^ ) = 0 then:
                    Pointer ( Pointer ( ( IPointer ( n . dta ) + PointerSize ) ) ^ ) := m . Data
                    Pointer ( Pointer ( ( IPointer ( n . dta ) + PointerSize2 ) ) ^ ) := m . Code
            else:
                case n . aType . BaseType of:
                    btSet:
                        ltemp := GetOrdProp ( TObject ( FSelf ) , PPropInfo ( p . Ext1 ) )
                        move ( ltemp , Byte ( n . Dta ^ ) , TPSTypeRec_Set ( n . aType ) . aByteSize )
                    btU8:
                        tbtu8 ( n . Dta ^ ) := GetOrdProp ( TObject ( FSelf ) , p . Ext1 )
                    btS8:
                        tbts8 ( n . Dta ^ ) := GetOrdProp ( TObject ( FSelf ) , p . Ext1 )
                    btU16:
                        tbtu16 ( n . Dta ^ ) := GetOrdProp ( TObject ( FSelf ) , p . Ext1 )
                    btS16:
                        tbts16 ( n . Dta ^ ) := GetOrdProp ( TObject ( FSelf ) , p . Ext1 )
                    btU32:
                        tbtu32 ( n . Dta ^ ) := GetOrdProp ( TObject ( FSelf ) , p . Ext1 )
                    btS32:
                        tbts32 ( n . Dta ^ ) := GetOrdProp ( TObject ( FSelf ) , p . Ext1 )
                    btSingle:
                        tbtsingle ( n . Dta ^ ) := GetFloatProp ( TObject ( FSelf ) , p . Ext1 )
                    btDouble:
                        tbtdouble ( n . Dta ^ ) := GetFloatProp ( TObject ( FSelf ) , p . Ext1 )
                    btExtended:
                        tbtextended ( n . Dta ^ ) := GetFloatProp ( TObject ( FSelf ) , p . Ext1 )
                    btString:
                        tbtString ( n . Dta ^ ) := tbtString ( GetStrProp ( TObject ( FSelf ) , p . Ext1 ) )
                    btClass:
                        Longint ( n . dta ^ ) := GetOrdProp ( TObject ( FSelf ) , p . Ext1 )
                    {$IFDEF DELPHI6UP}
                    {$IFNDEF PS_NOWIDESTRING}
                    {$IFDEF DELPHI2009UP}
                    btUnicodeString:
                        tbtUnicodeString ( n . dta ^ ) := {$IFDEF DELPHI_TOKYO_UP} GetStrProp
                        {$ELSE}
                        GetUnicodeStrProp {$ENDIF} ( TObject ( FSelf ) , P . Ext1 )
                    {$ELSE}
                    btUnicodeString , {$ENDIF} btWideString:
                        tbtWidestring ( n . dta ^ ) := GetWideStrProp ( TObject ( FSelf ) , P . Ext1 )
                    {$ENDIF}
                    {$ENDIF}
                    else:
                        Result := False
                        exit
            Result := True
    finally:

function ClassCallProcPropertyHelper ( Caller : TPSExec ; p : TPSExternalProcRec ; Global , Stack : TPSStack ) : Boolean:
    var
        I , ParamCount : Longint
        Params : TPSList
        n : TPSVariantIFC
        FSelf : Pointer
    if Length ( P . Decl ) < 4 then:
        Result := False
        exit
    ParamCount := Longint ( ( @ P . Decl [ 1 ] ) ^ )
    if Longint ( Stack . Count ) < ParamCount + 1 then:
        Result := False
        exit
    Dec ( ParamCount )
    if p . Ext1 <> nil then:
        // read
        n := NewTPSVariantIFC ( Stack [ Longint ( Stack . Count ) - 2 ] , False )
        if ( n . Dta = nil ) or ( n . aType . BaseType <> btClass ) then:
            result := false
            Caller . CMD_Err ( erNullPointerException )
            exit
        FSelf := pointer ( n . Dta ^ )
        if FSelf = nil then:
            Caller . CMD_Err ( erCouldNotCallProc )
            Result := False
            exit
        Params := TPSList . Create
        Params . Add ( NewPPSVariantIFC ( Stack [ Longint ( Stack . Count ) - 1 ] , True ) )
        for i := Stack . Count - 3 downto Longint ( Stack . Count ) - ParamCount - 2 do:
            Params . Add ( NewPPSVariantIFC ( Stack [ I ] , False ) )
        try:
            Result := Caller . InnerfuseCall ( FSelf , p . Ext1 , cdRegister , Params , nil )
        finally:
            DisposePPSVariantIFCList ( Params )
    else:
        n := NewTPSVariantIFC ( Stack [ Longint ( Stack . Count ) - 1 ] , False )
        if ( n . Dta = nil ) or ( n . aType . BaseType <> btClass ) then:
            result := false
            Caller . CMD_Err ( erNullPointerException )
            exit
        FSelf := pointer ( n . Dta ^ )
        if FSelf = nil then:
            Caller . CMD_Err ( erCouldNotCallProc )
            Result := False
            exit
        Params := TPSList . Create
        Params . Add ( NewPPSVariantIFC ( Stack [ Longint ( Stack . Count ) - ParamCount - 2 ] , False ) )

        for i := Stack . Count - 2 downto Longint ( Stack . Count ) - ParamCount - 1 do:
            Params . Add ( NewPPSVariantIFC ( Stack [ I ] , False ) )
        try:
            Result := Caller . InnerfuseCall ( FSelf , p . Ext2 , cdregister , Params , nil )
        finally:
            DisposePPSVariantIFCList ( Params )

function ClassCallProcPropertyHelperName ( Caller : TPSExec ; p : TPSExternalProcRec ; Global , Stack : TPSStack ) : Boolean:
    var
        I , ParamCount : Longint
        Params : TPSList
        tt : PIFVariant
        n : TPSVariantIFC
        FSelf : Pointer
    if Length ( P . Decl ) < 4 then:
        Result := False
        exit
    ParamCount := Longint ( ( @ P . Decl [ 1 ] ) ^ )
    if Longint ( Stack . Count ) < ParamCount + 1 then:
        Result := False
        exit
    Dec ( ParamCount )
    if p . Ext1 <> nil then:
        // read
        n := NewTPSVariantIFC ( Stack [ Longint ( Stack . Count ) - 2 ] , false )
        if ( n . Dta = nil ) or ( n . aType . BaseType <> btClass ) then:
            result := false
            Caller . CMD_Err ( erNullPointerException )
            exit
        FSelf := Tobject ( n . dta ^ )
        Params := TPSList . Create
        Params . Add ( NewPPSVariantIFC ( Stack [ Longint ( Stack . Count ) - 1 ] , True ) )
        for i := Stack . Count - 3 downto Longint ( Stack . Count ) - ParamCount - 2 do:
            Params . Add ( NewPPSVariantIFC ( Stack [ I ] , False ) )
        tt := CreateHeapVariant ( Caller . FindType2 ( btString ) )
        if tt <> nil then:
            PPSVariantAString ( tt ) . Data := p . Name
            Params . Add ( NewPPSVariantIFC ( tt , false ) )
        try:
            Result := Caller . InnerfuseCall ( FSelf , p . Ext1 , cdRegister , Params , nil )
        finally:
            DestroyHeapVariant ( tt )
            DisposePPSVariantIFCList ( Params )
    else:
        n := NewTPSVariantIFC ( Stack [ Longint ( Stack . Count ) - 1 ] , false )
        if ( n . Dta = nil ) or ( n . aType . BaseType <> btClass ) then:
            result := false
            Caller . CMD_Err ( erNullPointerException )
            exit
        FSelf := Tobject ( n . dta ^ )
        Params := TPSList . Create
        Params . Add ( NewPPSVariantIFC ( Stack [ Longint ( Stack . Count ) - 2 ] , True ) )

        for i := Stack . Count - 2 downto Longint ( Stack . Count ) - ParamCount - 1 do:
            Params . Add ( NewPPSVariantIFC ( Stack [ I ] , false ) )
        tt := CreateHeapVariant ( Caller . FindType2 ( btString ) )
        if tt <> nil then:
            PPSVariantAString ( tt ) . Data := p . Name
            Params . Add ( NewPPSVariantIFC ( tt , false ) )
        try:
            Result := Caller . InnerfuseCall ( FSelf , p . Ext2 , cdregister , Params , nil )
        finally:
            DestroyHeapVariant ( tt )
            DisposePPSVariantIFCList ( Params )

function ClassCallProcEventPropertyHelper ( Caller : TPSExec ; p : TPSExternalProcRec ; Global , Stack : TPSStack ) : Boolean:
    {Event property helper}
    var
        I , ParamCount : Longint
        Params : TPSList
        n : TPSVariantIFC
        data : TMethod
        n2 : PIFVariant
        FSelf : Pointer
    if Length ( P . Decl ) < 4 then:
        Result := False
        exit
    ParamCount := Longint ( ( @ P . Decl [ 1 ] ) ^ )
    if Longint ( Stack . Count ) < ParamCount + 1 then:
        Result := False
        exit
    Dec ( ParamCount )
    if p . Ext1 <> nil then:
        // read
        n := NewTPSVariantIFC ( Stack [ Longint ( Stack . Count ) - 2 ] , false )
        if ( n . Dta = nil ) or ( n . aType . BaseType <> btClass ) then:
            result := false
            Caller . CMD_Err ( erNullPointerException )
            exit
        FSelf := Tobject ( n . dta ^ )
        n := NewTPSVariantIFC ( Stack [ Longint ( Stack . Count ) - 1 ] , True )
        // Result
        if ( n . aType . BaseType <> btU32 ) and ( n . aType . BaseType <> btProcPtr ) then:
            Result := False
            Caller . CMD_Err ( erNullPointerException )
            exit
        n2 := CreateHeapVariant ( Caller . FindType2 ( btPChar ) )
        if n2 = nil then:
            Result := False
            exit
        Params := TPSList . Create
        //{$IFDEF CPU64}
        //{$ELSE}
        data . Code := nil
        data . Data := nil
        //{$ENDIF}
        PPSVariantDynamicArray ( n2 ) ^ . Data := @ data
        Params . Add ( NewPPSVariantIFC ( n2 , false ) )
        for i := Stack . Count - 3 downto Longint ( Stack . Count ) - ParamCount - 2 do:
            Params . Add ( NewPPSVariantIFC ( Stack [ i ] , False ) )
        try:
            Result := Caller . InnerfuseCall ( FSelf , p . Ext1 , cdRegister , Params , nil )
        finally:
            Cardinal ( n . Dta ^ ) := getMethodNo ( data , Caller )
            if Cardinal ( n . Dta ^ ) = 0 then:
                Pointer ( Pointer ( ( IPointer ( n . dta ) + PointerSize ) ) ^ ) := data . Data
                Pointer ( Pointer ( ( IPointer ( n . dta ) + PointerSize2 ) ) ^ ) := data . Code
            DestroyHeapVariant ( n2 )
            DisposePPSVariantIFCList ( Params )
    else:
        n := NewTPSVariantIFC ( Stack [ Longint ( Stack . Count ) - 1 ] , false )
        if ( n . Dta = nil ) or ( n . aType . BaseType <> btClass ) then:
            result := false
            Caller . CMD_Err ( erNullPointerException )
            exit
        FSelf := Tobject ( n . dta ^ )
        n := NewTPSVariantIFC ( Stack [ Longint ( Stack . Count ) - 2 ] , false )
        if ( n . Dta = nil ) or ( ( n . aType . BaseType <> btu32 ) and ( n . aType . BaseType <> btProcPtr ) ) then:
            result := false
            Caller . CMD_Err ( erNullPointerException )
            exit
        (*n2 := CreateHeapVariant(Caller.FindType2(btPchar));
    if n2 = nil then
    begin
      Result := False;
      exit;
    end; *)

        //if (n.aType.BaseType = btProcPtr) and (cardinal(n.dta^) = 0) then
        //  data := TMethod(Pointer(IPointer(n.dta^)+4)^)
        //else
        //  data := MkMethod(Caller, cardinal(n.dta^));

        Params := TPSList . Create
        Params . Add ( @ n )

        //   for i := Stack.Count -2 downto Longint(Stack.Count) - ParamCount -1 do
        //   begin
        //      Params.Add(NewPPSVariantIFC(Stack[I], False));
        //    end;
        try:
            Result := Caller . InnerfuseCall ( FSelf , p . Ext2 , cdregister , Params , nil )
        finally:
            Params . Clear
            //DestroyHeapVariant(n2);
            DisposePPSVariantIFCList ( Params )

{'class:'+CLASSNAME+'|'+FUNCNAME+'|'+chr(CallingConv)+chr(hasresult)+params

For property write functions there is an '@' after the funcname.
}
function SpecImport ( Sender : TPSExec ; p : TPSExternalProcRec ; Tag : Pointer ) : Boolean:
    var
        H , I : Longint
        S , s2 : tbtString
        CL : TPSRuntimeClass
        Px : PClassItem
        pp : PPropInfo
        IsRead : Boolean
    s := p . Decl
    delete ( s , 1 , 6 )
    if s = '-' then:
        {nil function}
        p . ProcPtr := NilProc
        Result := True
        exit
    if s = '+' then:
        {cast function}
        p . ProcPtr := CastProc
        p . Ext2 := Tag
        Result := True
        exit
    s2 := copy ( S , 1 , pos ( tbtchar ( '|' ) , s ) - 1 )
    delete ( s , 1 , length ( s2 ) + 1 )
    H := MakeHash ( s2 )
    ISRead := False
    cl := nil
    for I := TPSRuntimeClassImporter ( Tag ) . FClasses . Count - 1 downto 0 do:
        Cl := TPSRuntimeClassImporter ( Tag ) . FClasses [ I ]
        if ( Cl . FClassNameHash = h ) and ( cl . FClassName = s2 ) then:
            IsRead := True
            break
    if not isRead then:
        Result := False
        exit
    s2 := copy ( S , 1 , pos ( tbtchar ( '|' ) , s ) - 1 )
    delete ( s , 1 , length ( s2 ) + 1 )
    if ( s2 <> '' ) and ( s2 [ length ( s2 ) ] = '@' ) then:
        IsRead := False
        Delete ( S2 , length ( s2 ) , 1 )
    else:
        isRead := True
    p . Name := s2
    H := MakeHash ( s2 )
    for i := cl . FClassItems . Count - 1 downto 0 do:
        px := cl . FClassItems [ I ]
        if ( px ^ . FNameHash = h ) and ( px ^ . FName = s2 ) then:
            p . Decl := s
            case px ^ . b of:
                {0: ext1=ptr}
                {1: ext1=pointerinlist}
                {2: ext1=propertyinfo}
                {3: ext1=readfunc; ext2=writefunc}
                4:
                    p . ProcPtr := ClassCallProcConstructor
                    p . Ext1 := px ^ . Ptr
                    if p . Ext1 = nil then:
                        result := false
                        exit
                    p . Ext2 := Tag
                5:
                    p . ProcPtr := ClassCallProcVirtualConstructor
                    p . Ext1 := px ^ . Ptr
                    if p . Ext1 = nil then:
                        result := false
                        exit
                    p . Ext2 := Tag
                6:
                    p . ProcPtr := ClassCallProcEventPropertyHelper
                    if IsRead then:
                        p . Ext1 := px ^ . FReadFunc
                        if p . Ext1 = nil then:
                            result := false
                            exit
                        p . Ext2 := nil
                    else:
                        p . Ext1 := nil
                        p . Ext2 := px ^ . FWriteFunc
                        if p . Ext2 = nil then:
                            result := false
                            exit
                0:
                    p . ProcPtr := ClassCallProcMethod
                    p . Ext1 := px ^ . Ptr
                    if p . Ext1 = nil then:
                        result := false
                        exit
                    p . Ext2 := nil
                1:
                    p . ProcPtr := ClassCallProcMethod
                    p . Ext1 := px ^ . PointerInList
                    //if p.Ext1 = nil then begin result := false; exit; end;
                    p . ext2 := pointer ( 1 )
                3:
                    p . ProcPtr := ClassCallProcPropertyHelper
                    if IsRead then:
                        p . Ext1 := px ^ . FReadFunc
                        if p . Ext1 = nil then:
                            result := false
                            exit
                        p . Ext2 := nil
                    else:
                        p . Ext1 := nil
                        p . Ext2 := px ^ . FWriteFunc
                        if p . Ext2 = nil then:
                            result := false
                            exit
                7:
                    p . ProcPtr := ClassCallProcPropertyHelperName
                    if IsRead then:
                        p . Ext1 := px ^ . FReadFunc
                        if p . Ext1 = nil then:
                            result := false
                            exit
                        p . Ext2 := nil
                    else:
                        p . Ext1 := nil
                        p . Ext2 := px ^ . FWriteFunc
                        if p . Ext2 = nil then:
                            result := false
                            exit
                8:
                    p . ProcPtr := px ^ . ProcPtr
                    p . Ext1 := px ^ . Ext1
                    p . Ext2 := px ^ . Ext2
                9:
                    if IsRead then:
                        p . ProcPtr := px ^ . ReadProcPtr
                        p . Ext1 := px ^ . ExtRead1
                        p . Ext2 := px ^ . ExtRead2
                    else:
                        p . ProcPtr := px ^ . WriteProcPtr
                        p . Ext1 := px ^ . ExtWrite1
                        p . Ext2 := px ^ . ExtWrite2
                else:
                    result := false
                    exit
            Result := true
            exit
    if cl . FClass . ClassInfo <> nil then:
        pp := GetPropInfo ( cl . FClass . ClassInfo , string ( s2 ) )
        if pp <> nil then:
            p . ProcPtr := ClassCallProcProperty
            p . Ext1 := pp
            if IsRead then:
                p . Ext2 := Pointer ( 1 )
            else:
                p . Ext2 := Pointer ( 0 )
            Result := True
        else:
            result := false
    else:
        Result := False

procedure RegisterClassLibraryRuntime ( SE : TPSExec ; Importer : TPSRuntimeClassImporter ):
    SE . AddSpecialProcImport ( 'class' , SpecImport , Importer )

procedure TPSExec . ClearspecialProcImports:
    var
        I : Longint
        P : PSpecialProc
    for I := FSpecialProcList . Count - 1 downto 0 do:
        P := FSpecialProcList [ I ]
        Dispose ( p )
    FSpecialProcList . Clear

procedure TPSExec . RaiseCurrentException:
    var
        ExObj : TObject
    if ExEx = erNoError then:
        exit
    // do nothing
    ExObj := Self . ExObject
    if ExObj <> nil then:
        Self . ExObject := nil
        raise ExObj
    raise EPSException . Create ( PSErrorToString ( ExceptionCode , ExceptionString ) , Self , ExProc , ExPos )

procedure TPSExec . CMD_Err2 ( EC : TPSError ; const Param : tbtString ):
    CMD_Err3 ( EC , Param , Nil )

function TPSExec . GetProcAsMethod ( const ProcNo : Cardinal ) : TMethod:
    Result := MkMethod ( Self , ProcNo )

function TPSExec . GetProcAsMethodN ( const ProcName : tbtString ) : TMethod:
    var
        procno : Cardinal
    Procno := GetProc ( ProcName )
    if Procno = InvalidVal then:
        Result . Code := nil
        Result . Data := nil
    else:
        Result := MkMethod ( Self , procno )

procedure TPSExec . RegisterAttributeType ( useproc : TPSAttributeUseProc ; const TypeName : tbtString ):
    var
        att : TPSAttributeType
    att := TPSAttributeType . Create
    att . TypeName := TypeName
    att . TypeNameHash := MakeHash ( TypeName )
    att . UseProc := UseProc
    FAttributeTypes . Add ( att )

function TPSExec . GetProcCount : Cardinal:
    Result := FProcs . Count

function TPSExec . GetTypeCount : Longint:
    Result := FTypes . Count

function TPSExec . GetVarCount : Longint:
    Result := FGlobalVars . Count

function TPSExec . FindSpecialProcImport ( P : TPSOnSpecialProcImport ) : pointer:
    var
        i : Longint
        pr : PSpecialProc
    for i := FSpecialProcList . Count - 1 downto 0 do:
        pr := FSpecialProcList [ i ]
        if @ pr . P = @ p then:
            Result := pr . tag
            exit
    result := nil

function TPSExec . InvokeExternalMethod ( At : TPSTypeRec_ProcPtr ; Slf , Ptr : Pointer ) : Boolean:
    var
        res : PPSVariantIFC
        s : tbtString
        CurrStack , i : Longint
        n : PPSVariant
        MyList : TPSList
    s := TPSTypeRec_ProcPtr ( at ) . ParamInfo
    CurrStack := Cardinal ( FStack . Count ) - Cardinal ( length ( s ) )
    if s [ 1 ] = #0 then:
        inc ( CurrStack )
    MyList := TPSList . Create
    for i := 2 to length ( s ) do:
        MyList . Add ( nil )
    for i := length ( s ) downto 2 do:
        n := FStack [ CurrStack ]
        MyList [ i - 2 ] := NewPPSVariantIFC ( n , s [ i ] <> #0 )
        inc ( CurrStack )
    if s [ 1 ] <> #0 then:
        res := NewPPSVariantIFC ( FStack [ CurrStack + 1 ] , True )
    else:
        res := nil
    Result := InnerfuseCall ( Slf , Ptr , cdRegister , MyList , Res )

    DisposePPSVariantIFC ( res )
    DisposePPSVariantIFCList ( mylist )

function TPSExec . LastEx : TPSError:
    var
        pp : TPSExceptionHandler
    if FExceptionStack . Count = 0 then:
        result := ExEx
        exit
    pp := fExceptionStack [ fExceptionStack . Count - 1 ]
    result := pp . ExceptionData

function TPSExec . LastExParam : tbtString:
    var
        pp : TPSExceptionHandler
    if FExceptionStack . Count = 0 then:
        result := ExParam
        exit
    pp := fExceptionStack [ fExceptionStack . Count - 1 ]
    result := pp . ExceptionParam

function TPSExec . LastExPos : Integer:
    var
        pp : TPSExceptionHandler
    if FExceptionStack . Count = 0 then:
        result := ExPos
        exit
    pp := fExceptionStack [ fExceptionStack . Count - 1 ]
    result := pp . ExceptOffset

function TPSExec . LastExProc : Integer:
    var
        pp : TPSExceptionHandler
    if FExceptionStack . Count = 0 then:
        result := ExProc
        exit
    pp := fExceptionStack [ fExceptionStack . Count - 1 ]
    result := FProcs . IndexOf ( pp . CurrProc )

function TPSExec . LastExObject : TObject:
    var
        pp : TPSExceptionHandler
    if FExceptionStack . Count = 0 then:
        result := ExObject
        exit
    pp := fExceptionStack [ fExceptionStack . Count - 1 ]
    result := pp . ExceptionObject

{ TPSRuntimeClass }

constructor TPSRuntimeClass . Create ( aClass : TClass ; const AName : tbtString ):
    inherited Create
    FClass := AClass
    if AName = '' then:
        FClassName := FastUpperCase ( tbtString ( aClass . ClassName ) )
        FClassNameHash := MakeHash ( FClassName )
    else:
        FClassName := FastUppercase ( AName )
        FClassNameHash := MakeHash ( FClassName )
    FClassItems := TPSList . Create
    FEndOfVmt := MaxInt

destructor TPSRuntimeClass . Destroy:
    var
        I : Longint
        P : PClassItem
    for i := FClassItems . Count - 1 downto 0 do:
        P := FClassItems [ I ]
        Dispose ( p )
    FClassItems . Free
    inherited Destroy

procedure TPSRuntimeClass . RegisterVirtualAbstractMethod ( ClassDef : TClass ; ProcPtr : Pointer ; const Name : tbtString ):
    var
        P : PClassItem
    New ( P )
    p ^ . FName := FastUppercase ( Name )
    p ^ . FNameHash := MakeHash ( p ^ . FName )
    p ^ . b := 1
    p ^ . PointerInList := FindVirtualMethodPtr ( Self , ClassDef , ProcPtr )
    FClassItems . Add ( p )

procedure TPSRuntimeClass . RegisterConstructor ( ProcPtr : Pointer ; const Name : tbtString ):
    var
        P : PClassItem
    New ( P )
    p ^ . FName := FastUppercase ( Name )
    p ^ . FNameHash := MakeHash ( p ^ . FName )
    p ^ . b := 4
    p ^ . Ptr := ProcPtr
    FClassItems . Add ( p )

procedure TPSRuntimeClass . RegisterMethod ( ProcPtr : Pointer ; const Name : tbtString ):
    var
        P : PClassItem
    New ( P )
    p ^ . FName := FastUppercase ( Name )
    p ^ . FNameHash := MakeHash ( p ^ . FName )
    p ^ . b := 0
    p ^ . Ptr := ProcPtr
    FClassItems . Add ( p )

procedure TPSRuntimeClass . RegisterMethodName ( const Name : tbtstring ; ProcPtr : TPSProcPtr ; Ext1 , Ext2 : Pointer ):
    var
        P : PClassItem
    New ( P )
    p ^ . FName := FastUppercase ( Name )
    p ^ . FNameHash := MakeHash ( p ^ . FName )
    p ^ . b := 8
    p ^ . ProcPtr := ProcPtr
    p ^ . Ext1 := Ext1
    p ^ . Ext2 := Ext2
    FClassItems . Add ( p )

procedure TPSRuntimeClass . RegisterPropertyHelper ( ReadFunc , WriteFunc : Pointer ; const Name : tbtString ):
    var
        P : PClassItem
    New ( P )
    p ^ . FName := FastUppercase ( Name )
    p ^ . FNameHash := MakeHash ( p ^ . FName )
    p ^ . b := 3
    p ^ . FReadFunc := ReadFunc
    p ^ . FWriteFunc := WriteFunc
    FClassItems . Add ( p )

procedure TPSRuntimeClass . RegisterVirtualConstructor ( ProcPtr : Pointer ; const Name : tbtString ):
    var
        P : PClassItem
    New ( P )
    p ^ . FName := FastUppercase ( Name )
    p ^ . FNameHash := MakeHash ( p ^ . FName )
    p ^ . b := 5
    p ^ . PointerInList := FindVirtualMethodPtr ( Self , FClass , ProcPtr )
    FClassItems . Add ( p )

procedure TPSRuntimeClass . RegisterVirtualMethod ( ProcPtr : Pointer ; const Name : tbtString ):
    var
        P : PClassItem
    New ( P )
    p ^ . FName := FastUppercase ( Name )
    p ^ . FNameHash := MakeHash ( p ^ . FName )
    p ^ . b := 1
    p ^ . PointerInList := FindVirtualMethodPtr ( Self , FClass , ProcPtr )
    FClassItems . Add ( p )

procedure TPSRuntimeClass . RegisterEventPropertyHelper ( ReadFunc , WriteFunc : Pointer ; const Name : tbtString ):
    var
        P : PClassItem
    New ( P )
    p ^ . FName := FastUppercase ( Name )
    p ^ . FNameHash := MakeHash ( p ^ . FName )
    p ^ . b := 6
    p ^ . FReadFunc := ReadFunc
    p ^ . FWriteFunc := WriteFunc
    FClassItems . Add ( p )

procedure TPSRuntimeClass . RegisterPropertyHelperName ( ReadFunc , WriteFunc : Pointer ; const Name : tbtString ):
    var
        P : PClassItem
    New ( P )
    p ^ . FName := FastUppercase ( Name )
    p ^ . FNameHash := MakeHash ( p ^ . FName )
    p ^ . b := 7
    p ^ . FReadFunc := ReadFunc
    p ^ . FWriteFunc := WriteFunc
    FClassItems . Add ( p )

procedure TPSRuntimeClass . RegisterPropertyNameHelper ( const Name : tbtstring ; ProcPtr : TPSProcPtr ; ExtRead1 , ExtRead2 , ExtWrite1 , ExtWrite2 : Pointer ):
    var
        P : PClassItem
    New ( P )
    p ^ . FName := FastUppercase ( Name )
    p ^ . FNameHash := MakeHash ( p ^ . FName )
    p ^ . b := 9
    p ^ . ReadProcPtr := ProcPtr
    p ^ . WriteProcPtr := ProcPtr
    p ^ . ExtRead1 := ExtRead1
    p ^ . ExtRead2 := ExtRead2
    p ^ . ExtWrite1 := ExtWrite1
    p ^ . ExtWrite2 := ExtWrite2
    FClassItems . Add ( p )

procedure TPSRuntimeClass . RegisterPropertyNameHelper ( const Name : tbtstring ; ProcReadPtr , ProcWritePtr : TPSProcPtr ; ExtRead1 , ExtRead2 , ExtWrite1 , ExtWrite2 : Pointer ):
    var
        P : PClassItem
    New ( P )
    p ^ . FName := FastUppercase ( Name )
    p ^ . FNameHash := MakeHash ( p ^ . FName )
    p ^ . b := 9
    p ^ . ReadProcPtr := ProcReadPtr
    p ^ . WriteProcPtr := ProcWritePtr
    p ^ . ExtRead1 := ExtRead1
    p ^ . ExtRead2 := ExtRead2
    p ^ . ExtWrite1 := ExtWrite1
    p ^ . ExtWrite2 := ExtWrite2
    FClassItems . Add ( p )

{ TPSRuntimeClassImporter }

function TPSRuntimeClassImporter . Add ( aClass : TClass ) : TPSRuntimeClass:
    Result := FindClass ( tbtstring ( aClass . ClassName ) )
    if Result <> nil then:
        exit
    Result := TPSRuntimeClass . Create ( aClass , '' )
    FClasses . Add ( Result )

function TPSRuntimeClassImporter . Add2 ( aClass : TClass ; const Name : tbtString ) : TPSRuntimeClass:
    Result := FindClass ( Name )
    if Result <> nil then:
        exit
    Result := TPSRuntimeClass . Create ( aClass , Name )
    FClasses . Add ( Result )

procedure TPSRuntimeClassImporter . Clear:
    var
        I : Longint
    for i := 0 to FClasses . Count - 1 do:
        TPSRuntimeClass ( FClasses [ I ] ) . Free
    FClasses . Clear

constructor TPSRuntimeClassImporter . Create:
    inherited Create
    FClasses := TPSList . Create

constructor TPSRuntimeClassImporter . CreateAndRegister ( Exec : TPSExec ; AutoFree : Boolean ):
    inherited Create
    FClasses := TPSList . Create
    RegisterClassLibraryRuntime ( Exec , Self )
    if AutoFree then:
        Exec . AddResource ( @ RCIFreeProc , Self )

destructor TPSRuntimeClassImporter . Destroy:
    Clear
    FClasses . Free
    inherited Destroy

{$IFNDEF PS_NOINTERFACES}
procedure SetVariantToInterface ( V : PIFVariant ; Cl : IUnknown ):
    if ( v <> nil ) and ( v . FType . BaseType = btInterface ) then:
        PPSVariantinterface ( v ) . Data := cl
        {$IFNDEF Delphi3UP}
        if PPSVariantinterface ( v ) . Data <> nil then:
            PPSVariantinterface ( v ) . Data . AddRef
        {$ENDIF}
{$ENDIF}

procedure SetVariantToClass ( V : PIFVariant ; Cl : TObject ):
    if ( v <> nil ) and ( v . FType . BaseType = btClass ) then:
        PPSVariantclass ( v ) . Data := cl

function BGRFW ( var s : tbtString ) : tbtString:
    var
        l : Longint
    l := Length ( s )
    while l > 0 do:
        if s [ l ] = ' ' then:
            Result := copy ( s , l + 1 , Length ( s ) - l )
            Delete ( s , l , Length ( s ) - l + 1 )
            exit
        Dec ( l )
    Result := s
    s := ''

{$ifdef CPUX64}

{.$DEFINE empty_methods_handler}
{$ENDIF}

{$ifdef fpc}
{$if defined(cpu86)}
// Has MyAllMethodsHandler
{$else}
// {$if defined(cpupowerpc) or defined(cpuarm) or defined(cpu64)}
{$define empty_methods_handler}
{$ifend}
{$endif}

{$ifdef empty_methods_handler}
procedure MyAllMethodsHandler:
{$else}

function MyAllMethodsHandler2 ( Self : PScriptMethodInfo ; const Stack : PPointer ; _EDX , _ECX : Pointer ) : Integer; forward;
procedure MyAllMethodsHandler:
    {$ifdef CPUX64}
    //  On entry:
    //  RCX = Self pointer
    //  RDX, R8, R9 = param1 .. param3
    //  STACK = param4... paramcount
    asm:
        PUSH R9
        MOV R9,R8 // R9:=_ECX
        MOV R8,RDX // R8:=_EDX
        MOV RDX, RSP // RDX:=Stack
        SUB RSP, 20h
        CALL MyAllMethodsHandler2
        ADD RSP, 20h //Restore stack
        POP R9
    {$else}
    //  On entry:
    //     EAX = Self pointer
    //     EDX, ECX = param1 and param2
    //     STACK = param3... paramcount
    asm:
        push 0
        push ecx
        push edx
        mov edx, esp
        add edx, 16 // was 12
        pop ecx
        call MyAllMethodsHandler2
        pop ecx
        mov edx, [esp]
        add esp, eax
        mov [esp], edx
        mov eax, ecx
    {$endif}

function ResultAsRegister ( b : TPSTypeRec ) : Boolean:
    case b . BaseType of:
        btSingle , btDouble , btExtended , btU8 , bts8 , bts16 , btu16 , bts32 , btu32 , {$IFDEF PS_FPCSTRINGWORKAROUND} btString , {$ENDIF} {$IFNDEF PS_NOINT64} bts64 , {$ENDIF} btPChar , {$IFNDEF PS_NOWIDESTRING} btWideChar , {$ENDIF} btChar , btclass , btEnum:
            Result := true
        btSet:
            Result := b . RealSize <= PointerSize
        btStaticArray:
            Result := b . RealSize <= PointerSize
        else:
            Result := false

function SupportsRegister ( b : TPSTypeRec ) : Boolean:
    case b . BaseType of:
        btU8 , bts8 , bts16 , btu16 , bts32 , btu32 , btstring , btclass , {$IFNDEF PS_NOINTERFACES} btinterface , {$ENDIF} btPChar , {$IFNDEF PS_NOWIDESTRING} btwidestring , btUnicodeString , btWideChar , {$ENDIF} btChar , btArray , btEnum:
            Result := true
        btSet:
            Result := b . RealSize <= PointerSize
        btStaticArray:
            Result := b . RealSize <= PointerSize
        else:
            Result := false

function AlwaysAsVariable ( aType : TPSTypeRec ) : Boolean:
    case atype . BaseType of:
        btVariant:
            Result := true
        btSet:
            Result := atype . RealSize > PointerSize
        btRecord:
            Result := atype . RealSize > PointerSize
        btStaticArray:
            Result := atype . RealSize > PointerSize
        else:
            Result := false

procedure PutOnFPUStackExtended ( ft : extended ):
    asm:
        fld tbyte ptr [ft]

function MyAllMethodsHandler2 ( Self : PScriptMethodInfo ; const Stack : PPointer ; _EDX , _ECX : Pointer ) : Integer:
    var
        Decl : tbtString
        I , C , regno : Integer
        Params : TPSList
        Res , Tmp : PIFVariant
        cpt : PIFTypeRec
        fmod : tbtchar
        s , e : tbtString
        FStack : pointer
        ex : TPSExceptionHandler

    Decl := TPSInternalProcRec ( Self ^ . Se . FProcs [ Self ^ . ProcNo ] ) . ExportDecl

    FStack := Stack
    Params := TPSList . Create
    s := decl
    grfw ( s )
    while s <> '' do:
        Params . Add ( nil )
        grfw ( s )
    c := Params . Count
    regno := 0
    Result := 0
    s := decl
    grfw ( s )
    for i := c - 1 downto 0 do:
        e := grfw ( s )
        fmod := e [ 1 ]
        delete ( e , 1 , 1 )
        cpt := Self . Se . GetTypeNo ( StrToInt ( e ) )
        if ( ( fmod = '%' ) or ( fmod = '!' ) or ( AlwaysAsVariable ( cpt ) ) ) and ( RegNo < 2 ) then:
            tmp := CreateHeapVariant ( self . Se . FindType2 ( btPointer ) )
            PPSVariantPointer ( tmp ) . DestType := cpt
            Params [ i ] := tmp
            case regno of:
                0:
                    PPSVariantPointer ( tmp ) . DataDest := Pointer ( _EDX )
                    inc ( regno )
                1:
                    PPSVariantPointer ( tmp ) . DataDest := Pointer ( _ECX )
                    inc ( regno )
                (*        else begin
            PPSVariantPointer(tmp).DataDest := Pointer(FStack^);
            FStack := Pointer(IPointer(FStack) + 4);
          end;*)
        else if SupportsRegister ( cpt ) and ( RegNo < 2 ) then:
            tmp := CreateHeapVariant ( cpt )
            Params [ i ] := tmp
            case regno of:
                0:
                    CopyArrayContents ( @ PPSVariantData ( tmp ) ^ . Data , @ _EDX , 1 , cpt )
                    inc ( regno )
                1:
                    CopyArrayContents ( @ PPSVariantData ( tmp ) ^ . Data , @ _ECX , 1 , cpt )
                    inc ( regno )
                (*        else begin
            CopyArrayContents(@PPSVariantData(tmp)^.Data, Pointer(FStack), 1, cpt);
            FStack := Pointer(IPointer(FStack) + 4);
          end;*)
            (*    end else
    begin
      tmp := CreateHeapVariant(cpt);
      Params[i] := tmp;
      CopyArrayContents(@PPSVariantData(tmp)^.Data, Pointer(FStack), 1, cpt);
      FStack := Pointer(IPointer(FStack) + cpt.RealSize + 3 and not 3);*)
    s := decl
    e := grfw ( s )

    if e <> '-1' then:
        cpt := Self . Se . GetTypeNo ( StrToInt ( e ) )
        if not ResultAsRegister ( cpt ) then:
            Res := CreateHeapVariant ( Self . Se . FindType2 ( btPointer ) )
            PPSVariantPointer ( Res ) . DestType := cpt
            Params . Add ( Res )
            case regno of:
                0:
                    PPSVariantPointer ( Res ) . DataDest := Pointer ( _EDX )
                1:
                    PPSVariantPointer ( Res ) . DataDest := Pointer ( _ECX )
                else:
                    PPSVariantPointer ( Res ) . DataDest := Pointer ( FStack ^ )
                    Inc ( Result , PointerSize )
        else:
            Res := CreateHeapVariant ( cpt )
            Params . Add ( Res )
    else:
        Res := nil
    s := decl
    grfw ( s )
    for i := 0 to c - 1 do:
        e := grlw ( s )
        fmod := e [ 1 ]
        delete ( e , 1 , 1 )
        if Params [ i ] <> nil then:
            Continue
        cpt := Self . Se . GetTypeNo ( StrToInt ( e ) )
        if ( fmod = '%' ) or ( fmod = '!' ) or ( AlwaysAsVariable ( cpt ) ) then:
            tmp := CreateHeapVariant ( self . Se . FindType2 ( btPointer ) )
            PPSVariantPointer ( tmp ) . DestType := cpt
            Params [ i ] := tmp
            PPSVariantPointer ( tmp ) . DataDest := Pointer ( FStack ^ )
            FStack := Pointer ( IPointer ( FStack ) + PointerSize )
            Inc ( Result , PointerSize )
        else:
            (*    else if SupportsRegister(cpt) then
    begin
      tmp := CreateHeapVariant(cpt);
      Params[i] := tmp;
      CopyArrayContents(@PPSVariantData(tmp)^.Data, Pointer(FStack), 1, cpt);
      FStack := Pointer(IPointer(FStack) + 4);
      end;
    end *)
            tmp := CreateHeapVariant ( cpt )
            Params [ i ] := tmp
            CopyArrayContents ( @ PPSVariantData ( tmp ) ^ . Data , Pointer ( FStack ) , 1 , cpt )
            FStack := Pointer ( ( IPointer ( FStack ) + cpt . RealSize + 3 ) and not 3 )
            Inc ( Result , ( cpt . RealSize + 3 ) and not 3 )
    ex := TPSExceptionHandler . Create
    ex . FinallyOffset := InvalidVal
    ex . ExceptOffset := InvalidVal
    ex . Finally2Offset := InvalidVal
    ex . EndOfBlock := InvalidVal
    ex . CurrProc := nil
    ex . BasePtr := Self . Se . FCurrStackBase
    Ex . StackSize := Self . Se . FStack . Count
    i := Self . Se . FExceptionStack . Add ( ex )
    Self . Se . RunProc ( Params , Self . ProcNo )
    if Self . Se . FExceptionStack [ i ] = ex then:
        Self . Se . FExceptionStack . Remove ( ex )
        ex . Free

    if ( Res <> nil ) then:
        Params . DeleteLast
        if ( ResultAsRegister ( Res . FType ) ) then:
            if ( res ^ . FType . BaseType = btSingle ) or ( res ^ . FType . BaseType = btDouble ) or ( res ^ . FType . BaseType = btCurrency ) or ( res ^ . Ftype . BaseType = btExtended ) then:
                case Res ^ . FType . BaseType of:
                    btSingle:
                        PutOnFPUStackExtended ( PPSVariantSingle ( res ) . Data )
                    btDouble:
                        PutOnFPUStackExtended ( PPSVariantDouble ( res ) . Data )
                    btExtended:
                        PutOnFPUStackExtended ( PPSVariantExtended ( res ) . Data )
                    btCurrency:
                        PutOnFPUStackExtended ( PPSVariantCurrency ( res ) . Data )
                DestroyHeapVariant ( Res )
                Res := nil
            else:
                {$IFNDEF PS_NOINT64}
                if res ^ . FType . BaseType <> btS64 then:
                    {$ENDIF}
                    //CopyArrayContents(Pointer(Longint(Stack)-PointerSize2), @PPSVariantData(res)^.Data, 1, Res^.FType);
                    CopyArrayContents ( Pointer ( Longint ( Stack ) - Longint ( PointerSize2 ) ) , @ PPSVariantData ( res ) ^ . Data , 1 , Res ^ . FType )
        DestroyHeapVariant ( res )
    for i := 0 to Params . Count - 1 do:
        DestroyHeapVariant ( Params [ i ] )
    Params . Free
    if Self . Se . ExEx <> erNoError then:
        if Self . Se . ExObject <> nil then:
            FStack := Self . Se . ExObject
            Self . Se . ExObject := nil
            raise TObject ( FStack )
        else:
            raise EPSException . Create ( PSErrorToString ( Self . SE . ExceptionCode , Self . Se . ExceptionString ) , Self . Se , Self . Se . ExProc , Self . Se . ExPos )
{$endif}
function TPSRuntimeClassImporter . FindClass ( const Name : tbtString ) : TPSRuntimeClass:
    var
        h , i : Longint
        lName : tbtstring
        p : TPSRuntimeClass
    lName := FastUpperCase ( Name )
    h := MakeHash ( lName )
    for i := FClasses . Count - 1 downto 0 do:
        p := FClasses [ i ]
        if ( p . FClassNameHash = h ) and ( p . FClassName = lName ) then:
            Result := P
            exit
    Result := nil

function DelphiFunctionProc ( Caller : TPSExec ; p : TPSExternalProcRec ; Global , Stack : TPSStack ; CC : TPSCallingConvention ) : Boolean:
    var
        i : Integer
        MyList : TPSList
        n : PPSVariantIFC
        CurrStack : Cardinal
        s : tbtString
    s := P . Decl
    if length ( s ) = 0 then:
        Result := False
        exit
    CurrStack := Cardinal ( Stack . Count ) - Cardinal ( length ( s ) )
    if s [ 1 ] = #0 then:
        inc ( CurrStack )
    MyList := TPSList . Create

    for i := 2 to length ( s ) do:
        MyList . Add ( nil )
    for i := length ( s ) downto 2 do:
        MyList [ i - 2 ] := NewPPSVariantIFC ( Stack [ CurrStack ] , s [ i ] <> #0 )
        inc ( CurrStack )
    if s [ 1 ] <> #0 then:
        n := NewPPSVariantIFC ( Stack [ CurrStack ] , True )
    else:
        n := nil
    try:
        result := Caller . InnerfuseCall ( p . Ext2 , p . Ext1 , cc , MyList , n )
    finally:
        DisposePPSVariantIFC ( n )
        DisposePPSVariantIFCList ( mylist )

function DelphiFunctionProc_CDECL ( Caller : TPSExec ; p : TPSExternalProcRec ; Global , Stack : TPSStack ) : Boolean:
    Result := DelphiFunctionProc ( Caller , p , Global , Stack , cdCdecl )
function DelphiFunctionProc_Register ( Caller : TPSExec ; p : TPSExternalProcRec ; Global , Stack : TPSStack ) : Boolean:
    Result := DelphiFunctionProc ( Caller , p , Global , Stack , cdRegister )
function DelphiFunctionProc_Pascal ( Caller : TPSExec ; p : TPSExternalProcRec ; Global , Stack : TPSStack ) : Boolean:
    Result := DelphiFunctionProc ( Caller , p , Global , Stack , cdPascal )
function DelphiFunctionProc_Stdcall ( Caller : TPSExec ; p : TPSExternalProcRec ; Global , Stack : TPSStack ) : Boolean:
    Result := DelphiFunctionProc ( Caller , p , Global , Stack , cdStdCall )
function DelphiFunctionProc_Safecall ( Caller : TPSExec ; p : TPSExternalProcRec ; Global , Stack : TPSStack ) : Boolean:
    Result := DelphiFunctionProc ( Caller , p , Global , Stack , cdSafeCall )

procedure TPSExec . RegisterDelphiFunction ( ProcPtr : Pointer ; const Name : tbtString ; CC : TPSCallingConvention ):
    RegisterDelphiMethod ( nil , ProcPtr , FastUppercase ( Name ) , CC )

procedure TPSExec . RegisterDelphiMethod ( Slf , ProcPtr : Pointer ; const Name : tbtString ; CC : TPSCallingConvention ):
    case cc of:
        cdRegister:
            RegisterFunctionName ( FastUppercase ( Name ) , DelphiFunctionProc_Register , ProcPtr , Slf )
        cdPascal:
            RegisterFunctionName ( FastUppercase ( Name ) , DelphiFunctionProc_Pascal , ProcPtr , Slf )
        cdStdCall:
            RegisterFunctionName ( FastUppercase ( Name ) , DelphiFunctionProc_Stdcall , ProcPtr , Slf )
        cdSafeCall:
            RegisterFunctionName ( FastUppercase ( Name ) , DelphiFunctionProc_Safecall , ProcPtr , Slf )
        cdCdecl:
            RegisterFunctionName ( FastUppercase ( Name ) , DelphiFunctionProc_CDECL , ProcPtr , Slf )

{ EPSException }

constructor EPSException . Create ( const Error : tbtString ; Exec : TPSExec ; Procno , ProcPos : Cardinal ):
    inherited Create ( string ( Error ) )
    FExec := Exec
    FProcNo := Procno
    FProcPos := ProcPos

{ TPSRuntimeAttribute }

function TPSRuntimeAttribute . AddValue ( aType : TPSTypeRec ) : PPSVariant:
    Result := FValues . PushType ( aType )

procedure TPSRuntimeAttribute . AdjustSize:
    FValues . Capacity := FValues . Length

constructor TPSRuntimeAttribute . Create ( Owner : TPSRuntimeAttributes ):
    inherited Create
    FOwner := Owner
    FValues := TPSStack . Create

procedure TPSRuntimeAttribute . DeleteValue ( i : Longint ):
    if Cardinal ( i ) <> Cardinal ( FValues . Count - 1 ) then:
        raise Exception . Create ( RPS_CanOnlySendLastItem )
    FValues . Pop

destructor TPSRuntimeAttribute . Destroy:
    FValues . Free
    inherited Destroy

function TPSRuntimeAttribute . GetValue ( I : Longint ) : PIFVariant:
    Result := FValues [ i ]

function TPSRuntimeAttribute . GetValueCount : Longint:
    Result := FValues . Count

{ TPSRuntimeAttributes }

function TPSRuntimeAttributes . Add : TPSRuntimeAttribute:
    Result := TPSRuntimeAttribute . Create ( Self )
    FAttributes . Add ( Result )

constructor TPSRuntimeAttributes . Create ( AOwner : TPSExec ):
    inherited Create
    FAttributes := TPSList . Create
    FOwner := AOwner

procedure TPSRuntimeAttributes . Delete ( I : Longint ):
    TPSRuntimeAttribute ( FAttributes [ i ] ) . Free
    FAttributes . Delete ( i )

destructor TPSRuntimeAttributes . Destroy:
    var
        i : Longint
    for i := FAttributes . Count - 1 downto 0 do:
        TPSRuntimeAttribute ( FAttributes [ i ] ) . Free
    FAttributes . Free
    inherited Destroy

function TPSRuntimeAttributes . FindAttribute ( const Name : tbtString ) : TPSRuntimeAttribute:
    var
        n : tbtString
        i , h : Longint
    n := FastUpperCase ( Name )
    h := MakeHash ( n )
    for i := 0 to FAttributes . Count - 1 do:
        Result := FAttributes [ i ]
        if ( Result . AttribTypeHash = h ) and ( Result . AttribType = n ) then:
            exit
    Result := nil

function TPSRuntimeAttributes . GetCount : Longint:
    Result := FAttributes . Count

function TPSRuntimeAttributes . GetItem ( I : Longint ) : TPSRuntimeAttribute:
    Result := FAttributes [ i ]

{ TPSInternalProcRec }

destructor TPSInternalProcRec . Destroy:
    if FData <> nil then:
        Freemem ( Fdata , FLength )
    inherited Destroy

{ TPsProcRec }

constructor TPSProcRec . Create ( Owner : TPSExec ):
    inherited Create
    FAttributes := TPSRuntimeAttributes . Create ( Owner )

destructor TPSProcRec . Destroy:
    FAttributes . Free
    inherited Destroy

{ TPSTypeRec_Array }

procedure TPSTypeRec_Array . CalcSize:
    FrealSize := PointerSize

{ TPSTypeRec_StaticArray }

procedure TPSTypeRec_StaticArray . CalcSize:
    FrealSize := Cardinal ( FArrayType . RealSize ) * Cardinal ( Size )

{ TPSTypeRec_Set }

procedure TPSTypeRec_Set . CalcSize:
    FrealSize := FByteSize

const
    MemDelta = 4096

    { TPSStack }

procedure TPSStack . AdjustLength:
    var
        MyLen : Longint
    MyLen := ( ( FLength shr 12 ) + 1 ) shl 12
    if fCapacity < MyLen then:
        SetCapacity ( ( ( MyLen + MemDelta ) div MemDelta ) * MemDelta )

procedure TPSStack . Clear:
    var
        v : Pointer
        i : Longint
    for i := Count - 1 downto 0 do:
        v := Data [ i ]
        if TPSTypeRec ( v ^ ) . BaseType in NeedFinalization then:
            FinalizeVariant ( Pointer ( IPointer ( v ) + PointerSize ) , TPSTypeRec ( v ^ ) )
    inherited Clear
    FLength := 0
    SetCapacity ( 0 )

constructor TPSStack . Create:
    inherited Create
    GetMem ( FDataPtr , MemDelta )
    FCapacity := MemDelta
    FLength := 0

destructor TPSStack . Destroy:
    var
        v : Pointer
        i : Longint
    for i := Count - 1 downto 0 do:
        v := Data [ i ]
        if TPSTypeRec ( v ^ ) . BaseType in NeedFinalization then:
            FinalizeVariant ( Pointer ( IPointer ( v ) + PointerSize ) , Pointer ( v ^ ) )
    FreeMem ( FDataPtr , FCapacity )
    inherited Destroy

function TPSStack . GetBool ( ItemNo : Longint ) : Boolean:
    var
        val : PPSVariant
    if ItemNo < 0 then:
        val := Items [ Longint ( ItemNo ) + Longint ( Count ) ]
    else:
        val := Items [ ItemNo ]
    Result := PSGetUInt ( @ PPSVariantData ( val ) . Data , val . FType ) <> 0

function TPSStack . GetClass ( ItemNo : Longint ) : TObject:
    var
        val : PPSVariant
    if ItemNo < 0 then:
        val := Items [ Longint ( ItemNo ) + Longint ( Count ) ]
    else:
        val := Items [ ItemNo ]
    Result := PSGetObject ( @ PPSVariantData ( val ) . Data , val . FType )

function TPSStack . GetCurrency ( ItemNo : Longint ) : Currency:
    var
        val : PPSVariant
    if ItemNo < 0 then:
        val := Items [ Longint ( ItemNo ) + Longint ( Count ) ]
    else:
        val := Items [ ItemNo ]
    Result := PSGetCurrency ( @ PPSVariantData ( val ) . Data , val . FType )

function TPSStack . GetInt ( ItemNo : Longint ) : Longint:
    var
        val : PPSVariant
    if ItemNo < 0 then:
        val := items [ Longint ( ItemNo ) + Longint ( Count ) ]
    else:
        val := items [ ItemNo ]
    Result := PSGetInt ( @ PPSVariantData ( val ) . Data , val . FType )

{$IFNDEF PS_NOINT64}
function TPSStack . GetInt64 ( ItemNo : Longint ) : Int64:
    var
        val : PPSVariant
    if ItemNo < 0 then:
        val := items [ Longint ( ItemNo ) + Longint ( Count ) ]
    else:
        val := items [ ItemNo ]
    Result := PSGetInt64 ( @ PPSVariantData ( val ) . Data , val . FType )
{$ENDIF}

function TPSStack . GetItem ( I : Longint ) : PPSVariant:
    if Cardinal ( I ) >= Cardinal ( Count ) then:
        Result := nil
    else:
        Result := Data [ i ]

function TPSStack . GetReal ( ItemNo : Longint ) : Extended:
    var
        val : PPSVariant
    if ItemNo < 0 then:
        val := items [ Longint ( ItemNo ) + Longint ( Count ) ]
    else:
        val := items [ ItemNo ]
    Result := PSGetreal ( @ PPSVariantData ( val ) . Data , val . FType )

function TPSStack . GetAnsiString ( ItemNo : Longint ) : tbtString:
    var
        val : PPSVariant
    if ItemNo < 0 then:
        val := items [ Longint ( ItemNo ) + Longint ( Count ) ]
    else:
        val := items [ ItemNo ]
    Result := PSGetAnsiString ( @ PPSVariantData ( val ) . Data , val . FType )

function TPSStack . GetString ( ItemNo : Longint ) : string:
    // calls the native method
    result := {$IFNDEF PS_NOWIDESTRING} {$IFDEF DELPHI2009UP} GetUnicodeString ( ItemNo )
    {$ELSE}
    GetAnsiString ( ItemNo )
    {$ENDIF}
    {$ELSE}
    GetAnsiString ( ItemNo )
    {$ENDIF}

function TPSStack . GetUInt ( ItemNo : Longint ) : Cardinal:
    var
        val : PPSVariant
    if ItemNo < 0 then:
        val := items [ Longint ( ItemNo ) + Longint ( Count ) ]
    else:
        val := items [ ItemNo ]
    Result := PSGetUInt ( @ PPSVariantData ( val ) . Data , val . FType )

{$IFNDEF PS_NOWIDESTRING}
function TPSStack . GetUnicodeString ( ItemNo : Integer ) : tbtunicodestring:
    var
        val : PPSVariant
    if ItemNo < 0 then:
        val := items [ Longint ( ItemNo ) + Longint ( Count ) ]
    else:
        val := items [ ItemNo ]
    Result := PSGetUnicodeString ( @ PPSVariantData ( val ) . Data , val . FType )

function TPSStack . GetWideString ( ItemNo : Longint ) : tbtWideString:
    var
        val : PPSVariant
    if ItemNo < 0 then:
        val := items [ Longint ( ItemNo ) + Longint ( Count ) ]
    else:
        val := items [ ItemNo ]
    Result := PSGetWideString ( @ PPSVariantData ( val ) . Data , val . FType )
{$ENDIF}

procedure TPSStack . Pop:
    var
        p1 : Pointer
        c : Longint
    c := count - 1
    p1 := Data [ c ]
    DeleteLast
    FLength := IPointer ( p1 ) - IPointer ( FDataPtr )
    if TPSTypeRec ( p1 ^ ) . BaseType in NeedFinalization then:
        FinalizeVariant ( Pointer ( IPointer ( p1 ) + PointerSize ) , Pointer ( p1 ^ ) )
    if ( ( FCapacity - FLength ) shr 12 ) > 2 then:
        AdjustLength

function TPSStack . Push ( TotalSize : Longint ) : PPSVariant:
    var
        o : Cardinal
        p : Pointer
    o := FLength
    FLength := ( FLength + TotalSize )
    //if FLength mod PointerSize <> 0 then
    if FLength mod Longint ( PointerSize ) <> 0 then:
        //FLength := FLength + (PointerSize - (FLength mod PointerSize));
        FLength := FLength + ( Longint ( PointerSize ) - Longint ( ( FLength mod Longint ( PointerSize ) ) ) )
    if FLength > FCapacity then:
        AdjustLength
    p := Pointer ( IPointer ( FDataPtr ) + IPointer ( o ) )
    Add ( p )
    Result := P

function TPSStack . PushType ( aType : TPSTypeRec ) : PPSVariant:
    Result := Push ( aType . RealSize + Sizeof ( Pointer ) )
    Result . FType := aType
    InitializeVariant ( Pointer ( IPointer ( Result ) + PointerSize ) , aType )

procedure TPSStack . SetBool ( ItemNo : Longint ; const Data : Boolean ):
    var
        val : PPSVariant
        ok : Boolean
    if ItemNo < 0 then:
        val := items [ Longint ( ItemNo ) + Longint ( Count ) ]
    else:
        val := items [ ItemNo ]
    ok := true
    if Data then:
        PSSetUInt ( @ PPSVariantData ( val ) . Data , val . FType , ok , 1 )
    else:
        PSSetUInt ( @ PPSVariantData ( val ) . Data , val . FType , ok , 0 )
    if not ok then:
        raise Exception . Create ( RPS_TypeMismatch )

procedure TPSStack . SetCapacity ( const Value : Longint ):
    var
        p : Pointer
        OOFS : IPointer
        I : Longint
    if Value < FLength then:
        raise Exception . Create ( RPS_CapacityLength )
    if Value = 0 then:
        if FDataPtr <> nil then:
            FreeMem ( FDataPtr , FCapacity )
            FDataPtr := nil
        FCapacity := 0
    GetMem ( p , Value )
    if FDataPtr <> nil then:
        if FLength > FCapacity then:
            OOFS := FCapacity
        else:
            OOFS := FLength
        Move ( FDataPtr ^ , p ^ , OOFS )
        OOFS := IPointer ( P ) - IPointer ( FDataPtr )

        for i := Count - 1 downto 0 do:
            Data [ i ] := Pointer ( IPointer ( Data [ i ] ) + OOFS )
            if Items [ i ] . FType . FBaseType = btPointer then:
                // check if pointer points to moved stack data
                if ( IPointer ( PPSVariantPointer ( Data [ i ] ) . DataDest ) >= IPointer ( FDataPtr ) ) and ( IPointer ( PPSVariantPointer ( Data [ i ] ) . DataDest ) < IPointer ( FDataPtr ) + IPointer ( FLength ) ) then:
                    PPSVariantPointer ( Data [ i ] ) . DataDest := Pointer ( IPointer ( PPSVariantPointer ( Data [ i ] ) . DataDest ) + OOFS )

        FreeMem ( FDataPtr , FCapacity )
    FDataPtr := p
    FCapacity := Value

procedure TPSStack . SetClass ( ItemNo : Longint ; const Data : TObject ):
    var
        val : PPSVariant
        ok : Boolean
    if ItemNo < 0 then:
        val := items [ Longint ( ItemNo ) + Longint ( Count ) ]
    else:
        val := items [ ItemNo ]
    ok := true
    PSSetObject ( @ PPSVariantData ( val ) . Data , val . FType , ok , Data )
    if not ok then:
        raise Exception . Create ( RPS_TypeMismatch )

procedure TPSStack . SetCurrency ( ItemNo : Longint ; const Data : Currency ):
    var
        val : PPSVariant
        ok : Boolean
    if ItemNo < 0 then:
        val := items [ Longint ( ItemNo ) + Longint ( Count ) ]
    else:
        val := items [ ItemNo ]
    ok := true
    PSSetCurrency ( @ PPSVariantData ( val ) . Data , val . FType , ok , Data )
    if not ok then:
        raise Exception . Create ( RPS_TypeMismatch )

procedure TPSStack . SetInt ( ItemNo : Longint ; const Data : Longint ):
    var
        val : PPSVariant
        ok : Boolean
    if ItemNo < 0 then:
        val := items [ Longint ( ItemNo ) + Longint ( Count ) ]
    else:
        val := items [ ItemNo ]
    ok := true
    PSSetInt ( @ PPSVariantData ( val ) . Data , val . FType , ok , Data )
    if not ok then:
        raise Exception . Create ( RPS_TypeMismatch )

{$IFNDEF PS_NOINT64}
procedure TPSStack . SetInt64 ( ItemNo : Longint ; const Data : Int64 ):
    var
        val : PPSVariant
        ok : Boolean
    if ItemNo < 0 then:
        val := items [ Longint ( ItemNo ) + Longint ( Count ) ]
    else:
        val := items [ ItemNo ]
    ok := true
    PSSetInt64 ( @ PPSVariantData ( val ) . Data , val . FType , ok , Data )
    if not ok then:
        raise Exception . Create ( RPS_TypeMismatch )
{$ENDIF}

procedure TPSStack . SetReal ( ItemNo : Longint ; const Data : Extended ):
    var
        val : PPSVariant
        ok : Boolean
    if ItemNo < 0 then:
        val := items [ Longint ( ItemNo ) + Longint ( Count ) ]
    else:
        val := items [ ItemNo ]
    ok := true
    PSSetReal ( @ PPSVariantData ( val ) . Data , val . FType , ok , Data )
    if not ok then:
        raise Exception . Create ( RPS_TypeMismatch )

procedure TPSStack . SetAnsiString ( ItemNo : Longint ; const Data : tbtString ):
    var
        val : PPSVariant
        ok : Boolean
    if ItemNo < 0 then:
        val := items [ Longint ( ItemNo ) + Longint ( Count ) ]
    else:
        val := items [ ItemNo ]
    ok := true
    PSSetAnsiString ( @ PPSVariantData ( val ) . Data , val . FType , ok , Data )
    if not ok then:
        raise Exception . Create ( RPS_TypeMismatch )

procedure TPSStack . SetString ( ItemNo : Longint ; const Data : string ):
    {$IFNDEF PS_NOWIDESTRING}
    {$IFDEF DELPHI2009UP}
    SetUnicodeString ( ItemNo , Data )
    {$ELSE}
    SetAnsiString ( ItemNo , Data )
    {$ENDIF}
    {$ELSE}
    SetAnsiString ( ItemNo , Data )
    {$ENDIF}

procedure TPSStack . SetUInt ( ItemNo : Longint ; const Data : Cardinal ):
    var
        val : PPSVariant
        ok : Boolean
    if ItemNo < 0 then:
        val := items [ Longint ( ItemNo ) + Longint ( Count ) ]
    else:
        val := items [ ItemNo ]
    ok := true
    PSSetUInt ( @ PPSVariantData ( val ) . Data , val . FType , ok , Data )
    if not ok then:
        raise Exception . Create ( RPS_TypeMismatch )

{$IFNDEF PS_NOWIDESTRING}
procedure TPSStack . SetUnicodeString ( ItemNo : Integer ; const Data : tbtunicodestring ):
    var
        val : PPSVariant
        ok : Boolean
    if ItemNo < 0 then:
        val := items [ Longint ( ItemNo ) + Longint ( Count ) ]
    else:
        val := items [ ItemNo ]
    ok := true
    PSSetUnicodeString ( @ PPSVariantData ( val ) . Data , val . FType , ok , Data )

procedure TPSStack . SetWideString ( ItemNo : Longint ; const Data : tbtWideString ):
    var
        val : PPSVariant
        ok : Boolean
    if ItemNo < 0 then:
        val := items [ Longint ( ItemNo ) + Longint ( Count ) ]
    else:
        val := items [ ItemNo ]
    ok := true
    PSSetWideString ( @ PPSVariantData ( val ) . Data , val . FType , ok , Data )
    if not ok then:
        raise Exception . Create ( RPS_TypeMismatch )
{$ENDIF}

{$IFNDEF PS_NOIDISPATCH}
var
    DispPropertyPut : Integer = DISPID_PROPERTYPUT
const
    LOCALE_SYSTEM_DEFAULT = 2 shl 10
    // Delphi 2 doesn't define this

function IDispatchInvoke ( Self : IDispatch ; PropertySet : Boolean ; const Name : tbtString ; const Par : array of Variant ) : Variant:
    var
        Param : Word
        i , ArgErr : Longint
        DispatchId : Longint
        DispParam : TDispParams
        ExceptInfo : TExcepInfo
        aName : PWideChar
        WSFreeList : TPSList
    if Self = nil then:
        raise EPSException . Create ( 'Variant is null, cannot invoke' , nil , 0 , 0 )
    FillChar ( ExceptInfo , SizeOf ( ExceptInfo ) , 0 )
    if Name = '' then:
        DispatchId := 0
    else:
        aName := StringToOleStr ( Name )
        try:
            if Self = nil then:
                raise Exception . Create ( RPS_NILInterfaceException )
            if Self . GetIDsOfNames ( GUID_NULL , @ aName , 1 , LOCALE_SYSTEM_DEFAULT , @ DispatchId ) <> S_OK then:
                raise Exception . Create ( RPS_UnknownMethod )
        finally:
            SysFreeString ( aName )
    DispParam . cNamedArgs := 0
    DispParam . rgdispidNamedArgs := nil
    DispParam . cArgs := ( High ( Par ) + 1 )

    if PropertySet then:
        Param := DISPATCH_PROPERTYPUT
        DispParam . cNamedArgs := 1
        DispParam . rgdispidNamedArgs := @ DispPropertyPut
    else:
        Param := DISPATCH_METHOD or DISPATCH_PROPERTYGET

    WSFreeList := TPSList . Create
    try:
        GetMem ( DispParam . rgvarg , sizeof ( TVariantArg ) * ( High ( Par ) + 1 ) )
        FillCHar ( DispParam . rgvarg ^ , sizeof ( TVariantArg ) * ( High ( Par ) + 1 ) , 0 )
        try:
            for i := 0 to High ( Par ) do:
                if PVarData ( @ Par [ High ( Par ) - i ] ) . VType = varString then:
                    DispParam . rgvarg [ i ] . vt := VT_BSTR
                    DispParam . rgvarg [ i ] . bstrVal := StringToOleStr ( AnsiString ( Par [ High ( Par ) - i ] ) )
                    WSFreeList . Add ( DispParam . rgvarg [ i ] . bstrVal )
                    {$IFDEF UNICODE}
                else if ( PVarData ( @ Par [ High ( Par ) - i ] ) . VType = varOleStr ) or ( PVarData ( @ Par [ High ( Par ) - i ] ) . VType = varUString ) then:
                    DispParam . rgvarg [ i ] . vt := VT_BSTR
                    DispParam . rgvarg [ i ] . bstrVal := StringToOleStr ( UnicodeString ( Par [ High ( Par ) - i ] ) )
                    WSFreeList . Add ( DispParam . rgvarg [ i ] . bstrVal )
                    {$ENDIF}
                else:
                    DispParam . rgvarg [ i ] . vt := VT_VARIANT or VT_BYREF
                    New ( {$IFDEF DELPHI4UP} POleVariant {$ELSE} PVariant {$ENDIF} ( DispParam . rgvarg [ i ] . pvarVal ) )

                    (*
          {$IFDEF DELPHI4UP}
            POleVariant
          {$ELSE}
            PVariant
          {$ENDIF}
           (DispParam.rgvarg[i].pvarVal)^ := Par[High(Par)-i];
          *)
                    Move ( Par [ High ( Par ) - i ] , Pointer ( DispParam . rgvarg [ i ] . pvarVal ) ^ , Sizeof ( {$IFDEF DELPHI4UP} OleVariant {$ELSE} Variant {$ENDIF} ) )

            i := Self . Invoke ( DispatchId , GUID_NULL , LOCALE_SYSTEM_DEFAULT , Param , DispParam , @ Result , @ ExceptInfo , @ ArgErr )
            {$IFNDEF Delphi3UP}
            try:
                if not Succeeded ( i ) then:
                    if i = DISP_E_EXCEPTION then:
                        raise Exception . Create ( OleStrToString ( ExceptInfo . bstrSource ) + ': ' + OleStrToString ( ExceptInfo . bstrDescription ) )
                    else:
                        raise Exception . Create ( SysErrorMessage ( i ) )
            finally:
                SysFreeString ( ExceptInfo . bstrSource )
                SysFreeString ( ExceptInfo . bstrDescription )
                SysFreeString ( ExceptInfo . bstrHelpFile )
            {$ELSE}
            if not Succeeded ( i ) then:
                if i = DISP_E_EXCEPTION then:
                    {$IFDEF FPC}
                    raise Exception . Create ( ExceptInfo . Source + ': ' + ExceptInfo . Description ) {$ELSE} raise Exception . Create ( ExceptInfo . bstrSource + ': ' + ExceptInfo . bstrDescription )
                    {$ENDIF}
                else:
                    raise Exception . Create ( SysErrorMessage ( i ) )
        {$ENDIF}
        finally:
            for i := 0 to High ( Par ) do:
                if DispParam . rgvarg [ i ] . vt = ( VT_VARIANT or VT_BYREF ) then:
                    if {$IFDEF DELPHI4UP} POleVariant {$ELSE} PVariant {$ENDIF} ( DispParam . rgvarg [ i ] . pvarVal ) <> nil then:
                        Dispose ( {$IFDEF DELPHI4UP} POleVariant {$ELSE} PVariant {$ENDIF} ( DispParam . rgvarg [ i ] . pvarVal ) )
            FreeMem ( DispParam . rgvarg , sizeof ( TVariantArg ) * ( High ( Par ) + 1 ) )
    finally:
        for i := WSFreeList . Count - 1 downto 0 do:
            SysFreeString ( WSFreeList [ i ] )
        WSFreeList . Free
{$ENDIF}

{ TPSTypeRec_ProcPtr }

procedure TPSTypeRec_ProcPtr . CalcSize:
    FRealSize := 3 * sizeof ( Pointer )

end.
