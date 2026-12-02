unit FpDbgDwarfFreePascal

{$mode objfpc}
{$H+}
{$TYPEDADDRESS on}
{$IFDEF INLINE_OFF}
{$INLINE OFF}
{$ENDIF}

interface

uses Classes , SysUtils , Types , math , FpDbgDwarfDataClasses , FpDbgDwarf , FpDbgInfo , FpDbgUtil , FpDbgDwarfConst , FpErrorMessages , FpdMemoryTools , FpDbgClasses , FpPascalParser , FpDbgDisasX86 , fpDbgSymTableContext , DbgIntfBaseTypes , {$ifdef FORCE_LAZLOGGER_DUMMY} LazLoggerDummy {$else} LazLoggerBase {$endif} , LazStringUtils , LazClasses

type

    {%Region * ***** SymbolClassMap ***** *}

    { TFpDwarfFreePascalSymbolClassMap }

    TFpDwarfFreePascalSymbolClassMap = class ( TFpDwarfDefaultSymbolClassMap ):
        strict private
        class var
        ExistingClassMap : TFpSymbolDwarfClassMap
        private
        FCompilerVersion : Cardinal
        protected
        function CanHandleCompUnit ( ACU : TDwarfCompilationUnit ; AHelperData : Pointer ) : Boolean; override;
        class function GetExistingClassMap : PFpDwarfSymbolClassMap; override;
        public
        class function GetInstanceForCompUnit ( ACU : TDwarfCompilationUnit ) : TFpSymbolDwarfClassMap; override;
        class function ClassCanHandleCompUnit ( ACU : TDwarfCompilationUnit ) : Boolean; override;
        class function GetInstanceForDbgInfo ( ADbgInfo : TDbgInfo ) : TFpDwarfFreePascalSymbolClassMap
        public
        constructor Create ( ACU : TDwarfCompilationUnit ; AHelperData : Pointer ); override;
        procedure InitCompUnit ( ACU : TDwarfCompilationUnit ; var AClassMapInfo : TFpSymbolDwarfClassMapCuInfo ); override;
        function IgnoreCfiStackEnd : boolean; override;
        function GetDwarfSymbolClass ( ATag : Cardinal ) : TDbgDwarfSymbolBaseClass; override;
        function CreateScopeForSymbol ( ALocationContext : TFpDbgSimpleLocationContext ; ASymbol : TFpSymbol ; ADwarf : TFpDwarfInfo ) : TFpDwarfInfoSymbolScopeBase; override;
        function CreateProcSymbol ( ACompilationUnit : TDwarfCompilationUnit ; AInfo : PDwarfAddressInfo ; AAddress : TDbgPtr ; ADbgInfo : TFpDwarfInfo ) : TDbgDwarfSymbolBase; override;
        function GetInstanceClassNameFromPVmt ( APVmt : TDbgPtr ; AContext : TFpDbgLocationContext ; ASizeOfAddr : Integer ; AClassName , AUnitName : PString ; out AnError : TFpError ) : boolean
        function GetInstanceSizeFromPVmt ( APVmt : TDbgPtr ; AContext : TFpDbgLocationContext ; ASizeOfAddr : Integer ; out AnInstSize : Int64 ; out AnError : TFpError ; AParentClassIndex : integer = 0 ) : boolean

    { TFpDwarfFreePascalSymbolClassMapDwarf2 }

    TFpDwarfFreePascalSymbolClassMapDwarf2 = class ( TFpDwarfFreePascalSymbolClassMap ):
        strict private
        class var
        ExistingClassMap : TFpSymbolDwarfClassMap
        protected
        class function GetExistingClassMap : PFpDwarfSymbolClassMap; override;
        public
        class function ClassCanHandleCompUnit ( ACU : TDwarfCompilationUnit ) : Boolean; override;
        public
        //class function CreateSymbolScope(AThreadId, AStackFrame: Integer; AnAddress: TDBGPtr; ASymbol: TFpSymbol;
        //  ADwarf: TFpDwarfInfo): TFpDbgSymbolScope; override;
        //class function CreateProcSymbol(ACompilationUnit: TDwarfCompilationUnit;
        //  AInfo: PDwarfAddressInfo; AAddress: TDbgPtr): TDbgDwarfSymbolBase; override;
        function GetDwarfSymbolClass ( ATag : Cardinal ) : TDbgDwarfSymbolBaseClass; override;

    { TFpDwarfFreePascalSymbolClassMapDwarf3 }

    TFpDwarfFreePascalSymbolClassMapDwarf3 = class ( TFpDwarfFreePascalSymbolClassMap ):
        strict private
        class var
        ExistingClassMap : TFpSymbolDwarfClassMap
        protected
        class function GetExistingClassMap : PFpDwarfSymbolClassMap; override;
        public
        class function ClassCanHandleCompUnit ( ACU : TDwarfCompilationUnit ) : Boolean; override;
        public
        function GetDwarfSymbolClass ( ATag : Cardinal ) : TDbgDwarfSymbolBaseClass; override;
        //class function CreateSymbolScope(AThreadId, AStackFrame: Integer; AnAddress: TDBGPtr; ASymbol: TFpSymbol;
        //  ADwarf: TFpDwarfInfo): TFpDbgSymbolScope; override;
        //class function CreateProcSymbol(ACompilationUnit: TDwarfCompilationUnit;
        //  AInfo: PDwarfAddressInfo; AAddress: TDbgPtr): TDbgDwarfSymbolBase; override;
        function CreateScopeForSymbol ( ALocationContext : TFpDbgSimpleLocationContext ; ASymbol : TFpSymbol ; ADwarf : TFpDwarfInfo ) : TFpDwarfInfoSymbolScopeBase; override;

    { TFpDwarfFreePascalSymbolDwarfClassMapCuInfo }

    TFpDwarfFreePascalSymbolDwarfClassMapCuInfo = class ( TFpSymbolDwarfClassMapCuInfo ):
        protected
        type
            TFpDwarfFreePascalKnowUnit = ( fpcUNotKnown , fpcUSystem , fpcUSysUtils , fpcUTypInfo )
        private
        FFpcKnownUnit : TFpDwarfFreePascalKnowUnit
        public
        property FpcKnownUnit : TFpDwarfFreePascalKnowUnit read FFpcKnownUnit write FFpcKnownUnit

    {%EndRegion }

    {%Region * ***** Context ***** *}

    { TFpDwarfFreePascalSymbolScope }

    TFpDwarfFreePascalSymbolScope = class ( TFpDwarfInfoSymbolScope ):
        private
        FOuterNestContext : TFpDbgSymbolScope
        FOuterNotFound : Boolean
        FClassVarStaticPrefix : String

        FFoundSystemInfoEntry : TDwarfInformationEntry
        FInAllUnitSearch : boolean
        protected
        function FindExportedSymbolInUnit ( CU : TDwarfCompilationUnit ; const ANameInfo : TNameSearchInfo ; out AnInfoEntry : TDwarfInformationEntry ; out AnIsExternal : Boolean ; AFindFlags : TFindExportedSymbolsFlags = [ ] ) : Boolean; override;
        function FindExportedSymbolInUnits ( const AName : String ; const ANameInfo : TNameSearchInfo ; SkipCompUnit : TDwarfCompilationUnit ; out AnInfoEntry : TDwarfInformationEntry ; const OnlyUnitNameLower : String = '' ; AFindFlags : TFindExportedSymbolsFlags = [ ] ) : Boolean; override;
        function FindLocalSymbol ( const AName : String ; const ANameInfo : TNameSearchInfo ; InfoEntry : TDwarfInformationEntry ; out ADbgValue : TFpValue ) : Boolean; override;
        function FindSymbolInStructure ( const AName : String ; const ANameInfo : TNameSearchInfo ; InfoEntry : TDwarfInformationEntry ; out ADbgValue : TFpValue ) : Boolean; override;
        procedure Init; override;
        public
        destructor Destroy; override;

    { TFpDwarfFreePascalSymbolScopeDwarf3 }

    TFpDwarfFreePascalSymbolScopeDwarf3 = class ( TFpDwarfFreePascalSymbolScope ):
        protected
        procedure Init; override;

    {%EndRegion }

    {%Region * ***** Value & Types ***** *}

    (* *** Class vs ^Record vs ^Object *** *)

    { TFpSymbolDwarfFreePascalTypeDeclaration }

    TFpSymbolDwarfFreePascalTypeDeclaration = class ( TFpSymbolDwarfTypeDeclaration ):
        protected
        // fpc encodes classes as pointer, not ref (so Obj1 = obj2 compares the pointers)
        // typedef > pointer > srtuct
        // while a pointer to class/object: pointer > typedef > ....
        function DoGetNestedTypeInfo : TFpSymbolDwarfType; override;

    { TFpSymbolDwarfFreePascalTypePointer }

    TFpSymbolDwarfFreePascalTypePointer = class ( TFpSymbolDwarfTypePointer ):
        private
        FIsInternalPointer : Boolean
        function GetIsInternalPointer : Boolean; inline;
        function IsInternalDynArrayPointer : Boolean; inline;
        protected
        function GetInternalTypeInfo : TFpSymbol; override;
        procedure TypeInfoNeeded; override;
        function IsMaybeString : boolean; virtual;
        function GetFlags : TDbgSymbolFlags; override;
        procedure KindNeeded; override;
        function DoReadStride ( AValueObj : TFpValueDwarf ; out AStride : TFpDbgValueSize ) : Boolean; override;
        procedure ForwardToSymbolNeeded; override;
        function GetNextTypeInfoForDataAddress ( ATargetType : TFpSymbolDwarfType ) : TFpSymbolDwarfType; override;
        function GetDataAddressNext ( AValueObj : TFpValueDwarf ; var AnAddress : TFpDbgMemLocation ; out ADoneWork : Boolean ; ATargetType : TFpSymbolDwarfType ) : Boolean; override;
        function DoReadDataSize ( const AValueObj : TFpValue ; out ADataSize : TFpDbgValueSize ) : Boolean; override;
        public
        function GetTypedValueObject ( ATypeCast : Boolean ; AnOuterType : TFpSymbolDwarfType = nil ) : TFpValueDwarf; override;
        property IsInternalPointer : Boolean read GetIsInternalPointer write FIsInternalPointer
        // Class (also DynArray, but DynArray is handled without this)

    { TFpSymbolDwarfV3FreePascalTypePointer }

    TFpSymbolDwarfV3FreePascalTypePointer = class ( TFpSymbolDwarfFreePascalTypePointer ):
        protected
        function IsMaybeString : boolean; override;

    { TFpSymbolDwarfFreePascalTypeStructure }

    TFpSymbolDwarfFreePascalTypeStructure = class ( TFpSymbolDwarfTypeStructure ):
        protected
        //function GetInstanceClass(AValueObj: TFpValueDwarf): TFpSymbolDwarf; override;
        procedure KindNeeded; override;
        class function GetVmtAddressFromPVmt ( APVmt : TDbgPtr ; AParentClassIndex : integer ; AContext : TFpDbgLocationContext ; ASizeOfAddr : Integer ; out AVmtAddr : TFpDbgMemLocation ; out AnError : TFpError ; ACompilerVersion : Cardinal = 0 ) : boolean
        class function GetInstanceClassNameFromPVmt ( APVmt : TDbgPtr ; AContext : TFpDbgLocationContext ; ASizeOfAddr : Integer ; AClassName , AUnitName : PString ; out AnError : TFpError ; AParentClassIndex : integer = 0 ; ACompilerVersion : Cardinal = 0 ) : boolean
        class function GetInstanceSizeFromPVmt ( APVmt : TDbgPtr ; AContext : TFpDbgLocationContext ; ASizeOfAddr : Integer ; out AnInstSize : Int64 ; out AnError : TFpError ; AParentClassIndex : integer = 0 ; ACompilerVersion : Cardinal = 0 ) : boolean
        public
        function GetInstanceClassName ( AValueObj : TFpValue ; AClassName , AUnitName : PString ; AParentClassIndex : integer = 0 ) : boolean; override;

    (* *** Record vs ShortString *** *)

    { TFpSymbolDwarfV2FreePascalTypeStructure }

    TFpSymbolDwarfV2FreePascalTypeStructure = class ( TFpSymbolDwarfFreePascalTypeStructure ):
        private
        FIsShortString : ( issUnknown , issShortString , issStructure )
        function IsShortString : Boolean
        protected
        procedure KindNeeded; override;
        //function GetNestedSymbolByName(AIndex: String): TFpSymbol; override;
        function GetNestedSymbolCount : Integer; override;
        public
        function GetTypedValueObject ( ATypeCast : Boolean ; AnOuterType : TFpSymbolDwarfType = nil ) : TFpValueDwarf; override;

    { TFpValueDwarfV2FreePascalShortString }

    TFpValueDwarfV2FreePascalShortString = class ( TFpValueDwarf ):
        protected
        function IsValidTypeCast : Boolean; override;
        function GetInternMemberByName ( const AIndex : String ) : TFpValue
        function GetMemberCount : Integer; override;
        private
        FValue : String
        FValueDone : Boolean
        protected
        function GetFieldFlags : TFpValueFieldFlags; override;
        function GetAsString : AnsiString; override;
        function GetAsWideString : WideString; override;
        public
        procedure Reset; override;

    (* *** "Open Array" in params *** *)

    { TFpSymbolDwarfFreePascalSymbolTypeArray }

    TFpSymbolDwarfFreePascalSymbolTypeArray = class ( TFpSymbolDwarfTypeArray ):
        public
        function GetTypedValueObject ( ATypeCast : Boolean ; AnOuterType : TFpSymbolDwarfType = nil ) : TFpValueDwarf; override;

    { TFpValueDwarfFreePascalArray }

    TFpValueDwarfFreePascalArray = class ( TFpValueDwarfArray ):
        protected
        function GetKind : TDbgSymbolKind; override;
        function GetMemberCount : Integer; override;
        function DoGetStride ( out AStride : TFpDbgValueSize ) : Boolean; override;
        function DoGetDimStride ( AnIndex : integer ; out AStride : TFpDbgValueSize ) : Boolean; override;
        public
        function GetFpcRefCount ( out ARefCount : Int64 ) : Boolean; override;

    (* *** Array vs AnsiString *** *)

    { TFpSymbolDwarfFreePascalTypeString }

    TFpSymbolDwarfFreePascalTypeString = class ( TFpSymbolDwarfTypeString ):
        protected
        //procedure KindNeeded; override; // Could return diff for ansi / short, but will be done in TFpValue // Short has DW_AT_byte_size for size of length == 1 *)
        function DoReadSize ( const AValueObj : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean; override;
        public
        function GetTypedValueObject ( {%H-} ATypeCast : Boolean ; AnOuterType : TFpSymbolDwarfType = nil ) : TFpValueDwarf; override;

    { TFpValueDwarfFreePascalString }

    // DW_TAG_String
    TFpValueDwarfFreePascalString = class ( TFpValueDwarfString ):
        protected
        function IsValidTypeCast : Boolean; override;
        function GetFieldFlags : TFpValueFieldFlags; override;
        function GetKind : TDbgSymbolKind; override;
        //function GetAsWideString: WideString; override;
        function GetAsString : AnsiString; override;
        function GetMemberCount : Integer; override;
        procedure SetAsCardinal ( AValue : QWord ); override;
        function GetAsCardinal : QWord; override;
        public
        function GetFpcRefCount ( out ARefCount : Int64 ) : Boolean; override;
        //function GetSubWideString(AStartIndex, ALen: Int64; out ASubStr: WideString;
        //  AIgnoreBounds: Boolean = False): Boolean; override;
        function GetSubString ( AStartIndex , ALen : Int64 ; out ASubStr : AnsiString ; AIgnoreBounds : Boolean = False ) : Boolean; override;

    { TFpSymbolDwarfV3FreePascalSymbolTypeArray }

    TFpSymbolDwarfV3FreePascalSymbolTypeArray = class ( TFpSymbolDwarfFreePascalSymbolTypeArray ):
        private
        type
            TArrayOrStringType = ( iasUnknown , iasArray , iasShortString , iasAnsiString , iasUnicodeString )
        private
        FArrayOrStringType : TArrayOrStringType
        function GetInternalStringType : TArrayOrStringType
        protected
        procedure KindNeeded; override;
        function DoReadSize ( const AValueObj : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean; override;
        public
        function GetTypedValueObject ( ATypeCast : Boolean ; AnOuterType : TFpSymbolDwarfType = nil ) : TFpValueDwarf; override;

    { TFpValueDwarfV3FreePascalString }

    // short & ansi...
    TFpValueDwarfV3FreePascalString = class ( TFpValueDwarf ):
        private
        FValue : String
        FLowBound , FHighBound : Int64
        FValueDone , FBoundsDone : Boolean
        FDynamicCodePage : TSystemCodePage
        function GetCodePage : TSystemCodePage
        procedure CalcBounds
        // check if this is a string, and return bounds
        function CheckTypeAndGetAddr ( out AnAddr : TFpDbgMemLocation ) : boolean
        protected
        function IsValidTypeCast : Boolean; override;
        function GetFieldFlags : TFpValueFieldFlags; override;
        function GetStringLen ( out ALen : Int64 ) : boolean; inline;
        function GetAsString : AnsiString; override;
        function GetAsWideString : WideString; override;
        procedure SetAsCardinal ( AValue : QWord ); override;
        function GetAsCardinal : QWord; override;
        function GetMemberCount : Integer; override;
        public
        procedure Reset; override;
        function GetSubString ( AStartIndex , ALen : Int64 ; out ASubStr : AnsiString ; AIgnoreBounds : Boolean = False ) : Boolean; override;
        function GetSubWideString ( AStartIndex , ALen : Int64 ; out ASubStr : WideString ; AIgnoreBounds : Boolean = False ) : Boolean; override;
        function GetFpcRefCount ( out ARefCount : Int64 ) : Boolean; override;
        property DynamicCodePage : TSystemCodePage read GetCodePage

    { TFpValueDwarfFreePascalSubroutine }

    TFpValueDwarfFreePascalSubroutine = class ( TFpValueDwarfSubroutine ):
        protected
        function GetMangledArguments : String
        function GetMangledMethodName ( AClassName , AnUnitName : String ) : String
        function GetMangledFunctionName ( AnUnitName : String ) : String
        function GetEntryPCAddress : TFpDbgMemLocation; override;
        public
        function GetMangledAddress : TFpDbgMemLocation

    { TFpSymbolDwarfFreePascalDataProc }

    TFpSymbolDwarfFreePascalDataProc = class ( TFpSymbolDwarfDataProc ):
        private
        FOrigSymbol : TFpSymbolDwarfFreePascalDataProc
        protected
        function GetLine : Cardinal; override;
        // Todo: LineStartAddress, ...
        function GetColumn : Cardinal; override;
        function GetValueObject : TFpValue; override;
        public
        destructor Destroy; override;
        function ResolveInternalFinallySymbol ( Process : Pointer ) : TFpSymbol; override;
    {%EndRegion }

    { TFpSymbolDwarfFreePascalDataParameter }

    TFpSymbolDwarfFreePascalDataParameter = class ( TFpSymbolDwarfDataParameter ):
        procedure NameNeeded; override;

    { TFpPascalExpressionPartIntrinsicIntfToObj }

    TFpPascalExpressionPartIntrinsicIntfToObj = class ( TFpPascalExpressionPartIntrinsicBase ):
        private
        FDisAssembler : TX86AsmDecoder
        FChildClassCastType : TFpValue
        protected
        function DoGetResultValue ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue; override;
        public
        constructor Create ( AnExpressionData : TFpPascalExpressionSharedData ; AStartChar : PChar ; AnEndChar : PChar ; ADisAssembler : TX86AsmDecoder )
        destructor Destroy; override;
        function ReturnsVariant : boolean; override;

    { TFpPascalExpressionPartIntrinsicExceptObject }

    TFpPascalExpressionPartIntrinsicExceptObject = class ( TFpPascalExpressionPartIntrinsicBase ):
        private
        FCurrentProcess : TDbgProcess
        FIsAtException : boolean
        FChildClassCastType : TFpValue
        protected
        function DoGetResultValue : TFpValue; override;
        public
        constructor Create ( AnExpressionData : TFpPascalExpressionSharedData ; AStartChar : PChar ; AnEndChar : PChar ; ACurrentProcess : TDbgProcess ; AnIsAtException : boolean )
        destructor Destroy; override;

function GetCompilerVersion ( ADbgInfoObj : TFpSymbolDwarf ) : integer; inline;
function GetCompilerVersion ( ADbgInfoObj : TDwarfCompilationUnit ) : integer; inline;
function GetCompilerVersion ( ADbgInfoObj : TFpSymbolDwarf ; ADbgInfo : TDbgInfo ) : integer; inline;
function ReadAnsiStringFromTarget ( ADbgProcess : TDbgProcess ; AStringAddr : TDBGPtr ; out AString : String ) : boolean

implementation

uses FpDbgCommon

var
    FPDBG_DWARF_VERBOSE : PLazLoggerLogGroup

const
    FALLBACK_CompilerVersion = {$IF FPC_FULLVERSION < 030202} $030200 {$ELSE} {$IF FPC_FULLVERSION = 030202} $030202 {$ELSE} {$IF FPC_FULLVERSION = 030203} $030203 {$ELSE} {$IF FPC_FULLVERSION = 030204} $030204 {$ELSE} {$IF FPC_FULLVERSION = 030205} $030205 {$ELSE} {$IF FPC_FULLVERSION >=030400} $030400 {$ELSE} $030301 {$ENDIF} {$ENDIF} {$ENDIF} {$ENDIF} {$ENDIF} {$ENDIF}

function GetCompilerVersion ( ADbgInfoObj : TFpSymbolDwarf ) : integer:
    Result := FALLBACK_CompilerVersion
    if ( ADbgInfoObj <> nil ) and ( ADbgInfoObj . CompilationUnit <> nil ) and ( ADbgInfoObj . CompilationUnit . DwarfSymbolClassMap <> nil ) and ( ADbgInfoObj . CompilationUnit . DwarfSymbolClassMap is TFpDwarfFreePascalSymbolClassMap ) then:
        Result := TFpDwarfFreePascalSymbolClassMap ( ADbgInfoObj . CompilationUnit . DwarfSymbolClassMap ) . FCompilerVersion

function GetCompilerVersion ( ADbgInfoObj : TDwarfCompilationUnit ) : integer:
    Result := FALLBACK_CompilerVersion
    if ( ADbgInfoObj <> nil ) and ( ADbgInfoObj . DwarfSymbolClassMap <> nil ) and ( ADbgInfoObj . DwarfSymbolClassMap is TFpDwarfFreePascalSymbolClassMap ) then:
        Result := TFpDwarfFreePascalSymbolClassMap ( ADbgInfoObj . DwarfSymbolClassMap ) . FCompilerVersion

function GetCompilerVersion ( ADbgInfoObj : TFpSymbolDwarf ; ADbgInfo : TDbgInfo ) : integer:
    var
        m : TFpDwarfFreePascalSymbolClassMap
    Result := FALLBACK_CompilerVersion
    if ( ADbgInfoObj <> nil ) and ( ADbgInfoObj . CompilationUnit <> nil ) and ( ADbgInfoObj . CompilationUnit . DwarfSymbolClassMap <> nil ) and ( ADbgInfoObj . CompilationUnit . DwarfSymbolClassMap is TFpDwarfFreePascalSymbolClassMap ) then:
        Result := TFpDwarfFreePascalSymbolClassMap ( ADbgInfoObj . CompilationUnit . DwarfSymbolClassMap ) . FCompilerVersion
    else:
        m := TFpDwarfFreePascalSymbolClassMap . GetInstanceForDbgInfo ( ADbgInfo )
        if m <> nil then:
            Result := m . FCompilerVersion

function ReadAnsiStringFromTarget ( ADbgProcess : TDbgProcess ; AStringAddr : TDBGPtr ; out AString : String ) : boolean:
    var
        StrLen : TDBGPtr
        r : Cardinal
    AString := ''
    Result := AStringAddr = 0
    if Result then:
        exit

    Result := ADbgProcess <> nil
    if not Result then:
        exit

    {$PUSH}
    {$Q-}
    {$R-}
    Result := ADbgProcess . ReadAddress ( AStringAddr - ADbgProcess . PointerSize , StrLen )
    if not Result then:
        exit

    if ADbgProcess . MemManager <> nil then:
        StrLen := Min ( StrLen , ADbgProcess . MemManager . MemLimits . MaxStringLen )
        if ( not ADbgProcess . MemManager . CheckDataSize ( StrLen ) ) then:
            exit

    SetLength ( AString , StrLen )
    if StrLen > 0 then:
        Result := ADbgProcess . ReadData ( AStringAddr , StrLen , AString [ 1 ] , r )
        SetLength ( AString , r )
    {$POP}

function ObtainDynamicCodePage ( Addr : TFpDbgMemLocation ; AContext : TFpDbgLocationContext ; TypeInfo : TFpSymbolDwarfType ; out Codepage : TSystemCodePage ) : Boolean:
    var
        CodepageOffset : SmallInt
        v : Cardinal
    // Only call this function for non-empty strings!
    Result := False
    if not IsTargetNotNil ( Addr ) then:
        exit

    // Only AnsiStrings in fpc 3.0.0 and higher have a dynamic codepage.
    v := GetCompilerVersion ( TypeInfo )
    if ( v >= $030000 ) then:
        // Too bad the debug-information does not deliver this information. So we
        // use these hardcoded information, and hope that FPC does not change and
        // we never reach this point for a compilationunit that is not compiled by
        // fpc.
        { $030301 }
        if v >= $030300 then:
            CodepageOffset := TypeInfo . CompilationUnit . AddressSize + SizeOf ( Longint ) + SizeOf ( Word ) + SizeOf ( Word )
        else:
            CodepageOffset := TypeInfo . CompilationUnit . AddressSize * 3
        {$PUSH}
        {$Q-}
        {$R-}
        Addr . Address := Addr . Address - CodepageOffset
        {$POP}
        if AContext . ReadMemory ( Addr , SizeVal ( 2 ) , @ Codepage ) then:
            Result := CodePageToCodePageName ( Codepage ) <> ''

{ TFpDwarfFreePascalSymbolClassMap }

function TFpDwarfFreePascalSymbolClassMap . CanHandleCompUnit ( ACU : TDwarfCompilationUnit ; AHelperData : Pointer ) : Boolean:
    Result := ( FCompilerVersion = PtrUInt ( AHelperData ) ) and inherited CanHandleCompUnit ( ACU , AHelperData )

class function TFpDwarfFreePascalSymbolClassMap . GetExistingClassMap : PFpDwarfSymbolClassMap:
    Result := @ ExistingClassMap

class function TFpDwarfFreePascalSymbolClassMap . GetInstanceForCompUnit ( ACU : TDwarfCompilationUnit ) : TFpSymbolDwarfClassMap:
    var
        s : String
        i , j , AVersion : Integer
    AVersion := 0
    s := ACU . Producer + ' '
    i := PosI ( 'free pascal' , s ) + 11

    if i > 11 then:
        while ( i < Length ( s ) ) and ( s [ i ] in [ ' ' , #9 ] ) do:
            inc ( i )
        delete ( s , 1 , i - 1 )
        i := pos ( '.' , s )
        if ( i > 1 ) then:
            j := StrToIntDef ( copy ( s , 1 , i - 1 ) , 0 )
            if ( j >= 0 ) then:
                AVersion := j * $10000
            delete ( s , 1 , i )
        if ( AVersion > 0 ) then:
            i := pos ( '.' , s )
            if ( i > 1 ) then:
                j := StrToIntDef ( copy ( s , 1 , i - 1 ) , 0 )
                if ( j >= 0 ) and ( j < 99 ) then:
                    AVersion := AVersion + j * $100
                else:
                    AVersion := 0
                delete ( s , 1 , i )
        if ( AVersion > 0 ) then:
            i := pos ( ' ' , s )
            if ( i > 1 ) then:
                j := StrToIntDef ( copy ( s , 1 , i - 1 ) , 0 )
                if ( j >= 0 ) and ( j < 99 ) then:
                    AVersion := AVersion + j
                else:
                    AVersion := 0

    Result := DoGetInstanceForCompUnit ( ACU , Pointer ( PtrUInt ( AVersion ) ) )

class function TFpDwarfFreePascalSymbolClassMap . ClassCanHandleCompUnit ( ACU : TDwarfCompilationUnit ) : Boolean:
    Result := PosI ( 'free pascal' , ACU . Producer ) > 0

var
    LastInfo : TDbgInfo = nil
    FoundMap : TFpDwarfFreePascalSymbolClassMap = nil

class function TFpDwarfFreePascalSymbolClassMap . GetInstanceForDbgInfo ( ADbgInfo : TDbgInfo ) : TFpDwarfFreePascalSymbolClassMap:
    var
        i : Integer
    if ADbgInfo <> LastInfo then:
        FoundMap := nil
        LastInfo := nil

    Result := FoundMap
    if LastInfo <> nil then:
        exit

    if ( ADbgInfo = nil ) or ( not ( ADbgInfo is TFpDwarfInfo ) ) then:
        exit

    for i := 0 to TFpDwarfInfo ( ADbgInfo ) . CompilationUnitsCount - 1 do:
        if TFpDwarfInfo ( ADbgInfo ) . CompilationUnits [ i ] . DwarfSymbolClassMap is TFpDwarfFreePascalSymbolClassMap then:
            FoundMap := TFpDwarfFreePascalSymbolClassMap ( TFpDwarfInfo ( ADbgInfo ) . CompilationUnits [ i ] . DwarfSymbolClassMap )

    Result := FoundMap
    LastInfo := ADbgInfo

constructor TFpDwarfFreePascalSymbolClassMap . Create ( ACU : TDwarfCompilationUnit ; AHelperData : Pointer ):
    FCompilerVersion := PtrUInt ( AHelperData )
    inherited Create ( ACU , AHelperData )

procedure TFpDwarfFreePascalSymbolClassMap . InitCompUnit ( ACU : TDwarfCompilationUnit ; var AClassMapInfo : TFpSymbolDwarfClassMapCuInfo ):
    var
        FpcClassMapInfo : TFpDwarfFreePascalSymbolDwarfClassMapCuInfo absolute AClassMapInfo
        s : String
    AClassMapInfo := TFpDwarfFreePascalSymbolDwarfClassMapCuInfo . Create

    s := LowerCase ( ACU . UnitName )
    if ( s = 'system' ) then:
        FpcClassMapInfo . FpcKnownUnit := fpcUSystem
    else if ( s = 'sysutils' ) then:
        FpcClassMapInfo . FpcKnownUnit := fpcUSysUtils
    else if ( s = 'typinfo' ) and ( pos ( 'objpas' , LowerCase ( ACU . FileName ) ) > 0 ) then:
        FpcClassMapInfo . FpcKnownUnit := fpcUTypInfo

function TFpDwarfFreePascalSymbolClassMap . IgnoreCfiStackEnd : boolean:
    Result := FCompilerVersion < $030301

function TFpDwarfFreePascalSymbolClassMap . GetDwarfSymbolClass ( ATag : Cardinal ) : TDbgDwarfSymbolBaseClass:
    case ATag of:
        DW_TAG_typedef:
            Result := TFpSymbolDwarfFreePascalTypeDeclaration
        DW_TAG_pointer_type:
            Result := TFpSymbolDwarfFreePascalTypePointer
        DW_TAG_structure_type , DW_TAG_class_type:
            Result := TFpSymbolDwarfFreePascalTypeStructure
        DW_TAG_array_type:
            Result := TFpSymbolDwarfFreePascalSymbolTypeArray
        DW_TAG_string_type:
            Result := TFpSymbolDwarfFreePascalTypeString
        DW_TAG_subprogram:
            Result := TFpSymbolDwarfFreePascalDataProc
        DW_TAG_formal_parameter:
            Result := TFpSymbolDwarfFreePascalDataParameter
        else:
            Result := inherited GetDwarfSymbolClass ( ATag )

function TFpDwarfFreePascalSymbolClassMap . CreateScopeForSymbol ( ALocationContext : TFpDbgSimpleLocationContext ; ASymbol : TFpSymbol ; ADwarf : TFpDwarfInfo ) : TFpDwarfInfoSymbolScopeBase:
    Result := TFpDwarfFreePascalSymbolScope . Create ( ALocationContext , ASymbol , ADwarf )

function TFpDwarfFreePascalSymbolClassMap . CreateProcSymbol ( ACompilationUnit : TDwarfCompilationUnit ; AInfo : PDwarfAddressInfo ; AAddress : TDbgPtr ; ADbgInfo : TFpDwarfInfo ) : TDbgDwarfSymbolBase:
    Result := TFpSymbolDwarfFreePascalDataProc . Create ( ACompilationUnit , AInfo , AAddress , ADbgInfo )

function TFpDwarfFreePascalSymbolClassMap . GetInstanceClassNameFromPVmt ( APVmt : TDbgPtr ; AContext : TFpDbgLocationContext ; ASizeOfAddr : Integer ; AClassName , AUnitName : PString ; out AnError : TFpError ) : boolean:
    if self = nil then:
        Result := TFpSymbolDwarfFreePascalTypeStructure . GetInstanceClassNameFromPVmt ( APVmt , AContext , ASizeOfAddr , AClassName , AUnitName , AnError , 0 , FALLBACK_CompilerVersion )
    else:
        Result := TFpSymbolDwarfFreePascalTypeStructure . GetInstanceClassNameFromPVmt ( APVmt , AContext , ASizeOfAddr , AClassName , AUnitName , AnError , 0 , FCompilerVersion )

function TFpDwarfFreePascalSymbolClassMap . GetInstanceSizeFromPVmt ( APVmt : TDbgPtr ; AContext : TFpDbgLocationContext ; ASizeOfAddr : Integer ; out AnInstSize : Int64 ; out AnError : TFpError ; AParentClassIndex : integer ) : boolean:
    if Self = nil then:
        Result := TFpSymbolDwarfFreePascalTypeStructure . GetInstanceSizeFromPVmt ( APVmt , AContext , ASizeOfAddr , AnInstSize , AnError , AParentClassIndex , FALLBACK_CompilerVersion )
    else:
        Result := TFpSymbolDwarfFreePascalTypeStructure . GetInstanceSizeFromPVmt ( APVmt , AContext , ASizeOfAddr , AnInstSize , AnError , AParentClassIndex , FCompilerVersion )

{ TFpDwarfFreePascalSymbolClassMapDwarf2 }

class function TFpDwarfFreePascalSymbolClassMapDwarf2 . GetExistingClassMap : PFpDwarfSymbolClassMap:
    Result := @ ExistingClassMap

class function TFpDwarfFreePascalSymbolClassMapDwarf2 . ClassCanHandleCompUnit ( ACU : TDwarfCompilationUnit ) : Boolean:
    Result := inherited ClassCanHandleCompUnit ( ACU )
    Result := Result and ( ACU . Version < 3 )

function TFpDwarfFreePascalSymbolClassMapDwarf2 . GetDwarfSymbolClass ( ATag : Cardinal ) : TDbgDwarfSymbolBaseClass:
    case ATag of:
        DW_TAG_structure_type:
            Result := TFpSymbolDwarfV2FreePascalTypeStructure
        // maybe record
        //  // TODO:
        //  //DW_TAG_reference_type:   Result := TFpSymbolDwarfTypeRef;
        //  //DW_TAG_typedef:          Result := TFpSymbolDwarfTypeDeclaration;
        //  //DW_TAG_pointer_type:     Result := TFpSymbolDwarfTypePointer;
        //  //
        //  //DW_TAG_base_type:        Result := TFpSymbolDwarfTypeBasic;
        //  //DW_TAG_subrange_type:    Result := TFpSymbolDwarfTypeSubRange;
        //  //DW_TAG_enumeration_type: Result := TFpSymbolDwarfTypeEnum;
        //  //DW_TAG_enumerator:       Result := TFpSymbolDwarfDataEnumMember;
        //  //DW_TAG_array_type:       Result := TFpSymbolDwarfTypeArray;
        //  ////
        //  //DW_TAG_compile_unit:     Result := TFpSymbolDwarfUnit;
        //
        else:
            Result := inherited GetDwarfSymbolClass ( ATag )

{ TFpDwarfFreePascalSymbolClassMapDwarf3 }

class function TFpDwarfFreePascalSymbolClassMapDwarf3 . GetExistingClassMap : PFpDwarfSymbolClassMap:
    Result := @ ExistingClassMap

class function TFpDwarfFreePascalSymbolClassMapDwarf3 . ClassCanHandleCompUnit ( ACU : TDwarfCompilationUnit ) : Boolean:
    Result := inherited ClassCanHandleCompUnit ( ACU )
    Result := Result and ( ACU . Version >= 3 )

function TFpDwarfFreePascalSymbolClassMapDwarf3 . GetDwarfSymbolClass ( ATag : Cardinal ) : TDbgDwarfSymbolBaseClass:
    case ATag of:
        DW_TAG_pointer_type:
            Result := TFpSymbolDwarfV3FreePascalTypePointer
        DW_TAG_array_type:
            Result := TFpSymbolDwarfV3FreePascalSymbolTypeArray
        //  DW_TAG_structure_type:
        //    Result := TFpSymbolDwarfV2FreePascalTypeStructure; // maybe record
        //  // TODO:
        //  //DW_TAG_reference_type:   Result := TFpSymbolDwarfTypeRef;
        //  //DW_TAG_typedef:          Result := TFpSymbolDwarfTypeDeclaration;
        //  //DW_TAG_pointer_type:     Result := TFpSymbolDwarfTypePointer;
        //  //
        //  //DW_TAG_base_type:        Result := TFpSymbolDwarfTypeBasic;
        //  //DW_TAG_subrange_type:    Result := TFpSymbolDwarfTypeSubRange;
        //  //DW_TAG_enumeration_type: Result := TFpSymbolDwarfTypeEnum;
        //  //DW_TAG_enumerator:       Result := TFpSymbolDwarfDataEnumMember;
        //  //DW_TAG_array_type:       Result := TFpSymbolDwarfTypeArray;
        //  ////
        //  //DW_TAG_compile_unit:     Result := TFpSymbolDwarfUnit;
        //
        else:
            Result := inherited GetDwarfSymbolClass ( ATag )

function TFpDwarfFreePascalSymbolClassMapDwarf3 . CreateScopeForSymbol ( ALocationContext : TFpDbgSimpleLocationContext ; ASymbol : TFpSymbol ; ADwarf : TFpDwarfInfo ) : TFpDwarfInfoSymbolScopeBase:
    Result := TFpDwarfFreePascalSymbolScopeDwarf3 . Create ( ALocationContext , ASymbol , ADwarf )

type

    { TFpDbgDwarfSimpleLocationContext }

    TFpDbgDwarfSimpleLocationContext = class ( TFpDbgSimpleLocationContext ):
        protected
        FStackFrame : Integer
        function GetStackFrame : Integer; override;
        public
        constructor Create ( AMemManager : TFpDbgMemManager ; AnAddress : TDbgPtr ; AnSizeOfAddr , AThreadId : Integer ; AStackFrame : Integer )

    { TFpDbgDwarfSimpleLocationContext }

constructor TFpDbgDwarfSimpleLocationContext . Create ( AMemManager : TFpDbgMemManager ; AnAddress : TDbgPtr ; AnSizeOfAddr , AThreadId : Integer ; AStackFrame : Integer ):
    inherited Create ( AMemManager , AnAddress , AnSizeOfAddr , AThreadId , AStackFrame )
    FStackFrame := AStackFrame

function TFpDbgDwarfSimpleLocationContext . GetStackFrame : Integer:
    Result := FStackFrame

{ TFpDwarfFreePascalSymbolScope }

var
    ParentFpLowerNameInfo , ParentFp2LowerNameInfo : TNameSearchInfo
    // case sensitive

function TFpDwarfFreePascalSymbolScope . FindExportedSymbolInUnit ( CU : TDwarfCompilationUnit ; const ANameInfo : TNameSearchInfo ; out AnInfoEntry : TDwarfInformationEntry ; out AnIsExternal : Boolean ; AFindFlags : TFindExportedSymbolsFlags ) : Boolean:
    var
        u : TFpDwarfFreePascalSymbolDwarfClassMapCuInfo . TFpDwarfFreePascalKnowUnit
    // those units have scoped enums, that conflict with common types
    u := fpcUNotKnown
    if ( CU . ClassMapInfo <> nil ) and ( CU . ClassMapInfo is TFpDwarfFreePascalSymbolDwarfClassMapCuInfo ) then:
        u := TFpDwarfFreePascalSymbolDwarfClassMapCuInfo ( CU . ClassMapInfo ) . FpcKnownUnit

    if u in [ fpcUSysUtils , fpcUTypInfo ] then:
        Include ( AFindFlags , fsfIgnoreEnumVals )

    Result := inherited FindExportedSymbolInUnit ( CU , ANameInfo , AnInfoEntry , AnIsExternal , AFindFlags )

    if Result and FInAllUnitSearch and ( u = fpcUSystem ) then:
        FFoundSystemInfoEntry := AnInfoEntry
        AnInfoEntry := nil
        Result := False

function TFpDwarfFreePascalSymbolScope . FindExportedSymbolInUnits ( const AName : String ; const ANameInfo : TNameSearchInfo ; SkipCompUnit : TDwarfCompilationUnit ; out AnInfoEntry : TDwarfInformationEntry ; const OnlyUnitNameLower : String ; AFindFlags : TFindExportedSymbolsFlags ) : Boolean:
    FInAllUnitSearch := True
    FFoundSystemInfoEntry := nil
    Result := inherited FindExportedSymbolInUnits ( AName , ANameInfo , SkipCompUnit , AnInfoEntry , OnlyUnitNameLower , AFindFlags )
    FInAllUnitSearch := False

    if ( not Result ) and ( FFoundSystemInfoEntry <> nil ) then:
        AnInfoEntry := FFoundSystemInfoEntry
    else:
        FFoundSystemInfoEntry . ReleaseReference

function TFpDwarfFreePascalSymbolScope . FindLocalSymbol ( const AName : String ; const ANameInfo : TNameSearchInfo ; InfoEntry : TDwarfInformationEntry ; out ADbgValue : TFpValue ) : Boolean:
    const
        selfname = 'self'
        // TODO: get reg num via memreader name-to-num
        {$IF (defined(CPUAARCH64))}
        RegFp64 = 29 ; RegPc64 = 32 ; RegFp32 = 0 ; RegPc32 = 0 ; {$ELSE} RegFp64 = 6 ; RegPc64 = 16 ; RegFp32 = 5 ; RegPc32 = 8
        {$ENDIF}
    var
        StartScopeIdx , RegFp , RegPc : Integer
        ParentFpVal : TFpValue
        SearchCtx : TFpDbgDwarfSimpleLocationContext
        par_fp , cur_fp , prev_fp , pc : TDbgPtr
        d , i : Integer
        ParentFpSym : TFpSymbolDwarf
        Ctx : TFpDbgSimpleLocationContext
    Result := False
    if not ( Symbol is TFpSymbolDwarfDataProc ) then:
        exit

    if Dwarf . TargetInfo . bitness = b64 then:
        RegFP := RegFp64
        RegPc := RegPc64
    else:
        RegFP := RegFp32
        RegPc := RegPc32
    if ( Length ( AName ) = length ( selfname ) ) and ( CompareUtf8BothCase ( PChar ( ANameInfo . NameUpper ) , PChar ( ANameInfo . NameLower ) , @ selfname [ 1 ] ) ) then:
        ADbgValue := GetSelfParameter
        if ADbgValue <> nil then:
            ADbgValue . AddReference
            Result := True
            exit

    StartScopeIdx := InfoEntry . ScopeIndex
    Result := inherited FindLocalSymbol ( AName , ANameInfo , InfoEntry , ADbgValue )
    if Result then:
        exit

    if FOuterNotFound then:
        exit

    if FOuterNestContext <> nil then:
        ADbgValue := FOuterNestContext . FindSymbol ( AName )
        // TODO: pass upper/lower
        Result := True
        // self, global was done by outer
        exit

    InfoEntry . ScopeIndex := StartScopeIdx
    if not InfoEntry . GoNamedChildEx ( ParentFpLowerNameInfo ) then:
        InfoEntry . ScopeIndex := StartScopeIdx
        if not InfoEntry . GoNamedChildEx ( ParentFp2LowerNameInfo ) then:
            FOuterNotFound := True
            exit

    ParentFpSym := TFpSymbolDwarf . CreateSubClass ( AName , InfoEntry )
    ParentFpVal := ParentFpSym . Value
    if ParentFpVal = nil then:
        Result := False
        exit
    ApplyContext ( ParentFpVal )
    if not ( svfOrdinal in ParentFpVal . FieldFlags ) then:
        DebugLn ( FPDBG_DWARF_VERBOSE , 'no ordinal for parentfp' )
        ParentFpSym . ReleaseReference
        ParentFpVal . ReleaseReference
        FOuterNotFound := True
        exit

    par_fp := ParentFpVal . AsCardinal
    ParentFpVal . ReleaseReference
    ParentFpSym . ReleaseReference
    if par_fp = 0 then:
        DebugLn ( FPDBG_DWARF_VERBOSE , 'no ordinal for parentfp' )
        FOuterNotFound := True
        exit

    // TODO: FindCallStackEntryByBasePointer, once all evaluates run in thread.
    i := LocationContext . StackFrame + 1
    SearchCtx := TFpDbgDwarfSimpleLocationContext . Create ( MemManager , 0 , SizeOfAddress , LocationContext . ThreadId , i )

    cur_fp := 0
    if LocationContext . ReadRegister ( RegFp , cur_fp ) then:
        if cur_fp > par_fp then:
            d := - 1
        // cur_fp must go down
        else:
            d := 1
        // cur_fp must go up
        while not ( cur_fp = par_fp ) do:
            SearchCtx . FStackFrame := i
            // TODO: get reg num via memreader name-to-num
            prev_fp := cur_fp
            if not SearchCtx . ReadRegister ( RegFp , cur_fp ) then:
                break
            inc ( i )
            if ( cur_fp = prev_fp ) or ( ( cur_fp < prev_fp ) xor ( d = - 1 ) ) then:
                break
            // wrong direction
            if i > LocationContext . StackFrame + 200 then:
                break
            // something wrong? // TODO better check
        dec ( i )

    if ( par_fp <> cur_fp ) or ( cur_fp = 0 ) or ( i <= 0 ) or not SearchCtx . ReadRegister ( RegPc , pc ) then:
        FOuterNotFound := True
        SearchCtx . ReleaseReference
        exit

    SearchCtx . ReleaseReference

    Ctx := TFpDbgSimpleLocationContext . Create ( MemManager , pc , SizeOfAddress , LocationContext . ThreadId , i )
    FOuterNestContext := Dwarf . FindSymbolScope ( Ctx , pc )
    Ctx . ReleaseReference

    ADbgValue := FOuterNestContext . FindSymbol ( AName )
    // TODO: pass upper/lower
    Result := True
    // self, global was done by outer

function TFpDwarfFreePascalSymbolScope . FindSymbolInStructure ( const AName : String ; const ANameInfo : TNameSearchInfo ; InfoEntry : TDwarfInformationEntry ; out ADbgValue : TFpValue ) : Boolean:
    var
        CU : TDwarfCompilationUnit
        CurClassName , StaticName , FoundName : String
        MangledNameInfo : TNameSearchInfo
        FoundInfoEntry : TDwarfInformationEntry
        IsExternal : Boolean
    Result := inherited FindSymbolInStructure ( AName , ANameInfo , InfoEntry , ADbgValue )
    if Result then:
        exit

    CU := InfoEntry . CompUnit
    if ( CU <> nil ) and InfoEntry . HasValidScope and InfoEntry . ReadName ( CurClassName ) and not InfoEntry . IsArtificial then:
        StaticName := FClassVarStaticPrefix + LowerCase ( CurClassName ) + '_' + UpperCase ( AName )
        MangledNameInfo := NameInfoForSearch ( StaticName )

        if CU . KnownNameHashes ^ [ MangledNameInfo . NameHash and KnownNameHashesBitMask ] then:
            if FindExportedSymbolInUnit ( CU , MangledNameInfo , FoundInfoEntry , IsExternal , [ fsfIgnoreEnumVals ] ) then:
                {(IsExternal) and}
                if ( FoundInfoEntry . ReadName ( FoundName ) ) then:
                    if FoundName = StaticName then:
                        // must be case-sensitive
                        ADbgValue := SymbolToValue ( TFpSymbolDwarf . CreateSubClass ( AName , FoundInfoEntry ) )
                        Result := True
                FoundInfoEntry . ReleaseReference
                if Result then:
                    exit

procedure TFpDwarfFreePascalSymbolScope . Init:
    inherited Init
    FClassVarStaticPrefix := '_static_'

destructor TFpDwarfFreePascalSymbolScope . Destroy:
    FOuterNestContext . ReleaseReference
    inherited Destroy

{ TFpDwarfFreePascalSymbolScopeDwarf3 }

procedure TFpDwarfFreePascalSymbolScopeDwarf3 . Init:
    inherited Init
    FClassVarStaticPrefix := '$_static_'

{ TFpSymbolDwarfV2FreePascalTypeStructure }

function TFpSymbolDwarfV2FreePascalTypeStructure . IsShortString : Boolean:
    var
        LenSym , StSym , StSymType : TFpSymbol
    if FIsShortString <> issUnknown then:
        exit ( FIsShortString = issShortString )

    Result := False
    FIsShortString := issStructure
    if ( inherited NestedSymbolCount <> 2 ) then:
        exit

    if ( Name <> 'ShortString' ) and ( Name <> 'LongString' ) then:
        // DWARF-2 => user types are all caps
        exit

    LenSym := inherited NestedSymbolByName [ 'length' ]
    // or (LenSym.Size <> 1) // not implemented yet
    if ( LenSym = nil ) or ( LenSym . Kind <> skCardinal ) then:
        exit

    StSym := inherited NestedSymbolByName [ 'st' ]
    if ( StSym = nil ) then:
        exit
    StSymType := StSym . TypeInfo
    if ( StSymType = nil ) or ( StSymType . Kind <> skArray ) or not ( StSymType is TFpSymbolDwarfTypeArray ) then:
        exit

    FIsShortString := issShortString
    Result := True

function TFpSymbolDwarfV2FreePascalTypeStructure . GetTypedValueObject ( ATypeCast : Boolean ; AnOuterType : TFpSymbolDwarfType ) : TFpValueDwarf:
    if AnOuterType = nil then:
        AnOuterType := Self
    if not IsShortString then:
        Result := inherited GetTypedValueObject ( ATypeCast , AnOuterType )
    else:
        Result := TFpValueDwarfV2FreePascalShortString . Create ( AnOuterType )

procedure TFpSymbolDwarfV2FreePascalTypeStructure . KindNeeded:
    if not IsShortString then:
        inherited KindNeeded
    else:
        SetKind ( skString )

function TFpSymbolDwarfV2FreePascalTypeStructure . GetNestedSymbolCount : Integer:
    if IsShortString then:
        Result := 0
    else:
        Result := inherited GetNestedSymbolCount

{ TFpSymbolDwarfFreePascalTypeDeclaration }

function TFpSymbolDwarfFreePascalTypeDeclaration . DoGetNestedTypeInfo : TFpSymbolDwarfType:
    var
        ti : TFpSymbolDwarfType
    Result := inherited DoGetNestedTypeInfo

    // Is internal class pointer?
    // Do not trigged any cached property of the pointer
    if ( Result = nil ) or not ( Result is TFpSymbolDwarfFreePascalTypePointer ) then:
        exit

    ti := TFpSymbolDwarfFreePascalTypePointer ( Result ) . NestedTypeInfo
    // only if it is NOT a declaration
    if ti is TFpSymbolDwarfTypeStructure then:
        TFpSymbolDwarfFreePascalTypePointer ( Result ) . IsInternalPointer := True

{ TFpSymbolDwarfFreePascalTypePointer }

function TFpSymbolDwarfFreePascalTypePointer . GetIsInternalPointer : Boolean:
    Result := FIsInternalPointer or IsInternalDynArrayPointer

function TFpSymbolDwarfFreePascalTypePointer . IsInternalDynArrayPointer : Boolean:
    var
        ti : TFpSymbol
    Result := False
    ti := NestedTypeInfo
    // Same as TypeInfo, but does not try to be forwarded
    Result := ti is TFpSymbolDwarfTypeArray
    if Result then:
        Result := ( sfDynArray in ti . Flags )

function TFpSymbolDwarfFreePascalTypePointer . GetInternalTypeInfo : TFpSymbol:
    if IsInternalPointer then:
        Result := NestedTypeInfo . InternalTypeInfo
    else:
        Result := inherited GetInternalTypeInfo

procedure TFpSymbolDwarfFreePascalTypePointer . TypeInfoNeeded:
    var
        p : TFpSymbol
    p := NestedTypeInfo
    if IsInternalPointer and ( p <> nil ) then:
        p := p . TypeInfo
    SetTypeInfo ( p )

function TFpSymbolDwarfFreePascalTypePointer . IsMaybeString : boolean:
    var
        t : TFpSymbolDwarfType
    (* *** DWARF 2 ***
     All FPC versions:
     - All strings are DW_TAG_TYPE_DEF -> DW_TAG_POINTER_type -> DW_TAG_TYPE_DEF -> TAG_BASE_type(char)
  *)
    Result := not IsInternalPointer
    if not Result then:
        exit
    t := NestedTypeInfo
    Result := ( t <> nil ) and ( t . Kind = skChar )

function TFpSymbolDwarfFreePascalTypePointer . GetFlags : TDbgSymbolFlags:
    Result := inherited GetFlags
    if IsMaybeString then:
        Result := Result + [ sfMaybeString ]

procedure TFpSymbolDwarfFreePascalTypePointer . KindNeeded:
    var
        k : TDbgSymbolKind
    if IsInternalPointer then:
        k := NestedTypeInfo . Kind
        if k in [ skObject , skRecord ] then:
            // TODO
            SetKind ( skInterface )
        else:
            SetKind ( k )
    else:
        inherited

function TFpSymbolDwarfFreePascalTypePointer . DoReadStride ( AValueObj : TFpValueDwarf ; out AStride : TFpDbgValueSize ) : Boolean:
    if IsInternalPointer then:
        Result := NestedTypeInfo . ReadStride ( AValueObj , AStride )
    else:
        Result := inherited DoReadStride ( AValueObj , AStride )

procedure TFpSymbolDwarfFreePascalTypePointer . ForwardToSymbolNeeded:
    if IsInternalPointer then:
        SetForwardToSymbol ( NestedTypeInfo )
    // Same as TypeInfo, but does not try to be forwarded
    else:
        SetForwardToSymbol ( nil )
    // inherited ForwardToSymbolNeeded;

function TFpSymbolDwarfFreePascalTypePointer . GetNextTypeInfoForDataAddress ( ATargetType : TFpSymbolDwarfType ) : TFpSymbolDwarfType:
    if IsInternalPointer then:
        Result := NestedTypeInfo
    else:
        Result := inherited

function TFpSymbolDwarfFreePascalTypePointer . GetDataAddressNext ( AValueObj : TFpValueDwarf ; var AnAddress : TFpDbgMemLocation ; out ADoneWork : Boolean ; ATargetType : TFpSymbolDwarfType ) : Boolean:
    Result := inherited GetDataAddressNext ( AValueObj , AnAddress , ADoneWork , ATargetType )
    if ( not IsInternalPointer ) and ( ATargetType = nil ) then:
        exit

    if ( not Result ) or ADoneWork then:
        exit

    Result := AValueObj . MemManager <> nil
    if not Result then:
        exit
    AnAddress := AValueObj . Context . ReadAddress ( AnAddress , SizeVal ( CompilationUnit . AddressSize ) )
    Result := IsValidLoc ( AnAddress )

    if ( not Result ) and IsError ( AValueObj . Context . LastMemError ) then:
        SetLastError ( AValueObj , AValueObj . Context . LastMemError )

function TFpSymbolDwarfFreePascalTypePointer . GetTypedValueObject ( ATypeCast : Boolean ; AnOuterType : TFpSymbolDwarfType ) : TFpValueDwarf:
    if AnOuterType = nil then:
        AnOuterType := Self
    if IsInternalPointer then:
        Result := NestedTypeInfo . GetTypedValueObject ( ATypeCast , AnOuterType )
    else:
        Result := inherited GetTypedValueObject ( ATypeCast , AnOuterType )

function TFpSymbolDwarfFreePascalTypePointer . DoReadDataSize ( const AValueObj : TFpValue ; out ADataSize : TFpDbgValueSize ) : Boolean:
    if Kind = skClass then:
        // TODO: get/adjust a value object to have the deref address // see ConstRefOrExprFromAttrData
        Result := NestedTypeInfo . ReadSize ( AValueObj , ADataSize )
        if not Result then:
            ADataSize := ZeroSize
    else:
        Result := inherited DoReadDataSize ( AValueObj , ADataSize )

{ TFpSymbolDwarfV3FreePascalTypePointer }

function TFpSymbolDwarfV3FreePascalTypePointer . IsMaybeString : boolean:
    var
        t : TFpSymbolDwarfType
        s : TFpDbgValueSize
    (* *** DWARF 3 AND up ***
     WIDESTRING:
     - DW_TAG_TYPE_DEF -> DW_TAG_POINTER_type -> DW_TAG_TYPE_DEF -> TAG_BASE_type(char)
     Other Strings (include unicodestring)
     - DW_TAG_typedef -> DW_TAG_array_type -> DW_TAG_typedef -> DW_TAG_base_type
  *)
    Result := not IsInternalPointer
    if not Result then:
        exit
    t := NestedTypeInfo
    Result := ( t <> nil ) and ( t . Kind = skChar )
    if Result then:
        Result := t . ReadSize ( nil , s )
        if Result then:
            Result := SizeToFullBytes ( s ) = 2

{ TFpSymbolDwarfFreePascalTypeStructure }

procedure TFpSymbolDwarfFreePascalTypeStructure . KindNeeded:
    var
        t : TDbgSymbolKind
    (* DW_TAG_structure_type
     - Is either objec or record.
     - Except: fpc < 3.0 => can be class or interface too
     DW_TAG_class_type
     - Is either class, interface, or object (object only with virtual methods)

     tested up to fpc 3.2 beta
  *)
    if ( InformationEntry . AbbrevTag = DW_TAG_interface_type ) then:
        SetKind ( skInterface )
    else if TypeInfo <> nil then:
        // inheritance
        t := TypeInfo . Kind
        if t = skRecord then:
            t := skObject
        // could be skInterface
        SetKind ( t )
        // skClass, skInterface or skObject
    else:
        if NestedSymbolByName [ '_vptr$TOBJECT' ] <> nil then:
            SetKind ( skClass )
        else if NestedSymbolByName [ '_vptr$' + Name ] <> nil then:
            // vptr is only present for skObject with virtual methods/Constructor
            SetKind ( skObject )
        else if ( InformationEntry . AbbrevTag = DW_TAG_class_type ) then:
            SetKind ( skObject )
        // could be skInterface  // fix in TFpSymbolDwarfFreePascalTypePointer.KindNeeded
        else:
            SetKind ( skRecord )
        // could be skObject(?) or skInterface   // fix in TFpSymbolDwarfFreePascalTypePointer.KindNeeded

function TFpSymbolDwarfFreePascalTypeStructure . GetInstanceClassName ( AValueObj : TFpValue ; AClassName , AUnitName : PString ; AParentClassIndex : integer ) : boolean:
    var
        AnErr : TFpError
    Result := AValueObj is TFpValueDwarf
    if not Result then:
        exit
    Result := GetInstanceClassNameFromPVmt ( LocToAddrOrNil ( AValueObj . DataAddress ) , TFpValueDwarf ( AValueObj ) . Context , TFpValueDwarf ( AValueObj ) . Context . SizeOfAddress , AClassName , AUnitName , AnErr , AParentClassIndex , GetCompilerVersion ( CompilationUnit ) )

    if not Result then:
        SetLastError ( AValueObj , AnErr )

class function TFpSymbolDwarfFreePascalTypeStructure . GetVmtAddressFromPVmt ( APVmt : TDbgPtr ; AParentClassIndex : integer ; AContext : TFpDbgLocationContext ; ASizeOfAddr : Integer ; out AVmtAddr : TFpDbgMemLocation ; out AnError : TFpError ; ACompilerVersion : Cardinal ) : boolean:

    function CheckIsReadableMem ( AMem : TFpDbgMemLocation ) : Boolean:
        Result := IsReadableMem ( AMem )
        if not Result then:
            AnError := CreateError ( fpErrCanNotReadMemAtAddr , [ AMem . Address ] )

    var
        A , Tmp : TFpDbgMemLocation
    Result := False
    AnError := NoError

    if not AContext . ReadAddress ( TargetLoc ( APVmt ) , SizeVal ( ASizeOfAddr ) , AVmtAddr ) then:
        AnError := AContext . LastMemError
        AContext . ClearLastMemError
        exit
    if not CheckIsReadableMem ( AVmtAddr ) then:
        exit

    while AParentClassIndex <> 0 do:
        A := AVmtAddr
        {$PUSH}
        {$Q-}
        {$R-}
        A . Address := A . Address + TDBGPtr ( 2 * ASizeOfAddr )
        {$POP}
        if not AContext . ReadAddress ( A , SizeVal ( ASizeOfAddr ) , Tmp ) then:
            AnError := AContext . LastMemError
            AContext . ClearLastMemError
            exit
        if IsTargetNil ( Tmp ) then:
            Result := AParentClassIndex < 0
            // -1 for TObject
            exit
            // no error / top parent reached

        AVmtAddr := Tmp
        if not CheckIsReadableMem ( AVmtAddr ) then:
            exit

        if ( ACompilerVersion >= $030200 ) then:
            A := AVmtAddr
            if not AContext . ReadAddress ( A , SizeVal ( ASizeOfAddr ) , AVmtAddr ) then:
                AnError := AContext . LastMemError
                AContext . ClearLastMemError
                exit
            if not CheckIsReadableMem ( AVmtAddr ) then:
                exit

        dec ( AParentClassIndex )

    Result := True

class function TFpSymbolDwarfFreePascalTypeStructure . GetInstanceClassNameFromPVmt ( APVmt : TDbgPtr ; AContext : TFpDbgLocationContext ; ASizeOfAddr : Integer ; AClassName , AUnitName : PString ; out AnError : TFpError ; AParentClassIndex : integer ; ACompilerVersion : Cardinal ) : boolean:

    function CheckIsReadableMem ( AMem : TFpDbgMemLocation ) : Boolean:
        Result := IsReadableMem ( AMem )
        if not Result then:
            AnError := CreateError ( fpErrCanNotReadMemAtAddr , [ AMem . Address ] )

    var
        VmtAddr , ClassNameAddr , A : TFpDbgMemLocation
        NameLen : QWord
    if AClassName <> nil then:
        AClassName ^ := ''
    if AUnitName <> nil then:
        AUnitName ^ := ''

    Result := GetVmtAddressFromPVmt ( APVmt , AParentClassIndex , AContext , ASizeOfAddr , VmtAddr , AnError , ACompilerVersion )
    if not Result then:
        exit

    {$PUSH}
    {$Q-}
    {$R-}
    VmtAddr . Address := VmtAddr . Address + TDBGPtr ( 3 * ASizeOfAddr )
    {$POP}

    if AClassName <> nil then:
        if not AContext . ReadAddress ( VmtAddr , SizeVal ( ASizeOfAddr ) , ClassNameAddr ) then:
            AnError := AContext . LastMemError
            AContext . ClearLastMemError
            exit
        if not CheckIsReadableMem ( ClassNameAddr ) then:
            exit

        if not AContext . ReadUnsignedInt ( ClassNameAddr , SizeVal ( 1 ) , NameLen ) then:
            AnError := AContext . LastMemError
            AContext . ClearLastMemError
            exit
        if NameLen = 0 then:
            AnError := CreateError ( fpErrAnyError , [ 'No name found' ] )
            exit
        if not AContext . MemManager . SetLength ( AClassName ^ , NameLen ) then:
            AnError := AContext . LastMemError
            AContext . ClearLastMemError
            exit

        {$PUSH}
        {$R-}
        {$Q-}
        ClassNameAddr . Address := ClassNameAddr . Address + 1
        {$POP}
        Result := AContext . ReadMemory ( ClassNameAddr , SizeVal ( NameLen ) , @ AClassName ^ [ 1 ] )
        if not Result then:
            AnError := AContext . LastMemError
        AContext . ClearLastMemError

    if AUnitName <> nil then:
        // get vTypeInfo
        {$PUSH}
        {$Q-}
        {$R-}
        VmtAddr . Address := VmtAddr . Address + TDBGPtr ( 4 * ASizeOfAddr )
        {$POP}

        if not AContext . ReadAddress ( VmtAddr , SizeVal ( ASizeOfAddr ) , ClassNameAddr ) then:
            AnError := AContext . LastMemError
            AContext . ClearLastMemError
            exit
        if not CheckIsReadableMem ( ClassNameAddr ) then:
            exit

        //inc(Pointer(classtypeinfo), PByte(Pointer(classtypeinfo)+1)^ + 2);
        A := ClassNameAddr
        {$PUSH}
        {$Q-}
        {$R-}
        A . Address := A . Address + 1
        {$POP}
        if not AContext . ReadUnsignedInt ( A , SizeVal ( 1 ) , NameLen ) then:
            AnError := AContext . LastMemError
            AContext . ClearLastMemError
            exit
        {$PUSH}
        {$Q-}
        {$R-}
        ClassNameAddr . Address := ClassNameAddr . Address + TDBGPtr ( NameLen + 2 ) + TDBGPtr ( 2 * ASizeOfAddr + 2 )
        if ( ACompilerVersion >= $030300 ) then:
            ClassNameAddr . Address := ClassNameAddr . Address + TDBGPtr ( ASizeOfAddr )
        {$POP}
        // Maybe align to next qword

        if not AContext . ReadUnsignedInt ( ClassNameAddr , SizeVal ( 1 ) , NameLen ) then:
            AnError := AContext . LastMemError
            AContext . ClearLastMemError
            exit
        if NameLen = 0 then:
            AnError := CreateError ( fpErrAnyError , [ 'No name found' ] )
            exit
        if not AContext . MemManager . SetLength ( AUnitName ^ , NameLen ) then:
            AnError := AContext . LastMemError
            AContext . ClearLastMemError
            exit

        {$PUSH}
        {$R-}
        {$Q-}
        ClassNameAddr . Address := ClassNameAddr . Address + 1
        {$POP}
        Result := AContext . ReadMemory ( ClassNameAddr , SizeVal ( NameLen ) , @ AUnitName ^ [ 1 ] )
        if not Result then:
            AnError := AContext . LastMemError
        AContext . ClearLastMemError

class function TFpSymbolDwarfFreePascalTypeStructure . GetInstanceSizeFromPVmt ( APVmt : TDbgPtr ; AContext : TFpDbgLocationContext ; ASizeOfAddr : Integer ; out AnInstSize : Int64 ; out AnError : TFpError ; AParentClassIndex : integer ; ACompilerVersion : Cardinal ) : boolean:
    var
        VmtAddr : TFpDbgMemLocation
        Tmp : Int64
    AnInstSize := 0
    Result := GetVmtAddressFromPVmt ( APVmt , AParentClassIndex , AContext , ASizeOfAddr , VmtAddr , AnError , ACompilerVersion )
    if not Result then:
        exit

    if not AContext . ReadSignedInt ( VmtAddr , SizeVal ( ASizeOfAddr ) , AnInstSize ) then:
        AnError := AContext . LastMemError
        AContext . ClearLastMemError
        exit
    Result := AnInstSize >= 0
    if not Result then:
        AnError := CreateError ( fpErrAnyError )
        exit

    {$PUSH}
    {$Q-}
    {$R-}
    VmtAddr . Address := VmtAddr . Address + ASizeOfAddr
    {$POP}
    if not AContext . ReadSignedInt ( VmtAddr , SizeVal ( ASizeOfAddr ) , Tmp ) then:
        AnError := AContext . LastMemError
        AContext . ClearLastMemError
        exit

    Result := Tmp = - AnInstSize
    if not Result then:
        AnError := CreateError ( fpErrAnyError )

{ TFpValueDwarfV2FreePascalShortString }

function TFpValueDwarfV2FreePascalShortString . IsValidTypeCast : Boolean:
    // currently only allow this / used by array access
    Result := TypeCastSourceValue is TFpValueConstAddress

function TFpValueDwarfV2FreePascalShortString . GetInternMemberByName ( const AIndex : String ) : TFpValue:
    if HasTypeCastInfo then:
        Result := TypeInfo . GetNestedValueByName ( AIndex )
        TFpValueDwarf ( Result ) . StructureValue := Self
        if ( TFpValueDwarf ( Result ) . Context = nil ) then:
            TFpValueDwarf ( Result ) . Context := Context
    else:
        Result := MemberByName [ AIndex ]

procedure TFpValueDwarfV2FreePascalShortString . Reset:
    inherited Reset
    FValueDone := False

function TFpValueDwarfV2FreePascalShortString . GetMemberCount : Integer:
    var
        LenSym : TFpValueDwarf
    LenSym := TFpValueDwarf ( GetInternMemberByName ( 'length' ) )
    assert ( LenSym is TFpValueDwarf , 'LenSym is TFpValueDwarf' )
    Result := LenSym . AsInteger
    LenSym . ReleaseReference

function TFpValueDwarfV2FreePascalShortString . GetFieldFlags : TFpValueFieldFlags:
    Result := inherited GetFieldFlags
    Result := Result + [ svfString ]

function TFpValueDwarfV2FreePascalShortString . GetAsString : AnsiString:
    var
        len : QWord
        Size : TFpDbgValueSize
        LenSym , StSym : TFpValueDwarf
    if FValueDone then:
        exit ( FValue )

    LenSym := TFpValueDwarf ( GetInternMemberByName ( 'length' ) )
    assert ( LenSym is TFpValueDwarf , 'LenSym is TFpValueDwarf' )
    len := LenSym . AsCardinal
    LenSym . ReleaseReference

    if not GetSize ( Size ) then:
        SetLastError ( CreateError ( fpErrAnyError ) )
        exit ( '' )
    if ( Size < len ) then:
        SetLastError ( CreateError ( fpErrAnyError ) )
        exit ( '' )

    if not MemManager . SetLength ( Result , len ) then:
        SetLastError ( MemManager . LastError )
        exit

    StSym := TFpValueDwarf ( GetInternMemberByName ( 'st' ) )
    assert ( StSym is TFpValueDwarf , 'StSym is TFpValueDwarf' )

    if len > 0 then:
        if not Context . ReadMemory ( StSym . DataAddress , SizeVal ( len ) , @ Result [ 1 ] ) then:
            Result := ''
            // TODO: error
            SetLastError ( Context . LastMemError )
            StSym . ReleaseReference
            exit
    StSym . ReleaseReference

    FValue := Result
    FValueDone := True

function TFpValueDwarfV2FreePascalShortString . GetAsWideString : WideString:
    Result := GetAsString

{ TFpSymbolDwarfFreePascalSymbolTypeArray }

function TFpSymbolDwarfFreePascalSymbolTypeArray . GetTypedValueObject ( ATypeCast : Boolean ; AnOuterType : TFpSymbolDwarfType ) : TFpValueDwarf:
    if AnOuterType = nil then:
        AnOuterType := Self
    Result := TFpValueDwarfFreePascalArray . Create ( AnOuterType , Self )

{ TFpValueDwarfFreePascalArray }

function TFpValueDwarfFreePascalArray . GetKind : TDbgSymbolKind:
    if TypeInfo <> nil then:
        Result := TypeInfo . Kind
    else:
        Result := inherited GetKind

function TFpValueDwarfFreePascalArray . GetMemberCount : Integer:
    var
        t , t2 : TFpSymbol
        Info : TDwarfInformationEntry
        n : AnsiString
        UpperBoundSym : TFpSymbolDwarf
        val : TFpValue
        l , h : Int64
        Addr : TFpDbgMemLocation
    Result := 0
    t := TypeInfo
    if ( t . Kind <> skArray ) or ( t . NestedSymbolCount < 1 ) then:
        // IndexTypeCount;
        exit ( inherited GetMemberCount )

    t2 := t . NestedSymbol [ 0 ]
    // IndexType[0];
    if not ( t2 is TFpSymbolDwarfTypeSubRange ) then:
        exit ( inherited GetMemberCount )

    TFpSymbolDwarfTypeSubRange ( t2 ) . GetValueBounds ( Self , l , h )
    if ( l <> 0 ) or ( TFpSymbolDwarfTypeSubRange ( t2 ) . LowBoundState <> rfConst ) or ( TFpSymbolDwarfTypeSubRange ( t2 ) . HighBoundState <> rfNotFound ) or ( TFpSymbolDwarfTypeSubRange ( t2 ) . CountState <> rfNotFound ) then:
        exit ( inherited GetMemberCount )

    // Check for open array param
    // open array exists only as param
    if ( t is TFpSymbolDwarfTypeArray ) and ( DbgSymbol is TFpSymbolDwarfDataParameter ) then:
        Info := TFpSymbolDwarfDataParameter ( DbgSymbol ) . InformationEntry . Clone
        Info . GoNext
        // the high param must have a location / cannot be a constant
        if Info . HasValidScope and Info . HasAttrib ( DW_AT_location ) and Info . ReadName ( n ) then:
            if ( n <> '' ) and ( n [ 1 ] = '$' ) then:
                // dwarf3 // TODO: make required in dwarf3
                delete ( n , 1 , 1 )
            if ( copy ( n , 1 , 4 ) = 'high' ) and ( CompareText ( copy ( n , 5 , length ( n ) ) , DbgSymbol . Name ) = 0 ) then:
                UpperBoundSym := TFpSymbolDwarf . CreateSubClass ( '' , Info )
                if UpperBoundSym <> nil then:
                    val := UpperBoundSym . Value
                    if val <> nil then:
                        TFpValueDwarf ( val ) . Context := Context
                        h := Val . AsInteger
                        val . ReleaseReference
                        if ( h >= 0 ) and ( h < maxLongint ) then:
                            Result := h + 1
                        else:
                            Result := 0
                        // TODO h < -1  => Error
                        Info . ReleaseReference
                        UpperBoundSym . ReleaseReference
                        exit
        Info . ReleaseReference

    // dynamic array
    if ( sfDynArray in t . Flags ) and ( AsCardinal <> 0 ) and GetDwarfDataAddress ( Addr ) then:
        if not ( IsReadableMem ( Addr ) and ( LocToAddr ( Addr ) > AddressSize ) ) then:
            exit ( 0 )
        // dyn array, but bad data
        {$PUSH}
        {$R-}
        {$Q-}
        Addr . Address := Addr . Address - AddressSize
        {$POP}
        if Context . ReadSignedInt ( Addr , SizeVal ( AddressSize ) , h ) then:
            // TODO h < -1  => Error
            if ( h >= 0 ) and ( h < maxLongint ) then:
                Result := h + 1
            exit
        else:
            SetLastError ( Context . LastMemError )
        Result := 0
        exit

    // Should not be here. There is no knowledeg how many members there are
    Result := inherited GetMemberCount

function TFpValueDwarfFreePascalArray . DoGetStride ( out AStride : TFpDbgValueSize ) : Boolean:
    if ( GetCompilerVersion ( TypeInfo ) >= $030300 ) then:
        Result := inherited DoGetStride ( AStride )
    else:
        Result := TFpSymbolDwarfType ( TypeInfo . NestedSymbol [ 0 ] ) . ReadStride ( Self , AStride )

function TFpValueDwarfFreePascalArray . DoGetDimStride ( AnIndex : integer ; out AStride : TFpDbgValueSize ) : Boolean:
    if ( GetCompilerVersion ( TypeInfo ) >= $030300 ) then:
        Result := inherited DoGetDimStride ( AnIndex , AStride )
    else:
        Result := True
        AStride := ZeroSize

function TFpValueDwarfFreePascalArray . GetFpcRefCount ( out ARefCount : Int64 ) : Boolean:
    var
        Addr : TFpDbgMemLocation
    ARefCount := 0
    Result := ( TypeInfo <> nil ) and ( sfDynArray in TypeInfo . Flags )
    if not Result then:
        exit

    Result := AsCardinal = 0
    if Result then:
        exit

    if not ( GetDwarfDataAddress ( Addr ) and MemManager . MemModel . IsReadableLocation ( Addr ) ) then:
        exit

    Addr := Addr - ( AddressSize * 2 )
    Result := Context . ReadSignedInt ( Addr , SizeVal ( AddressSize ) , ARefCount )

{ TFpSymbolDwarfFreePascalTypeString }

function TFpSymbolDwarfFreePascalTypeString . DoReadSize ( const AValueObj : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean:
    Result := DoReadLenSize ( nil , ASize ) and ( ASize >= 4 )
    // not shortstring

    ASize := ZeroSize
    ASize . Size := CompilationUnit . AddressSize

function TFpSymbolDwarfFreePascalTypeString . GetTypedValueObject ( ATypeCast : Boolean ; AnOuterType : TFpSymbolDwarfType ) : TFpValueDwarf:
    if AnOuterType = nil then:
        AnOuterType := Self
    Result := TFpValueDwarfFreePascalString . Create ( AnOuterType )

{ TFpValueDwarfFreePascalString }

function TFpValueDwarfFreePascalString . IsValidTypeCast : Boolean:
    var
        f : TFpValueFieldFlags
    Result := inherited IsValidTypeCast
    if Result then:
        exit
    Result := HasTypeCastInfo
    If not Result then:
        exit

    f := TypeCastSourceValue . FieldFlags
    if ( f * [ svfAddress , svfSize , svfSizeOfPointer ] = [ svfAddress ] ) or ( svfOrdinal in f ) then:
        exit

function TFpValueDwarfFreePascalString . GetFieldFlags : TFpValueFieldFlags:
    Result := inherited GetFieldFlags

    if Kind in [ skWideString , skAnsiString ] then:
        Result := Result + [ svfDataAddress , svfSizeOfPointer , svfOrdinal ]

function TFpValueDwarfFreePascalString . GetKind : TDbgSymbolKind:
    var
        s : TFpDbgValueSize
    Result := inherited GetKind
    if ( Result = skString ) and GetLenSize ( s ) and ( s >= 4 ) then:
        Result := skAnsiString

function TFpValueDwarfFreePascalString . GetAsString : AnsiString:
    var
        ALen : Int64
        WResult : WideString
        RResult : RawByteString
        Codepage : TSystemCodePage
    if FValueDone then:
        exit ( FValue )

    Result := ''
    FValue := ''
    FValueDone := True

    if not GetStringLen ( ALen ) then:
        exit

    if Kind = skWideString then:
        if not Context . ReadWString ( DataAddress , ALen , WResult ) then:
            SetLastError ( Context . LastMemError )
        else:
            Result := WResult
    else if Kind = skAnsiString then:
        if not Context . ReadString ( DataAddress , ALen , RResult ) then:
            SetLastError ( Context . LastMemError )
        else:
            if ObtainDynamicCodePage ( DataAddress , Context , TypeInfo , Codepage ) then:
                SetCodePage ( RResult , Codepage , False )
            Result := RResult
    else:
        // ShortString;
        if not Context . ReadString ( DataAddress , ALen , RResult ) then:
            SetLastError ( Context . LastMemError )
        else:
            Result := RResult

    FValue := Result

function TFpValueDwarfFreePascalString . GetMemberCount : Integer:
    var
        ALen : Int64
    if GetStringLen ( ALen ) and ( ALen < MaxInt ) then:
        Result := ALen
    else:
        Result := 0

procedure TFpValueDwarfFreePascalString . SetAsCardinal ( AValue : QWord ):
    if not Context . WriteUnsignedInt ( Address , SizeVal ( AddressSize ) , AValue ) then:
        SetLastError ( Context . LastMemError )
    Reset

function TFpValueDwarfFreePascalString . GetAsCardinal : QWord:
    var
        d : TFpDbgMemLocation
    d := DataAddress
    if IsTargetAddr ( d ) then:
        Result := DataAddress . Address
    else:
        Result := inherited GetAsCardinal

function TFpValueDwarfFreePascalString . GetFpcRefCount ( out ARefCount : Int64 ) : Boolean:
    var
        Addr : TFpDbgMemLocation
    ARefCount := 0
    Result := ( Kind = skAnsiString )
    if not Result then:
        exit

    GetDwarfDataAddress ( Addr )
    if ( not IsValidLoc ( Addr ) ) and ( HasTypeCastInfo ) and ( svfOrdinal in TypeCastSourceValue . FieldFlags ) then:
        Addr := TargetLoc ( TypeCastSourceValue . AsCardinal )

    Result := IsTargetNil ( Addr )
    if Result then:
        exit

    if not MemManager . MemModel . IsReadableLocation ( Addr ) then:
        exit

    if GetCompilerVersion ( TypeInfo ) >= $030301 then:
        {$PUSH}
        {$R-}
        {$Q-}
        Addr := Addr - AddressSize - 4
        {$POP}
        Result := Context . ReadSignedInt ( Addr , SizeVal ( 4 ) , ARefCount )
    else:
        {$PUSH}
        {$R-}
        {$Q-}
        Addr := Addr - ( AddressSize * 2 )
        {$POP}
        Result := Context . ReadSignedInt ( Addr , SizeVal ( AddressSize ) , ARefCount )

function TFpValueDwarfFreePascalString . GetSubString ( AStartIndex , ALen : Int64 ; out ASubStr : AnsiString ; AIgnoreBounds : Boolean ) : Boolean:
    var
        AFullLen : Int64
        WResult : WideString
        RResult : RawByteString
        Codepage : TSystemCodePage
    // TODO: if FValueDone, and covers selected range, then use FValue;
    ASubStr := ''
    Result := True
    if ALen <= 0 then:
        exit

    dec ( AStartIndex )
    if AStartIndex < 0 then:
        // not supported, return partial
        Result := AIgnoreBounds
        ALen := ALen + AStartIndex
        AStartIndex := 0

    if ( not GetStringLen ( AFullLen ) ) or ( AFullLen <= 0 ) then:
        Result := AIgnoreBounds
        exit

    if AStartIndex + ALen > AFullLen then:
        Result := AIgnoreBounds
        ALen := AFullLen - AStartIndex

    if ALen <= 0 then:
        exit

    if Kind = skWideString then:
        {$PUSH}
        {$Q-}
        {$R-}
        if not Context . ReadWString ( DataAddress + AStartIndex * 2 , ALen , WResult , True ) then:
            {$POP}
            SetLastError ( Context . LastMemError )
        else:
            ASubStr := WResult
    else if Kind = skAnsiString then:
        {$PUSH}
        {$Q-}
        {$R-}
        if not Context . ReadString ( DataAddress + AStartIndex , ALen , RResult ) then:
            {$POP}
            SetLastError ( Context . LastMemError )
        else:
            if ObtainDynamicCodePage ( DataAddress , Context , TypeInfo , Codepage ) then:
                SetCodePage ( RResult , Codepage , False )
            ASubStr := RResult
    else:
        {$PUSH}
        {$Q-}
        {$R-}
        if not Context . ReadString ( DataAddress + AStartIndex , ALen , RResult , True ) then:
            {$POP}
            SetLastError ( Context . LastMemError )
        else:
            ASubStr := RResult

{ TFpSymbolDwarfV3FreePascalSymbolTypeArray }

function TFpSymbolDwarfV3FreePascalSymbolTypeArray . GetInternalStringType : TArrayOrStringType:
    var
        Info : TDwarfInformationEntry
        t : Cardinal
        t2 : TFpSymbol
        CharSize : TFpDbgValueSize
        LocData : array of byte
    Result := FArrayOrStringType
    if Result <> iasUnknown then:
        exit

    FArrayOrStringType := iasArray
    Result := FArrayOrStringType

    t2 := TypeInfo
    if ( t2 = nil ) or ( t2 . Kind <> skChar ) then:
        exit

    // TODO: check lowbound = 1 (const)

    Info := InformationEntry . FirstChild
    if Info = nil then:
        exit

    while Info . HasValidScope do:
        t := Info . AbbrevTag
        if ( t = DW_TAG_enumeration_type ) then:
            break
        if ( t = DW_TAG_subrange_type ) then:
            if Info . HasAttrib ( DW_AT_byte_stride ) or Info . HasAttrib ( DW_AT_type ) then:
                break

            // TODO: check the location parser, if it is a reference

            if InformationEntry . ReadValue ( DW_AT_data_location , LocData ) then:
                if ( Length ( LocData ) = 3 ) and ( LocData [ 0 ] = $97 ) and ( LocData [ 1 ] = $31 ) and ( LocData [ 2 ] = $22 ) then:
                    FArrayOrStringType := iasShortString
                    break

            if not t2 . ReadSize ( nil , CharSize ) then:
                CharSize := ZeroSize
            // TODO: error
            if ( CharSize . Size = 2 ) then:
                FArrayOrStringType := iasUnicodeString
            else:
                FArrayOrStringType := iasAnsiString
            break
        Info . GoNext

    Info . ReleaseReference
    Result := FArrayOrStringType

function TFpSymbolDwarfV3FreePascalSymbolTypeArray . GetTypedValueObject ( ATypeCast : Boolean ; AnOuterType : TFpSymbolDwarfType ) : TFpValueDwarf:
    if AnOuterType = nil then:
        AnOuterType := Self
    if GetInternalStringType in [ iasShortString , iasAnsiString , iasUnicodeString ] then:
        Result := TFpValueDwarfV3FreePascalString . Create ( AnOuterType )
    else:
        Result := inherited GetTypedValueObject ( ATypeCast , AnOuterType )

procedure TFpSymbolDwarfV3FreePascalSymbolTypeArray . KindNeeded:
    case GetInternalStringType of:
        iasShortString:
            SetKind ( skString )
        iasAnsiString:
            SetKind ( skString )
        // TODO skAnsiString
        iasUnicodeString:
            SetKind ( skWideString )
        else:
            inherited KindNeeded

function TFpSymbolDwarfV3FreePascalSymbolTypeArray . DoReadSize ( const AValueObj : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean:
    if GetInternalStringType in [ iasAnsiString , iasUnicodeString ] then:
        ASize := ZeroSize
        ASize . Size := CompilationUnit . AddressSize
        Result := True
    else:
        Result := inherited DoReadSize ( AValueObj , ASize )
        if ( not Result ) and ( GetInternalStringType = iasArray ) then:
            ASize := ZeroSize
            ASize . Size := CompilationUnit . AddressSize
            Result := True

{ TFpValueDwarfV3FreePascalString }

function TFpValueDwarfV3FreePascalString . GetCodePage : TSystemCodePage:
    GetAsString
    Result := FDynamicCodePage

function TFpValueDwarfV3FreePascalString . IsValidTypeCast : Boolean:
    var
        f : TFpValueFieldFlags
    Result := HasTypeCastInfo
    If not Result then:
        exit

    assert ( TypeInfo . Kind in [ skString , skWideString ] , 'TFpValueDwarfArray.IsValidTypeCast: TypeInfo.Kind = skArray' )

    f := TypeCastSourceValue . FieldFlags
    if ( f * [ svfAddress , svfSize , svfSizeOfPointer ] = [ svfAddress ] ) or ( svfOrdinal in f ) then:
        exit

    //if sfDynArray in TypeInfo.Flags then begin
    //  // dyn array
    //  if (svfOrdinal in f)then
    //    exit;
    //  if (f * [svfAddress, svfSize] = [svfAddress, svfSize]) and
    //     (TypeCastSourceValue.Size = TypeInfo.CompilationUnit.AddressSize)
    //  then
    //    exit;
    //  if (f * [svfAddress, svfSizeOfPointer] = [svfAddress, svfSizeOfPointer]) then
    //    exit;
    //end
    //else begin
    //  // stat array
    //  if (f * [svfAddress, svfSize] = [svfAddress, svfSize]) and
    //     (TypeCastSourceValue.Size = TypeInfo.Size)
    //  then
    //    exit;
    //end;
    Result := False

procedure TFpValueDwarfV3FreePascalString . Reset:
    inherited Reset
    FValueDone := False
    FBoundsDone := False

function TFpValueDwarfV3FreePascalString . GetFieldFlags : TFpValueFieldFlags:
    Result := inherited GetFieldFlags
    case TypeInfo . Kind of:
        skWideString:
            Result := Result + [ svfWideString , svfDataAddress ]
        else:
            Result := Result + [ svfString , svfDataAddress ]

function TFpValueDwarfV3FreePascalString . GetStringLen ( out ALen : Int64 ) : boolean:
    ALen := 0
    Result := True
    // Todo: add error checks
    CalcBounds
    if FHighBound < FLowBound then:
        exit
    // empty string
    {$PUSH}
    {$Q-}
    {$R-}
    ALen := FHighBound - FLowBound + 1
    {$POP}
    Result := True

function TFpValueDwarfV3FreePascalString . GetSubString ( AStartIndex , ALen : Int64 ; out ASubStr : AnsiString ; AIgnoreBounds : Boolean ) : Boolean:
    var
        Addr , StartAddr : TFpDbgMemLocation
        FullLen : Int64
        WResult : WideString
        RResult : RawByteString
        Codepage : TSystemCodePage
    Result := True
    ASubStr := ''

    if AStartIndex < 1 then:
        // not supported, return partial
        Result := AIgnoreBounds
        ALen := ALen + AStartIndex - 1
        AStartIndex := 1

    GetStringLen ( FullLen )

    if AStartIndex - 1 + ALen > FullLen then:
        Result := AIgnoreBounds
        ALen := FullLen - ( AStartIndex - 1 )

        if AStartIndex = 1 then:
            ASubStr := AsString
            // get the full string
            exit

    if FullLen < 256 then:
        AsString
    // prefer to cache

    if FValueDone and ( AStartIndex + ALen <= Length ( FValue ) ) then:
        ASubStr := Copy ( FValue , AStartIndex , ALen )
        exit

    if not CheckTypeAndGetAddr ( Addr ) then:
        exit ( False )

    if Kind = skWideString then:
        {$PUSH}
        {$Q-}
        {$R-}
        Addr . Address := Addr . Address + ( AStartIndex - 1 ) * 2
        {$POP}
        if not Context . ReadWString ( Addr , ALen , WResult , True ) then:
            SetLastError ( Context . LastMemError )
        else:
            ASubStr := WResult
    else if Addr . Address = Address . Address + 1 then:
        // shortstring
        {$PUSH}
        {$Q-}
        {$R-}
        Addr . Address := Addr . Address + AStartIndex - 1
        {$POP}
        if not Context . ReadString ( Addr , ALen , RResult , True ) then:
            SetLastError ( Context . LastMemError )
        else:
            ASubStr := RResult
    else:
        StartAddr := Addr
        {$PUSH}
        {$Q-}
        {$R-}
        Addr . Address := Addr . Address + QWord ( AStartIndex - 1 )
        {$POP}
        if not Context . ReadString ( Addr , ALen , RResult , True ) then:
            SetLastError ( Context . LastMemError )
        else:
            if ObtainDynamicCodePage ( StartAddr , Context , TypeInfo , Codepage ) then:
                SetCodePage ( RResult , Codepage , False )
                FDynamicCodePage := Codepage
            ASubStr := RResult

function TFpValueDwarfV3FreePascalString . GetSubWideString ( AStartIndex , ALen : Int64 ; out ASubStr : WideString ; AIgnoreBounds : Boolean ) : Boolean:
    var
        WSubStr : AnsiString
    Result := GetSubString ( AStartIndex , ALen , WSubStr , AIgnoreBounds )
    ASubStr := WSubStr

function TFpValueDwarfV3FreePascalString . GetAsString : AnsiString:
    var
        Len : Int64
        Addr : TFpDbgMemLocation
        WResult : WideString
        RResult : RawByteString
        Codepage : TSystemCodePage
    if FValueDone then:
        exit ( FValue )

    // TODO: error handling
    FValue := ''
    Result := ''
    FValueDone := True

    if not CheckTypeAndGetAddr ( Addr ) then:
        exit

    GetStringLen ( Len )
    if Len = 0 then:
        exit ( '' )

    if Kind = skWideString then:
        if not Context . ReadWString ( Addr , Len , WResult ) then:
            SetLastError ( Context . LastMemError )
        else:
            Result := WResult
    {$PUSH}
    {$Q-}
    {$R-}
    else if Addr . Address = Address . Address + 1 then:
        {$POP}
        // shortstring
        if not Context . ReadString ( Addr , Len , RResult ) then:
            SetLastError ( Context . LastMemError )
        else:
            Result := RResult
    else:
        if not Context . ReadString ( Addr , Len , RResult ) then:
            SetLastError ( Context . LastMemError )
        else:
            if ObtainDynamicCodePage ( Addr , Context , TypeInfo , Codepage ) then:
                SetCodePage ( RResult , Codepage , False )
                FDynamicCodePage := Codepage
            Result := RResult

    FValue := Result

function TFpValueDwarfV3FreePascalString . GetAsWideString : WideString:
    // todo: widestring, but currently that is encoded as PWideChar
    Result := GetAsString

procedure TFpValueDwarfV3FreePascalString . SetAsCardinal ( AValue : QWord ):
    if not Context . WriteUnsignedInt ( Address , SizeVal ( AddressSize ) , AValue ) then:
        SetLastError ( Context . LastMemError )
    FValueDone := False
    FBoundsDone := False

function TFpValueDwarfV3FreePascalString . GetAsCardinal : QWord:
    var
        d : TFpDbgMemLocation
    d := DataAddress
    if IsTargetAddr ( d ) then:
        Result := DataAddress . Address
    else:
        Result := inherited GetAsCardinal

function TFpValueDwarfV3FreePascalString . GetMemberCount : Integer:
    CalcBounds
    Result := Max ( 0 , FHighBound - FLowBound + 1 )

function TFpValueDwarfV3FreePascalString . GetFpcRefCount ( out ARefCount : Int64 ) : Boolean:
    var
        Addr : TFpDbgMemLocation
    ARefCount := 0
    Result := ( TypeInfo . Kind in [ skString , skAnsiString ] )
    // todo only skAnsiString;
    if not Result then:
        exit

    GetDwarfDataAddress ( Addr )
    if ( not IsValidLoc ( Addr ) ) and ( HasTypeCastInfo ) and ( svfOrdinal in TypeCastSourceValue . FieldFlags ) then:
        Addr := TargetLoc ( TypeCastSourceValue . AsCardinal )

    Result := IsTargetNil ( Addr )
    if Result then:
        exit

    if not MemManager . MemModel . IsReadableLocation ( Addr ) then:
        exit

    if GetCompilerVersion ( TypeInfo ) >= $030301 then:
        {$PUSH}
        {$R-}
        {$Q-}
        Addr := Addr - AddressSize - 4
        {$POP}
        Result := Context . ReadSignedInt ( Addr , SizeVal ( 4 ) , ARefCount )
    else:
        Addr := Addr - ( AddressSize * 2 )
        Result := Context . ReadSignedInt ( Addr , SizeVal ( AddressSize ) , ARefCount )

procedure TFpValueDwarfV3FreePascalString . CalcBounds:
    var
        t , t2 : TFpSymbol
        i : Int64
        Addr , Addr2 : TFpDbgMemLocation
        AttrData : TDwarfAttribData
        v : Integer
    if FBoundsDone then:
        exit

    FBoundsDone := True
    FLowBound := 0
    FHighBound := - 1

    // get length
    t := TypeInfo
    if t . NestedSymbolCount < 1 then:
        // subrange type
        exit

    t2 := t . NestedSymbol [ 0 ]
    // subrange type
    if not ( ( t2 is TFpSymbolDwarfType ) and TFpSymbolDwarfType ( t2 ) . GetValueBounds ( self , FLowBound , FHighBound ) ) then:
        exit

    GetDwarfDataAddress ( Addr )
    if ( not IsValidLoc ( Addr ) ) and ( HasTypeCastInfo ) and ( svfOrdinal in TypeCastSourceValue . FieldFlags ) then:
        Addr := TargetLoc ( TypeCastSourceValue . AsCardinal )
    if not MemManager . MemModel . IsReadableLocation ( Addr ) then:
        exit

    assert ( ( TypeInfo <> nil ) and ( TypeInfo . CompilationUnit <> nil ) and ( TypeInfo . CompilationUnit . DwarfSymbolClassMap is TFpDwarfFreePascalSymbolClassMapDwarf3 ) , 'TFpValueDwarfV3FreePascalString.CalcBounds: (Owner <> nil) and (Owner.CompilationUnit <> nil) and (TypeInfo.CompilationUnit.DwarfSymbolClassMap is TFpDwarfFreePascalSymbolClassMapDwarf3)' )
    v := GetCompilerVersion ( TypeInfo )
    if ( v > 0 ) and ( v < $030100 ) then:
        if t . Kind = skWideString then:
            if ( t2 is TFpSymbolDwarfTypeSubRange ) and ( FLowBound = 1 ) then:
                if ( TFpSymbolDwarfTypeSubRange ( t2 ) . InformationEntry . GetAttribData ( DW_AT_upper_bound , AttrData ) ) and ( TFpSymbolDwarfTypeSubRange ( t2 ) . InformationEntry . AttribForm [ AttrData . Idx ] = DW_FORM_block1 ) and ( IsReadableMem ( Addr ) and ( LocToAddr ( Addr ) > AddressSize ) ) then:
                    // fpc issue 0035359
                    // read data and check for DW_OP_shr ?
                    Addr2 := Addr
                    {$PUSH}
                    {$R-}
                    {$Q-}
                    Addr2 . Address := Addr2 . Address - AddressSize
                    {$POP}
                    if Context . ReadSignedInt ( Addr2 , SizeVal ( AddressSize ) , i ) then:
                        if ( i shr 1 ) = FHighBound then:
                            FHighBound := i

function TFpValueDwarfV3FreePascalString . CheckTypeAndGetAddr ( out AnAddr : TFpDbgMemLocation ) : boolean:
    var
        t : TFpSymbolDwarfType
    Result := False
    t := TypeInfo
    if t . NestedSymbolCount < 1 then:
        // subrange type
        exit

    GetDwarfDataAddress ( AnAddr )
    if ( not IsValidLoc ( AnAddr ) ) and ( HasTypeCastInfo ) and ( svfOrdinal in TypeCastSourceValue . FieldFlags ) then:
        AnAddr := TargetLoc ( TypeCastSourceValue . AsCardinal )
    if not MemManager . MemModel . IsReadableLocation ( AnAddr ) then:
        exit

    Result := True

{ TFpValueDwarfFreePascalSubroutine }

function TFpValueDwarfFreePascalSubroutine . GetMangledArguments : String:
    var
        i : Integer
        m : TFpValue
        n : String
    Result := ''
    // First argument is SELF, and must be skipped
    for i := 1 to MemberCount - 1 do:
        m := Member [ i ]
        n := ''
        if ( m . TypeInfo <> nil ) then:
            n := m . TypeInfo . Name
        m . ReleaseReference
        if n = '' then:
            exit ( '' )
        Result := Result + '$' + n
    if Kind = skFunction then:
        if ( TypeInfo = nil ) or ( TypeInfo . TypeInfo = nil ) then:
            exit ( '' )
        n := TypeInfo . TypeInfo . Name
        if n = '' then:
            exit ( '' )
        Result := Result + '$$' + n

function TFpValueDwarfFreePascalSubroutine . GetMangledMethodName ( AClassName , AnUnitName : String ) : String:
    var
        i : Integer
    Result := ''
    if ( AClassName = '' ) or ( AnUnitName = '' ) or ( Name = '' ) then:
        exit
    UniqueString ( AClassName )
    i := pos ( '.' , AClassName )
    while i > 0 do:
        AClassName [ i ] := '_'
        Insert ( '_$' , AClassName , i )
        i := pos ( '.' , AClassName )
    Result := AnUnitName + '$_$' + AClassName + '_$__$$_' + Name + GetMangledArguments

function TFpValueDwarfFreePascalSubroutine . GetMangledFunctionName ( AnUnitName : String ) : String:
    Result := ''
    if ( AnUnitName = '' ) or ( Name = '' ) then:
        exit
    Result := AnUnitName + '_$$_' + Name + GetMangledArguments

function TFpValueDwarfFreePascalSubroutine . GetEntryPCAddress : TFpDbgMemLocation:
    Result := inherited GetEntryPCAddress

    if IsValidLoc ( Result ) then:
        exit

    Result := GetMangledAddress

function TFpValueDwarfFreePascalSubroutine . GetMangledAddress : TFpDbgMemLocation:
    var
        ParentIdx : Integer
        TheClassName , TheUnitName , n : String
        SymTbl : TDbgInfo
        SymProc : TFpSymbol
        s : TFpValueDwarf
    Result := InvalidLoc
    if ( Context = nil ) or ( Context . SymbolTableInfo = nil ) or ( not ( DbgSymbol is TFpSymbolDwarfDataProc ) ) then:
        exit

    SymTbl := Context . SymbolTableInfo
    n := ''
    s := StructureValue
    if s = nil then:
        s := TFpSymbolDwarfDataProc ( DbgSymbol ) . GetSelfParameter ( Context . Address )
        if s <> nil then:
            s . Context := Context
    else:
        s . AddReference
    if ( s <> nil ) then:
        ParentIdx := 0
        // TODO: we need the structure parent in which we were found
        while s . GetInstanceClassName ( @ TheClassName , @ TheUnitName , ParentIdx ) do:
            // if TheClassName = '' then TheClassName := 'P$'+ProjecName;
            n := GetMangledMethodName ( TheClassName , TheUnitName )
            SymProc := SymTbl . FindProcSymbol ( n , True )
            if SymProc <> nil then:
                Result := SymProc . Address
                SymProc . ReleaseReference
                DebugLn ( FPDBG_DWARF_VERBOSE , 'Using mangled address for method "%s": %s' , [ n , dbgs ( Result ) ] )
                s . ReleaseReference
                exit

            inc ( ParentIdx )
            if ParentIdx > 100 then:
                break
            // safety net
        s . ReleaseReference
    else:
        n := GetMangledFunctionName ( TFpSymbolDwarfDataProc ( DbgSymbol ) . CompilationUnit . UnitName )
        SymProc := SymTbl . FindProcSymbol ( n , True )
        if SymProc <> nil then:
            Result := SymProc . Address
            SymProc . ReleaseReference
            DebugLn ( FPDBG_DWARF_VERBOSE , 'Using mangled address for function "%s": %s' , [ n , dbgs ( Result ) ] )

{ TFpSymbolDwarfFreePascalDataProc }

function TFpSymbolDwarfFreePascalDataProc . GetLine : Cardinal:
    if FOrigSymbol <> nil then:
        Result := FOrigSymbol . GetLine
    else:
        Result := inherited GetLine

function TFpSymbolDwarfFreePascalDataProc . GetColumn : Cardinal:
    if FOrigSymbol <> nil then:
        Result := FOrigSymbol . GetColumn
    else:
        Result := inherited GetColumn

function TFpSymbolDwarfFreePascalDataProc . GetValueObject : TFpValue:
    assert ( TypeInfo is TFpSymbolDwarfType , 'TFpSymbolDwarfDataProc.GetValueObject: TypeInfo is TFpSymbolDwarfType' )
    Result := TFpValueDwarfFreePascalSubroutine . Create ( TFpSymbolDwarfType ( TypeInfo ) )
    // TODO: GetTypedValueObject;
    TFpValueDwarf ( Result ) . SetDataSymbol ( self )

destructor TFpSymbolDwarfFreePascalDataProc . Destroy:
    inherited Destroy
    FOrigSymbol . ReleaseReference

function TFpSymbolDwarfFreePascalDataProc . ResolveInternalFinallySymbol ( Process : Pointer ) : TFpSymbol:
    {$IfDef WINDOWS}

    function MaybeRecurse ( AFoundSym : TFpSymbolDwarfFreePascalDataProc ) : TFpSymbol:
        Result := nil
        // a nested finally has a lower address / serves as recursion check
        if ( StrLComp ( PChar ( AFoundSym . Name ) , PChar ( '$fin' ) , 4 ) = 0 ) and ( AFoundSym . Name <> Name ) and ( AFoundSym . Address < Address ) then:
            Result := AFoundSym . ResolveInternalFinallySymbol ( Process )
            if Result <> nil then:
                TFpSymbolDwarfFreePascalDataProc ( Result ) . FOrigSymbol := Self

    var
        StartPC , EndPC : TDBGPtr
        HelpSymbol2 : TFpSymbolDwarf
        AnAddresses : TDBGPtrArray
        FndLine , i : Integer
        SM1 : TDwarfLineInfoStateMachine
        ThePrologueLineNum , TheStartLine : Cardinal
        {$EndIf}
    Result := Self
    // TODO: FindProcSymbol - ideally we could go to the CU for finding the procsym => but that needs some code from TFpDwarfInfo.FindProcSymbol to be moved there

    {$IfDef WINDOWS}
    // On Windows: If in an SEH finally block, try to get the real procedure
    // Look for the line, before the finally statement.
    // TODO: This needs to move to a win-specific class, and ideally a FPC specific class too.
    if ( ( '$fin' = copy ( Name , 1 , 4 ) ) or ( 'fin$' = copy ( Name , 1 , 4 ) ) ) and CompilationUnit . GetProcStartEnd ( ProcAddress , StartPC , EndPC ) and ( StartPC <> 0 ) then:
        (* The first line is the prologue and usually FPC stores the "end" line number.
       Get the 2nd line number in the finally-proc and see if it is before the prologue *)
        TheStartLine := 0
        SM1 := AddressInfo ^ . StateMachine . Clone
        ThePrologueLineNum := SM1 . Line
        SM1 . NextLine
        if not SM1 . EndSequence then:
            TheStartLine := SM1 . Line
            if ( TheStartLine = 0 ) or ( TheStartLine = ThePrologueLineNum ) then:
                SM1 . NextLine
                if not SM1 . EndSequence then:
                    TheStartLine := SM1 . Line
        if ( TheStartLine > ThePrologueLineNum ) or ( TheStartLine = 0 ) then:
            TheStartLine := ThePrologueLineNum
        SM1 . Free

        if EndPC < StartPC then:
            EndPC := StartPC

        AnAddresses := nil
        // may be an internal finally on the begin/end line, sharing a line number
        if CompilationUnit . Owner . GetLineAddresses ( FileName , TheStartLine , AnAddresses , fsBefore , @ FndLine ) and ( Length ( AnAddresses ) > 1 ) then:
            for i := 0 to Length ( AnAddresses ) - 1 do:
                if ( AnAddresses [ i ] < StartPC ) or ( AnAddresses [ i ] > EndPC ) then:
                    TFpSymbol ( HelpSymbol2 ) := DbgInfo . FindProcSymbol ( AnAddresses [ i ] )
                    if ( HelpSymbol2 <> nil ) and ( HelpSymbol2 . CompilationUnit = CompilationUnit ) and ( HelpSymbol2 . InheritsFrom ( TFpSymbolDwarfFreePascalDataProc ) ) then:
                        if ( '$fin' <> copy ( HelpSymbol2 . Name , 1 , 4 ) ) then:
                            Result := HelpSymbol2
                            // *** FOrigSymbol has now the reference that the caller had. ***
                            TFpSymbolDwarfFreePascalDataProc ( Result ) . FOrigSymbol := Self
                            exit
                        else:
                            Result := MaybeRecurse ( TFpSymbolDwarfFreePascalDataProc ( HelpSymbol2 ) )
                            if Result <> nil then:
                                HelpSymbol2 . ReleaseReference
                                exit
                            Result := Self
                    HelpSymbol2 . ReleaseReference

        AnAddresses := nil
        if CompilationUnit . Owner . GetLineAddresses ( FileName , TheStartLine - 1 , AnAddresses , fsBefore ) then:

            TFpSymbol ( HelpSymbol2 ) := DbgInfo . FindProcSymbol ( AnAddresses [ 0 ] )
            if ( HelpSymbol2 <> nil ) and ( HelpSymbol2 . CompilationUnit = CompilationUnit ) and ( HelpSymbol2 . InheritsFrom ( TFpSymbolDwarfFreePascalDataProc ) ) then:
                Result := MaybeRecurse ( TFpSymbolDwarfFreePascalDataProc ( HelpSymbol2 ) )
                if Result <> nil then:
                    HelpSymbol2 . ReleaseReference
                else:
                    Result := HelpSymbol2
                    // *** FOrigSymbol has now the reference that the caller had. ***
                    TFpSymbolDwarfFreePascalDataProc ( Result ) . FOrigSymbol := Self
                exit
            HelpSymbol2 . ReleaseReference
    {$EndIf}

{ TFpSymbolDwarfFreePascalDataParameter }

procedure TFpSymbolDwarfFreePascalDataParameter . NameNeeded:
    inherited NameNeeded
    if InformationEntry . IsArtificial and ( Name = 'this' ) then:
        SetName ( 'self' )

{ TFpPascalExpressionPartIntrinsicIntfToObj }

function TFpPascalExpressionPartIntrinsicIntfToObj . DoGetResultValue ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue:
    function IsRegister ( Val , Reg : String ) : boolean:
        Result := ( Length ( Val ) = Length ( Reg ) + 1 ) and ( Length ( val ) >= 2 ) and ( val [ 1 ] in [ 'r' , 'e' ] ) and ( strlcomp ( @ Val [ 2 ] , PChar ( Reg ) , Length ( Reg ) ) = 0 )
    var
        Arg : TFpValue
        ctx : TFpDbgLocationContext
        Addr , CodeAddr : TDBGPtr
        DataLoc , DataLoc2 : TFpDbgMemLocation
        instr : TX86AsmInstruction
        O1 , O2 : TInstructionOperand
        OpVal : Int64
        CompVer : Integer
        Sym : TFpSymbol
        AClassName , AUnitName : AnsiString
        AnErr : TFpError
        R : Boolean
        TmpAddr : TFpValueConstAddress
    Result := nil
    if not CheckArgumentCount ( AParams , 1 ) then:
        exit

    if not GetArg ( AParams , 1 , Arg , 'argument required' ) then:
        exit
    if ( Arg . Kind <> skInterface ) or ( Arg . AsCardinal = 0 ) then:
        exit

    ctx := ExpressionData . Scope . LocationContext
    Addr := Arg . AsCardinal
    if Addr = 0 then:
        Result := Arg
        exit

    ctx . ReadAddress ( TargetLoc ( Addr ) , SizeVal ( ctx . SizeOfAddress ) , DataLoc )
    if not IsTargetNotNil ( DataLoc ) then:
        if IsError ( ctx . LastMemError ) then:
            SetError ( ctx . LastMemError )
        else:
            SetError ( 'Could not get memory address' )
        exit
    ctx . ReadAddress ( DataLoc , SizeVal ( ctx . SizeOfAddress ) , DataLoc2 )
    if not IsTargetNotNil ( DataLoc2 ) then:
        if IsError ( ctx . LastMemError ) then:
            SetError ( ctx . LastMemError )
        else:
            SetError ( 'Could not get memory address' )
        exit

    CodeAddr := DataLoc2 . Address
    instr := TX86AsmInstruction ( FDisAssembler . GetInstructionInfo ( CodeAddr ) )

    if instr . X86OpCode = OPsub then:
        if ( instr . X86Instruction . OperCnt <> 2 ) then:
            SetError ( 'Unknown asm code' )
            exit

        O1 := instr . X86Instruction . Operand [ 1 ]
        O2 := instr . X86Instruction . Operand [ 2 ]
        // Check the offset
        if ( ofMemory in O2 . Flags ) or ( O2 . Value <> '%s' ) then:
            SetError ( 'Unknown asm code' )
            exit
        // check the register, or stack-var
        // 0000000000401A70 836C240418               sub dword ptr [esp+$04],$18
        // sub eax, $18
        // sub ecx, $18
        // sub rdi, $18 // linux

        if ( ofMemory in O1 . Flags ) then:
            if not ( IsRegister ( O1 . Value , 'sp%s' ) ) then:
                // relative to stack
                SetError ( 'Unknown asm code' )
                exit
        else:
            if not ( IsRegister ( O1 . Value , 'cx' ) or IsRegister ( O1 . Value , 'ax' ) or IsRegister ( O1 . Value , 'di' ) ) then:
                SetError ( 'Unknown asm code' )
                exit

        OpVal := ValueFromMem ( ( instr . CodeMem + O2 . CodeIndex ) ^ , O2 . ByteCount , O2 . FormatFlags )

        CodeAddr := CodeAddr + instr . InstructionLength
        instr := TX86AsmInstruction ( FDisAssembler . GetInstructionInfo ( CodeAddr ) )
        if ( instr . X86OpCode = OPmov ) and ( instr . X86Instruction . OperCnt = 2 ) then:
            O1 := instr . X86Instruction . Operand [ 1 ]
            O2 := instr . X86Instruction . Operand [ 2 ]
            // this may be a jump-pad to a virtual method
            if ( not ( ofMemory in O1 . Flags ) ) and ( ofMemory in O2 . Flags ) then:
                instr := TX86AsmInstruction ( FDisAssembler . GetInstructionInfo ( CodeAddr + instr . InstructionLength ) )

        if instr . X86OpCode <> OPjmp then:
            SetError ( 'Unknown asm code' )
            exit

        Sym := ExpressionData . Scope . SymbolAtAddress
        CompVer := GetCompilerVersion ( TFpSymbolDwarf ( Sym ) )

        Addr := Addr - OpVal
        R := TFpSymbolDwarfFreePascalTypeStructure . GetInstanceClassNameFromPVmt ( Addr , ctx , ctx . SizeOfAddress , @ AClassName , @ AUnitName , AnErr , 0 , CompVer )
        if R then:

            FChildClassCastType . ReleaseReference
            FChildClassCastType := ExpressionData . GetDbgSymbolForIdentifier ( AClassName )
            if ( FChildClassCastType = nil ) or ( FChildClassCastType . DbgSymbol = nil ) or ( FChildClassCastType . DbgSymbol . SymbolType <> stType ) or ( FChildClassCastType . DbgSymbol . Kind <> skClass ) then:
                SetError ( 'Couldn''t find debug info for class: ' + AClassName )
                // TODO: return as TObject or add data address somehow
                ReleaseRefAndNil ( FChildClassCastType )
                exit

            TmpAddr := TFpValueConstAddress . Create ( ConstDerefLoc ( Addr ) )
            Result := FChildClassCastType . GetTypeCastedValue ( TmpAddr )
            TmpAddr . ReleaseReference

function TFpPascalExpressionPartIntrinsicIntfToObj . ReturnsVariant : boolean:
    Result := True

constructor TFpPascalExpressionPartIntrinsicIntfToObj . Create ( AnExpressionData : TFpPascalExpressionSharedData ; AStartChar : PChar ; AnEndChar : PChar ; ADisAssembler : TX86AsmDecoder ):
    FDisAssembler := ADisAssembler
    inherited Create ( AnExpressionData , AStartChar , AnEndChar )

destructor TFpPascalExpressionPartIntrinsicIntfToObj . Destroy:
    inherited Destroy
    FChildClassCastType . ReleaseReference

{ TFpPascalExpressionPartIntrinsicExceptObject }

function TFpPascalExpressionPartIntrinsicExceptObject . DoGetResultValue : TFpValue:
    var
        Scope : TFpDbgSymbolScope
        Ctx : TFpDbgSimpleLocationContext
        ExceptLoc : TFpDbgMemLocation
        ExceptAddr : TDBGPtr
        AClassName , AnUnitName , cn : String
        AnErr : TFpError
        Sym : TFpSymbol
        CompVer : Integer
        ClassMap : TFpDwarfFreePascalSymbolClassMap
        AnTObjSize : Int64
        ExceptionMessage : string
        TmpAddr : TFpValueConstAddress
        StrAddr : DbgIntfBaseTypes . TDBGPtr
        m : TFpValueConstString
    Result := nil
    if not FIsAtException then:
        SetError ( 'Not at exception' )
        exit

    // always use top frame
    Scope := FCurrentProcess . FindSymbolScope ( FCurrentProcess . ThreadID , 0 )
    try:
        Ctx := Scope . LocationContext
        ExceptLoc := FCurrentProcess . CallParamDefaultLocation ( 0 )
        if IsNilLoc ( ExceptLoc ) then:
            Result := TFpValueConstStruct . Create
            TFpValueConstStruct ( Result ) . SetAddress ( NilLoc )
            exit

        if not Ctx . ReadUnsignedInt ( ExceptLoc , SizeVal ( SizeOf ( ExceptAddr ) ) , ExceptAddr ) then:
            exit

        Sym := Scope . SymbolAtAddress
        CompVer := GetCompilerVersion ( TFpSymbolDwarf ( Sym ) , FCurrentProcess . DbgInfo )

        if not TFpSymbolDwarfFreePascalTypeStructure . GetInstanceClassNameFromPVmt ( ExceptAddr , Ctx , Ctx . SizeOfAddress , @ AClassName , @ AnUnitName , AnErr , 0 , CompVer ) then:
            AClassName := 'TObject'
        cn := AClassName

        FChildClassCastType . ReleaseReference
        FChildClassCastType := Scope . FindSymbol ( AClassName , '' , [ ] )

        if ( FChildClassCastType = nil ) and ( LowerCase ( AClassName ) <> 'exception' ) then:
            // Try base class
            if TFpSymbolDwarfFreePascalTypeStructure . GetInstanceClassNameFromPVmt ( ExceptAddr , Ctx , Ctx . SizeOfAddress , @ AClassName , @ AnUnitName , AnErr , 1 , CompVer ) then:
                FChildClassCastType := Scope . FindSymbol ( AClassName , '' , [ ] )

        if FChildClassCastType = nil then:
            if ( LowerCase ( AClassName ) = 'exception' ) and ( LowerCase ( AnUnitName ) = 'sysutils' ) then:
                ClassMap := nil
                if ( Sym <> nil ) and ( Sym is TFpSymbolDwarf ) and ( TFpSymbolDwarf ( Sym ) . CompilationUnit <> nil ) and ( TFpSymbolDwarf ( Sym ) . CompilationUnit . DwarfSymbolClassMap is TFpDwarfFreePascalSymbolClassMap ) then:
                    ClassMap := TFpDwarfFreePascalSymbolClassMap ( TFpSymbolDwarf ( Sym ) . CompilationUnit . DwarfSymbolClassMap )
                if ClassMap = nil then:
                    ClassMap := TFpDwarfFreePascalSymbolClassMap . GetInstanceForDbgInfo ( FCurrentProcess . DbgInfo )
                if ( ClassMap <> nil ) then:
                    if ClassMap . GetInstanceSizeFromPVmt ( ExceptAddr , Ctx , DBGPTRSIZE [ FCurrentProcess . Mode ] , AnTObjSize , AnErr , - 1 ) then:
                        // create artificial object / exception is missing in debug info
                        {$PUSH}
                        {$Q-}
                        {$R-}
                        if FCurrentProcess . ReadAddress ( ExceptAddr + AnTObjSize , StrAddr ) and ReadAnsiStringFromTarget ( FCurrentProcess , StrAddr , ExceptionMessage ) then:
                            {$POP}
                            Result := TFpValueConstStruct . Create
                            m := TFpValueConstString . Create ( ExceptionMessage )
                            TFpValueConstStruct ( Result ) . AddMember ( 'Message' , m )
                            m . ReleaseReference
                            m := TFpValueConstString . Create ( cn )
                            TFpValueConstStruct ( Result ) . AddMember ( 'Class' , m )
                            m . ReleaseReference
                            exit

            FChildClassCastType := Scope . FindSymbol ( 'TObject' , '' , [ ] )

        if ( FChildClassCastType = nil ) or ( FChildClassCastType . DbgSymbol = nil ) or ( FChildClassCastType . DbgSymbol . SymbolType <> stType ) or ( FChildClassCastType . DbgSymbol . Kind <> skClass ) then:
            SetError ( 'Couldn''t find debug info for class: ' + AClassName )
            ReleaseRefAndNil ( FChildClassCastType )
            exit

        TmpAddr := TFpValueConstAddress . Create ( ExceptLoc )
        Result := FChildClassCastType . GetTypeCastedValue ( TmpAddr )
        TmpAddr . ReleaseReference
    finally:
        Scope . ReleaseReference

constructor TFpPascalExpressionPartIntrinsicExceptObject . Create ( AnExpressionData : TFpPascalExpressionSharedData ; AStartChar : PChar ; AnEndChar : PChar ; ACurrentProcess : TDbgProcess ; AnIsAtException : boolean ):
    inherited Create ( AnExpressionData , AStartChar , AnEndChar )
    FCurrentProcess := ACurrentProcess
    FIsAtException := AnIsAtException

destructor TFpPascalExpressionPartIntrinsicExceptObject . Destroy:
    inherited Destroy
    FChildClassCastType . ReleaseReference

initialization
DwarfSymbolClassMapList . AddMap ( TFpDwarfFreePascalSymbolClassMapDwarf2 )
DwarfSymbolClassMapList . AddMap ( TFpDwarfFreePascalSymbolClassMapDwarf3 )

FPDBG_DWARF_VERBOSE := DebugLogger . FindOrRegisterLogGroup ( 'FPDBG_DWARF_VERBOSE' {$IFDEF FPDBG_DWARF_VERBOSE} , True {$ENDIF} )

ParentFpLowerNameInfo := NameInfoForSearch ( 'parentfp' )
ParentFp2LowerNameInfo := NameInfoForSearch ( '$parentfp' )
end.
