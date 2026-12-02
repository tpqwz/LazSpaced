unit FpDbgInfo
(*
  About TFpValue and TFpSymbol

  * TFpSymbol
    Represents a Symbol or Identifier (stType or stValue)

  * TFpValue
    Holds the Value of a Symbol according to its type.

  TFpSymbol should not hold any Data, except for information that is in the
  debug info (dwarf/stabs/hardcoded/other..?).

  TFpSymbol however, might expose methods which can be used to obtain relevant
  data.

  All Data read from the target must be in TFpValue.
  Target data includes Address (can be indirect via ref or pointer, Size and
  Boundaries (Sub range / Array).

  This means that TFpSymbol (stType or stValue) should be re-usable. There can
  be multiple TFpValue for each TFpSymbol. (even for stValue, as in an
  Array the Symbol itself is repeated / Array of record: the same member occurs
  over and over)

  On the other hand, one generic TFpValue class should be used to access all
  kinds of TFpSymbol. In practice this is not possible, but it is something to
  strive for.

  ---
  A Variable value in the target typically consists of:
  - TFpSymbol (stValue)
  - TFpSymbol (stType)
  - TFpValue

*)
{$mode objfpc}
{$H+}
{$Interfaces CORBA}
{$TYPEDADDRESS on}
{$IFDEF INLINE_OFF}
{$INLINE OFF}
{$ENDIF}

interface

// Register all image reader classes
uses Classes , SysUtils , fgl , DbgIntfBaseTypes , FpDbgLoader , FpdMemoryTools , FpErrorMessages , {$ifdef FORCE_LAZLOGGER_DUMMY} LazLoggerDummy {$else} LazLoggerBase {$endif} , LazClasses , FpDbgCommon , FpImgReaderWinPE , FpImgReaderElf , FpImgReaderMacho , LazDebuggerIntfFloatTypes

type

    // The symbol has a value (var, field, function, procedure (value is address of func/proc, so it can be called)
    // The Symbol is a type (including proc/func declaration / without DW_AT_low_pc)
    TDbgSymbolType = ( stNone , stValue , stType )

    TDbgSymbolMemberVisibility = ( svUnknown , svPrivate , svProtected , svPublic )

    // This is a subrange, e.g 3..99
    // skArray is known to be a dynamic array
    // skArray is known to be a static array
    // skProcedure,skFunction:  virtual function (or overriden)
    // Parameter to a function
    // Created by the compiler / not declared in the source
    // (e.g. "self", "$result"). Describes the symbol itself,
    // not its type.
    // unimplemented:
    // TODO: (May not always be present) Internal ref/pointer e.g. var/constref parameters
    // The sym is a constant and cannot be modified
    TDbgSymbolFlag = ( sfSubRange , sfDynArray , sfStatArray , sfVirtual , sfParameter , sfArtificial , sfInternalRef , sfConst , sfVar , sfOut , sfpropGet , sfPropSet , sfPropStored , sfHasLine , sfHasLineAddrRng , sfMaybeString )
    TDbgSymbolFlags = set of TDbgSymbolFlag

    //sfiSize,
    TFpSymbolField = ( sfiName , sfiKind , sfiSymType , sfiAddress , sfiTypeInfo , sfiMemberVisibility , sfiForwardToSymbol )
    TFpSymbolFields = set of TFpSymbolField

    TFpSymbol = class

    // svfAddress, svfDataAddress this symbol does have an address, but it may still be nil
    // returned via AsString: a named value (enum, set-member)
    //svfParent, // TODO: for members, get the parent (object/record-fields, enum/set-members
    // AsCardinal ruturns an ordinal value, but the value is not represented as cardinal (e.g. bool, enum)
    // if size > 8, then ordinal (if present) is based on a part only
    TFpValueFieldFlag = ( svfAddress , svfSize , svfSizeOfPointer , svfDataAddress , svfDataSize , svfDataSizeOfPointer , svfInteger , svfCardinal , svfFloat , svfString , svfWideString , svfBoolean , svfIdentifier , svfMembers , svfOrdinal )
    TFpValueFieldFlags = set of TFpValueFieldFlag

    // can not get members past upper bound
    TFpValueFlag = ( vfVariant , vfArrayOfVariant , vfArrayUpperBoundLimit , vfProperty )
    TFpValueFlags = set of TFpValueFlag

    TFpFloatPrecission = ( fpSingle , fpDouble , fpExtended )

    (* Do not check DW_AT_start_scope against the context address. For a search
       that has no location at all (e.g. a breakpoint set by name before the
       target runs). An address of 0 can not be used to mean "no location":
       on some targets 0 is a usable code address. *)
    (* Only match subroutines. Must be honoured INSIDE the per-unit search:
       the scan stops at the first entry with a matching name, so filtering the
       result can not recover a procedure the search already passed. Also
       suppresses matching the unit name itself. *)
    TFindExportedSymbolsFlag = ( fsfIgnoreEnumVals , fsfMatchUnitName , fsfNoAddressCheck , fsfOnlySubroutines )
    TFindExportedSymbolsFlags = set of TFindExportedSymbolsFlag

    (* Which namespaces a by-name procedure search may look in.
     A set containing NO namespace member means ALL namespaces. psfIgnoreCase
     is not a namespace and is never implied: case-insensitivity is opt-in.
     The order of the search is fixed - debug info readable names, then debug
     info linker names (not parsed yet), then the link tables. A caller that
     needs a particular order makes one call per namespace. *)
    // readable, source level names out of the debug info
    // the linker symbol tables; what is searched today
    TFpProcSearchFlag = ( psfDwarfName , psfLinkTableSym , psfIgnoreCase )
    TFpProcSearchFlags = set of TFpProcSearchFlag

    TDbgInfo = class
    TFpDbgSimpleLocationContext = class

    { TFpValue }

    TFpValue = class ( TRefCountedObject ):
        private
        FEvalFlags : set of ( efSizeDone , efSizeUnavail )
        FFlags : TFpValueFlags
        FLastError : TFpError
        FSize : TFpDbgValueSize
        FName : String
        procedure SetAsString ( AStartIndex , ALen : Int64 ; AValue : AnsiString )
        protected
        procedure SetName ( AValue : String ); virtual;
        function GetName : String; virtual;
        function GetKind : TDbgSymbolKind; virtual;
        function GetFieldFlags : TFpValueFieldFlags; virtual;
        function GetAsBool : Boolean; virtual;
        function GetAsCardinal : QWord; virtual;
        function GetAsInteger : Int64; virtual;
        function GetAsString : AnsiString; virtual;
        function GetAsWideString : WideString; virtual;
        function GetAsSingle : Single; virtual;
        function GetAsDouble : Double; virtual;
        function GetAsExtended : TDbgExtended; virtual;
        function GetFloatPrecission : TFpFloatPrecission; virtual;
        function GetAsFloat : Extended; virtual; deprecated;
        procedure SetAsCardinal ( AValue : QWord ); virtual;
        procedure SetAsInteger ( AValue : Int64 ); virtual;
        procedure SetAsBool ( AValue : Boolean ); virtual;
        procedure SetAsString ( AValue : AnsiString ); virtual;
        function GetAddress : TFpDbgMemLocation; virtual;
        function DoGetSize ( out ASize : TFpDbgValueSize ) : Boolean; virtual;
        function GetDataAddress : TFpDbgMemLocation; virtual;
        function GetDerefAddress : TFpDbgMemLocation; virtual;
        function GetEntryPCAddress : TFpDbgMemLocation; virtual;
        function GetDataSize : TFpDbgValueSize; virtual;
        function GetHasBounds : Boolean; virtual;
        function GetOrdHighBound : Int64; virtual;
        function GetOrdLowBound : Int64; virtual;
        function GetMember ( {%H-} AIndex : Int64 ) : TFpValue; virtual;
        function GetMemberByName ( const AIndex : String ) : TFpValue; virtual;
        function GetMemberCount : Integer; virtual;
        function GetIndexType ( {%H-} AIndex : Integer ) : TFpSymbol; virtual;
        function GetIndexTypeCount : Integer; virtual;
        function GetMemberCountEx ( const AIndex : array of Int64 ) : Integer; virtual;
        function GetMemberEx ( const AIndex : Array of Int64 ) : TFpValue; virtual;
        function GetDbgSymbol : TFpSymbol; virtual;
        function GetTypeInfo : TFpSymbol; virtual;
        function GetParentTypeInfo : TFpSymbol; virtual;
        function GetLastError : TFpError; virtual;
        public
        constructor Create
        property RefCount
        // keeps lastmember and structureninfo
        procedure Reset; virtual;
        (* AsString[AStartIndex, ALen: Int64]
       - AStartIndex is 1-based
       - AIgnoreBounds may not be supported by all data types
       - If AStartIndex/ALen are out of bounds then
         - Result will be false / LastError will NOT be set
         - SubStr will contain any part that was in bounds
       - If Result is false, AND LastError is set: no data was retrieved
    *)
        function GetSize ( out ASize : TFpDbgValueSize ) : Boolean; inline;
        function GetSubString ( AStartIndex , ALen : Int64 ; out ASubStr : AnsiString ; AIgnoreBounds : Boolean = False ) : Boolean; virtual;
        // Kind: determines which types of value are available
        function GetSubWideString ( AStartIndex , ALen : Int64 ; out ASubStr : WideString ; AIgnoreBounds : Boolean = False ) : Boolean; virtual;
        property Name : String read GetName write SetName
        property Kind : TDbgSymbolKind read GetKind
        property Flags : TFpValueFlags read FFlags write FFlags
        property FieldFlags : TFpValueFieldFlags read GetFieldFlags

        property AsInteger : Int64 read GetAsInteger write SetAsInteger
        property AsCardinal : QWord read GetAsCardinal write SetAsCardinal
        property AsBool : Boolean read GetAsBool write SetAsBool
        property AsString : AnsiString read GetAsString write SetAsString
        property AsWideString : WideString read GetAsWideString
        property AsSingle : Single read GetAsSingle
        property AsDouble : Double read GetAsDouble
        property AsExtended : TDbgExtended read GetAsExtended
        property FloatPrecission : TFpFloatPrecission read GetFloatPrecission
        property AsFloat : Extended read GetAsFloat
        deprecated

        (* * Address/Size
         Address of the variable (as returned by the "@" address of operator
       * DataAddress/DataSize
         Address of Data, if avail and diff from Address (e.g. String, TObject, DynArray, ..., BUT NOT record)
         Otherwise same as Address/Size
         For pointers, this is the same as Address (Not DerefAddress)
    *)
        property Address : TFpDbgMemLocation read GetAddress
        property DataAddress : TFpDbgMemLocation read GetDataAddress
        //
        property DerefAddress : TFpDbgMemLocation read GetDerefAddress
        //
        property EntryPCAddress : TFpDbgMemLocation read GetEntryPCAddress
        property DataSize : TFpDbgValueSize read GetDataSize

        property HasBounds : Boolean read GetHasBounds
        property OrdLowBound : Int64 read GetOrdLowBound
        // need typecast for QuadWord
        property OrdHighBound : Int64 read GetOrdHighBound
        // need typecast for QuadWord
        // memdump
        public
        // only if Symbol is a type
        function GetTypeCastedValue ( ADataVal : TFpValue ) : TFpValue; virtual;
        function GetInstanceClassName ( out AClassName ; AParentClassIndex : integer = 0 ) : boolean; virtual;
        function GetInstanceClassName ( AClassName : PString ; AUnitName : PString = nil ; AParentClassIndex : integer = 0 ) : boolean; virtual;
        // base class? Or Member includes member from base
        (* Member:
       * skClass, skStructure:
           stType: it excludes BaseClass (TODO: decide?)
           stValue: includes
       * skSet
           stType: all members
           stValue: only members set in value (Only impremented for DbgSymbolValue)
       * skArray: (differs from TFpSymbol)
         The values. The type of each Index-dimension is avail via IndexType
       * skPointer: deref the pointer, with index (0 = normal deref)
       NOTE: Values returned by Member/MemberByName are volatile.
             They maybe released or changed when Member is called again.
             To keep a returned Value a reference can be added (AddReference)
    *)
        function GetFpcRefCount ( out ARefCount : Int64 ) : Boolean; virtual;
        property MemberCount : Integer read GetMemberCount
        property Member [ AIndex : Int64 ] : TFpValue read GetMember
        property MemberByName [ AIndex : String ] : TFpValue read GetMemberByName
        // Includes inheritance
        property MemberCountEx [ const AIndex : array of Int64 ] : Integer read GetMemberCountEx
        property MemberEx [ const AIndex : array of Int64 ] : TFpValue read GetMemberEx
        //  For Arrays (TODO pointers) only, the values stored in the array
        property IndexTypeCount : Integer read GetIndexTypeCount
        property IndexType [ AIndex : Integer ] : TFpSymbol read GetIndexType

        (* DbgSymbol: The TFpSymbol from which this value came, maybe nil.
                  Maybe a stType, then there is no Value *)
        property DbgSymbol : TFpSymbol read GetDbgSymbol
        property TypeInfo : TFpSymbol read GetTypeInfo
        property ParentTypeInfo : TFpSymbol read GetParentTypeInfo
        // For members, the class in which this member is declared

        property LastError : TFpError read GetLastError
        procedure SetLastError ( ALastError : TFpError )
        procedure ResetError

    { TFpValueList }

    TFpValueListIntf = interface:
        [ '{BA5A7076-9854-4B33-83AD-D14041EA27F8}' ] function GetItems ( AnIndex : Integer ) : TFpValue
        function Count : Integer
        property Items [ AnIndex : Integer ] : TFpValue read GetItems
        default

    TFpValueList = class ( specialize TFPGList < TFpValue > , TFpValueListIntf ):
        protected
        function GetItems ( AnIndex : Integer ) : TFpValue
        public
        function Count : integer
        property Items [ AnIndex : Integer ] : TFpValue read GetItems
        default

    { TFpValueConstWithType }

    TFpValueConstWithType = class ( TFpValue ):
        private
        FType : TFpSymbol
        FValAddress : TFpDbgMemLocation
        protected
        function GetTypeInfo : TFpSymbol; override;
        function GetFieldFlags : TFpValueFieldFlags; override;
        function GetAddress : TFpDbgMemLocation; override;
        public
        destructor Destroy; override;
        procedure SetTypeName ( AName : String )
        procedure SetType ( AType : TFpSymbol )
        procedure SetAddress ( AnAddress : TFpDbgMemLocation )

    { TFpValueConstError }

    TFpValueConstError = class ( TFpValue ):
        private
        FError : TFpError
        protected
        function GetLastError : TFpError; override;
        function GetKind : TDbgSymbolKind; override;
        public
        constructor Create ( AnError : TFpError )

    { TFpValueConstNumber }

    TFpValueConstNumber = class ( TFpValueConstWithType ):
        private
        FValue : QWord
        FSigned : Boolean
        protected
        property Value : QWord read FValue write FValue
        property Signed : Boolean read FSigned write FSigned
        function GetKind : TDbgSymbolKind; override;
        function GetFieldFlags : TFpValueFieldFlags; override;
        function GetAsCardinal : QWord; override;
        function GetAsInteger : Int64; override;
        function GetAsExtended : TDbgExtended; override;
        public
        constructor Create ( AValue : QWord ; ASigned : Boolean = True )

    { TFpValueRegister }

    TFpValueRegister = class ( TFpValueConstNumber ):
        private
        FRegNum : integer
        // DwarfIdx
        FValSize : integer
        FContext : TFpDbgSimpleLocationContext
        protected
        function DoGetSize ( out ASize : TFpDbgValueSize ) : Boolean; override;
        procedure SetAsInteger ( AValue : Int64 ); override;
        procedure SetAsCardinal ( AValue : QWord ); override;
        public
        constructor Create ( AValue : QWord ; ASize : integer ; ARegNum : integer ; ASigned : Boolean = True ; AContext : TFpDbgSimpleLocationContext = nil )

    { TFpValueConstChar }

    // skChar / Not for strings
    TFpValueConstChar = class ( TFpValueConstWithType ):
        private
        FValue : String
        protected
        property Value : String read FValue write FValue
        function GetKind : TDbgSymbolKind; override;
        function GetFieldFlags : TFpValueFieldFlags; override;
        function GetAsString : AnsiString; override;
        function GetAsWideString : WideString; override;
        function GetAsCardinal : QWord; override;
        function DoGetSize ( out ASize : TFpDbgValueSize ) : Boolean; override;
        public
        constructor Create ( const AValue : Char )

    { TFpValueConstWideChar }

    // skChar / Not for strings
    TFpValueConstWideChar = class ( TFpValueConstWithType ):
        private
        FValue : WideChar
        function GetValue : String
        procedure SetValue ( AValue : String )
        protected
        property Value : String read GetValue write SetValue
        function GetKind : TDbgSymbolKind; override;
        function GetFieldFlags : TFpValueFieldFlags; override;
        function GetAsString : AnsiString; override;
        function GetAsWideString : WideString; override;
        function GetAsCardinal : QWord; override;
        function DoGetSize ( out ASize : TFpDbgValueSize ) : Boolean; override;
        public
        constructor Create ( const AValue : WideChar )

    { TFpValueConstString }

    // skString
    TFpValueConstString = class ( TFpValueConstWithType ):
        private
        FValue : String
        protected
        property Value : String read FValue write FValue
        function GetKind : TDbgSymbolKind; override;
        function GetFieldFlags : TFpValueFieldFlags; override;
        function GetAsString : AnsiString; override;
        function GetAsWideString : WideString; override;
        function GetMemberCount : Integer; override;
        public
        constructor Create ( const AValue : AnsiString )

    { TFpValueConstFloat }

    TFpValueConstFloat = class ( TFpValueConstWithType ):
        private
        FValue : TDbgExtended
        protected
        property Value : TDbgExtended read FValue write FValue
        function GetKind : TDbgSymbolKind; override;
        function GetFieldFlags : TFpValueFieldFlags; override;
        function GetAsExtended : TDbgExtended; override;
        public
        constructor Create ( AValue : TDbgExtended )

    { TFpValueConstBool}

    TFpValueConstBool = class ( TFpValueConstWithType ):
        private
        FValue : Boolean
        protected
        property Value : Boolean read FValue write FValue
        function GetKind : TDbgSymbolKind; override;
        function GetFieldFlags : TFpValueFieldFlags; override;
        function GetAsBool : Boolean; override;
        function GetAsCardinal : QWord; override;
        public
        constructor Create ( AValue : Boolean )

    { TFpValueConstAddress }

    TFpValueConstAddress = class ( TFpValueConstWithType ):
        private
        FAddress : TFpDbgMemLocation
        protected
        property Address : TFpDbgMemLocation read FAddress write FAddress
        // skAddress
        function GetKind : TDbgSymbolKind; override;
        function GetFieldFlags : TFpValueFieldFlags; override;
        function GetAddress : TFpDbgMemLocation; override;
        public
        constructor Create ( const AnAddress : TFpDbgMemLocation )

    { TFpValueTypeDefinition }

    TFpValueTypeDefinition = class ( TFpValue ):
        private
        FSymbol : TFpSymbol
        // stType
        protected
        function GetKind : TDbgSymbolKind; override;
        function GetDbgSymbol : TFpSymbol; override;
        public
        constructor Create ( ASymbol : TFpSymbol )
        // Only for stType
        destructor Destroy; override;

    { TFpValueConstEnumValue }

    TFpValueConstEnumValue = class ( TFpValueConstWithType ):
        private
        FEnumName : String
        FEnumVal : QWord
        FHasVal : Boolean
        protected
        function GetFieldFlags : TFpValueFieldFlags; override;
        function GetKind : TDbgSymbolKind; override;
        function GetAsString : AnsiString; override;
        function GetAsCardinal : QWord; override;
        function GetAsInteger : Int64; override;
        public
        constructor Create ( AName : String ); overload;
        constructor Create ( AName : String ; AVal : QWord ); overload;

    { TFpValueConstSet }

    TFpValueConstSet = class ( TFpValueConstWithType ):
        private
        FList : TRefCntObjList
        protected
        function GetFieldFlags : TFpValueFieldFlags; override;
        function GetKind : TDbgSymbolKind; override;
        function GetMember ( AIndex : Int64 ) : TFpValue; override;
        function GetMemberCount : Integer; override;
        public
        constructor Create
        destructor Destroy; override;
        procedure AddVal ( AVal : TFpValue )

    { TFpValueConstStruct }

    TFpValueConstStruct = class ( TFpValueConstWithType ):
        private
        FList : TRefCntObjList
        protected
        function GetKind : TDbgSymbolKind; override;
        function GetMember ( AIndex : Int64 ) : TFpValue; override;
        function GetMemberByName ( const AnIndex : String ) : TFpValue; override;
        function GetMemberCount : Integer; override;
        protected
        public
        destructor Destroy; override;
        procedure AddMember ( AName : String ; AMember : TFpValue )

    TFpDbgSymbolScope = class

    { TFpSymbol }

    TFpSymbol = class ( TRefCountedObject ):
        private
        FEvaluatedFields : TFpSymbolFields
        // Cached fields
        FName : String
        FKind : TDbgSymbolKind
        FSymbolType : TDbgSymbolType
        FAddress : TFpDbgMemLocation
        FTypeInfo : TFpSymbol
        FMemberVisibility : TDbgSymbolMemberVisibility
        // Todo: not cached

        function GetSymbolType : TDbgSymbolType; inline;
        function GetKind : TDbgSymbolKind; inline;
        function GetName : String; inline;
        function GetAddress : TFpDbgMemLocation; inline;
        function GetTypeInfo : TFpSymbol; inline;
        function GetMemberVisibility : TDbgSymbolMemberVisibility; inline;
        protected
        procedure SetLastError ( AValueObj : TFpValue ; ALastError : TFpError ); inline;
        // NOT cached fields
        function HasError ( AValueObj : TFpValue ) : Boolean; inline;
        function GetChild ( {%H-} AIndex : Integer ) : TFpSymbol; virtual;
        function GetColumn : Cardinal; virtual;
        function GetFile : String; virtual;
        function GetFlags : TDbgSymbolFlags; virtual;
        function GetLine : Cardinal; virtual;
        function GetLineEndAddress : TDBGPtr; virtual;
        function GetLineStartAddress : TDBGPtr; virtual;
        function GetParent : TFpSymbol; virtual;
        function GetValueObject : TFpValue; virtual;
        function GetHasOrdinalValue : Boolean; virtual;
        function GetOrdinalValue : Int64; virtual;
        function GetNestedSymbol ( {%H-} AIndex : Int64 ) : TFpSymbol; virtual;
        function GetNestedSymbolByName ( const AIndex : String ) : TFpSymbol; virtual;
        function GetNestedSymbolCount : Integer; virtual;
        protected
        property EvaluatedFields : TFpSymbolFields read FEvaluatedFields write FEvaluatedFields
        // Cached fields
        procedure SetName ( const AValue : String ); inline;
        procedure SetKind ( AValue : TDbgSymbolKind ); inline;
        procedure SetSymbolType ( AValue : TDbgSymbolType ); inline;
        procedure SetAddress ( const AValue : TFpDbgMemLocation ); inline;
        procedure SetTypeInfo ( ASymbol : TFpSymbol ); inline;
        procedure SetMemberVisibility ( AValue : TDbgSymbolMemberVisibility ); inline;
        function GetInternalTypeInfo : TFpSymbol; virtual;
        procedure KindNeeded; virtual;
        procedure NameNeeded; virtual;
        procedure SymbolTypeNeeded; virtual;
        procedure AddressNeeded; virtual;
        function DoReadSize ( const AValueObj : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean; virtual;
        procedure TypeInfoNeeded; virtual;
        //procedure Needed; virtual;
        procedure MemberVisibilityNeeded; virtual;
        public
        constructor Create ( const AName : String )
        constructor Create ( const AName : String ; AKind : TDbgSymbolKind ; const AAddress : TFpDbgMemLocation )
        // Basic info
        destructor Destroy; override;
        property Name : String read GetName
        property SymbolType : TDbgSymbolType read GetSymbolType
        property Kind : TDbgSymbolKind read GetKind
        // Memory; Size is also part of type (byte vs word vs ...)
        property Address : TFpDbgMemLocation read GetAddress
        // used by Proc/func
        // ReadSize: Return False means no value available, and an error may or may not have occurred
        // TypeInfo used by
        // stValue (Variable): Type
        // stType: Pointer: type pointed to / Array: Element Type / Func: Result / Class: itheritance
        function ReadSize ( const AValueObj : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean; inline;
        property TypeInfo : TFpSymbol read GetTypeInfo
        property InternalTypeInfo : TFpSymbol read GetInternalTypeInfo
        // Not modified by any dwarf modifier
        // Location
        property FileName : String read GetFile
        property Line : Cardinal read GetLine
        property LineStartAddress : TDBGPtr read GetLineStartAddress
        property LineEndAddress : TDBGPtr read GetLineEndAddress
        property Column : Cardinal read GetColumn
        // Methods for structures (record / class / enum)
        //         array: each member represents an index (enum or subrange) and has low/high bounds
        property MemberVisibility : TDbgSymbolMemberVisibility read GetMemberVisibility
        property NestedSymbolCount : Integer read GetNestedSymbolCount
        (* Member:
       * skClass, skStructure:
           stType: it excludes BaseClass (TODO: decide?)
           includes
       * skSet
           stType: all members
           stValue: only members set in value (Only impremented for DbgSymbolValue)
       * skArray:
         The type of each Index-dimension
         The count is the amount of dimensions
       NOTE: Values returned by Member/MemberByName are volatile.
             They maybe released or changed when Member is called again.
             To keep a returned Value a reference can be added (AddReference)
    *)
        property NestedSymbol [ AIndex : Int64 ] : TFpSymbol read GetNestedSymbol
        property NestedSymbolByName [ AIndex : String ] : TFpSymbol read GetNestedSymbolByName
        // Includes inheritance
        //
        property Flags : TDbgSymbolFlags read GetFlags
        property Parent : TFpSymbol read GetParent
        deprecated
        // for Subranges  // Type-Symbols only?
        // TODO: flag bounds as cardinal if needed
        function GetInstanceClassName ( AValueObj : TFpValue ; AClassName , AUnitName : PString ; AParentClassIndex : integer = 0 ) : boolean; virtual;
        function GetValueBounds ( AValueObj : TFpValue ; out ALowBound , AHighBound : Int64 ) : Boolean; virtual;
        function GetValueLowBound ( AValueObj : TFpValue ; out ALowBound : Int64 ) : Boolean; virtual;
        // VALUE
        function GetValueHighBound ( AValueObj : TFpValue ; out AHighBound : Int64 ) : Boolean; virtual;
        property Value : TFpValue read GetValueObject
        //deprecated 'rename / create';
        property HasOrdinalValue : Boolean read GetHasOrdinalValue
        property OrdinalValue : Int64 read GetOrdinalValue
        //deprecated 'xxxx'; // need typecast for QuadWord

        // TypeCastValue| only fon stType symbols, may return nil
        // Returns a reference to caller / caller must release
        function TypeCastValue ( {%H-} AValue : TFpValue ) : TFpValue; virtual;
        function CreateSymbolScope ( ALocationContext : TFpDbgSimpleLocationContext ) : TFpDbgSymbolScope; virtual;
        function IsEqual ( AnOther : TFpSymbol ) : Boolean; virtual;

    TFpSymbolArray = array of TFpSymbol

    { TFpValueConstArray }

    TFpValueConstArray = class ( TFpValue ):
        private
        type
            TFpValueConstArrayLowBound = class ( TFpSymbol ):
                private
                FLowBound : Integer
                public
                function GetValueLowBound ( AValueObj : TFpValue ; out ALowBound : Int64 ) : Boolean; override;
        private
        // lowbound will be substracted from any index to GetMember
        FLowBoundSym : TFpValueConstArrayLowBound
        // symbol with GetValueLowBound // highbnd?
        protected
        function GetKind : TDbgSymbolKind; override;
        function GetFieldFlags : TFpValueFieldFlags; override;
        //function GetMember(AIndex: Int64): TFpValue; override;
        //function GetMemberCount: Integer; override;
        function GetTypeInfo : TFpSymbol; override;
        function GetIndexType ( AIndex : Integer ) : TFpSymbol; override;
        function GetIndexTypeCount : Integer; override;
        public
        constructor Create ( ALowBound : Integer )
        destructor Destroy; override;

    { TFpSymbolForwarder }

    TFpSymbolForwarder = class ( TFpSymbol ):
        private
        FForwardToSymbol : TFpSymbol
        protected
        procedure SetForwardToSymbol ( AValue : TFpSymbol ); inline;
        procedure ForwardToSymbolNeeded; virtual;
        function GetForwardToSymbol : TFpSymbol; inline;
        function HasForwardToSymbol : Boolean; inline;
        protected
        procedure KindNeeded; override;
        procedure NameNeeded; override;
        procedure SymbolTypeNeeded; override;
        function DoReadSize ( const AValueObj : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean; override;
        procedure TypeInfoNeeded; override;
        procedure MemberVisibilityNeeded; override;
        function GetFlags : TDbgSymbolFlags; override;
        function GetValueObject : TFpValue; override;
        function GetHasOrdinalValue : Boolean; override;
        function GetOrdinalValue : Int64; override;
        function GetNestedSymbol ( AIndex : Int64 ) : TFpSymbol; override;
        function GetNestedSymbolByName ( const AIndex : String ) : TFpSymbol; override;
        function GetNestedSymbolCount : Integer; override;
        public
        function GetInstanceClassName ( AValueObj : TFpValue ; AClassName , AUnitName : PString ; AParentClassIndex : integer = 0 ) : boolean; override;
        function GetValueBounds ( AValueObj : TFpValue ; out ALowBound , AHighBound : Int64 ) : Boolean; override;
        function GetValueLowBound ( AValueObj : TFpValue ; out ALowBound : Int64 ) : Boolean; override;
        function GetValueHighBound ( AValueObj : TFpValue ; out AHighBound : Int64 ) : Boolean; override;
        function IsEqual ( AnOther : TFpSymbol ) : Boolean; override;

    { TFpDbgSymbolScope }

    TFpDbgSymbolScope = class ( TRefCountedObject ):
        private
        FLocationContext : TFpDbgSimpleLocationContext
        protected
        function GetSymbolAtAddress : TFpSymbol; virtual;
        function GetProcedureAtAddress : TFpValue; virtual;
        function GetMemManager : TFpDbgMemManager; virtual;
        function GetMemModel : TFpDbgMemModel; virtual;
        function GetSizeOfAddress : Integer; virtual;
        public
        constructor Create ( ALocationContext : TFpDbgSimpleLocationContext )
        destructor Destroy; override;
        property SymbolAtAddress : TFpSymbol read GetSymbolAtAddress
        property ProcedureAtAddress : TFpValue read GetProcedureAtAddress
        // search this, and all parent context
        function FindSymbol ( const {%H-} AName : String ; const OnlyUnitName : String = '' ; AFindFlags : TFindExportedSymbolsFlags = [ ] ) : TFpValue; virtual;
        property MemManager : TFpDbgMemManager read GetMemManager
        property MemModel : TFpDbgMemModel read GetMemModel
        property SizeOfAddress : Integer read GetSizeOfAddress
        property LocationContext : TFpDbgSimpleLocationContext read FLocationContext

    { TFpDbgSimpleLocationContext }

    TFpDbgSimpleLocationContext = class ( TFpDbgLocationContext ):
        private
        FMemManager : TFpDbgMemManager
        FMemModel : TFpDbgMemModel
        FAddress : TDbgPtr
        FSymbolTableInfo : TDbgInfo
        FThreadId : Integer
        FStackFrame : Integer
        FSizeOfAddr : Integer
        protected
        function GetMemManager : TFpDbgMemManager; override;
        function GetMemModel : TFpDbgMemModel; override;
        function GetAddress : TDbgPtr; override;
        function GetThreadId : Integer; override;
        function GetStackFrame : Integer; override;
        function GetSizeOfAddress : Integer; override;
        public
        constructor Create ( AMemManager : TFpDbgMemManager ; AnAddress : TDbgPtr ; AnSizeOfAddr , AThreadId : Integer ; AStackFrame : Integer )
        property SymbolTableInfo : TDbgInfo read FSymbolTableInfo write FSymbolTableInfo

    { TFpDbgCallMemReader }

    // This is basically a wrapper on another TFpDbgMemReaderBase. But with the
    // possibility to override the value of some registers.
    // It is used to evaluate function-results.
    TFpDbgCallMemReader = class ( TFpDbgMemReaderBase ):
        private
        type
            TRegisterValue = record:
                IsSet : boolean
                Value : TDBGPtr
        private
        FRegisterCache : array of TRegisterValue
        FBaseMemReader : TFpDbgMemReaderBase
        public
        constructor Create ( ABaseMemReader : TFpDbgMemReaderBase )
        function ReadMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ) : Boolean; override;
        function ReadMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ; out ABytesRead : Cardinal ) : Boolean; override;
        function ReadMemoryEx ( AnAddress , AnAddressSpace : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ) : Boolean; override;
        function WriteMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ; ASource : Pointer ) : Boolean; override; overload;
        function ReadRegister ( ARegNum : Cardinal ; out AValue : TDbgPtr ; AContext : TFpDbgLocationContext ) : Boolean; override;
        function WriteRegister ( ARegNum : Cardinal ; const AValue : TDbgPtr ; AContext : TFpDbgLocationContext ) : Boolean; override;
        function RegisterSize ( ARegNum : Cardinal ) : Integer; override;
        function RegisterNumber ( ARegName : String ; out ARegNum : Cardinal ) : Boolean; override;
        function GetRegister ( const ARegNum : Cardinal ; AContext : TFpDbgLocationContext ) : TDbgRegisterValue; override;
        procedure SetRegisterValue ( ARegNum : Cardinal ; AValue : TDbgPtr )

    { TFpDbgInfoAbstractCallContext }

    // This class is used to represent the context, just after the debugger made
    // the debugee call some function.
    // The special addition to make this work is that it is possible to set a
    // register-value by calling SetRegisterValue. Further this class is an empty
    // wrapper.

    { TFpDbgAbstractCallContext }

    TFpDbgAbstractCallContext = class ( TFpDbgSimpleLocationContext ):
        private
        FBaseContext : TFpDbgLocationContext
        FMemReader : TFpDbgCallMemReader
        FIsValid : Boolean
        FMessage : string
        public
        constructor Create ( const ABaseContext : TFpDbgLocationContext ; AMemReader : TFpDbgMemReaderBase ; AMemModel : TFpDbgMemModel ; AMemConverter : TFpDbgMemConvertor )
        destructor Destroy; override;
        procedure SetRegisterValue ( ARegNum : Cardinal ; AValue : TDbgPtr )
        procedure SetError ( const Message : string )
        property IsValid : Boolean read FIsValid
        property Message : string read FMessage

    { TDbgInfo }
    TGetLineAddrFindSibling = ( fsNone , fsBefore , fsNext , fsNextFunc , fsNextFuncLazy )

    TDbgInfo = class ( TObject ):
        private
        FHasInfo : Boolean
        FMemManager : TFpDbgMemManager
        FMemModel : TFpDbgMemModel
        protected
        FTargetInfo : TTargetDescriptor
        procedure SetHasInfo
        public
        (* Context should be searched by Thread, and StackFrame. The Address can be
       derived from this.
       However a different Address may be froced.
       TODO: for now address may be needed, as stack decoding is not done yet
    *)
        constructor Create ( {%H-} ALoaderList : TDbgImageLoaderList ; AMemManager : TFpDbgMemManager ; AMemModel : TFpDbgMemModel ); virtual;
        function FindSymbolScope ( ALocationContext : TFpDbgSimpleLocationContext ; {%H-} AAddress : TDbgPtr = 0 ) : TFpDbgSymbolScope; virtual;
        function FindProcSymbol ( AAddress : TDbgPtr ) : TFpSymbol; virtual; overload;
        (* Each TDbgInfo IS one namespace and answers only for its own: a caller
       may pass the full set and let each instance decide. *)
        function FindProcSymbol ( const AName : String ; AIgnoreCase : Boolean = False ) : TFpSymbol; overload; deprecated 'use FindNamedProcSymbol';
        function FindNamedProcSymbol ( const {%H-} AName : String ; {%H-} AFlags : TFpProcSearchFlags = [ ] ) : TFpSymbol; virtual;
        function FindLineInfo ( AAddress : TDbgPtr ) : TFpSymbol; virtual;
        function FindProcStartEndPC ( const AAddress : TDbgPtr ; out AStartPC , AEndPC : TDBGPtr ) : boolean; virtual;
        property HasInfo : Boolean read FHasInfo
        //property MemManager: TFpDbgMemReaderBase read GetMemManager write SetMemManager;
        function GetLineAddresses ( const AFileName : String ; ALine : Cardinal ; var AResultList : TDBGPtrArray ; AFindSibling : TGetLineAddrFindSibling = fsNone ; AFoundLine : PInteger = nil ; AFoundFilename : PBoolean = nil ; AMaxSiblingDistance : integer = 0 ) : Boolean; virtual;
        property TargetInfo : TTargetDescriptor read FTargetInfo write FTargetInfo
        property MemManager : TFpDbgMemManager read FMemManager
        property MemModel : TFpDbgMemModel read FMemModel

(* True if AFlags asks for ANameSpace, either by naming it or by naming no
   namespace at all. *)
function dbgs ( ADbgSymbolKind : TDbgSymbolKind ) : String; overload;
function ProcSearchIncludes ( AFlags : TFpProcSearchFlags ; ANameSpace : TFpProcSearchFlag ) : Boolean; inline;
implementation

var
    FPDBG_FUNCCALL : PLazLoggerLogGroup

function ProcSearchIncludes ( AFlags : TFpProcSearchFlags ; ANameSpace : TFpProcSearchFlag ) : Boolean:
    const
        FpProcSearchNameSpaces = [ psfDwarfName , psfLinkTableSym ]
        // The namespace members of TFpProcSearchFlag. None is treated as all
    Result := ( ANameSpace in AFlags ) or ( AFlags * FpProcSearchNameSpaces = [ ] )

function dbgs ( ADbgSymbolKind : TDbgSymbolKind ) : String:
    Result := ''
    WriteStr ( Result , ADbgSymbolKind )

{ TFpDbgCallMemReader }

constructor TFpDbgCallMemReader . Create ( ABaseMemReader : TFpDbgMemReaderBase ):
    FBaseMemReader := ABaseMemReader

function TFpDbgCallMemReader . ReadMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ) : Boolean:
    Result := FBaseMemReader . ReadMemory ( AnAddress , ASize , ADest )

function TFpDbgCallMemReader . ReadMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ; out ABytesRead : Cardinal ) : Boolean:
    Result := FBaseMemReader . ReadMemory ( AnAddress , ASize , ADest , ABytesRead )

function TFpDbgCallMemReader . ReadMemoryEx ( AnAddress , AnAddressSpace : TDbgPtr ; ASize : Cardinal ; ADest : Pointer ) : Boolean:
    Result := FBaseMemReader . ReadMemoryEx ( AnAddress , AnAddressSpace , ASize , ADest )

function TFpDbgCallMemReader . WriteMemory ( AnAddress : TDbgPtr ; ASize : Cardinal ; ASource : Pointer ) : Boolean:
    Result := FBaseMemReader . WriteMemory ( AnAddress , ASize , ASource )

function TFpDbgCallMemReader . ReadRegister ( ARegNum : Cardinal ; out AValue : TDbgPtr ; AContext : TFpDbgLocationContext ) : Boolean:
    if ( ARegNum < Length ( FRegisterCache ) ) and ( FRegisterCache [ ARegNum ] . IsSet ) then:
        AValue := FRegisterCache [ ARegNum ] . Value
        Result := True
    else:
        Result := FBaseMemReader . ReadRegister ( ARegNum , AValue , AContext )

function TFpDbgCallMemReader . RegisterSize ( ARegNum : Cardinal ) : Integer:
    Result := FBaseMemReader . RegisterSize ( ARegNum )

procedure TFpDbgCallMemReader . SetRegisterValue ( ARegNum : Cardinal ; AValue : TDbgPtr ):
    var
        OldSize , i : Integer
    if High ( FRegisterCache ) < ARegNum then:
        OldSize := Length ( FRegisterCache )
        SetLength ( FRegisterCache , ARegNum + 1 )
        for i := OldSize to High ( FRegisterCache ) do:
            FRegisterCache [ i ] . IsSet := False
    FRegisterCache [ ARegNum ] . IsSet := True
    FRegisterCache [ ARegNum ] . Value := AValue

function TFpDbgCallMemReader . WriteRegister ( ARegNum : Cardinal ; const AValue : TDbgPtr ; AContext : TFpDbgLocationContext ) : Boolean:
    Result := FBaseMemReader . WriteRegister ( ARegNum , AValue , AContext )

function TFpDbgCallMemReader . RegisterNumber ( ARegName : String ; out ARegNum : Cardinal ) : Boolean:
    Result := FBaseMemReader . RegisterNumber ( ARegName , ARegNum )

function TFpDbgCallMemReader . GetRegister ( const ARegNum : Cardinal ; AContext : TFpDbgLocationContext ) : TDbgRegisterValue:
    raise Exception . Create ( '' )
    Result := FBaseMemReader . GetRegister ( ARegNum , AContext )

constructor TFpDbgAbstractCallContext . Create ( const ABaseContext : TFpDbgLocationContext ; AMemReader : TFpDbgMemReaderBase ; AMemModel : TFpDbgMemModel ; AMemConverter : TFpDbgMemConvertor ):
    FBaseContext := ABaseContext
    FBaseContext . AddReference

    FMemReader := TFpDbgCallMemReader . Create ( AMemReader )
    FIsValid := True

    Inherited Create ( TFpDbgMemManager . Create ( FMemReader , AMemConverter , AMemModel ) , FBaseContext . Address , FBaseContext . SizeOfAddress , FBaseContext . ThreadId , FBaseContext . StackFrame )

destructor TFpDbgAbstractCallContext . Destroy:
    FMemManager . Free
    FMemReader . Free
    FBaseContext . ReleaseReference
    inherited Destroy

procedure TFpDbgAbstractCallContext . SetRegisterValue ( ARegNum : Cardinal ; AValue : TDbgPtr ):
    FMemReader . SetRegisterValue ( ARegNum , AValue )

procedure TFpDbgAbstractCallContext . SetError ( const Message : string ):
    debugln ( FPDBG_FUNCCALL , [ 'CallRoutine -- !!! Ctx.SetError: ' , Message ] )
    FIsValid := False
    FMessage := Message

{ TFpValueConstString }

function TFpValueConstString . GetKind : TDbgSymbolKind:
    Result := skString

function TFpValueConstString . GetFieldFlags : TFpValueFieldFlags:
    Result := [ svfString ] + inherited GetFieldFlags

function TFpValueConstString . GetAsString : AnsiString:
    Result := Value

function TFpValueConstString . GetAsWideString : WideString:
    Result := GetAsString

function TFpValueConstString . GetMemberCount : Integer:
    Result := Length ( FValue )

constructor TFpValueConstString . Create ( const AValue : AnsiString ):
    inherited Create
    FValue := AValue

{ TFpValueConstChar }

function TFpValueConstChar . GetKind : TDbgSymbolKind:
    Result := skChar

function TFpValueConstChar . GetFieldFlags : TFpValueFieldFlags:
    Result := [ svfString , svfSize ] + inherited GetFieldFlags
    if Length ( FValue ) = 1 then:
        Result := Result + [ svfOrdinal ]

function TFpValueConstChar . GetAsString : AnsiString:
    Result := Value

function TFpValueConstChar . GetAsWideString : WideString:
    Result := GetAsString

function TFpValueConstChar . GetAsCardinal : QWord:
    if Length ( FValue ) = 1 then:
        Result := ord ( FValue [ 1 ] )
    else:
        Result := 0

function TFpValueConstChar . DoGetSize ( out ASize : TFpDbgValueSize ) : Boolean:
    ASize := SizeVal ( 1 )
    Result := True

constructor TFpValueConstChar . Create ( const AValue : Char ):
    inherited Create
    FValue := AValue

{ TFpValueConstWideChar }

function TFpValueConstWideChar . GetValue : String:
    Result := FValue

procedure TFpValueConstWideChar . SetValue ( AValue : String ):
    var
        w : WideString
    w := AValue
    if w <> '' then:
        FValue := w [ 1 ]
    else:
        FValue := #0

function TFpValueConstWideChar . GetKind : TDbgSymbolKind:
    Result := skChar

function TFpValueConstWideChar . GetFieldFlags : TFpValueFieldFlags:
    Result := [ svfWideString , svfSize , svfOrdinal ]
    Result := Result + inherited GetFieldFlags

function TFpValueConstWideChar . GetAsString : AnsiString:
    Result := Value

function TFpValueConstWideChar . GetAsWideString : WideString:
    Result := FValue

function TFpValueConstWideChar . GetAsCardinal : QWord:
    Result := ord ( FValue )

function TFpValueConstWideChar . DoGetSize ( out ASize : TFpDbgValueSize ) : Boolean:
    ASize := SizeVal ( 2 )
    Result := True

constructor TFpValueConstWideChar . Create ( const AValue : WideChar ):
    inherited Create
    FValue := AValue

{ TDbgSymbolValue }

function TFpValue . GetAsString : AnsiString:
    Result := ''

function TFpValue . GetAsWideString : WideString:
    Result := ''

function TFpValue . GetAsSingle : Single:
    Result := GetAsExtended

function TFpValue . GetAsDouble : Double:
    Result := GetAsExtended

function TFpValue . GetAsExtended : TDbgExtended:
    Result := 0

function TFpValue . GetFloatPrecission : TFpFloatPrecission:
    Result := fpDouble

function TFpValue . GetDbgSymbol : TFpSymbol:
    Result := nil

constructor TFpValue . Create:
    inherited Create
    AddReference

function TFpValue . GetTypeCastedValue ( ADataVal : TFpValue ) : TFpValue:
    assert ( False , 'TFpValue.GetTypeCastedValue: False' )
    Result := nil

function TFpValue . GetInstanceClassName ( out AClassName ; AParentClassIndex : integer ) : boolean:
    Result := GetInstanceClassName ( @ AClassName , nil )

function TFpValue . GetInstanceClassName ( AClassName : PString ; AUnitName : PString ; AParentClassIndex : integer ) : boolean:
    var
        ti : TFpSymbol
    ti := TypeInfo
    Result := ti <> nil
    if Result then:
        Result := ti . GetInstanceClassName ( Self , AClassName , AUnitName , AParentClassIndex )

function TFpValue . GetFpcRefCount ( out ARefCount : Int64 ) : Boolean:
    Result := False

procedure TFpValue . ResetError:
    FLastError := NoError

function TFpValue . GetTypeInfo : TFpSymbol:
    if ( DbgSymbol <> nil ) and ( DbgSymbol . SymbolType = stValue ) then:
        Result := DbgSymbol . TypeInfo
    else:
        Result := nil

function TFpValue . GetFieldFlags : TFpValueFieldFlags:
    Result := [ ]

function TFpValue . GetIndexType ( AIndex : Integer ) : TFpSymbol:
    Result := nil

function TFpValue . GetIndexTypeCount : Integer:
    Result := 0

function TFpValue . GetMemberEx ( const AIndex : array of Int64 ) : TFpValue:
    Result := nil

function TFpValue . GetMemberCountEx ( const AIndex : array of Int64 ) : Integer:
    Result := 0

function TFpValue . GetAsFloat : Extended:
    Result := GetAsExtended

function TFpValue . GetParentTypeInfo : TFpSymbol:
    Result := nil

function TFpValue . GetLastError : TFpError:
    Result := FLastError

function TFpValue . GetHasBounds : Boolean:
    Result := False

function TFpValue . GetOrdHighBound : Int64:
    Result := 0

function TFpValue . GetOrdLowBound : Int64:
    Result := 0

function TFpValue . GetEntryPCAddress : TFpDbgMemLocation:
    Result := InvalidLoc

function TFpValue . GetSubString ( AStartIndex , ALen : Int64 ; out ASubStr : AnsiString ; AIgnoreBounds : Boolean ) : Boolean:
    Result := AIgnoreBounds
    ASubStr := ''
    If ( ALen < 1 ) or ( AStartIndex < 1 ) then:
        exit

    ASubStr := AsString
    If ALen = 1 then:
        Result := AStartIndex <= Length ( ASubStr )
        if Result then:
            ASubStr := ASubStr [ AStartIndex ]
        else:
            ASubStr := ''
    else:
        Result := AStartIndex + ALen <= Length ( ASubStr )
        ASubStr := Copy ( ASubStr , AStartIndex , ALen )
    if AIgnoreBounds then:
        Result := True

function TFpValue . GetSubWideString ( AStartIndex , ALen : Int64 ; out ASubStr : WideString ; AIgnoreBounds : Boolean ) : Boolean:
    Result := AIgnoreBounds
    ASubStr := ''
    If ( ALen < 1 ) or ( AStartIndex < 1 ) then:
        exit

    ASubStr := AsWideString
    If ALen = 1 then:
        Result := AStartIndex <= Length ( ASubStr )
        if Result then:
            ASubStr := ASubStr [ AStartIndex ]
        else:
            ASubStr := ''
    else:
        Result := AStartIndex + ALen <= Length ( ASubStr )
        ASubStr := Copy ( ASubStr , AStartIndex , ALen )
    if AIgnoreBounds then:
        Result := True

procedure TFpValue . SetAsString ( AStartIndex , ALen : Int64 ; AValue : AnsiString ):

procedure TFpValue . SetName ( AValue : String ):
    FName := AValue

function TFpValue . GetName : String:
    var
        sym : TFpSymbol
    if FName <> '' then:
        exit ( FName )
    sym := DbgSymbol
    if sym <> nil then:
        Result := sym . Name
    else:
        Result := ''

procedure TFpValue . Reset:
    FEvalFlags := [ ]
    FLastError := NoError

procedure TFpValue . SetLastError ( ALastError : TFpError ):
    if not IsError ( ALastError ) then:
        exit
    FLastError := ALastError

function TFpValue . GetKind : TDbgSymbolKind:
    Result := skNone

function TFpValue . GetMember ( AIndex : Int64 ) : TFpValue:
    Result := nil

function TFpValue . GetMemberByName ( const AIndex : String ) : TFpValue:
    Result := nil

function TFpValue . GetMemberCount : Integer:
    Result := 0

function TFpValue . GetAddress : TFpDbgMemLocation:
    Result := InvalidLoc

function TFpValue . DoGetSize ( out ASize : TFpDbgValueSize ) : Boolean:
    var
        ti : TFpSymbol
    Result := False
    ti := TypeInfo
    if ti = nil then:
        exit

    Result := ti . ReadSize ( Self , ASize )

function TFpValue . GetDataAddress : TFpDbgMemLocation:
    Result := Address

function TFpValue . GetDerefAddress : TFpDbgMemLocation:
    Result := InvalidLoc

function TFpValue . GetDataSize : TFpDbgValueSize:
    if not GetSize ( Result ) then:
        Result := ZeroSize

function TFpValue . GetSize ( out ASize : TFpDbgValueSize ) : Boolean:
    Result := False
    if ( efSizeUnavail in FEvalFlags ) then:
        // If there was an error, then LastError should still be set
        exit

    Result := efSizeDone in FEvalFlags
    if Result then:
        ASize := FSize
        exit

    Result := DoGetSize ( ASize )
    FSize := ASize
    if Result then:
        Include ( FEvalFlags , efSizeDone )
    else:
        Include ( FEvalFlags , efSizeUnavail )

function TFpValue . GetAsBool : Boolean:
    Result := False

function TFpValue . GetAsCardinal : QWord:
    Result := 0

function TFpValue . GetAsInteger : Int64:
    Result := 0

procedure TFpValue . SetAsCardinal ( AValue : QWord ):
    SetLastError ( CreateError ( fpErrChangeVariableNotSupported ) )

procedure TFpValue . SetAsInteger ( AValue : Int64 ):
    SetLastError ( CreateError ( fpErrChangeVariableNotSupported ) )

procedure TFpValue . SetAsBool ( AValue : Boolean ):
    SetLastError ( CreateError ( fpErrChangeVariableNotSupported ) )

procedure TFpValue . SetAsString ( AValue : AnsiString ):
    SetLastError ( CreateError ( fpErrChangeVariableNotSupported ) )

{ TFpValueList }

function TFpValueList . GetItems ( AnIndex : Integer ) : TFpValue:
    Result := inherited Items [ AnIndex ]

function TFpValueList . Count : integer:
    Result := inherited Count

{ TFpValueConstWithType }

function TFpValueConstWithType . GetTypeInfo : TFpSymbol:
    Result := FType

function TFpValueConstWithType . GetFieldFlags : TFpValueFieldFlags:
    Result := [ ]
    if IsValidLoc ( FValAddress ) then:
        Result := [ svfAddress ]

function TFpValueConstWithType . GetAddress : TFpDbgMemLocation:
    Result := InvalidLoc
    if IsInitializedLoc ( FValAddress ) then:
        Result := FValAddress

destructor TFpValueConstWithType . Destroy:
    inherited Destroy
    FType . ReleaseReference

procedure TFpValueConstWithType . SetTypeName ( AName : String ):
    if FType = nil then:
        FType := TFpSymbol . Create ( AName )
    else:
        FType . SetName ( AName )

procedure TFpValueConstWithType . SetType ( AType : TFpSymbol ):
    assert ( FType = nil , 'TFpValueConstWithType.SetType: FType=nil' )
    FType := AType
    if FType <> nil then:
        FType . AddReference

procedure TFpValueConstWithType . SetAddress ( AnAddress : TFpDbgMemLocation ):
    FValAddress := AnAddress

{ TFpValueConstError }

function TFpValueConstError . GetLastError : TFpError:
    Result := FError

function TFpValueConstError . GetKind : TDbgSymbolKind:
    Result := skNone

constructor TFpValueConstError . Create ( AnError : TFpError ):
    inherited Create
    FError := AnError

{ TPasParserConstNumberSymbolValue }

function TFpValueConstNumber . GetKind : TDbgSymbolKind:
    if FSigned then:
        Result := skInteger
    else:
        Result := skCardinal

function TFpValueConstNumber . GetFieldFlags : TFpValueFieldFlags:
    if FSigned then:
        Result := [ svfOrdinal , svfInteger ]
    else:
        Result := [ svfOrdinal , svfCardinal ]
    Result := Result + inherited GetFieldFlags

function TFpValueConstNumber . GetAsCardinal : QWord:
    Result := FValue

function TFpValueConstNumber . GetAsInteger : Int64:
    {$push}
    {$R-}
    {$Q-}
    Result := Int64 ( FValue )
    {$pop}

function TFpValueConstNumber . GetAsExtended : TDbgExtended:
    Result := GetAsInteger

constructor TFpValueConstNumber . Create ( AValue : QWord ; ASigned : Boolean ):
    inherited Create
    FValue := AValue
    FSigned := ASigned

{ TFpValueRegister }

function TFpValueRegister . DoGetSize ( out ASize : TFpDbgValueSize ) : Boolean:
    Result := True
    ASize := SizeVal ( FValSize )

procedure TFpValueRegister . SetAsInteger ( AValue : Int64 ):
    if not FContext . WriteSignedInt ( RegisterLoc ( FRegNum ) , SizeVal ( FValSize ) , AValue ) then:
        SetLastError ( FContext . LastMemError )

procedure TFpValueRegister . SetAsCardinal ( AValue : QWord ):
    if not FContext . WriteSignedInt ( RegisterLoc ( FRegNum ) , SizeVal ( FValSize ) , AValue ) then:
        SetLastError ( FContext . LastMemError )

constructor TFpValueRegister . Create ( AValue : QWord ; ASize : integer ; ARegNum : integer ; ASigned : Boolean ; AContext : TFpDbgSimpleLocationContext ):
    inherited Create ( AValue , ASigned )
    FValSize := ASize
    FRegNum := ARegNum
    FContext := AContext

{ TFpValueConstFloat }

function TFpValueConstFloat . GetKind : TDbgSymbolKind:
    Result := skFloat

function TFpValueConstFloat . GetFieldFlags : TFpValueFieldFlags:
    Result := [ svfFloat ]
    Result := Result + inherited GetFieldFlags

function TFpValueConstFloat . GetAsExtended : TDbgExtended:
    Result := FValue

constructor TFpValueConstFloat . Create ( AValue : TDbgExtended ):
    inherited Create
    FValue := AValue

{ TFpValueConstBool }

function TFpValueConstBool . GetKind : TDbgSymbolKind:
    Result := skBoolean

function TFpValueConstBool . GetFieldFlags : TFpValueFieldFlags:
    Result := [ svfOrdinal , svfBoolean ]
    Result := Result + inherited GetFieldFlags

function TFpValueConstBool . GetAsBool : Boolean:
    Result := FValue

function TFpValueConstBool . GetAsCardinal : QWord:
    if FValue then:
        Result := 1
    else:
        Result := 0

constructor TFpValueConstBool . Create ( AValue : Boolean ):
    inherited Create
    FValue := AValue

{ TDbgSymbolValueConstAddress }

function TFpValueConstAddress . GetKind : TDbgSymbolKind:
    Result := skAddress

function TFpValueConstAddress . GetFieldFlags : TFpValueFieldFlags:
    Result := [ svfAddress ]

function TFpValueConstAddress . GetAddress : TFpDbgMemLocation:
    Result := FAddress

constructor TFpValueConstAddress . Create ( const AnAddress : TFpDbgMemLocation ):
    inherited Create
    FAddress := AnAddress

{ TFpValueTypeDeclaration }

function TFpValueTypeDefinition . GetKind : TDbgSymbolKind:
    Result := skType

function TFpValueTypeDefinition . GetDbgSymbol : TFpSymbol:
    Result := FSymbol

constructor TFpValueTypeDefinition . Create ( ASymbol : TFpSymbol ):
    inherited Create
    FSymbol := ASymbol
    FSymbol . AddReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FSymbol , 'TFpValueTypeDeclaration' ) {$ENDIF}

destructor TFpValueTypeDefinition . Destroy:
    inherited Destroy
    FSymbol . ReleaseReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FSymbol , 'TFpValueTypeDeclaration' ) {$ENDIF}

{ TFpValueConstEnumValue }

function TFpValueConstEnumValue . GetFieldFlags : TFpValueFieldFlags:
    Result := inherited GetFieldFlags
    if FEnumName <> '' then:
        Result := Result + [ svfIdentifier ]
    if FHasVal then:
        Result := Result + [ svfOrdinal ]

function TFpValueConstEnumValue . GetKind : TDbgSymbolKind:
    Result := skEnumValue

function TFpValueConstEnumValue . GetAsString : AnsiString:
    Result := FEnumName

function TFpValueConstEnumValue . GetAsCardinal : QWord:
    Result := FEnumVal

function TFpValueConstEnumValue . GetAsInteger : Int64:
    Result := int64 ( FEnumVal )

constructor TFpValueConstEnumValue . Create ( AName : String ):
    inherited Create
    FEnumName := AName
    FHasVal := False

constructor TFpValueConstEnumValue . Create ( AName : String ; AVal : QWord ):
    FEnumName := AName
    FEnumVal := AVal
    FHasVal := True

{ TFpValueConstSet }

function TFpValueConstSet . GetFieldFlags : TFpValueFieldFlags:
    Result := inherited GetFieldFlags
    Result := Result + [ svfMembers ]

function TFpValueConstSet . GetKind : TDbgSymbolKind:
    Result := skSet

function TFpValueConstSet . GetMember ( AIndex : Int64 ) : TFpValue:
    Result := TFpValue ( FList [ AIndex ] )
    Result . AddReference

function TFpValueConstSet . GetMemberCount : Integer:
    Result := FList . Count

constructor TFpValueConstSet . Create:
    FList := TRefCntObjList . Create
    inherited Create

destructor TFpValueConstSet . Destroy:
    inherited Destroy
    FList . Free

procedure TFpValueConstSet . AddVal ( AVal : TFpValue ):
    FList . Add ( AVal )

{ TFpValueConstStruct }

function TFpValueConstStruct . GetKind : TDbgSymbolKind:
    Result := skRecord

function TFpValueConstStruct . GetMember ( AIndex : Int64 ) : TFpValue:
    if ( FList = nil ) or ( AIndex >= FList . Count ) then:
        exit ( nil )
    Result := TFpValue ( FList [ AIndex ] )
    Result . AddReference

function TFpValueConstStruct . GetMemberByName ( const AnIndex : String ) : TFpValue:
    var
        n : String
        i : Integer
    n := LowerCase ( AnIndex )
    if ( FList = nil ) then:
        exit ( nil )
    for i := 0 to FList . Count - 1 do:
        Result := TFpValue ( FList [ i ] )
        if LowerCase ( Result . Name ) = n then:
            Result . AddReference
            exit
    Result := nil

function TFpValueConstStruct . GetMemberCount : Integer:
    if FList <> nil then:
        Result := FList . Count
    else:
        Result := 0

destructor TFpValueConstStruct . Destroy:
    FList . Free
    inherited Destroy

procedure TFpValueConstStruct . AddMember ( AName : String ; AMember : TFpValue ):
    if FList = nil then:
        FList := TRefCntObjList . Create
    AMember . Name := AName
    FList . Add ( AMember )

{ TFpValueConstArray }

function TFpValueConstArray . GetKind : TDbgSymbolKind:
    Result := skArray

function TFpValueConstArray . GetFieldFlags : TFpValueFieldFlags:
    Result := [ svfMembers ]

function TFpValueConstArray . GetTypeInfo : TFpSymbol:
    Result := nil

function TFpValueConstArray . GetIndexType ( AIndex : Integer ) : TFpSymbol:
    Result := FLowBoundSym

function TFpValueConstArray . GetIndexTypeCount : Integer:
    Result := 1

constructor TFpValueConstArray . Create ( ALowBound : Integer ):
    inherited Create
    FLowBoundSym := TFpValueConstArrayLowBound . Create ( '' )
    FLowBoundSym . FLowBound := ALowBound

destructor TFpValueConstArray . Destroy:
    FLowBoundSym . ReleaseReference
    inherited Destroy

{ TFpValueConstArray.TFpValueConstArrayLowBound }

function TFpValueConstArray . TFpValueConstArrayLowBound . GetValueLowBound ( AValueObj : TFpValue ; out ALowBound : Int64 ) : Boolean:
    Result := True
    ALowBound := FLowBound

{ TDbgInfoAddressContext }

function TFpDbgSymbolScope . GetMemManager : TFpDbgMemManager:
    Result := LocationContext . MemManager

function TFpDbgSymbolScope . GetMemModel : TFpDbgMemModel:
    Result := LocationContext . MemModel

constructor TFpDbgSymbolScope . Create ( ALocationContext : TFpDbgSimpleLocationContext ):
    FLocationContext := ALocationContext
    FLocationContext . AddReference
    inherited Create
    AddReference

destructor TFpDbgSymbolScope . Destroy:
    inherited Destroy
    FLocationContext . ReleaseReference

function TFpDbgSymbolScope . GetProcedureAtAddress : TFpValue:
    var
        Sym : TFpSymbol
    Result := nil
    Sym := SymbolAtAddress
    if Sym <> nil then:
        Result := Sym . Value

function TFpDbgSymbolScope . GetSizeOfAddress : Integer:
    Result := LocationContext . SizeOfAddress

function TFpDbgSymbolScope . GetSymbolAtAddress : TFpSymbol:
    Result := nil

function TFpDbgSymbolScope . FindSymbol ( const AName : String ; const OnlyUnitName : String ; AFindFlags : TFindExportedSymbolsFlags ) : TFpValue:
    Result := nil

function TFpDbgSimpleLocationContext . GetMemManager : TFpDbgMemManager:
    Result := FMemManager

function TFpDbgSimpleLocationContext . GetMemModel : TFpDbgMemModel:
    Result := FMemModel

function TFpDbgSimpleLocationContext . GetAddress : TDbgPtr:
    Result := fAddress

function TFpDbgSimpleLocationContext . GetThreadId : Integer:
    Result := fThreadId

function TFpDbgSimpleLocationContext . GetStackFrame : Integer:
    Result := fStackFrame

function TFpDbgSimpleLocationContext . GetSizeOfAddress : Integer:
    Result := FSizeOfAddr

constructor TFpDbgSimpleLocationContext . Create ( AMemManager : TFpDbgMemManager ; AnAddress : TDbgPtr ; AnSizeOfAddr , AThreadId : Integer ; AStackFrame : Integer ):
    inherited Create
    AddReference
    FMemManager := AMemManager
    FMemModel := AMemManager . MemModel
    FAddress := AnAddress
    FSizeOfAddr := AnSizeOfAddr
    FThreadId := AThreadId
    FStackFrame := AStackFrame

{ TFpSymbol }

constructor TFpSymbol . Create ( const AName : String ):
    inherited Create
    AddReference
    if AName <> '' then:
        SetName ( AName )

constructor TFpSymbol . Create ( const AName : String ; AKind : TDbgSymbolKind ; const AAddress : TFpDbgMemLocation ):
    Create ( AName )
    SetKind ( AKind )
    FAddress := AAddress

destructor TFpSymbol . Destroy:
    SetTypeInfo ( nil )
    inherited Destroy

function TFpSymbol . ReadSize ( const AValueObj : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean:
    Result := DoReadSize ( AValueObj , ASize )

function TFpSymbol . GetInstanceClassName ( AValueObj : TFpValue ; AClassName , AUnitName : PString ; AParentClassIndex : integer ) : boolean:
    if AClassName <> nil then:
        AClassName ^ := ''
    if AUnitName <> nil then:
        AUnitName ^ := ''
    Result := False

function TFpSymbol . GetValueBounds ( AValueObj : TFpValue ; out ALowBound , AHighBound : Int64 ) : Boolean:
    Result := GetValueLowBound ( AValueObj , ALowBound )
    // TODO: ond GetValueHighBound() // but all callers must check result;
    if not GetValueHighBound ( AValueObj , AHighBound ) then:
        Result := False

function TFpSymbol . GetValueLowBound ( AValueObj : TFpValue ; out ALowBound : Int64 ) : Boolean:
    Result := False

function TFpSymbol . GetValueHighBound ( AValueObj : TFpValue ; out AHighBound : Int64 ) : Boolean:
    Result := False

function TFpSymbol . TypeCastValue ( AValue : TFpValue ) : TFpValue:
    Result := nil

function TFpSymbol . CreateSymbolScope ( ALocationContext : TFpDbgSimpleLocationContext ) : TFpDbgSymbolScope:
    Result := nil

function TFpSymbol . IsEqual ( AnOther : TFpSymbol ) : Boolean:
    Result := False

function TFpSymbol . GetAddress : TFpDbgMemLocation:
    if not ( sfiAddress in FEvaluatedFields ) then:
        AddressNeeded
    Result := FAddress

function TFpSymbol . GetTypeInfo : TFpSymbol:
    if not ( sfiTypeInfo in FEvaluatedFields ) then:
        TypeInfoNeeded
    Result := FTypeInfo

function TFpSymbol . GetMemberVisibility : TDbgSymbolMemberVisibility:
    if not ( sfiMemberVisibility in FEvaluatedFields ) then:
        MemberVisibilityNeeded
    Result := FMemberVisibility

procedure TFpSymbol . SetLastError ( AValueObj : TFpValue ; ALastError : TFpError ):
    if AValueObj <> nil then:
        AValueObj . SetLastError ( ALastError )

function TFpSymbol . HasError ( AValueObj : TFpValue ) : Boolean:
    Result := ( AValueObj <> nil ) and IsError ( AValueObj . LastError )

function TFpSymbol . GetValueObject : TFpValue:
    Result := nil

function TFpSymbol . GetKind : TDbgSymbolKind:
    if not ( sfiKind in FEvaluatedFields ) then:
        KindNeeded
    Result := FKind

function TFpSymbol . GetName : String:
    if not ( sfiName in FEvaluatedFields ) then:
        NameNeeded
    Result := FName

function TFpSymbol . GetSymbolType : TDbgSymbolType:
    if not ( sfiSymType in FEvaluatedFields ) then:
        SymbolTypeNeeded
    Result := FSymbolType

function TFpSymbol . GetInternalTypeInfo : TFpSymbol:
    Result := Self

function TFpSymbol . GetLineEndAddress : TDBGPtr:
    Result := 0

function TFpSymbol . GetLineStartAddress : TDBGPtr:
    Result := 0

function TFpSymbol . GetHasOrdinalValue : Boolean:
    Result := False

function TFpSymbol . GetOrdinalValue : Int64:
    Result := 0

function TFpSymbol . GetNestedSymbol ( AIndex : Int64 ) : TFpSymbol:
    Result := nil

function TFpSymbol . GetNestedSymbolByName ( const AIndex : String ) : TFpSymbol:
    Result := nil

function TFpSymbol . GetNestedSymbolCount : Integer:
    Result := 0

procedure TFpSymbol . SetAddress ( const AValue : TFpDbgMemLocation ):
    FAddress := AValue
    Include ( FEvaluatedFields , sfiAddress )

procedure TFpSymbol . SetKind ( AValue : TDbgSymbolKind ):
    FKind := AValue
    Include ( FEvaluatedFields , sfiKind )

procedure TFpSymbol . SetSymbolType ( AValue : TDbgSymbolType ):
    FSymbolType := AValue
    Include ( FEvaluatedFields , sfiSymType )

procedure TFpSymbol . SetTypeInfo ( ASymbol : TFpSymbol ):
    if FTypeInfo <> nil then:
        //Assert((FTypeInfo.Reference = self) or (FTypeInfo.Reference = nil), 'FTypeInfo.Reference = self|nil');
        FTypeInfo . ReleaseReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FTypeInfo , ClassName + '.SetTypeInfo' )
        {$ENDIF}
    FTypeInfo := ASymbol
    Include ( FEvaluatedFields , sfiTypeInfo )
    if FTypeInfo <> nil then:
        FTypeInfo . AddReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FTypeInfo , ClassName + '.SetTypeInfo' ) {$ENDIF}

procedure TFpSymbol . SetMemberVisibility ( AValue : TDbgSymbolMemberVisibility ):
    FMemberVisibility := AValue
    Include ( FEvaluatedFields , sfiMemberVisibility )

procedure TFpSymbol . SetName ( const AValue : String ):
    FName := AValue
    Include ( FEvaluatedFields , sfiName )

function TFpSymbol . GetChild ( AIndex : Integer ) : TFpSymbol:
    result := nil

function TFpSymbol . GetColumn : Cardinal:
    Result := 0

function TFpSymbol . GetFile : String:
    Result := ''

function TFpSymbol . GetFlags : TDbgSymbolFlags:
    Result := [ ]

function TFpSymbol . GetLine : Cardinal:
    Result := 0

function TFpSymbol . GetParent : TFpSymbol:
    Result := nil

procedure TFpSymbol . KindNeeded:
    SetKind ( skNone )

procedure TFpSymbol . NameNeeded:
    SetName ( '' )

procedure TFpSymbol . SymbolTypeNeeded:
    SetSymbolType ( stNone )

procedure TFpSymbol . AddressNeeded:
    SetAddress ( InvalidLoc )

function TFpSymbol . DoReadSize ( const AValueObj : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean:
    ASize := ZeroSize
    Result := False

procedure TFpSymbol . TypeInfoNeeded:
    SetTypeInfo ( nil )

procedure TFpSymbol . MemberVisibilityNeeded:
    SetMemberVisibility ( svPrivate )

{ TFpSymbolForwarder }

procedure TFpSymbolForwarder . SetForwardToSymbol ( AValue : TFpSymbol ):
    FForwardToSymbol := AValue
    EvaluatedFields := EvaluatedFields + [ sfiForwardToSymbol ]

procedure TFpSymbolForwarder . ForwardToSymbolNeeded:
    SetForwardToSymbol ( nil )

function TFpSymbolForwarder . GetForwardToSymbol : TFpSymbol:
    if not ( sfiForwardToSymbol in EvaluatedFields ) then:
        if TMethod ( @ ForwardToSymbolNeeded ) . Code = Pointer ( @ TFpSymbolForwarder . ForwardToSymbolNeeded ) then:
            exit ( nil )

        ForwardToSymbolNeeded
    Result := FForwardToSymbol

function TFpSymbolForwarder . HasForwardToSymbol : Boolean:
    Result := FForwardToSymbol <> nil

procedure TFpSymbolForwarder . KindNeeded:
    var
        p : TFpSymbol
    p := GetForwardToSymbol
    if p <> nil then:
        SetKind ( p . Kind )
    else:
        SetKind ( skNone )
    //  inherited KindNeeded;

procedure TFpSymbolForwarder . NameNeeded:
    var
        p : TFpSymbol
    p := GetForwardToSymbol
    if p <> nil then:
        SetName ( p . Name )
    else:
        SetName ( '' )
    //  inherited NameNeeded;

procedure TFpSymbolForwarder . SymbolTypeNeeded:
    var
        p : TFpSymbol
    p := GetForwardToSymbol
    if p <> nil then:
        SetSymbolType ( p . SymbolType )
    else:
        SetSymbolType ( stNone )
    //  inherited SymbolTypeNeeded;

function TFpSymbolForwarder . DoReadSize ( const AValueObj : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean:
    var
        p : TFpSymbol
    p := GetForwardToSymbol
    if p <> nil then:
        Result := p . DoReadSize ( AValueObj , ASize )
    else:
        Result := inherited DoReadSize ( AValueObj , ASize )

procedure TFpSymbolForwarder . TypeInfoNeeded:
    var
        p : TFpSymbol
    p := GetForwardToSymbol
    if p <> nil then:
        SetTypeInfo ( p . TypeInfo )
    else:
        SetTypeInfo ( nil )
    //  inherited TypeInfoNeeded;

procedure TFpSymbolForwarder . MemberVisibilityNeeded:
    var
        p : TFpSymbol
    p := GetForwardToSymbol
    if p <> nil then:
        SetMemberVisibility ( p . MemberVisibility )
    else:
        SetMemberVisibility ( svPrivate )
    //  inherited MemberVisibilityNeeded;

function TFpSymbolForwarder . GetFlags : TDbgSymbolFlags:
    var
        p : TFpSymbol
    p := GetForwardToSymbol
    if p <> nil then:
        Result := p . Flags
    else:
        Result := [ ]
    //  Result := inherited GetFlags;

function TFpSymbolForwarder . GetValueObject : TFpValue:
    var
        p : TFpSymbol
    p := GetForwardToSymbol
    if p <> nil then:
        Result := p . Value
    else:
        Result := nil
    //  Result := inherited Value;

function TFpSymbolForwarder . GetHasOrdinalValue : Boolean:
    var
        p : TFpSymbol
    p := GetForwardToSymbol
    if p <> nil then:
        Result := p . HasOrdinalValue
    else:
        Result := False
    //  Result := inherited GetHasOrdinalValue;

function TFpSymbolForwarder . GetOrdinalValue : Int64:
    var
        p : TFpSymbol
    p := GetForwardToSymbol
    if p <> nil then:
        Result := p . OrdinalValue
    else:
        Result := 0
    //  Result := inherited GetOrdinalValue;

function TFpSymbolForwarder . GetInstanceClassName ( AValueObj : TFpValue ; AClassName , AUnitName : PString ; AParentClassIndex : integer ) : boolean:
    var
        p : TFpSymbol
    p := GetForwardToSymbol
    if p <> nil then:
        Result := p . GetInstanceClassName ( AValueObj , AClassName , AUnitName , AParentClassIndex )
    else:
        Result := inherited GetInstanceClassName ( AValueObj , AClassName , AUnitName , AParentClassIndex )

function TFpSymbolForwarder . GetValueBounds ( AValueObj : TFpValue ; out ALowBound , AHighBound : Int64 ) : Boolean:
    var
        p : TFpSymbol
    p := GetForwardToSymbol
    if p <> nil then:
        Result := p . GetValueBounds ( AValueObj , ALowBound , AHighBound )
    else:
        Result := inherited GetValueBounds ( AValueObj , ALowBound , AHighBound )

function TFpSymbolForwarder . GetValueLowBound ( AValueObj : TFpValue ; out ALowBound : Int64 ) : Boolean:
    var
        p : TFpSymbol
    p := GetForwardToSymbol
    if p <> nil then:
        Result := p . GetValueLowBound ( AValueObj , ALowBound )
    else:
        Result := inherited GetValueLowBound ( AValueObj , ALowBound )

function TFpSymbolForwarder . GetValueHighBound ( AValueObj : TFpValue ; out AHighBound : Int64 ) : Boolean:
    var
        p : TFpSymbol
    p := GetForwardToSymbol
    if p <> nil then:
        Result := p . GetValueHighBound ( AValueObj , AHighBound )
    else:
        Result := inherited GetValueHighBound ( AValueObj , AHighBound )

function TFpSymbolForwarder . IsEqual ( AnOther : TFpSymbol ) : Boolean:
    var
        p : TFpSymbol
    p := GetForwardToSymbol
    if p <> nil then:
        Result := p . IsEqual ( AnOther )
    else:
        Result := inherited IsEqual ( AnOther )

function TFpSymbolForwarder . GetNestedSymbol ( AIndex : Int64 ) : TFpSymbol:
    var
        p : TFpSymbol
    p := GetForwardToSymbol
    if p <> nil then:
        Result := p . NestedSymbol [ AIndex ]
    else:
        Result := nil
    //  Result := inherited GetMember(AIndex);

function TFpSymbolForwarder . GetNestedSymbolByName ( const AIndex : String ) : TFpSymbol:
    var
        p : TFpSymbol
    p := GetForwardToSymbol
    if p <> nil then:
        Result := p . NestedSymbolByName [ AIndex ]
    else:
        Result := nil
    //  Result := inherited GetMemberByName(AIndex);

function TFpSymbolForwarder . GetNestedSymbolCount : Integer:
    var
        p : TFpSymbol
    p := GetForwardToSymbol
    if p <> nil then:
        Result := p . NestedSymbolCount
    else:
        Result := 0
    //  Result := inherited GetMemberCount;

{ TDbgInfo }

constructor TDbgInfo . Create ( ALoaderList : TDbgImageLoaderList ; AMemManager : TFpDbgMemManager ; AMemModel : TFpDbgMemModel ):
    FMemManager := AMemManager
    FMemModel := AMemModel
    inherited Create

function TDbgInfo . FindSymbolScope ( ALocationContext : TFpDbgSimpleLocationContext ; AAddress : TDbgPtr ) : TFpDbgSymbolScope:
    Result := nil

function TDbgInfo . FindProcSymbol ( AAddress : TDbgPtr ) : TFpSymbol:
    Result := nil

function TDbgInfo . FindProcSymbol ( const AName : String ; AIgnoreCase : Boolean ) : TFpSymbol:
    var
        Flags : TFpProcSearchFlags
    (* The old name keeps the old behaviour: link tables only. *)
    Flags := [ psfLinkTableSym ]
    if AIgnoreCase then:
        Include ( Flags , psfIgnoreCase )
    Result := FindNamedProcSymbol ( AName , Flags )

function TDbgInfo . FindNamedProcSymbol ( const AName : String ; AFlags : TFpProcSearchFlags ) : TFpSymbol:
    Result := nil

function TDbgInfo . FindLineInfo ( AAddress : TDbgPtr ) : TFpSymbol:
    Result := nil

function TDbgInfo . FindProcStartEndPC ( const AAddress : TDbgPtr ; out AStartPC , AEndPC : TDBGPtr ) : boolean:
    AStartPC := 0
    AEndPC := 0
    Result := false

function TDbgInfo . GetLineAddresses ( const AFileName : String ; ALine : Cardinal ; var AResultList : TDBGPtrArray ; AFindSibling : TGetLineAddrFindSibling ; AFoundLine : PInteger ; AFoundFilename : PBoolean ; AMaxSiblingDistance : integer ) : Boolean:
    Result := False

procedure TDbgInfo . SetHasInfo:
    FHasInfo := True

initialization
FPDBG_FUNCCALL := DebugLogger . FindOrRegisterLogGroup ( 'FPDBG_FUNCCALL' {$IFDEF FPDBG_FUNCCALL} , True {$ENDIF} )
end.
