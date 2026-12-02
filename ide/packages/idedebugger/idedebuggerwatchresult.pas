unit IdeDebuggerWatchResult

{$mode objfpc}
{$H+}
{$ModeSwitch typehelpers}
{$IFDEF INLINE_OFF}
{$INLINE OFF}
{$ENDIF}

interface

// LazDebuggerIntf
// IdeIntf
// LclBase
// IdeDebugger
uses Classes , SysUtils , Types , LazDebuggerIntf , LazDebuggerIntfBaseTypes , LazDebuggerIntfFloatTypes , IdeDebuggerWatchValueIntf , LazUTF8 , Laz2_XMLCfg , LazLoggerBase , IdeDebuggerUtils , LazDebuggerValueConverter

type

    TWatchResultData = class
    TWatchResultDataError = class
    TWatchResultStorage = class
    PWatchResultTypeStructFieldInfo = ^ TWatchResultTypeStructFieldInfo
    TOverrideTemplateData = TWatchResultDataError

    { TWatchResultValue }

    TWatchResultValue = object:
        protected
        function GetIsDephtlessData : Boolean; inline;
        function GetAsString : RawByteString; inline;
        function GetAsWideString : WideString; inline;
        function GetAsQWord : QWord; inline;
        function GetAsInt64 : Int64; inline;
        function GetAsSingle : Single; inline;
        function GetAsDouble : Double; inline;
        function GetAsExtended : TDbgExtended; inline;
        function GetAsFloat : Extended; inline;
        // Int, Enum
        function GetByteSize : Integer; inline;
        function GetFloatPrecission : TLzDbgFloatPrecission; inline;
        // static array
        function GetLowBound : Int64; inline;
        // Set (Active Elements)
        function GetCount : Integer; inline;
        // Array (Declared Len / Actual Len)
        function GetLength : Integer; inline;
        // Set/Array
        function GetElementName ( AnIndex : integer ) : String; inline;
        // Ptr
        function GetDerefData : TWatchResultData; inline;
        // Ptr
        function GetBoundType : TWatchResultData; inline;
        function GetErrorKind : TLzDbgErrorKind; inline;
        // NESTED TYPE FOR NESTED STORAGE
        function GetEntryTemplate : TWatchResultData; inline;
        // struct
        function GetDataAddress : TDBGPtr; inline;
        //    function GetStructFlags: TLzDbgStructFlags;  inline;
        function GetStructType : TLzDbgStructType; inline;
        // TWatchResTypeStruct ;
        function GetAnchestor : TWatchResultData; inline;
        function GetFieldCount : Integer; inline;
        function GetField ( AnIndex : Integer ) : TWatchResultData; inline;
        function GetFieldInfo ( AnIndex : Integer ) : PWatchResultTypeStructFieldInfo; inline;
        procedure AfterAssign ( ATypeOnly : Boolean = False )
        procedure DoFree
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean )
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean )

    { TWatchResultValueTextBase }

    TWatchResultValueTextBase = object ( TWatchResultValue ):
        private
        FText : RawByteString
        protected
        // TODO: if the debugger introduces different len -limits depending on depth....
        function GetIsDephtlessData : Boolean; inline;
        property GetAsString : RawByteString read FText
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean )
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean )

    { TWatchResultValueMemDump }

    TWatchResultValueMemDump = object ( TWatchResultValue ):
        private
        FText : RawByteString
        FAddress : TDBGPtr
        protected
        const VKind = rdkMemDump
        protected
        // TODO: if the debugger introduces different len -limits depending on depth....
        function GetIsDephtlessData : Boolean; inline;
        property GetAsString : RawByteString read FText
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean )
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean )
        property GetDataAddress : TDBGPtr read FAddress

    { TWatchResultValuePrePrinted }

    TWatchResultValuePrePrinted = object ( TWatchResultValueTextBase ):
        protected
        const VKind = rdkPrePrinted

    { TWatchResultValueString }

    TWatchResultValueString = object ( TWatchResultValueTextBase ):
        protected
        const VKind = rdkString
        private
        FAddress : TDBGPtr
        protected
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean )
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean )
        property GetDataAddress : TDBGPtr read FAddress

    { TWatchResultValueWideString }

    TWatchResultValueWideString = object ( TWatchResultValue ):
        protected
        const VKind = rdkWideString
        private
        FWideText : WideString
        FAddress : TDBGPtr
        protected
        // TODO: if the debugger introduces different len -limits depending on depth....
        function GetIsDephtlessData : Boolean; inline;
        property GetAsWideString : WideString read FWideText
        function GetAsString : RawByteString; inline;
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean )
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean )
        property GetDataAddress : TDBGPtr read FAddress

    { TWatchResultValueOrdNumBase }

    TWatchResultValueOrdNumBase = object ( TWatchResultValue ):
        private
        FNumValue : QWord
        protected
        function GetIsDephtlessData : Boolean; inline;
        property GetAsQWord : QWord read FNumValue
        function GetAsInt64 : Int64; inline;
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean )
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean )

    { TWatchResultTypeOrdNum }

    TWatchResultTypeOrdNum = object ( TWatchResultValue ):
        private
        FNumByteSize : Integer
        // SmallInt
        protected
        property GetByteSize : Integer read FNumByteSize
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean )
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean )

    { TWatchResultValueSignedNum }

    TWatchResultValueSignedNum = object ( TWatchResultValueOrdNumBase ):
        protected
        const VKind = rdkSignedNumVal
        protected
        function GetAsString : RawByteString; inline;

    { TWatchResultValueUnsignedNum }

    TWatchResultValueUnsignedNum = object ( TWatchResultValueOrdNumBase ):
        protected
        const VKind = rdkUnsignedNumVal
        protected
        function GetAsString : RawByteString; inline;

    { TWatchResultValueChar }

    TWatchResultValueChar = object ( TWatchResultValueOrdNumBase ):
        protected
        const VKind = rdkChar
        protected
        function GetAsString : RawByteString; inline;
        function GetAsWideString : WideString; inline;

    { TWatchResultValuePointer }

    TWatchResultValuePointer = object ( TWatchResultValueOrdNumBase ):
        protected
        const VKind = rdkPointerVal
        protected
        //function GetIsDephtlessData: Boolean; inline; // Done in TWatchResultDataPointer
        function GetAsString : RawByteString; inline;
        property GetDataAddress : TDBGPtr read FNumValue

    { TWatchResultTypePointer }

    TWatchResultTypePointer = object ( TWatchResultValue ):
        private
        FDerefData : TWatchResultData
        // This may contain "Value"-Data. Will be stored in NestedStorage
        protected
        property GetDerefData : TWatchResultData read FDerefData
        property GetEntryTemplate : TWatchResultData read FDerefData
        function GetAsString : RawByteString; inline;
        procedure AfterAssign ( ATypeOnly : Boolean = False )
        procedure DoFree
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean )
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean )

    { TWatchResultValueFloat }

    { TWatchResultValueFloatBase }

    { TGenericWatchResultValueFloat }

    generic TGenericWatchResultValueFloat < TFLOAT > = object ( TWatchResultValue ):
        protected
        const VKind = rdkFloatVal
        private
        FFloatValue : TFLOAT
        protected
        function GetIsDephtlessData : Boolean; inline;
        function GetAsSingle : Single; inline;
        function GetAsDouble : Double; inline;
        function GetAsExtended : TDbgExtended; inline;
        function GetAsFloat : Extended
        function GetAsString : RawByteString; inline;
        (* Once Saved/Loaded precission may be lowered *)
        procedure SetFromString ( s : string ); inline;
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean )
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean )

    { TWatchResultValueFloat }

    TWatchResultValueFloat = specialize TGenericWatchResultValueFloat < Extended >

    { TWatchResultValueSingle }

    TWatchResultValueSingle = object ( specialize TGenericWatchResultValueFloat < Single > ):
        protected
        function GetFloatPrecission : TLzDbgFloatPrecission; inline;

    { TWatchResultValueDouble }

    TWatchResultValueDouble = object ( specialize TGenericWatchResultValueFloat < Double > ):
        protected
        function GetFloatPrecission : TLzDbgFloatPrecission; inline;

    { TWatchResultValueExtended }

    TWatchResultValueExtended = object ( specialize TGenericWatchResultValueFloat < TDbgExtended > ):
        protected
        function GetFloatPrecission : TLzDbgFloatPrecission; inline;

    { TWatchResultTypeFloat }

    TWatchResultTypeFloat = object ( TWatchResultValue ):
        private
        FFloatPrecission : TLzDbgFloatPrecission
        protected
        property GetFloatPrecission : TLzDbgFloatPrecission read FFloatPrecission
        function GetAsString : RawByteString; inline;
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean )
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean )

    { TWatchResultValueBoolean }

    TWatchResultValueBoolean = object ( TWatchResultValueOrdNumBase ):
        protected
        const VKind = rdkBool
        protected
        function GetAsString : RawByteString; inline;

    { TWatchResultValueEnumBase }

    TWatchResultValueEnumBase = object ( TWatchResultValueOrdNumBase ):
        private
        FName : RawByteString
        protected
        property GetAsString : RawByteString read FName
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean )
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean )

    { TWatchResultValueEnum }

    TWatchResultValueEnum = object ( TWatchResultValueEnumBase ):
        protected
        const VKind = rdkEnum

    { TWatchResultValueEnumVal }

    TWatchResultValueEnumVal = object ( TWatchResultValueEnumBase ):
        protected
        const VKind = rdkEnumVal

    { TWatchResultValueSet }

    TWatchResultValueSet = object ( TWatchResultValue ):
        protected
        const VKind = rdkSet
        private
        FNames : Array of String
        protected
        function GetIsDephtlessData : Boolean; inline;
        function GetCount : Integer; inline;
        function GetElementName ( AnIndex : integer ) : String; inline;
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean )
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean )

    { TWatchResultValueError }

    TWatchResultValueError = object ( TWatchResultValueTextBase ):
        protected
        const VKind = rdkError
        private
        FErrorKind : TLzDbgErrorKind
        protected
        function GetErrorKind : TLzDbgErrorKind; inline;

    TWatchResultValueVariant = object ( TWatchResultValue ):
        protected
        const VKind = rdkVariant
        private
        FVariantData : TWatchResultData
        // This may contain "Value"-Data. Will be stored in NestedStorage
        FVisibility : TLzDbgFieldVisibility
        FName : RawByteString
        protected
        property GetDerefData : TWatchResultData read FVariantData
        property GetAsString : RawByteString read FName
        procedure AfterAssign ( ATypeOnly : Boolean = False )
        procedure DoFree
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean )
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean )

    { TWatchResultValueArrayBase }

    TWatchResultValueArrayBase = object ( TWatchResultValue ):
        private
        FEntries : TWatchResultStorage
        protected
        function GetCount : Integer
        procedure AfterAssign ( ATypeOnly : Boolean = False )
        procedure DoFree
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean )
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean )

    { TWatchResultTypeArrayBase }

    TWatchResultTypeArrayBase = object ( TWatchResultValue ):
        private
        FEntryTemplate : TWatchResultData
        protected
        property GetEntryTemplate : TWatchResultData read FEntryTemplate
        procedure AfterAssign ( ATypeOnly : Boolean = False )
        procedure DoFree
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean )
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean )

    { TWatchResultValuePCharOrString }

    TWatchResultValuePCharOrString = object ( TWatchResultValueArrayBase ):
        protected
        const VKind = rdkPCharOrString

    { TWatchResultValueArray }

    TWatchResultValueArray = object ( TWatchResultValueArrayBase ):
        protected
        const VKind = rdkArray

    { TWatchResultValueUnknowArray }

    TWatchResultValueUnknowArray = object ( TWatchResultValueArray ):
        private
        FLowBound : Int64
        FLength : Integer
        protected
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean )
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean )
        property GetLowBound : Int64 read FLowBound
        property GetLength : Integer read FLength

    { TWatchResultValueDynArray }

    TWatchResultValueDynArray = object ( TWatchResultValueArray ):
        private
        FAddress : TDBGPtr
        FLength : Integer
        protected
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean )
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean )
        property GetDataAddress : TDBGPtr read FAddress
        property GetLength : Integer read FLength

    { TWatchResultValueStatArray }

    TWatchResultValueStatArray = object ( TWatchResultValueArray ):

    { TWatchResultTypeArray }

    TWatchResultTypeArray = object ( TWatchResultTypeArrayBase ):
        private
        protected

    { TWatchResultTypeStatArray }

    TWatchResultTypeStatArray = object ( TWatchResultTypeArrayBase ):
        private
        FBoundType : TWatchResultData
        FLowBound : Int64
        FLength : Integer
        protected
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean )
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean )
        property GetLowBound : Int64 read FLowBound
        property GetLength : Integer read FLength

    TWatchResultTypeStructFieldInfo = packed record:
        FieldName : String
        FieldVisibility : TLzDbgFieldVisibility
        FieldFlags : TLzDbgFieldFlags
        Field : TWatchResultData

    //  TLzDbgStructFlag      = (dsfNil, dsfDummyAnchestor);
    //  TLzDbgStructFlags     = set of TLzDbgStructFlag;

    { TWatchResultValueStruct }

    TWatchResultValueStruct = object ( TWatchResultValue ):
        protected
        const VKind = rdkStruct

    { TWatchResultValueStructWithRef }

    TWatchResultValueStructWithRef = object ( TWatchResultValueStruct ):
        private
        FDataAddress : TDBGPtr
        public
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean )
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean )
        property GetDataAddress : TDBGPtr read FDataAddress

    { TWatchResultValueConverted }

    TWatchResultValueConverted = object ( TWatchResultValue ):
        protected
        const VKind = rdkConvertRes

    { TWatchResultTypeStructBase }

    TWatchResultTypeStructBase = object ( TWatchResultValue ):
        private
        FFieldData : packed array of TWatchResultTypeStructFieldInfo
        public
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean )
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean )
        function GetFieldCount : Integer; inline;
        function GetFieldInfo ( AnIndex : Integer ) : PWatchResultTypeStructFieldInfo; inline;
        procedure AfterAssign ( ATypeOnly : Boolean = False )
        procedure CopyFieldsProtoFrom ( const ASource : TWatchResultTypeStructBase ); inline;
        procedure DoFree

    { TWatchResultTypeStruct }

    TWatchResultTypeStruct = object ( TWatchResultTypeStructBase ):
        private
        FStructType : TLzDbgStructType
        //    FStructFlags: TLzDbgStructFlags; // dsfDummyAnchestor
        FAnchestor : TWatchResultData
        public
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean )
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean )
        property GetStructType : TLzDbgStructType read FStructType
        //    property GetStructFlags: TLzDbgStructFlags read FStructFlags;
        property GetAnchestor : TWatchResultData read FAnchestor
        procedure AfterAssign ( ATypeOnly : Boolean = False )
        procedure DoFree

    { TWatchResultTypeConverted }

    TWatchResultTypeConverted = object ( TWatchResultTypeStructBase ):
        private
        FHandler : ILazDbgValueConverterIntf
        public
        procedure AfterAssign ( ATypeOnly : Boolean = False )
        procedure DoFree

    { TWatchResultTypeProc }

    TWatchResultTypeProc = object ( TWatchResultValue ):
        private
        FText : RawByteString
        protected
        property GetAsString : RawByteString read FText
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean )
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean )

    { TWatchResultValueProcBase }

    TWatchResultValueProcBase = object ( TWatchResultValueOrdNumBase ):
        private
        FLoc : String
        protected
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean )
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean )

    TWatchResultValueFunc = object ( TWatchResultValueProcBase ):
        protected
        const VKind = rdkFunction

    TWatchResultValueProc = object ( TWatchResultValueProcBase ):
        protected
        const VKind = rdkProcedure

    TWatchResultValueFuncRef = object ( TWatchResultValueProcBase ):
        protected
        const VKind = rdkFunctionRef

    TWatchResultValueProcRef = object ( TWatchResultValueProcBase ):
        protected
        const VKind = rdkProcedureRef

    { TWatchResultStorageOverrides }

    generic TWatchResultStorageOverrides < _OVERRIDE_DATA > = object:
        private
        type
            TWatchResultStorageOverrideEntry = packed record:
                FIndex : integer
                FData : _OVERRIDE_DATA
            TWatchResultStorageOverrideEntries = packed array of TWatchResultStorageOverrideEntry
        private
        FOverrideEntries : TWatchResultStorageOverrideEntries
        FOverrideCount : Integer
        public
        procedure Assign ( ASource : TWatchResultStorageOverrides )
        procedure Add ( AnIndex : Integer ; const AnOverrideData : _OVERRIDE_DATA ); inline;
        function Get ( AnIndex : Integer ; out AnOverrideData : _OVERRIDE_DATA ) : Boolean
        procedure Clear
        // doesnt yet call afterFree for nested data
        procedure AfterLastAdd

    { TWatchResultStorageOverridesWithData }

    generic TWatchResultStorageOverridesWithData < _OVERRIDE_DATA , _ENTRY_DATA > = object ( specialize TWatchResultStorageOverrides < _OVERRIDE_DATA > ):
        private
        type
            TEntryDataArray = packed array of _ENTRY_DATA
        private
        const DATA_OVERRIDE_MARK_B = $D2
        DATA_OVERRIDE_MARK_W = $D24B
        DATA_OVERRIDE_MARK_L = $D24B4BD2
        public
        // inline;
        procedure Add ( AnIndex : Integer ; var AStoredData : _ENTRY_DATA ; const AData : _OVERRIDE_DATA ); reintroduce;
        // inline;
        function Get ( AnIndex : Integer ; const AStoredData : _ENTRY_DATA ; out AData : _OVERRIDE_DATA ) : Boolean; reintroduce;
        procedure Clear ( var AStoredData : TEntryDataArray ; AFirst : Integer = 0 ); inline;
        procedure Clear ( AnIndex : Integer ; var AStoredData : _ENTRY_DATA )
        // inline;

    { TWatchResultStorage }

    PWatchResultStorage = ^ TWatchResultStorage

    TWatchResultStorage = class:
        public
        const TAG_CNT = 'Cnt'
        TAG_ERR = 'IsErr'
        TAG_ALL_ERR = 'AllErrLvl'
        protected
        function GetCount : integer; virtual; abstract;
        procedure SetCount ( AValue : integer ); virtual; abstract;
        procedure SetNestedStorage ( AValue : TWatchResultStorage ); virtual;
        function GetNestedStorage : TWatchResultStorage; virtual;
        function GetNestedStoragePtr : PWatchResultStorage; virtual;
        procedure Assign ( ASource : TWatchResultStorage ); virtual; abstract;
        procedure ImportOverrides ( ASource : TWatchResultStorage ; var AnOverrideTemplate : TOverrideTemplateData ); virtual;
        public
        function CreateCopy : TWatchResultStorage
        //virtual;
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; ANestLvl : Integer = 0 ); virtual; abstract;
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; ANestLvl : Integer = 0 ); virtual; abstract;
        procedure SaveToIndex ( AnIndex : Integer ; AData : TWatchResultData ; var AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ); virtual; abstract;
        procedure LoadFromIndex ( AnIndex : Integer ; out AData : TWatchResultData ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ); virtual; abstract;
        property Count : integer read GetCount write SetCount
        property NestedStorage : TWatchResultStorage read GetNestedStorage write SetNestedStorage
        property NestedStoragePtr : PWatchResultStorage read GetNestedStoragePtr
    TWatchResultStorageClass = class of TWatchResultStorage

    // TWatchResultDataPrePrinted
    // TWatchResultDataString
    // TWatchResultDataWideString
    // TWatchResultDataChar
    // TWatchResultDataSignedNum
    // TWatchResultDataUnSignedNum
    // TWatchResultDataPointer
    // TWatchResultDataFloat
    // TWatchResultDataBoolean
    // TWatchResultDataEnum
    // TWatchResultDataEnumVal
    // TWatchResultDataSet
    // TWatchResultDataVariant
    // TWatchResultDataPCharOrString
    // TWatchResultDataArray
    // TWatchResultDataDynArray
    // TWatchResultDataStatArray
    // TWatchResultDataStruct
    // TWatchResultDataRefStruct
    // TWatchResultDataConverted
    // TWatchResultDataFunc,
    // TWatchResultDataProc,
    // TWatchResultDataFuncRef,
    // TWatchResultDataProcRef,
    // TWatchResultDataMemDump
    // TWatchResultDataError
    TWatchResultDataClassID = ( wdPrePrint , wdString , wdWString , wdChar , wdSNum , wdUNum , wdPtr , wdFloat , wdBool , wdEnum , wdEnumVal , wdSet , wdVar , wdPChrStr , wdArray , wdDynA , wdStatA , wdStruct , wdStructRef , wdConverted , wdFunc , wdProc , wdFuncRef , wdProcRef , wdMemDump , wdErr )

    //TWatchResultDataFlag = (wdfNoData);
    //TWatchResultDataFlags = set of TWatchResultDataFlag;

    TWatchResultDataFieldInfo = record:
        FieldName : String
        FieldVisibility : TLzDbgFieldVisibility
        FieldFlags : TLzDbgFieldFlags
        Field : TWatchResultData
        Owner : TWatchResultData
        // defined in class

    { TWatchResultDataEnumerator }

    TWatchResultDataEnumerator = class:
        private
        FSource : TWatchResultData
        FIndex : Integer
        function GetCurrent : TWatchResultDataFieldInfo; virtual;
        public
        constructor Create ( ARes : TWatchResultData )
        function MoveNext : Boolean; virtual;
        property Current : TWatchResultDataFieldInfo read GetCurrent

    //TWatchResultDataEnumerator = class

    { TWatchResultData }

    TWatchResultData = class abstract ( TObject , IWatchResultDataIntf ):
        private
        FTypeName : String
        //    FDataFlags: TWatchResultDataFlags;
        //  Addr: TDbgPtr;
        // MemDump
        function GetBackendValueHandler : ILazDbgValueConverterIntf; virtual;
        //abstract;
        function GetClassID : TWatchResultDataClassID; virtual;
        function GetInternalObject : TObject
        protected
        class function GetStorageClass : TWatchResultStorageClass; virtual; abstract;
        function CreateStorage : TWatchResultStorage; virtual; abstract;
        function MaybeUpdateProto ( var AProtoData : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AStorage : PWatchResultStorage ; ARecurse : boolean = False ; ASkipStorage : boolean = False ) : boolean; virtual; abstract;
        procedure AfterSaveToIndex ( AStorage : TWatchResultStorage ; AnIndex : Integer ; var AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ); virtual;
        procedure AfterLoadFromIndex ( AStorage : TWatchResultStorage ; AnIndex : Integer ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ); virtual;
        procedure ClearData; virtual; abstract;
        protected
        //abstract;
        function GetValueKind : TWatchResultDataKind; virtual;
        function GetTypeName : String; virtual;
        function GetIsFullDephtEvaluated : Boolean; virtual;
        function GetAsString : RawByteString; virtual; abstract;
        function GetAsDesc : String; virtual; abstract;
        function GetAsWideString : WideString; virtual; abstract;
        function GetAsQWord : QWord; virtual; abstract;
        function GetAsInt64 : Int64; virtual; abstract;
        function GetAsSingle : Single; virtual; abstract;
        function GetAsDouble : Double; virtual; abstract;
        function GetAsExtended : TDbgExtended; virtual; abstract;
        function GetAsFloat : Extended; virtual; abstract; deprecated;
        function GetByteSize : Integer; virtual; abstract;
        function GetFloatPrecission : TLzDbgFloatPrecission; virtual; abstract;
        function GetCount : Integer; virtual; abstract;
        function GetLength : Integer; virtual; abstract;
        function GetElementName ( AnIndex : integer ) : String; virtual; abstract;
        function GetDerefData : TWatchResultData; virtual; abstract;
        function GetDerefDataIntf : IWatchResultDataIntf
        function GetNestedType : TWatchResultData; virtual; abstract;
        function GetArrayType : TLzDbgArrayType; virtual; abstract;
        function GetBoundType : TWatchResultData; virtual; abstract;
        function GetBoundTypeIntf : IWatchResultDataIntf
        function GetLowBound : Int64; virtual; abstract;
        function GetSelectedEntry : TWatchResultData; virtual; abstract;
        function GetSelectedEntryIntf : IWatchResultDataIntf
        function GetDataAddress : TDBGPtr; virtual; abstract;
        function GetHasDataAddress : Boolean; virtual;
        function GetStructType : TLzDbgStructType; virtual; abstract;
        function GetAnchestor : TWatchResultData; virtual; abstract;
        function GetAnchestorCount : Integer; virtual; abstract;
        function GetAnchestors ( AnIndex : Integer ) : TWatchResultData; virtual; abstract;
        function GetAnchestorIntf : IWatchResultDataIntf
        function GetAnchestorsIntf ( AnIndex : Integer ) : IWatchResultDataIntf
        function GetDirectFieldCount : Integer; virtual; abstract;
        function GetFieldCount : Integer; virtual; abstract;
        function GetFields ( AnIndex : Integer ) : TWatchResultDataFieldInfo; virtual; abstract;
        function GetFieldsIntf ( AnIndex : Integer ) : TWatchResultDataFieldInfoIntf
        function GetConvertedRes : TWatchResultData; virtual;
        function GetErrorKind : TLzDbgErrorKind; virtual;
        function GetFieldVisibility : TLzDbgFieldVisibility; virtual; abstract;
        public
        constructor CreateEmpty
        class function CreateFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ) : TWatchResultData; overload;
        class function CreateFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean = False ) : TWatchResultData; overload;
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean = False ); virtual;
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean = False ); virtual;
        procedure Assign ( ASource : TWatchResultData ; ATypeOnly : Boolean = False ); virtual;
        function CreateCopy ( ATypeOnly : Boolean = False ) : TWatchResultData

        (* HandleExpressionSuffix
       if a value other than "self" is returned, the caller is responsible to free it
    *)
        function HandleExpressionSuffix ( ASuffix : String ) : TWatchResultData; virtual;
        function GetEnumerator : TWatchResultDataEnumerator; virtual;
        public
        property ValueKind : TWatchResultDataKind read GetValueKind
        property TypeName : String read GetTypeName
        property IsFullDephtEvaluated : Boolean read GetIsFullDephtEvaluated

        property AsString : RawByteString read GetAsString
        property AsDesc : String read GetAsDesc
        property AsWideString : WideString read GetAsWideString
        property AsQWord : QWord read GetAsQWord
        property AsInt64 : Int64 read GetAsInt64
        property AsSingle : Single read GetAsSingle
        property AsDouble : Double read GetAsDouble
        property AsExtended : TDbgExtended read GetAsExtended
        property AsFloat : Extended read GetAsFloat
        deprecated

        property ByteSize : Integer read GetByteSize
        property FloatPrecission : TLzDbgFloatPrecission read GetFloatPrecission
        property DerefData : TWatchResultData read GetDerefData
        property NestedType : TWatchResultData read GetNestedType
        // NESTED TYPE FOR NESTED STORAGE

        property ElementName [ AnIndex : Integer ] : String read GetElementName
        property BackendValueHandler : ILazDbgValueConverterIntf read GetBackendValueHandler

        // Array
        property ArrayType : TLzDbgArrayType read GetArrayType
        property LowBound : Int64 read GetLowBound
        property Count : Integer read GetCount
        // Count of Entries evaluated
        property ArrayLength : Integer read GetLength
        // Declared Length
        property BoundType : TWatchResultData read GetBoundType
        procedure SetSelectedIndex ( AnIndex : Integer ); virtual;
        property SelectedEntry : TWatchResultData read GetSelectedEntry

        property DataAddress : TDBGPtr read GetDataAddress
        property HasDataAddress : Boolean read GetHasDataAddress

        // Struct
        property StructType : TLzDbgStructType read GetStructType
        //    property StructFlags: TLzDbgStructFlags read FStructFlags;
        property Anchestor : TWatchResultData read GetAnchestor
        property AnchestorCount : Integer read GetAnchestorCount
        property Anchestors [ AnIndex : Integer ] : TWatchResultData read GetAnchestors

        property FieldCount : Integer read GetFieldCount
        property DirectFieldCount : Integer read GetDirectFieldCount
        // without inherited fields
        property Fields [ AnIndex : Integer ] : TWatchResultDataFieldInfo read GetFields

        property ConvertedRes : TWatchResultData read GetConvertedRes

        property ErrorKind : TLzDbgErrorKind read GetErrorKind

        // variant
        property FieldVisibility : TLzDbgFieldVisibility read GetFieldVisibility
    TWatchResultDataClass = class of TWatchResultData

    { TWatchResultDataEx - Declare Setters for TCurrentResData }

    TWatchResultDataEx = class ( TWatchResultData ):
        public
        procedure SetTypeName ( ATypeName : String )
        procedure SetDerefData ( ADerefData : TWatchResultData ); virtual;
        procedure SetDataAddress ( AnAddr : TDbgPtr ); virtual;
        procedure SetEntryPrototype ( AnEntry : TWatchResultData ); virtual;
        procedure WriteEntryToStorage ( AnIndex : Integer ); virtual;
        procedure WriteValueToStorage ( AnIndex : Integer ; AValue : TWatchResultData ); virtual;
        procedure SetEntryCount ( ACount : Integer ); virtual;
        procedure SetAnchestor ( AnAnchestor : TWatchResultData ); virtual;
        procedure SetFieldCount ( ACount : integer ); virtual;
        procedure SetField ( AnIndex : Integer ; AFieldName : String ; AVisibility : TLzDbgFieldVisibility ; AFlags : TLzDbgFieldFlags ; AData : TWatchResultData ); virtual;
        function AddField ( AFieldName : String ; AVisibility : TLzDbgFieldVisibility ; AFlags : TLzDbgFieldFlags ; AData : TWatchResultData ) : Integer; virtual;
        procedure SetFieldData ( AnIndex : Integer ; AData : TWatchResultData ); virtual;

    { TGenericWatchResultData }

    generic TGenericWatchResultData < _DATA > = class ( TWatchResultDataEx ):
        protected
        type
            { TGenericBasicWatchResultStorage }

            TGenericBasicWatchResultStorage = class ( TWatchResultStorage ):
                strict private
                type
                    TDataArray = packed array of _DATA
                protected
                FDataArray : TDataArray
                protected
                function GetCount : integer; override;
                procedure SetCount ( AValue : integer ); override;
                procedure AssignDataArray ( ASource : TWatchResultStorage ); virtual;
                procedure Assign ( ASource : TWatchResultStorage ); override;
                procedure ImportOverrides ( ASource : TWatchResultStorage ; var AnOverrideTemplate : TOverrideTemplateData ); override;
                public
                // DoFree() for items
                destructor Destroy; override;
                procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; ANestLvl : Integer = 0 ); override;
                procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; ANestLvl : Integer = 0 ); override;
                procedure SaveToIndex ( AnIndex : Integer ; AData : TWatchResultData ; var AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ); override;
                procedure LoadFromIndex ( AnIndex : Integer ; out AData : TWatchResultData ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ); override;

            { TGenericWatchResultStorage }

            TGenericWatchResultStorage = class ( TGenericBasicWatchResultStorage ):
                private
                type
                    _ERROR_DATA = TWatchResultValueError
                    _ERROR_CLASS = TWatchResultDataError
                    TErrorStorage = specialize TWatchResultStorageOverridesWithData < _ERROR_DATA , _DATA >
                strict private
                FErrorStore : TErrorStorage
                protected
                procedure SetCount ( AValue : integer ); override;
                procedure AssignDataArray ( ASource : TWatchResultStorage ); override;
                procedure Assign ( ASource : TWatchResultStorage ); override;
                procedure ImportOverrides ( ASource : TWatchResultStorage ; var AnOverrideTemplate : TOverrideTemplateData ); override;
                public
                destructor Destroy; override;
                procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; ANestLvl : Integer = 0 ); override;
                procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; ANestLvl : Integer = 0 ); override;
                procedure SaveToIndex ( AnIndex : Integer ; AData : TWatchResultData ; var AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ); override;
                procedure LoadFromIndex ( AnIndex : Integer ; out AData : TWatchResultData ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ); override;

            { TGenericNestedWatchResultStorage }

            TGenericNestedWatchResultStorage = class ( TGenericWatchResultStorage ):
                private
                FNestedStorage : TWatchResultStorage
                protected
                procedure SetCount ( AValue : integer ); override;
                function GetNestedStorage : TWatchResultStorage; override;
                procedure SetNestedStorage ( AValue : TWatchResultStorage ); override;
                function GetNestedStoragePtr : PWatchResultStorage; override;
                procedure Assign ( ASource : TWatchResultStorage ); override;
                public
                destructor Destroy; override;
                procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; ANestLvl : Integer = 0 ); override;
                procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; ANestLvl : Integer = 0 ); override;

            { TGenericWatchResultData }
        private
        FData : _DATA
        protected
        class function GetStorageClass : TWatchResultStorageClass; override;
        function CreateStorage : TWatchResultStorage; override;
        class procedure UpdateStorage ( AStorage : PWatchResultStorage ; const AData : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData )
        function MaybeUpdateProto ( var AProtoData : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AStorage : PWatchResultStorage ; ARecurse : boolean = False ; ASkipStorage : boolean = False ) : boolean; override;
        procedure ClearData; override;
        protected
        function GetValueKind : TWatchResultDataKind; override;
        function GetIsFullDephtEvaluated : Boolean; override;
        function GetAsString : RawByteString; override;
        function GetAsDesc : String; override;
        function GetAsWideString : WideString; override;
        function GetAsQWord : QWord; override;
        function GetAsInt64 : Int64; override;
        function GetAsSingle : Single; override;
        function GetAsDouble : Double; override;
        function GetAsExtended : TDbgExtended; override;
        function GetAsFloat : Extended; override; deprecated;
        function GetByteSize : Integer; override;
        function GetFloatPrecission : TLzDbgFloatPrecission; override;
        function GetCount : Integer; override;
        function GetLength : Integer; override;
        function GetElementName ( AnIndex : integer ) : String; override;
        function GetDerefData : TWatchResultData; override;
        function GetNestedType : TWatchResultData; override;
        function GetArrayType : TLzDbgArrayType; override;
        function GetBoundType : TWatchResultData; override;
        function GetLowBound : Int64; override;
        function GetSelectedEntry : TWatchResultData; override;
        function GetDataAddress : TDBGPtr; override;
        function GetStructType : TLzDbgStructType; override;
        // TODO move to With_Type
        function GetAnchestor : TWatchResultData; override;
        function GetAnchestorCount : Integer; override;
        function GetAnchestors ( AnIndex : Integer ) : TWatchResultData; override;
        function GetDirectFieldCount : Integer; override;
        function GetFieldCount : Integer; override;
        function GetFields ( AnIndex : Integer ) : TWatchResultDataFieldInfo; override;
        function GetFieldVisibility : TLzDbgFieldVisibility; override;
        public
        destructor Destroy; override;
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean = False ); override;
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean = False ); override;
        procedure Assign ( ASource : TWatchResultData ; ATypeOnly : Boolean = False ); override;

    { TGenericWatchResultDataWithType }

    generic TGenericWatchResultDataWithType < _DATA , _TYPE > = class ( specialize TGenericWatchResultData < _DATA > ):
        private
        FType : _TYPE
        protected
        function GetByteSize : Integer; override;
        function GetFloatPrecission : TLzDbgFloatPrecission; override;
        function GetNestedType : TWatchResultData; override;
        function GetBoundType : TWatchResultData; override;
        function GetLowBound : Int64; override;
        function GetSelectedEntry : TWatchResultData; override;
        function GetStructType : TLzDbgStructType; override;
        function GetAnchestor : TWatchResultData; override;
        function GetDirectFieldCount : Integer; override;
        function GetFieldCount : Integer; override;
        function GetFields ( AnIndex : Integer ) : TWatchResultDataFieldInfo; override;
        public
        destructor Destroy; override;
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean = False ); override;
        procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean = False ); override;
        procedure Assign ( ASource : TWatchResultData ; ATypeOnly : Boolean = False ); override;

    { TWatchResultDataPrePrinted }

    TWatchResultDataPrePrinted = class ( specialize TGenericWatchResultData < TWatchResultValuePrePrinted > ):
        private
        function GetClassID : TWatchResultDataClassID; override;
        public
        constructor Create ( APrintedVal : String )

    { TWatchResultDataMemDump }

    TWatchResultDataMemDump = class ( specialize TGenericWatchResultData < TWatchResultValueMemDump > ):
        private
        function GetClassID : TWatchResultDataClassID; override;
        protected
        function GetHasDataAddress : Boolean; override;
        function GetDataAddress : TDBGPtr; override;
        public
        constructor Create ( APrintedVal : RawByteString )
        procedure SetDataAddress ( AnAddr : TDbgPtr ); override;

    { TWatchResultDataString }

    TWatchResultDataString = class ( specialize TGenericWatchResultData < TWatchResultValueString > ):
        private
        function GetClassID : TWatchResultDataClassID; override;
        protected
        function GetHasDataAddress : Boolean; override;
        function GetDataAddress : TDBGPtr; override;
        public
        constructor Create ( AStringVal : String )
        procedure SetDataAddress ( AnAddr : TDbgPtr ); override;

    { TWatchResultDataWideString }

    TWatchResultDataWideString = class ( specialize TGenericWatchResultData < TWatchResultValueWideString > ):
        private
        function GetClassID : TWatchResultDataClassID; override;
        protected
        function GetHasDataAddress : Boolean; override;
        function GetDataAddress : TDBGPtr; override;
        public
        constructor Create ( AStringVal : WideString )
        procedure SetDataAddress ( AnAddr : TDbgPtr ); override;

    { TGenericWatchResultDataSizedNum }

    generic TGenericWatchResultDataSizedNum < _DATA > = class ( specialize TGenericWatchResultDataWithType < _DATA , TWatchResultTypeOrdNum > ):
        protected
        function GetAsQWord : QWord; override;
        function GetAsInt64 : Int64; override;

    { TWatchResultDataChar }

    TWatchResultDataChar = class ( specialize TGenericWatchResultDataSizedNum < TWatchResultValueChar > ):
        private
        function GetClassID : TWatchResultDataClassID; override;
        public
        constructor Create ( ANumValue : QWord ; AByteSize : Integer = 0 )

    { TWatchResultDataSignedNum }

    TWatchResultDataSignedNum = class ( specialize TGenericWatchResultDataSizedNum < TWatchResultValueSignedNum > ):
        private
        function GetClassID : TWatchResultDataClassID; override;
        public
        constructor Create ( ANumValue : Int64 ; AByteSize : Integer = 0 )

    { TWatchResultDataUnSignedNum }

    TWatchResultDataUnSignedNum = class ( specialize TGenericWatchResultDataSizedNum < TWatchResultValueUnsignedNum > ):
        private
        function GetClassID : TWatchResultDataClassID; override;
        public
        constructor Create ( ANumValue : QWord ; AByteSize : Integer = 0 )

    { TWatchResultDataPointer }

    TWatchResultDataPointer = class ( specialize TGenericWatchResultDataWithType < TWatchResultValuePointer , TWatchResultTypePointer > ):
        private
        FCurrentDerefData : TWatchResultData
        // needed if this is an array element
        function GetClassID : TWatchResultDataClassID; override;
        protected
        function GetIsFullDephtEvaluated : Boolean; override;
        function GetHasDataAddress : Boolean; override;
        function GetAsString : RawByteString; override;
        function GetDerefData : TWatchResultData; override;
        class function GetStorageClass : TWatchResultStorageClass; override;
        function CreateStorage : TWatchResultStorage; override;
        function MaybeUpdateProto ( var AProtoData : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AStorage : PWatchResultStorage ; ARecurse : boolean = False ; ASkipStorage : boolean = False ) : boolean; override;
        procedure AfterSaveToIndex ( AStorage : TWatchResultStorage ; AnIndex : Integer ; var AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ); override;
        procedure AfterLoadFromIndex ( AStorage : TWatchResultStorage ; AnIndex : Integer ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ); override;
        procedure ClearData; override;
        public
        procedure SetDerefData ( ADerefData : TWatchResultData ); override;
        public
        constructor Create ( AnAddr : TDBGPtr )

    { TWatchResultDataFloat }

    TWatchResultDataFloat = class ( specialize TGenericWatchResultDataWithType < TWatchResultValueFloat , TWatchResultTypeFloat > ):
        private
        function GetClassID : TWatchResultDataClassID; override;
        public
        constructor Create ( AFloatValue : Extended ; APrecission : TLzDbgFloatPrecission )

    { TWatchResultDataFloatSized }

    //generic TWatchResultDataFloatSized<TFLOAT> = class(specialize TGenericWatchResultData<specialize TGenericWatchResultValueFloat<TFLOAT> >)
    generic TWatchResultDataFloatSized < _DATA > = class ( specialize TGenericWatchResultData < _DATA > ):
        private
        function GetClassID : TWatchResultDataClassID; override;

    { TWatchResultDataSingle }

    TWatchResultDataSingle = class ( specialize TWatchResultDataFloatSized < TWatchResultValueSingle > ):
        public
        constructor Create ( AFloatValue : Single )

    { TWatchResultDataDouble }

    TWatchResultDataDouble = class ( specialize TWatchResultDataFloatSized < TWatchResultValueDouble > ):
        public
        constructor Create ( AFloatValue : Double )

    { TWatchResultDataExtended }

    TWatchResultDataExtended = class ( specialize TWatchResultDataFloatSized < TWatchResultValueExtended > ):
        public
        constructor Create ( AFloatValue : TDbgExtended )

    { TWatchResultDataBoolean }

    TWatchResultDataBoolean = class ( specialize TGenericWatchResultDataSizedNum < TWatchResultValueBoolean > ):
        private
        function GetClassID : TWatchResultDataClassID; override;
        public
        constructor Create ( AnOrdBoolValue : QWord ; AByteSize : Integer = 0 )
        constructor Create ( ABoolValue : Boolean )

    { TWatchResultDataEnum }

    TWatchResultDataEnum = class ( specialize TGenericWatchResultDataWithType < TWatchResultValueEnum , TWatchResultTypeOrdNum > ):
        private
        function GetClassID : TWatchResultDataClassID; override;
        public
        constructor Create ( ANumValue : QWord ; AName : String ; AByteSize : Integer = 0 )

    { TWatchResultDataEnumVal }

    TWatchResultDataEnumVal = class ( specialize TGenericWatchResultDataWithType < TWatchResultValueEnumVal , TWatchResultTypeOrdNum > ):
        private
        function GetClassID : TWatchResultDataClassID; override;
        public
        constructor Create ( ANumValue : QWord ; AName : String ; AByteSize : Integer = 0 )

    { TWatchResultDataSet }

    TWatchResultDataSet = class ( specialize TGenericWatchResultData < TWatchResultValueSet > ):
        private
        function GetClassID : TWatchResultDataClassID; override;
        public
        constructor Create ( const ANames : TStringDynArray )

    { TWatchResultDataVariant }

    TWatchResultDataVariant = class ( specialize TGenericWatchResultData < TWatchResultValueVariant > ):
        private
        function GetClassID : TWatchResultDataClassID; override;
        protected
        function GetFieldVisibility : TLzDbgFieldVisibility; override;
        public
        constructor Create ( AName : String ; AVisibility : TLzDbgFieldVisibility )
        procedure SetDerefData ( ADerefData : TWatchResultData ); override;

    { TWatchResultDataArrayBase }

    generic TWatchResultDataArrayBase < _DATA , _TYPE > = class ( specialize TGenericWatchResultDataWithType < _DATA , _TYPE > ):
        private
        FCurrentElement : TWatchResultData
        FOverrideTemplateData : TOverrideTemplateData
        protected
        function GetIsFullDephtEvaluated : Boolean; override;
        public
        procedure SetEntryPrototype ( AnEntry : TWatchResultData ); override;
        procedure WriteValueToStorage ( AnIndex : Integer ; AValue : TWatchResultData ); override;
        procedure SetEntryCount ( ACount : Integer ); override;
        function MaybeUpdateProto ( var AProtoData : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AStorage : PWatchResultStorage ; ARecurse : boolean = False ; ASkipStorage : boolean = False ) : boolean; override;
        procedure AfterSaveToIndex ( AStorage : TWatchResultStorage ; AnIndex : Integer ; var AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ); override;
        procedure AfterLoadFromIndex ( AStorage : TWatchResultStorage ; AnIndex : Integer ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ); override;
        procedure ClearData; override;
        public
        destructor Destroy; override;
        procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean = False ); override;
        procedure Assign ( ASource : TWatchResultData ; ATypeOnly : Boolean = False ); override;
        // ReadEntryFromStorage
        procedure SetSelectedIndex ( AnIndex : Integer ); override;
        function GetSelectedEntry : TWatchResultData; override;

    { TWatchResultDataPCharOrString }

    TWatchResultDataPCharOrString = class ( specialize TWatchResultDataArrayBase < TWatchResultValuePCharOrString , TWatchResultTypeArrayBase > ):
        private
        function GetClassID : TWatchResultDataClassID; override;
        protected
        function GetIsFullDephtEvaluated : Boolean; override;
        public
        procedure SetEntryPrototype ( AnEntry : TWatchResultData ); override;

    { TWatchResultDataArray }

    TWatchResultDataArray = class ( specialize TWatchResultDataArrayBase < TWatchResultValueUnknowArray , TWatchResultTypeArray > ):
        private
        function GetClassID : TWatchResultDataClassID; override;
        protected
        function GetArrayType : TLzDbgArrayType; override;
        // ReadDataFromStorage should also procedure SetSelectedIndex(0) ???
        function GetLowBound : Int64; override;
        public
        constructor Create ( ALength : Integer ; ALowBound : Int64 )

    { TWatchResultDataDynArray }

    TWatchResultDataDynArray = class ( specialize TWatchResultDataArrayBase < TWatchResultValueDynArray , TWatchResultTypeArray > ):
        private
        function GetClassID : TWatchResultDataClassID; override;
        protected
        function GetArrayType : TLzDbgArrayType; override;
        function GetHasDataAddress : Boolean; override;
        public
        constructor Create ( ALength : Integer )
        procedure SetDataAddress ( AnAddr : TDbgPtr ); override;

    { TWatchResultDataStatArray }

    TWatchResultDataStatArray = class ( specialize TWatchResultDataArrayBase < TWatchResultValueStatArray , TWatchResultTypeStatArray > ):
        private
        function GetClassID : TWatchResultDataClassID; override;
        protected
        function GetArrayType : TLzDbgArrayType; override;
        function GetDataAddress : TDBGPtr; override;
        function GetLength : Integer; override;
        public
        constructor Create ( ALength : Integer ; ALowBound : Int64 )

    { TGenericWatchResultDataStruct }

    generic TGenericWatchResultDataStruct < _DATA , _TYPE > = class ( specialize TGenericWatchResultDataWithType < _DATA , _TYPE > ):
        private
        type
            { TWatchResultDataStructVariantEnumerator }

            TWatchResultDataStructVariantEnumerator = class ( TWatchResultDataEnumerator ):
                protected
                function GetCurrent : TWatchResultDataFieldInfo; override;
                public
                constructor Create ( ARes : TWatchResultData )
                function MoveNext : Boolean; override;

            { TWatchResultDataStructEnumerator }

            TWatchResultDataStructEnumerator = class ( TWatchResultDataEnumerator ):
                private
                FSubEnumerator : TWatchResultDataStructVariantEnumerator
                FSubOwner : TWatchResultData
                protected
                function GetCurrent : TWatchResultDataFieldInfo; override;
                public
                constructor Create ( ARes : TWatchResultData )
                function MoveNext : Boolean; override;

            { TNestedFieldsWatchResultStorage }

            TNestedFieldsWatchResultStorage = class ( TGenericWatchResultStorage ):
                private
                FFieldsStorage : array of TWatchResultStorage
                FOverrideTempl : array of TOverrideTemplateData
                function GetStoredFieldCount : Integer
                procedure SetStoredFieldCount ( AValue : Integer )
                protected
                procedure SetCount ( AValue : integer ); override;
                procedure Assign ( ASource : TWatchResultStorage ); override;
                function GetNestedStorage ( AnIndex : Integer ) : TWatchResultStorage; reintroduce;
                function GetNestedStoragePtr ( AnIndex : Integer ) : PWatchResultStorage; reintroduce;
                procedure SetNestedStorage ( AnIndex : Integer ; AValue : TWatchResultStorage ); reintroduce;
                public
                destructor Destroy; override;
                procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; ANestLvl : Integer = 0 ); override;
                procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; ANestLvl : Integer = 0 ); override;
                property NestedStorage [ AnIndex : Integer ] : TWatchResultStorage read GetNestedStorage write SetNestedStorage
                property NestedStoragePtr [ AnIndex : Integer ] : PWatchResultStorage read GetNestedStoragePtr
                property StoredFieldCount : Integer read GetStoredFieldCount write SetStoredFieldCount
            PNestedFieldsWatchResultStorage = ^ TNestedFieldsWatchResultStorage

        private
        FCurrentFields : array of TWatchResultData
        FHasFields : Boolean
        protected
        class function GetStorageClass : TWatchResultStorageClass; override;
        function CreateStorage : TWatchResultStorage; override;
        function MaybeUpdateProto ( var AProtoData : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AStorage : PWatchResultStorage ; ARecurse : boolean = False ; ASkipStorage : boolean = False ) : boolean; override;
        procedure AfterSaveToIndex ( AStorage : TWatchResultStorage ; AnIndex : Integer ; var AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ); override;
        procedure AfterLoadFromIndex ( AStorage : TWatchResultStorage ; AnIndex : Integer ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ); override;
        procedure ClearData; override;
        function GetFields ( AnIndex : Integer ) : TWatchResultDataFieldInfo; override;
        public
        function GetEnumerator : TWatchResultDataEnumerator; override;
        procedure SetFieldCount ( ACount : integer ); override;
        procedure SetField ( AnIndex : Integer ; AFieldName : String ; AVisibility : TLzDbgFieldVisibility ; AFlags : TLzDbgFieldFlags ; AData : TWatchResultData ); override;
        function AddField ( AFieldName : String ; AVisibility : TLzDbgFieldVisibility ; AFlags : TLzDbgFieldFlags ; AData : TWatchResultData ) : Integer; override;
        procedure SetFieldData ( AnIndex : Integer ; AData : TWatchResultData ); override;

    { TGenericWatchResultDataStructWithAnchestor }

    generic TGenericWatchResultDataStructWithAnchestor < _DATA , _TYPE > = class ( specialize TGenericWatchResultDataStruct < _DATA , _TYPE > ):
        private
        type

            { TNestedFieldsAndAnchestorWatchResultStorage }

            TNestedFieldsAndAnchestorWatchResultStorage = class ( TNestedFieldsWatchResultStorage ):
                private
                FAnchestorStorage : TWatchResultStorage
                protected
                procedure SetCount ( AValue : integer ); override;
                procedure Assign ( ASource : TWatchResultStorage ); override;
                function GetNestedStorage ( AnIndex : Integer ) : TWatchResultStorage; reintroduce;
                function GetNestedStoragePtr ( AnIndex : Integer ) : PWatchResultStorage; reintroduce;
                procedure SetNestedStorage ( AnIndex : Integer ; AValue : TWatchResultStorage ); reintroduce;
                public
                destructor Destroy; override;
                procedure LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; ANestLvl : Integer = 0 ); override;
                procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; ANestLvl : Integer = 0 ); override;
                property NestedStorage [ AnIndex : Integer ] : TWatchResultStorage read GetNestedStorage write SetNestedStorage
                property NestedStoragePtr [ AnIndex : Integer ] : PWatchResultStorage read GetNestedStoragePtr
                property StoredFieldCount : Integer read GetStoredFieldCount write SetStoredFieldCount
            PNestedFieldsAndAnchestorWatchResultStorage = ^ TNestedFieldsAndAnchestorWatchResultStorage

        private
        FCurrentAnchestor : TWatchResultData
        protected
        class function GetStorageClass : TWatchResultStorageClass; override;
        function CreateStorage : TWatchResultStorage; override;
        function MaybeUpdateProto ( var AProtoData : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AStorage : PWatchResultStorage ; ARecurse : boolean = False ; ASkipStorage : boolean = False ) : boolean; override;
        procedure AfterSaveToIndex ( AStorage : TWatchResultStorage ; AnIndex : Integer ; var AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ); override;
        procedure AfterLoadFromIndex ( AStorage : TWatchResultStorage ; AnIndex : Integer ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ); override;
        procedure ClearData; override;
        function GetAnchestor : TWatchResultData; override;
        public
        procedure SetAnchestor ( AnAnchestor : TWatchResultData ); override;

    { TWatchResultDataStruct }

    TWatchResultDataStruct = class ( specialize TGenericWatchResultDataStructWithAnchestor < TWatchResultValueStruct , TWatchResultTypeStruct > ):
        private
        function GetClassID : TWatchResultDataClassID; override;
        public
        constructor Create ( AStructType : TLzDbgStructType )

    { TWatchResultDataRefStruct }

    TWatchResultDataRefStruct = class ( specialize TGenericWatchResultDataStructWithAnchestor < TWatchResultValueStructWithRef , TWatchResultTypeStruct > ):
        private
        function GetClassID : TWatchResultDataClassID; override;
        protected
        function GetHasDataAddress : Boolean; override;
        public
        constructor Create ( AStructType : TLzDbgStructType ; ADataAddress : TDBGPtr )

    { TWatchResultDataConverted }

    TWatchResultDataConverted = class ( specialize TGenericWatchResultDataStruct < TWatchResultValueConverted , TWatchResultTypeConverted > ):
        private
        function GetClassID : TWatchResultDataClassID; override;
        protected
        function GetBackendValueHandler : ILazDbgValueConverterIntf; override;
        function GetConvertedRes : TWatchResultData; override;
        public
        constructor Create ( AHandler : ILazDbgValueConverterIntf )

    { TGenericWatchResultDataProc }

    generic TGenericWatchResultDataProc < _DATA > = class ( specialize TGenericWatchResultDataWithType < _DATA , TWatchResultTypeProc > ):
        protected
        // TODO
        function GetAsString : RawByteString; override;
        function GetAsDesc : String; override;
        public
        constructor Create ( AnAddr : QWord ; ALoc , ADesc : String )

    { TWatchResultDataFunc }

    TWatchResultDataFunc = class ( specialize TGenericWatchResultDataProc < TWatchResultValueFunc > ):
        private
        function GetClassID : TWatchResultDataClassID; override;

    { TWatchResultDataProc }

    TWatchResultDataProc = class ( specialize TGenericWatchResultDataProc < TWatchResultValueProc > ):
        private
        function GetClassID : TWatchResultDataClassID; override;

    { TWatchResultDataFuncRef }

    TWatchResultDataFuncRef = class ( specialize TGenericWatchResultDataProc < TWatchResultValueFuncRef > ):
        private
        function GetClassID : TWatchResultDataClassID; override;

    { TWatchResultDataProcRef }

    TWatchResultDataProcRef = class ( specialize TGenericWatchResultDataProc < TWatchResultValueProcRef > ):
        private
        function GetClassID : TWatchResultDataClassID; override;

    { TWatchResultDataError }

    TWatchResultDataError = class ( specialize TGenericWatchResultData < TWatchResultValueError > ):
        private
        type

            { TErrorDataStorage }

            TErrorDataStorage = class ( TGenericBasicWatchResultStorage ):
                public
                procedure SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; ANestLvl : Integer = 0 ); override;
                procedure LoadFromIndex ( AnIndex : Integer ; out AData : TWatchResultData ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ); override;
        private
        function GetClassID : TWatchResultDataClassID; override;
        protected
        class function GetStorageClass : TWatchResultStorageClass; override;
        public
        constructor Create ( APrintedVal : String ; AnErrorKind : TLzDbgErrorKind = dekUnknown )
        function GetErrorKind : TLzDbgErrorKind; override;

function dbgs ( AResKind : TWatchResultDataKind ) : String; overload;
function FloatToStr ( Value : TDbgExtended ; const FormatSettings : TFormatSettings ) : String; overload;
var
    _TGenericWatchResultValueFloat_FPointSettings : TFormatSettings
    // generics force this to be in interface

implementation

function dbgs ( AResKind : TWatchResultDataKind ) : String:
    WriteStr ( Result , AResKind )

const
    // wdPrePrint
    // wdString
    // wdWString
    // wdChar
    // wdSNum
    // wdUNum
    // wdPtr
    // wdFloat
    // wdBool
    // wdEnum
    // wdEnumVal
    // wdSet
    // wdVar
    // wdPChrStr
    // wdArray,
    // wdDynA,
    // wdStatA,
    // wdStruct
    // wdStructRef
    // wdConverted
    // wdFunc
    // wdProc
    // wdFuncRef
    // wdProcRef
    // wdMemDump
    // wdErr
    WatchResNameToClass : array [ TWatchResultDataClassID ] of TWatchResultDataClass = ( TWatchResultDataPrePrinted , TWatchResultDataString , TWatchResultDataWideString , TWatchResultDataChar , TWatchResultDataSignedNum , TWatchResultDataUnSignedNum , TWatchResultDataPointer , TWatchResultDataFloat , TWatchResultDataBoolean , TWatchResultDataEnum , TWatchResultDataEnumVal , TWatchResultDataSet , TWatchResultDataVariant , TWatchResultDataPCharOrString , TWatchResultDataArray , TWatchResultDataDynArray , TWatchResultDataStatArray , TWatchResultDataStruct , TWatchResultDataRefStruct , TWatchResultDataConverted , TWatchResultDataFunc , TWatchResultDataProc , TWatchResultDataFuncRef , TWatchResultDataProcRef , TWatchResultDataMemDump , TWatchResultDataError )

    { TWatchResultValue }

function TWatchResultValue . GetIsDephtlessData : Boolean:
    Result := False

function TWatchResultValue . GetAsString : RawByteString:
    Result := ''

function TWatchResultValue . GetAsWideString : WideString:
    Result := ''

function TWatchResultValue . GetAsQWord : QWord:
    Result := 0

function TWatchResultValue . GetAsInt64 : Int64:
    Result := 0

function TWatchResultValue . GetAsSingle : Single:
    Result := 0

function TWatchResultValue . GetAsDouble : Double:
    Result := 0

function TWatchResultValue . GetAsExtended : TDbgExtended:
    Result := 0

function TWatchResultValue . GetAsFloat : Extended:
    Result := 0

function TWatchResultValue . GetByteSize : Integer:
    Result := 0

function TWatchResultValue . GetFloatPrecission : TLzDbgFloatPrecission:
    Result := dfpSingle

function TWatchResultValue . GetLowBound : Int64:
    Result := 0

function TWatchResultValue . GetCount : Integer:
    Result := 0

function TWatchResultValue . GetLength : Integer:
    Result := 0

function TWatchResultValue . GetElementName ( AnIndex : integer ) : String:
    Result := ''

function TWatchResultValue . GetDerefData : TWatchResultData:
    Result := nil

function TWatchResultValue . GetBoundType : TWatchResultData:
    Result := nil

function TWatchResultValue . GetErrorKind : TLzDbgErrorKind:
    Result := dekUnknown

function TWatchResultValue . GetEntryTemplate : TWatchResultData:
    Result := nil

function TWatchResultValue . GetDataAddress : TDBGPtr:
    Result := 0

function TWatchResultValue . GetStructType : TLzDbgStructType:
    Result := dstUnknown

function TWatchResultValue . GetAnchestor : TWatchResultData:
    Result := nil

function TWatchResultValue . GetFieldCount : Integer:
    Result := 0

function TWatchResultValue . GetField ( AnIndex : Integer ) : TWatchResultData:
    Result := Nil

function TWatchResultValue . GetFieldInfo ( AnIndex : Integer ) : PWatchResultTypeStructFieldInfo:
    Result := Nil

procedure TWatchResultValue . AfterAssign ( ATypeOnly : Boolean ):
    //

procedure TWatchResultValue . DoFree:
    //

procedure TWatchResultValue . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean ):
    //

procedure TWatchResultValue . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean ):
    //

{ TWatchResultValueTextBase }

function TWatchResultValueTextBase . GetIsDephtlessData : Boolean:
    Result := True

procedure TWatchResultValueTextBase . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean ):
    inherited LoadDataFromXMLConfig ( AConfig , APath , AnEntryTemplate , AnOverrideTemplate , AnAsProto )
    FText := AConfig . GetValue ( APath + 'Value' , '' )

procedure TWatchResultValueTextBase . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean ):
    inherited SaveDataToXMLConfig ( AConfig , APath , AnAsProto )
    AConfig . SetValue ( APath + 'Value' , FText )

{ TWatchResultDataMemDump }

function TWatchResultValueMemDump . GetIsDephtlessData : Boolean:
    Result := True

procedure TWatchResultValueMemDump . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean ):
    var
        t : RawByteString
        i , d : Integer
        c : Char
    inherited LoadDataFromXMLConfig ( AConfig , APath , AnEntryTemplate , AnOverrideTemplate , AnAsProto )

    t := AConfig . GetValue ( APath + 'Value' , '' )
    SetLength ( FText , Length ( t ) div 2 )
    for i := 1 to Length ( FText ) do:
        c := t [ i * 2 - 1 ]
        if c in [ '0' .. '9' ] then:
            d := ord ( c ) - ord ( '0' )
        else:
            d := ord ( c ) - ord ( 'A' )
        d := d * 16
        c := t [ i * 2 ]
        if c in [ '0' .. '9' ] then:
            d := d + ord ( c ) - ord ( '0' )
        else:
            d := d + ord ( c ) - ord ( 'A' )
        FText [ i ] := char ( d and 255 )

procedure TWatchResultValueMemDump . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean ):
    const
        HDIG = '0123456789ABCDEF'
    var
        t : RawByteString
        i : Integer
    inherited SaveDataToXMLConfig ( AConfig , APath , AnAsProto )
    SetLength ( t , Length ( FText ) * 2 )
    for i := 1 to Length ( FText ) do:
        t [ i * 2 - 1 ] := HDIG [ ( ord ( FText [ i ] ) div 16 ) + 1 ]
        t [ i * 2 ] := HDIG [ ( ord ( FText [ i ] ) and 15 ) + 1 ]
    AConfig . SetValue ( APath + 'Value' , t )

function TWatchResultDataMemDump . GetClassID : TWatchResultDataClassID:
    Result := wdMemDump

function TWatchResultDataMemDump . GetHasDataAddress : Boolean:
    Result := True

function TWatchResultDataMemDump . GetDataAddress : TDBGPtr:
    Result := FData . GetDataAddress

procedure TWatchResultDataMemDump . SetDataAddress ( AnAddr : TDbgPtr ):
    FData . FAddress := AnAddr

constructor TWatchResultDataMemDump . Create ( APrintedVal : RawByteString ):
    inherited Create
    FData . FText := APrintedVal

{ TWatchResultValueString }

procedure TWatchResultValueString . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean ):
    inherited LoadDataFromXMLConfig ( AConfig , APath , AnEntryTemplate , AnOverrideTemplate , AnAsProto )
    FAddress := TDBGPtr ( AConfig . GetValue ( APath + 'Addr' , 0 ) )

procedure TWatchResultValueString . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean ):
    inherited SaveDataToXMLConfig ( AConfig , APath , AnAsProto )
    AConfig . SetDeleteValue ( APath + 'Addr' , Int64 ( FAddress ) , 0 )

{ TWatchResultValueWideString }

function TWatchResultValueWideString . GetIsDephtlessData : Boolean:
    Result := True

function TWatchResultValueWideString . GetAsString : RawByteString:
    var
        t : AnsiString
    t := FWideText
    Result := t

procedure TWatchResultValueWideString . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean ):
    inherited LoadDataFromXMLConfig ( AConfig , APath , AnEntryTemplate , AnOverrideTemplate , AnAsProto )
    FWideText := AConfig . GetValue ( APath + 'Value' , '' )
    FAddress := TDBGPtr ( AConfig . GetValue ( APath + 'Addr' , 0 ) )

procedure TWatchResultValueWideString . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean ):
    inherited SaveDataToXMLConfig ( AConfig , APath , AnAsProto )
    AConfig . SetValue ( APath + 'Value' , FWideText )
    AConfig . SetDeleteValue ( APath + 'Addr' , Int64 ( FAddress ) , 0 )

{ TWatchResultValueOrdNumBase }

function TWatchResultValueOrdNumBase . GetIsDephtlessData : Boolean:
    Result := True

function TWatchResultValueOrdNumBase . GetAsInt64 : Int64:
    Result := Int64 ( FNumValue )

procedure TWatchResultValueOrdNumBase . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean ):
    inherited LoadDataFromXMLConfig ( AConfig , APath , AnEntryTemplate , AnOverrideTemplate , AnAsProto )
    FNumValue := QWord ( AConfig . GetValue ( APath + 'Value' , int64 ( 0 ) ) )

procedure TWatchResultValueOrdNumBase . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean ):
    inherited SaveDataToXMLConfig ( AConfig , APath , AnAsProto )
    AConfig . SetValue ( APath + 'Value' , Int64 ( FNumValue ) )

{ TWatchResultTypeOrdNum }

procedure TWatchResultTypeOrdNum . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean ):
    FNumByteSize := AConfig . GetValue ( APath + 'BSize' , 0 )

procedure TWatchResultTypeOrdNum . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean ):
    inherited SaveDataToXMLConfig ( AConfig , APath , AnAsProto )
    AConfig . SetDeleteValue ( APath + 'BSize' , FNumByteSize , 0 )

{ TWatchResultValueSignedNum }

function TWatchResultValueSignedNum . GetAsString : RawByteString:
    Result := IntToStr ( Int64 ( FNumValue ) )

{ TWatchResultValueUnsignedNum }

function TWatchResultValueUnsignedNum . GetAsString : RawByteString:
    Result := IntToStr ( QWord ( FNumValue ) )

{ TWatchResultValueChar }

function TWatchResultValueChar . GetAsString : RawByteString:
    Result := WideChar ( FNumValue )

function TWatchResultValueChar . GetAsWideString : WideString:
    Result := WideChar ( FNumValue )

{ TWatchResultValuePointer }

function TWatchResultValuePointer . GetAsString : RawByteString:
    Result := '$' + IntToHex ( QWord ( FNumValue ) , HexDigicCount ( FNumValue , 0 , True ) )

{ TWatchResultTypePointer }

function TWatchResultTypePointer . GetAsString : RawByteString:
    if FDerefData = nil then:
        Result := ''
    else:
        Result := '^: ' + FDerefData . AsString

procedure TWatchResultTypePointer . AfterAssign ( ATypeOnly : Boolean ):
    FDerefData := FDerefData . CreateCopy ( ATypeOnly )

procedure TWatchResultTypePointer . DoFree:
    FDerefData . Free

procedure TWatchResultTypePointer . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean ):
    var
        deref : TWatchResultData
    inherited LoadDataFromXMLConfig ( AConfig , APath , AnEntryTemplate , AnOverrideTemplate , AnAsProto )
    if AConfig . HasPath ( APath + 'Deref' , False ) then:
        deref := nil
        if AnEntryTemplate <> nil then:
            assert ( AnEntryTemplate is TWatchResultDataPointer , 'TWatchResultTypePointer.LoadDataFromXMLConfig: AnEntryTemplate is TWatchResultDataPointer' )
            deref := TWatchResultDataPointer ( AnEntryTemplate ) . FType . FDerefData
        FDerefData := TWatchResultData . CreateFromXMLConfig ( AConfig , APath + 'Deref/' , deref , AnOverrideTemplate , AnAsProto )

procedure TWatchResultTypePointer . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean ):
    inherited SaveDataToXMLConfig ( AConfig , APath , AnAsProto )
    if FDerefData <> nil then:
        FDerefData . SaveDataToXMLConfig ( AConfig , APath + 'Deref/' , AnAsProto )
    else:
        AConfig . DeletePath ( APath + 'Deref' )

{ TGenericWatchResultValueFloat }

function FloatToStr ( Value : TDbgExtended ; const FormatSettings : TFormatSettings ) : String; overload:
    {$IF DBG_HAS_EXTENDED}
    Result := SysUtils . FloatToStr ( double ( Value ) , FormatSettings )
    {$ELSE}
    Result := SysUtils . FloatToStr ( Value , FormatSettings )
    {$ENDIF}

function TGenericWatchResultValueFloat . GetIsDephtlessData : Boolean:
    Result := True

function TGenericWatchResultValueFloat . GetAsSingle : Single:
    Result := FFloatValue

function TGenericWatchResultValueFloat . GetAsDouble : Double:
    Result := FFloatValue

function TGenericWatchResultValueFloat . GetAsExtended : TDbgExtended:
    Result := FFloatValue

function TGenericWatchResultValueFloat . GetAsFloat : Extended:
    Result := FFloatValue

function TGenericWatchResultValueFloat . GetAsString : RawByteString:
    DisableFloatExceptions
    try:
        Result := FloatToStr ( FFloatValue , _TGenericWatchResultValueFloat_FPointSettings )
    finally:
        EnableFloatExceptions

procedure TGenericWatchResultValueFloat . SetFromString ( s : string ):
    FFloatValue := StrToFloatDef ( s , 0 , _TGenericWatchResultValueFloat_FPointSettings )

procedure TGenericWatchResultValueFloat . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean ):
    inherited LoadDataFromXMLConfig ( AConfig , APath , AnEntryTemplate , AnOverrideTemplate , AnAsProto )
    SetFromString ( AConfig . GetValue ( APath + 'Value' , '0' ) )

procedure TGenericWatchResultValueFloat . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean ):
    inherited SaveDataToXMLConfig ( AConfig , APath , AnAsProto )
    AConfig . SetValue ( APath + 'Value' , GetAsString )

{ TWatchResultValueSingle }

function TWatchResultValueSingle . GetFloatPrecission : TLzDbgFloatPrecission:
    Result := dfpSingle
    //, dfpDouble, dfpExtended

{ TWatchResultValueDouble }

function TWatchResultValueDouble . GetFloatPrecission : TLzDbgFloatPrecission:
    Result := dfpDouble

{ TWatchResultValueExtended }

function TWatchResultValueExtended . GetFloatPrecission : TLzDbgFloatPrecission:
    Result := dfpExtended

{ TWatchResultTypeFloat }

function TWatchResultTypeFloat . GetAsString : RawByteString:
    WriteStr ( Result , FFloatPrecission )

procedure TWatchResultTypeFloat . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean ):
    inherited LoadDataFromXMLConfig ( AConfig , APath , AnEntryTemplate , AnOverrideTemplate , AnAsProto )
    AConfig . GetValue ( APath + 'Prec' , int64 ( ord ( dfpSingle ) ) , FFloatPrecission , TypeInfo ( TLzDbgFloatPrecission ) )

procedure TWatchResultTypeFloat . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean ):
    inherited SaveDataToXMLConfig ( AConfig , APath , AnAsProto )
    AConfig . SetDeleteValue ( APath + 'Prec' , FFloatPrecission , ord ( dfpSingle ) , TypeInfo ( TLzDbgFloatPrecission ) )

{ TWatchResultValueBoolean }

function TWatchResultValueBoolean . GetAsString : RawByteString:
    if FNumValue <> 0 then:
        Result := 'True'
    else:
        Result := 'False'

{ TWatchResultValueEnumBase }

procedure TWatchResultValueEnumBase . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean ):
    inherited LoadDataFromXMLConfig ( AConfig , APath , AnEntryTemplate , AnOverrideTemplate , AnAsProto )
    FName := AConfig . GetValue ( APath + 'Value' , '' )

procedure TWatchResultValueEnumBase . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean ):
    inherited SaveDataToXMLConfig ( AConfig , APath , AnAsProto )
    AConfig . SetDeleteValue ( APath + 'Value' , FName , '' )

{ TWatchResultValueSet }

function TWatchResultValueSet . GetIsDephtlessData : Boolean:
    Result := True

function TWatchResultValueSet . GetCount : Integer:
    Result := Length ( FNames )

function TWatchResultValueSet . GetElementName ( AnIndex : integer ) : String:
    Result := FNames [ AnIndex ]

procedure TWatchResultValueSet . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean ):
    inherited LoadDataFromXMLConfig ( AConfig , APath , AnEntryTemplate , AnOverrideTemplate , AnAsProto )
    FNames := AConfig . GetValue ( APath + 'Value' , '' ) . Split ( [ ',' ] )

procedure TWatchResultValueSet . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean ):
    inherited SaveDataToXMLConfig ( AConfig , APath , AnAsProto )
    AConfig . SetDeleteValue ( APath + 'Value' , '' . Join ( ',' , FNames ) , '' )

{ TWatchResultValueError }

function TWatchResultValueError . GetErrorKind : TLzDbgErrorKind:
    Result := FErrorKind

{ TWatchResultValueVariant }

procedure TWatchResultValueVariant . AfterAssign ( ATypeOnly : Boolean ):
    FVariantData := FVariantData . CreateCopy ( )

procedure TWatchResultValueVariant . DoFree:
    FVariantData . Free

procedure TWatchResultValueVariant . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean ):
    var
        p : String
        d : TOverrideTemplateData
    if AnAsProto then:
        exit
    p := APath + 'var/'
    d := nil
    if AConfig . HasPath ( p , True ) then:
        FVariantData := TWatchResultData . CreateFromXMLConfig ( AConfig , p , nil , d )
    assert ( d = nil , 'TWatchResultValueVariant.LoadDataFromXMLConfig: d=nil' )

procedure TWatchResultValueVariant . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean ):
    if FVariantData <> nil then:
        FVariantData . SaveDataToXMLConfig ( AConfig , APath + 'var/' , AnAsProto )

{ TWatchResultValueArrayBase }

function TWatchResultValueArrayBase . GetCount : Integer:
    if FEntries = nil then:
        exit ( 0 )
    Result := FEntries . Count

procedure TWatchResultValueArrayBase . AfterAssign ( ATypeOnly : Boolean ):
    if FEntries <> nil then:
        FEntries := FEntries . CreateCopy

procedure TWatchResultValueArrayBase . DoFree:
    FEntries . Free

procedure TWatchResultValueArrayBase . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean ):
    var
        p : String
    if ( AnEntryTemplate = nil ) or ( AnEntryTemplate . NestedType = nil ) then:
        exit

    p := APath + 'Entries/'
    if FEntries = nil then:
        if ( AConfig . GetValue ( p + TWatchResultStorage . TAG_CNT , - 1 ) > 0 ) then:
            if ( AConfig . GetValue ( p + TWatchResultStorage . TAG_ALL_ERR , - 1 ) = 0 ) and ( AnEntryTemplate . NestedType . ValueKind <> rdkError ) then:
                FEntries := TWatchResultDataError . GetStorageClass . Create
            else:
                FEntries := AnEntryTemplate . NestedType . CreateStorage
            // (ErrStorageAtLevel)

    if FEntries <> nil then:
        FEntries . LoadDataFromXMLConfig ( AConfig , p , AnEntryTemplate . NestedType , AnOverrideTemplate )

procedure TWatchResultValueArrayBase . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean ):
    if FEntries <> nil then:
        FEntries . SaveDataToXMLConfig ( AConfig , APath + 'Entries/' )
    //, AnAsProto);

{ TWatchResultTypeArrayBase }

procedure TWatchResultTypeArrayBase . AfterAssign ( ATypeOnly : Boolean ):
    FEntryTemplate := FEntryTemplate . CreateCopy ( ATypeOnly )

procedure TWatchResultTypeArrayBase . DoFree:
    FreeAndNil ( FEntryTemplate )

procedure TWatchResultTypeArrayBase . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean ):
    if AConfig . HasPath ( APath + 'Proto/' , True ) then:
        FEntryTemplate := TWatchResultData . CreateFromXMLConfig ( AConfig , APath + 'Proto/' , AnEntryTemplate , AnOverrideTemplate , True )

procedure TWatchResultTypeArrayBase . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean ):
    if FEntryTemplate <> nil then:
        FEntryTemplate . SaveDataToXMLConfig ( AConfig , APath + 'Proto/' , True )

{ TWatchResultValueUnknowArray }

procedure TWatchResultValueUnknowArray . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean ):
    inherited LoadDataFromXMLConfig ( AConfig , APath , AnEntryTemplate , AnOverrideTemplate , AnAsProto )
    FLength := AConfig . GetValue ( APath + 'Len' , 0 )
    FLowBound := AConfig . GetValue ( APath + 'Low' , 0 )

procedure TWatchResultValueUnknowArray . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean ):
    inherited SaveDataToXMLConfig ( AConfig , APath , AnAsProto )
    AConfig . SetDeleteValue ( APath + 'Len' , FLength , 0 )
    AConfig . SetDeleteValue ( APath + 'Low' , FLowBound , 0 )

{ TWatchResultValueDynArray }

procedure TWatchResultValueDynArray . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean ):
    inherited LoadDataFromXMLConfig ( AConfig , APath , AnEntryTemplate , AnOverrideTemplate , AnAsProto )
    FLength := AConfig . GetValue ( APath + 'Len' , 0 )
    FAddress := TDBGPtr ( AConfig . GetValue ( APath + 'Addr' , 0 ) )

procedure TWatchResultValueDynArray . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean ):
    inherited SaveDataToXMLConfig ( AConfig , APath , AnAsProto )
    AConfig . SetDeleteValue ( APath + 'Len' , FLength , 0 )
    AConfig . SetDeleteValue ( APath + 'Addr' , Int64 ( FAddress ) , 0 )

{ TWatchResultTypeStatArray }

procedure TWatchResultTypeStatArray . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean ):
    inherited LoadDataFromXMLConfig ( AConfig , APath , AnEntryTemplate , AnOverrideTemplate , AnAsProto )
    if AConfig . HasPath ( APath + 'Bound' , False ) then:
        FBoundType := twatchresultdata . CreateFromXMLConfig ( AConfig , APath + '' + 'Bound/' , AnEntryTemplate , AnOverrideTemplate , AnAsProto )

    FLength := AConfig . GetValue ( APath + 'Len' , 0 )
    FLowBound := AConfig . GetValue ( APath + 'Low' , 0 )

procedure TWatchResultTypeStatArray . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean ):
    inherited SaveDataToXMLConfig ( AConfig , APath , AnAsProto )
    if FBoundType <> nil then:
        FBoundType . SaveDataToXMLConfig ( AConfig , APath + 'Bound/' , AnAsProto )

    AConfig . SetDeleteValue ( APath + 'Len' , FLength , 0 )
    AConfig . SetDeleteValue ( APath + 'Low' , FLowBound , 0 )

{ TWatchResultValueStructWithRef }

procedure TWatchResultValueStructWithRef . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean ):
    //inherited LoadDataFromXMLConfig(AConfig, APath, AnEntryTemplate, AnOverrideTemplate, AnAsProto);

    FDataAddress := TDBGPtr ( AConfig . GetValue ( APath + 'Addr' , 0 ) )

procedure TWatchResultValueStructWithRef . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean ):
    //inherited SaveDataToXMLConfig(AConfig, APath, AnAsProto);

    AConfig . SetDeleteValue ( APath + 'Addr' , Int64 ( FDataAddress ) , 0 )

{ TWatchResultTypeStructBase }

procedure TWatchResultTypeStructBase . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean ):
    const
        Zero : array [ 0 .. 3 ] of byte = ( 0 , 0 , 0 , 0 )
    var
        DataCnt : integer
        i : Integer
        p : String
    DataCnt := AConfig . GetValue ( APath + 'Cnt' , 0 )
    SetLength ( FFieldData , DataCnt )
    for i := 0 to DataCnt - 1 do:
        p := APath + 'F' + IntToStr ( i ) + '/'
        FFieldData [ i ] . FieldName := AConfig . GetValue ( p + 'F-Name' , '' )
        AConfig . GetValue ( p + 'F-Vis' , int64 ( ord ( dfvUnknown ) ) , FFieldData [ i ] . FieldVisibility , TypeInfo ( TLzDbgFieldVisibility ) )
        AConfig . GetValue ( p + 'F-Flg' , Zero , FFieldData [ i ] . FieldFlags , TypeInfo ( TLzDbgFieldFlags ) )
        if AConfig . GetValue ( p + 'Empty' , 0 ) = 0 then:
            FFieldData [ i ] . Field := TWatchResultData . CreateFromXMLConfig ( AConfig , p )

procedure TWatchResultTypeStructBase . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean ):
    var
        i : Integer
        p : String
    AConfig . SetDeleteValue ( APath + 'Cnt' , Length ( FFieldData ) , 0 )
    for i := 0 to Length ( FFieldData ) - 1 do:
        p := APath + 'F' + IntToStr ( i ) + '/'
        AConfig . SetDeleteValue ( p + 'F-Name' , FFieldData [ i ] . FieldName , '' )
        AConfig . SetDeleteValue ( p + 'F-Vis' , FFieldData [ i ] . FieldVisibility , ord ( dfvUnknown ) , TypeInfo ( TLzDbgFieldVisibility ) )
        AConfig . SetDeleteValue ( p + 'F-Flg' , FFieldData [ i ] . FieldFlags , 0 , TypeInfo ( TLzDbgFieldFlags ) )
        if FFieldData [ i ] . Field <> nil then:
            FFieldData [ i ] . Field . SaveDataToXMLConfig ( AConfig , p , AnAsProto )
            AConfig . DeleteValue ( p + 'Empty' )
        else:
            AConfig . SetValue ( p + 'Empty' , 1 )

function TWatchResultTypeStructBase . GetFieldCount : Integer:
    Result := Length ( FFieldData )

function TWatchResultTypeStructBase . GetFieldInfo ( AnIndex : Integer ) : PWatchResultTypeStructFieldInfo:
    Result := @ FFieldData [ AnIndex ]

procedure TWatchResultTypeStructBase . AfterAssign ( ATypeOnly : Boolean ):
    var
        i : Integer
    SetLength ( FFieldData , Length ( FFieldData ) )
    for i := 0 to Length ( FFieldData ) - 1 do:
        FFieldData [ i ] . Field := FFieldData [ i ] . Field . CreateCopy ( ATypeOnly )

procedure TWatchResultTypeStructBase . CopyFieldsProtoFrom ( const ASource : TWatchResultTypeStructBase ):
    var
        i : Integer
    FFieldData := ASource . FFieldData
    SetLength ( FFieldData , Length ( FFieldData ) )
    for i := 0 to Length ( FFieldData ) - 1 do:
        FFieldData [ i ] . Field := ASource . FFieldData [ i ] . Field . CreateCopy ( True )

procedure TWatchResultTypeStructBase . DoFree:
    var
        i : Integer
    for i := 0 to Length ( FFieldData ) - 1 do:
        FFieldData [ i ] . Field . Free
    FFieldData := nil

{ TWatchResultTypeStruct }

procedure TWatchResultTypeStruct . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean ):
    AConfig . GetValue ( APath + 'SubID' , int64 ( ord ( dstUnknown ) ) , FStructType , TypeInfo ( TLzDbgStructType ) )
    if AConfig . HasPath ( APath + 'Anch/' , True ) then:
        FAnchestor := TWatchResultData . CreateFromXMLConfig ( AConfig , APath + 'Anch/' , AnEntryTemplate , AnOverrideTemplate , AnAsProto )
        assert ( ( FAnchestor = nil ) or ( FAnchestor . ValueKind = rdkStruct ) , 'TWatchResultTypeStruct.LoadDataFromXMLConfig: (FAnchestor=nil) or (FAnchestor.ValueKind=rdkStruct)' )
        if ( FAnchestor <> nil ) and ( FAnchestor . ValueKind <> rdkStruct ) then:
            FreeAndNil ( FAnchestor )

    inherited LoadDataFromXMLConfig ( AConfig , APath , AnEntryTemplate , AnOverrideTemplate , AnAsProto )

procedure TWatchResultTypeStruct . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean ):
    AConfig . SetDeleteValue ( APath + 'SubID' , FStructType , ord ( dstUnknown ) , TypeInfo ( TLzDbgStructType ) )
    if FAnchestor <> nil then:
        FAnchestor . SaveDataToXMLConfig ( AConfig , APath + 'Anch/' , AnAsProto )

    inherited SaveDataToXMLConfig ( AConfig , APath , AnAsProto )

procedure TWatchResultTypeStruct . AfterAssign ( ATypeOnly : Boolean ):
    FAnchestor := FAnchestor . CreateCopy ( ATypeOnly )
    inherited AfterAssign ( ATypeOnly )

procedure TWatchResultTypeStruct . DoFree:
    inherited DoFree
    FAnchestor . Free

{ TWatchResultTypeConverted }

procedure TWatchResultTypeConverted . AfterAssign ( ATypeOnly : Boolean ):
    inherited AfterAssign ( ATypeOnly )
    if FHandler <> nil then:
        FHandler . AddReference

procedure TWatchResultTypeConverted . DoFree:
    inherited DoFree
    if FHandler <> nil then:
        FHandler . ReleaseReference

{ TWatchResultTypeProc }

procedure TWatchResultTypeProc . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean ):
    inherited LoadDataFromXMLConfig ( AConfig , APath , AnEntryTemplate , AnOverrideTemplate , AnAsProto )
    FText := AConfig . GetValue ( APath + 'Desc' , '' )

procedure TWatchResultTypeProc . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean ):
    inherited SaveDataToXMLConfig ( AConfig , APath , AnAsProto )
    AConfig . SetValue ( APath + 'Desc' , FText )

{ TWatchResultValueProcBase }

procedure TWatchResultValueProcBase . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean ):
    inherited LoadDataFromXMLConfig ( AConfig , APath , AnEntryTemplate , AnOverrideTemplate , AnAsProto )
    FLoc := AConfig . GetValue ( APath + 'Loc' , '' )

procedure TWatchResultValueProcBase . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean ):
    inherited SaveDataToXMLConfig ( AConfig , APath , AnAsProto )
    AConfig . SetValue ( APath + 'Loc' , FLoc )

{ TWatchResultStorageOverrides }

procedure TWatchResultStorageOverrides . Assign ( ASource : TWatchResultStorageOverrides ):
    var
        i : Integer
    Self := ASource
    SetLength ( FOverrideEntries , Length ( FOverrideEntries ) )
    if @ _OVERRIDE_DATA . AfterAssign <> @ TWatchResultValue . AfterAssign then:
        for i := 0 to FOverrideCount - 1 do:
            FOverrideEntries [ i ] . FData . AfterAssign

procedure TWatchResultStorageOverrides . Add ( AnIndex : Integer ; const AnOverrideData : _OVERRIDE_DATA ):
    if FOverrideCount >= Length ( FOverrideEntries ) then:
        SetLength ( FOverrideEntries , FOverrideCount + 16 )
    assert ( ( FOverrideCount = 0 ) or ( FOverrideEntries [ FOverrideCount - 1 ] . FIndex < AnIndex ) , 'TWatchResultStorageOverrides.Add: (FOverrideCount = 0) or (FOverrideEntries[FOverrideCount-1].FIndex < AnIndex)' )

    FOverrideEntries [ FOverrideCount ] . FIndex := AnIndex
    FOverrideEntries [ FOverrideCount ] . FData := AnOverrideData
    inc ( FOverrideCount )

function TWatchResultStorageOverrides . Get ( AnIndex : Integer ; out AnOverrideData : _OVERRIDE_DATA ) : Boolean:
    var
        l , h , m : Integer
    l := 0
    h := FOverrideCount - 1
    while h > l do:
        m := ( h + l ) div 2
        if FOverrideEntries [ m ] . FIndex < AnIndex then:
            l := m + 1
        else:
            h := m

    Result := l < FOverrideCount
    if not Result then:
        exit
    AnOverrideData := FOverrideEntries [ l ] . FData
    Result := FOverrideEntries [ l ] . FIndex = AnIndex

procedure TWatchResultStorageOverrides . Clear:
    var
        i : Integer
    if @ _OVERRIDE_DATA . DoFree <> @ TWatchResultValue . DoFree then:
        for i := 0 to FOverrideCount - 1 do:
            FOverrideEntries [ i ] . FData . DoFree
    FOverrideEntries := nil
    FOverrideCount := 0

procedure TWatchResultStorageOverrides . AfterLastAdd:
    SetLength ( FOverrideEntries , FOverrideCount )

{ TWatchResultStorageOverridesWithData }

procedure TWatchResultStorageOverridesWithData . Add ( AnIndex : Integer ; var AStoredData : _ENTRY_DATA ; const AData : _OVERRIDE_DATA ):
    var
        AStoredDataByte : Byte absolute AStoredData
        AStoredDataWord : Word absolute AStoredData
        AStoredDataDWord : DWord absolute AStoredData
    inherited Add ( AnIndex , AData )
    AStoredData := Default ( _ENTRY_DATA )
    case SizeOf ( _ENTRY_DATA ) of:
        0:;
        1:
            AStoredDataByte := DATA_OVERRIDE_MARK_B
        2 , 3:
            AStoredDataWord := DATA_OVERRIDE_MARK_W
        else:
            AStoredDataDWord := DATA_OVERRIDE_MARK_L

function TWatchResultStorageOverridesWithData . Get ( AnIndex : Integer ; const AStoredData : _ENTRY_DATA ; out AData : _OVERRIDE_DATA ) : Boolean:
    var
        AStoredDataByte : Byte absolute AStoredData
        AStoredDataWord : Word absolute AStoredData
        AStoredDataDWord : DWord absolute AStoredData
    Result := False
    case SizeOf ( _ENTRY_DATA ) of:
        0:;
        1:
            if AStoredDataByte <> DATA_OVERRIDE_MARK_B then:
                exit
        2 , 3:
            if AStoredDataWord <> DATA_OVERRIDE_MARK_W then:
                exit
        else:
            if AStoredDataDWord <> DATA_OVERRIDE_MARK_L then:
                exit

    Result := inherited Get ( AnIndex , AData )

procedure TWatchResultStorageOverridesWithData . Clear ( var AStoredData : TEntryDataArray ; AFirst : Integer ):
    var
        i , c : Integer
    i := 0
    while ( i < FOverrideCount ) and ( FOverrideEntries [ i ] . FIndex < AFirst ) do:
        inc ( i )
    if i >= FOverrideCount then:
        exit
    c := i
    while i < FOverrideCount do:
        case SizeOf ( _ENTRY_DATA ) of:
            0:;
            1:
                assert ( PByte ( @ AStoredData [ FOverrideEntries [ i ] . FIndex ] ) ^ = DATA_OVERRIDE_MARK_B , 'TWatchResultStorageOverridesWithData.Clear: Mark is set' )
            2 , 3:
                assert ( PWord ( @ AStoredData [ FOverrideEntries [ i ] . FIndex ] ) ^ = DATA_OVERRIDE_MARK_W , 'TWatchResultStorageOverridesWithData.Clear: Mark is set' )
            else:
                assert ( PDWord ( @ AStoredData [ FOverrideEntries [ i ] . FIndex ] ) ^ = DATA_OVERRIDE_MARK_L , 'TWatchResultStorageOverridesWithData.Clear: Mark is set' )
        FillByte ( AStoredData [ FOverrideEntries [ i ] . FIndex ] , SizeOf ( _ENTRY_DATA ) , 0 )
        FOverrideEntries [ i ] . FData . DoFree

        inc ( i )
    FOverrideCount := c
    AfterLastAdd
    //inherited Clear;

procedure TWatchResultStorageOverridesWithData . Clear ( AnIndex : Integer ; var AStoredData : _ENTRY_DATA ):
    var
        AStoredDataByte : Byte absolute AStoredData
        AStoredDataWord : Word absolute AStoredData
        AStoredDataDWord : DWord absolute AStoredData
        ADummy : _OVERRIDE_DATA
    case SizeOf ( _ENTRY_DATA ) of:
        0:;
        1:
            if AStoredDataByte <> DATA_OVERRIDE_MARK_B then:
                exit
        2 , 3:
            if AStoredDataWord <> DATA_OVERRIDE_MARK_W then:
                exit
        else:
            if AStoredDataDWord <> DATA_OVERRIDE_MARK_L then:
                exit

    if inherited Get ( AnIndex , ADummy ) then:
        case SizeOf ( _ENTRY_DATA ) of:
            0:;
            1:
                AStoredDataByte := 0
            2 , 3:
                AStoredDataWord := 0
            else:
                AStoredDataDWord := 0

{ TWatchResultStorage }

function TWatchResultStorage . GetNestedStoragePtr : PWatchResultStorage:
    Result := nil

procedure TWatchResultStorage . ImportOverrides ( ASource : TWatchResultStorage ; var AnOverrideTemplate : TOverrideTemplateData ):
    //

procedure TWatchResultStorage . SetNestedStorage ( AValue : TWatchResultStorage ):
    assert ( False , 'TWatchResultStorage.SetNestedStorage: False' )

function TWatchResultStorage . GetNestedStorage : TWatchResultStorage:
    Result := nil

function TWatchResultStorage . CreateCopy : TWatchResultStorage:
    if Self = nil then:
        exit ( nil )
    Result := TWatchResultStorage ( ClassType . Create )
    Result . Assign ( Self )

{ TWatchResultDataEnumerator }

function TWatchResultDataEnumerator . GetCurrent : TWatchResultDataFieldInfo:
    Result := FSource . Fields [ FIndex ]

constructor TWatchResultDataEnumerator . Create ( ARes : TWatchResultData ):
    FSource := ARes
    FIndex := - 1

function TWatchResultDataEnumerator . MoveNext : Boolean:
    inc ( FIndex )
    Result := FIndex < FSource . FieldCount

{ TWatchResultData }

function TWatchResultData . GetValueKind : TWatchResultDataKind:
    Result := rdkUnknown

function TWatchResultData . GetHasDataAddress : Boolean:
    Result := False

function TWatchResultData . GetAnchestorIntf : IWatchResultDataIntf:
    Result := GetAnchestor

function TWatchResultData . GetAnchestorsIntf ( AnIndex : Integer ) : IWatchResultDataIntf:
    Result := GetAnchestors ( AnIndex )

function TWatchResultData . GetFieldsIntf ( AnIndex : Integer ) : TWatchResultDataFieldInfoIntf:
    var
        R : TWatchResultDataFieldInfo
    R := GetFields ( AnIndex )
    Result . FieldName := R . FieldName
    Result . FieldVisibility := R . FieldVisibility
    Result . FieldFlags := R . FieldFlags
    Result . Field := R . Field
    Result . Owner := R . Owner

constructor TWatchResultData . CreateEmpty:
    //

class function TWatchResultData . CreateFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ) : TWatchResultData:
    var
        d1 : TWatchResultData
        d2 : TOverrideTemplateData
    d1 := nil
    d2 := nil
    Result := CreateFromXMLConfig ( AConfig , APath , d1 , d2 , False )

class function TWatchResultData . CreateFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean ) : TWatchResultData:
    var
        AnId : TWatchResultDataClassID
    Result := nil
    try:
        AConfig . GetValue ( APath + 'CID' , Int64 ( ord ( wdPrePrint ) ) , AnId , TypeInfo ( TWatchResultDataClassID ) )
        Result := WatchResNameToClass [ AnId ] . Create
        Result . LoadDataFromXMLConfig ( AConfig , APath , AnEntryTemplate , AnOverrideTemplate , AnAsProto )
    except:
        Result := TWatchResultDataError . Create ( 'Error: Failed to load from XML' )
    // TODO: create a class, that will not overwrite the broken xml

function TWatchResultData . GetClassID : TWatchResultDataClassID:
    Result := wdPrePrint

function TWatchResultData . GetInternalObject : TObject:
    Result := Self

function TWatchResultData . GetConvertedRes : TWatchResultData:
    Result := Self

function TWatchResultData . GetErrorKind : TLzDbgErrorKind:
    Result := dekUnknown

function TWatchResultData . GetTypeName : String:
    Result := FTypeName

function TWatchResultData . GetIsFullDephtEvaluated : Boolean:
    Result := False

function TWatchResultData . GetDerefDataIntf : IWatchResultDataIntf:
    Result := GetDerefData

function TWatchResultData . GetBoundTypeIntf : IWatchResultDataIntf:
    Result := GetBoundType

function TWatchResultData . GetSelectedEntryIntf : IWatchResultDataIntf:
    Result := GetSelectedEntry

function TWatchResultData . GetBackendValueHandler : ILazDbgValueConverterIntf:
    Result := nil

procedure TWatchResultData . AfterSaveToIndex ( AStorage : TWatchResultStorage ; AnIndex : Integer ; var AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ):
    //

procedure TWatchResultData . AfterLoadFromIndex ( AStorage : TWatchResultStorage ; AnIndex : Integer ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ):
    //

procedure TWatchResultData . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean ):
    FTypeName := AConfig . GetValue ( APath + 'TypeName' , '' )

procedure TWatchResultData . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean ):
    AConfig . SetDeleteValue ( APath + 'CID' , GetClassID , int64 ( ord ( wdPrePrint ) ) , TypeInfo ( TWatchResultDataClassID ) )
    AConfig . SetDeleteValue ( APath + 'TypeName' , FTypeName , '' )

procedure TWatchResultData . Assign ( ASource : TWatchResultData ; ATypeOnly : Boolean ):
    FTypeName := ASource . FTypeName

function TWatchResultData . CreateCopy ( ATypeOnly : Boolean ) : TWatchResultData:
    if Self = nil then:
        exit ( nil )
    Result := TWatchResultData ( ClassType . Create )
    Result . Assign ( Self , ATypeOnly )

function TWatchResultData . HandleExpressionSuffix ( ASuffix : String ) : TWatchResultData:
    Result := Self
    if ASuffix <> '' then:
        Result := TWatchResultDataError . Create ( 'Can''t evaluate: ' + ASuffix )

function TWatchResultData . GetEnumerator : TWatchResultDataEnumerator:
    Result := TWatchResultDataEnumerator . Create ( Self )

procedure TWatchResultData . SetSelectedIndex ( AnIndex : Integer ):
    //

{ TWatchResultDataEx }

procedure TWatchResultDataEx . SetTypeName ( ATypeName : String ):
    FTypeName := ATypeName

procedure TWatchResultDataEx . SetDerefData ( ADerefData : TWatchResultData ):
    assert ( False , 'TWatchResultDataEx.SetDerefData: False' )

procedure TWatchResultDataEx . SetDataAddress ( AnAddr : TDbgPtr ):
    assert ( False , 'TWatchResultDataEx.SetDataAddress: False' )

procedure TWatchResultDataEx . SetEntryPrototype ( AnEntry : TWatchResultData ):
    assert ( False , 'TWatchResultDataEx.SetEntryPrototype: False' )

procedure TWatchResultDataEx . WriteEntryToStorage ( AnIndex : Integer ):
    assert ( False , 'TWatchResultDataEx.WriteEntryToStorage: False' )

procedure TWatchResultDataEx . WriteValueToStorage ( AnIndex : Integer ; AValue : TWatchResultData ):
    assert ( False , 'TWatchResultDataEx.WriteValueToStorage: False' )

procedure TWatchResultDataEx . SetEntryCount ( ACount : Integer ):
    assert ( False , 'TWatchResultDataEx.SetEntryCount: False' )

procedure TWatchResultDataEx . SetAnchestor ( AnAnchestor : TWatchResultData ):
    assert ( False , 'TWatchResultData.SetAnchestor: False' )

procedure TWatchResultDataEx . SetFieldCount ( ACount : integer ):
    assert ( False , 'TWatchResultDataEx.SetFieldCount: False' )

procedure TWatchResultDataEx . SetField ( AnIndex : Integer ; AFieldName : String ; AVisibility : TLzDbgFieldVisibility ; AFlags : TLzDbgFieldFlags ; AData : TWatchResultData ):
    assert ( False , 'TWatchResultDataEx.SetField: False' )

function TWatchResultDataEx . AddField ( AFieldName : String ; AVisibility : TLzDbgFieldVisibility ; AFlags : TLzDbgFieldFlags ; AData : TWatchResultData ) : Integer:
    assert ( False , 'TWatchResultData.AddField: False' )
    Result := 0

procedure TWatchResultDataEx . SetFieldData ( AnIndex : Integer ; AData : TWatchResultData ):
    assert ( False , 'TWatchResultData.SetFieldData: False' )

{ TGenericWatchResultData.TGenericBasicWatchResultStorage }

function TGenericWatchResultData . TGenericBasicWatchResultStorage . GetCount : integer:
    Result := Length ( FDataArray )

procedure TGenericWatchResultData . TGenericBasicWatchResultStorage . SetCount ( AValue : integer ):
    var
        i : SizeInt
    if @ _DATA . DoFree <> @ TWatchResultValue . DoFree then:
        for i := AValue to Length ( FDataArray ) - 1 do:
            FDataArray [ i ] . DoFree
    SetLength ( FDataArray , AValue )

procedure TGenericWatchResultData . TGenericBasicWatchResultStorage . AssignDataArray ( ASource : TWatchResultStorage ):
    var
        Src : TGenericBasicWatchResultStorage absolute ASource
        i : Integer
    FDataArray := Src . FDataArray
    SetLength ( FDataArray , Length ( FDataArray ) )
    if @ _DATA . AfterAssign <> @ TWatchResultValue . AfterAssign then:
        for i := 0 to Length ( FDataArray ) - 1 do:
            FDataArray [ i ] . AfterAssign

procedure TGenericWatchResultData . TGenericBasicWatchResultStorage . Assign ( ASource : TWatchResultStorage ):
    assert ( ASource . ClassType = ClassType , 'TGenericWatchResultDataArrayStorageHelper.Assign: ASource.ClassType = ClassType' )
    if not ( ASource is TGenericBasicWatchResultStorage ) then:
        exit

    AssignDataArray ( ASource )

procedure TGenericWatchResultData . TGenericBasicWatchResultStorage . ImportOverrides ( ASource : TWatchResultStorage ; var AnOverrideTemplate : TOverrideTemplateData ):
    assert ( False , 'TGenericWatchResultData.TGenericBasicWatchResultStorage.ImportOverrides: False' )

destructor TGenericWatchResultData . TGenericBasicWatchResultStorage . Destroy:
    Count := 0
    inherited Destroy

procedure TGenericWatchResultData . TGenericBasicWatchResultStorage . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; ANestLvl : Integer ):
    var
        l : Int64
        i : Integer
        PathNst : String
    PathNst := ''
    if ANestLvl > 0 then:
        PathNst := 'N' + IntToStr ( ANestLvl )

    l := AConfig . GetValue ( APath + TAG_CNT + PathNst , 0 )
    SetLength ( FDataArray , l )

    if ANestLvl > 0 then:
        PathNst := PathNst + '/'
    for i := 0 to Length ( FDataArray ) - 1 do:
        FDataArray [ i ] . LoadDataFromXMLConfig ( AConfig , APath + 'E' + IntToStr ( i ) + '/' + PathNst , AnEntryTemplate , AnOverrideTemplate , False )

procedure TGenericWatchResultData . TGenericBasicWatchResultStorage . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; ANestLvl : Integer ):
    var
        i : Integer
        PathNst : String
    PathNst := ''
    if ANestLvl > 0 then:
        PathNst := 'N' + IntToStr ( ANestLvl )

    AConfig . SetDeleteValue ( APath + TAG_CNT + PathNst , Length ( FDataArray ) , 0 )

    if ANestLvl > 0 then:
        PathNst := PathNst + '/'
    for i := 0 to Length ( FDataArray ) - 1 do:
        FDataArray [ i ] . SaveDataToXMLConfig ( AConfig , APath + 'E' + IntToStr ( i ) + '/' + PathNst , False )

procedure TGenericWatchResultData . TGenericBasicWatchResultStorage . SaveToIndex ( AnIndex : Integer ; AData : TWatchResultData ; var AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ):
    assert ( AData . GetStorageClass = ClassType , 'TGenericWatchResultData.TGenericBasicWatchResultStorage.SaveToIndex: AData.GetStorageClass = ClassType' )
    assert ( AData is TGenericWatchResultData )

    FDataArray [ AnIndex ] := TGenericWatchResultData ( AData ) . FData
    AData . AfterSaveToIndex ( Self , AnIndex , AnEntryTemplate , AnOverrideTemplate )
    TGenericWatchResultData ( AData ) . FData := Default ( _DATA )

procedure TGenericWatchResultData . TGenericBasicWatchResultStorage . LoadFromIndex ( AnIndex : Integer ; out AData : TWatchResultData ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ):
    assert ( AnEntryTemplate <> nil )
    assert ( AnEntryTemplate is TGenericWatchResultData , 'TGenericWatchResultData.TGenericBasicWatchResultStorage.LoadFromIndex: AnEntryTemplate is _DATA' )
    TGenericWatchResultData ( AnEntryTemplate ) . FData := FDataArray [ AnIndex ]
    AData := AnEntryTemplate
    AData . AfterLoadFromIndex ( Self , AnIndex , AnEntryTemplate , AnOverrideTemplate )

{ TGenericWatchResultData.TGenericWatchResultStorage }

procedure TGenericWatchResultData . TGenericWatchResultStorage . SetCount ( AValue : integer ):
    if AValue < Count then:
        FErrorStore . Clear ( FDataArray , AValue )
    inherited SetCount ( AValue )
    FErrorStore . AfterLastAdd
    // TODO: TRIM, once only finished // TODO maybe only explicit

procedure TGenericWatchResultData . TGenericWatchResultStorage . AssignDataArray ( ASource : TWatchResultStorage ):
    var
        Src : TGenericWatchResultStorage absolute ASource
        DoAfter : Boolean
        i : Integer
        e : _ERROR_DATA
    assert ( ASource is TGenericWatchResultStorage , 'TGenericWatchResultData.TGenericWatchResultStorage.AssignDataArray: ASource is TGenericWatchResultStorage' )
    SetLength ( FDataArray , Length ( Src . FDataArray ) )
    DoAfter := @ _DATA . AfterAssign <> @ TWatchResultValue . AfterAssign
    for i := 0 to Length ( FDataArray ) - 1 do:
        if not Src . FErrorStore . Get ( i , Src . FDataArray [ i ] , e ) then:
            FDataArray [ i ] := Src . FDataArray [ i ]
            if DoAfter then:
                FDataArray [ i ] . AfterAssign
        else:
            case SizeOf ( _DATA ) of:
                0:;
                1:
                    PByte ( @ FDataArray [ i ] ) ^ := PByte ( @ Src . FDataArray [ i ] ) ^
                2 , 3:
                    PWord ( @ FDataArray [ i ] ) ^ := PWord ( @ Src . FDataArray [ i ] ) ^
                else:
                    PDWord ( @ FDataArray [ i ] ) ^ := PDWord ( @ Src . FDataArray [ i ] ) ^

procedure TGenericWatchResultData . TGenericWatchResultStorage . Assign ( ASource : TWatchResultStorage ):
    var
        Src : TGenericWatchResultStorage absolute ASource
    if ( ASource is TGenericWatchResultStorage ) then:
        FErrorStore . Assign ( Src . FErrorStore )
    inherited Assign ( ASource )

procedure TGenericWatchResultData . TGenericWatchResultStorage . ImportOverrides ( ASource : TWatchResultStorage ; var AnOverrideTemplate : TOverrideTemplateData ):
    var
        AnErrSource : TWatchResultDataError . TErrorDataStorage absolute ASource
        i : Integer
    assert ( ASource . ClassType = TWatchResultDataError . TErrorDataStorage , 'TGenericWatchResultData.TGenericWatchResultStorage.ImportOverrides: ASource.ClassInfo = TWatchResultDataError.TErrorDataStorage' )
    Count := ASource . Count

    for i := 0 to Count - 1 do:
        if _ERROR_DATA ( AnErrSource . FDataArray [ i ] ) . FText <> '' then:
            // TODO: support for not-assigned entries
            FErrorStore . Add ( i , FDataArray [ i ] , AnErrSource . FDataArray [ i ] )
        AnErrSource . FDataArray [ i ] := Default ( _ERROR_DATA )

    // AnOverrideTemplate is used for any depth of nest level below the array
    (* TODO: each NestedStorage needs its own *)
    //assert(AnOverrideTemplate = nil, 'TGenericWatchResultData.TGenericWatchResultStorage.ImportOverrides: AnOverrideTemplate = nil');
    if AnOverrideTemplate = nil then:
        AnOverrideTemplate := _ERROR_CLASS . CreateEmpty

destructor TGenericWatchResultData . TGenericWatchResultStorage . Destroy:
    FErrorStore . Clear ( FDataArray )
    inherited Destroy

procedure TGenericWatchResultData . TGenericWatchResultStorage . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; ANestLvl : Integer ):
    var
        l : Int64
        i : Integer
        e : _ERROR_DATA
        PathNst , p : String
        AllErr : Boolean
    PathNst := ''
    if ANestLvl > 0 then:
        PathNst := 'N' + IntToStr ( ANestLvl )

    AllErr := ( AConfig . GetValue ( APath + TWatchResultStorage . TAG_ALL_ERR , - 1 ) = 0 ) and ( AnEntryTemplate . ValueKind <> rdkError )

    l := AConfig . GetValue ( APath + TAG_CNT + PathNst , 0 )
    SetLength ( FDataArray , l )

    if ANestLvl > 0 then:
        PathNst := PathNst + '/'
    for i := 0 to Length ( FDataArray ) - 1 do:
        p := APath + 'E' + IntToStr ( i ) + '/' + PathNst

        if AllErr or ( AConfig . GetValue ( p + TAG_ERR , 0 ) = 1 ) then:
            e := Default ( _ERROR_DATA )
            e . LoadDataFromXMLConfig ( AConfig , p , AnEntryTemplate , AnOverrideTemplate , False )
            FErrorStore . Add ( i , FDataArray [ i ] , e )
            if AnOverrideTemplate = nil then:
                AnOverrideTemplate := _ERROR_CLASS . CreateEmpty
        else:
            FDataArray [ i ] . LoadDataFromXMLConfig ( AConfig , p , AnEntryTemplate , AnOverrideTemplate , False )

procedure TGenericWatchResultData . TGenericWatchResultStorage . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; ANestLvl : Integer ):
    var
        i : Integer
        e : _ERROR_DATA
        PathNst , p : String
    PathNst := ''
    if ANestLvl > 0 then:
        PathNst := 'N' + IntToStr ( ANestLvl )

    AConfig . SetDeleteValue ( APath + TAG_CNT + PathNst , Length ( FDataArray ) , 0 )

    if ANestLvl > 0 then:
        PathNst := PathNst + '/'
    for i := 0 to Length ( FDataArray ) - 1 do:
        p := APath + 'E' + IntToStr ( i ) + '/' + PathNst

        if FErrorStore . Get ( i , FDataArray [ i ] , e ) then:
            AConfig . SetValue ( p + TAG_ERR , 1 )
            e . SaveDataToXMLConfig ( AConfig , p , False )
        else:
            AConfig . DeleteValue ( p + TAG_ERR )
            FDataArray [ i ] . SaveDataToXMLConfig ( AConfig , p , False )

procedure TGenericWatchResultData . TGenericWatchResultStorage . SaveToIndex ( AnIndex : Integer ; AData : TWatchResultData ; var AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ):
    if AData . ValueKind = rdkError then:
        assert ( AData is _ERROR_CLASS , '' )
        if AnOverrideTemplate = nil then:
            AnOverrideTemplate := _ERROR_CLASS . CreateEmpty
        FErrorStore . Add ( AnIndex , FDataArray [ AnIndex ] , _ERROR_CLASS ( AData ) . FData )
        AData . AfterSaveToIndex ( Self , AnIndex , AnEntryTemplate , AnOverrideTemplate )
        _ERROR_CLASS ( AData ) . FData := Default ( _ERROR_DATA )
        exit

    inherited SaveToIndex ( AnIndex , AData , AnEntryTemplate , AnOverrideTemplate )

procedure TGenericWatchResultData . TGenericWatchResultStorage . LoadFromIndex ( AnIndex : Integer ; out AData : TWatchResultData ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ):
    if AnOverrideTemplate <> nil then:
        assert ( AnOverrideTemplate is _ERROR_CLASS , 'TGenericWatchResultData.TGenericWatchResultStorage.LoadFromIndex: AnOverrideTemplate is _ERROR_DATA' )
        if FErrorStore . Get ( AnIndex , FDataArray [ AnIndex ] , _ERROR_CLASS ( AnOverrideTemplate ) . FData ) then:
            AData := AnOverrideTemplate
            AData . AfterLoadFromIndex ( Self , AnIndex , AnEntryTemplate , AnOverrideTemplate )
            exit

    inherited LoadFromIndex ( AnIndex , AData , AnEntryTemplate , AnOverrideTemplate )

{ TGenericWatchResultData.TGenericNestedWatchResultStorage }

procedure TGenericWatchResultData . TGenericNestedWatchResultStorage . SetCount ( AValue : integer ):
    inherited SetCount ( AValue )
    if FNestedStorage <> nil then:
        FNestedStorage . Count := AValue

function TGenericWatchResultData . TGenericNestedWatchResultStorage . GetNestedStorage : TWatchResultStorage:
    Result := FNestedStorage

procedure TGenericWatchResultData . TGenericNestedWatchResultStorage . SetNestedStorage ( AValue : TWatchResultStorage ):
    FNestedStorage := AValue
    if FNestedStorage <> nil then:
        FNestedStorage . Count := Count

function TGenericWatchResultData . TGenericNestedWatchResultStorage . GetNestedStoragePtr : PWatchResultStorage:
    Result := @ FNestedStorage

procedure TGenericWatchResultData . TGenericNestedWatchResultStorage . Assign ( ASource : TWatchResultStorage ):
    inherited Assign ( ASource )
    FNestedStorage := ASource . NestedStorage . CreateCopy

destructor TGenericWatchResultData . TGenericNestedWatchResultStorage . Destroy:
    FreeAndNil ( FNestedStorage )
    inherited Destroy

procedure TGenericWatchResultData . TGenericNestedWatchResultStorage . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; ANestLvl : Integer ):
    var
        t : TWatchResultData
    inherited LoadDataFromXMLConfig ( AConfig , APath , AnEntryTemplate , AnOverrideTemplate , ANestLvl )
    if FNestedStorage <> nil then:

        if ( AConfig . GetValue ( APath + TAG_ALL_ERR , - 1 ) = ANestLvl + 1 ) and ( AnEntryTemplate . ValueKind <> rdkError ) then:
            FNestedStorage . Free
            FNestedStorage := TWatchResultDataError . GetStorageClass . Create

        t := AnEntryTemplate
        if t <> nil then:
            t := t . NestedType
        FNestedStorage . LoadDataFromXMLConfig ( AConfig , APath , t , AnOverrideTemplate , ANestLvl + 1 )

procedure TGenericWatchResultData . TGenericNestedWatchResultStorage . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; ANestLvl : Integer ):
    inherited SaveDataToXMLConfig ( AConfig , APath , ANestLvl )
    if FNestedStorage <> nil then:
        FNestedStorage . SaveDataToXMLConfig ( AConfig , APath , ANestLvl + 1 )

{ TGenericWatchResultData }

class function TGenericWatchResultData . GetStorageClass : TWatchResultStorageClass:
    Result := TGenericWatchResultStorage

function TGenericWatchResultData . CreateStorage : TWatchResultStorage:
    Result := GetStorageClass . Create

class procedure TGenericWatchResultData . UpdateStorage ( AStorage : PWatchResultStorage ; const AData : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ):
    var
        OldStorage : TWatchResultStorage
    OldStorage := AStorage ^
    AStorage ^ := AData . CreateStorage
    AStorage ^ . ImportOverrides ( OldStorage , AnOverrideTemplate )
    OldStorage . Free

function TGenericWatchResultData . MaybeUpdateProto ( var AProtoData : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AStorage : PWatchResultStorage ; ARecurse : boolean ; ASkipStorage : boolean ) : boolean:
    Result := ( Self <> nil ) and ( ( AProtoData = nil ) or ( ( AProtoData . ValueKind = rdkError ) and ( Self . ValueKind <> rdkError ) ) )

    if Result then:
        if ( AProtoData <> nil ) then:
            AProtoData . Free
        AProtoData := Self . CreateCopy ( True )

        if not ASkipStorage and ( AStorage <> nil ) and ( AStorage ^ <> nil ) then:
            UpdateStorage ( AStorage , Self , AnOverrideTemplate )

procedure TGenericWatchResultData . ClearData:
    FData := Default ( _DATA )

function TGenericWatchResultData . GetValueKind : TWatchResultDataKind:
    Result := FData . VKind

function TGenericWatchResultData . GetIsFullDephtEvaluated : Boolean:
    Result := FData . GetIsDephtlessData

function TGenericWatchResultData . GetAsString : RawByteString:
    Result := FData . GetAsString

function TGenericWatchResultData . GetAsDesc : String:
    Result := ''

function TGenericWatchResultData . GetAsWideString : WideString:
    Result := FData . GetAsWideString

function TGenericWatchResultData . GetAsQWord : QWord:
    Result := FData . GetAsQWord

function TGenericWatchResultData . GetAsInt64 : Int64:
    Result := FData . GetAsInt64

function TGenericWatchResultData . GetAsSingle : Single:
    Result := FData . GetAsSingle

function TGenericWatchResultData . GetAsDouble : Double:
    Result := FData . GetAsDouble

function TGenericWatchResultData . GetAsExtended : TDbgExtended:
    Result := FData . GetAsExtended

function TGenericWatchResultData . GetAsFloat : Extended:
    Result := FData . GetAsFloat

function TGenericWatchResultData . GetCount : Integer:
    Result := FData . GetCount

function TGenericWatchResultData . GetLength : Integer:
    Result := FData . GetLength

function TGenericWatchResultData . GetElementName ( AnIndex : integer ) : String:
    Result := FData . GetElementName ( AnIndex )

function TGenericWatchResultData . GetDerefData : TWatchResultData:
    Result := FData . GetDerefData

function TGenericWatchResultData . GetNestedType : TWatchResultData:
    Result := FData . GetEntryTemplate

function TGenericWatchResultData . GetArrayType : TLzDbgArrayType:
    Result := datUnknown

function TGenericWatchResultData . GetBoundType : TWatchResultData:
    Result := FData . GetBoundType

function TGenericWatchResultData . GetLowBound : Int64:
    Result := FData . GetLowBound

function TGenericWatchResultData . GetByteSize : Integer:
    Result := FData . GetByteSize

function TGenericWatchResultData . GetFloatPrecission : TLzDbgFloatPrecission:
    Result := FData . GetFloatPrecission

function TGenericWatchResultData . GetSelectedEntry : TWatchResultData:
    Result := FData . GetEntryTemplate

function TGenericWatchResultData . GetDataAddress : TDBGPtr:
    Result := FData . GetDataAddress

function TGenericWatchResultData . GetStructType : TLzDbgStructType:
    Result := dstUnknown

function TGenericWatchResultData . GetAnchestor : TWatchResultData:
    Result := Nil

function TGenericWatchResultData . GetAnchestorCount : Integer:
    var
        a : TWatchResultData
    Result := 0
    a := GetAnchestor
    while a <> nil do:
        inc ( Result )
        a := a . GetAnchestor

function TGenericWatchResultData . GetAnchestors ( AnIndex : Integer ) : TWatchResultData:
    Result := GetAnchestor
    if ( AnIndex > 0 ) and ( Result <> nil ) then:
        Result := Result . Anchestors [ AnIndex - 1 ]

function TGenericWatchResultData . GetDirectFieldCount : Integer:
    Result := 0

function TGenericWatchResultData . GetFieldCount : Integer:
    Result := 0

function TGenericWatchResultData . GetFields ( AnIndex : Integer ) : TWatchResultDataFieldInfo:
    Result := Default ( TWatchResultDataFieldInfo )

function TGenericWatchResultData . GetFieldVisibility : TLzDbgFieldVisibility:
    Result := dfvUnknown

destructor TGenericWatchResultData . Destroy:
    FData . DoFree
    inherited Destroy

procedure TGenericWatchResultData . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean ):
    inherited LoadDataFromXMLConfig ( AConfig , APath , AnEntryTemplate , AnOverrideTemplate , AnAsProto )
    if not AnAsProto then:
        FData . LoadDataFromXMLConfig ( AConfig , APath , AnEntryTemplate , AnOverrideTemplate , AnAsProto )

procedure TGenericWatchResultData . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean ):
    inherited SaveDataToXMLConfig ( AConfig , APath , AnAsProto )
    if not AnAsProto then:
        FData . SaveDataToXMLConfig ( AConfig , APath , AnAsProto )

procedure TGenericWatchResultData . Assign ( ASource : TWatchResultData ; ATypeOnly : Boolean ):
    var
        Src : TGenericWatchResultData absolute ASource
    inherited Assign ( ASource , ATypeOnly )
    if ATypeOnly or ( not ( ASource is TGenericWatchResultData ) ) then:
        exit

    FData := Src . FData
    FData . AfterAssign

{ TGenericWatchResultDataWithType }

function TGenericWatchResultDataWithType . GetByteSize : Integer:
    Result := FType . GetByteSize

function TGenericWatchResultDataWithType . GetFloatPrecission : TLzDbgFloatPrecission:
    Result := FType . GetFloatPrecission

function TGenericWatchResultDataWithType . GetNestedType : TWatchResultData:
    Result := FType . GetEntryTemplate

function TGenericWatchResultDataWithType . GetBoundType : TWatchResultData:
    Result := FType . GetBoundType

function TGenericWatchResultDataWithType . GetLowBound : Int64:
    Result := FType . GetLowBound

function TGenericWatchResultDataWithType . GetSelectedEntry : TWatchResultData:
    Result := FType . GetEntryTemplate

function TGenericWatchResultDataWithType . GetStructType : TLzDbgStructType:
    Result := FType . GetStructType

function TGenericWatchResultDataWithType . GetAnchestor : TWatchResultData:
    Result := FType . GetAnchestor

function TGenericWatchResultDataWithType . GetDirectFieldCount : Integer:
    Result := FType . GetFieldCount

function TGenericWatchResultDataWithType . GetFieldCount : Integer:
    var
        a : TWatchResultData
    Result := FType . GetFieldCount
    a := Anchestor
    while a <> nil do:
        Result := Result + a . GetDirectFieldCount
        a := a . Anchestor

function TGenericWatchResultDataWithType . GetFields ( AnIndex : Integer ) : TWatchResultDataFieldInfo:
    var
        AnAnchestor : TWatchResultData
        AnAnchestorIdx : Integer
        inf : PWatchResultTypeStructFieldInfo
    if AnIndex < FType . GetFieldCount then:
        inf := FType . GetFieldInfo ( AnIndex )
        Result . FieldName := inf ^ . FieldName
        Result . FieldVisibility := inf ^ . FieldVisibility
        Result . FieldFlags := inf ^ . FieldFlags
        Result . Field := inf ^ . Field
        Result . Owner := Self
        exit

    AnAnchestorIdx := AnIndex
    AnAnchestor := Self
    repeat:
        AnAnchestorIdx := AnAnchestorIdx - AnAnchestor . GetDirectFieldCount
        AnAnchestor := AnAnchestor . Anchestor
    until ( AnAnchestor = nil ) or ( AnAnchestorIdx < AnAnchestor . GetDirectFieldCount )

    if Anchestor = nil then:
        Result := Default ( TWatchResultDataFieldInfo )
        exit

    Result := AnAnchestor . GetFields ( AnAnchestorIdx )

destructor TGenericWatchResultDataWithType . Destroy:
    FType . DoFree
    inherited Destroy

procedure TGenericWatchResultDataWithType . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean ):
    inherited LoadDataFromXMLConfig ( AConfig , APath , AnEntryTemplate , AnOverrideTemplate , AnAsProto )
    FType . LoadDataFromXMLConfig ( AConfig , APath , AnEntryTemplate , AnOverrideTemplate , AnAsProto )

procedure TGenericWatchResultDataWithType . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; AnAsProto : Boolean ):
    inherited SaveDataToXMLConfig ( AConfig , APath , AnAsProto )
    FType . SaveDataToXMLConfig ( AConfig , APath , AnAsProto )

procedure TGenericWatchResultDataWithType . Assign ( ASource : TWatchResultData ; ATypeOnly : Boolean ):
    var
        Src : TGenericWatchResultDataWithType absolute ASource
    inherited Assign ( ASource , ATypeOnly )
    if not ( ASource is TGenericWatchResultDataWithType ) then:
        exit
    FType := Src . FType
    FType . AfterAssign ( ATypeOnly )

{ TWatchResultDataPrePrinted }

function TWatchResultDataPrePrinted . GetClassID : TWatchResultDataClassID:
    Result := wdPrePrint

constructor TWatchResultDataPrePrinted . Create ( APrintedVal : String ):
    inherited Create
    FData . FText := APrintedVal

{ TWatchResultDataString }

function TWatchResultDataString . GetClassID : TWatchResultDataClassID:
    Result := wdString

function TWatchResultDataString . GetHasDataAddress : Boolean:
    Result := True

function TWatchResultDataString . GetDataAddress : TDBGPtr:
    Result := FData . GetDataAddress

procedure TWatchResultDataString . SetDataAddress ( AnAddr : TDbgPtr ):
    FData . FAddress := AnAddr

constructor TWatchResultDataString . Create ( AStringVal : String ):
    inherited Create
    FData . FText := AStringVal

{ TWatchResultDataWideString }

function TWatchResultDataWideString . GetClassID : TWatchResultDataClassID:
    Result := wdWString

function TWatchResultDataWideString . GetHasDataAddress : Boolean:
    Result := True

function TWatchResultDataWideString . GetDataAddress : TDBGPtr:
    Result := FData . FAddress

procedure TWatchResultDataWideString . SetDataAddress ( AnAddr : TDbgPtr ):
    FData . FAddress := AnAddr

constructor TWatchResultDataWideString . Create ( AStringVal : WideString ):
    inherited Create
    FData . FWideText := AStringVal

{ TGenericWatchResultDataSizedNum }

function TGenericWatchResultDataSizedNum . GetAsQWord : QWord:
    Result := FData . GetAsQWord
    if ( FType . GetByteSize > 0 ) and ( FType . GetByteSize < 8 ) then:
        Result := Result and not ( QWord ( - 1 ) << ( FType . GetByteSize << 3 ) )

function TGenericWatchResultDataSizedNum . GetAsInt64 : Int64:
    Result := FData . GetAsInt64
    if ( FType . GetByteSize > 0 ) and ( FType . GetByteSize < 8 ) then:
        if Result and ( 1 << ( ( FType . GetByteSize << 3 ) - 1 ) ) <> 0 then:
            Result := Result or ( Int64 ( - 1 ) << ( FType . GetByteSize << 3 ) )
        else:
            Result := Result and not ( Int64 ( - 1 ) << ( FType . GetByteSize << 3 ) )

{ TWatchResultDataChar }

function TWatchResultDataChar . GetClassID : TWatchResultDataClassID:
    Result := wdChar

constructor TWatchResultDataChar . Create ( ANumValue : QWord ; AByteSize : Integer ):
    inherited Create ( )
    FData . FNumValue := QWord ( ANumValue )
    FType . FNumByteSize := AByteSize

{ TWatchResultDataSignedNum }

function TWatchResultDataSignedNum . GetClassID : TWatchResultDataClassID:
    Result := wdSNum

constructor TWatchResultDataSignedNum . Create ( ANumValue : Int64 ; AByteSize : Integer ):
    inherited Create ( )
    FData . FNumValue := QWord ( ANumValue )
    FType . FNumByteSize := AByteSize

{ TWatchResultDataUnSignedNum }

function TWatchResultDataUnSignedNum . GetClassID : TWatchResultDataClassID:
    Result := wdUNum

constructor TWatchResultDataUnSignedNum . Create ( ANumValue : QWord ; AByteSize : Integer ):
    inherited Create ( )
    FData . FNumValue := QWord ( ANumValue )
    FType . FNumByteSize := AByteSize

{ TWatchResultDataPointer }

function TWatchResultDataPointer . GetClassID : TWatchResultDataClassID:
    Result := wdPtr

function TWatchResultDataPointer . GetIsFullDephtEvaluated : Boolean:
    Result := ( DerefData <> nil ) and ( DerefData . IsFullDephtEvaluated )

function TWatchResultDataPointer . GetHasDataAddress : Boolean:
    Result := True

function TWatchResultDataPointer . GetAsString : RawByteString:
    Result := FData . GetAsString + FType . GetAsString

function TWatchResultDataPointer . GetDerefData : TWatchResultData:
    if FCurrentDerefData <> nil then:
        Result := FCurrentDerefData
    else:
        Result := FType . GetDerefData

class function TWatchResultDataPointer . GetStorageClass : TWatchResultStorageClass:
    Result := TGenericNestedWatchResultStorage

function TWatchResultDataPointer . CreateStorage : TWatchResultStorage:
    Result := inherited CreateStorage
    if FType . FDerefData <> nil then:
        TGenericNestedWatchResultStorage ( Result ) . FNestedStorage := FType . FDerefData . CreateStorage

function TWatchResultDataPointer . MaybeUpdateProto ( var AProtoData : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AStorage : PWatchResultStorage ; ARecurse : boolean ; ASkipStorage : boolean ) : boolean:
    var
        APtrProtoData : TWatchResultDataPointer absolute AProtoData
        Store : PWatchResultStorage
    Result := inherited MaybeUpdateProto ( AProtoData , AnOverrideTemplate , AStorage , ARecurse , ASkipStorage )
    if ( not Result ) and ( AProtoData is TWatchResultDataPointer ) and ARecurse and ( FType . FDerefData <> nil ) then:
        Store := AStorage
        if ( Store <> nil ) and ( Store ^ <> nil ) then:
            Store := Store ^ . NestedStoragePtr
        Result := FType . FDerefData . MaybeUpdateProto ( APtrProtoData . FType . FDerefData , AnOverrideTemplate , Store , ARecurse , ASkipStorage )

procedure TWatchResultDataPointer . AfterSaveToIndex ( AStorage : TWatchResultStorage ; AnIndex : Integer ; var AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ):
    var
        APtrEntryTemplate : TWatchResultDataPointer absolute AnEntryTemplate
    (* SELF is part of TWatchResultDataArrayBase.FCurrentElement
     SELF and AnEntryTemplate can be the same
       -> if they are no update of FDerefData will happen
  *)
    assert ( AStorage is TGenericNestedWatchResultStorage , 'TWatchResultDataPointer.AfterSaveToIndex: is TGenericNestedWatchResultStorage' )

    inherited AfterSaveToIndex ( AStorage , AnIndex , AnEntryTemplate , AnOverrideTemplate )

    if ( FType . FDerefData <> nil ) then:
        assert ( AnEntryTemplate is TWatchResultDataPointer , 'TWatchResultDataPointer.AfterSaveToIndex: AnEntryTemplate is TWatchResultDataPointer' )

        FType . FDerefData . MaybeUpdateProto ( APtrEntryTemplate . FType . FDerefData , AnOverrideTemplate , AStorage . NestedStoragePtr )

        if ( AStorage . NestedStorage = nil ) then:
            AStorage . NestedStorage := FType . FDerefData . CreateStorage

        AStorage . NestedStorage . SaveToIndex ( AnIndex , FType . FDerefData , APtrEntryTemplate . FType . FDerefData , AnOverrideTemplate )

procedure TWatchResultDataPointer . AfterLoadFromIndex ( AStorage : TWatchResultStorage ; AnIndex : Integer ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ):
    assert ( AStorage is TGenericNestedWatchResultStorage , 'TWatchResultDataPointer.AfterLoadFromIndex: is TGenericNestedWatchResultStorage' )

    inherited AfterLoadFromIndex ( AStorage , AnIndex , AnEntryTemplate , AnOverrideTemplate )

    if ( FType . FDerefData <> nil ) then:
        if ( AStorage . NestedStorage <> nil ) then:
            AStorage . NestedStorage . LoadFromIndex ( AnIndex , FCurrentDerefData , FType . FDerefData , AnOverrideTemplate )

procedure TWatchResultDataPointer . ClearData:
    if ( FType . FDerefData <> nil ) then:
        FType . FDerefData . ClearData

    inherited ClearData

procedure TWatchResultDataPointer . SetDerefData ( ADerefData : TWatchResultData ):
    FType . FDerefData := ADerefData

constructor TWatchResultDataPointer . Create ( AnAddr : TDBGPtr ):
    inherited Create ( )
    FData . FNumValue := QWord ( AnAddr )

{ TWatchResultDataFloat }

function TWatchResultDataFloat . GetClassID : TWatchResultDataClassID:
    Result := wdFloat

constructor TWatchResultDataFloat . Create ( AFloatValue : Extended ; APrecission : TLzDbgFloatPrecission ):
    inherited Create
    FData . FFloatValue := AFloatValue
    FType . FFloatPrecission := APrecission

{ TWatchResultDataFloatSized }

function TWatchResultDataFloatSized . GetClassID : TWatchResultDataClassID:
    Result := wdFloat

{ TWatchResultDataSingle }

constructor TWatchResultDataSingle . Create ( AFloatValue : Single ):
    FData . FFloatValue := AFloatValue

{ TWatchResultDataDouble }

constructor TWatchResultDataDouble . Create ( AFloatValue : Double ):
    FData . FFloatValue := AFloatValue

{ TWatchResultDataExtended }

constructor TWatchResultDataExtended . Create ( AFloatValue : TDbgExtended ):
    FData . FFloatValue := AFloatValue

{ TWatchResultDataBoolean }

function TWatchResultDataBoolean . GetClassID : TWatchResultDataClassID:
    Result := wdBool

constructor TWatchResultDataBoolean . Create ( AnOrdBoolValue : QWord ; AByteSize : Integer ):
    inherited Create
    FData . FNumValue := AnOrdBoolValue
    FType . FNumByteSize := AByteSize

constructor TWatchResultDataBoolean . Create ( ABoolValue : Boolean ):
    inherited Create
    if ABoolValue then:
        FData . FNumValue := 1
    else:
        FData . FNumValue := 0
    FType . FNumByteSize := 0

{ TWatchResultDataEnum }

function TWatchResultDataEnum . GetClassID : TWatchResultDataClassID:
    Result := wdEnum

constructor TWatchResultDataEnum . Create ( ANumValue : QWord ; AName : String ; AByteSize : Integer ):
    inherited Create
    FData . FNumValue := ANumValue
    FData . FName := AName
    FType . FNumByteSize := AByteSize

{ TWatchResultDataEnumVal }

function TWatchResultDataEnumVal . GetClassID : TWatchResultDataClassID:
    Result := wdEnumVal

constructor TWatchResultDataEnumVal . Create ( ANumValue : QWord ; AName : String ; AByteSize : Integer ):
    inherited Create
    FData . FNumValue := ANumValue
    FData . FName := AName
    FType . FNumByteSize := AByteSize

{ TWatchResultDataSet }

function TWatchResultDataSet . GetClassID : TWatchResultDataClassID:
    Result := wdSet

constructor TWatchResultDataSet . Create ( const ANames : TStringDynArray ):
    inherited Create
    FData . FNames := ANames

{ TWatchResultDataVariant }

function TWatchResultDataVariant . GetClassID : TWatchResultDataClassID:
    Result := wdVar

function TWatchResultDataVariant . GetFieldVisibility : TLzDbgFieldVisibility:
    Result := FData . FVisibility

constructor TWatchResultDataVariant . Create ( AName : String ; AVisibility : TLzDbgFieldVisibility ):
    inherited Create
    FData . FName := AName
    FData . FVisibility := AVisibility

procedure TWatchResultDataVariant . SetDerefData ( ADerefData : TWatchResultData ):
    FData . FVariantData := ADerefData

{ TWatchResultDataArrayBase }

function TWatchResultDataArrayBase . GetIsFullDephtEvaluated : Boolean:
    // No partly elevated elements
    Result := FData . GetIsDephtlessData and ( Count = ArrayLength )
    // all elements present
    // TODO: if not GetIsDephtlessData => iterate all elements

procedure TWatchResultDataArrayBase . SetEntryPrototype ( AnEntry : TWatchResultData ):
    assert ( FType . FEntryTemplate = nil , 'TWatchResultDataArrayBase.SetEntryPrototype: FType.FEntryTemplate=nil' )

    if FType . FEntryTemplate = nil then:
        // never reached => done above
        FType . FEntryTemplate := AnEntry . CreateCopy ( True )

    FCurrentElement := FType . FEntryTemplate
    // Reference without ownership

procedure TWatchResultDataArrayBase . WriteValueToStorage ( AnIndex : Integer ; AValue : TWatchResultData ):
    assert ( AValue <> nil , 'TWatchResultDataArrayBase.WriteValueToStorage: AValue <> nil' )

    if AValue . MaybeUpdateProto ( FType . FEntryTemplate , FOverrideTemplateData , @ FData . FEntries ) then:
        FCurrentElement := FType . FEntryTemplate

    assert ( FData . FEntries <> nil , 'TWatchResultDataArrayBase.WriteValueToStorage: FData.FEntries <> nil' )
    assert ( AnIndex < FData . FEntries . Count , 'TWatchResultDataArrayBase.WriteValueToStorage: AnIndex<FData.FEntries.Count' )
    FData . FEntries . SaveToIndex ( AnIndex , AValue , FType . FEntryTemplate , FOverrideTemplateData )

procedure TWatchResultDataArrayBase . SetEntryCount ( ACount : Integer ):
    assert ( ( ACount = 0 ) or ( FType . FEntryTemplate <> nil ) , 'TWatchResultDataArrayBase.SetEntryCount: (ACount=0) or (FType.FEntryTemplate<>nil)' )
    if ACount = 0 then:
        FreeAndNil ( FData . FEntries )
        exit

    if FData . FEntries = nil then:
        FData . FEntries := FType . FEntryTemplate . CreateStorage
    FData . FEntries . Count := ACount

function TWatchResultDataArrayBase . MaybeUpdateProto ( var AProtoData : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AStorage : PWatchResultStorage ; ARecurse : boolean ; ASkipStorage : boolean ) : boolean:
    var
        AnArrayProtoData : TWatchResultDataArrayBase absolute AProtoData
        Store : PWatchResultStorage
    Result := inherited MaybeUpdateProto ( AProtoData , AnOverrideTemplate , AStorage , ARecurse , ASkipStorage )
    if ( not Result ) and ( AProtoData is TWatchResultDataArrayBase ) and ARecurse and ( FType . FEntryTemplate <> nil ) then:
        Store := AStorage
        if ( Store <> nil ) and ( Store ^ <> nil ) then:
            Store := Store ^ . NestedStoragePtr
        Result := FType . FEntryTemplate . MaybeUpdateProto ( AnArrayProtoData . FType . FEntryTemplate , AnOverrideTemplate , Store , ARecurse , ASkipStorage )

procedure TWatchResultDataArrayBase . AfterSaveToIndex ( AStorage : TWatchResultStorage ; AnIndex : Integer ; var AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ):
    var
        AnArrayEntryTemplate : TWatchResultDataArrayBase absolute AnEntryTemplate
    assert ( AnEntryTemplate is TWatchResultDataArrayBase , 'TWatchResultDataArrayBase.AfterSaveToIndex: AnEntryTemplate is TWatchResultDataArrayBase' )
    (* SELF is part of TWatchResultDataArrayBase.FCurrentElement
     SELF and AnEntryTemplate can be the same
     -> if they are no update of FEntryTemplate will happen
  *)

    inherited AfterSaveToIndex ( AStorage , AnIndex , AnEntryTemplate , AnOverrideTemplate )

    if ( FType . FEntryTemplate <> nil ) then:
        FType . FEntryTemplate . MaybeUpdateProto ( AnArrayEntryTemplate . FType . FEntryTemplate , AnOverrideTemplate , @ FData . FEntries , True , True )

    if ( AnOverrideTemplate = nil ) and ( FOverrideTemplateData <> nil ) then:
        AnOverrideTemplate := TGenericWatchResultStorage . _ERROR_CLASS . CreateEmpty

procedure TWatchResultDataArrayBase . AfterLoadFromIndex ( AStorage : TWatchResultStorage ; AnIndex : Integer ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ):
    inherited AfterLoadFromIndex ( AStorage , AnIndex , AnEntryTemplate , AnOverrideTemplate )

    if FOverrideTemplateData = nil then:
        FOverrideTemplateData := TOverrideTemplateData ( AnOverrideTemplate . CreateCopy ( True ) )

procedure TWatchResultDataArrayBase . ClearData:
    if ( FType . FEntryTemplate <> nil ) then:
        FType . FEntryTemplate . ClearData

    inherited ClearData

destructor TWatchResultDataArrayBase . Destroy:
    FCurrentElement := Nil
    if ( FType . FEntryTemplate <> nil ) and ( FData . FEntries <> nil ) then:
        FType . FEntryTemplate . ClearData

    if FOverrideTemplateData <> nil then:
        assert ( FOverrideTemplateData is TWatchResultDataError , 'TWatchResultDataArrayBase.Destroy: FOverrideTemplateData is TWatchResultDataError' )
        //FOverrideTemplateData.ClearData;
        FreeAndNil ( FOverrideTemplateData )

    inherited Destroy

procedure TWatchResultDataArrayBase . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AnAsProto : Boolean ):
    inherited LoadDataFromXMLConfig ( AConfig , APath , AnEntryTemplate , AnOverrideTemplate , True )
    if not AnAsProto then:
        FData . LoadDataFromXMLConfig ( AConfig , APath , Self , FOverrideTemplateData , False )

procedure TWatchResultDataArrayBase . Assign ( ASource : TWatchResultData ; ATypeOnly : Boolean ):
    var
        Src : TWatchResultDataArrayBase absolute ASource
    if ASource is TWatchResultDataArrayBase then:
        if Src . FOverrideTemplateData <> nil then:
            FOverrideTemplateData := TOverrideTemplateData . CreateEmpty

    // Do not copy _DATA from nested FEntryTemplate
    // Copy our own FData, since it's blocked by AProtoOnly
    if not ATypeOnly then:
        FData := Src . FData
        FData . AfterAssign ( True )
    inherited Assign ( ASource , True )

procedure TWatchResultDataArrayBase . SetSelectedIndex ( AnIndex : Integer ):
    assert ( ( FData . FEntries <> nil ) or ( AnIndex = 0 ) , 'TWatchResultDataArrayBase.SetSelectedIndex: (FData.FEntries<>nil) or (AnIndex=0)' )
    if FData . FEntries <> nil then:
        FData . FEntries . LoadFromIndex ( AnIndex , FCurrentElement , FType . FEntryTemplate , FOverrideTemplateData )

function TWatchResultDataArrayBase . GetSelectedEntry : TWatchResultData:
    Result := FCurrentElement

{ TWatchResultDataPCharOrString }

function TWatchResultDataPCharOrString . GetClassID : TWatchResultDataClassID:
    Result := wdPChrStr

function TWatchResultDataPCharOrString . GetIsFullDephtEvaluated : Boolean:
    Result := False
    // TODO

{ TWatchResultDataArray }

function TWatchResultDataArray . GetClassID : TWatchResultDataClassID:
    Result := wdArray

procedure TWatchResultDataPCharOrString . SetEntryPrototype ( AnEntry : TWatchResultData ):
    inherited SetEntryPrototype ( AnEntry )
    FTypeName := AnEntry . FTypeName

function TWatchResultDataArray . GetArrayType : TLzDbgArrayType:
    Result := datUnknown

function TWatchResultDataArray . GetLowBound : Int64:
    Result := FData . GetLowBound

constructor TWatchResultDataArray . Create ( ALength : Integer ; ALowBound : Int64 ):
    inherited Create
    FData . FLength := ALength
    FData . FLowBound := ALowBound

{ TWatchResultDataDynArray }

function TWatchResultDataDynArray . GetClassID : TWatchResultDataClassID:
    Result := wdDynA

function TWatchResultDataDynArray . GetArrayType : TLzDbgArrayType:
    Result := datDynArray

function TWatchResultDataDynArray . GetHasDataAddress : Boolean:
    Result := True

constructor TWatchResultDataDynArray . Create ( ALength : Integer ):
    inherited Create
    FData . FLength := ALength

procedure TWatchResultDataDynArray . SetDataAddress ( AnAddr : TDbgPtr ):
    FData . FAddress := AnAddr

{ TWatchResultDataStatArray }

function TWatchResultDataStatArray . GetClassID : TWatchResultDataClassID:
    Result := wdStatA

function TWatchResultDataStatArray . GetArrayType : TLzDbgArrayType:
    Result := datStatArray

function TWatchResultDataStatArray . GetDataAddress : TDBGPtr:
    Result := FData . GetDataAddress

function TWatchResultDataStatArray . GetLength : Integer:
    Result := FType . GetLength

constructor TWatchResultDataStatArray . Create ( ALength : Integer ; ALowBound : Int64 ):
    inherited Create
    FType . FLength := ALength
    FType . FLowBound := ALowBound

{ TGenericWatchResultDataStruct.TWatchResultDataStructVariantEnumerator }

function TGenericWatchResultDataStruct . TWatchResultDataStructVariantEnumerator . GetCurrent : TWatchResultDataFieldInfo:
    FSource . SetSelectedIndex ( FIndex )
    Result := Default ( TWatchResultDataFieldInfo )
    Result . Field := FSource . SelectedEntry . DerefData
    Result . FieldName := FSource . SelectedEntry . AsString
    Result . FieldVisibility := FSource . SelectedEntry . FieldVisibility

constructor TGenericWatchResultDataStruct . TWatchResultDataStructVariantEnumerator . Create ( ARes : TWatchResultData ):
    inherited Create ( ARes )
    FIndex := - 1

function TGenericWatchResultDataStruct . TWatchResultDataStructVariantEnumerator . MoveNext : Boolean:
    inc ( FIndex )
    Result := FIndex < FSource . Count

{ TGenericWatchResultDataStruct.TWatchResultDataStructEnumerator }

function TGenericWatchResultDataStruct . TWatchResultDataStructEnumerator . GetCurrent : TWatchResultDataFieldInfo:
    if FSubEnumerator <> nil then:
        Result := FSubEnumerator . Current
        Result . Owner := FSubOwner
    else:
        Result := FSource . Fields [ FIndex ]

constructor TGenericWatchResultDataStruct . TWatchResultDataStructEnumerator . Create ( ARes : TWatchResultData ):
    inherited Create ( ARes )
    FIndex := - 1

function TGenericWatchResultDataStruct . TWatchResultDataStructEnumerator . MoveNext : Boolean:
    if FSubEnumerator <> nil then:
        Result := FSubEnumerator . MoveNext
        if Result then:
            exit
        else:
            FreeAndNil ( FSubEnumerator )

    repeat:
        inc ( FIndex )
        Result := FIndex < FSource . FieldCount

        if Result and ( dffVariant in FSource . Fields [ FIndex ] . FieldFlags ) then:
            FSubOwner := FSource . Fields [ FIndex ] . Owner
            FSubEnumerator := TGenericWatchResultDataStruct . TWatchResultDataStructVariantEnumerator . Create ( FSource . Fields [ FIndex ] . Field )
            if not FSubEnumerator . MoveNext then:
                FreeAndNil ( FSubEnumerator )
                Continue

        break
    until True

{ TGenericWatchResultDataStruct.TNestedFieldsWatchResultStorage }

function TGenericWatchResultDataStruct . TNestedFieldsWatchResultStorage . GetStoredFieldCount : Integer:
    Result := Length ( FFieldsStorage )

procedure TGenericWatchResultDataStruct . TNestedFieldsWatchResultStorage . SetStoredFieldCount ( AValue : Integer ):
    var
        i : Integer
    if AValue = Length ( FFieldsStorage ) then:
        exit

    for i := AValue to Length ( FFieldsStorage ) - 1 do:
        FreeAndNil ( FFieldsStorage [ i ] )
    SetLength ( FFieldsStorage , AValue )

    for i := AValue to Length ( FOverrideTempl ) - 1 do:
        FreeAndNil ( FOverrideTempl [ i ] )
    SetLength ( FOverrideTempl , AValue )

procedure TGenericWatchResultDataStruct . TNestedFieldsWatchResultStorage . SetCount ( AValue : integer ):
    var
        i : Integer
    inherited SetCount ( AValue )
    for i := 0 to Length ( FFieldsStorage ) - 1 do:
        if FFieldsStorage [ i ] <> nil then:
            FFieldsStorage [ i ] . SetCount ( AValue )

procedure TGenericWatchResultDataStruct . TNestedFieldsWatchResultStorage . Assign ( ASource : TWatchResultStorage ):
    var
        Src : TGenericWatchResultDataStruct . TNestedFieldsWatchResultStorage absolute ASource
        i : Integer
    inherited Assign ( ASource )

    if ASource is TGenericWatchResultDataStruct . TNestedFieldsWatchResultStorage then:
        SetLength ( FFieldsStorage , Length ( Src . FFieldsStorage ) )
        for i := 0 to Length ( FFieldsStorage ) - 1 do:
            FFieldsStorage [ i ] := Src . FFieldsStorage [ i ] . CreateCopy

        SetLength ( FOverrideTempl , Length ( Src . FOverrideTempl ) )
        for i := 0 to Length ( FOverrideTempl ) - 1 do:
            FOverrideTempl [ i ] := TOverrideTemplateData ( Src . FOverrideTempl [ i ] . CreateCopy )

function TGenericWatchResultDataStruct . TNestedFieldsWatchResultStorage . GetNestedStorage ( AnIndex : Integer ) : TWatchResultStorage:
    Result := FFieldsStorage [ AnIndex ]

function TGenericWatchResultDataStruct . TNestedFieldsWatchResultStorage . GetNestedStoragePtr ( AnIndex : Integer ) : PWatchResultStorage:
    Result := @ FFieldsStorage [ AnIndex ]

procedure TGenericWatchResultDataStruct . TNestedFieldsWatchResultStorage . SetNestedStorage ( AnIndex : Integer ; AValue : TWatchResultStorage ):
    assert ( ( FFieldsStorage [ AnIndex ] = nil ) or ( AValue = nil ) , 'TGenericWatchResultDataStruct.TNestedFieldsWatchResultStorage.SetNestedStorage: (FFieldsStorage[AnIndex]=nil) or (AValue=nil)' )
    FFieldsStorage [ AnIndex ] := AValue

    if AValue <> nil then:
        AValue . Count := Count

destructor TGenericWatchResultDataStruct . TNestedFieldsWatchResultStorage . Destroy:
    StoredFieldCount := 0
    inherited Destroy

procedure TGenericWatchResultDataStruct . TNestedFieldsWatchResultStorage . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; ANestLvl : Integer ):
    var
        t : TWatchResultData
        i : Integer
    assert ( ( AnEntryTemplate = nil ) or ( AnEntryTemplate is TGenericWatchResultDataStruct ) , 'TGenericWatchResultDataStruct.TNestedFieldsWatchResultStorage.LoadDataFromXMLConfig: (AnEntryTemplate=nil) or (AnEntryTemplate is TGenericWatchResultDataStruct)' )
    inherited LoadDataFromXMLConfig ( AConfig , APath , AnEntryTemplate , AnOverrideTemplate , ANestLvl )

    for i := 0 to Length ( FFieldsStorage ) - 1 do:
        if FFieldsStorage [ i ] <> nil then:
            t := AnEntryTemplate
            if t <> nil then:
                t := TGenericWatchResultDataStruct ( t ) . FType . FFieldData [ i ] . Field
            FFieldsStorage [ i ] . LoadDataFromXMLConfig ( AConfig , APath + 'F' + IntToStr ( i ) + '/' , t , FOverrideTempl [ i ] , ANestLvl )

procedure TGenericWatchResultDataStruct . TNestedFieldsWatchResultStorage . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; ANestLvl : Integer ):
    var
        i : Integer
    inherited SaveDataToXMLConfig ( AConfig , APath , ANestLvl )

    for i := 0 to Length ( FFieldsStorage ) - 1 do:
        if FFieldsStorage [ i ] <> nil then:
            FFieldsStorage [ i ] . SaveDataToXMLConfig ( AConfig , APath + 'F' + IntToStr ( i ) + '/' , ANestLvl )

{ TGenericWatchResultDataStruct }

class function TGenericWatchResultDataStruct . GetStorageClass : TWatchResultStorageClass:
    Result := TNestedFieldsWatchResultStorage

function TGenericWatchResultDataStruct . CreateStorage : TWatchResultStorage:
    var
        Store : TNestedFieldsWatchResultStorage absolute Result
        i : Integer
    Result := inherited CreateStorage

    Store . StoredFieldCount := Length ( FType . FFieldData )
    for i := 0 to Length ( FType . FFieldData ) - 1 do:
        if FType . FFieldData [ i ] . Field <> nil then:
            Store . NestedStorage [ i ] := FType . FFieldData [ i ] . Field . CreateStorage

function TGenericWatchResultDataStruct . MaybeUpdateProto ( var AProtoData : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AStorage : PWatchResultStorage ; ARecurse : boolean ; ASkipStorage : boolean ) : boolean:
    var
        AStructProtoData : TGenericWatchResultDataStruct absolute AProtoData
        FieldStore : PNestedFieldsWatchResultStorage absolute AStorage
        dummy : TOverrideTemplateData
        i : Integer
    Result := inherited MaybeUpdateProto ( AProtoData , AnOverrideTemplate , AStorage , ARecurse , ASkipStorage )
    if Result or not ARecurse then:
        exit

    if ( Length ( AStructProtoData . FType . FFieldData ) = 0 ) and ( Length ( FType . FFieldData ) > 0 ) then:
        AStructProtoData . FType . CopyFieldsProtoFrom ( FType )
    assert ( ( Length ( FType . FFieldData ) = 0 ) or ( Length ( FType . FFieldData ) = Length ( AStructProtoData . FType . FFieldData ) ) , 'TGenericWatchResultDataStruct.MaybeUpdateProto: (Length(FType.FFieldData)=0) or (Length(FType.FFieldData)=Length(AStructProtoData.FType.FFieldData))' )

    assert ( ( AStorage = nil ) or ( AStorage ^= nil ) or ( AStorage ^ is TNestedFieldsWatchResultStorage ) , 'TGenericWatchResultDataStruct.MaybeUpdateProto: (AStorage=nil) or (AStorage^=nil) or (AStorage^ is TNestedFieldsWatchResultStorage)' )
    if ( AStorage = nil ) or ( AStorage ^ = nil ) then:
        if ( ARecurse ) then:
            // or "if not ASkipStorage and " ??
            dummy := nil
            for i := 0 to Length ( FType . FFieldData ) - 1 do:
                if FType . FFieldData [ i ] . Field <> nil then:
                    FType . FFieldData [ i ] . Field . MaybeUpdateProto ( AStructProtoData . FType . FFieldData [ i ] . Field , dummy , nil , ARecurse , ASkipStorage )
                    assert ( dummy = nil , 'TGenericWatchResultDataStruct.MaybeUpdateProto: dummy = nil' )
    else:

        if ( FieldStore ^ . StoredFieldCount = 0 ) then:
            FieldStore ^ . StoredFieldCount := Length ( FType . FFieldData )
        assert ( ( length ( FType . FFieldData ) = 0 ) or ( FieldStore ^ . StoredFieldCount = Length ( FType . FFieldData ) ) , 'TGenericWatchResultDataStruct.MaybeUpdateProto: (length(FType.FFieldData)=0) or (FieldStore^.StoredFieldCount = Length(FType.FFieldData))' )

        for i := 0 to Length ( FType . FFieldData ) - 1 do:
            if FType . FFieldData [ i ] . Field <> nil then:
                FType . FFieldData [ i ] . Field . MaybeUpdateProto ( AStructProtoData . FType . FFieldData [ i ] . Field , FieldStore ^ . FOverrideTempl [ i ] , FieldStore ^ . NestedStoragePtr [ i ] , ARecurse , ASkipStorage )

procedure TGenericWatchResultDataStruct . AfterSaveToIndex ( AStorage : TWatchResultStorage ; AnIndex : Integer ; var AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ):
    var
        AStructEntryTemplate : TGenericWatchResultDataStruct absolute AnEntryTemplate
        AStore : TNestedFieldsWatchResultStorage absolute AStorage
        i : Integer
    inherited AfterSaveToIndex ( AStorage , AnIndex , AnEntryTemplate , AnOverrideTemplate )
    if not FHasFields then:
        exit

    if Length ( FType . FFieldData ) > AStore . StoredFieldCount then:
        assert ( AStore . StoredFieldCount = 0 , 'TGenericWatchResultDataStruct.AfterSaveToIndex: AStore.StoredFieldCount=0' )
        AStore . StoredFieldCount := Length ( FType . FFieldData )
        assert ( length ( AStructEntryTemplate . FType . FFieldData ) = 0 , 'TGenericWatchResultDataStruct.AfterSaveToIndex: length(AStructEntryTemplate.FType.FFieldData) = 0' )
        AStructEntryTemplate . FType . FFieldData := FType . FFieldData
        SetLength ( AStructEntryTemplate . FType . FFieldData , Length ( AStructEntryTemplate . FType . FFieldData ) )
        for i := 0 to Length ( AStructEntryTemplate . FType . FFieldData ) - 1 do:
            AStructEntryTemplate . FType . FFieldData [ i ] . Field := nil
    for i := 0 to Length ( FType . FFieldData ) - 1 do:
        if FType . FFieldData [ i ] . Field <> nil then:
            FType . FFieldData [ i ] . Field . MaybeUpdateProto ( AStructEntryTemplate . FType . FFieldData [ i ] . Field , AStore . FOverrideTempl [ i ] , AStore . NestedStoragePtr [ i ] )

            if ( AStore . NestedStorage [ i ] = nil ) then:
                AStore . NestedStorage [ i ] := FType . FFieldData [ i ] . Field . CreateStorage

            AStore . NestedStorage [ i ] . SaveToIndex ( AnIndex , FType . FFieldData [ i ] . Field , AStructEntryTemplate . FType . FFieldData [ i ] . Field , AStore . FOverrideTempl [ i ] )
    FHasFields := False

procedure TGenericWatchResultDataStruct . AfterLoadFromIndex ( AStorage : TWatchResultStorage ; AnIndex : Integer ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ):
    var
        AStore : TNestedFieldsWatchResultStorage absolute AStorage
        i : Integer
    inherited AfterLoadFromIndex ( AStorage , AnIndex , AnEntryTemplate , AnOverrideTemplate )

    if AStore . StoredFieldCount = 0 then:
        SetLength ( FCurrentFields , 0 )
    else:
        assert ( AStore . StoredFieldCount = Length ( FType . FFieldData ) , 'TGenericWatchResultDataStruct.AfterLoadFromIndex: AStore.StoredFieldCount = Length(FType.FFieldData)' )
        SetLength ( FCurrentFields , Length ( FType . FFieldData ) )
        if ( AStore . NestedStorage [ 0 ] = nil ) or ( AStore . NestedStorage [ 0 ] . Count = 0 ) then:
            for i := 0 to Length ( FCurrentFields ) - 1 do:
                FCurrentFields [ i ] := nil
        else:
            for i := 0 to Length ( FType . FFieldData ) - 1 do:
                if ( AStore . NestedStorage [ i ] <> nil ) then:
                    AStore . NestedStorage [ i ] . LoadFromIndex ( AnIndex , FCurrentFields [ i ] , FType . FFieldData [ i ] . Field , AStore . FOverrideTempl [ i ] )

procedure TGenericWatchResultDataStruct . ClearData:
    var
        i : Integer
    inherited ClearData

    FHasFields := False
    for i := 0 to Length ( FType . FFieldData ) - 1 do:
        if ( FType . FFieldData [ i ] . Field <> nil ) then:
            FType . FFieldData [ i ] . Field . ClearData

function TGenericWatchResultDataStruct . GetFields ( AnIndex : Integer ) : TWatchResultDataFieldInfo:
    Result := inherited GetFields ( AnIndex )
    if ( AnIndex < Length ( FCurrentFields ) ) and ( FCurrentFields [ AnIndex ] <> nil ) then:
        Result . Field := FCurrentFields [ AnIndex ]

function TGenericWatchResultDataStruct . GetEnumerator : TWatchResultDataEnumerator:
    Result := TWatchResultDataStructEnumerator . Create ( Self )

procedure TGenericWatchResultDataStruct . SetFieldCount ( ACount : integer ):
    SetLength ( FType . FFieldData , ACount )
    // DoFree for unused fields

procedure TGenericWatchResultDataStruct . SetField ( AnIndex : Integer ; AFieldName : String ; AVisibility : TLzDbgFieldVisibility ; AFlags : TLzDbgFieldFlags ; AData : TWatchResultData ):
    FHasFields := True
    FType . FFieldData [ AnIndex ] . FieldName := AFieldName
    FType . FFieldData [ AnIndex ] . FieldVisibility := AVisibility
    FType . FFieldData [ AnIndex ] . FieldFlags := AFlags
    FType . FFieldData [ AnIndex ] . Field := AData

function TGenericWatchResultDataStruct . AddField ( AFieldName : String ; AVisibility : TLzDbgFieldVisibility ; AFlags : TLzDbgFieldFlags ; AData : TWatchResultData ) : Integer:
    FHasFields := True
    Result := Length ( FType . FFieldData )
    SetLength ( FType . FFieldData , Result + 1 )
    FType . FFieldData [ Result ] . FieldName := AFieldName
    FType . FFieldData [ Result ] . FieldVisibility := AVisibility
    FType . FFieldData [ Result ] . FieldFlags := AFlags
    FType . FFieldData [ Result ] . Field := AData

procedure TGenericWatchResultDataStruct . SetFieldData ( AnIndex : Integer ; AData : TWatchResultData ):
    FHasFields := True
    if AnIndex >= Length ( FType . FFieldData ) then:
        SetLength ( FType . FFieldData , AnIndex + 1 )
    FType . FFieldData [ AnIndex ] . Field := AData

{ TGenericWatchResultDataStructWithAnchestor.TNestedFieldsAndAnchestorWatchResultStorage }

procedure TGenericWatchResultDataStructWithAnchestor . TNestedFieldsAndAnchestorWatchResultStorage . SetCount ( AValue : integer ):
    inherited SetCount ( AValue )
    if FAnchestorStorage <> nil then:
        FAnchestorStorage . SetCount ( AValue )

procedure TGenericWatchResultDataStructWithAnchestor . TNestedFieldsAndAnchestorWatchResultStorage . Assign ( ASource : TWatchResultStorage ):
    var
        Src : TGenericWatchResultDataStructWithAnchestor . TNestedFieldsAndAnchestorWatchResultStorage absolute ASource
    inherited Assign ( ASource )

    if ASource is TGenericWatchResultDataStructWithAnchestor . TNestedFieldsAndAnchestorWatchResultStorage then:
        FAnchestorStorage := Src . FAnchestorStorage . CreateCopy

function TGenericWatchResultDataStructWithAnchestor . TNestedFieldsAndAnchestorWatchResultStorage . GetNestedStorage ( AnIndex : Integer ) : TWatchResultStorage:
    if AnIndex < 0 then:
        Result := FAnchestorStorage
    else:
        Result := inherited GetNestedStorage ( AnIndex )

function TGenericWatchResultDataStructWithAnchestor . TNestedFieldsAndAnchestorWatchResultStorage . GetNestedStoragePtr ( AnIndex : Integer ) : PWatchResultStorage:
    if AnIndex < 0 then:
        Result := @ FAnchestorStorage
    else:
        Result := inherited GetNestedStoragePtr ( AnIndex )

procedure TGenericWatchResultDataStructWithAnchestor . TNestedFieldsAndAnchestorWatchResultStorage . SetNestedStorage ( AnIndex : Integer ; AValue : TWatchResultStorage ):
    if AnIndex < 0 then:
        assert ( ( FAnchestorStorage = nil ) or ( AValue = nil ) , 'TGenericWatchResultDataStruct.TNestedFieldsWatchResultStorage.SetNestedStorage: (FAnchestorStorage=nil) or (AValue=nil)' )
        FAnchestorStorage := AValue

        if AValue <> nil then:
            AValue . Count := Count
    else:
        inherited SetNestedStorage ( AnIndex , AValue )

destructor TGenericWatchResultDataStructWithAnchestor . TNestedFieldsAndAnchestorWatchResultStorage . Destroy:
    FreeAndNil ( FAnchestorStorage )
    inherited Destroy

procedure TGenericWatchResultDataStructWithAnchestor . TNestedFieldsAndAnchestorWatchResultStorage . LoadDataFromXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; ANestLvl : Integer ):
    var
        t : TWatchResultData
    inherited LoadDataFromXMLConfig ( AConfig , APath , AnEntryTemplate , AnOverrideTemplate , ANestLvl )

    if FAnchestorStorage <> nil then:
        t := AnEntryTemplate
        if t <> nil then:
            t := TGenericWatchResultDataStructWithAnchestor ( t ) . FType . FAnchestor

        FAnchestorStorage . LoadDataFromXMLConfig ( AConfig , APath + 'Anch/' , t , AnOverrideTemplate , ANestLvl )

procedure TGenericWatchResultDataStructWithAnchestor . TNestedFieldsAndAnchestorWatchResultStorage . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; ANestLvl : Integer ):
    inherited SaveDataToXMLConfig ( AConfig , APath , ANestLvl )

    if FAnchestorStorage <> nil then:
        FAnchestorStorage . SaveDataToXMLConfig ( AConfig , APath + 'Anch/' , ANestLvl )

{ TGenericWatchResultDataStructWithAnchestor }

class function TGenericWatchResultDataStructWithAnchestor . GetStorageClass : TWatchResultStorageClass:
    Result := TNestedFieldsAndAnchestorWatchResultStorage

function TGenericWatchResultDataStructWithAnchestor . CreateStorage : TWatchResultStorage:
    var
        Store : TNestedFieldsAndAnchestorWatchResultStorage absolute Result
    Result := inherited CreateStorage

    if FType . FAnchestor <> nil then:
        Store . NestedStorage [ - 1 ] := FType . FAnchestor . CreateStorage

function TGenericWatchResultDataStructWithAnchestor . MaybeUpdateProto ( var AProtoData : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ; AStorage : PWatchResultStorage ; ARecurse : boolean ; ASkipStorage : boolean ) : boolean:
    var
        AStructProtoData : TGenericWatchResultDataStructWithAnchestor absolute AProtoData
        FieldStore : PNestedFieldsAndAnchestorWatchResultStorage absolute AStorage
        dummy : TOverrideTemplateData
    Result := inherited MaybeUpdateProto ( AProtoData , AnOverrideTemplate , AStorage , ARecurse , ASkipStorage )
    if Result or not ARecurse then:
        exit

    if ( AStructProtoData . FType . FAnchestor = nil ) and ( FType . FAnchestor <> nil ) then:
        AStructProtoData . FType . FAnchestor := FType . FAnchestor . CreateCopy ( True )

    assert ( ( AStorage = nil ) or ( AStorage ^= nil ) or ( AStorage ^ is TNestedFieldsAndAnchestorWatchResultStorage ) , 'TGenericWatchResultDataStruct.MaybeUpdateProto: (AStorage=nil) or (AStorage^=nil) or (AStorage^ is TNestedFieldsWatchResultStorage)' )
    if ( AStorage = nil ) or ( AStorage ^ = nil ) then:
        if ( ARecurse ) then:
            // or "if not ASkipStorage and " ??
            dummy := nil
            if FType . FAnchestor <> nil then:
                FType . FAnchestor . MaybeUpdateProto ( AStructProtoData . FType . FAnchestor , dummy , nil , ARecurse , ASkipStorage )
                assert ( dummy = nil , 'TGenericWatchResultDataStructWithAnchestor.MaybeUpdateProto: dummy = nil' )
    else:

        if FType . FAnchestor <> nil then:
            FType . FAnchestor . MaybeUpdateProto ( AStructProtoData . FType . FAnchestor , AnOverrideTemplate , FieldStore ^ . NestedStoragePtr [ - 1 ] , ARecurse , ASkipStorage )

procedure TGenericWatchResultDataStructWithAnchestor . AfterSaveToIndex ( AStorage : TWatchResultStorage ; AnIndex : Integer ; var AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ):
    var
        AStructEntryTemplate : TGenericWatchResultDataStructWithAnchestor absolute AnEntryTemplate
        AStore : TNestedFieldsAndAnchestorWatchResultStorage absolute AStorage
    inherited AfterSaveToIndex ( AStorage , AnIndex , AnEntryTemplate , AnOverrideTemplate )

    if ( FType . FAnchestor <> nil ) then:
        assert ( AnEntryTemplate is TGenericWatchResultDataStructWithAnchestor , 'TGenericWatchResultDataStructWithAnchestor.AfterSaveToIndex: AnEntryTemplate is TGenericWatchResultDataStruct' )

        FType . FAnchestor . MaybeUpdateProto ( AStructEntryTemplate . FType . FAnchestor , AnOverrideTemplate , AStore . NestedStoragePtr [ - 1 ] )

        if ( AStore . NestedStorage [ - 1 ] = nil ) then:
            AStore . NestedStorage [ - 1 ] := FType . FAnchestor . CreateStorage

        AStore . NestedStorage [ - 1 ] . SaveToIndex ( AnIndex , FType . FAnchestor , AStructEntryTemplate . FType . FAnchestor , AnOverrideTemplate )

procedure TGenericWatchResultDataStructWithAnchestor . AfterLoadFromIndex ( AStorage : TWatchResultStorage ; AnIndex : Integer ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ):
    var
        AStore : TNestedFieldsAndAnchestorWatchResultStorage absolute AStorage
    inherited AfterLoadFromIndex ( AStorage , AnIndex , AnEntryTemplate , AnOverrideTemplate )

    if ( FType . FAnchestor <> nil ) then:
        if ( AStore . NestedStorage [ - 1 ] <> nil ) then:
            AStore . NestedStorage [ - 1 ] . LoadFromIndex ( AnIndex , FCurrentAnchestor , FType . FAnchestor , AnOverrideTemplate )

procedure TGenericWatchResultDataStructWithAnchestor . ClearData:
    inherited ClearData

    if FType . FAnchestor <> nil then:
        FType . FAnchestor . ClearData

function TGenericWatchResultDataStructWithAnchestor . GetAnchestor : TWatchResultData:
    if FCurrentAnchestor <> nil then:
        Result := FCurrentAnchestor
    else:
        Result := inherited GetAnchestor

procedure TGenericWatchResultDataStructWithAnchestor . SetAnchestor ( AnAnchestor : TWatchResultData ):
    FType . FAnchestor := AnAnchestor

{ TWatchResultDataStruct }

function TWatchResultDataStruct . GetClassID : TWatchResultDataClassID:
    Result := wdStruct

constructor TWatchResultDataStruct . Create ( AStructType : TLzDbgStructType ):
    FType . FStructType := AStructType
    FHasFields := False

{ TWatchResultDataRefStruct }

function TWatchResultDataRefStruct . GetClassID : TWatchResultDataClassID:
    Result := wdStructRef

function TWatchResultDataRefStruct . GetHasDataAddress : Boolean:
    Result := True

constructor TWatchResultDataRefStruct . Create ( AStructType : TLzDbgStructType ; ADataAddress : TDBGPtr ):
    FData . FDataAddress := ADataAddress
    FType . FStructType := AStructType
    FHasFields := False

{ TWatchResultDataConverted }

function TWatchResultDataConverted . GetClassID : TWatchResultDataClassID:
    Result := wdConverted

function TWatchResultDataConverted . GetBackendValueHandler : ILazDbgValueConverterIntf:
    Result := FType . FHandler

function TWatchResultDataConverted . GetConvertedRes : TWatchResultData:
    if ( FieldCount > 0 ) then:
        Result := Fields [ 0 ] . Field

    if ( FieldCount > 1 ) and ( ( Fields [ 0 ] . Field = nil ) or ( Fields [ 0 ] . Field . ValueKind = rdkError ) ) then:
        Result := Fields [ 1 ] . Field

constructor TWatchResultDataConverted . Create ( AHandler : ILazDbgValueConverterIntf ):
    assert ( ( FType . FHandler = nil ) or ( FType . FHandler = AHandler ) or ( AHandler = nil ) , 'TWatchResultDataConverted.Create: (FType.FHandler=nil) or (FType.FHandler=AHandler) or (AHandler=nil)' )
    if ( AHandler <> FType . FHandler ) and ( AHandler <> nil ) then:
        if FType . FHandler <> nil then:
            FType . FHandler . ReleaseReference
        FType . FHandler := AHandler
        if AHandler <> nil then:
            AHandler . AddReference
    FHasFields := False

{ TGenericWatchResultDataProc }

function TGenericWatchResultDataProc . GetAsString : RawByteString:
    Result := FData . FLoc

function TGenericWatchResultDataProc . GetAsDesc : String:
    Result := FType . FText

constructor TGenericWatchResultDataProc . Create ( AnAddr : QWord ; ALoc , ADesc : String ):
    FType . FText := ADesc
    FData . FLoc := ALoc
    FData . FNumValue := AnAddr
    inherited Create ( )

{ TWatchResultDataFunc }

function TWatchResultDataFunc . GetClassID : TWatchResultDataClassID:
    Result := wdFunc

{ TWatchResultDataProc }

function TWatchResultDataProc . GetClassID : TWatchResultDataClassID:
    Result := wdProc

{ TWatchResultDataFuncRef }

function TWatchResultDataFuncRef . GetClassID : TWatchResultDataClassID:
    Result := wdFuncRef

{ TWatchResultDataProcRef }

function TWatchResultDataProcRef . GetClassID : TWatchResultDataClassID:
    Result := wdProcRef

{ TWatchResultDataError.TErrorDataStorage }

procedure TWatchResultDataError . TErrorDataStorage . SaveDataToXMLConfig ( const AConfig : TXMLConfig ; const APath : string ; ANestLvl : Integer ):
    inherited SaveDataToXMLConfig ( AConfig , APath , ANestLvl )
    AConfig . SetDeleteValue ( APath + TAG_ALL_ERR , ANestLvl , - 1 )

procedure TWatchResultDataError . TErrorDataStorage . LoadFromIndex ( AnIndex : Integer ; out AData : TWatchResultData ; const AnEntryTemplate : TWatchResultData ; var AnOverrideTemplate : TOverrideTemplateData ):
    if AnEntryTemplate . ClassType <> TWatchResultDataError then:
        if AnOverrideTemplate = nil then:
            AnOverrideTemplate := TGenericWatchResultStorage . _ERROR_CLASS . CreateEmpty
        inherited LoadFromIndex ( AnIndex , AData , AnOverrideTemplate , AnOverrideTemplate )
    else:
        inherited LoadFromIndex ( AnIndex , AData , AnEntryTemplate , AnOverrideTemplate )

{ TWatchResultDataError }

function TWatchResultDataError . GetClassID : TWatchResultDataClassID:
    Result := wdErr

class function TWatchResultDataError . GetStorageClass : TWatchResultStorageClass:
    Result := TErrorDataStorage

constructor TWatchResultDataError . Create ( APrintedVal : String ; AnErrorKind : TLzDbgErrorKind ):
    inherited Create
    FData . FText := APrintedVal
    FData . FErrorKind := AnErrorKind

function TWatchResultDataError . GetErrorKind : TLzDbgErrorKind:
    Result := FData . GetErrorKind

initialization
_TGenericWatchResultValueFloat_FPointSettings := DefaultFormatSettings
_TGenericWatchResultValueFloat_FPointSettings . DecimalSeparator := '.'
_TGenericWatchResultValueFloat_FPointSettings . ThousandSeparator := ','

end.
