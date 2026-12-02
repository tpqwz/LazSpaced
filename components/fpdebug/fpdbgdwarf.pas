{
 ---------------------------------------------------------------------------
 fpdbgdwarf.pas  -  Native Freepascal debugger - Dwarf symbol processing
 ---------------------------------------------------------------------------

 This unit contains helper classes for handling and evaluating of debuggee data
 described by DWARF debug symbols

 ---------------------------------------------------------------------------

 @created(Mon Aug 1st WET 2006)
 @lastmod($Date$)
 @author(Marc Weustink <marc@@dommelstein.nl>)
 @author(Martin Friebe)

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
}
unit FpDbgDwarf

{$mode objfpc}
{$H+}
{$TYPEDADDRESS on}
{$IFDEF INLINE_OFF}
{$INLINE OFF}
{$ENDIF}
{$IF FPC_Fullversion=30202}
{$Optimization NOPEEPHOLE}
{$ENDIF}

(* Notes:

   * FpDbgDwarfValues and Context
     The Values do not add a reference to the Context. Yet they require the Context.
     It is the users responsibility to keep the context, as long as any value exists.

*)

interface

uses Classes , SysUtils , types , math , FpDbgInfo , FpDbgDwarfDataClasses , FpdMemoryTools , FpErrorMessages , FpDbgUtil , FpDbgDwarfConst , FpDbgCommon , DbgIntfBaseTypes , LazUTF8 , LazLoggerBase , LazClasses , LazFileUtils , LazDebuggerIntfFloatTypes

type
    TFpDwarfInfo = FpDbgDwarfDataClasses . TFpDwarfInfo

    { TFpDwarfDefaultSymbolClassMap }

    TFpDwarfDefaultSymbolClassMap = class ( TFpSymbolDwarfClassMap ):
        private
        class var
        ExistingClassMap : TFpSymbolDwarfClassMap
        protected
        class function GetExistingClassMap : PFpDwarfSymbolClassMap; override;
        public
        class function ClassCanHandleCompUnit ( ACU : TDwarfCompilationUnit ) : Boolean; override;
        public
        //function CanHandleCompUnit(ACU: TDwarfCompilationUnit): Boolean; override;
        function GetDwarfSymbolClass ( ATag : Cardinal ) : TDbgDwarfSymbolBaseClass; override;
        function CreateScopeForSymbol ( ALocationContext : TFpDbgSimpleLocationContext ; ASymbol : TFpSymbol ; ADwarf : TFpDwarfInfo ) : TFpDwarfInfoSymbolScopeBase; override;
        function CreateProcSymbol ( ACompilationUnit : TDwarfCompilationUnit ; AInfo : PDwarfAddressInfo ; AAddress : TDbgPtr ; ADbgInfo : TFpDwarfInfo ) : TDbgDwarfSymbolBase; override;
        function CreateUnitSymbol ( ACompilationUnit : TDwarfCompilationUnit ; AInfoEntry : TDwarfInformationEntry ; ADbgInfo : TFpDwarfInfo ) : TDbgDwarfSymbolBase; override;

    TFpValueDwarf = class
    TFpSymbolDwarf = class
    TFpDwarfInfoSymbolScope = class

    TDwarfCompilationUnitArray = array of TDwarfCompilationUnit

    { TFpThreadWorkerFindSymbolInUnits }

    TFpThreadWorkerFindSymbolInUnits = class ( TFpThreadWorkerItem ):
        private
        FFindFlags : TFindExportedSymbolsFlags
        protected
        FScope : TFpDwarfInfoSymbolScope
        FCUs : TDwarfCompilationUnitArray
        FNameInfo : TNameSearchInfo

        FFoundInfoEntry : TDwarfInformationEntry
        FIsExt : Boolean
        procedure DoExecute; override;
        public
        constructor Create ( AScope : TFpDwarfInfoSymbolScope ; CUs : TDwarfCompilationUnitArray ; const ANameInfo : TNameSearchInfo )
        destructor Destroy; override;
        property FindFlags : TFindExportedSymbolsFlags read FFindFlags write FFindFlags

    { TFpDwarfInfoSymbolScope }

    TFpDwarfInfoSymbolScope = class ( TFpDwarfInfoSymbolScopeBase ):
        private
        FSymbol : TFpSymbolDwarf
        FSelfParameter : TFpValueDwarf
        FAddress : TDBGPtr
        // same as LocationContext.Address
        FDwarf : TFpDwarfInfo
        protected
        function GetSymbolAtAddress : TFpSymbol; override;
        function GetProcedureAtAddress : TFpValue; override;
        function GetSizeOfAddress : Integer; override;
        function GetMemManager : TFpDbgMemManager; override;
        property Symbol : TFpSymbolDwarf read FSymbol
        property Dwarf : TFpDwarfInfo read FDwarf

        procedure ApplyContext ( AVal : TFpValue ); inline;
        function SymbolToValue ( ASym : TFpSymbolDwarf ) : TFpValue; inline;
        function GetSelfParameter : TFpValueDwarf

        function FindExportedSymbolInUnit ( CU : TDwarfCompilationUnit ; const ANameInfo : TNameSearchInfo ; out AnInfoEntry : TDwarfInformationEntry ; out AnIsExternal : Boolean ; AFindFlags : TFindExportedSymbolsFlags = [ ] ) : Boolean; virtual;
        function FindExportedSymbolInUnits ( const AName : String ; const ANameInfo : TNameSearchInfo ; SkipCompUnit : TDwarfCompilationUnit ; out AnInfoEntry : TDwarfInformationEntry ; const OnlyUnitNameLower : String = '' ; AFindFlags : TFindExportedSymbolsFlags = [ ] ) : Boolean; virtual;
        function FindExportedSymbolInUnits ( const AName : String ; const ANameInfo : TNameSearchInfo ; SkipCompUnit : TDwarfCompilationUnit ; out ADbgSymbol : TFpSymbol ; const OnlyUnitNameLower : String = '' ; AFindFlags : TFindExportedSymbolsFlags = [ ] ) : Boolean; override;
        function FindExportedSymbolInUnits ( const AName : String ; const ANameInfo : TNameSearchInfo ; SkipCompUnit : TDwarfCompilationUnit ; out ADbgValue : TFpValue ; const OnlyUnitNameLower : String = '' ; AFindFlags : TFindExportedSymbolsFlags = [ ] ) : Boolean; inline;
        function FindSymbolInStructure ( const AName : String ; const ANameInfo : TNameSearchInfo ; InfoEntry : TDwarfInformationEntry ; out ADbgValue : TFpValue ) : Boolean; virtual;
        // FindLocalSymbol: for the subroutine itself
        function FindSymbolInStructureRecursive ( const AName : String ; const ANameInfo : TNameSearchInfo ; InfoEntry : TDwarfInformationEntry ; out ADbgValue : TFpValue ) : Boolean; inline;
        function FindLocalSymbol ( const AName : String ; const ANameInfo : TNameSearchInfo ; InfoEntry : TDwarfInformationEntry ; out ADbgValue : TFpValue ) : Boolean; virtual;
        procedure Init; virtual;
        public
        constructor Create ( ALocationContext : TFpDbgSimpleLocationContext ; ASymbol : TFpSymbol ; ADwarf : TFpDwarfInfo )
        destructor Destroy; override;
        function FindSymbol ( const AName : String ; const OnlyUnitName : String = '' ; AFindFlags : TFindExportedSymbolsFlags = [ ] ) : TFpValue; override;

    TFpSymbolDwarfType = class
    TFpSymbolDwarfData = class
    TFpSymbolDwarfDataClass = class of TFpSymbolDwarfData
    TFpSymbolDwarfTypeClass = class of TFpSymbolDwarfType

    PFpSymbolDwarfData = ^ TFpSymbolDwarfData

    {%region Value objects }

    { TFpValueDwarfBase }

    TFpValueDwarfBase = class ( TFpValue ):
        strict private
        FLocContext : TFpDbgSimpleLocationContext
        procedure SetContext ( AValue : TFpDbgSimpleLocationContext )
        protected
        procedure DoNewContext; virtual;
        public
        destructor Destroy; override;
        property Context : TFpDbgSimpleLocationContext read FLocContext write SetContext

    { TFpValueDwarfTypeDefinition }

    TFpValueDwarfTypeDefinition = class ( TFpValueDwarfBase ):
        private
        FSymbol : TFpSymbolDwarf
        // stType
        protected
        function GetKind : TDbgSymbolKind; override;
        function GetDbgSymbol : TFpSymbol; override;
        function GetMemberCount : Integer; override;
        function GetMemberByName ( const AIndex : String ) : TFpValue; override;
        function GetMember ( AIndex : Int64 ) : TFpValue; override;
        public
        constructor Create ( ASymbol : TFpSymbolDwarf )
        // Only for stType
        destructor Destroy; override;
        function GetTypeCastedValue ( ADataVal : TFpValue ) : TFpValue; override;

    { TFpValueDwarf }

    TFpValueDwarf = class ( TFpValueDwarfBase ):
        private
        FTypeSymbol : TFpSymbolDwarfType
        // the creator, usually the type
        FDataSymbol : TFpSymbolDwarfData
        FTypeCastSourceValue : TFpValue

        FCachedAddress , FCachedDataAddress : TFpDbgMemLocation
        (* FParentTypeSymbol
       Container of any Symbol returned by GetNestedSymbol. (Set by GetNestedValue only)
         E.g. For Members: the class in which they are declared (in case StructureValue is inherited)
         Also: Enums, Array (others may set this but not used)
       FParentTypeSymbol is hold as part of the type chain in FTypeSymbol // Therefore it does not need AddReference
    *)
        FParentTypeSymbol : TFpSymbolDwarfType
        FStructureValue : TFpValueDwarf
        FForcedSize : TFpDbgValueSize
        // for typecast from array member
        protected
        procedure SetStructureValue ( AValue : TFpValueDwarf ); virtual;
        function GetSizeFor ( AnOtherValue : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean; inline;
        // Address of the symbol (not followed any type deref, or location)
        function AddressSize : Byte; inline;
        function GetAddress : TFpDbgMemLocation; override;
        function DoGetSize ( out ASize : TFpDbgValueSize ) : Boolean; override;
        function OrdOrAddress : TFpDbgMemLocation
        // Address of the data (followed type deref, location, ...)
        function OrdOrDataAddr : TFpDbgMemLocation
        function GetDataAddress : TFpDbgMemLocation; override;
        function GetDwarfDataAddress ( out AnAddress : TFpDbgMemLocation ; ATargetType : TFpSymbolDwarfType = nil ) : Boolean; virtual;
        function GetStructureDwarfDataAddress ( out AnAddress : TFpDbgMemLocation ) : Boolean

        function GetFieldFlags : TFpValueFieldFlags; override;
        function HasTypeCastInfo : Boolean
        function IsValidTypeCast : Boolean; virtual;
        function GetKind : TDbgSymbolKind; override;
        function GetMemberCount : Integer; override;
        function GetMemberByName ( const AIndex : String ) : TFpValue; override;
        function GetMember ( AIndex : Int64 ) : TFpValue; override;
        function GetDbgSymbol : TFpSymbol; override;
        function GetTypeInfo : TFpSymbol; override;
        function GetParentTypeInfo : TFpSymbol; override;
        property TypeCastSourceValue : TFpValue read FTypeCastSourceValue
        public
        constructor Create ( ADwarfTypeSymbol : TFpSymbolDwarfType )
        destructor Destroy; override;
        // keeps lastmember and structureninfo
        procedure Reset; override;
        property TypeInfo : TFpSymbolDwarfType read FTypeSymbol
        function MemManager : TFpDbgMemManager; inline;
        procedure SetDataSymbol ( AValueSymbol : TFpSymbolDwarfData )
        function SetTypeCastInfo ( ASource : TFpValue ) : Boolean
        // Used for Typecast
        // StructureValue: Any Value returned via GetMember points to its structure
        property StructureValue : TFpValueDwarf read FStructureValue write SetStructureValue

    TFpValueDwarfUnknown = class ( TFpValueDwarf ):

    { TFpValueDwarfSized }

    TFpValueDwarfSized = class ( TFpValueDwarf ):
        protected
        function CanUseTypeCastAddress : Boolean
        function GetFieldFlags : TFpValueFieldFlags; override;

    { TFpValueDwarfNumeric }

    TFpValueDwarfNumeric = class ( TFpValueDwarfSized ):
        protected
        FEvaluated : set of ( doneUInt , doneInt , doneAddr , doneFloat )
        protected
        // svfOrdinal
        function GetFieldFlags : TFpValueFieldFlags; override;
        function IsValidTypeCast : Boolean; override;
        public
        constructor Create ( ADwarfTypeSymbol : TFpSymbolDwarfType )
        procedure Reset; override;

    { TFpValueDwarfInteger }

    TFpValueDwarfInteger = class ( TFpValueDwarfNumeric ):
        private
        FIntValue : Int64
        protected
        function GetFieldFlags : TFpValueFieldFlags; override;
        function GetAsCardinal : QWord; override;
        function GetAsInteger : Int64; override;
        function GetAsExtended : TDbgExtended; override;
        procedure SetAsInteger ( AValue : Int64 ); override;
        procedure SetAsCardinal ( AValue : QWord ); override;

    { TFpValueDwarfCardinal }

    TFpValueDwarfCardinal = class ( TFpValueDwarfNumeric ):
        private
        FValue : QWord
        protected
        function GetAsCardinal : QWord; override;
        function GetAsInteger : Int64; override;
        function GetAsExtended : TDbgExtended; override;
        procedure SetAsCardinal ( AValue : QWord ); override;
        function GetFieldFlags : TFpValueFieldFlags; override;

    { TFpValueDwarfFloat }

    // TDbgDwarfSymbolValue
    // TODO: typecasts to int should convert
    TFpValueDwarfFloat = class ( TFpValueDwarfNumeric ):
        private
        FFloatPrecission : TFpFloatPrecission
        FValue : record case TFpFloatPrecission of fpSingle : ( FValueExt : TDbgExtended ; ) ; fpDouble : ( FValueDouble : Double ; ) ; fpExtended : ( FValueSingle : Single ; ) ; end
        protected
        procedure ReadFloatValue
        function GetFieldFlags : TFpValueFieldFlags; override;
        function GetAsSingle : Single; override;
        function GetAsDouble : Double; override;
        function GetAsExtended : TDbgExtended; override;
        function GetFloatPrecission : TFpFloatPrecission; override;
        function GetAsFloat : Extended; override; deprecated;

    { TFpValueDwarfBoolean }

    TFpValueDwarfBoolean = class ( TFpValueDwarfCardinal ):
        protected
        function GetFieldFlags : TFpValueFieldFlags; override;
        function GetAsBool : Boolean; override;
        procedure SetAsBool ( AValue : Boolean ); override;

    { TFpValueDwarfChar }

    TFpValueDwarfChar = class ( TFpValueDwarfCardinal ):
        protected
        // returns single char(byte) / widechar
        function GetFieldFlags : TFpValueFieldFlags; override;
        function GetAsString : AnsiString; override;
        function GetAsWideString : WideString; override;
        procedure SetAsString ( AValue : AnsiString ); override;

    { TFpValueDwarfPointer }

    TFpValueDwarfPointer = class ( TFpValueDwarfNumeric ):
        private
        FPointedToAddr : TFpDbgMemLocation
        protected
        function GetAsCardinal : QWord; override;
        procedure SetAsCardinal ( AValue : QWord ); override;
        function GetFieldFlags : TFpValueFieldFlags; override;
        function GetDataAddress : TFpDbgMemLocation; override;
        function GetDerefAddress : TFpDbgMemLocation; override;
        function GetAsString : AnsiString; override;
        function GetAsWideString : WideString; override;
        function GetMember ( AIndex : Int64 ) : TFpValue; override;
        public
        function GetSubString ( AStartIndex , ALen : Int64 ; out ASubStr : AnsiString ; AIgnoreBounds : Boolean = False ) : Boolean; override;
        function GetSubWideString ( AStartIndex , ALen : Int64 ; out ASubStr : WideString ; AIgnoreBounds : Boolean = False ) : Boolean; override;

    { TFpValueDwarfEnum }

    TFpValueDwarfEnum = class ( TFpValueDwarfNumeric ):
        private
        FValue : QWord
        FMemberIndex : Integer
        FMemberValueDone : Boolean
        procedure InitMemberIndex
        protected
        //function IsValidTypeCast: Boolean; override;
        function GetFieldFlags : TFpValueFieldFlags; override;
        function GetAsCardinal : QWord; override;
        function GetAsInteger : Int64; override;
        procedure SetAsCardinal ( AValue : QWord ); override;
        function GetAsString : AnsiString; override;
        // Has exactly 0 (if the ordinal value is out of range) or 1 member (the current value's enum)
        procedure SetAsString ( AValue : AnsiString ); override;
        function GetMemberCount : Integer; override;
        function GetMember ( {%H-} AIndex : Int64 ) : TFpValue; override;
        public
        procedure Reset; override;

    { TFpValueDwarfEnumMember }

    TFpValueDwarfEnumMember = class ( TFpValueDwarf ):
        private
        FOwnerVal : TFpSymbolDwarfData
        protected
        function GetFieldFlags : TFpValueFieldFlags; override;
        function GetAsCardinal : QWord; override;
        function GetAsInteger : Int64; override;
        function GetAsString : AnsiString; override;
        function IsValidTypeCast : Boolean; override;
        function GetKind : TDbgSymbolKind; override;
        public
        constructor Create ( AOwner : TFpSymbolDwarfData )

    { TFpValueDwarfConstNumber }

    TFpValueDwarfConstNumber = class ( TFpValueConstNumber ):
        protected
        procedure Update ( AValue : QWord ; ASigned : Boolean )

    { TFpValueDwarfSet }

    TFpValueDwarfSet = class ( TFpValueDwarfSized ):
        private
        FMem : array of Byte
        FMemberCount : Integer
        FMemberMap : array of Integer
        FNumValue : TFpValueDwarfConstNumber
        FTypedNumValue : TFpValue
        procedure InitMap
        protected
        function GetFieldFlags : TFpValueFieldFlags; override;
        function GetMemberCount : Integer; override;
        function GetMember ( AIndex : Int64 ) : TFpValue; override;
        // only up to qmord
        function GetAsCardinal : QWord; override;
        function IsValidTypeCast : Boolean; override;
        procedure SetAsString ( AValue : AnsiString ); override;
        public
        destructor Destroy; override;
        procedure Reset; override;

    { TFpValueDwarfStructBase }

    TFpValueDwarfStructBase = class ( TFpValueDwarf ):

    { TFpValueDwarfStruct }

    TFpValueDwarfStruct = class ( TFpValueDwarfStructBase ):
        protected
        function GetFieldFlags : TFpValueFieldFlags; override;
        function GetAsCardinal : QWord; override;
        procedure SetAsCardinal ( AValue : QWord ); override;
        function GetDataSize : TFpDbgValueSize; override;
        function IsValidTypeCast : Boolean; override;
        function GetMemberByName ( const AIndex : String ) : TFpValue; override;

    { TFpValueDwarfProperty }
    TFpPropCallInfoArray = array of TFpValue

    TFpValueDwarfProperty = class ( TFpValueDwarf ):
        public
        type
            TFpValueDwarfPropertyFlag = ( vpGetterResolved )
            TFpValueDwarfPropertyFlags = set of TFpValueDwarfPropertyFlag
        private
        FGetterValue : TFpValue
        //TFpValueDwarf;
        FFlags : TFpValueDwarfPropertyFlags
        procedure SetGetterValue ( AValue : TFpValue )
        procedure UpdateGetterValue
        protected
        procedure DoNewContext; override;
        procedure SetStructureValue ( AValue : TFpValueDwarf ); override;
        function GetKind : TDbgSymbolKind; override;
        function GetFieldFlags : TFpValueFieldFlags; override;
        function GetAsBool : Boolean; override;
        function GetAsCardinal : QWord; override;
        function GetAsInteger : Int64; override;
        function GetAsString : AnsiString; override;
        function GetAsWideString : WideString; override;
        function GetAsSingle : Single; override;
        function GetAsDouble : Double; override;
        function GetAsExtended : TDbgExtended; override;
        function GetFloatPrecission : TFpFloatPrecission; override;
        //set...
        function GetAsFloat : Extended; override; deprecated;
        function GetAddress : TFpDbgMemLocation; override;
        function DoGetSize ( out ASize : TFpDbgValueSize ) : Boolean; override;
        function GetDataAddress : TFpDbgMemLocation; override;
        function GetDerefAddress : TFpDbgMemLocation; override;
        function GetEntryPCAddress : TFpDbgMemLocation; override;
        function GetDataSize : TFpDbgValueSize; override;
        function GetHasBounds : Boolean; override;
        function GetOrdHighBound : Int64; override;
        function GetOrdLowBound : Int64; override;
        function GetMember ( AIndex : Int64 ) : TFpValue; override;
        function GetMemberByName ( const AIndex : String ) : TFpValue; override;
        function GetMemberCount : Integer; override;
        function GetIndexType ( AIndex : Integer ) : TFpSymbol; override;
        function GetIndexTypeCount : Integer; override;
        function GetMemberCountEx ( const AIndex : array of Int64 ) : Integer; override;
        //function GetDbgSymbol: TFpSymbol; override;
        //function GetTypeInfo: TFpSymbol; override;
        //function GetParentTypeInfo: TFpSymbol; override;
        function GetMemberEx ( const AIndex : array of Int64 ) : TFpValue; override;
        function GetLastError : TFpError; override;
        public
        constructor Create ( ADwarfTypeSymbol : TFpSymbolDwarfType )
        destructor Destroy; override;
        function IndexParamCount : integer
        function GetGetterCallParamInfo ( out AParamInfo : TFpPropCallInfoArray ) : Boolean
        function GetGetterCallParamDefCount : Integer
        procedure SetResolvedGetter ( AnFpValue : TFpValue )
        property GetterValue : TFpValue read FGetterValue write SetGetterValue
        property PropValueFlags : TFpValueDwarfPropertyFlags read FFlags

    { TFpValueDwarfVariantPart }

    { TFpValueDwarfVariantBase }

    TFpValueDwarfVariantBase = class ( TFpValueDwarf ):
        protected
        function GetKind : TDbgSymbolKind; override;
        function GetMemberCount : Integer; override;
        function GetMember ( AIndex : Int64 ) : TFpValue; override;
        //function GetMemberEx(const AIndex: array of Int64): TFpValue; override;
        function GetMemberByName ( const AIndex : String ) : TFpValue; override;
        function GetParentTypeInfo : TFpSymbol; override;

    TFpValueDwarfVariantPart = class ( TFpValueDwarfVariantBase ):
        protected
        (* GetMemberByName:
       Direct access to the members of the nested variants
       Only those accessible by Discr.
    *)
        function GetKind : TDbgSymbolKind; override;
        function GetMemberByName ( const AIndex : String ) : TFpValue; override;

    { TFpValueDwarfConstAddress }

    TFpValueDwarfConstAddress = class ( TFpValueConstAddress ):
        protected
        procedure Update ( const AnAddress : TFpDbgMemLocation )

    { TFpValueDwarfArray }
    TFpSymbolDwarfTypeArray = class

    TFpValueDwarfArray = class ( TFpValueDwarf ):
        private
        FEvalFlags : set of ( efMemberSizeDone , efMemberSizeUnavail , efStrideDone , efStrideUnavail , efRowMajorDone , efRowMajorUnavail , efBoundsDone , efBoundsUnavail )
        FAddrObj : TFpValueDwarfConstAddress
        FArraySymbol : TFpSymbolDwarfTypeArray
        FLastMember : TFpValueDwarf
        FRowMajor : Boolean
        FMemberSize : TFpDbgValueSize
        FStride : TFpDbgValueSize
        FStrides : array of bitpacked record Stride : TFpDbgValueSize ; Done , Unavail : Boolean ; end
        // nested idx
        FBounds : array of array [ 0 .. 1 ] of int64
        FStartIndex : Integer
        procedure DoGetBounds; virtual;
        protected
        function GetFieldFlags : TFpValueFieldFlags; override;
        function GetKind : TDbgSymbolKind; override;
        function GetAsCardinal : QWord; override;
        function GetMember ( AIndex : Int64 ) : TFpValue; override;
        function GetMemberEx ( const AIndex : array of Int64 ) : TFpValue; override;
        function GetMemberCount : Integer; override;
        function GetMemberCountEx ( const AIndex : array of Int64 ) : Integer; override;
        function GetHasBounds : Boolean; override;
        function GetOrdLowBound : Int64; override;
        function GetOrdHighBound : Int64; override;
        function GetIndexType ( AIndex : Integer ) : TFpSymbol; override;
        function GetIndexTypeCount : Integer; override;
        //read raw values
        function IsValidTypeCast : Boolean; override;
        function DoGetOrdering ( out ARowMajor : Boolean ) : Boolean; virtual;
        function DoGetStride ( out AStride : TFpDbgValueSize ) : Boolean; virtual;
        // array.stride or typeinfe.size
        function DoGetMemberSize ( out ASize : TFpDbgValueSize ) : Boolean; virtual;
        // *GAP* to next entry in Dimension
        // cached values
        function DoGetDimStride ( AnIndex : integer ; out AStride : TFpDbgValueSize ) : Boolean; virtual;
        function GetOrdering ( out ARowMajor : Boolean ) : Boolean; inline;
        // array.stride, if available (stride of most inner element)
        function GetStride ( out AStride : TFpDbgValueSize ) : Boolean; inline;
        // array.stride or typeinfe.size
        (* GetDimStride: Fully calculated stride for each dimension *)
        function GetMemberSize ( out ASize : TFpDbgValueSize ) : Boolean; inline;
        function GetDimStride ( AnIndex : integer ; out AStride : TFpDbgValueSize ) : Boolean; inline;
        public
        constructor Create ( ADwarfTypeSymbol : TFpSymbolDwarfType ; AnArraySymbol : TFpSymbolDwarfTypeArray )
        destructor Destroy; override;
        procedure Reset; override;

    { TFpValueDwarfString }

    TFpValueDwarfString = class ( TFpValueDwarf ):
        private
        FLenSize : TFpDbgValueSize
        FHasLenSize , FLenSizeDone : Boolean
        protected
        FValue : String
        FValueDone : Boolean
        function GetLenSize ( out ASize : TFpDbgValueSize ) : boolean
        function GetStringLen ( out ALen : Int64 ) : boolean

        function GetFieldFlags : TFpValueFieldFlags; override;
        function GetAsString : AnsiString; override;
        function GetAsWideString : WideString; override;
        public
        function GetSubString ( AStartIndex , ALen : Int64 ; out ASubStr : AnsiString ; AIgnoreBounds : Boolean = False ) : Boolean; override;
        function GetSubWideString ( AStartIndex , ALen : Int64 ; out ASubStr : WideString ; AIgnoreBounds : Boolean = False ) : Boolean; override;
        procedure Reset; override;

    { TFpValueDwarfSubroutine }

    TFpValueDwarfSubroutine = class ( TFpValueDwarf ):
        protected
        function IsValidTypeCast : Boolean; override;
        function GetEntryPCAddress : TFpDbgMemLocation; override;
    {%endregion Value objects }

    {%region Symbol objects }

    (* DW_AT_data_member_location: Is always pushed on stack
       DW_AT_data_location: Is avalibale for DW_OP_push_object_address
    *)
    TInitLocParserData = record:
        ObjectDataAddress : TFpDbgMemLocation
        ObjectDataAddrPush : Boolean
        // always push ObjectDataAddress on stack: DW_AT_data_member_location
    PInitLocParserData = ^ TInitLocParserData

    (* TFpDwarfAtEntryDataReadState
     Since Dwarf-3 several DW_AT_* can be const, expression or reference.
  *)
    TFpDwarfAtEntryDataReadState = ( rfNotRead , rfNotFound , rfError , rfConst , rfValue , rfExpression )
    PFpDwarfAtEntryDataReadState = ^ TFpDwarfAtEntryDataReadState

    TFpDwarfSignInfo = ( sgnUnknown , sgnNotAvail , sgnUnsigned , sgnSigned )

    { TFpSymbolDwarf }

    TFpSymbolDwarf = class ( TDbgDwarfSymbolBase ):
        private
        FNestedTypeInfo : TFpSymbolDwarfType
        FDwarfReadFlags : set of ( didtNameRead , didtTypeRead , didtArtificialRead , didtIsArtifical )
        function GetNestedTypeInfo : TFpSymbolDwarfType
        function GetTypeInfo : TFpSymbolDwarfType; inline;
        protected
        function GetSignInfo : TFpDwarfSignInfo; virtual;
        function DoGetNestedTypeInfo : TFpSymbolDwarfType; virtual;
        function ReadMemberVisibility ( out AMemberVisibility : TDbgSymbolMemberVisibility ) : Boolean
        function IsArtificial : Boolean
        // usud by formal param and subprogram
        function GetFlags : TDbgSymbolFlags; override;
        procedure NameNeeded; override;
        procedure TypeInfoNeeded; override;
        property NestedTypeInfo : TFpSymbolDwarfType read GetNestedTypeInfo

        function DoForwardReadSize ( const AValueObj : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean; inline;
        function DoReadDataSize ( const AValueObj : TFpValue ; out ADataSize : TFpDbgValueSize ) : Boolean; virtual;
        protected
        function InitLocationParser ( const {%H-} ALocationParser : TDwarfLocationExpression ; AnInitLocParserData : PInitLocParserData = nil ) : Boolean; virtual;
        (* ConstRefOrExprFromAttrData:
       See DWARF spec "2.19 Static and Dynamic Properties of Types"
    *)
        function ComputeDataMemberAddress ( const AnInformationEntry : TDwarfInformationEntry ; AValueObj : TFpValueDwarf ; var AnAddress : TFpDbgMemLocation ) : Boolean; inline;
        function ConstRefOrExprFromAttrData ( const AnAttribData : TDwarfAttribData ; AValueObj : TFpValueDwarf ; out AValue : Int64 ; AReadState : PFpDwarfAtEntryDataReadState = nil ; ADataSymbol : PFpSymbolDwarfData = nil ) : Boolean
        function LocationExprFromLocationList ( const AnAttribData : TDwarfAttribData ; AValueObj : TFpValueDwarf ; out AValue : TByteDynArray ) : boolean
        // kept, if tag does not exist
        function LocationFromAttrData ( const AnAttribData : TDwarfAttribData ; AValueObj : TFpValueDwarf ; var AnAddress : TFpDbgMemLocation ; AnInitLocParserData : PInitLocParserData = nil ; AnAdjustAddress : Boolean = False ) : Boolean
        // kept, if tag does not exist
        function LocationFromTag ( ATag : Cardinal ; AValueObj : TFpValueDwarf ; var AnAddress : TFpDbgMemLocation ; AnInitLocParserData : PInitLocParserData = nil ; ASucessOnMissingTag : Boolean = False ) : Boolean
        // deprecated
        // kept, if tag does not exist
        function ConstantFromTag ( ATag : Cardinal ; out AConstData : TByteDynArray ; var AnAddress : TFpDbgMemLocation ; AnInformationEntry : TDwarfInformationEntry = nil ; ASucessOnMissingTag : Boolean = False ) : Boolean
        // GetDataAddress: data of a class, or string
        function GetDataAddress ( AValueObj : TFpValueDwarf ; var AnAddress : TFpDbgMemLocation ; ATargetType : TFpSymbolDwarfType = nil ) : Boolean; virtual;
        function GetNextTypeInfoForDataAddress ( ATargetType : TFpSymbolDwarfType ) : TFpSymbolDwarfType; virtual;
        function GetDataAddressNext ( AValueObj : TFpValueDwarf ; var AnAddress : TFpDbgMemLocation ; out ADoneWork : Boolean ; ATargetType : TFpSymbolDwarfType ) : Boolean; virtual;
        function HasAddress : Boolean; virtual;
        function GetNestedSymbolEx ( AIndex : Int64 ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol; virtual;
        function GetNestedSymbolExByName ( const AIndex : String ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol; virtual;
        function GetNestedSymbol ( AIndex : Int64 ) : TFpSymbol; override;
        function GetNestedSymbolByName ( const AIndex : String ) : TFpSymbol; override;
        procedure Init; override;
        procedure ResetNestedValueBounds; virtual;
        public
        class function CreateSubClass ( const AName : String ; AnInformationEntry : TDwarfInformationEntry ) : TFpSymbolDwarf
        destructor Destroy; override;
        function GetNestedValue ( AIndex : Int64 ) : TFpValueDwarf; inline;
        function GetNestedValueByName ( const AIndex : String ) : TFpValueDwarf; inline;
        procedure ResetValueBounds; virtual;
        function StartScope : TDbgPtr
        // return 0, if none. 0 includes all anyway
        property TypeInfo : TFpSymbolDwarfType read GetTypeInfo

    { TFpSymbolDwarfData }

    // var, const, member, ...
    TFpSymbolDwarfData = class ( TFpSymbolDwarf ):
        protected
        function GetValueAddress ( {%H-} AValueObj : TFpValueDwarf ; {%H-} out AnAddress : TFpDbgMemLocation ) : Boolean; virtual;
        procedure KindNeeded; override;
        procedure MemberVisibilityNeeded; override;
        function GetNestedSymbolEx ( AIndex : Int64 ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol; override;
        function GetNestedSymbolExByName ( const AIndex : String ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol; override;
        function GetNestedSymbolCount : Integer; override;
        procedure Init; override;
        public
        class function CreateValueSubClass ( const AName : String ; AnInformationEntry : TDwarfInformationEntry ) : TFpSymbolDwarfData

    { TFpSymbolDwarfDataWithLocation }

    TFpSymbolDwarfDataWithLocation = class ( TFpSymbolDwarfData ):
        protected
        function GetValueObject : TFpValue; override;

    TFpSymbolDwarfThirdPartyExtension = class ( TFpSymbolDwarf ):

    { TFpSymbolDwarfType }

    (* Types and allowed tags in dwarf 2

  DW_TAG_enumeration_type, DW_TAG_subroutine_type, DW_TAG_union_type,
  DW_TAG_ptr_to_member_type, DW_TAG_set_type, DW_TAG_subrange_type, DW_TAG_file_type,
  DW_TAG_thrown_type

                          DW_TAG_base_type
  DW_AT_encoding          Y
  DW_AT_bit_offset        Y
  DW_AT_bit_size          Y

                          DW_TAG_base_type
                          |  DW_TAG_typedef
                          |  |   DW_TAG_string_type
                          |  |   |  DW_TAG_array_type
                          |  |   |  |
                          |  |   |  |    DW_TAG_class_type
                          |  |   |  |    |  DW_TAG_structure_type
                          |  |   |  |    |  |
                          |  |   |  |    |  |    DW_TAG_enumeration_type
                          |  |   |  |    |  |    |  DW_TAG_set_type
                          |  |   |  |    |  |    |  |  DW_TAG_enumerator
                          |  |   |  |    |  |    |  |  |  DW_TAG_subrange_type
  DW_AT_name              Y  Y   Y  Y    Y  Y    Y  Y  Y  Y
  DW_AT_sibling           Y  Y   Y  Y    Y  Y    Y  Y  Y  Y
  DECL                       Y   Y  Y    Y  Y    Y  Y  Y  Y
  DW_AT_byte_size         Y      Y  Y    Y  Y    Y  Y     Y
  DW_AT_abstract_origin      Y   Y  Y    Y  Y    Y  Y     Y
  DW_AT_accessibility        Y   Y  Y    Y  Y    Y  Y     Y
  DW_AT_declaration          Y   Y  Y    Y  Y    Y  Y     Y
  DW_AT_start_scope          Y   Y  Y    Y  Y    Y  Y
  DW_AT_visibility           Y   Y  Y    Y  Y    Y  Y     Y
  DW_AT_type                 Y      Y               Y     Y
  DW_AT_segment                  Y                              DW_TAG_string_type
  DW_AT_string_length            Y
  DW_AT_ordering                    Y                           DW_TAG_array_type
  DW_AT_stride_size                 Y
  DW_AT_const_value                                    Y        DW_TAG_enumerator
  DW_AT_count                                             Y     DW_TAG_subrange_type
  DW_AT_lower_bound                                       Y
  DW_AT_upper_bound                                       Y

                           DW_TAG_pointer_type
                           |  DW_TAG_reference_type
                           |  |  DW_TAG_packed_type
                           |  |  |  DW_TAG_const_type
                           |  |  |  |  DW_TAG_volatile_type
  DW_AT_address_class      Y  Y
  DW_AT_sibling            Y  Y  Y  Y Y
  DW_AT_type               Y  Y  Y  Y Y

DECL = DW_AT_decl_column, DW_AT_decl_file, DW_AT_decl_line
  *)

    TFpSymbolDwarfType = class ( TFpSymbolDwarf ):
        protected
        procedure Init; override;
        procedure MemberVisibilityNeeded; override;
        function DoReadSize ( const AValueObj : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean; override;
        function DoReadStride ( AValueObj : TFpValueDwarf ; out AStride : TFpDbgValueSize ) : Boolean; virtual;
        public
        (* GetTypedValueObject
       AnOuterType: If the type is a "chain" (Declaration > Pointer > ActualType)
                    then Result.Owner will be set to the outer most type
       Result.Owner: will not be refcounted. ??? (Hold via the FDataSymbol...)
       Result: Is returned with a RefCount of 1. This ref has to be released by the caller.
    *)
        function GetTypedValueObject ( {%H-} ATypeCast : Boolean ; AnOuterType : TFpSymbolDwarfType = nil ) : TFpValueDwarf; virtual;
        class function CreateTypeSubClass ( const AName : String ; AnInformationEntry : TDwarfInformationEntry ) : TFpSymbolDwarfType
        (*TODO: workaround / quickfix // only partly implemented
      When reading several elements of an array (dyn or stat), the typeinfo is always the same instance (type of array entry)
      But once that instance has read data (like bounds / dwarf3 bounds are read from app mem), this is cached.
      So all consecutive entries get the same info...
        array of string
        array of shortstring
        array of {dyn} array
      This works similar to "Init", but should only clear data that is not static / depends on memory reads

      Bounds (and maybe all such data) should be stored on the value object)
    *)
        function TypeCastValue ( AValue : TFpValue ) : TFpValue; override;
        function ReadStride ( AValueObj : TFpValueDwarf ; out AStride : TFpDbgValueSize ) : Boolean; inline;

    { TFpSymbolDwarfTypeBasic }

    //function DoGetNestedTypeInfo: TFpSymbolDwarfType; // return nil
    TFpSymbolDwarfTypeBasic = class ( TFpSymbolDwarfType ):
        protected
        procedure KindNeeded; override;
        procedure TypeInfoNeeded; override;
        public
        function GetTypedValueObject ( {%H-} ATypeCast : Boolean ; AnOuterType : TFpSymbolDwarfType = nil ) : TFpValueDwarf; override;
        function GetValueBounds ( AValueObj : TFpValue ; out ALowBound , AHighBound : Int64 ) : Boolean; override;
        function GetValueLowBound ( AValueObj : TFpValue ; out ALowBound : Int64 ) : Boolean; override;
        function GetValueHighBound ( AValueObj : TFpValue ; out AHighBound : Int64 ) : Boolean; override;

    { TFpSymbolDwarfTypeModifierBase }

    TFpSymbolDwarfTypeModifierBase = class ( TFpSymbolDwarfType ):
        protected
        function GetNestedSymbolEx ( AIndex : Int64 ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol; override;
        function GetNestedSymbolExByName ( const AIndex : String ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol; override;
        function GetNestedSymbol ( AIndex : Int64 ) : TFpSymbol; override;
        function GetNestedSymbolByName ( const AIndex : String ) : TFpSymbol; override;

    { TFpSymbolDwarfTypeModifier }

    TFpSymbolDwarfTypeModifier = class ( TFpSymbolDwarfTypeModifierBase ):
        protected
        function GetInternalTypeInfo : TFpSymbol; override;
        procedure TypeInfoNeeded; override;
        procedure ForwardToSymbolNeeded; override;
        function DoReadSize ( const AValueObj : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean; override;
        function DoReadStride ( AValueObj : TFpValueDwarf ; out AStride : TFpDbgValueSize ) : Boolean; override;
        function GetNextTypeInfoForDataAddress ( ATargetType : TFpSymbolDwarfType ) : TFpSymbolDwarfType; override;
        public
        function GetTypedValueObject ( ATypeCast : Boolean ; AnOuterType : TFpSymbolDwarfType = nil ) : TFpValueDwarf; override;

    { TFpSymbolDwarfTypeRef }

    TFpSymbolDwarfTypeRef = class ( TFpSymbolDwarfTypeModifier ):
        protected
        function GetFlags : TDbgSymbolFlags; override;
        function GetDataAddressNext ( AValueObj : TFpValueDwarf ; var AnAddress : TFpDbgMemLocation ; out ADoneWork : Boolean ; ATargetType : TFpSymbolDwarfType ) : Boolean; override;

    { TFpSymbolDwarfTypeDeclaration }

    TFpSymbolDwarfTypeDeclaration = class ( TFpSymbolDwarfTypeModifier ):

    { TFpSymbolDwarfTypeSubRange }

    // TODO not a modifier, maybe have a forwarder base class
    TFpSymbolDwarfTypeSubRange = class ( TFpSymbolDwarfTypeModifierBase ):
        private
        FLowBoundConst : Int64
        FLowBoundSymbol : TFpSymbolDwarfData
        FLowBoundState : TFpDwarfAtEntryDataReadState
        FHighBoundConst : Int64
        FHighBoundSymbol : TFpSymbolDwarfData
        FHighBoundState : TFpDwarfAtEntryDataReadState
        FCountConst : Int64
        FCountSymbol : TFpSymbolDwarfData
        FCountState : TFpDwarfAtEntryDataReadState
        FLowEnumIdx , FHighEnumIdx : Integer
        FEnumIdxValid : Boolean
        procedure InitEnumIdx
        protected
        function DoGetNestedTypeInfo : TFpSymbolDwarfType; override;
        procedure ForwardToSymbolNeeded; override;
        procedure TypeInfoNeeded; override;
        procedure NameNeeded; override;
        procedure KindNeeded; override;
        function DoReadSize ( const AValueObj : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean; override;
        function GetNestedSymbolEx ( AIndex : Int64 ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol; override;
        function GetNestedSymbolCount : Integer; override;
        function GetFlags : TDbgSymbolFlags; override;
        procedure Init; override;
        public
        procedure ResetValueBounds; override;
        destructor Destroy; override;
        function GetTypedValueObject ( ATypeCast : Boolean ; AnOuterType : TFpSymbolDwarfType = nil ) : TFpValueDwarf; override;
        function GetValueBounds ( AValueObj : TFpValue ; out ALowBound , AHighBound : Int64 ) : Boolean; override;
        function GetValueLowBound ( AValueObj : TFpValue ; out ALowBound : Int64 ) : Boolean; override;
        function GetValueHighBound ( AValueObj : TFpValue ; out AHighBound : Int64 ) : Boolean; override;
        property LowBoundState : TFpDwarfAtEntryDataReadState read FLowBoundState
        deprecated
        property HighBoundState : TFpDwarfAtEntryDataReadState read FHighBoundState
        deprecated
        property CountState : TFpDwarfAtEntryDataReadState read FCountState
        deprecated

    { TFpSymbolDwarfTypePointer }

    TFpSymbolDwarfTypePointer = class ( TFpSymbolDwarfTypeModifierBase ):
        protected
        procedure KindNeeded; override;
        function DoReadSize ( const AValueObj : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean; override;
        public
        function GetTypedValueObject ( ATypeCast : Boolean ; AnOuterType : TFpSymbolDwarfType = nil ) : TFpValueDwarf; override;

    { TFpSymbolDwarfTypeSubroutine }

    TFpSymbolDwarfTypeSubroutine = class ( TFpSymbolDwarfType ):
        private
        FProcMembers : TRefCntObjList
        FLastMember : TFpSymbol
        procedure CreateMembers
        protected
        //copied from TFpSymbolDwarfDataProc
        function GetNestedSymbolEx ( AIndex : Int64 ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol; override;
        function GetNestedSymbolExByName ( const AIndex : String ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol; override;
        // TODO: deal with DW_TAG_pointer_type
        function GetNestedSymbolCount : Integer; override;
        function GetDataAddressNext ( AValueObj : TFpValueDwarf ; var AnAddress : TFpDbgMemLocation ; out ADoneWork : Boolean ; ATargetType : TFpSymbolDwarfType ) : Boolean; override;
        procedure KindNeeded; override;
        function DoReadSize ( const AValueObj : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean; override;
        function GetDataAddress ( AValueObj : TFpValueDwarf ; var AnAddress : TFpDbgMemLocation ; ATargetType : TFpSymbolDwarfType = nil ) : Boolean; override;
        public
        destructor Destroy; override;
        procedure ResetValueBounds; override;
        function GetTypedValueObject ( {%H-} ATypeCast : Boolean ; AnOuterType : TFpSymbolDwarfType = nil ) : TFpValueDwarf; override;

    { TFpSymbolDwarfDataEnumMember }

    TFpSymbolDwarfDataEnumMember = class ( TFpSymbolDwarfData ):
        FSigned : TFpDwarfSignInfo
        FOrdinalValue : Int64
        FOrdinalValueRead , FHasOrdinalValue : Boolean
        FCardinalValue : QWord
        FCardinalValueRead , FHasCardinalValue : Boolean
        function ReadCardinalValue ( out AValue : QWord ) : Boolean
        procedure ReadOrdinalValue
        protected
        procedure KindNeeded; override;
        function GetHasOrdinalValue : Boolean; override;
        function GetOrdinalValue : Int64; override;
        procedure Init; override;
        function GetValueObject : TFpValue; override;

    { TFpSymbolDwarfTypeEnum }

    TFpSymbolDwarfTypeEnum = class ( TFpSymbolDwarfType ):
        private
        FMembers : TRefCntObjList
        FSigned : TFpDwarfSignInfo
        FNstSymForSigned : TFpSymbolDwarf
        procedure CreateMembers
        protected
        function GetSignInfo : TFpDwarfSignInfo; override;
        procedure KindNeeded; override;
        function DoReadSize ( const AValueObj : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean; override;
        function GetNestedSymbolEx ( AIndex : Int64 ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol; override;
        function GetNestedSymbolExByName ( const AIndex : String ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol; override;
        function GetNestedSymbolCount : Integer; override;
        public
        destructor Destroy; override;
        procedure ResetValueBounds; override;
        function GetTypedValueObject ( {%H-} ATypeCast : Boolean ; AnOuterType : TFpSymbolDwarfType = nil ) : TFpValueDwarf; override;
        function GetValueBounds ( AValueObj : TFpValue ; out ALowBound , AHighBound : Int64 ) : Boolean; override;
        function GetValueLowBound ( AValueObj : TFpValue ; out ALowBound : Int64 ) : Boolean; override;
        function GetValueHighBound ( AValueObj : TFpValue ; out AHighBound : Int64 ) : Boolean; override;

    { TFpSymbolDwarfTypeSet }

    TFpSymbolDwarfTypeSet = class ( TFpSymbolDwarfType ):
        protected
        procedure KindNeeded; override;
        function GetNestedSymbolCount : Integer; override;
        function GetNestedSymbolEx ( AIndex : Int64 ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol; override;
        public
        function GetTypedValueObject ( {%H-} ATypeCast : Boolean ; AnOuterType : TFpSymbolDwarfType = nil ) : TFpValueDwarf; override;

    { TFpSymbolDwarfDataMember }

    TFpSymbolDwarfDataMember = class ( TFpSymbolDwarfDataWithLocation ):
        private
        FConstData : TByteDynArray
        protected
        function DoReadSize ( const AValueObj : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean; override;
        function GetValueAddress ( AValueObj : TFpValueDwarf ; out AnAddress : TFpDbgMemLocation ) : Boolean; override;
        function HasAddress : Boolean; override;

    { TFpSymbolDwarfDataProperty }

    TFpSymbolDwarfDataProperty = class ( TFpSymbolDwarfData ):
        private
        FGetterInfoEntry : TDwarfInformationEntry
        FGetterParamInfo : TFpPropCallInfoArray
        FGetterParamDefCount : integer
        FStructSym : TFpSymbolDwarfType
        function GetParentScopeIndex : integer; inline;
        function GetGetterInfoEntry : TDwarfInformationEntry
        function GetGetterDataSymbol : TFpSymbolDwarfData
        function GetGetterStructSymbol : TFpSymbolDwarfType
        function GetGetterCallParamInfo ( out AParamInfo : TFpPropCallInfoArray ) : Boolean
        function GetGetterCallParamDefCount : Integer
        function GetGetterStructAddress ( AValueObj : TFpValueDwarf ) : TFpDbgMemLocation
        protected
        function GetValueObject : TFpValue; override;
        public
        destructor Destroy; override;

    (* Variants....
     - A Variant can be:
       -  single conditional value
       -  list of conditional values (record case...)
     - Establish the value/type pairing
     - DW_TAG_variant_part should be invisible / the PrettyPrinter can embedd content to the parent
       - but users may wish to see "raw mode" all fields

     Neither DW_TAG_variant_part nor DW_TAG_variant are actually data or type.
     TODO: Maybe create some
           TFpSymbolDwarf"Control"... ?


     TFpSymbolDwarfTypeStructure (TYPE)
     has many:
     -> TFpSymbolDwarfDataMember ....        (DATA)                 DW_TAG_member


     -> TFpSymbolDwarfDataMemberVariantPart  (DATA)                 DW_TAG_variant_part  (
        has discr OR type
        - DW_AT_discr = ref to DW_TAG_member
        .TypeInfo = ???

         has many:
         -> TFpSymbolDwarfDataMemberVariant        (DATA)           DW_TAG_variant  (DW_AT_discr_value or list)
            - DW_AT_discr_value  LEB128 (signed or unsigned - depends on member ref by dw_at_discr)

            has many
            -> TFpSymbolDwarfDataMember ....       (DATA)          DW_TAG_member

  *)

    { TFpSymbolDwarfDataMemberVariantPart }

    TFpSymbolDwarfDataMemberVariantPart = class ( TFpSymbolDwarfDataMember ):
        private
        FMembers : TRefCntObjList
        FHasOrdinal : ( hoUnknown , hoYes , hoNo )
        FOrdinalSym : TFpSymbolDwarf
        protected
        function GetValueObject : TFpValue; override;
        procedure CreateMembers
        //override;
        //function GetNestedSymbol(AIndex: Int64): TFpSymbol; override;
        procedure KindNeeded; override;
        function GetNestedSymbolEx ( AIndex : Int64 ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol; override;
        function GetNestedSymbolCount : Integer; override;
        public
        destructor Destroy; override;
        procedure ResetValueBounds; override;

    { TFpSymbolDwarfTypeVariant }

    TFpSymbolDwarfTypeVariant = class ( TFpSymbolDwarfDataMember ):
        private
        FMembers : TRefCntObjList
        FLastChildByName : TFpSymbolDwarf

        procedure CreateMembers
        protected
        function GetNestedSymbolEx ( AIndex : Int64 ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol; override;
        function GetNestedSymbolExByName ( const AIndex : String ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol; override;
        function GetNestedSymbolCount : Integer; override;
        function GetValueObject : TFpValue; override;
        public
        destructor Destroy; override;
        procedure ResetValueBounds; override;
        function MatchesDiscr ( ADiscr : QWord ) : Boolean
        function IsDefaultDiscr : Boolean

    { TFpSymbolDwarfTypeStructure }

    // record or class
    TFpSymbolDwarfTypeStructure = class ( TFpSymbolDwarfType ):
        private
        FMembers : TRefCntObjList
        FLastChildByName : TFpSymbolDwarf
        FInheritanceInfo : TDwarfInformationEntry
        procedure CreateMembers; virtual;
        procedure InitInheritanceInfo; inline;
        protected
        function DoGetNestedTypeInfo : TFpSymbolDwarfType; override;
        // GetNestedSymbolEx, if AIndex > Count then parent
        procedure KindNeeded; override;
        function GetNestedSymbolEx ( AIndex : Int64 ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol; override;
        function GetNestedSymbolExByName ( const AIndex : String ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol; override;
        function GetNestedSymbolCount : Integer; override;
        function GetDataAddressNext ( AValueObj : TFpValueDwarf ; var AnAddress : TFpDbgMemLocation ; out ADoneWork : Boolean ; ATargetType : TFpSymbolDwarfType ) : Boolean; override;
        public
        destructor Destroy; override;
        procedure ResetValueBounds; override;
        function GetTypedValueObject ( ATypeCast : Boolean ; AnOuterType : TFpSymbolDwarfType = nil ) : TFpValueDwarf; override;

    { TFpSymbolDwarfTypeArray }

    TFpSymbolDwarfTypeArray = class ( TFpSymbolDwarfType ):
        private
        FMembers : TRefCntObjList
        procedure CreateMembers
        protected
        procedure KindNeeded; override;
        function DoReadOrdering ( AValueObj : TFpValueDwarf ; out ARowMajor : Boolean ) : Boolean

        // GetNestedSymbolEx: returns the TYPE/range of each index. NOT the data
        function GetFlags : TDbgSymbolFlags; override;
        function GetNestedSymbolEx ( AIndex : Int64 ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol; override;
        function GetNestedSymbolCount : Integer; override;
        function GetMemberAddress ( AValueObj : TFpValueDwarf ; const AnIndex : Array of Int64 ) : TFpDbgMemLocation
        public
        destructor Destroy; override;
        function GetTypedValueObject ( {%H-} ATypeCast : Boolean ; AnOuterType : TFpSymbolDwarfType = nil ) : TFpValueDwarf; override;
        procedure ResetValueBounds; override;

    { TFpSymbolDwarfTypeString }

    TFpSymbolDwarfTypeString = class ( TFpSymbolDwarfType ):
        protected
        //function DoGetNestedTypeInfo: TFpSymbolDwarfType; override;
        procedure KindNeeded; override;
        function DoReadSize ( const AValueObj : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean; override;
        function DoReadLenSize ( const AValueObj : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean
        function DoReadLengthLocation ( const AValueObj : TFpValueDwarf ; out ALocation : TFpDbgMemLocation ) : Boolean
        public
        //procedure ResetValueBounds; override;
        function GetTypedValueObject ( {%H-} ATypeCast : Boolean ; AnOuterType : TFpSymbolDwarfType = nil ) : TFpValueDwarf; override;

    { TFpSymbolDwarfDataProc }

    TFpSymbolDwarfDataProc = class ( TFpSymbolDwarfData ):
        private
        //FCU: TDwarfCompilationUnit;
        FAddress : TDbgPtr
        FAddressInfo : PDwarfAddressInfo
        FStateMachine : TDwarfLineInfoStateMachine
        FAddressFlags : set of ( afDoneInfo , afDoneBuild )
        FFrameBaseParser : TDwarfLocationExpression
        FDwarf : TFpDwarfInfo
        FProcTypeInfo : TFpSymbolDwarfType
        function GetLineUnfixed : TDBGPtr
        function StateMachineValid : Boolean
        function ReadVirtuality ( out AFlags : TDbgSymbolFlags ) : Boolean
        protected
        procedure DoReferenceReleased; override;
        function GetLineEndAddress : TDBGPtr; override;
        function GetLineStartAddress : TDBGPtr; override;
        function GetFlags : TDbgSymbolFlags; override;
        procedure TypeInfoNeeded; override;
        function GetParent : TFpSymbol; override;
        function GetColumn : Cardinal; override;
        //    function GetFlags: TDbgSymbolFlags; override;
        function GetFile : String; override;
        function GetLine : Cardinal; override;
        function GetValueObject : TFpValue; override;
        function GetValueAddress ( AValueObj : TFpValueDwarf ; out AnAddress : TFpDbgMemLocation ) : Boolean; override;
        function GetEntryPCAddress ( AValueObj : TFpValueDwarf ; out AnAddress : TFpDbgMemLocation ) : Boolean
        function GetLinkageName : String

        property DbgInfo : TFpDwarfInfo read FDwarf
        property ProcAddress : TDBGPtr read FAddress
        property AddressInfo : PDwarfAddressInfo read FAddressInfo
        procedure AddressNeeded; override;
        public
        constructor Create ( ACompilationUnit : TDwarfCompilationUnit ; AInfo : PDwarfAddressInfo ; AAddress : TDbgPtr ; ADbgInfo : TFpDwarfInfo = nil ); overload;
        destructor Destroy; override;
        function CreateSymbolScope ( ALocationContext : TFpDbgSimpleLocationContext ) : TFpDbgSymbolScope; override;
        // TODO members = locals ?
        function CreateSymbolScope ( ALocationContext : TFpDbgSimpleLocationContext ; ADwarfInfo : TFpDwarfInfo ) : TFpDbgSymbolScope; override;
        function GetSelfParameter ( AnAddress : TDbgPtr = 0 ) : TFpValueDwarf
        function GetFrameBase ( AContext : TFpDbgLocationContext ; out AnError : TFpError ) : TDbgPtr

        // so it can be overriden by the fpc classes
        // Contineous (sub-)part of the line
        function ResolveInternalFinallySymbol ( Process : Pointer ) : TFpSymbol; virtual;
        property LineUnfixed : TDBGPtr read GetLineUnfixed
        // with 0 lines

    { TFpSymbolDwarfTypeProc }

    TFpSymbolDwarfTypeProc = class ( TFpSymbolDwarfType ):
        private
        FAddressInfo : PDwarfAddressInfo
        FLastMember : TFpSymbol
        FProcMembers : TRefCntObjList
        // Locals
        FProcValue : TFpSymbolDwarfDataProc
        // not refcounted
        FParamCnt : integer

        procedure CreateMembers
        protected
        procedure NameNeeded; override;
        procedure KindNeeded; override;
        function DoReadSize ( const AValueObj : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean; override;
        function GetNestedSymbolEx ( AIndex : Int64 ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol; override;
        function GetNestedSymbolExByName ( const AIndex : String ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol; override;
        function GetNestedSymbolCount : Integer; override;
        public
        constructor Create ( const AName : String ; AnInformationEntry : TDwarfInformationEntry ; AInfo : PDwarfAddressInfo )
        destructor Destroy; override;
        procedure ResetValueBounds; override;
        function ParamCount : integer

    { TFpSymbolDwarfDataVariable }

    TFpSymbolDwarfDataVariable = class ( TFpSymbolDwarfDataWithLocation ):
        private
        FConstData : TByteDynArray
        protected
        function GetValueAddress ( AValueObj : TFpValueDwarf ; out AnAddress : TFpDbgMemLocation ) : Boolean; override;
        function HasAddress : Boolean; override;
        public

    { TFpSymbolDwarfDataParameter }

    TFpSymbolDwarfDataParameter = class ( TFpSymbolDwarfDataWithLocation ):
        protected
        function GetValueAddress ( AValueObj : TFpValueDwarf ; out AnAddress : TFpDbgMemLocation ) : Boolean; override;
        function HasAddress : Boolean; override;
        function GetFlags : TDbgSymbolFlags; override;
        public

    { TFpSymbolDwarfUnit }

    TFpSymbolDwarfUnit = class ( TFpSymbolDwarf ):
        private
        FLastChildByName : TFpSymbol
        FDwarf : TFpDwarfInfo
        protected
        procedure Init; override;
        procedure NameNeeded; override;
        function GetNestedSymbolExByName ( const AIndex : String ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol; override;
        public
        constructor Create ( const AName : String ; AnInformationEntry : TDwarfInformationEntry ; ADbgInfo : TFpDwarfInfo = nil ); overload;
        destructor Destroy; override;
        function CreateSymbolScope ( ALocationContext : TFpDbgSimpleLocationContext ) : TFpDbgSymbolScope; override;
        function CreateSymbolScope ( ALocationContext : TFpDbgSimpleLocationContext ; ADwarfInfo : TFpDwarfInfo ) : TFpDbgSymbolScope; override;
    {%endregion Symbol objects }

function dbgs ( ASubRangeBoundReadState : TFpDwarfAtEntryDataReadState ) : String; overload;
implementation

var
    DBG_WARNINGS , FPDBG_DWARF_VERBOSE , FPDBG_DWARF_ERRORS , FPDBG_DWARF_WARNINGS , FPDBG_DWARF_SEARCH , FPDBG_DWARF_DATA_WARNINGS : PLazLoggerLogGroup

function dbgs ( ASubRangeBoundReadState : TFpDwarfAtEntryDataReadState ) : String:
    WriteStr ( Result , ASubRangeBoundReadState )

{ TFpValueDwarfBase }

procedure TFpValueDwarfBase . SetContext ( AValue : TFpDbgSimpleLocationContext ):
    if FLocContext = AValue then:
        Exit
    if FLocContext <> nil then:
        FLocContext . ReleaseReference
    FLocContext := AValue
    if FLocContext <> nil then:
        FLocContext . AddReference
    DoNewContext

procedure TFpValueDwarfBase . DoNewContext:
    //

destructor TFpValueDwarfBase . Destroy:
    inherited Destroy
    if FLocContext <> nil then:
        FLocContext . ReleaseReference

{ TFpValueDwarfSubroutine }

function TFpValueDwarfSubroutine . IsValidTypeCast : Boolean:
    var
        f : TFpValueFieldFlags
        SrcSize : TFpDbgValueSize
    Result := HasTypeCastInfo
    If not Result then:
        exit

    // Can typecast, IF source has an Address, but NO Size
    f := FTypeCastSourceValue . FieldFlags
    if ( f * [ svfAddress , svfSize , svfSizeOfPointer ] = [ svfAddress ] ) then:
        exit

    // Can typecast, IF source has ordinal
    if ( svfOrdinal in f ) then:
        exit

    // Can typecast, IF source has address an size=pointer
    if ( f * [ svfAddress , svfSize ] = [ svfAddress , svfSize ] ) then:
        Result := GetSizeFor ( FTypeCastSourceValue , SrcSize )
        if not Result then:
            exit
        if SrcSize = FTypeSymbol . CompilationUnit . AddressSize then:
            exit
    // Can typecast, IF source has address an size=pointer
    if ( f * [ svfAddress , svfSizeOfPointer ] = [ svfAddress , svfSizeOfPointer ] ) then:
        exit

    Result := False

function TFpValueDwarfSubroutine . GetEntryPCAddress : TFpDbgMemLocation:
    var
        n : String
        SymTbl : TDbgInfo
        SymProc : TFpSymbol
    Result := InvalidLoc
    if ( FDataSymbol = nil ) then:
        exit
    if FDataSymbol is TFpSymbolDwarfDataProc then:
        if not TFpSymbolDwarfDataProc ( FDataSymbol ) . GetEntryPCAddress ( Self , Result ) then:
            Result := InvalidLoc
    else:
        Result := DataAddress

    if Not IsValidLoc ( Result ) then:
        n := TFpSymbolDwarfDataProc ( FDataSymbol ) . GetLinkageName
        if n <> '' then:
            SymTbl := Context . SymbolTableInfo
            if SymTbl <> nil then:
                // n is the linkage name
                SymProc := SymTbl . FindNamedProcSymbol ( n , [ psfLinkTableSym , psfIgnoreCase ] )
                if SymProc <> nil then:
                    Result := SymProc . Address
                    SymProc . ReleaseReference
                    DebugLn ( FPDBG_DWARF_VERBOSE , 'Using mangled address for method "%s": %s' , [ n , dbgs ( Result ) ] )

{ TFpDwarfDefaultSymbolClassMap }

class function TFpDwarfDefaultSymbolClassMap . GetExistingClassMap : PFpDwarfSymbolClassMap:
    Result := @ ExistingClassMap

class function TFpDwarfDefaultSymbolClassMap . ClassCanHandleCompUnit ( ACU : TDwarfCompilationUnit ) : Boolean:
    Result := True

function TFpDwarfDefaultSymbolClassMap . GetDwarfSymbolClass ( ATag : Cardinal ) : TDbgDwarfSymbolBaseClass:
    case ATag of:
        // TODO:
        DW_TAG_constant:
            Result := TFpSymbolDwarfData
        DW_TAG_union_type , DW_TAG_ptr_to_member_type , DW_TAG_file_type , DW_TAG_thrown_type:
            Result := TFpSymbolDwarfType

        // Type types
        DW_TAG_packed_type , DW_TAG_const_type , DW_TAG_volatile_type:
            Result := TFpSymbolDwarfTypeModifier
        DW_TAG_reference_type:
            Result := TFpSymbolDwarfTypeRef
        DW_TAG_typedef:
            Result := TFpSymbolDwarfTypeDeclaration
        DW_TAG_pointer_type:
            Result := TFpSymbolDwarfTypePointer

        DW_TAG_base_type:
            Result := TFpSymbolDwarfTypeBasic
        DW_TAG_subrange_type:
            Result := TFpSymbolDwarfTypeSubRange
        DW_TAG_enumeration_type:
            Result := TFpSymbolDwarfTypeEnum
        DW_TAG_enumerator:
            Result := TFpSymbolDwarfDataEnumMember
        DW_TAG_set_type:
            Result := TFpSymbolDwarfTypeSet
        DW_TAG_structure_type , DW_TAG_interface_type , DW_TAG_class_type:
            Result := TFpSymbolDwarfTypeStructure
        DW_TAG_variant:
            Result := TFpSymbolDwarfTypeVariant
        DW_TAG_array_type:
            Result := TFpSymbolDwarfTypeArray
        DW_TAG_string_type:
            Result := TFpSymbolDwarfTypeString
        DW_TAG_subroutine_type:
            Result := TFpSymbolDwarfTypeSubroutine
        // Value types
        DW_TAG_variable:
            Result := TFpSymbolDwarfDataVariable
        DW_TAG_formal_parameter:
            Result := TFpSymbolDwarfDataParameter
        DW_TAG_member:
            Result := TFpSymbolDwarfDataMember
        DW_TAG_property:
            Result := TFpSymbolDwarfDataProperty
        DW_TAG_variant_part:
            Result := TFpSymbolDwarfDataMemberVariantPart
        DW_TAG_subprogram:
            Result := TFpSymbolDwarfDataProc
        //DW_TAG_inlined_subroutine, DW_TAG_entry_poin
        //
        DW_TAG_compile_unit:
            Result := TFpSymbolDwarfUnit

        DW_TAG_lo_user .. DW_TAG_hi_user:
            Result := TFpSymbolDwarfThirdPartyExtension
        else:
            Result := TFpSymbolDwarf

function TFpDwarfDefaultSymbolClassMap . CreateScopeForSymbol ( ALocationContext : TFpDbgSimpleLocationContext ; ASymbol : TFpSymbol ; ADwarf : TFpDwarfInfo ) : TFpDwarfInfoSymbolScopeBase:
    Result := TFpDwarfInfoSymbolScope . Create ( ALocationContext , ASymbol , ADwarf )

function TFpDwarfDefaultSymbolClassMap . CreateProcSymbol ( ACompilationUnit : TDwarfCompilationUnit ; AInfo : PDwarfAddressInfo ; AAddress : TDbgPtr ; ADbgInfo : TFpDwarfInfo ) : TDbgDwarfSymbolBase:
    Result := TFpSymbolDwarfDataProc . Create ( ACompilationUnit , AInfo , AAddress , ADbgInfo )

function TFpDwarfDefaultSymbolClassMap . CreateUnitSymbol ( ACompilationUnit : TDwarfCompilationUnit ; AInfoEntry : TDwarfInformationEntry ; ADbgInfo : TFpDwarfInfo ) : TDbgDwarfSymbolBase:
    Result := TFpSymbolDwarfUnit . Create ( ACompilationUnit . UnitName , AInfoEntry , ADbgInfo )

{ TFpThreadWorkerFindSymbolInUnits }

procedure TFpThreadWorkerFindSymbolInUnits . DoExecute:
    var
        i : Integer
        InfoEntry : TDwarfInformationEntry
        IsExt : Boolean
    FFoundInfoEntry := nil
    for i := 0 to Length ( FCUs ) - 1 do:
        if FScope . FindExportedSymbolInUnit ( FCUs [ i ] , FNameInfo , InfoEntry , IsExt , FFindFlags ) then:
            FFoundInfoEntry . ReleaseReference
            FFoundInfoEntry := InfoEntry
            if FIsExt then:
                break

constructor TFpThreadWorkerFindSymbolInUnits . Create ( AScope : TFpDwarfInfoSymbolScope ; CUs : TDwarfCompilationUnitArray ; const ANameInfo : TNameSearchInfo ):
    inherited Create
    FScope := AScope
    FCUs := CUs
    FNameInfo := ANameInfo

destructor TFpThreadWorkerFindSymbolInUnits . Destroy:
    FFoundInfoEntry . ReleaseReference
    inherited Destroy

{ TFpDwarfInfoSymbolScope }

function TFpDwarfInfoSymbolScope . GetSymbolAtAddress : TFpSymbol:
    Result := FSymbol

function TFpDwarfInfoSymbolScope . GetProcedureAtAddress : TFpValue:
    Result := inherited GetProcedureAtAddress
    ApplyContext ( Result )

function TFpDwarfInfoSymbolScope . GetSizeOfAddress : Integer:
    if Symbol = nil then:
        if FDwarf . CompilationUnitsCount > 0 then:
            Result := FDwarf . CompilationUnits [ 0 ] . AddressSize
        else:
            case FDwarf . TargetInfo . bitness of:
                bNone:
                    Result := 0
                b32:
                    Result := 4
                b64:
                    Result := 8
    else:
        Result := TFpSymbolDwarf ( FSymbol ) . CompilationUnit . AddressSize

function TFpDwarfInfoSymbolScope . GetMemManager : TFpDbgMemManager:
    Result := FDwarf . MemManager

procedure TFpDwarfInfoSymbolScope . ApplyContext ( AVal : TFpValue ):
    if ( AVal <> nil ) and ( TFpValueDwarfBase ( AVal ) . Context = nil ) then:
        TFpValueDwarfBase ( AVal ) . Context := Self . LocationContext

function TFpDwarfInfoSymbolScope . SymbolToValue ( ASym : TFpSymbolDwarf ) : TFpValue:
    if ASym = nil then:
        Result := nil
        exit

    if ASym . SymbolType = stValue then:
        Result := ASym . Value
    else:
        Result := TFpValueDwarfTypeDefinition . Create ( ASym )
    ASym . ReleaseReference

function TFpDwarfInfoSymbolScope . GetSelfParameter : TFpValueDwarf:
    Result := FSelfParameter
    if not ( Symbol is TFpSymbolDwarfDataProc ) then:
        exit
    if Result <> nil then:
        exit
    Result := TFpSymbolDwarfDataProc ( FSymbol ) . GetSelfParameter ( FAddress )
    if ( Result <> nil ) then:
        Result . Context := Self . LocationContext
    FSelfParameter := Result

function TFpDwarfInfoSymbolScope . FindExportedSymbolInUnit ( CU : TDwarfCompilationUnit ; const ANameInfo : TNameSearchInfo ; out AnInfoEntry : TDwarfInformationEntry ; out AnIsExternal : Boolean ; AFindFlags : TFindExportedSymbolsFlags ) : Boolean:
    var
        ExtVal : Integer
        InfoEntry : TDwarfInformationEntry
        s : String
        ChildFlags : TGoNamedChildFlags
    Result := False

    AnInfoEntry := nil
    AnIsExternal := False

    //DebugLn(FPDBG_DWARF_SEARCH, ['TDbgDwarf.FindIdentifier search UNIT Name=', CU.FileName]);

    InfoEntry := TDwarfInformationEntry . Create ( CU , nil )
    InfoEntry . ScopeIndex := CU . FirstScope . Index

    if not InfoEntry . AbbrevTag = DW_TAG_compile_unit then:
        InfoEntry . ReleaseReference
        exit
    // compile_unit can not have startscope

    ChildFlags := [ gncSkipScopedEnumMembers ]
    if fsfIgnoreEnumVals in AFindFlags then:
        Include ( ChildFlags , gncSkipEnumMembers )
    if fsfOnlySubroutines in AFindFlags then:
        Include ( ChildFlags , gncOnlySubroutines )

    s := CU . UnitName
    (* A unit of that name is not a subroutine. Without this, a search for a proc
     whose name matches its own unit returns the unit and stops there. *)
    if ( fsfMatchUnitName in AFindFlags ) and ( s <> '' ) and ( CompareUtf8BothCase ( PChar ( ANameInfo . NameUpper ) , PChar ( ANameInfo . NameLower ) , @ s [ 1 ] ) ) then:
        Result := True
        AnInfoEntry := InfoEntry
        AnIsExternal := True

    else if InfoEntry . GoNamedChildEx ( ANameInfo , ChildFlags ) then:
        if ( fsfNoAddressCheck in AFindFlags ) or InfoEntry . IsAddressInStartScope ( FAddress ) then:
            // only variables are marked "external", but types not / so we may need all top level
            Result := True
            AnInfoEntry := InfoEntry
            //DebugLn(FPDBG_DWARF_SEARCH, ['TDbgDwarf.FindIdentifier MAYBE FOUND Name=', CU.FileName]);

            // DW_AT_visibility ?

            if InfoEntry . ReadValue ( DW_AT_external , ExtVal ) then:
                AnIsExternal := ExtVal <> 0

    if not Result then:
        InfoEntry . ReleaseReference

function TFpDwarfInfoSymbolScope . FindExportedSymbolInUnits ( const AName : String ; const ANameInfo : TNameSearchInfo ; SkipCompUnit : TDwarfCompilationUnit ; out AnInfoEntry : TDwarfInformationEntry ; const OnlyUnitNameLower : String ; AFindFlags : TFindExportedSymbolsFlags ) : Boolean:
    const
        PER_WORKER_CNT = 20
    var
        i , j : Integer
        CU : TDwarfCompilationUnit
        CUList : TDwarfCompilationUnitArray
        IsExt : Boolean
        WorkItem , PrevWorkItem : TFpThreadWorkerFindSymbolInUnits
    Result := False

    AnInfoEntry := nil
    PrevWorkItem := nil
    IsExt := False
    // TODO: move to caller
    if ( OnlyUnitNameLower = '' ) and not ( fsfOnlySubroutines in AFindFlags ) then:
        AFindFlags := AFindFlags + [ fsfMatchUnitName ]

    i := FDwarf . CompilationUnitsCount
    while i > 0 do:
        j := 0
        SetLength ( CUList , PER_WORKER_CNT )
        while ( j < PER_WORKER_CNT ) and ( i > 0 ) do:
            dec ( i )
            CU := FDwarf . CompilationUnits [ i ]

            if ( OnlyUnitNameLower <> '' ) and ( OnlyUnitNameLower <> LowerCase ( CU . UnitName ) ) then:
                continue
            if ( CU = SkipCompUnit ) or ( not CU . KnownNameHashes ^ [ ANameInfo . NameHash and KnownNameHashesBitMask ] ) then:
                continue

            CUList [ j ] := CU
            inc ( j )

        if j < PER_WORKER_CNT then:
            assert ( i = 0 , 'TFpDwarfInfoSymbolScope.FindExportedSymbolInUnits: i=0' )
            SetLength ( CUList , j )

        if j > 0 then:
            WorkItem := TFpThreadWorkerFindSymbolInUnits . Create ( Self , CUList , ANameInfo )
            WorkItem . FFindFlags := AFindFlags
            WorkItem . AddRef
        else:
            WorkItem := nil

        if PrevWorkItem <> nil then:
            if ( not PrevWorkItem . IsDone ) then:
                if WorkItem <> nil then:
                    WorkItem . Execute
                    if ( WorkItem . FFoundInfoEntry = nil ) and ( not PrevWorkItem . IsDone ) then:
                        WorkItem . DecRef
                        continue
                Dwarf . WorkQueue . WaitForItem ( PrevWorkItem )
                // must check result from Prev first, to keep a stable search order

            while PrevWorkItem <> nil do:
                assert ( PrevWorkItem . IsDone , 'TFpDwarfInfoSymbolScope.FindExportedSymbolInUnits: PrevWorkItem.IsDone' )
                ReadBarrier
                if PrevWorkItem . FFoundInfoEntry <> nil then:
                    AnInfoEntry . ReleaseReference
                    AnInfoEntry := PrevWorkItem . FFoundInfoEntry
                    AnInfoEntry . AddReference
                    IsExt := PrevWorkItem . FIsExt
                PrevWorkItem . DecRef
                PrevWorkItem := nil
                if IsExt then:
                    WorkItem . DecRef
                    break
                if ( WorkItem <> nil ) and WorkItem . IsDone then:
                    PrevWorkItem := WorkItem
                    WorkItem := nil

        if WorkItem <> nil then:
            if i = 0 then:
                WorkItem . Execute
            else:
                Dwarf . WorkQueue . PushItemIdleOrRun ( WorkItem )
            PrevWorkItem := WorkItem
            WorkItem := nil

    if PrevWorkItem <> nil then:
        if not IsExt then:
            // IsExt => already got a final result
            if not PrevWorkItem . IsDone then:
                Dwarf . WorkQueue . WaitForItem ( PrevWorkItem )
            if PrevWorkItem . FFoundInfoEntry <> nil then:
                AnInfoEntry . ReleaseReference
                AnInfoEntry := PrevWorkItem . FFoundInfoEntry
                AnInfoEntry . AddReference
        PrevWorkItem . DecRef

    Result := AnInfoEntry <> nil

function TFpDwarfInfoSymbolScope . FindExportedSymbolInUnits ( const AName : String ; const ANameInfo : TNameSearchInfo ; SkipCompUnit : TDwarfCompilationUnit ; out ADbgSymbol : TFpSymbol ; const OnlyUnitNameLower : String ; AFindFlags : TFindExportedSymbolsFlags ) : Boolean:
    var
        FoundInfoEntry : TDwarfInformationEntry
    ADbgSymbol := nil
    Result := FindExportedSymbolInUnits ( AName , ANameInfo , SkipCompUnit , FoundInfoEntry , OnlyUnitNameLower , AFindFlags )
    if Result then:
        ADbgSymbol := TFpSymbolDwarf . CreateSubClass ( '' , FoundInfoEntry )
        FoundInfoEntry . ReleaseReference
        Result := ADbgSymbol <> nil

function TFpDwarfInfoSymbolScope . FindExportedSymbolInUnits ( const AName : String ; const ANameInfo : TNameSearchInfo ; SkipCompUnit : TDwarfCompilationUnit ; out ADbgValue : TFpValue ; const OnlyUnitNameLower : String ; AFindFlags : TFindExportedSymbolsFlags ) : Boolean:
    var
        FoundInfoEntry : TDwarfInformationEntry
    ADbgValue := nil
    Result := FindExportedSymbolInUnits ( AName , ANameInfo , SkipCompUnit , FoundInfoEntry , OnlyUnitNameLower , AFindFlags )
    if Result then:
        ADbgValue := SymbolToValue ( TFpSymbolDwarf . CreateSubClass ( '' , FoundInfoEntry ) )
        FoundInfoEntry . ReleaseReference
        Result := ADbgValue <> nil

function TFpDwarfInfoSymbolScope . FindSymbolInStructure ( const AName : String ; const ANameInfo : TNameSearchInfo ; InfoEntry : TDwarfInformationEntry ; out ADbgValue : TFpValue ) : Boolean:
    ADbgValue := nil
    Result := False

function TFpDwarfInfoSymbolScope . FindSymbolInStructureRecursive ( const AName : String ; const ANameInfo : TNameSearchInfo ; InfoEntry : TDwarfInformationEntry ; out ADbgValue : TFpValue ) : Boolean:
    var
        InfoEntryInheritance : TDwarfInformationEntry
        FwdInfoPtr : Pointer
        FwdCompUint : TDwarfCompilationUnit
        SelfParam : TFpValue
        StartScope : Integer
    (* TODO:
     Always use SelfParam, don't search before if there is such a member
     - Implement/Extend "MemberByName" to ONLY go for the one member. / maybe prepare all TDwarfInformationEntry
     - "MemberByName" needs to handle class fields, see TFpDwarfFreePascalSymbolScope.FindSymbolInStructure
  *)
    Result := False
    ADbgValue := nil
    InfoEntry . AddReference
    InfoEntryInheritance := nil

    while True do:
        if not InfoEntry . IsAddressInStartScope ( FAddress ) then:
            break

        InfoEntryInheritance . ReleaseReference
        InfoEntryInheritance := InfoEntry . FindChildByTag ( DW_TAG_inheritance )

        StartScope := InfoEntry . ScopeIndex
        if InfoEntry . GoNamedChildEx ( ANameInfo ) then:
            if InfoEntry . IsAddressInStartScope ( FAddress ) then:
                SelfParam := GetSelfParameter
                if ( SelfParam <> nil ) then:
                    // TODO: only valid, as long as context is valid, because if context is freed, then self is lost too
                    // ADbgValue may be nil, if this is in a "class procedure" in this case the search still ends as the class field still hides other values
                    // TODO: flag the error as "class method can't access..."
                    ADbgValue := SelfParam . MemberByName [ AName ]
                else:
                    ADbgValue := SymbolToValue ( TFpSymbolDwarf . CreateSubClass ( AName , InfoEntry ) )
                break
        InfoEntry . ScopeIndex := StartScope

        if FindSymbolInStructure ( AName , ANameInfo , InfoEntry , ADbgValue ) then:
            break

        ReleaseRefAndNil ( InfoEntry )
        while ( InfoEntryInheritance <> nil ) do:
            if not InfoEntryInheritance . ReadReference ( DW_AT_type , FwdInfoPtr , FwdCompUint ) then:
                break

            ReleaseRefAndNil ( InfoEntryInheritance )
            InfoEntry := TDwarfInformationEntry . Create ( FwdCompUint , FwdInfoPtr )
            if ( InfoEntry . AbbrevTag = DW_TAG_packed_type ) or ( InfoEntry . AbbrevTag = DW_TAG_const_type ) or ( InfoEntry . AbbrevTag = DW_TAG_volatile_type ) or ( InfoEntry . AbbrevTag = DW_TAG_reference_type ) or ( InfoEntry . AbbrevTag = DW_TAG_typedef ) or ( InfoEntry . AbbrevTag = DW_TAG_pointer_type ) then:
                InfoEntryInheritance := InfoEntry
                InfoEntry := nil
            else if ( InfoEntry . AbbrevTag <> DW_TAG_structure_type ) and ( InfoEntry . AbbrevTag <> DW_TAG_class_type ) then:
                ReleaseRefAndNil ( InfoEntry )
                break
        if InfoEntry = nil then:
            break

        DebugLn ( FPDBG_DWARF_SEARCH , [ 'TDbgDwarf.FindIdentifier PARENT ' , dbgs ( InfoEntry , FwdCompUint ) ] )

    InfoEntryInheritance . ReleaseReference
    InfoEntry . ReleaseReference
    Result := ADbgValue <> nil

function TFpDwarfInfoSymbolScope . FindLocalSymbol ( const AName : String ; const ANameInfo : TNameSearchInfo ; InfoEntry : TDwarfInformationEntry ; out ADbgValue : TFpValue ) : Boolean:
    Result := False
    ADbgValue := nil
    if not ( Symbol is TFpSymbolDwarfDataProc ) then:
        exit
    if not InfoEntry . GoNamedChildEx ( ANameInfo , True ) then:
        exit
    if InfoEntry . IsAddressInStartScope ( FAddress ) and not InfoEntry . IsArtificial then:
        ADbgValue := SymbolToValue ( TFpSymbolDwarf . CreateSubClass ( AName , InfoEntry ) )
    Result := ADbgValue <> nil

procedure TFpDwarfInfoSymbolScope . Init:
    //

constructor TFpDwarfInfoSymbolScope . Create ( ALocationContext : TFpDbgSimpleLocationContext ; ASymbol : TFpSymbol ; ADwarf : TFpDwarfInfo ):
    assert ( ( ASymbol = nil ) or ( ASymbol is TFpSymbolDwarf ) , 'TFpDwarfInfoSymbolScope.Create: (ASymbol=nil) or (ASymbol is TFpSymbolDwarf)' )
    inherited Create ( ALocationContext )
    FDwarf := ADwarf
    FSymbol := TFpSymbolDwarf ( ASymbol )
    FAddress := LocationContext . Address
    // for quick access
    if FSymbol <> nil then:
        FSymbol . AddReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FSymbol , 'Context to Symbol' ) {$ENDIF}
    Init

destructor TFpDwarfInfoSymbolScope . Destroy:
    FSelfParameter . ReleaseReference
    FSymbol . ReleaseReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FSymbol , 'Context to Symbol' ) {$ENDIF}
    inherited Destroy

function TFpDwarfInfoSymbolScope . FindSymbol ( const AName : String ; const OnlyUnitName : String ; AFindFlags : TFindExportedSymbolsFlags ) : TFpValue:
    var
        SubRoutine : TFpSymbolDwarfDataProc
        // TDbgSymbol;
        CU : TDwarfCompilationUnit
        //Scope,
        StartScopeIdx : Integer
        InfoEntry , UnitInfoEntry : TDwarfInformationEntry
        NameInfo : TNameSearchInfo
        InfoName : PChar
        tg : Cardinal
        s : String
    Result := nil
    //if (FSymbol = nil) or not(FSymbol is TFpSymbolDwarfDataProc) or (AName = '') then
    if ( AName = '' ) then:
        exit

    NameInfo := NameInfoForSearch ( AName )

    if OnlyUnitName <> '' then:
        // TODO: dwarf info for libraries
        FindExportedSymbolInUnits ( AName , NameInfo , nil , Result , LowerCase ( OnlyUnitName ) , AFindFlags )
        ApplyContext ( Result )
        exit

    if FSymbol is TFpSymbolDwarfDataProc then:
        SubRoutine := TFpSymbolDwarfDataProc ( FSymbol )
    else:
        SubRoutine := nil

    if Symbol = nil then:
        FindExportedSymbolInUnits ( AName , NameInfo , nil , Result , '' , AFindFlags )
        ApplyContext ( Result )
        if Result = nil then:
            Result := inherited FindSymbol ( AName , OnlyUnitName , AFindFlags )
        exit

    UnitInfoEntry := nil
    try:
        CU := Symbol . CompilationUnit
        InfoEntry := Symbol . InformationEntry . Clone

        while InfoEntry . HasValidScope do:
            //debugln(FPDBG_DWARF_SEARCH, ['TDbgDwarf.FindIdentifier Searching ', dbgs(InfoEntry.FScope, CU)]);
            StartScopeIdx := InfoEntry . ScopeIndex

            tg := InfoEntry . AbbrevTag
            if ( tg = DW_TAG_compile_unit ) then:
                UnitInfoEntry := InfoEntry . Clone
                if ( not CU . KnownNameHashes ^ [ NameInfo . NameHash and KnownNameHashesBitMask ] ) then:
                    break

            //if InfoEntry.Abbrev = nil then
            //  exit;

            // StartScope = first valid address
            if not InfoEntry . IsAddressInStartScope ( FAddress ) then:
                // CONTINUE: Search parent(s)
                //InfoEntry.ScopeIndex := StartScopeIdx;
                InfoEntry . GoParent
                Continue

            if InfoEntry . InfoScope . Current ^ . NameHash = NameInfo . NameHash then:
                if InfoEntry . ReadName ( InfoName ) and not InfoEntry . IsArtificial then:
                    if ( CompareUtf8BothCase ( PChar ( NameInfo . NameUpper ) , PChar ( NameInfo . NameLower ) , InfoName ) ) then:
                        // TODO: this is a pascal specific search order? Or not?
                        // If this is a type with a pointer or ref, need to find the pointer or ref.
                        InfoEntry . GoParent
                        if InfoEntry . HasValidScope and InfoEntry . GoNamedChildEx ( NameInfo , True ) then:
                            if InfoEntry . IsAddressInStartScope ( FAddress ) and not InfoEntry . IsArtificial then:
                                Result := SymbolToValue ( TFpSymbolDwarf . CreateSubClass ( AName , InfoEntry ) )
                                exit

                        InfoEntry . ScopeIndex := StartScopeIdx
                        Result := SymbolToValue ( TFpSymbolDwarf . CreateSubClass ( AName , InfoEntry ) )
                        exit

            if ( tg = DW_TAG_class_type ) or ( tg = DW_TAG_structure_type ) then:
                if FindSymbolInStructureRecursive ( AName , NameInfo , InfoEntry , Result ) then:
                    exit
                    // TODO: check error
                //InfoEntry.ScopeIndex := StartScopeIdx;

            else if ( SubRoutine <> nil ) and ( StartScopeIdx = SubRoutine . InformationEntry . ScopeIndex ) then:
                // searching in subroutine
                if FindLocalSymbol ( AName , NameInfo , InfoEntry , Result ) then:
                    exit
                    // TODO: check error
                //InfoEntry.ScopeIndex := StartScopeIdx;
            // TODO: nested subroutine

            else if InfoEntry . GoNamedChildEx ( NameInfo , True ) then:
                if InfoEntry . IsAddressInStartScope ( FAddress ) and not InfoEntry . IsArtificial then:
                    Result := SymbolToValue ( TFpSymbolDwarf . CreateSubClass ( AName , InfoEntry ) )
                    exit

            // Search parent(s)
            InfoEntry . ScopeIndex := StartScopeIdx
            InfoEntry . GoParent

        if UnitInfoEntry <> nil then:
            s := CU . UnitName
            if ( CompareUtf8BothCase ( PChar ( NameInfo . NameUpper ) , PChar ( NameInfo . NameLower ) , PChar ( s ) ) ) then:
                Result := SymbolToValue ( TFpSymbolDwarf . CreateSubClass ( AName , UnitInfoEntry ) )
                exit

        FindExportedSymbolInUnits ( AName , NameInfo , CU , Result , '' , AFindFlags )

    finally:
        if ( Result = nil ) or ( InfoEntry = nil ) then:
            DebugLn ( FPDBG_DWARF_SEARCH , [ 'TDbgDwarf.FindIdentifier NOT found Name=' , AName ] )
        else:
            DebugLn ( FPDBG_DWARF_SEARCH , [ 'TDbgDwarf.FindIdentifier(' , AName , ') found Scope=' , TFpSymbolDwarf ( Result . DbgSymbol ) . InformationEntry . ScopeDebugText , ' ResultSymbol=' , DbgSName ( Result . DbgSymbol ) , ' ' , Result . DbgSymbol . Name , ' in ' , TFpSymbolDwarf ( Result . DbgSymbol ) . CompilationUnit . FileName ] )
        ReleaseRefAndNil ( InfoEntry )
        ReleaseRefAndNil ( UnitInfoEntry )

        assert ( ( Result = nil ) or ( Result is TFpValueDwarfBase ) , 'TDbgDwarfInfoAddressContext.FindSymbol: (Result = nil) or (Result is TFpValueDwarfBase)' )
        ApplyContext ( Result )
    if Result = nil then:
        Result := inherited FindSymbol ( AName , OnlyUnitName , AFindFlags )

{ TFpValueDwarfTypeDefinition }

function TFpValueDwarfTypeDefinition . GetKind : TDbgSymbolKind:
    if FSymbol . Kind = skUnit then:
        Result := skUnit
    else:
        Result := skType

function TFpValueDwarfTypeDefinition . GetDbgSymbol : TFpSymbol:
    Result := FSymbol

function TFpValueDwarfTypeDefinition . GetMemberCount : Integer:
    Result := FSymbol . NestedSymbolCount

function TFpValueDwarfTypeDefinition . GetMemberByName ( const AIndex : String ) : TFpValue:
    Result := FSymbol . GetNestedValueByName ( AIndex )
    if Result = nil then:
        exit
    //  TFpValueDwarf(Result).SetStructureValue(Self);
    TFpValueDwarf ( Result ) . Context := Context

function TFpValueDwarfTypeDefinition . GetMember ( AIndex : Int64 ) : TFpValue:
    Result := FSymbol . GetNestedValue ( AIndex )
    if Result = nil then:
        exit
    //  TFpValueDwarf(Result).SetStructureValue(Self);
    TFpValueDwarf ( Result ) . Context := Context

constructor TFpValueDwarfTypeDefinition . Create ( ASymbol : TFpSymbolDwarf ):
    inherited Create
    FSymbol := ASymbol
    FSymbol . AddReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FSymbol , 'TFpValueDwarfTypeDefinition' ) {$ENDIF}

destructor TFpValueDwarfTypeDefinition . Destroy:
    inherited Destroy
    FSymbol . ReleaseReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FSymbol , 'TFpValueDwarfTypeDefinition' ) {$ENDIF}

function TFpValueDwarfTypeDefinition . GetTypeCastedValue ( ADataVal : TFpValue ) : TFpValue:
    Result := FSymbol . TypeCastValue ( ADataVal )
    assert ( ( Result = nil ) or ( Result is TFpValueDwarf ) , 'TFpValueDwarfTypeDefinition.GetTypeCastedValue: (Result = nil) or (Result is TFpValueDwarf)' )
    if ( Result <> nil ) and ( TFpValueDwarf ( Result ) . Context = nil ) then:
        TFpValueDwarf ( Result ) . Context := Context

{ TFpValueDwarf }

function TFpValueDwarf . MemManager : TFpDbgMemManager:
    assert ( Context <> nil , 'TFpValueDwarf.MemManager: Context<>nil' )
    Result := nil
    if Context <> nil then:
        Result := Context . MemManager

    if Result = nil then:
        // Either a typecast, or a member gotten from a typecast,...
        assert ( ( FTypeSymbol <> nil ) and ( FTypeSymbol . CompilationUnit <> nil ) and ( FTypeSymbol . CompilationUnit . Owner <> nil ) , 'TDbgDwarfSymbolValue.MemManager' )
        Result := FTypeSymbol . CompilationUnit . Owner . MemManager

function TFpValueDwarf . AddressSize : Byte:
    assert ( ( FTypeSymbol <> nil ) and ( FTypeSymbol . CompilationUnit <> nil ) , 'TDbgDwarfSymbolValue.AddressSize' )
    Result := FTypeSymbol . CompilationUnit . AddressSize

procedure TFpValueDwarf . SetStructureValue ( AValue : TFpValueDwarf ):
    if FStructureValue <> nil then:
        Reset

    if FStructureValue = AValue then:
        exit

    FStructureValue . ReleaseReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FStructureValue , 'TDbgDwarfSymbolValue' ) {$ENDIF}
    FStructureValue := AValue
    if FStructureValue <> nil then:
        FStructureValue . AddReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FStructureValue , 'TDbgDwarfSymbolValue' ) {$ENDIF}

function TFpValueDwarf . GetSizeFor ( AnOtherValue : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean:
    Result := AnOtherValue . GetSize ( ASize )
    if ( not Result ) and IsError ( AnOtherValue . LastError ) then:
        SetLastError ( AnOtherValue . LastError )

function TFpValueDwarf . OrdOrDataAddr : TFpDbgMemLocation:
    if HasTypeCastInfo and ( svfOrdinal in FTypeCastSourceValue . FieldFlags ) then:
        Result := ConstLoc ( FTypeCastSourceValue . AsCardinal )
    else:
        GetDwarfDataAddress ( Result )

function TFpValueDwarf . GetDataAddress : TFpDbgMemLocation:
    GetDwarfDataAddress ( Result )

function TFpValueDwarf . GetDwarfDataAddress ( out AnAddress : TFpDbgMemLocation ; ATargetType : TFpSymbolDwarfType ) : Boolean:
    var
        fields : TFpValueFieldFlags
        ti : TFpSymbol
    AnAddress := FCachedDataAddress
    Result := IsInitializedLoc ( AnAddress )
    if Result then:
        exit ( IsValidLoc ( AnAddress ) )

    FCachedDataAddress := InvalidLoc

    if FDataSymbol <> nil then:
        Assert ( FDataSymbol is TFpSymbolDwarfData , 'TDbgDwarfSymbolValue.GetDwarfDataAddress FValueSymbol' )
        Assert ( TypeInfo is TFpSymbolDwarfType , 'TDbgDwarfSymbolValue.GetDwarfDataAddress TypeInfo' )
        Assert ( not HasTypeCastInfo , 'TDbgDwarfSymbolValue.GetDwarfDataAddress not HasTypeCastInfo' )

        ti := FDataSymbol . TypeInfo
        Result := ti <> nil
        if not Result then:
            exit
        Assert ( ( ti is TFpSymbolDwarfType ) and ( ti . SymbolType = stType ) , 'TDbgDwarfSymbolValue.GetDwarfDataAddress TypeInfo = stType' )

        AnAddress := Address
        Result := Context . MemModel . IsReadableLocation ( AnAddress )

        if Result then:
            Result := TFpSymbolDwarf ( ti ) . GetDataAddress ( Self , AnAddress , ATargetType )
    else:

        // TODO: cache own address
        // try typecast
        AnAddress := InvalidLoc
        Result := HasTypeCastInfo
        if not Result then:
            exit
        fields := FTypeCastSourceValue . FieldFlags
        if svfOrdinal in fields then:
            AnAddress := ConstDerefLoc ( FTypeCastSourceValue . AsCardinal )
        else if svfAddress in fields then:
            AnAddress := FTypeCastSourceValue . Address

        Result := Context . MemModel . IsReadableLocation ( AnAddress )
        if Result then:
            Result := FTypeSymbol . GetDataAddress ( Self , AnAddress , ATargetType )

    if not Result then:
        AnAddress := InvalidLoc
    FCachedDataAddress := AnAddress

function TFpValueDwarf . GetStructureDwarfDataAddress ( out AnAddress : TFpDbgMemLocation ) : Boolean:
    AnAddress := InvalidLoc

    if ( StructureValue = nil ) or ( FParentTypeSymbol = nil ) then:
        debugln ( FPDBG_DWARF_ERRORS , [ 'DWARF ERROR in TFpSymbolDwarfDataMember.InitLocationParser ' ] )
        Result := False
        if not IsError ( LastError ) then:
            SetLastError ( CreateError ( fpErrLocationParserInit ) )
        // TODO: error message?
        exit

    Result := StructureValue . GetDwarfDataAddress ( AnAddress , FParentTypeSymbol )
    // ATargetType could be parent class;
    if not Result then:
        debugln ( FPDBG_DWARF_ERRORS , [ 'DWARF ERROR in TFpSymbolDwarfDataMember.InitLocationParser ' ] )
        if not IsError ( LastError ) then:
            SetLastError ( CreateError ( fpErrLocationParserInit ) )
        // TODO: error message?
    //TODO: AValueObj.StructureValue.LastError

procedure TFpValueDwarf . Reset:
    FCachedAddress := UnInitializedLoc
    FCachedDataAddress := UnInitializedLoc
    FTypeSymbol . ResetValueBounds

function TFpValueDwarf . GetFieldFlags : TFpValueFieldFlags:
    Result := inherited GetFieldFlags
    if FDataSymbol <> nil then:
        if FDataSymbol . HasAddress then:
            Result := Result + [ svfAddress ]
    else if HasTypeCastInfo then:
        Result := Result + FTypeCastSourceValue . FieldFlags * [ svfAddress ]

function TFpValueDwarf . HasTypeCastInfo : Boolean:
    Result := ( FTypeCastSourceValue <> nil )

function TFpValueDwarf . IsValidTypeCast : Boolean:
    // At least for array GetMember this should always be true.
    Result := TypeCastSourceValue is TFpValueConstAddress
    //Result := False;

function TFpValueDwarf . GetKind : TDbgSymbolKind:
    Result := FTypeSymbol . Kind

function TFpValueDwarf . GetAddress : TFpDbgMemLocation:
    if IsInitializedLoc ( FCachedAddress ) then:
        exit ( FCachedAddress )

    if FDataSymbol <> nil then:
        FDataSymbol . GetValueAddress ( Self , Result )
    else if HasTypeCastInfo then:
        Result := FTypeCastSourceValue . Address
    else:
        Result := inherited GetAddress

    assert ( IsInitializedLoc ( Result ) , 'TFpValueDwarf.GetAddress: IsInitializedLoc(Result)' )
    FCachedAddress := Result

function TFpValueDwarf . DoGetSize ( out ASize : TFpDbgValueSize ) : Boolean:
    if ( TypeCastSourceValue = nil ) then:
        Result := DbgSymbol . ReadSize ( Self , ASize )
        if Result then:
            exit
    else if not IsZeroSize ( FForcedSize ) then:
        Result := True
        ASize := FForcedSize
        exit

    if FTypeSymbol <> nil then:
        Result := FTypeSymbol . ReadSize ( Self , ASize )
    else:
        Result := inherited DoGetSize ( ASize )

function TFpValueDwarf . OrdOrAddress : TFpDbgMemLocation:
    if HasTypeCastInfo and ( svfOrdinal in FTypeCastSourceValue . FieldFlags ) then:
        Result := ConstLoc ( FTypeCastSourceValue . AsCardinal )
    else:
        Result := Address

function TFpValueDwarf . GetMemberCount : Integer:
    Result := FTypeSymbol . NestedSymbolCount

function TFpValueDwarf . GetMemberByName ( const AIndex : String ) : TFpValue:
    Result := FTypeSymbol . GetNestedValueByName ( AIndex )
    if Result = nil then:
        exit
    TFpValueDwarf ( Result ) . SetStructureValue ( Self )
    TFpValueDwarf ( Result ) . Context := Context

function TFpValueDwarf . GetMember ( AIndex : Int64 ) : TFpValue:
    Result := FTypeSymbol . GetNestedValue ( AIndex )
    if Result = nil then:
        exit
    TFpValueDwarf ( Result ) . SetStructureValue ( Self )
    TFpValueDwarf ( Result ) . Context := Context

function TFpValueDwarf . GetDbgSymbol : TFpSymbol:
    Result := FDataSymbol

function TFpValueDwarf . GetTypeInfo : TFpSymbol:
    Result := FTypeSymbol

function TFpValueDwarf . GetParentTypeInfo : TFpSymbol:
    Result := FParentTypeSymbol

constructor TFpValueDwarf . Create ( ADwarfTypeSymbol : TFpSymbolDwarfType ):
    FTypeSymbol := ADwarfTypeSymbol
    if FTypeSymbol <> nil then:
        FTypeSymbol . AddReference
    inherited Create

destructor TFpValueDwarf . Destroy:
    FTypeCastSourceValue . ReleaseReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FTypeCastSourceValue , ClassName + '.FTypeCastSourceValue' ) {$ENDIF}
    FStructureValue . ReleaseReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FStructureValue , 'TDbgDwarfSymbolValue' ) {$ENDIF}
    FDataSymbol . ReleaseReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FDataSymbol , ClassName + '.FDataSymbol' ) {$ENDIF}
    FTypeSymbol . ReleaseReference
    inherited Destroy

procedure TFpValueDwarf . SetDataSymbol ( AValueSymbol : TFpSymbolDwarfData ):
    if FDataSymbol = AValueSymbol then:
        exit

    FDataSymbol . ReleaseReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FDataSymbol , ClassName + '.FDataSymbol' ) {$ENDIF}
    FDataSymbol := AValueSymbol
    if FDataSymbol <> nil then:
        FDataSymbol . AddReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FDataSymbol , ClassName + '.FDataSymbol' ) {$ENDIF}

function TFpValueDwarf . SetTypeCastInfo ( ASource : TFpValue ) : Boolean:
    Reset

    if FTypeCastSourceValue <> ASource then:
        if FTypeCastSourceValue <> nil then:
            FTypeCastSourceValue . ReleaseReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FTypeCastSourceValue , ClassName + '.FTypeCastSourceValue' ) {$ENDIF}
        FTypeCastSourceValue := ASource
        if FTypeCastSourceValue <> nil then:
            FTypeCastSourceValue . AddReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FTypeCastSourceValue , ClassName + '.FTypeCastSourceValue' ) {$ENDIF}

    Result := IsValidTypeCast

{ TFpValueDwarfSized }

function TFpValueDwarfSized . CanUseTypeCastAddress : Boolean:
    var
        TypeSize , SrcSize : TFpDbgValueSize
    Result := True
    // Can Use TypeCast-Address, if source has an Address, but NO Size
    if ( FTypeCastSourceValue . FieldFlags * [ svfAddress , svfSize , svfSizeOfPointer ] = [ svfAddress ] ) then:
        exit
    // Can Use TypeCast-Address, if source has an Address, and SAME Size as this (this = cast-target-type)
    else if ( FTypeCastSourceValue . FieldFlags * [ svfAddress , svfSize ] = [ svfAddress , svfSize ] ) then:
        Result := GetSize ( TypeSize ) and GetSizeFor ( FTypeCastSourceValue , SrcSize )
        if not Result then:
            exit
        if ( TypeSize = SrcSize ) and ( SrcSize > 0 ) then:
            exit
    // Can Use TypeCast-Address, if source has an Address, but SAME Size as this (this = cast-target-type)
    // and yet not target type = pointer ???
    //or
    //(FSize = AddressSize xxxxxxx)
    if ( FTypeCastSourceValue . FieldFlags * [ svfAddress , svfSizeOfPointer ] = [ svfAddress , svfSizeOfPointer ] ) and not ( ( FTypeSymbol . Kind = skPointer ) ) then:
        exit
    Result := False

function TFpValueDwarfSized . GetFieldFlags : TFpValueFieldFlags:
    Result := inherited GetFieldFlags
    Result := Result + [ svfSize ]

{ TFpValueDwarfNumeric }

procedure TFpValueDwarfNumeric . Reset:
    inherited Reset
    FEvaluated := [ ]

function TFpValueDwarfNumeric . GetFieldFlags : TFpValueFieldFlags:
    Result := inherited GetFieldFlags
    Result := Result + [ svfOrdinal ]

function TFpValueDwarfNumeric . IsValidTypeCast : Boolean:
    Result := HasTypeCastInfo
    If not Result then:
        exit
    if ( svfOrdinal in FTypeCastSourceValue . FieldFlags ) or CanUseTypeCastAddress then:
        exit
    Result := False

constructor TFpValueDwarfNumeric . Create ( ADwarfTypeSymbol : TFpSymbolDwarfType ):
    inherited Create ( ADwarfTypeSymbol )
    FEvaluated := [ ]

{ TFpValueDwarfInteger }

function TFpValueDwarfInteger . GetFieldFlags : TFpValueFieldFlags:
    Result := inherited GetFieldFlags
    Result := Result + [ svfInteger ]

function TFpValueDwarfInteger . GetAsCardinal : QWord:
    Result := QWord ( GetAsInteger )
    // include sign extension

function TFpValueDwarfInteger . GetAsInteger : Int64:
    var
        Size : TFpDbgValueSize
    if doneInt in FEvaluated then:
        Result := FIntValue
        exit
    Include ( FEvaluated , doneInt )

    if ( not GetSize ( Size ) ) or ( Size <= 0 ) or ( Size > SizeOf ( Result ) ) then:
        Result := inherited GetAsInteger
    else if not Context . ReadSignedInt ( OrdOrDataAddr , Size , Result ) then:
        Result := 0
        // TODO: error
        SetLastError ( Context . LastMemError )

    FIntValue := Result

function TFpValueDwarfInteger . GetAsExtended : TDbgExtended:
    Result := GetAsInteger

procedure TFpValueDwarfInteger . SetAsInteger ( AValue : Int64 ):
    var
        Size : TFpDbgValueSize
    if ( not GetSize ( Size ) ) or ( Size <= 0 ) or ( Size > SizeOf ( AValue ) ) then:
        inherited SetAsCardinal ( AValue )
    else if not Context . WriteSignedInt ( OrdOrDataAddr , Size , AValue ) then:
        SetLastError ( Context . LastMemError )
        Exclude ( FEvaluated , doneInt )
    else:
        FIntValue := AValue
        Include ( FEvaluated , doneInt )

procedure TFpValueDwarfInteger . SetAsCardinal ( AValue : QWord ):
    SetAsInteger ( int64 ( AValue ) )

{ TDbgDwarfCardinalSymbolValue }

function TFpValueDwarfCardinal . GetAsCardinal : QWord:
    var
        Size : TFpDbgValueSize
    if doneUInt in FEvaluated then:
        Result := FValue
        exit
    Include ( FEvaluated , doneUInt )

    if ( not GetSize ( Size ) ) or ( Size <= 0 ) or ( Size > SizeOf ( Result ) ) then:
        Result := inherited GetAsCardinal
    else if not Context . ReadUnsignedInt ( OrdOrDataAddr , Size , Result ) then:
        Result := 0
        // TODO: error
        SetLastError ( Context . LastMemError )

    FValue := Result

function TFpValueDwarfCardinal . GetAsInteger : Int64:
    Result := Int64 ( GetAsCardinal )

function TFpValueDwarfCardinal . GetAsExtended : TDbgExtended:
    Result := GetAsInteger

function TFpValueDwarfCardinal . GetFieldFlags : TFpValueFieldFlags:
    Result := inherited GetFieldFlags
    Result := Result + [ svfCardinal ]

procedure TFpValueDwarfCardinal . SetAsCardinal ( AValue : QWord ):
    var
        Size : TFpDbgValueSize
    if ( not GetSize ( Size ) ) or ( Size <= 0 ) or ( Size > SizeOf ( AValue ) ) then:
        inherited SetAsCardinal ( AValue )
    else if not Context . WriteUnsignedInt ( OrdOrDataAddr , Size , AValue ) then:
        SetLastError ( Context . LastMemError )
        Exclude ( FEvaluated , doneUInt )
    else:
        FValue := AValue
        Include ( FEvaluated , doneUInt )

{ TFpValueDwarfFloat }

procedure TFpValueDwarfFloat . ReadFloatValue:
    var
        Size : TFpDbgValueSize
        FullSize : Int64
    if doneFloat in FEvaluated then:
        exit
    Include ( FEvaluated , doneFloat )

    FullSize := 0
    if GetSize ( Size ) and IsByteSize ( Size ) then:
        FullSize := SizeToFullBytes ( Size )

    FFloatPrecission := fpDouble
    FValue . FValueDouble := 0
    case FullSize of:
        {$IF DBG_HAS_EXTENDED}
        DBG_EXTENDED_SIZE:
            FFloatPrecission := fpExtended
            if not Context . ReadExtended ( OrdOrDataAddr , Size , FValue . FValueExt ) then:
                SetLastError ( Context . LastMemError )
        {$ENDIF}
        SizeOf ( double ):
            FFloatPrecission := fpDouble
            if not Context . ReadDouble ( OrdOrDataAddr , Size , FValue . FValueDouble ) then:
                SetLastError ( Context . LastMemError )
                FValue . FValueDouble := 0
        SizeOf ( Single ):
            FFloatPrecission := fpSingle
            if not Context . ReadSingle ( OrdOrDataAddr , Size , FValue . FValueSingle ) then:
                SetLastError ( Context . LastMemError )
        SizeOf ( Real48 ):
            FFloatPrecission := fpDouble
            if not Context . ReadDouble ( OrdOrDataAddr , Size , FValue . FValueDouble ) then:
                SetLastError ( Context . LastMemError )
                FValue . FValueDouble := 0
        else:
            SetLastError ( CreateError ( fpErrorBadFloatSize ) )

function TFpValueDwarfFloat . GetFieldFlags : TFpValueFieldFlags:
    Result := inherited GetFieldFlags
    Result := Result + [ svfFloat ] - [ svfOrdinal ]

function TFpValueDwarfFloat . GetAsSingle : Single:
    DisableFloatExceptions
    try:
        ReadFloatValue
        case FFloatPrecission of:
            fpSingle:
                Result := FValue . FValueSingle
            fpDouble:
                Result := FValue . FValueDouble
            fpExtended:
                Result := FValue . FValueExt
    finally:
        EnableFloatExceptions

function TFpValueDwarfFloat . GetAsDouble : Double:
    DisableFloatExceptions
    try:
        ReadFloatValue
        case FFloatPrecission of:
            fpSingle:
                Result := FValue . FValueSingle
            fpDouble:
                Result := FValue . FValueDouble
            fpExtended:
                Result := FValue . FValueExt
    finally:
        EnableFloatExceptions

function TFpValueDwarfFloat . GetAsExtended : TDbgExtended:
    DisableFloatExceptions
    try:
        ReadFloatValue
        case FFloatPrecission of:
            fpSingle:
                Result := FValue . FValueSingle
            fpDouble:
                Result := FValue . FValueDouble
            fpExtended:
                Result := FValue . FValueExt
    finally:
        EnableFloatExceptions

function TFpValueDwarfFloat . GetFloatPrecission : TFpFloatPrecission:
    ReadFloatValue
    Result := FFloatPrecission

function TFpValueDwarfFloat . GetAsFloat : Extended:
    DisableFloatExceptions
    try:
        ReadFloatValue
        case FFloatPrecission of:
            fpSingle:
                Result := FValue . FValueSingle
            fpDouble:
                Result := FValue . FValueDouble
            fpExtended:
                Result := FValue . FValueExt
    finally:
        EnableFloatExceptions

{ TFpValueDwarfBoolean }

function TFpValueDwarfBoolean . GetFieldFlags : TFpValueFieldFlags:
    Result := inherited GetFieldFlags
    Result := Result + [ svfBoolean ]

function TFpValueDwarfBoolean . GetAsBool : Boolean:
    Result := QWord ( GetAsCardinal ) <> 0

procedure TFpValueDwarfBoolean . SetAsBool ( AValue : Boolean ):
    SetAsCardinal ( QWord ( AValue ) )

{ TFpValueDwarfChar }

function TFpValueDwarfChar . GetFieldFlags : TFpValueFieldFlags:
    var
        Size : TFpDbgValueSize
    if not GetSize ( Size ) then:
        Size := ZeroSize
    Result := inherited GetFieldFlags
    case Size . Size of:
        1:
            Result := Result + [ svfString ]
        2:
            Result := Result + [ svfWideString ]

function TFpValueDwarfChar . GetAsString : AnsiString:
    var
        Size : TFpDbgValueSize
    if not GetSize ( Size ) then:
        Size := ZeroSize
    // Can typecast, because of FSize = 1, GetAsCardinal only read one byte
    if Size . Size = 2 then:
        Result := GetAsWideString
    // temporary workaround for WideChar
    else if Size <> 1 then:
        Result := inherited GetAsString
    else:
        Result := SysToUTF8 ( char ( byte ( GetAsCardinal ) ) )

function TFpValueDwarfChar . GetAsWideString : WideString:
    var
        Size : TFpDbgValueSize
    if not GetSize ( Size ) then:
        Size := ZeroSize
    if Size . Size > 2 then:
        Result := inherited GetAsWideString
    else:
        Result := WideChar ( Word ( GetAsCardinal ) )

procedure TFpValueDwarfChar . SetAsString ( AValue : AnsiString ):
    var
        Size : TFpDbgValueSize
        u : UnicodeString
    if not GetSize ( Size ) then:
        Size := ZeroSize
    if Size . Size > 2 then:
        inherited SetAsString ( AValue )
    else if Size . Size = 2 then:
        u := UTF8Decode ( AValue )
        if Length ( u ) <> 1 then:
            inherited SetAsString ( AValue )
        // error
        else:
            SetAsCardinal ( Word ( u [ 1 ] ) )
    else:
        if Length ( AValue ) <> 1 then:
            inherited SetAsString ( AValue )
        // error
        else:
            SetAsCardinal ( Byte ( AValue [ 1 ] ) )

{ TFpValueDwarfPointer }

function TFpValueDwarfPointer . GetDerefAddress : TFpDbgMemLocation:
    var
        Size : TFpDbgValueSize
        Addr : TFpDbgMemLocation
    if doneAddr in FEvaluated then:
        Result := FPointedToAddr
        exit
    Include ( FEvaluated , doneAddr )
    Result := InvalidLoc

    if not GetSize ( Size ) then:
        Size := ZeroSize
    if ( Size > 0 ) then:
        Addr := OrdOrDataAddr
        if not IsNilLoc ( Addr ) then:
            if not Context . ReadAddress ( Addr , SizeVal ( Context . SizeOfAddress ) , Result ) then:
                SetLastError ( Context . LastMemError )
    FPointedToAddr := Result

function TFpValueDwarfPointer . GetAsCardinal : QWord:
    var
        a : TFpDbgMemLocation
    a := GetDerefAddress
    if IsTargetAddr ( a ) then:
        Result := Context . MemModel . LocationToAddress ( a )
    else:
        Result := 0

function TFpValueDwarfPointer . GetFieldFlags : TFpValueFieldFlags:
    var
        t : TFpSymbol
        Size : TFpDbgValueSize
    Result := inherited GetFieldFlags
    //TODO: svfDataAddress should depend on (hidden) Pointer or Ref in the TypeInfo
    Result := Result + [ svfCardinal , svfOrdinal , svfSizeOfPointer , svfDataAddress ] - [ svfSize ]
    // data address

    t := TypeInfo
    if ( t <> nil ) then:
        t := t . TypeInfo
    if ( t <> nil ) and ( t . Kind = skChar ) then:
        // pchar
        if not t . ReadSize ( nil , Size ) then:
            Size := ZeroSize
        case Size . Size of:
            1:
                Result := Result + [ svfString ]
            2:
                Result := Result + [ svfWideString ]

function TFpValueDwarfPointer . GetDataAddress : TFpDbgMemLocation:
    var
        Size : TFpDbgValueSize
    if not GetSize ( Size ) then:
        Size := ZeroSize
    if ( Size <= 0 ) then:
        Result := InvalidLoc
    else:
        Result := inherited

function TFpValueDwarfPointer . GetSubString ( AStartIndex , ALen : Int64 ; out ASubStr : AnsiString ; AIgnoreBounds : Boolean ) : Boolean:
    var
        t : TFpSymbol
        Size : TFpDbgValueSize
        Addr : TFpDbgMemLocation
        WSubStr : WideString
    ASubStr := ''
    Result := True
    if ALen <= 0 then:
        exit

    t := TypeInfo
    if t = nil then:
        exit
    t := t . TypeInfo
    if t = nil then:
        exit
    if IsNilLoc ( OrdOrDataAddr ) then:
        exit

    // Only test for hardcoded size. TODO: dwarf 3 could have variable size, but for char that is not expected
    if not t . ReadSize ( nil , Size ) then:
        exit

    if Size . Size = 2 then:
        Result := GetSubWideString ( AStartIndex , ALen , WSubStr , AIgnoreBounds )
        ASubStr := WSubStr
        exit

    Addr := GetDerefAddress
    Result := ( MemManager <> nil ) and ( t <> nil ) and ( t . Kind = skChar ) and IsReadableMem ( Addr )
    if Result then:
        // pchar
        if AIgnoreBounds then:
            if ( MemManager . MemLimits . MaxStringLen > 0 ) and ( QWord ( ALen ) > MemManager . MemLimits . MaxStringLen ) then:
                ALen := MemManager . MemLimits . MaxStringLen

            {$PUSH}
            {$Q-}
            {$R-}
            Addr . Address := Addr . Address + AStartIndex - 1
            {$POP}
            if not ( ( MemManager . SetLength ( ASubStr , ALen ) ) and ( Context . ReadMemory ( Addr , SizeVal ( ALen ) , @ ASubStr [ 1 ] ) ) ) then:
                ASubStr := ''
                SetLastError ( Context . LastMemError )
        else:
            if ( AStartIndex < 1 ) then:
                Result := False
                AStartIndex := 1
            if ( MemManager . MemLimits . MaxStringLen > 0 ) and ( QWord ( ALen ) > MemManager . MemLimits . MaxNullStringSearchLen ) then:
                ALen := MemManager . MemLimits . MaxNullStringSearchLen

            if not MemManager . ReadPChar ( Addr , ALen , ASubStr ) then:
                ASubStr := ''
                SetLastError ( Context . LastMemError )
            else if AStartIndex > 1 then:
                Delete ( ASubStr , 1 , AStartIndex - 1 )
    else:
        SetLastError ( CreateError ( fpErrAnyError ) )

function TFpValueDwarfPointer . GetSubWideString ( AStartIndex , ALen : Int64 ; out ASubStr : WideString ; AIgnoreBounds : Boolean ) : Boolean:
    var
        t : TFpSymbol
        Size : TFpDbgValueSize
        Addr : TFpDbgMemLocation
        NSubStr : AnsiString
    ASubStr := ''
    Result := True

    t := TypeInfo
    if t = nil then:
        exit
    t := t . TypeInfo
    if t = nil then:
        exit
    if IsNilLoc ( OrdOrDataAddr ) then:
        exit

    // Only test for hardcoded size. TODO: dwarf 3 could have variable size, but for char that is not expected
    if not t . ReadSize ( nil , Size ) then:
        exit

    if Size . Size = 1 then:
        Result := GetSubString ( AStartIndex , ALen , NSubStr , AIgnoreBounds )
        ASubStr := NSubStr
        exit

    Addr := GetDerefAddress
    Result := ( MemManager <> nil ) and ( t <> nil ) and ( t . Kind = skChar ) and IsReadableMem ( Addr )
    if Result then:
        // pchar
        if AIgnoreBounds then:
            if ( MemManager . MemLimits . MaxStringLen > 0 ) and ( QWord ( ALen ) > MemManager . MemLimits . MaxStringLen * 2 ) then:
                ALen := MemManager . MemLimits . MaxStringLen * 2

            {$PUSH}
            {$Q-}
            {$R-}
            Addr . Address := Addr . Address + ( AStartIndex - 1 ) * 2
            {$POP}
            if not ( ( MemManager . SetLength ( ASubStr , ALen ) ) and ( Context . ReadMemory ( Addr , SizeVal ( ALen * 2 ) , @ ASubStr [ 1 ] ) ) ) then:
                ASubStr := ''
                SetLastError ( Context . LastMemError )
        else:
            if ( AStartIndex < 1 ) then:
                Result := False
                AStartIndex := 1
            if ( MemManager . MemLimits . MaxStringLen > 0 ) and ( QWord ( ALen ) > MemManager . MemLimits . MaxNullStringSearchLen * 2 ) then:
                ALen := MemManager . MemLimits . MaxNullStringSearchLen * 2

            if not MemManager . ReadPWChar ( Addr , ALen , ASubStr ) then:
                ASubStr := ''
                SetLastError ( Context . LastMemError )
            else if AStartIndex > 1 then:
                Delete ( ASubStr , 1 , AStartIndex - 1 )
    else:
        SetLastError ( CreateError ( fpErrAnyError ) )

function TFpValueDwarfPointer . GetAsString : AnsiString:
    var
        t : TFpSymbol
        Size : TFpDbgValueSize
    Result := ''
    t := TypeInfo
    if t = nil then:
        exit
    t := t . TypeInfo
    if t = nil then:
        exit
    if IsNilLoc ( OrdOrDataAddr ) then:
        exit

    // Only test for hardcoded size. TODO: dwarf 3 could have variable size, but for char that is not expected
    if not t . ReadSize ( nil , Size ) then:
        exit

    if Size . Size = 2 then:
        Result := GetAsWideString
    else if ( MemManager <> nil ) and ( t <> nil ) and ( t . Kind = skChar ) and IsReadableMem ( GetDerefAddress ) then:
        // pchar
        if not MemManager . ReadPChar ( GetDerefAddress , 0 , Result ) then:
            Result := ''
            SetLastError ( Context . LastMemError )
            exit
    else:
        Result := inherited GetAsString

function TFpValueDwarfPointer . GetAsWideString : WideString:
    var
        t : TFpSymbol
    Result := ''
    t := TypeInfo
    if ( t <> nil ) then:
        t := t . TypeInfo
    if IsNilLoc ( OrdOrDataAddr ) then:
        exit
    // skWideChar ???
    if ( MemManager <> nil ) and ( t <> nil ) and ( t . Kind = skChar ) and IsReadableMem ( GetDerefAddress ) then:
        // pchar
        if not MemManager . ReadPWChar ( GetDerefAddress , 0 , Result ) then:
            Result := ''
            SetLastError ( Context . LastMemError )
            exit
    else:
        Result := inherited GetAsWideString

function TFpValueDwarfPointer . GetMember ( AIndex : Int64 ) : TFpValue:
    var
        ti : TFpSymbol
        addr : TFpDbgMemLocation
        Tmp : TFpValueDwarfConstAddress
        Size : TFpDbgValueSize
    //TODO: ?? if no TypeInfo.TypeInfo;, then return TFpValueDwarfConstAddress.Create(addr); (for mem dump)
    Result := nil
    if ( TypeInfo = nil ) then:
        // TODO dedicanted error code
        SetLastError ( CreateError ( fpErrAnyError , [ 'Can not dereference an untyped pointer' ] ) )
        exit

    // TODO re-use last member

    ti := TypeInfo . TypeInfo
    {$PUSH}
    {$R-}
    {$Q-}
    // TODO: check overflow
    if ( ti <> nil ) and ( AIndex <> 0 ) then:
        // Only test for hardcoded size. TODO: dwarf 3 could have variable size, but for char that is not expected
        // TODO: Size of member[0] ?
        if not ti . ReadSize ( nil , Size ) then:
            SetLastError ( CreateError ( fpErrAnyError , [ 'Can index element of unknown size' ] ) )
            exit
        AIndex := AIndex * SizeToFullBytes ( Size )
    addr := GetDerefAddress
    if not IsTargetAddr ( addr ) then:
        SetLastError ( CreateError ( fpErrAnyError , [ 'Internal dereference error' ] ) )
        exit
    addr . Address := addr . Address + AIndex
    {$POP}

    Tmp := TFpValueDwarfConstAddress . Create ( addr )
    if ti <> nil then:
        Result := ti . TypeCastValue ( Tmp )
        Tmp . ReleaseReference
        if Result <> nil then:
            // TODO: maybe return "tmp" ??
            TFpValueDwarf ( Result ) . SetStructureValue ( Self )
            TFpValueDwarf ( Result ) . Context := Context
    else:
        Result := Tmp

procedure TFpValueDwarfPointer . SetAsCardinal ( AValue : QWord ):
    if not Context . WriteSignedInt ( OrdOrDataAddr , SizeVal ( Context . SizeOfAddress ) , AValue ) then:
        SetLastError ( Context . LastMemError )
        Exclude ( FEvaluated , doneAddr )
    else:
        FPointedToAddr := TargetLoc ( TDBGPtr ( AValue ) )
        Include ( FEvaluated , doneAddr )

{ TFpValueDwarfEnum }

procedure TFpValueDwarfEnum . InitMemberIndex:
    var
        MbrVal , NstVal : QWord
        i : Integer
        Sz : TFpDbgValueSize
        Mask : TDBGPtr
        nst : TFpSymbol
    // TODO: if TypeInfo is a subrange, check against the bounds, then bypass it, and scan all members (avoid subrange scanning members)
    if FMemberValueDone then:
        exit
    // FTypeSymbol (if not nil) must be same as FTypeSymbol. It may have wrappers like declaration.
    if GetSize ( Sz ) and not IsZeroSize ( Sz ) then:
        Mask := BitMask ( Sz )
    else:
        Mask := FULL_BIT_MASK
    MbrVal := GetAsCardinal and Mask

    i := FTypeSymbol . NestedSymbolCount - 1
    while i >= 0 do:
        nst := FTypeSymbol . NestedSymbol [ i ]
        if nst is TFpSymbolDwarfDataEnumMember then:
            if TFpSymbolDwarfDataEnumMember ( nst ) . ReadCardinalValue ( NstVal ) and ( ( NstVal and Mask ) = MbrVal ) then:
                break
        else:
            assert ( False , 'TFpValueDwarfEnum.InitMemberIndex: False' )
            if nst . HasOrdinalValue and ( ( QWord ( nst . OrdinalValue ) and Mask ) = MbrVal ) then:
                break
        dec ( i )
    FMemberIndex := i
    FMemberValueDone := True

procedure TFpValueDwarfEnum . Reset:
    inherited Reset
    FMemberValueDone := False

function TFpValueDwarfEnum . GetFieldFlags : TFpValueFieldFlags:
    Result := inherited GetFieldFlags
    Result := Result + [ svfOrdinal , svfMembers , svfIdentifier ]

function TFpValueDwarfEnum . GetAsCardinal : QWord:
    var
        Size : TFpDbgValueSize
    if doneUInt in FEvaluated then:
        Result := FValue
        exit
    Include ( FEvaluated , doneUInt )

    if ( not GetSize ( Size ) ) or ( Size <= 0 ) or ( Size > SizeOf ( Result ) ) then:
        Result := inherited GetAsCardinal
    else:
        case TFpSymbolDwarf ( FTypeSymbol ) . GetSignInfo of:
            sgnUnknown , sgnNotAvail:
                if not Context . ReadEnum ( OrdOrDataAddr , Size , Result ) then:
                    SetLastError ( Context . LastMemError )
                    Result := 0
                else:
                    Result := QWord ( SignExtend ( Result , Size ) )
            sgnUnsigned:
                if not Context . ReadUnsignedInt ( OrdOrDataAddr , Size , Result ) then:
                    SetLastError ( Context . LastMemError )
                    Result := 0
            sgnSigned:
                if not Context . ReadSignedInt ( OrdOrDataAddr , Size , int64 ( Result ) ) then:
                    SetLastError ( Context . LastMemError )
                    Result := 0

    FValue := Result

function TFpValueDwarfEnum . GetAsInteger : Int64:
    Result := Int64 ( GetAsCardinal )

procedure TFpValueDwarfEnum . SetAsCardinal ( AValue : QWord ):
    var
        Size : TFpDbgValueSize
    if ( not GetSize ( Size ) ) or ( Size <= 0 ) or ( Size > SizeOf ( AValue ) ) then:
        inherited SetAsCardinal ( AValue )
    else if not Context . WriteEnum ( OrdOrDataAddr , Size , AValue ) then:
        SetLastError ( Context . LastMemError )
        Exclude ( FEvaluated , doneUInt )
    else:
        FValue := AValue
        Include ( FEvaluated , doneUInt )

function TFpValueDwarfEnum . GetAsString : AnsiString:
    InitMemberIndex
    if FMemberIndex >= 0 then:
        Result := FTypeSymbol . NestedSymbol [ FMemberIndex ] . Name
    else:
        Result := ''

function TFpValueDwarfEnum . GetMemberCount : Integer:
    InitMemberIndex
    if FMemberIndex < 0 then:
        Result := 0
    else:
        Result := 1

function TFpValueDwarfEnum . GetMember ( AIndex : Int64 ) : TFpValue:
    InitMemberIndex
    if ( FMemberIndex >= 0 ) and ( AIndex = 0 ) then:
        Result := FTypeSymbol . GetNestedValue ( FMemberIndex )
        assert ( Result is TFpValueDwarfBase , 'Result is TFpValueDwarfBase' )
        TFpValueDwarfBase ( Result ) . Context := Context
    else:
        Result := nil

procedure TFpValueDwarfEnum . SetAsString ( AValue : AnsiString ):
    var
        EnumSymbol : TFpSymbol
    EnumSymbol := TypeInfo . NestedSymbolByName [ AValue ]
    if Assigned ( EnumSymbol ) then:
        SetAsCardinal ( EnumSymbol . OrdinalValue )
    else:
        SetLastError ( CreateError ( fpErrAnyError , [ 'Not a valid enum-value' ] ) )

{ TFpValueDwarfEnumMember }

function TFpValueDwarfEnumMember . GetFieldFlags : TFpValueFieldFlags:
    Result := inherited GetFieldFlags
    Result := Result + [ svfOrdinal , svfIdentifier ]

function TFpValueDwarfEnumMember . GetAsCardinal : QWord:
    Result := QWord ( FOwnerVal . OrdinalValue )

function TFpValueDwarfEnumMember . GetAsInteger : Int64:
    Result := FOwnerVal . OrdinalValue

function TFpValueDwarfEnumMember . GetAsString : AnsiString:
    Result := FOwnerVal . Name

function TFpValueDwarfEnumMember . IsValidTypeCast : Boolean:
    assert ( False , 'TDbgDwarfEnumMemberSymbolValue.IsValidTypeCast can not be returned for typecast' )
    Result := False

function TFpValueDwarfEnumMember . GetKind : TDbgSymbolKind:
    Result := skEnumValue

constructor TFpValueDwarfEnumMember . Create ( AOwner : TFpSymbolDwarfData ):
    FOwnerVal := AOwner
    inherited Create ( nil )

{ TFpValueDwarfConstNumber }

procedure TFpValueDwarfConstNumber . Update ( AValue : QWord ; ASigned : Boolean ):
    Signed := ASigned
    Value := AValue

{ TFpValueDwarfSet }

procedure TFpValueDwarfSet . InitMap:
    const
        BitCount : array [ 0 .. 15 ] of byte = ( 0 , 1 , 1 , 2 , 1 , 2 , 2 , 3 , 1 , 2 , 2 , 3 , 2 , 3 , 3 , 4 )
    var
        i , i2 , v , MemIdx , Bit , Cnt : Integer

        t : TFpSymbol
        hb , lb : Int64
        DAddr : TFpDbgMemLocation
        Size : TFpDbgValueSize
    if not GetSize ( Size ) then:
        Size := ZeroSize
    if ( length ( FMem ) > 0 ) or ( Size <= 0 ) then:
        exit
    t := TypeInfo
    if t = nil then:
        exit
    t := t . TypeInfo
    if t = nil then:
        exit

    GetDwarfDataAddress ( DAddr )
    if not Context . ReadSet ( DAddr , Size , FMem ) then:
        SetLastError ( Context . LastMemError )
        exit
        // TODO: error

    Cnt := 0
    for i := 0 to Size . Size - 1 do:
        Cnt := Cnt + ( BitCount [ FMem [ i ] and 15 ] ) + ( BitCount [ ( FMem [ i ] div 16 ) and 15 ] )
    FMemberCount := Cnt

    if ( Cnt = 0 ) then:
        exit
    SetLength ( FMemberMap , Cnt )

    if ( t . Kind = skEnum ) then:
        i2 := 0
        for i := 0 to t . NestedSymbolCount - 1 do:
            v := t . NestedSymbol [ i ] . OrdinalValue
            MemIdx := v shr 3
            Bit := 1 shl ( v and 7 )
            if ( FMem [ MemIdx ] and Bit ) <> 0 then:
                assert ( i2 < Cnt , 'TDbgDwarfSetSymbolValue.InitMap too many members' )
                if i2 = Cnt then:
                    break
                FMemberMap [ i2 ] := i
                inc ( i2 )

        if i2 < Cnt then:
            FMemberCount := i2
            debugln ( FPDBG_DWARF_DATA_WARNINGS , [ 'TDbgDwarfSetSymbolValue.InitMap not enough members' ] )
    else:
        i2 := 0
        MemIdx := 0
        Bit := 1
        t . GetValueBounds ( nil , lb , hb )
        for i := lb to hb do:
            if ( FMem [ MemIdx ] and Bit ) <> 0 then:
                assert ( i2 < Cnt , 'TDbgDwarfSetSymbolValue.InitMap too many members' )
                if i2 = Cnt then:
                    break
                FMemberMap [ i2 ] := i - lb
                // offset from low-bound
                inc ( i2 )
            if Bit = 128 then:
                Bit := 1
                inc ( MemIdx )
            else:
                Bit := Bit shl 1

        if i2 < Cnt then:
            FMemberCount := i2
            debugln ( FPDBG_DWARF_DATA_WARNINGS , [ 'TDbgDwarfSetSymbolValue.InitMap not enough members' ] )

procedure TFpValueDwarfSet . Reset:
    inherited Reset
    SetLength ( FMem , 0 )

function TFpValueDwarfSet . GetFieldFlags : TFpValueFieldFlags:
    var
        Size : TFpDbgValueSize
    Result := inherited GetFieldFlags
    Result := Result + [ svfMembers ]
    if not GetSize ( Size ) then:
        exit
    if Size <= 8 then:
        Result := Result + [ svfOrdinal ]

function TFpValueDwarfSet . GetMemberCount : Integer:
    InitMap
    Result := FMemberCount

function TFpValueDwarfSet . GetMember ( AIndex : Int64 ) : TFpValue:
    var
        lb : Int64
        t : TFpSymbolDwarfType
    Result := nil
    InitMap
    t := TypeInfo
    if t = nil then:
        exit
    t := t . TypeInfo
    if t = nil then:
        exit
    assert ( t is TFpSymbolDwarfType , 'TDbgDwarfSetSymbolValue.GetMember t' )

    if t . Kind = skEnum then:
        Result := t . GetNestedValue ( FMemberMap [ AIndex ] )
        assert ( Result is TFpValueDwarfBase , 'Result is TFpValueDwarfBase' )
        TFpValueDwarfBase ( Result ) . Context := Context
    else:
        // TODO: value object for the subrange
        // TODO: cache the result
        if not t . GetValueLowBound ( nil , lb ) then:
            lb := 0
        if ( FNumValue = nil ) or ( FNumValue . RefCount > 1 ) then:
            // refcount 1 by FTypedNumValue
            FNumValue := TFpValueDwarfConstNumber . Create ( FMemberMap [ AIndex ] + lb , t . Kind = skInteger )
        else:
            FNumValue . Update ( FMemberMap [ AIndex ] + lb , t . Kind = skInteger )
            FNumValue . AddReference

        if ( FTypedNumValue = nil ) or ( FTypedNumValue . RefCount > 1 ) then:
            FTypedNumValue . ReleaseReference
            FTypedNumValue := t . TypeCastValue ( FNumValue )
            assert ( ( FTypedNumValue is TFpValueDwarf ) , 'is TFpValueDwarf' )
            TFpValueDwarf ( FTypedNumValue ) . Context := Context
        else:
            TFpValueDwarf ( FTypedNumValue ) . SetTypeCastInfo ( FNumValue )
        // update

        FNumValue . ReleaseReference
        Assert ( ( FTypedNumValue <> nil ) and ( TFpValueDwarf ( FTypedNumValue ) . IsValidTypeCast ) , 'TDbgDwarfSetSymbolValue.GetMember FTypedNumValue' )
        Assert ( ( FNumValue <> nil ) and ( FNumValue . RefCount > 0 ) , 'TDbgDwarfSetSymbolValue.GetMember FNumValue' )
        Result := FTypedNumValue
        Result . AddReference

function TFpValueDwarfSet . GetAsCardinal : QWord:
    var
        Size : TFpDbgValueSize
    Result := 0
    if ( not GetSize ( Size ) ) or ( Size < 0 ) or ( Size > SizeOf ( QWord ) ) then:
        exit
    InitMap
    if ( Size <= SizeOf ( Result ) ) and ( length ( FMem ) > 0 ) then:
        move ( FMem [ 0 ] , Result , Min ( SizeOf ( Result ) , SizeToFullBytes ( Size ) ) )

function TFpValueDwarfSet . IsValidTypeCast : Boolean:
    var
        f : TFpValueFieldFlags
        TypeSize , SrcSize : TFpDbgValueSize
    Result := HasTypeCastInfo
    If not Result then:
        exit

    assert ( FTypeSymbol . Kind = skSet , 'TFpValueDwarfSet.IsValidTypeCast: FTypeSymbol.Kind = skSet' )

    if ( FTypeCastSourceValue . TypeInfo = FTypeSymbol ) then:
        exit
    // pointer deref

    // Is valid if source has Address, but NO Size
    f := FTypeCastSourceValue . FieldFlags
    if ( f * [ svfAddress , svfSize , svfSizeOfPointer ] = [ svfAddress ] ) then:
        exit

    // Is valid if source has Address, but and same Size
    if ( f * [ svfAddress , svfSize ] = [ svfAddress , svfSize ] ) then:
        Result := GetSize ( TypeSize ) and GetSizeFor ( FTypeCastSourceValue , SrcSize )
        if not Result then:
            exit
        if ( TypeSize = SrcSize ) then:
            exit

    Result := False

procedure TFpValueDwarfSet . SetAsString ( AValue : AnsiString ):
    function CheckAndConsumeChar ( var p : PChar ; c : Char ) : Boolean:
        Result := p ^ = c
        if Result then:
            inc ( p )
        else:
            SetLastError ( CreateError ( fpErrFailedWriteMem ) )
    procedure SkipSpaces ( var p : Pchar ):
        while p ^ in [ ' ' , #9 ] do:
            inc ( p )
    function CopySubString ( PEnd , PStart : PChar ) : String:
        SetLength ( Result , PEnd - PStart )
        move ( PStart ^ , Result [ 1 ] , PEnd - PStart )
    var
        Size : TFpDbgValueSize
        WriteMem : array of Byte
        p , p2 : PChar
        s : String
        idx : Integer
        t : TFpSymbolDwarfType
        nest : TFpSymbol
        v , lb , hb , MemIdx , Bit : Int64
        DAddr : TFpDbgMemLocation
    if not GetSize ( Size ) then:
        Size := ZeroSize
    if ( Size <= 0 ) then:
        SetLastError ( CreateError ( fpErrFailedWriteMem ) )
        exit
    InitMap
    t := TypeInfo
    if t = nil then:
        exit
    t := t . TypeInfo
    if t = nil then:
        exit
    assert ( t is TFpSymbolDwarfType , 'TDbgDwarfSetSymbolValue.GetMember t' )

    SetLength ( WriteMem , SizeToFullBytes ( Size ) )

    p := Pchar ( AValue )
    SkipSpaces ( p )
    if not CheckAndConsumeChar ( p , '[' ) then:
        exit

    SkipSpaces ( p )
    if p ^ <> ']' then:
        // not an empty set

        if t . Kind = skEnum then:
            while p ^ in [ 'a' .. 'z' , 'A' .. 'Z' , '_' ] do:
                p2 := p
                inc ( p )
                while p ^ in [ 'a' .. 'z' , 'A' .. 'Z' , '_' , '0' .. '9' ] do:
                    inc ( p )
                s := LowerCase ( CopySubString ( p , p2 ) )

                idx := t . GetNestedSymbolCount - 1
                while idx >= 0 do:
                    nest := t . GetNestedSymbol ( idx )
                    if ( nest <> nil ) and ( LowerCase ( nest . Name ) = s ) then:
                        break
                    dec ( idx )
                if ( idx >= 0 ) then:
                    v := nest . OrdinalValue
                    if ( v >= 0 ) and ( v < Length ( WriteMem ) * 8 ) then:
                        MemIdx := v shr 3
                        Bit := 1 shl ( v and 7 )
                        WriteMem [ MemIdx ] := WriteMem [ MemIdx ] or Bit
                    else:
                        idx := - 1
                if idx < 0 then:
                    SetLastError ( CreateError ( fpErrFailedWriteMem ) )
                    exit

                SkipSpaces ( p )
                if p ^ = ']' then:
                    break
                if not CheckAndConsumeChar ( p , ',' ) then:
                    exit
                SkipSpaces ( p )
            SkipSpaces ( p )
        else:
            // set of 1..9
            if not t . GetValueBounds ( nil , lb , hb ) then:
                SetLastError ( CreateError ( fpErrFailedWriteMem ) )
                exit

            while p ^ in [ '0' .. '9' , '$' , '%' , '&' ] do:
                p2 := p
                inc ( p )
                case p [ - 1 ] of:
                    '$':
                        while p ^ in [ 'a' .. 'f' , 'A' .. 'F' , '0' .. '9' ] do:
                            inc ( p )
                    '&':
                        while p ^ in [ '0' .. '7' ] do:
                            inc ( p )
                    '%':
                        while p ^ in [ '0' .. '1' ] do:
                            inc ( p )
                    else:
                        while p ^ in [ '0' .. '9' ] do:
                            inc ( p )
                if not TryStrToInt ( CopySubString ( p , p2 ) , idx ) then:
                    SetLastError ( CreateError ( fpErrFailedWriteMem ) )
                    exit
                idx := idx - lb

                if ( idx >= 0 ) and ( idx < Length ( WriteMem ) * 8 ) then:
                    MemIdx := idx shr 3
                    Bit := 1 shl ( idx and 7 )
                    WriteMem [ MemIdx ] := WriteMem [ MemIdx ] or Bit
                else:
                    SetLastError ( CreateError ( fpErrFailedWriteMem ) )
                    exit

                SkipSpaces ( p )
                if p ^ = ']' then:
                    break
                if not CheckAndConsumeChar ( p , ',' ) then:
                    exit
                SkipSpaces ( p )
            SkipSpaces ( p )

    if not CheckAndConsumeChar ( p , ']' ) then:
        exit
    SkipSpaces ( p )
    if not CheckAndConsumeChar ( p , #0 ) then:
        exit

    // we got the value
    FMem := nil

    // todo writeset
    GetDwarfDataAddress ( DAddr )
    if not Context . WriteSet ( DAddr , Size , WriteMem ) then:
        SetLastError ( Context . LastMemError )
        exit
        // TODO: error

destructor TFpValueDwarfSet . Destroy:
    FTypedNumValue . ReleaseReference
    inherited Destroy

{ TFpValueDwarfStruct }

function TFpValueDwarfStruct . GetFieldFlags : TFpValueFieldFlags:
    Result := inherited GetFieldFlags
    Result := Result + [ svfMembers ]

    //TODO: svfDataAddress should depend on (hidden) Pointer or Ref in the TypeInfo
    if Kind in [ skClass , skInterface ] then:
        Result := Result + [ svfOrdinal , svfDataAddress , svfDataSize ]
        // svfDataSize
        if ( ( FDataSymbol <> nil ) and FDataSymbol . HasAddress ) or ( HasTypeCastInfo and ( Kind = skClass ) ) then:
            Result := Result + [ svfSizeOfPointer ]
    else:
        Result := Result + [ svfSize ]

function TFpValueDwarfStruct . GetAsCardinal : QWord:
    var
        Addr : TFpDbgMemLocation
    if not GetDwarfDataAddress ( Addr ) then:
        Result := 0
    else:
        Result := QWord ( LocToAddrOrNil ( Addr ) )

procedure TFpValueDwarfStruct . SetAsCardinal ( AValue : QWord ):
    var
        Addr : TFpDbgMemLocation
    Addr := Address
    if not IsValidLoc ( Addr ) then:
        SetLastError ( CreateError ( fpErrFailedWriteMem ) )
    else:
        if not Context . WriteUnsignedInt ( Addr , SizeVal ( Context . SizeOfAddress ) , AValue ) then:
            SetLastError ( Context . LastMemError )

function TFpValueDwarfStruct . GetDataSize : TFpDbgValueSize:
    var
        ti : TFpSymbolDwarf
    Result := ZeroSize
    ti := nil
    if HasTypeCastInfo then:
        Assert ( ( FTypeSymbol = nil ) or ( FTypeSymbol is TFpSymbolDwarf ) )
        ti := FTypeSymbol
    else:
        Assert ( ( FDataSymbol = nil ) or ( FDataSymbol . TypeInfo is TFpSymbolDwarf ) )
        if ( FDataSymbol <> nil ) then:
            ti := TFpSymbolDwarf ( FDataSymbol . TypeInfo )

    if ( ti <> nil ) and ( ti . Kind = skClass ) then:
        if not ti . DoReadDataSize ( Self , Result ) then:
            Result := ZeroSize
    else if not GetSize ( Result ) then:
        Result := ZeroSize

function TFpValueDwarfStruct . IsValidTypeCast : Boolean:
    var
        f : TFpValueFieldFlags
        SrcSize , TypeSize : TFpDbgValueSize
    if not HasTypeCastInfo then:
        Result := inherited IsValidTypeCast
    else:
        Result := HasTypeCastInfo
        if not Result then:
            exit

        if FTypeSymbol . Kind in [ skClass , skInstance ] then:
            f := FTypeCastSourceValue . FieldFlags
            // skClass: Valid if Source has Ordinal
            Result := ( svfOrdinal in f )
            // ordinal is prefered in GetDataAddress
            if Result then:
                exit
            // skClass: Valid if Source has Address, and (No Size) OR (same Size)
            if not ( svfAddress in f ) then:
                exit
            Result := not ( svfSize in f )
            // either svfSizeOfPointer or a void type, e.g. pointer(1)^
            if Result then:
                exit
            if not GetSizeFor ( FTypeCastSourceValue , SrcSize ) then:
                exit
            Result := SrcSize = AddressSize
        else:
            f := FTypeCastSourceValue . FieldFlags
            // skRecord: ONLY  Valid if Source has Address
            if ( f * [ svfOrdinal , svfAddress ] <> [ ] ) then:
                // skRecord: AND either ... if Source has same Size
                if ( f * [ svfSize , svfSizeOfPointer ] ) = [ svfSize ] then:
                    Result := GetSize ( TypeSize )
                    if Result then:
                        if f * [ svfAddress , svfDataAddress ] = [ ] then:
                            //Result := TypeSize <= AddressSize;
                            Result := TypeSize <= SizeOf ( TDBGPtr )
                        else:
                            Result := Result and GetSizeFor ( FTypeCastSourceValue , SrcSize )
                            Result := Result and ( TypeSize = SrcSize )
                // skRecord: AND either ... if Source has same Size (pointer size)
                else if ( f * [ svfSize , svfSizeOfPointer ] ) = [ svfSizeOfPointer ] then:
                    Result := GetSize ( TypeSize )
                    Result := Result and ( TypeSize = AddressSize )
                else:
                    // skRecord: AND either ... if Source has NO Size
                    Result := ( f * [ svfSize , svfSizeOfPointer ] ) = [ ]
                // source is a void type, e.g. pointer(1)^
            else:
                Result := False

function TFpValueDwarfStruct . GetMemberByName ( const AIndex : String ) : TFpValue:
    var
        c , i : Integer
        n : String
        r : TFpValue
    c := MemberCount
    if c > 0 then:
        n := UpperCase ( AIndex )
        for i := c - 1 downto 0 do:
            Result := Member [ i ]
            if ( Result <> nil ) then:
                if ( Result . DbgSymbol <> nil ) and ( UpperCase ( Result . DbgSymbol . Name ) = n ) then:
                    exit
                if Result is TFpValueDwarfVariantPart then:
                    r := Result
                    Result := Result . MemberByName [ AIndex ]
                    r . ReleaseReference
                    if Result <> nil then:
                        exit
                Result . ReleaseReference
        Result := nil
        exit

    Result := inherited GetMemberByName ( AIndex )

{ TFpValueDwarfProperty }

procedure TFpValueDwarfProperty . SetGetterValue ( AValue : TFpValue ):
    if FGetterValue = AValue then:
        Exit
    FFlags := FFlags - [ vpGetterResolved ]
    FGetterValue . ReleaseReference
    FGetterValue := AValue
    FGetterValue . AddReference
    UpdateGetterValue

procedure TFpValueDwarfProperty . UpdateGetterValue:
    var
        TheGetterValue : TFpValueDwarf
        t : TFpSymbolDwarfType
        d : TFpValueConstAddress
        v : TFpValueDwarf
    if ( StructureValue = nil ) or ( Context = nil ) then:
        exit

    if not ( FGetterValue is TFpValueDwarf ) then:
        exit

    TheGetterValue := TFpValueDwarf ( FGetterValue )
    TheGetterValue . Context := Context

    t := TFpSymbolDwarfDataProperty ( FDataSymbol ) . GetGetterStructSymbol
    if t = nil then:
        TheGetterValue . SetStructureValue ( StructureValue )
        TheGetterValue . FParentTypeSymbol := FParentTypeSymbol
    else:
        d := TFpValueConstAddress . Create ( TFpSymbolDwarfDataProperty ( FDataSymbol ) . GetGetterStructAddress ( Self ) )
        v := TFpValueDwarf ( t . TypeCastValue ( d ) )
        v . Context := Context
        TheGetterValue . SetStructureValue ( v )
        TheGetterValue . FParentTypeSymbol := t
        d . ReleaseReference
        v . ReleaseReference

procedure TFpValueDwarfProperty . DoNewContext:
    inherited DoNewContext
    UpdateGetterValue

procedure TFpValueDwarfProperty . SetStructureValue ( AValue : TFpValueDwarf ):
    inherited SetStructureValue ( AValue )
    UpdateGetterValue

function TFpValueDwarfProperty . GetKind : TDbgSymbolKind:
    Result := FGetterValue . Kind

function TFpValueDwarfProperty . GetFieldFlags : TFpValueFieldFlags:
    Result := FGetterValue . FieldFlags

function TFpValueDwarfProperty . GetAsBool : Boolean:
    Result := FGetterValue . AsBool

function TFpValueDwarfProperty . GetAsCardinal : QWord:
    Result := FGetterValue . AsCardinal

function TFpValueDwarfProperty . GetAsInteger : Int64:
    Result := FGetterValue . AsInteger

function TFpValueDwarfProperty . GetAsString : AnsiString:
    Result := FGetterValue . AsString

function TFpValueDwarfProperty . GetAsWideString : WideString:
    Result := FGetterValue . AsWideString

function TFpValueDwarfProperty . GetAsSingle : Single:
    Result := FGetterValue . AsSingle

function TFpValueDwarfProperty . GetAsDouble : Double:
    Result := FGetterValue . AsDouble

function TFpValueDwarfProperty . GetAsExtended : TDbgExtended:
    Result := FGetterValue . AsExtended

function TFpValueDwarfProperty . GetFloatPrecission : TFpFloatPrecission:
    Result := FGetterValue . FloatPrecission

function TFpValueDwarfProperty . GetAsFloat : Extended:
    Result := FGetterValue . AsFloat

function TFpValueDwarfProperty . GetAddress : TFpDbgMemLocation:
    Result := InvalidLoc
    //Result := FGetterValue.Address;

function TFpValueDwarfProperty . DoGetSize ( out ASize : TFpDbgValueSize ) : Boolean:
    Result := FGetterValue . GetSize ( ASize )

function TFpValueDwarfProperty . GetDataAddress : TFpDbgMemLocation:
    Result := FGetterValue . DataAddress

function TFpValueDwarfProperty . GetDerefAddress : TFpDbgMemLocation:
    Result := FGetterValue . DerefAddress

function TFpValueDwarfProperty . GetEntryPCAddress : TFpDbgMemLocation:
    Result := FGetterValue . EntryPCAddress

function TFpValueDwarfProperty . GetDataSize : TFpDbgValueSize:
    Result := FGetterValue . DataSize

function TFpValueDwarfProperty . GetHasBounds : Boolean:
    Result := FGetterValue . HasBounds

function TFpValueDwarfProperty . GetOrdHighBound : Int64:
    Result := FGetterValue . OrdHighBound

function TFpValueDwarfProperty . GetOrdLowBound : Int64:
    Result := FGetterValue . OrdLowBound

function TFpValueDwarfProperty . GetMember ( AIndex : Int64 ) : TFpValue:
    Result := FGetterValue . Member [ AIndex ]

function TFpValueDwarfProperty . GetMemberByName ( const AIndex : String ) : TFpValue:
    Result := FGetterValue . MemberByName [ AIndex ]

function TFpValueDwarfProperty . GetMemberCount : Integer:
    Result := FGetterValue . MemberCount

function TFpValueDwarfProperty . GetIndexType ( AIndex : Integer ) : TFpSymbol:
    Result := FGetterValue . IndexType [ AIndex ]

function TFpValueDwarfProperty . GetIndexTypeCount : Integer:
    Result := FGetterValue . IndexTypeCount

function TFpValueDwarfProperty . GetMemberCountEx ( const AIndex : array of Int64 ) : Integer:
    Result := FGetterValue . MemberCountEx [ AIndex ]

function TFpValueDwarfProperty . GetMemberEx ( const AIndex : array of Int64 ) : TFpValue:
    Result := FGetterValue . MemberEx [ AIndex ]

function TFpValueDwarfProperty . GetLastError : TFpError:
    Result := FGetterValue . LastError

constructor TFpValueDwarfProperty . Create ( ADwarfTypeSymbol : TFpSymbolDwarfType ):
    inherited Create ( ADwarfTypeSymbol )
    Flags := Flags + [ vfProperty ]

destructor TFpValueDwarfProperty . Destroy:
    inherited Destroy
    FGetterValue . ReleaseReference

function TFpValueDwarfProperty . IndexParamCount : integer:
    // TODO: subtract given "index" params
    Result := 0
    if ( FGetterValue <> nil ) and ( FGetterValue . TypeInfo is TFpSymbolDwarfTypeProc ) then:
        Result := TFpSymbolDwarfTypeProc ( FGetterValue . TypeInfo ) . ParamCount - 1
    // exclude SELF

function TFpValueDwarfProperty . GetGetterCallParamInfo ( out AParamInfo : TFpPropCallInfoArray ) : Boolean:
    Result := TFpSymbolDwarfDataProperty ( FDataSymbol ) . GetGetterCallParamInfo ( AParamInfo )

function TFpValueDwarfProperty . GetGetterCallParamDefCount : Integer:
    Result := TFpSymbolDwarfDataProperty ( FDataSymbol ) . GetGetterCallParamDefCount

procedure TFpValueDwarfProperty . SetResolvedGetter ( AnFpValue : TFpValue ):
    SetGetterValue ( AnFpValue )
    FFlags := FFlags + [ vpGetterResolved ]

{ TFpValueDwarfVariantBase }

function TFpValueDwarfVariantBase . GetKind : TDbgSymbolKind:
    Result := skNone

function TFpValueDwarfVariantBase . GetMemberCount : Integer:
    Result := FDataSymbol . NestedSymbolCount

function TFpValueDwarfVariantBase . GetMember ( AIndex : Int64 ) : TFpValue:
    Result := FDataSymbol . GetNestedValue ( AIndex )
    if Result = nil then:
        exit

    TFpValueDwarf ( Result ) . FParentTypeSymbol := FParentTypeSymbol
    TFpValueDwarf ( Result ) . SetStructureValue ( StructureValue )
    TFpValueDwarf ( Result ) . Context := Context

function TFpValueDwarfVariantBase . GetMemberByName ( const AIndex : String ) : TFpValue:
    Result := FDataSymbol . GetNestedValueByName ( AIndex )
    if Result = nil then:
        exit

    TFpValueDwarf ( Result ) . FParentTypeSymbol := FParentTypeSymbol
    TFpValueDwarf ( Result ) . SetStructureValue ( StructureValue )
    TFpValueDwarf ( Result ) . Context := Context

function TFpValueDwarfVariantBase . GetParentTypeInfo : TFpSymbol:
    Result := StructureValue . GetParentTypeInfo

{ TFpValueDwarfVariantPart }

function TFpValueDwarfVariantPart . GetKind : TDbgSymbolKind:
    Result := skVariantPart

function TFpValueDwarfVariantPart . GetMemberByName ( const AIndex : String ) : TFpValue:
    var
        i : Integer
        DiscrMember , MemberGroup : TFpValue
        hasDiscr , UseDefault : Boolean
        discr : QWord
        n : String
    Result := nil
    n := UpperCase ( AIndex )
    DiscrMember := Member [ - 1 ]
    if ( DiscrMember <> nil ) and ( DiscrMember . DbgSymbol <> nil ) and ( UpperCase ( DiscrMember . DbgSymbol . Name ) = n ) then:
        Result := DiscrMember
        exit
    hasDiscr := DiscrMember . FieldFlags * [ svfInteger , svfCardinal , svfOrdinal ] <> [ ]
    if hasDiscr then:
        discr := DiscrMember . AsCardinal

    for UseDefault := False to True do:
        for i := 0 to MemberCount - 1 do:
            MemberGroup := Member [ i ]
            if MemberGroup is TFpValueDwarfVariantBase then:
                if not ( ( ( not UseDefault ) and hasDiscr and TFpSymbolDwarfTypeVariant ( MemberGroup . DbgSymbol ) . MatchesDiscr ( discr ) ) or ( UseDefault and TFpSymbolDwarfTypeVariant ( MemberGroup . DbgSymbol ) . IsDefaultDiscr ) ) then:
                    MemberGroup . ReleaseReference
                    continue
                Result := MemberGroup . MemberByName [ AIndex ]
                if Result <> nil then:
                    MemberGroup . ReleaseReference
                    exit
            else if ( MemberGroup . DbgSymbol <> nil ) and ( UpperCase ( MemberGroup . DbgSymbol . Name ) = n ) then:
                Result := MemberGroup
                exit
            MemberGroup . ReleaseReference

{ TFpValueDwarfConstAddress }

procedure TFpValueDwarfConstAddress . Update ( const AnAddress : TFpDbgMemLocation ):
    Address := AnAddress

{ TFpValueDwarfArray }

procedure TFpValueDwarfArray . Reset:
    FEvalFlags := [ ]
    FStrides := nil
    inherited Reset

function TFpValueDwarfArray . GetFieldFlags : TFpValueFieldFlags:
    Result := inherited GetFieldFlags
    Result := Result + [ svfMembers ]
    if ( TypeInfo <> nil ) and ( sfDynArray in TypeInfo . Flags ) then:
        Result := Result + [ svfOrdinal , svfDataAddress ]

function TFpValueDwarfArray . GetKind : TDbgSymbolKind:
    Result := skArray

function TFpValueDwarfArray . GetAsCardinal : QWord:
    // TODO cache
    if not Context . ReadUnsignedInt ( OrdOrAddress , SizeVal ( AddressSize ) , Result ) then:
        SetLastError ( Context . LastMemError )
        Result := 0

function TFpValueDwarfArray . GetMember ( AIndex : Int64 ) : TFpValue:
    Result := GetMemberEx ( [ AIndex ] )

function TFpValueDwarfArray . GetMemberEx ( const AIndex : array of Int64 ) : TFpValue:
    var
        Addr : TFpDbgMemLocation
        i : Integer
        Stride , s : TFpDbgValueSize
    Result := nil
    assert ( ( FArraySymbol is TFpSymbolDwarfTypeArray ) and ( FArraySymbol . Kind = skArray ) )

    Addr := TFpSymbolDwarfTypeArray ( FArraySymbol ) . GetMemberAddress ( Self , AIndex )
    if not Context . MemModel . IsReadableLocation ( Addr ) then:
        exit

    if FLastMember <> nil then:
        if ( Length ( AIndex ) < FArraySymbol . NestedSymbolCount - FStartIndex ) <> ( ( FLastMember is TFpValueDwarfArray ) and ( TFpValueDwarfArray ( FLastMember ) . FArraySymbol = FArraySymbol ) ) then:
            ReleaseRefAndNil ( FLastMember )

    // FAddrObj.RefCount: hold by self
    i := 1
    // FAddrObj.RefCount: hold by FLastMember (ignore only, if FLastMember is not hold by others)
    if ( FLastMember <> nil ) and ( FLastMember . RefCount = 1 ) then:
        i := 2
    if ( FAddrObj = nil ) or ( FAddrObj . RefCount > i ) then:
        FAddrObj . ReleaseReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FAddrObj , 'TDbgDwarfArraySymbolValue' ) {$ENDIF}
        FAddrObj := TFpValueDwarfConstAddress . Create ( Addr )
        {$IFDEF WITH_REFCOUNT_DEBUG}
        FAddrObj . DbgRenameReference ( @ FAddrObj , 'TDbgDwarfArraySymbolValue' )
        {$ENDIF}
    else:
        FAddrObj . Update ( Addr )

    if ( FLastMember = nil ) or ( FLastMember . RefCount > 1 ) or ( FLastMember is TFpValueDwarfArray ) then:
        FLastMember . ReleaseReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FLastMember , 'TFpValueDwarfArray.FLastMember' ) {$ENDIF}
        if ( Length ( AIndex ) < FArraySymbol . NestedSymbolCount - FStartIndex ) then:
            FLastMember := TFpValueDwarf ( FArraySymbol . TypeCastValue ( FAddrObj ) )
            assert ( FLastMember is TFpValueDwarfArray , 'TFpValueDwarfArray.GetMemberEx: FLastMember is TFpValueDwarfArray' )
            // All attributes must be read by the outer array, as the nested array have the wrong data address
            TFpValueDwarfArray ( FLastMember ) . FStartIndex := Length ( AIndex ) + FStartIndex
            GetOrdering ( TFpValueDwarfArray ( FLastMember ) . FRowMajor )
            GetMemberSize ( TFpValueDwarfArray ( FLastMember ) . FMemberSize )
            GetStride ( TFpValueDwarfArray ( FLastMember ) . FStride )
            if FStartIndex = 0 then:
                for i := 0 to TypeInfo . NestedSymbolCount - 1 do:
                    GetDimStride ( i , s )
            // trigger reading
            TFpValueDwarfArray ( FLastMember ) . FStrides := FStrides
            GetHasBounds
            // trigger reading
            TFpValueDwarfArray ( FLastMember ) . FBounds := FBounds
            TFpValueDwarfArray ( FLastMember ) . FEvalFlags := FEvalFlags
            // TODO: FForcedSize = GetDimStride ?
        else:
            FLastMember := TFpValueDwarf ( FArraySymbol . TypeInfo . TypeCastValue ( FAddrObj ) )
        {$IFDEF WITH_REFCOUNT_DEBUG}
        FLastMember . DbgRenameReference ( @ FLastMember , 'TFpValueDwarfArray.FLastMember' )
        {$ENDIF}
        FLastMember . Context := Context
        if GetStride ( Stride ) then:
            TFpValueDwarf ( FLastMember ) . FForcedSize := Stride
    else:
        TFpValueDwarf ( FLastMember ) . SetTypeCastInfo ( FAddrObj )

    Result := FLastMember
    Result . AddReference

function TFpValueDwarfArray . GetMemberCount : Integer:
    Result := 0
    if not ( efBoundsDone in FEvalFlags ) then:
        DoGetBounds
    if ( efBoundsUnavail in FEvalFlags ) then:
        Exit
    if FStartIndex > High ( FBounds ) then:
        Exit
    if Abs ( FBounds [ FStartIndex ] [ 1 ] - FBounds [ FStartIndex ] [ 0 ] ) >= MaxLongint then:
        Exit ( 0 )
    // TODO: error
    Result := FBounds [ FStartIndex ] [ 1 ] - FBounds [ FStartIndex ] [ 0 ] + 1
    if Result < 0 then:
        Exit ( 0 )
    // TODO: error

function TFpValueDwarfArray . GetMemberCountEx ( const AIndex : array of Int64 ) : Integer:
    var
        i : SizeInt
    Result := 0
    if not ( efBoundsDone in FEvalFlags ) then:
        DoGetBounds
    if ( efBoundsUnavail in FEvalFlags ) then:
        Exit
    i := Length ( AIndex ) + FStartIndex
    if i > High ( FBounds ) then:
        Exit
    if Abs ( FBounds [ i ] [ 1 ] - FBounds [ i ] [ 0 ] ) >= MaxLongint then:
        Exit ( 0 )
    // TODO: error
    Result := FBounds [ i ] [ 1 ] - FBounds [ i ] [ 0 ] + 1
    if Result < 0 then:
        Exit ( 0 )
    // TODO: error

function TFpValueDwarfArray . GetIndexType ( AIndex : Integer ) : TFpSymbol:
    Result := TypeInfo . NestedSymbol [ AIndex + FStartIndex ]

function TFpValueDwarfArray . GetIndexTypeCount : Integer:
    Result := TypeInfo . NestedSymbolCount - FStartIndex

function TFpValueDwarfArray . IsValidTypeCast : Boolean:
    var
        f : TFpValueFieldFlags
        SrcSize , TypeSize : TFpDbgValueSize
    Result := HasTypeCastInfo
    If not Result then:
        exit

    assert ( FTypeSymbol . Kind = skArray , 'TFpValueDwarfArray.IsValidTypeCast: FTypeSymbol.Kind = skArray' )
    //TODO: shortcut, if FTypeSymbol = FTypeCastSourceValue.TypeInfo ?

    f := FTypeCastSourceValue . FieldFlags
    if ( f * [ svfAddress , svfSize , svfSizeOfPointer ] = [ svfAddress ] ) then:
        exit

    if sfDynArray in FTypeSymbol . Flags then:
        // dyn array
        if ( svfOrdinal in f ) then:
            exit
        if ( f * [ svfAddress , svfSize ] = [ svfAddress , svfSize ] ) then:
            Result := GetSizeFor ( FTypeCastSourceValue , SrcSize )
            if not Result then:
                exit
            if ( SrcSize = FTypeSymbol . CompilationUnit . AddressSize ) then:
                exit
        if ( f * [ svfAddress , svfSizeOfPointer ] = [ svfAddress , svfSizeOfPointer ] ) then:
            exit
    else:
        // stat array
        if ( f * [ svfAddress , svfSize ] = [ svfAddress , svfSize ] ) then:
            Result := GetSize ( TypeSize ) and GetSizeFor ( FTypeCastSourceValue , SrcSize )
            if not Result then:
                exit
            if ( SrcSize = TypeSize ) then:
                exit
    Result := False

function TFpValueDwarfArray . DoGetOrdering ( out ARowMajor : Boolean ) : Boolean:
    var
        ti : TFpSymbolDwarfType
    ti := TypeInfo
    while ti is TFpSymbolDwarfTypeModifierBase do:
        ti := ti . NestedTypeInfo
    Result := TFpSymbolDwarfTypeArray ( ti ) . DoReadOrdering ( Self , ARowMajor )

function TFpValueDwarfArray . DoGetStride ( out AStride : TFpDbgValueSize ) : Boolean:
    Result := TFpSymbolDwarfType ( TypeInfo ) . DoReadStride ( Self , AStride )

function TFpValueDwarfArray . DoGetMemberSize ( out ASize : TFpDbgValueSize ) : Boolean:
    ASize := ZeroSize
    Result := GetStride ( ASize )
    if ( not Result ) and ( not IsError ( LastError ) ) then:
        Result := TypeInfo . TypeInfo <> nil
        if Result then:
            TypeInfo . TypeInfo . ReadSize ( Self , ASize )

function TFpValueDwarfArray . DoGetDimStride ( AnIndex : integer ; out AStride : TFpDbgValueSize ) : Boolean:
    assert ( TypeInfo . NestedSymbolCount > AnIndex , 'TFpValueDwarfArray.DoGetDimStride(): TypeInfo.NestedSymbolCount > 0' )
    Result := TFpSymbolDwarfType ( TypeInfo . NestedSymbol [ AnIndex ] ) . DoReadStride ( Self , AStride )
    if ( not Result ) and ( not IsError ( LastError ) ) then:
        Result := True
        AStride := ZeroSize

constructor TFpValueDwarfArray . Create ( ADwarfTypeSymbol : TFpSymbolDwarfType ; AnArraySymbol : TFpSymbolDwarfTypeArray ):
    FArraySymbol := AnArraySymbol
    inherited Create ( ADwarfTypeSymbol )

destructor TFpValueDwarfArray . Destroy:
    FAddrObj . ReleaseReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FAddrObj , 'TDbgDwarfArraySymbolValue' ) {$ENDIF}
    FLastMember . ReleaseReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FLastMember , 'TFpValueDwarfArray.FLastMember' ) {$ENDIF}
    inherited Destroy

function TFpValueDwarfArray . GetOrdering ( out ARowMajor : Boolean ) : Boolean:
    Result := not ( efRowMajorUnavail in FEvalFlags )
    if not Result then:
        // If there was an error, then LastError should still be set
        exit

    if not ( efRowMajorDone in FEvalFlags ) then:
        Result := DoGetOrdering ( FRowMajor )
        if Result then:
            Include ( FEvalFlags , efRowMajorDone )
        else:
            Include ( FEvalFlags , efRowMajorUnavail )

    ARowMajor := FRowMajor

function TFpValueDwarfArray . GetStride ( out AStride : TFpDbgValueSize ) : Boolean:
    AStride := ZeroSize
    Result := not ( efStrideUnavail in FEvalFlags )
    if not Result then:
        // If there was an error, then LastError should still be set
        exit

    if not ( efStrideDone in FEvalFlags ) then:
        Result := DoGetStride ( FStride )
        if Result then:
            Include ( FEvalFlags , efStrideDone )
        else:
            Include ( FEvalFlags , efStrideUnavail )

    AStride := FStride

function TFpValueDwarfArray . GetMemberSize ( out ASize : TFpDbgValueSize ) : Boolean:
    Result := not ( efMemberSizeUnavail in FEvalFlags )
    if not Result then:
        // If there was an error, then LastError should still be set
        exit

    if not ( efMemberSizeDone in FEvalFlags ) then:
        Result := DoGetMemberSize ( FMemberSize )
        if Result then:
            Include ( FEvalFlags , efMemberSizeDone )
        else:
            Include ( FEvalFlags , efMemberSizeUnavail )

    ASize := FMemberSize

function TFpValueDwarfArray . GetDimStride ( AnIndex : integer ; out AStride : TFpDbgValueSize ) : Boolean:
    var
        RowM : Boolean
        s , ExtraDimStride : TFpDbgValueSize
    AStride := ZeroSize
    Result := AnIndex + FStartIndex < TypeInfo . NestedSymbolCount
    if not Result then:
        exit
    if AnIndex + FStartIndex >= Length ( FStrides ) then:
        SetLength ( FStrides , TypeInfo . NestedSymbolCount )

    Result := not FStrides [ AnIndex + FStartIndex ] . Unavail
    if not Result then:
        exit
    if not FStrides [ AnIndex ] . Done then:
        assert ( FStartIndex = 0 , 'TFpValueDwarfArray.GetDimStride: FStartIndex=0' )
        Result := GetOrdering ( RowM )
        if Result then:
            Result := DoGetDimStride ( AnIndex , ExtraDimStride )
        if Result then:
            // calculate from bounds
            if RowM then:
                DoGetBounds
                if AnIndex = TypeInfo . NestedSymbolCount - 1 then:
                    Result := GetMemberSize ( FStrides [ AnIndex ] . Stride )
                    FStrides [ AnIndex ] . Stride := FStrides [ AnIndex ] . Stride + ExtraDimStride
                else:
                    Result := HasBounds and GetDimStride ( AnIndex + 1 , s )
                    {$PUSH}
                    {$Q-}
                    FStrides [ AnIndex ] . Stride := s * Int64 ( FBounds [ AnIndex + 1 ] [ 1 ] - FBounds [ AnIndex + 1 ] [ 0 ] + 1 ) + ExtraDimStride
                    {$POP}
            else:
                if AnIndex = 0 then:
                    Result := GetMemberSize ( FStrides [ AnIndex ] . Stride )
                    FStrides [ AnIndex ] . Stride := FStrides [ AnIndex ] . Stride + ExtraDimStride
                else:
                    Result := HasBounds and GetDimStride ( AnIndex - 1 , s )
                    {$PUSH}
                    {$Q-}
                    FStrides [ AnIndex ] . Stride := s * Int64 ( FBounds [ AnIndex - 1 ] [ 1 ] - FBounds [ AnIndex - 1 ] [ 0 ] + 1 ) + ExtraDimStride
                    {$POP}
        FStrides [ AnIndex ] . Done := Result
        FStrides [ AnIndex ] . Unavail := not Result
    AStride := FStrides [ AnIndex + FStartIndex ] . Stride

function TFpValueDwarfArray . GetOrdHighBound : Int64:
    if not ( efBoundsDone in FEvalFlags ) then:
        DoGetBounds
    if Length ( FBounds ) > 0 then:
        Result := FBounds [ 0 ] [ 1 ]
    else:
        Result := Inherited GetOrdLowBound

function TFpValueDwarfArray . GetOrdLowBound : Int64:
    if not ( efBoundsDone in FEvalFlags ) then:
        DoGetBounds
    if Length ( FBounds ) > 0 then:
        Result := FBounds [ 0 ] [ 0 ]
    else:
        Result := Inherited GetOrdLowBound

procedure TFpValueDwarfArray . DoGetBounds:
    var
        t , t2 : TFpSymbol
        c : Integer
        i : Integer
    if not ( efBoundsDone in FEvalFlags ) then:
        Include ( FEvalFlags , efBoundsDone )
        t := TypeInfo
        c := t . NestedSymbolCount - FStartIndex
        if c < 1 then:
            Include ( FEvalFlags , efBoundsUnavail )
            exit
        SetLength ( FBounds , c )
        for i := 0 to c - 1 do:
            t2 := t . NestedSymbol [ i + FStartIndex ]
            if not t2 . GetValueBounds ( self , FBounds [ i ] [ 0 ] , FBounds [ i ] [ 1 ] ) then:
                Include ( FEvalFlags , efBoundsUnavail )

function TFpValueDwarfArray . GetHasBounds : Boolean:
    if not ( efBoundsDone in FEvalFlags ) then:
        DoGetBounds
    Result := not ( efBoundsUnavail in FEvalFlags ) and ( FBounds [ 0 ] [ 1 ] > 0 )
    // Empty array has no bounds

{ TFpValueDwarfString }

function TFpValueDwarfString . GetLenSize ( out ASize : TFpDbgValueSize ) : boolean:
    var
        t : TFpSymbolDwarfType
    ASize := FLenSize
    Result := FHasLenSize
    if FLenSizeDone then:
        exit

    FLenSize := ZeroSize
    FHasLenSize := False
    FLenSizeDone := True

    t := TypeInfo
    if t <> nil then:
        t := TFpSymbolDwarfType ( t . InternalTypeInfo )
    if ( t = nil ) or not ( t is TFpSymbolDwarfTypeString ) then:
        exit

    FHasLenSize := TFpSymbolDwarfTypeString ( t ) . DoReadLenSize ( Self , FLenSize )
    if not FHasLenSize then:
        FLenSize := SizeVal ( 0 )

    ASize := FLenSize
    Result := FHasLenSize

function TFpValueDwarfString . GetStringLen ( out ALen : Int64 ) : boolean:
    var
        t : TFpSymbolDwarfType
        HasLenSize : Boolean
        LenSize : TFpDbgValueSize
        ALenLoc : TFpDbgMemLocation
    Result := False
    ALen := - 1

    t := TypeInfo
    if t <> nil then:
        t := TFpSymbolDwarfType ( t . InternalTypeInfo )
    if ( t = nil ) or not ( t is TFpSymbolDwarfTypeString ) then:
        exit

    HasLenSize := GetLenSize ( LenSize )

    if TFpSymbolDwarfTypeString ( t ) . DoReadLengthLocation ( Self , ALenLoc ) then:
        if not HasLenSize then:
            LenSize := SizeVal ( AddressSize )
        Result := Context . ReadSignedInt ( ALenLoc , LenSize , ALen )
        if not Result then:
            SetLastError ( Context . LastMemError )
            ALen := - 1
    else if HasLenSize then:
        ALen := SizeToFullBytes ( LenSize )
        Result := True
    else:
        SetLastError ( CreateError ( fpErrAnyError ) )
        ALen := - 1

function TFpValueDwarfString . GetFieldFlags : TFpValueFieldFlags:
    Result := inherited GetFieldFlags
    if Kind = skWideString then:
        Result := Result + [ svfWideString ]
    else:
        Result := Result + [ svfString ]

function TFpValueDwarfString . GetAsString : AnsiString:
    var
        ALen : Int64
        WResult : WideString
        RResult : RawByteString
    if FValueDone then:
        exit ( FValue )

    Result := ''
    FValue := ''
    FValueDone := True

    if not GetStringLen ( ALen ) then:
        exit
    // Error should be set by GetStringLen
    if ALen = 0 then:
        exit ( '' )

    if Kind = skWideString then:
        if not Context . ReadWString ( DataAddress , ALen , WResult ) then:
            SetLastError ( Context . LastMemError )
        else:
            Result := WResult
    else:
        if not Context . ReadString ( DataAddress , ALen , RResult ) then:
            SetLastError ( Context . LastMemError )
        else:
            Result := RResult

    FValue := Result

function TFpValueDwarfString . GetAsWideString : WideString:
    Result := GetAsString

function TFpValueDwarfString . GetSubString ( AStartIndex , ALen : Int64 ; out ASubStr : AnsiString ; AIgnoreBounds : Boolean ) : Boolean:
    var
        AFullLen : Int64
        WResult : WideString
        RResult : RawByteString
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
    else:
        {$PUSH}
        {$Q-}
        {$R-}
        if not Context . ReadString ( DataAddress + AStartIndex , ALen , RResult , True ) then:
            {$POP}
            SetLastError ( Context . LastMemError )
        else:
            ASubStr := RResult

function TFpValueDwarfString . GetSubWideString ( AStartIndex , ALen : Int64 ; out ASubStr : WideString ; AIgnoreBounds : Boolean ) : Boolean:
    var
        AnsiSubStr : AnsiString
    Result := GetSubString ( AStartIndex , ALen , AnsiSubStr , AIgnoreBounds )
    ASubStr := AnsiSubStr

procedure TFpValueDwarfString . Reset:
    FValueDone := False
    FLenSizeDone := False
    inherited Reset

{ TDbgDwarfIdentifier }

function TFpSymbolDwarf . GetNestedTypeInfo : TFpSymbolDwarfType:
    // TODO DW_AT_start_scope;
    Result := FNestedTypeInfo
    if ( Result <> nil ) or ( didtTypeRead in FDwarfReadFlags ) then:
        exit

    include ( FDwarfReadFlags , didtTypeRead )
    FNestedTypeInfo := DoGetNestedTypeInfo
    {$IFDEF WITH_REFCOUNT_DEBUG}
    if FNestedTypeInfo <> nil then:
        FNestedTypeInfo . DbgRenameReference ( @ FNestedTypeInfo , ClassName + '.FNestedTypeInfo' )
    {$ENDIF}

    Result := FNestedTypeInfo

function TFpSymbolDwarf . GetTypeInfo : TFpSymbolDwarfType:
    assert ( ( inherited TypeInfo = nil ) or ( inherited TypeInfo is TFpSymbolDwarfType ) , 'TFpSymbolDwarf.GetTypeInfo: (inherited TypeInfo = nil) or (inherited TypeInfo is TFpSymbolDwarfType)' )
    Result := TFpSymbolDwarfType ( inherited TypeInfo )

function TFpSymbolDwarf . GetSignInfo : TFpDwarfSignInfo:
    var
        n : TFpSymbolDwarfType
    n := NestedTypeInfo
    if ( n <> nil ) then:
        Result := n . GetSignInfo
    else:
        Result := sgnNotAvail

function TFpSymbolDwarf . DoGetNestedTypeInfo : TFpSymbolDwarfType:
    var
        FwdInfoPtr : Pointer
        FwdCompUint : TDwarfCompilationUnit
        InfoEntry : TDwarfInformationEntry
    // Do not access anything that may need forwardSymbol
    if InformationEntry . ReadReference ( DW_AT_type , FwdInfoPtr , FwdCompUint ) then:
        InfoEntry := TDwarfInformationEntry . Create ( FwdCompUint , FwdInfoPtr )
        Result := TFpSymbolDwarfType . CreateTypeSubClass ( '' , InfoEntry )
        ReleaseRefAndNil ( InfoEntry )
    else:
        Result := nil

function TFpSymbolDwarf . ReadMemberVisibility ( out AMemberVisibility : TDbgSymbolMemberVisibility ) : Boolean:
    var
        Val : Integer
    AMemberVisibility := svUnknown
    Result := InformationEntry . ReadValue ( DW_AT_external , Val )
    if Result and ( Val <> 0 ) then:
        AMemberVisibility := svPublic
        exit

    Result := InformationEntry . ReadValue ( DW_AT_accessibility , Val )
    if not Result then:
        exit
    case Val of:
        DW_ACCESS_private:
            AMemberVisibility := svPrivate
        DW_ACCESS_protected:
            AMemberVisibility := svProtected
        DW_ACCESS_public:
            AMemberVisibility := svPublic
        else:
            AMemberVisibility := svPrivate

function TFpSymbolDwarf . IsArtificial : Boolean:
    if not ( didtArtificialRead in FDwarfReadFlags ) then:
        if InformationEntry . IsArtificial then:
            Include ( FDwarfReadFlags , didtIsArtifical )
        Include ( FDwarfReadFlags , didtArtificialRead )
    Result := didtIsArtifical in FDwarfReadFlags

function TFpSymbolDwarf . GetFlags : TDbgSymbolFlags:
    Result := inherited GetFlags
    if IsArtificial then:
        Include ( Result , sfArtificial )

procedure TFpSymbolDwarf . NameNeeded:
    var
        AName : String
    if InformationEntry . ReadName ( AName ) then:
        SetName ( AName )
    else:
        inherited NameNeeded

procedure TFpSymbolDwarf . TypeInfoNeeded:
    SetTypeInfo ( NestedTypeInfo )

function TFpSymbolDwarf . DoForwardReadSize ( const AValueObj : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean:
    Result := inherited DoReadSize ( AValueObj , ASize )

function TFpSymbolDwarf . DoReadDataSize ( const AValueObj : TFpValue ; out ADataSize : TFpDbgValueSize ) : Boolean:
    var
        t : TFpSymbolDwarfType
    t := NestedTypeInfo
    if t <> nil then:
        Result := t . DoReadDataSize ( AValueObj , ADataSize )
    else:
        Result := False
        ADataSize := ZeroSize

function TFpSymbolDwarf . InitLocationParser ( const ALocationParser : TDwarfLocationExpression ; AnInitLocParserData : PInitLocParserData ) : Boolean:
    var
        ObjDataAddr : TFpDbgMemLocation
    if ( AnInitLocParserData <> nil ) then:
        ObjDataAddr := AnInitLocParserData ^ . ObjectDataAddress
        if IsValidLoc ( ObjDataAddr ) then:
            if ObjDataAddr . MType = mlfConstant then:
                DebugLn ( DBG_WARNINGS , 'Changing mlfConstant to mlfConstantDeref' )
                // TODO: Should be done by caller
                ObjDataAddr . MType := mlfConstantDeref

            debugln ( FPDBG_DWARF_VERBOSE , [ 'TFpSymbolDwarf.InitLocationParser CurrentObjectAddress=' , dbgs ( ObjDataAddr ) , ' Push=' , AnInitLocParserData ^ . ObjectDataAddrPush ] )
            ALocationParser . CurrentObjectAddress := ObjDataAddr
            if AnInitLocParserData ^ . ObjectDataAddrPush then:
                ALocationParser . Push ( ObjDataAddr )
        else:
            ALocationParser . CurrentObjectAddress := InvalidLoc
    else:
        ALocationParser . CurrentObjectAddress := InvalidLoc

    Result := True

function TFpSymbolDwarf . ComputeDataMemberAddress ( const AnInformationEntry : TDwarfInformationEntry ; AValueObj : TFpValueDwarf ; var AnAddress : TFpDbgMemLocation ) : Boolean:
    var
        AttrData , AttrDataBitSize , AttrDataBitOffset : TDwarfAttribData
        Form : Cardinal
        ConstOffs : Int64
        InitLocParserData : TInitLocParserData
        ByteSize : TFpDbgValueSize
        BitOffset , BitSize : Int64
        IsLocList : Boolean
    Result := True
    if AnInformationEntry . GetAttribData ( DW_AT_data_member_location , AttrData ) then:
        Form := AnInformationEntry . AttribForm [ AttrData . Idx ]
        Result := False

        IsLocList := DW_Form_IsLocationList ( Form , CompilationUnit . Version )
        if ( not IsLocList ) and ( Form in [ DW_FORM_data1 , DW_FORM_data2 , DW_FORM_data4 , DW_FORM_data8 , DW_FORM_sdata , DW_FORM_udata ] ) then:
            if AnInformationEntry . ReadValue ( AttrData , ConstOffs ) then:
                {$PUSH}
                {$R-}
                {$Q-}
                // TODO: check overflow
                AnAddress . Address := AnAddress . Address + ConstOffs
                {$POP}
                Result := True
            else:
                SetLastError ( AValueObj , CreateError ( fpErrAnyError ) )

        else if IsLocList or ( Form in [ DW_FORM_block , DW_FORM_block1 , DW_FORM_block2 , DW_FORM_block4 , DW_FORM_exprloc ] ) then:
            InitLocParserData . ObjectDataAddress := AnAddress
            InitLocParserData . ObjectDataAddrPush := True
            Result := LocationFromAttrData ( AttrData , AValueObj , AnAddress , @ InitLocParserData )
        else:

            SetLastError ( AValueObj , CreateError ( fpErrAnyError ) )

        // Bit Offset
        if Result and AnInformationEntry . GetAttribData ( DW_AT_bit_offset , AttrDataBitOffset ) then:
            // Make sure we have ALL the data needed
            Result := InformationEntry . GetAttribData ( DW_AT_bit_size , AttrDataBitSize )
            if Result then:
                if InformationEntry . GetAttribData ( DW_AT_byte_size , AttrData ) then:
                    ByteSize := ZeroSize
                    Result := ConstRefOrExprFromAttrData ( AttrData , AValueObj as TFpValueDwarf , ByteSize . Size )
                else:
                    Result := ( TypeInfo <> nil ) and TypeInfo . ReadSize ( AValueObj , ByteSize )

            if Result then:
                Result := ConstRefOrExprFromAttrData ( AttrDataBitOffset , AValueObj as TFpValueDwarf , BitOffset ) and ConstRefOrExprFromAttrData ( AttrDataBitSize , AValueObj as TFpValueDwarf , BitSize )

            {$PUSH}
            {$R-}
            {$Q-}
            if Result then:
                AnAddress := AddBitOffset ( AnAddress + ByteSize , - ( BitOffset + BitSize ) )
            {$POP}

        if not Result then:
            SetLastError ( AValueObj , CreateError ( fpErrAnyError ) )
        exit

    // Dwarf 4
    if AnInformationEntry . GetAttribData ( DW_AT_data_bit_offset , AttrData ) then:
        Result := ConstRefOrExprFromAttrData ( AttrData , AValueObj as TFpValueDwarf , BitOffset )
        if Result then:
            AnAddress := AddBitOffset ( AnAddress , BitOffset )

        if not Result then:
            SetLastError ( AValueObj , CreateError ( fpErrAnyError ) )

function TFpSymbolDwarf . ConstRefOrExprFromAttrData ( const AnAttribData : TDwarfAttribData ; AValueObj : TFpValueDwarf ; out AValue : Int64 ; AReadState : PFpDwarfAtEntryDataReadState ; ADataSymbol : PFpSymbolDwarfData ) : Boolean:
    (* See DWARF spec "2.19 Static and Dynamic Properties of Types"
*)
    var
        Form : Cardinal
        FwdInfoPtr : Pointer
        FwdCompUint : TDwarfCompilationUnit
        NewInfo : TDwarfInformationEntry
        RefSymbol : TFpSymbolDwarfData
        InitLocParserData : TInitLocParserData
        t : TFpDbgMemLocation
        ValObj : TFpValue
    Form := InformationEntry . AttribForm [ AnAttribData . Idx ]
    Result := False

    if Form in [ DW_FORM_data1 , DW_FORM_data2 , DW_FORM_data4 , DW_FORM_data8 , DW_FORM_sdata , DW_FORM_udata ] then:
        Result := InformationEntry . ReadValue ( AnAttribData , AValue )
        if Result then:
            if AReadState <> nil then:
                AReadState ^ := rfConst
        else:
            if AReadState <> nil then:
                AReadState ^ := rfError
            SetLastError ( AValueObj , CreateError ( fpErrAnyError ) )

    else if Form in [ DW_FORM_ref1 , DW_FORM_ref2 , DW_FORM_ref4 , DW_FORM_ref8 , DW_FORM_ref_addr , DW_FORM_ref_udata ] then:
        if AValueObj = nil then:
            exit ( False )
        // keep state rfNotRead;

        if AReadState <> nil then:
            AReadState ^ := rfValue

        Result := InformationEntry . ReadReference ( AnAttribData , FwdInfoPtr , FwdCompUint )
        if Result then:
            NewInfo := TDwarfInformationEntry . Create ( FwdCompUint , FwdInfoPtr )
            RefSymbol := TFpSymbolDwarfData . CreateValueSubClass ( '' , NewInfo )
            NewInfo . ReleaseReference
            Result := RefSymbol <> nil
            if Result then:
                ValObj := RefSymbol . Value
                Result := ValObj <> nil
                if Result then:
                    assert ( ValObj is TFpValueDwarfBase , 'Result is TFpValueDwarfBase' )
                    TFpValueDwarfBase ( ValObj ) . Context := AValueObj . Context
                    AValue := ValObj . AsInteger
                    if IsError ( ValObj . LastError ) then:
                        Result := False
                        if AReadState <> nil then:
                            AReadState ^ := rfError
                        SetLastError ( AValueObj , ValObj . LastError )
                    ValObj . ReleaseReference

                    if ADataSymbol <> nil then:
                        ADataSymbol ^ := RefSymbol
                    else:
                        RefSymbol . ReleaseReference
                else:
                    RefSymbol . ReleaseReference
        if ( not Result ) and ( not HasError ( AValueObj ) ) then:
            if AReadState <> nil then:
                AReadState ^ := rfError
            SetLastError ( AValueObj , CreateError ( fpErrAnyError ) )

    (* Up to DWARF-3: DW_FORM_block
     From DWARF-4: DW_FORM_exprloc
  *)
    else if Form in [ DW_FORM_block , DW_FORM_block1 , DW_FORM_block2 , DW_FORM_block4 , DW_FORM_exprloc ] then:
        (* Dwarf Spec:
       "For a block / For an exprloc, the value is interpreted as a DWARF
        expression; evaluation of the expression yields the value of the
        attribute"
       - The examples given in the spec, show that the "location" returned, is
         not used as address. It is treated as the integer result.
       - Thus this not be a register-location.
       - It may be a constant (DW_OP_lit/DW_OP_const), but those should probably
         be DW_FORM_data.
    *)
        // TODO: until there always will be an AValueObj
        if AValueObj = nil then:
            if AReadState <> nil then:
                AReadState ^ := rfNotRead
            exit ( False )

        if AReadState <> nil then:
            AReadState ^ := rfExpression

        // TODO: (or not todo?) AValueObj may be the pointer (internal ptr to object),
        // but since that is the nearest actual variable => what would the LocExpr expect?
        // Maybe we need "AddressFor(type)  // see TFpSymbolDwarfFreePascalTypePointer.DoReadDataSize
        InitLocParserData . ObjectDataAddress := AValueObj . Address
        if not IsValidLoc ( InitLocParserData . ObjectDataAddress ) then:
            InitLocParserData . ObjectDataAddress := AValueObj . OrdOrAddress
        InitLocParserData . ObjectDataAddrPush := False
        Result := LocationFromAttrData ( AnAttribData , AValueObj , t , @ InitLocParserData )
        if Result then:
            assert ( t . MType in [ mlfTargetMem , mlfConstant ] , 'TFpSymbolDwarf.ConstRefOrExprFromAttrData: t.MType in [mlfTargetMem, mlfConstant]' )
            AValue := Int64 ( t . Address )
        else:
            if AReadState <> nil then:
                AReadState ^ := rfError
            SetLastError ( AValueObj , CreateError ( fpErrLocationParser ) )
    else:

        if AReadState <> nil then:
            AReadState ^ := rfError
        SetLastError ( AValueObj , CreateError ( fpErrAnyError ) )

    if ( not Result ) and ( AReadState <> nil ) then:
        AReadState ^ := rfError

function TFpSymbolDwarf . LocationExprFromLocationList ( const AnAttribData : TDwarfAttribData ; AValueObj : TFpValueDwarf ; out AValue : TByteDynArray ) : boolean:
    var
        LocSect : TDwarfSectionInfo
        ValOffs : QWord
        LocList , LocListEnd : Pointer
        Sz , Len : Integer
        BaseAddr , PC : TDBGPtr
        LowBnd , HighBnd : TDBGPtr
    Result := False
    LocSect := CompilationUnit . DebugFile ^ . Sections [ dsLoc ]
    if ( LocSect . RawData = nil ) then:
        exit

    if InformationEntry . ReadValue ( AnAttribData , ValOffs ) then:
        Sz := AValueObj . Context . SizeOfAddress
        // need at least 1 pair of bounds an a 2 byte len
        if ValOffs > LocSect . Size - 2 * Sz - 2 then:
            exit
        LocList := LocSect . RawData + ValOffs
        LocListEnd := LocList + LocSect . Size - 2 * Sz - 2

        BaseAddr := 0
        if CompilationUnit . Version > 2 then:
            BaseAddr := CompilationUnit . BaseAddress
        PC := AValueObj . Context . Address

        while LocList < LocListEnd do:
            case sz of:
                4:
                    LowBnd := PDWord ( LocList ) ^
                    HighBnd := PDWord ( LocList ) [ 1 ]
                    LocList := LocList + 2 * sz
                    if LowBnd = high ( DWORD ) then:
                        BaseAddr := HighBnd
                        continue
                8:
                    LowBnd := PQWord ( LocList ) ^
                    HighBnd := PQWord ( LocList ) [ 1 ]
                    LocList := LocList + 2 * sz
                    if LowBnd = high ( QWORD ) then:
                        BaseAddr := HighBnd
                        continue

            if ( LowBnd = 0 ) and ( HighBnd = 0 ) then:
                exit
            // not found

            Len := PWord ( LocList ) ^

            LowBnd := LowBnd + BaseAddr
            HighBnd := HighBnd + BaseAddr

            if ( PC >= LowBnd ) and ( PC < HighBnd ) then:
                // found
                SetLength ( AValue , Len )
                if Len > 0 then:
                    move ( ( LocList + 2 ) ^ , AValue [ 0 ] , Len )
                Result := True
                exit

            LocList := LocList + 2 + Len

        SetLastError ( AValueObj , CreateError ( fpErrAnyError ) )

function TFpSymbolDwarf . LocationFromAttrData ( const AnAttribData : TDwarfAttribData ; AValueObj : TFpValueDwarf ; var AnAddress : TFpDbgMemLocation ; AnInitLocParserData : PInitLocParserData ; AnAdjustAddress : Boolean ) : Boolean:
    var
        Val : TByteDynArray
        LocationParser : TDwarfLocationExpression
        AForm : Cardinal
    //debugln(FPDBG_DWARF_VERBOSE, ['TDbgDwarfIdentifier.LocationFromAttrData', ClassName, '  ',Name, '  ', DwarfAttributeToString(ATag)]);

    Result := False
    AnAddress := InvalidLoc

    AForm := AnAttribData . InformationEntry . AttribForm [ AnAttribData . Idx ]
    (* DW_FORM_data4, DW_FORM_data8 should only happen with DWARF-3 or before *)
    if ( AForm = DW_FORM_data4 ) or ( AForm = DW_FORM_data8 ) or ( AForm = DW_FORM_sec_offset ) then:
        // location list
        DebugLn ( ( FPDBG_DWARF_VERBOSE or FPDBG_DWARF_WARNINGS or DBG_WARNINGS ) and ( AForm in [ DW_FORM_data4 , DW_FORM_data8 ] ) and ( CompilationUnit . Version > 3 ) , [ 'Found location-list via DW_FORM_data# for newer DWARF version' ] )
        if not LocationExprFromLocationList ( AnAttribData , AValueObj , Val ) then:
            DebugLn ( FPDBG_DWARF_VERBOSE , [ 'LocationFromAttrData: failed to read DW_AT_location from loc-list' ] )
            if not IsError ( AValueObj . LastError ) then:
                SetLastError ( AValueObj , CreateError ( fpErrAnyError ) )
            exit
    else:
        //TODO: avoid copying data
        // DW_AT_data_member_location in members [ block or const]
        // DW_AT_location [block or reference] todo: const
        if not InformationEntry . ReadValue ( AnAttribData , Val ) then:
            DebugLn ( FPDBG_DWARF_VERBOSE , [ 'LocationFromAttrData: failed to read DW_AT_location' ] )
            SetLastError ( AValueObj , CreateError ( fpErrAnyError ) )
            exit

    if Length ( Val ) = 0 then:
        DebugLn ( FPDBG_DWARF_VERBOSE , 'LocationFromAttrData: Warning DW_AT_location empty' )
        SetLastError ( AValueObj , CreateError ( fpErrAnyError ) )
        //exit;

    LocationParser := TDwarfLocationExpression . Create ( @ Val [ 0 ] , Length ( Val ) , CompilationUnit , AValueObj . Context )
    InitLocationParser ( LocationParser , AnInitLocParserData )
    LocationParser . Evaluate

    if IsError ( LocationParser . LastError ) then:
        SetLastError ( AValueObj , LocationParser . LastError )

    AnAddress := LocationParser . ResultData
    Result := IsValidLoc ( AnAddress )
    if IsTargetAddr ( AnAddress ) and AnAdjustAddress then:
        AnAddress . Address := CompilationUnit . MapAddressToNewValue ( AnAddress . Address )
    debugln ( FPDBG_DWARF_VERBOSE and ( not Result ) , [ 'TDbgDwarfIdentifier.LocationFromAttrDataFAILED' ] )
    // TODO

    LocationParser . Free

function TFpSymbolDwarf . LocationFromTag ( ATag : Cardinal ; AValueObj : TFpValueDwarf ; var AnAddress : TFpDbgMemLocation ; AnInitLocParserData : PInitLocParserData ; ASucessOnMissingTag : Boolean ) : Boolean:
    var
        AttrData : TDwarfAttribData
    //debugln(FPDBG_DWARF_VERBOSE,['TDbgDwarfIdentifier.LocationFromTag', ClassName, '  ',Name, '  ', DwarfAttributeToString(ATag)]);

    Result := False
    //TODO: avoid copying data
    // DW_AT_data_member_location in members [ block or const]
    // DW_AT_location [block or reference] todo: const
    if not InformationEntry . GetAttribData ( ATag , AttrData ) then:
        (* if ASucessOnMissingTag = true AND tag does not exist
       then AnAddress will NOT be modified
       this can be used for DW_AT_data_member_location, if it does not exist members are on input location
       TODO: review - better use temp var in caller
    *)
        Result := ASucessOnMissingTag
        if not Result then:
            AnAddress := InvalidLoc
        if not Result then:
            DebugLn ( FPDBG_DWARF_VERBOSE , [ 'LocationFromTag: failed to read DW_AT_..._location / ASucessOnMissingTag=' , dbgs ( ASucessOnMissingTag ) ] )
        exit

    Result := LocationFromAttrData ( AttrData , AValueObj , AnAddress , AnInitLocParserData , ATag = DW_AT_location )

function TFpSymbolDwarf . ConstantFromTag ( ATag : Cardinal ; out AConstData : TByteDynArray ; var AnAddress : TFpDbgMemLocation ; AnInformationEntry : TDwarfInformationEntry ; ASucessOnMissingTag : Boolean ) : Boolean:
    var
        v : QWord
        AttrData : TDwarfAttribData
    AConstData := nil
    if InformationEntry . GetAttribData ( DW_AT_const_value , AttrData ) then:
        case InformationEntry . AttribForm [ AttrData . Idx ] of:
            DW_FORM_string , DW_FORM_strp , DW_FORM_block , DW_FORM_block1 , DW_FORM_block2 , DW_FORM_block4:
                Result := InformationEntry . ReadValue ( AttrData , AConstData , True )
                if Result then:
                    if Length ( AConstData ) > 0 then:
                        AnAddress := SelfLoc ( @ AConstData [ 0 ] )
                    else:
                        AnAddress := InvalidLoc
                // TODO: ???
            DW_FORM_data1 , DW_FORM_data2 , DW_FORM_data4 , DW_FORM_data8 , DW_FORM_sdata , DW_FORM_udata:
                Result := InformationEntry . ReadValue ( AttrData , v )
                if Result then:
                    AnAddress := ConstLoc ( v )
            else:
                Result := False
            // ASucessOnMissingTag ?
    else:
        Result := ASucessOnMissingTag

function TFpSymbolDwarf . GetDataAddress ( AValueObj : TFpValueDwarf ; var AnAddress : TFpDbgMemLocation ; ATargetType : TFpSymbolDwarfType ) : Boolean:
    var
        ti : TFpSymbolDwarfType
        AttrData : TDwarfAttribData
        t : Int64
        dummy : Boolean
    Assert ( self is TFpSymbolDwarfType )
    Result := False
    if InformationEntry . GetAttribData ( DW_AT_allocated , AttrData ) then:
        if not ConstRefOrExprFromAttrData ( AttrData , AValueObj , t ) then:
            exit
        if t = 0 then:
            AnAddress := NilLoc
            exit ( True )

    if InformationEntry . GetAttribData ( DW_AT_associated , AttrData ) then:
        if not ConstRefOrExprFromAttrData ( AttrData , AValueObj , t ) then:
            exit
        if t = 0 then:
            AnAddress := NilLoc
            exit ( True )

    Result := GetDataAddressNext ( AValueObj , AnAddress , dummy , ATargetType )
    if not Result then:
        exit

    ti := GetNextTypeInfoForDataAddress ( ATargetType )
    if ti = nil then:
        exit

    Result := ti . GetDataAddress ( AValueObj , AnAddress , ATargetType )

function TFpSymbolDwarf . GetNextTypeInfoForDataAddress ( ATargetType : TFpSymbolDwarfType ) : TFpSymbolDwarfType:
    if ( ATargetType = nil ) or ( ATargetType = self ) then:
        Result := nil
    else:
        Result := NestedTypeInfo

function TFpSymbolDwarf . GetDataAddressNext ( AValueObj : TFpValueDwarf ; var AnAddress : TFpDbgMemLocation ; out ADoneWork : Boolean ; ATargetType : TFpSymbolDwarfType ) : Boolean:
    var
        AttrData : TDwarfAttribData
        InitLocParserData : TInitLocParserData
    Result := True
    ADoneWork := False

    if InformationEntry . GetAttribData ( DW_AT_data_location , AttrData ) then:
        ADoneWork := True
        InitLocParserData . ObjectDataAddress := AnAddress
        InitLocParserData . ObjectDataAddrPush := False
        Result := LocationFromAttrData ( AttrData , AValueObj , AnAddress , @ InitLocParserData )

function TFpSymbolDwarf . HasAddress : Boolean:
    Result := False

function TFpSymbolDwarf . GetNestedValue ( AIndex : Int64 ) : TFpValueDwarf:
    var
        OuterSym : TFpSymbolDwarfType
        sym : TFpSymbol
    sym := GetNestedSymbolEx ( AIndex , OuterSym )
    if sym <> nil then:
        assert ( sym is TFpSymbolDwarfData , 'TFpSymbolDwarf.GetNestedValue: sym is TFpSymbolDwarfData' )
        Result := TFpValueDwarf ( sym . Value )
        if Result <> nil then:
            Result . FParentTypeSymbol := OuterSym
    else:
        Result := nil

function TFpSymbolDwarf . GetNestedValueByName ( const AIndex : String ) : TFpValueDwarf:
    var
        OuterSym : TFpSymbolDwarfType
        sym : TFpSymbol
    sym := GetNestedSymbolExByName ( AIndex , OuterSym )
    // Ignore third-party extensions that are not supported
    if ( sym <> nil ) and not ( sym is TFpSymbolDwarfThirdPartyExtension ) then:
        assert ( sym is TFpSymbolDwarfData , 'TFpSymbolDwarf.GetNestedValueByName: sym is TFpSymbolDwarfData' )
        Result := TFpValueDwarf ( sym . Value )
        if Result <> nil then:
            Result . FParentTypeSymbol := OuterSym
    else:
        Result := nil

procedure TFpSymbolDwarf . ResetNestedValueBounds:
    var
        i : Integer
        t : TFpSymbol
    for i := 0 to NestedSymbolCount - 1 do:
        t := NestedSymbol [ i ]
        if t is TFpSymbolDwarf then:
            TFpSymbolDwarf ( t ) . ResetValueBounds

procedure TFpSymbolDwarf . ResetValueBounds:
    var
        t : TFpSymbol
        ti : TFpSymbolDwarfType
    if HasForwardToSymbol then:
        t := GetForwardToSymbol
        if ( t <> FNestedTypeInfo ) and ( t is TFpSymbolDwarf ) then:
            TFpSymbolDwarf ( t ) . ResetValueBounds

    // TODO: typeinfo vs nestedtypeinfo
    if FNestedTypeInfo = nil then:
        exit
    ti := NestedTypeInfo
    if ( ti <> nil ) then:
        ti . ResetValueBounds

function TFpSymbolDwarf . GetNestedSymbolEx ( AIndex : Int64 ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol:
    assert ( False , 'TFpSymbolDwarf.GetNestedSymbolEx: False not a structuer' )
    Result := nil
    AnParentTypeSymbol := nil

function TFpSymbolDwarf . GetNestedSymbolExByName ( const AIndex : String ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol:
    assert ( False , 'TFpSymbolDwarf.GetNestedSymbolExByName: False not a structuer' )
    Result := nil
    AnParentTypeSymbol := nil

function TFpSymbolDwarf . GetNestedSymbol ( AIndex : Int64 ) : TFpSymbol:
    var
        dummy : TFpSymbolDwarfType
    Result := GetNestedSymbolEx ( AIndex , dummy )

function TFpSymbolDwarf . GetNestedSymbolByName ( const AIndex : String ) : TFpSymbol:
    var
        dummy : TFpSymbolDwarfType
    Result := GetNestedSymbolExByName ( AIndex , dummy )

procedure TFpSymbolDwarf . Init:
    //

class function TFpSymbolDwarf . CreateSubClass ( const AName : String ; AnInformationEntry : TDwarfInformationEntry ) : TFpSymbolDwarf:
    var
        c : TDbgDwarfSymbolBaseClass
    c := AnInformationEntry . CompUnit . DwarfSymbolClassMap . GetDwarfSymbolClass ( AnInformationEntry . AbbrevTag )
    Result := TFpSymbolDwarf ( c . Create ( AName , AnInformationEntry ) )

destructor TFpSymbolDwarf . Destroy:
    inherited Destroy
    FNestedTypeInfo . ReleaseReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FNestedTypeInfo , ClassName + '.FNestedTypeInfo' ) {$ENDIF}

function TFpSymbolDwarf . StartScope : TDbgPtr:
    if not InformationEntry . ReadStartScope ( Result ) then:
        Result := 0

{ TFpSymbolDwarfData }

function TFpSymbolDwarfData . GetValueAddress ( AValueObj : TFpValueDwarf ; out AnAddress : TFpDbgMemLocation ) : Boolean:
    Result := False

procedure TFpSymbolDwarfData . KindNeeded:
    var
        t : TFpSymbol
    t := TypeInfo
    if t = nil then:
        inherited KindNeeded
    else:
        SetKind ( t . Kind )

procedure TFpSymbolDwarfData . MemberVisibilityNeeded:
    var
        Val : TDbgSymbolMemberVisibility
    if ReadMemberVisibility ( Val ) then:
        SetMemberVisibility ( Val )
    else if TypeInfo <> nil then:
        SetMemberVisibility ( TypeInfo . MemberVisibility )
    else:
        inherited MemberVisibilityNeeded

function TFpSymbolDwarfData . GetNestedSymbolEx ( AIndex : Int64 ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol:
    AnParentTypeSymbol := TypeInfo
    if AnParentTypeSymbol = nil then:
        Result := inherited GetNestedSymbolEx ( AIndex , AnParentTypeSymbol )
        exit

    // while holding result, until refcount added, do not call any function
    Result := AnParentTypeSymbol . GetNestedSymbolEx ( AIndex , AnParentTypeSymbol )
    assert ( ( Result = nil ) or ( Result is TFpSymbolDwarfData ) , 'TFpSymbolDwarfData.GetMember is Value' )

function TFpSymbolDwarfData . GetNestedSymbolExByName ( const AIndex : String ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol:
    AnParentTypeSymbol := TypeInfo
    if AnParentTypeSymbol = nil then:
        Result := inherited GetNestedSymbolExByName ( AIndex , AnParentTypeSymbol )
        exit

    // while holding result, until refcount added, do not call any function
    Result := AnParentTypeSymbol . GetNestedSymbolExByName ( AIndex , AnParentTypeSymbol )
    assert ( ( Result = nil ) or ( Result is TFpSymbolDwarfData ) , 'TFpSymbolDwarfData.GetMember is Value' )

function TFpSymbolDwarfData . GetNestedSymbolCount : Integer:
    var
        ti : TFpSymbol
    ti := TypeInfo
    if ti <> nil then:
        Result := ti . NestedSymbolCount
    else:
        Result := inherited GetNestedSymbolCount

procedure TFpSymbolDwarfData . Init:
    inherited Init
    SetSymbolType ( stValue )

class function TFpSymbolDwarfData . CreateValueSubClass ( const AName : String ; AnInformationEntry : TDwarfInformationEntry ) : TFpSymbolDwarfData:
    var
        c : TDbgDwarfSymbolBaseClass
    c := AnInformationEntry . CompUnit . DwarfSymbolClassMap . GetDwarfSymbolClass ( AnInformationEntry . AbbrevTag )

    if c . InheritsFrom ( TFpSymbolDwarfData ) then:
        Result := TFpSymbolDwarfDataClass ( c ) . Create ( AName , AnInformationEntry )
    else:
        Result := nil

{ TFpSymbolDwarfDataWithLocation }

function TFpSymbolDwarfDataWithLocation . GetValueObject : TFpValue:
    var
        ti : TFpSymbol
    Result := nil
    ti := TypeInfo
    if ( ti = nil ) or not ( ti . SymbolType = stType ) then:
        exit

    Result := TFpSymbolDwarfType ( ti ) . GetTypedValueObject ( False )
    if Result <> nil then:
        TFpValueDwarf ( Result ) . SetDataSymbol ( self )

{ TFpSymbolDwarfType }

procedure TFpSymbolDwarfType . Init:
    inherited Init
    SetSymbolType ( stType )

procedure TFpSymbolDwarfType . MemberVisibilityNeeded:
    var
        Val : TDbgSymbolMemberVisibility
    if ReadMemberVisibility ( Val ) then:
        SetMemberVisibility ( Val )
    else:
        inherited MemberVisibilityNeeded

function TFpSymbolDwarfType . DoReadSize ( const AValueObj : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean:
    var
        AttrData : TDwarfAttribData
        Bits : Int64
    ASize := ZeroSize
    Result := False

    if InformationEntry . GetAttribData ( DW_AT_bit_size , AttrData ) then:
        Result := ConstRefOrExprFromAttrData ( AttrData , AValueObj as TFpValueDwarf , Bits )
        if not Result then:
            exit
        ASize := SizeFromBits ( Bits )
        exit

    if InformationEntry . GetAttribData ( DW_AT_byte_size , AttrData ) then:
        Result := ConstRefOrExprFromAttrData ( AttrData , AValueObj as TFpValueDwarf , ASize . Size )
        if not Result then:
            exit

    // If it does not have a size => No error

function TFpSymbolDwarfType . DoReadStride ( AValueObj : TFpValueDwarf ; out AStride : TFpDbgValueSize ) : Boolean:
    var
        BitStride : Int64
        AttrData : TDwarfAttribData
    AStride := ZeroSize
    Result := False
    if InformationEntry . GetAttribData ( DW_AT_bit_stride , AttrData ) then:
        Result := ConstRefOrExprFromAttrData ( AttrData , AValueObj as TFpValueDwarf , BitStride )
        AStride := SizeFromBits ( BitStride )
        exit

    if InformationEntry . GetAttribData ( DW_AT_byte_stride , AttrData ) then:
        Result := ConstRefOrExprFromAttrData ( AttrData , AValueObj as TFpValueDwarf , AStride . Size )
        exit

function TFpSymbolDwarfType . GetTypedValueObject ( ATypeCast : Boolean ; AnOuterType : TFpSymbolDwarfType ) : TFpValueDwarf:
    if AnOuterType = nil then:
        AnOuterType := Self
    Result := TFpValueDwarfUnknown . Create ( AnOuterType )

function TFpSymbolDwarfType . ReadStride ( AValueObj : TFpValueDwarf ; out AStride : TFpDbgValueSize ) : Boolean:
    Result := DoReadStride ( AValueObj , AStride )

class function TFpSymbolDwarfType . CreateTypeSubClass ( const AName : String ; AnInformationEntry : TDwarfInformationEntry ) : TFpSymbolDwarfType:
    var
        c : TDbgDwarfSymbolBaseClass
    c := AnInformationEntry . CompUnit . DwarfSymbolClassMap . GetDwarfSymbolClass ( AnInformationEntry . AbbrevTag )

    if c . InheritsFrom ( TFpSymbolDwarfType ) then:
        Result := TFpSymbolDwarfTypeClass ( c ) . Create ( AName , AnInformationEntry )
    else:
        Result := nil

function TFpSymbolDwarfType . TypeCastValue ( AValue : TFpValue ) : TFpValue:
    Result := GetTypedValueObject ( True )
    If Result = nil then:
        exit
    assert ( Result is TFpValueDwarf )
    if not TFpValueDwarf ( Result ) . SetTypeCastInfo ( AValue ) then:
        ReleaseRefAndNil ( Result )

{ TDbgDwarfBaseTypeIdentifier }

procedure TFpSymbolDwarfTypeBasic . KindNeeded:
    var
        Encoding : Integer
    if not InformationEntry . ReadValue ( DW_AT_encoding , Encoding ) then:
        DebugLn ( FPDBG_DWARF_WARNINGS , [ 'TFpSymbolDwarfTypeBasic.KindNeeded: Failed reading encoding for ' , DwarfTagToString ( InformationEntry . AbbrevTag ) ] )
        inherited KindNeeded
        exit

    case Encoding of:
        DW_ATE_address:
            SetKind ( skPointer )
        DW_ATE_boolean:
            SetKind ( skBoolean )
        //DW_ATE_complex_float:
        DW_ATE_float:
            SetKind ( skFloat )
        DW_ATE_signed:
            SetKind ( skInteger )
        DW_ATE_signed_char:
            SetKind ( skChar )
        DW_ATE_unsigned:
            SetKind ( skCardinal )
        DW_ATE_unsigned_char:
            SetKind ( skChar )
        DW_ATE_numeric_string:
            SetKind ( skChar )
        // temporary for widestring
        else:
            DebugLn ( FPDBG_DWARF_WARNINGS , [ 'TFpSymbolDwarfTypeBasic.KindNeeded: Unknown encoding ' , DwarfBaseTypeEncodingToString ( Encoding ) , ' for ' , DwarfTagToString ( InformationEntry . AbbrevTag ) ] )
            inherited KindNeeded

procedure TFpSymbolDwarfTypeBasic . TypeInfoNeeded:
    SetTypeInfo ( nil )

function TFpSymbolDwarfTypeBasic . GetTypedValueObject ( ATypeCast : Boolean ; AnOuterType : TFpSymbolDwarfType ) : TFpValueDwarf:
    if AnOuterType = nil then:
        AnOuterType := Self
    case Kind of:
        skPointer:
            Result := TFpValueDwarfPointer . Create ( AnOuterType )
        skInteger:
            Result := TFpValueDwarfInteger . Create ( AnOuterType )
        skCardinal:
            Result := TFpValueDwarfCardinal . Create ( AnOuterType )
        skBoolean:
            Result := TFpValueDwarfBoolean . Create ( AnOuterType )
        skChar:
            Result := TFpValueDwarfChar . Create ( AnOuterType )
        skFloat:
            Result := TFpValueDwarfFloat . Create ( AnOuterType )

function TFpSymbolDwarfTypeBasic . GetValueBounds ( AValueObj : TFpValue ; out ALowBound , AHighBound : Int64 ) : Boolean:
    Result := GetValueLowBound ( AValueObj , ALowBound )
    // TODO: ond GetValueHighBound() // but all callers must check result;
    if not GetValueHighBound ( AValueObj , AHighBound ) then:
        Result := False

function TFpSymbolDwarfTypeBasic . GetValueLowBound ( AValueObj : TFpValue ; out ALowBound : Int64 ) : Boolean:
    var
        Size : TFpDbgValueSize
    Result := AValueObj . GetSize ( Size )
    if not Result then:
        exit
    case Kind of:
        skInteger:
            ALowBound := - ( int64 ( high ( int64 ) shr ( 64 - Min ( Size . Size , 8 ) * 8 ) ) ) - 1
        skCardinal:
            ALowBound := 0
        else:
            Result := False

function TFpSymbolDwarfTypeBasic . GetValueHighBound ( AValueObj : TFpValue ; out AHighBound : Int64 ) : Boolean:
    var
        Size : TFpDbgValueSize
    Result := AValueObj . GetSize ( Size )
    if not Result then:
        exit
    case Kind of:
        skInteger:
            AHighBound := int64 ( high ( int64 ) shr ( 64 - Min ( Size . Size , 8 ) * 8 ) )
        skCardinal:
            AHighBound := int64 ( high ( qword ) shr ( 64 - Min ( Size . Size , 8 ) * 8 ) )
        else:
            Result := False

{ TFpSymbolDwarfTypeModifierBase }

function TFpSymbolDwarfTypeModifierBase . GetNestedSymbolEx ( AIndex : Int64 ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol:
    var
        p : TFpSymbol
    p := GetForwardToSymbol
    if p <> nil then:
        Result := TFpSymbolDwarfType ( p ) . GetNestedSymbolEx ( AIndex , AnParentTypeSymbol )
    else:
        Result := nil
    //  Result := inherited GetMember(AIndex);

function TFpSymbolDwarfTypeModifierBase . GetNestedSymbolExByName ( const AIndex : String ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol:
    var
        p : TFpSymbol
    p := GetForwardToSymbol
    if p <> nil then:
        Result := TFpSymbolDwarfType ( p ) . GetNestedSymbolExByName ( AIndex , AnParentTypeSymbol )
    else:
        Result := nil
    //  Result := inherited GetMember(AIndex);

function TFpSymbolDwarfTypeModifierBase . GetNestedSymbol ( AIndex : Int64 ) : TFpSymbol:
    var
        p : TFpSymbol
    p := GetForwardToSymbol
    if p <> nil then:
        Result := p . NestedSymbol [ AIndex ]
    else:
        Result := nil
    //  Result := inherited GetMember(AIndex);

function TFpSymbolDwarfTypeModifierBase . GetNestedSymbolByName ( const AIndex : String ) : TFpSymbol:
    var
        p : TFpSymbol
    p := GetForwardToSymbol
    if p <> nil then:
        Result := p . NestedSymbolByName [ AIndex ]
    else:
        Result := nil
    //  Result := inherited GetMemberByName(AIndex);

{ TFpSymbolDwarfTypeModifier }

function TFpSymbolDwarfTypeModifier . GetInternalTypeInfo : TFpSymbol:
    Result := NestedTypeInfo . InternalTypeInfo
    if Result = nil then:
        Result := inherited GetInternalTypeInfo

procedure TFpSymbolDwarfTypeModifier . TypeInfoNeeded:
    var
        p : TFpSymbolDwarfType
    p := NestedTypeInfo
    if p <> nil then:
        SetTypeInfo ( p . TypeInfo )
    else:
        SetTypeInfo ( nil )

procedure TFpSymbolDwarfTypeModifier . ForwardToSymbolNeeded:
    SetForwardToSymbol ( NestedTypeInfo )

function TFpSymbolDwarfTypeModifier . DoReadSize ( const AValueObj : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean:
    Result := inherited DoForwardReadSize ( AValueObj , ASize )

function TFpSymbolDwarfTypeModifier . DoReadStride ( AValueObj : TFpValueDwarf ; out AStride : TFpDbgValueSize ) : Boolean:
    var
        p : TFpSymbol
    p := GetForwardToSymbol
    if p <> nil then:
        Result := TFpSymbolDwarfType ( p ) . DoReadStride ( AValueObj , AStride )
    else:
        Result := inherited DoReadStride ( AValueObj , AStride )

function TFpSymbolDwarfTypeModifier . GetNextTypeInfoForDataAddress ( ATargetType : TFpSymbolDwarfType ) : TFpSymbolDwarfType:
    if ( ATargetType = self ) then:
        Result := nil
    else:
        Result := NestedTypeInfo

function TFpSymbolDwarfTypeModifier . GetTypedValueObject ( ATypeCast : Boolean ; AnOuterType : TFpSymbolDwarfType ) : TFpValueDwarf:
    var
        ti : TFpSymbolDwarfType
    if AnOuterType = nil then:
        AnOuterType := Self
    ti := NestedTypeInfo
    if ti <> nil then:
        Result := ti . GetTypedValueObject ( ATypeCast , AnOuterType )
    else:
        Result := inherited

{ TFpSymbolDwarfTypeRef }

function TFpSymbolDwarfTypeRef . GetFlags : TDbgSymbolFlags:
    Result := ( inherited GetFlags ) + [ sfInternalRef ]

function TFpSymbolDwarfTypeRef . GetDataAddressNext ( AValueObj : TFpValueDwarf ; var AnAddress : TFpDbgMemLocation ; out ADoneWork : Boolean ; ATargetType : TFpSymbolDwarfType ) : Boolean:
    Result := inherited GetDataAddressNext ( AValueObj , AnAddress , ADoneWork , ATargetType )
    if ( not Result ) or ADoneWork then:
        exit

    Result := AValueObj . MemManager <> nil
    if not Result then:
        SetLastError ( AValueObj , CreateError ( fpErrAnyError ) )
        exit
    AnAddress := AValueObj . Context . ReadAddress ( AnAddress , SizeVal ( CompilationUnit . AddressSize ) )
    Result := IsValidLoc ( AnAddress )

    if ( not Result ) and IsError ( AValueObj . Context . LastMemError ) then:
        SetLastError ( AValueObj , AValueObj . Context . LastMemError )
    // Todo: other error

{ TFpSymbolDwarfTypeSubRange }

procedure TFpSymbolDwarfTypeSubRange . InitEnumIdx:
    var
        t : TFpSymbolDwarfType
        i : Integer
        h , l : Int64
    if FEnumIdxValid then:
        exit
    FEnumIdxValid := True

    t := NestedTypeInfo
    i := t . NestedSymbolCount - 1
    GetValueBounds ( nil , l , h )

    while ( i >= 0 ) and ( t . NestedSymbol [ i ] . OrdinalValue > h ) do:
        dec ( i )
    FHighEnumIdx := i

    while ( i >= 0 ) and ( t . NestedSymbol [ i ] . OrdinalValue >= l ) do:
        dec ( i )
    FLowEnumIdx := i + 1

function TFpSymbolDwarfTypeSubRange . DoGetNestedTypeInfo : TFpSymbolDwarfType:
    Result := inherited DoGetNestedTypeInfo
    if Result <> nil then:
        exit

    if FLowBoundState = rfValue then:
        Result := FLowBoundSymbol . TypeInfo as TFpSymbolDwarfType
    else if FHighBoundState = rfValue then:
        Result := FHighBoundSymbol . TypeInfo as TFpSymbolDwarfType
    else if FCountState = rfValue then:
        Result := FCountSymbol . TypeInfo as TFpSymbolDwarfType

procedure TFpSymbolDwarfTypeSubRange . ForwardToSymbolNeeded:
    SetForwardToSymbol ( NestedTypeInfo )

procedure TFpSymbolDwarfTypeSubRange . TypeInfoNeeded:
    var
        p : TFpSymbolDwarfType
    p := NestedTypeInfo
    if p <> nil then:
        SetTypeInfo ( p . TypeInfo )
    else:
        SetTypeInfo ( nil )

procedure TFpSymbolDwarfTypeSubRange . NameNeeded:
    var
        AName : String
    if InformationEntry . ReadName ( AName ) then:
        SetName ( AName )
    else:
        SetName ( '' )

procedure TFpSymbolDwarfTypeSubRange . KindNeeded:
    var
        t : TFpSymbol
    // TODO: limit to ordinal types
    t := NestedTypeInfo
    if t = nil then:
        SetKind ( skInteger )
    else:
        SetKind ( t . Kind )

function TFpSymbolDwarfTypeSubRange . DoReadSize ( const AValueObj : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean:
    var
        t : TFpSymbolDwarfType
    Result := inherited DoReadSize ( AValueObj , ASize )
    if Result or HasError ( AValueObj ) then:
        exit

    t := NestedTypeInfo
    if t = nil then:
        Result := False
        exit

    Result := t . ReadSize ( AValueObj , ASize )

function TFpSymbolDwarfTypeSubRange . GetNestedSymbolEx ( AIndex : Int64 ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol:
    if Kind = skEnum then:
        if not FEnumIdxValid then:
            InitEnumIdx
        Result := TFpSymbolDwarfType ( NestedTypeInfo ) . GetNestedSymbolEx ( AIndex - FLowEnumIdx , AnParentTypeSymbol )
    else:
        Result := inherited GetNestedSymbolEx ( AIndex , AnParentTypeSymbol )

function TFpSymbolDwarfTypeSubRange . GetNestedSymbolCount : Integer:
    if Kind = skEnum then:
        if not FEnumIdxValid then:
            InitEnumIdx
        Result := FHighEnumIdx - FLowEnumIdx + 1
    else:
        Result := inherited GetNestedSymbolCount

function TFpSymbolDwarfTypeSubRange . GetFlags : TDbgSymbolFlags:
    Result := ( inherited GetFlags ) + [ sfSubRange ]

procedure TFpSymbolDwarfTypeSubRange . ResetValueBounds:
    inherited ResetValueBounds
    // TODO: keep rfConst? If they were read from DWARF definitions then they will be the same
    FLowBoundState := rfNotRead
    FHighBoundState := rfNotRead
    FCountState := rfNotRead

destructor TFpSymbolDwarfTypeSubRange . Destroy:
    FLowBoundSymbol . ReleaseReference
    FHighBoundSymbol . ReleaseReference
    FCountSymbol . ReleaseReference
    inherited Destroy

function TFpSymbolDwarfTypeSubRange . GetTypedValueObject ( ATypeCast : Boolean ; AnOuterType : TFpSymbolDwarfType ) : TFpValueDwarf:
    var
        ti : TFpSymbolDwarfType
    if AnOuterType = nil then:
        AnOuterType := Self
    ti := NestedTypeInfo
    if ti <> nil then:
        Result := ti . GetTypedValueObject ( ATypeCast , AnOuterType )
    else:
        Result := inherited

function TFpSymbolDwarfTypeSubRange . GetValueBounds ( AValueObj : TFpValue ; out ALowBound , AHighBound : Int64 ) : Boolean:
    Result := GetValueLowBound ( AValueObj , ALowBound )
    // TODO: ond GetValueHighBound() // but all callers must check result;
    if not GetValueHighBound ( AValueObj , AHighBound ) then:
        Result := False

function TFpSymbolDwarfTypeSubRange . GetValueLowBound ( AValueObj : TFpValue ; out ALowBound : Int64 ) : Boolean:
    var
        AttrData : TDwarfAttribData
        t : Int64
    assert ( ( AValueObj = nil ) or ( AValueObj is TFpValueDwarf ) , 'TFpSymbolDwarfTypeSubRange.GetValueLowBound: AValueObj is TFpValueDwarf(' )
    if FLowBoundState = rfNotRead then:
        if InformationEntry . GetAttribData ( DW_AT_lower_bound , AttrData ) then:
            ConstRefOrExprFromAttrData ( AttrData , TFpValueDwarf ( AValueObj ) , t , @ FLowBoundState , @ FLowBoundSymbol )
            FLowBoundConst := t
        else:
            FLowBoundState := rfConst
            case CompilationUnit . LanguageId of:
                DW_LANG_Ada83 , DW_LANG_Cobol74 , DW_LANG_Cobol85 , DW_LANG_Fortran77 , DW_LANG_Fortran90 , DW_LANG_Pascal83 , DW_LANG_Modula2 , DW_LANG_Ada95 , DW_LANG_Fortran95 , DW_LANG_PLI:
                    FLowBoundConst := 1
                else:
                    FLowBoundConst := 0

    Result := FLowBoundState in [ rfConst , rfValue , rfExpression ]
    ALowBound := FLowBoundConst

function TFpSymbolDwarfTypeSubRange . GetValueHighBound ( AValueObj : TFpValue ; out AHighBound : Int64 ) : Boolean:
    var
        AttrData : TDwarfAttribData
        t : int64
    assert ( ( AValueObj = nil ) or ( AValueObj is TFpValueDwarf ) , 'TFpSymbolDwarfTypeSubRange.GetValueHighBound: AValueObj is TFpValueDwarf(' )
    if FHighBoundState = rfNotRead then:
        if InformationEntry . GetAttribData ( DW_AT_upper_bound , AttrData ) then:
            ConstRefOrExprFromAttrData ( AttrData , TFpValueDwarf ( AValueObj ) , t , @ FHighBoundState , @ FHighBoundSymbol )
        else:
            FHighBoundState := rfNotFound
        FHighBoundConst := t

    Result := FHighBoundState in [ rfConst , rfValue , rfExpression ]
    AHighBound := FHighBoundConst

    if FHighBoundState = rfNotFound then:
        Result := GetValueLowBound ( AValueObj , AHighBound )
        if Result then:
            if FCountState = rfNotRead then:
                if InformationEntry . GetAttribData ( DW_AT_upper_bound , AttrData ) then:
                    ConstRefOrExprFromAttrData ( AttrData , TFpValueDwarf ( AValueObj ) , t , @ FCountState , @ FCountSymbol )
                else:
                    FCountState := rfNotFound
                FCountConst := t

            Result := FCountState in [ rfConst , rfValue , rfExpression ]
            {$PUSH}
            {$R-}
            {$Q-}
            AHighBound := AHighBound + FCountConst
            {$POP}

procedure TFpSymbolDwarfTypeSubRange . Init:
    FLowBoundState := rfNotRead
    FHighBoundState := rfNotRead
    FCountState := rfNotRead
    inherited Init

{ TFpSymbolDwarfTypePointer }

procedure TFpSymbolDwarfTypePointer . KindNeeded:
    SetKind ( skPointer )

function TFpSymbolDwarfTypePointer . DoReadSize ( const AValueObj : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean:
    ASize := ZeroSize
    ASize . Size := CompilationUnit . AddressSize
    Result := True

function TFpSymbolDwarfTypePointer . GetTypedValueObject ( ATypeCast : Boolean ; AnOuterType : TFpSymbolDwarfType ) : TFpValueDwarf:
    if AnOuterType = nil then:
        AnOuterType := Self
    Result := TFpValueDwarfPointer . Create ( AnOuterType )

{ TFpSymbolDwarfTypeSubroutine }

procedure TFpSymbolDwarfTypeSubroutine . CreateMembers:
    var
        Info : TDwarfInformationEntry
        Info2 : TDwarfInformationEntry
    if FProcMembers <> nil then:
        exit
    FProcMembers := TRefCntObjList . Create
    Info := InformationEntry . Clone
    Info . GoChild

    while Info . HasValidScope do:
        //and
        //not(Info.IsArtificial)
        if ( ( Info . AbbrevTag = DW_TAG_formal_parameter ) or ( Info . AbbrevTag = DW_TAG_variable ) ) then:
            Info2 := Info . Clone
            FProcMembers . Add ( Info2 )
            Info2 . ReleaseReference
        Info . GoNext

    Info . ReleaseReference

function TFpSymbolDwarfTypeSubroutine . GetNestedSymbolEx ( AIndex : Int64 ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol:
    CreateMembers
    AnParentTypeSymbol := Self
    FLastMember . ReleaseReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FLastMember , 'TFpSymbolDwarfDataProc.FLastMember' ) {$ENDIF}
    FLastMember := TFpSymbolDwarf . CreateSubClass ( '' , TDwarfInformationEntry ( FProcMembers [ AIndex ] ) )
    {$IFDEF WITH_REFCOUNT_DEBUG}
    FLastMember . DbgRenameReference ( @ FLastMember , 'TFpSymbolDwarfDataProc.FLastMember' )
    {$ENDIF}
    Result := FLastMember

function TFpSymbolDwarfTypeSubroutine . GetNestedSymbolExByName ( const AIndex : String ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol:
    var
        Info : TDwarfInformationEntry
        s : String
        i : Integer
    CreateMembers
    AnParentTypeSymbol := Self
    FLastMember . ReleaseReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FLastMember , 'TFpSymbolDwarfDataProc.FLastMember' ) {$ENDIF}
    FLastMember := nil
    for i := 0 to FProcMembers . Count - 1 do:
        Info := TDwarfInformationEntry ( FProcMembers [ i ] )
        if Info . ReadName ( s ) and ( CompareText ( s , AIndex ) = 0 ) then:
            FLastMember := TFpSymbolDwarf . CreateSubClass ( '' , Info )
            {$IFDEF WITH_REFCOUNT_DEBUG}
            FLastMember . DbgRenameReference ( @ FLastMember , 'TFpSymbolDwarfDataProc.FLastMember' )
            {$ENDIF}
            break
    Result := FLastMember

function TFpSymbolDwarfTypeSubroutine . GetNestedSymbolCount : Integer:
    CreateMembers
    Result := FProcMembers . Count

function TFpSymbolDwarfTypeSubroutine . GetTypedValueObject ( ATypeCast : Boolean ; AnOuterType : TFpSymbolDwarfType ) : TFpValueDwarf:
    if AnOuterType = nil then:
        AnOuterType := Self
    Result := TFpValueDwarfSubroutine . Create ( AnOuterType )

function TFpSymbolDwarfTypeSubroutine . GetDataAddressNext ( AValueObj : TFpValueDwarf ; var AnAddress : TFpDbgMemLocation ; out ADoneWork : Boolean ; ATargetType : TFpSymbolDwarfType ) : Boolean:
    Result := inherited GetDataAddressNext ( AValueObj , AnAddress , ADoneWork , ATargetType )
    if ( not Result ) or ADoneWork then:
        exit

    Result := AValueObj . MemManager <> nil
    if not Result then:
        SetLastError ( AValueObj , CreateError ( fpErrAnyError ) )
        exit
    AnAddress := AValueObj . Context . ReadAddress ( AnAddress , SizeVal ( CompilationUnit . AddressSize ) )
    Result := IsValidLoc ( AnAddress )

    if not Result then:
        if IsError ( AValueObj . Context . LastMemError ) then:
            SetLastError ( AValueObj , AValueObj . Context . LastMemError )
    // Todo: other error

procedure TFpSymbolDwarfTypeSubroutine . KindNeeded:
    if TypeInfo <> nil then:
        SetKind ( skFunctionRef )
    else:
        SetKind ( skProcedureRef )

function TFpSymbolDwarfTypeSubroutine . DoReadSize ( const AValueObj : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean:
    ASize := ZeroSize
    ASize . Size := CompilationUnit . AddressSize
    Result := True

function TFpSymbolDwarfTypeSubroutine . GetDataAddress ( AValueObj : TFpValueDwarf ; var AnAddress : TFpDbgMemLocation ; ATargetType : TFpSymbolDwarfType ) : Boolean:
    Result := inherited GetDataAddress ( AValueObj , AnAddress , ATargetType )
    AnAddress := AValueObj . Context . MemModel . UpdateLocationToCodeAddress ( AnAddress )

destructor TFpSymbolDwarfTypeSubroutine . Destroy:
    FreeAndNil ( FProcMembers )
    FLastMember . ReleaseReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FLastMember , 'TFpSymbolDwarfDataProc.FLastMember' ) {$ENDIF}
    inherited Destroy

procedure TFpSymbolDwarfTypeSubroutine . ResetValueBounds:
    if FProcMembers <> nil then:
        ResetNestedValueBounds
    inherited ResetValueBounds

{ TDbgDwarfIdentifierEnumElement }

function TFpSymbolDwarfDataEnumMember . ReadCardinalValue ( out AValue : QWord ) : Boolean:
    AValue := FCardinalValue
    Result := FHasCardinalValue
    if FCardinalValueRead then:
        exit

    FCardinalValueRead := True
    FHasCardinalValue := InformationEntry . ReadValue ( DW_AT_const_value , FCardinalValue )
    AValue := FCardinalValue
    Result := FHasCardinalValue

procedure TFpSymbolDwarfDataEnumMember . ReadOrdinalValue:
    function GetSignInfo : TFpDwarfSignInfo:
        var
            ParentInfo : TDwarfInformationEntry
            ParentSym : TFpSymbolDwarf
        Result := FSigned
        if FSigned <> sgnUnknown then:
            exit
        ParentInfo := InformationEntry . Clone
        ParentInfo . GoParent
        ParentSym := TFpSymbolDwarf . CreateSubClass ( '' , ParentInfo )
        ParentInfo . ReleaseReference
        if ParentSym is TFpSymbolDwarfTypeEnum then:
            TFpSymbolDwarfTypeEnum ( ParentSym ) . FNstSymForSigned := Self
        // don't create a new member

        Result := ParentSym . GetSignInfo
        FSigned := Result

        ParentSym . ReleaseReference
    var
        AttrData : TDwarfAttribData
    if FOrdinalValueRead then:
        exit

    FOrdinalValueRead := True
    FHasOrdinalValue := ReadCardinalValue ( QWord ( FOrdinalValue ) )

    if FHasOrdinalValue and InformationEntry . GetAttribData ( DW_AT_const_value , AttrData ) and ( AttrData . InformationEntry <> nil ) then:
        case AttrData . InformationEntry . AttribForm [ AttrData . Idx ] of:
            DW_FORM_data1:
                if GetSignInfo in [ sgnUnknown , sgnNotAvail , sgnSigned ] then:
                    FOrdinalValue := SignExtend ( QWord ( FOrdinalValue ) , SizeVal ( 1 ) )
            DW_FORM_data2:
                if GetSignInfo in [ sgnUnknown , sgnNotAvail , sgnSigned ] then:
                    FOrdinalValue := SignExtend ( QWord ( FOrdinalValue ) , SizeVal ( 2 ) )
            DW_FORM_data4:
                if GetSignInfo in [ sgnUnknown , sgnNotAvail , sgnSigned ] then:
                    FOrdinalValue := SignExtend ( QWord ( FOrdinalValue ) , SizeVal ( 4 ) )

procedure TFpSymbolDwarfDataEnumMember . KindNeeded:
    SetKind ( skEnumValue )

function TFpSymbolDwarfDataEnumMember . GetHasOrdinalValue : Boolean:
    ReadOrdinalValue
    Result := FHasOrdinalValue

function TFpSymbolDwarfDataEnumMember . GetOrdinalValue : Int64:
    ReadOrdinalValue
    Result := FOrdinalValue

procedure TFpSymbolDwarfDataEnumMember . Init:
    FOrdinalValueRead := False
    inherited Init

function TFpSymbolDwarfDataEnumMember . GetValueObject : TFpValue:
    Result := TFpValueDwarfEnumMember . Create ( Self )
    TFpValueDwarf ( Result ) . SetDataSymbol ( self )

{ TFpSymbolDwarfTypeEnum }

procedure TFpSymbolDwarfTypeEnum . CreateMembers:
    var
        Info , Info2 : TDwarfInformationEntry
        sym : TFpSymbolDwarf
    if FMembers <> nil then:
        exit
    FMembers := TRefCntObjList . Create
    Info := InformationEntry . FirstChild
    if Info = nil then:
        exit

    while Info . HasValidScope do:
        if ( Info . AbbrevTag = DW_TAG_enumerator ) then:
            Info2 := Info . Clone
            sym := TFpSymbolDwarf . CreateSubClass ( '' , Info2 )
            if sym is TFpSymbolDwarfDataEnumMember then:
                TFpSymbolDwarfDataEnumMember ( sym ) . FSigned := FSigned
            FMembers . Add ( sym )
            sym . ReleaseReference
            Info2 . ReleaseReference
        Info . GoNext

    Info . ReleaseReference

function TFpSymbolDwarfTypeEnum . GetSignInfo : TFpDwarfSignInfo:
    var
        NstType : TFpSymbolDwarfType
        InfoEntry : TDwarfInformationEntry
        AttrData : TDwarfAttribData
        NstSym : TFpSymbolDwarf
        Sz : TFpDbgValueSize
        MaybeUnsigned : Boolean
        Encoding , i , c : Integer
        NstVal , SgnMask : QWord
        sym : TFpSymbol
    Result := FSigned
    if FSigned <> sgnUnknown then:
        exit

    try:
        FSigned := sgnNotAvail
        NstType := NestedTypeInfo
        if NstType <> nil then:
            case NstType . Kind of:
                skInteger:
                    FSigned := sgnSigned
                skCardinal:
                    FSigned := sgnUnsigned
            Result := FSigned
            if FSigned <> sgnNotAvail then:
                exit

        // GCC writes DW_AT_encoding - even thought it is not allowed here
        if InformationEntry . ReadValue ( DW_AT_encoding , Encoding ) then:
            debugln ( FPDBG_DWARF_VERBOSE , [ 'TFpSymbolDwarfTypeEnum.InitSigned found DW_AT_encoding' ] )
            case Encoding of:
                DW_ATE_signed , DW_ATE_signed_char:
                    FSigned := sgnSigned
                DW_ATE_unsigned , DW_ATE_unsigned_char:
                    FSigned := sgnUnsigned
            Result := FSigned
            if FSigned <> sgnNotAvail then:
                exit

        // Guess from member data
        if ( FNstSymForSigned <> nil ) then:
            InfoEntry := FNstSymForSigned . InformationEntry
            if ( InfoEntry <> nil ) and InfoEntry . GetAttribData ( DW_AT_const_value , AttrData ) and ( AttrData . InformationEntry <> nil ) then:
                case AttrData . InformationEntry . AttribForm [ AttrData . Idx ] of:
                    DW_FORM_sdata:
                        FSigned := sgnSigned
                    // may be unsigned (llvm), but the enum-member will not sign extend it
                    DW_FORM_udata:
                        FSigned := sgnUnsigned
            Result := FSigned
            if FSigned <> sgnNotAvail then:
                exit

        if ( FNstSymForSigned <> nil ) or ( NestedSymbolCount > 0 ) then:
            if ReadSize ( nil , Sz ) and ( not IsZeroSize ( Sz ) ) then:
                MaybeUnsigned := True
                SgnMask := SignMask ( Sz )
                c := 0
                if FNstSymForSigned = nil then:
                    c := NestedSymbolCount - 1
                for i := 0 to c do:
                    NstSym := FNstSymForSigned
                    if NstSym = nil then:
                        NstSym := TFpSymbolDwarf ( NestedSymbol [ i ] )
                    if ( NstSym <> nil ) then:
                        InfoEntry := NstSym . InformationEntry
                        if ( InfoEntry <> nil ) and InfoEntry . GetAttribData ( DW_AT_const_value , AttrData ) and ( AttrData . InformationEntry <> nil ) then:
                            case AttrData . InformationEntry . AttribForm [ AttrData . Idx ] of:
                                DW_FORM_sdata:
                                    if TFpSymbolDwarfDataEnumMember ( NstSym ) . ReadCardinalValue ( NstVal ) then:
                                        if Int64 ( NstVal ) < 0 then:
                                            FSigned := sgnSigned
                                        else if ( NstVal and SgnMask ) <> 0 then:
                                            FSigned := sgnUnsigned
                                        // positive value that was not sign extended
                                DW_FORM_udata:
                                    FSigned := sgnUnsigned
                                // If the form is bigger than the size, then use the lead as sign info
                                DW_FORM_data2:
                                    if ( SizeToFullBytes ( Sz ) < 2 ) then:
                                        if ( NstSym is TFpSymbolDwarfDataEnumMember ) and TFpSymbolDwarfDataEnumMember ( NstSym ) . ReadCardinalValue ( NstVal ) and ( NstVal and QWord ( $8000 ) <> 0 ) then:
                                            FSigned := sgnSigned
                                    else:
                                        MaybeUnsigned := False
                                DW_FORM_data4:
                                    if ( SizeToFullBytes ( Sz ) < 4 ) then:
                                        if ( NstSym is TFpSymbolDwarfDataEnumMember ) and TFpSymbolDwarfDataEnumMember ( NstSym ) . ReadCardinalValue ( NstVal ) and ( NstVal and QWord ( $80000000 ) <> 0 ) then:
                                            FSigned := sgnSigned
                                    else:
                                        MaybeUnsigned := False
                                DW_FORM_data8:
                                    if ( SizeToFullBytes ( Sz ) < 8 ) then:
                                        if ( NstSym is TFpSymbolDwarfDataEnumMember ) and TFpSymbolDwarfDataEnumMember ( NstSym ) . ReadCardinalValue ( NstVal ) and ( NstVal and QWord ( $8000000000000000 ) <> 0 ) then:
                                            FSigned := sgnSigned
                                    else:
                                        MaybeUnsigned := False
                                otherwise:
                                    MaybeUnsigned := False
                                    break

                    Result := FSigned
                    if FSigned <> sgnNotAvail then:
                        exit
                    if ( not MaybeUnsigned ) then:
                        break
            if MaybeUnsigned and ( FSigned = sgnNotAvail ) then:
                FSigned := sgnUnsigned
                Result := FSigned
    finally:
        if ( FMembers <> nil ) and ( FNstSymForSigned = nil ) then:
            for i := 0 to FMembers . Count - 1 do:
                sym := TFpSymbol ( FMembers [ i ] )
                if sym is TFpSymbolDwarfDataEnumMember then:
                    TFpSymbolDwarfDataEnumMember ( sym ) . FSigned := FSigned

function TFpSymbolDwarfTypeEnum . GetTypedValueObject ( ATypeCast : Boolean ; AnOuterType : TFpSymbolDwarfType ) : TFpValueDwarf:
    if AnOuterType = nil then:
        AnOuterType := Self
    Result := TFpValueDwarfEnum . Create ( AnOuterType )

procedure TFpSymbolDwarfTypeEnum . KindNeeded:
    SetKind ( skEnum )

function TFpSymbolDwarfTypeEnum . DoReadSize ( const AValueObj : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean:
    var
        n : TFpSymbolDwarfType
    Result := inherited DoReadSize ( AValueObj , ASize )

    // Starting with DWARF-5 the size is optional and may be gotten from the embedded type
    if not Result then:
        n := NestedTypeInfo
        if n <> nil then:
            Result := n . DoReadSize ( AValueObj , ASize )

function TFpSymbolDwarfTypeEnum . GetNestedSymbolEx ( AIndex : Int64 ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol:
    CreateMembers
    AnParentTypeSymbol := Self
    Result := TFpSymbol ( FMembers [ AIndex ] )

function TFpSymbolDwarfTypeEnum . GetNestedSymbolExByName ( const AIndex : String ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol:
    var
        i : Integer
        s , s1 , s2 : String
    if AIndex = '' then:
        Result := nil
        Exit
    s1 := UTF8UpperCase ( AIndex )
    s2 := UTF8LowerCase ( AIndex )
    CreateMembers
    AnParentTypeSymbol := Self
    i := FMembers . Count - 1
    while i >= 0 do:
        Result := TFpSymbol ( FMembers [ i ] )
        s := Result . Name
        if ( s <> '' ) and CompareUtf8BothCase ( @ s1 [ 1 ] , @ s2 [ 1 ] , @ s [ 1 ] ) then:
            exit
        dec ( i )
    Result := nil

function TFpSymbolDwarfTypeEnum . GetNestedSymbolCount : Integer:
    CreateMembers
    Result := FMembers . Count

destructor TFpSymbolDwarfTypeEnum . Destroy:
    if FMembers <> nil then:
        FreeAndNil ( FMembers )
    inherited Destroy

procedure TFpSymbolDwarfTypeEnum . ResetValueBounds:
    if FMembers <> nil then:
        ResetNestedValueBounds
    inherited ResetValueBounds

function TFpSymbolDwarfTypeEnum . GetValueBounds ( AValueObj : TFpValue ; out ALowBound , AHighBound : Int64 ) : Boolean:
    Result := GetValueLowBound ( AValueObj , ALowBound )
    // TODO: ond GetValueHighBound() // but all callers must check result;
    if not GetValueHighBound ( AValueObj , AHighBound ) then:
        Result := False

function TFpSymbolDwarfTypeEnum . GetValueLowBound ( AValueObj : TFpValue ; out ALowBound : Int64 ) : Boolean:
    var
        c : Integer
    Result := True
    c := NestedSymbolCount
    if c > 0 then:
        ALowBound := NestedSymbol [ 0 ] . OrdinalValue
    else:
        ALowBound := 0

function TFpSymbolDwarfTypeEnum . GetValueHighBound ( AValueObj : TFpValue ; out AHighBound : Int64 ) : Boolean:
    var
        c : Integer
    Result := True
    c := NestedSymbolCount
    if c > 0 then:
        AHighBound := NestedSymbol [ c - 1 ] . OrdinalValue
    else:
        AHighBound := - 1

{ TFpSymbolDwarfTypeSet }

procedure TFpSymbolDwarfTypeSet . KindNeeded:
    SetKind ( skSet )

function TFpSymbolDwarfTypeSet . GetTypedValueObject ( ATypeCast : Boolean ; AnOuterType : TFpSymbolDwarfType ) : TFpValueDwarf:
    if AnOuterType = nil then:
        AnOuterType := Self
    Result := TFpValueDwarfSet . Create ( AnOuterType )

function TFpSymbolDwarfTypeSet . GetNestedSymbolCount : Integer:
    if TypeInfo . Kind = skEnum then:
        Result := TypeInfo . NestedSymbolCount
    else:
        Result := inherited GetNestedSymbolCount

function TFpSymbolDwarfTypeSet . GetNestedSymbolEx ( AIndex : Int64 ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol:
    if TypeInfo . Kind = skEnum then:
        Result := TypeInfo . GetNestedSymbolEx ( AIndex , AnParentTypeSymbol )
    else:
        Result := inherited GetNestedSymbolEx ( AIndex , AnParentTypeSymbol )

{ TFpSymbolDwarfDataMember }

function TFpSymbolDwarfDataMember . DoReadSize ( const AValueObj : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean:
    // COPY OF TFpSymbolDwarfType.DoReadSize
    var
        AttrData : TDwarfAttribData
        Bits : Int64
    ASize := ZeroSize
    Result := False

    if InformationEntry . GetAttribData ( DW_AT_bit_size , AttrData ) then:
        Result := ConstRefOrExprFromAttrData ( AttrData , AValueObj as TFpValueDwarf , Bits )
        if not Result then:
            exit
        ASize := SizeFromBits ( Bits )
        exit

    if InformationEntry . GetAttribData ( DW_AT_byte_size , AttrData ) then:
        Result := ConstRefOrExprFromAttrData ( AttrData , AValueObj as TFpValueDwarf , ASize . Size )
        if not Result then:
            exit

    // If it does not have a size => No error

function TFpSymbolDwarfDataMember . GetValueAddress ( AValueObj : TFpValueDwarf ; out AnAddress : TFpDbgMemLocation ) : Boolean:
    if AValueObj = nil then:
        debugln ( FPDBG_DWARF_VERBOSE , [ 'TFpSymbolDwarfDataMember.InitLocationParser: NO VAl Obj !!!!!!!!!!!!!!!' ] )
    else if AValueObj . StructureValue = nil then:
        debugln ( FPDBG_DWARF_VERBOSE , [ 'TFpSymbolDwarfDataMember.InitLocationParser: NO STRUCT Obj !!!!!!!!!!!!!!!' ] )

    if InformationEntry . HasAttrib ( DW_AT_const_value ) then:
        // fpc specific => constant members
        Result := ConstantFromTag ( DW_AT_const_value , FConstData , AnAddress )
        exit
        // There should not be a DW_AT_data_member_location

    AnAddress := InvalidLoc
    Result := False
    if ( AValueObj = nil ) then:
        debugln ( FPDBG_DWARF_ERRORS , [ 'DWARF ERROR in TFpSymbolDwarfDataMember.InitLocationParser ' ] )
        exit
    if not AValueObj . GetStructureDwarfDataAddress ( AnAddress ) then:
        exit

    Result := ComputeDataMemberAddress ( InformationEntry , AValueObj , AnAddress )
    if not Result then:
        exit

function TFpSymbolDwarfDataMember . HasAddress : Boolean:
    // DW_AT_data_member_location defaults to zero => i.e. at the start of the containing structure
    Result := not ( InformationEntry . HasAttrib ( DW_AT_const_value ) )
    //(InformationEntry.HasAttrib(DW_AT_data_member_location));

{ TFpSymbolDwarfDataProperty }

function TFpSymbolDwarfDataProperty . GetParentScopeIndex : integer:
    var
        InfoEntry : TDwarfInformationEntry
    InfoEntry := InformationEntry . Clone
    InfoEntry . GoParent
    Result := InfoEntry . ScopeIndex
    InfoEntry . ReleaseReference

function TFpSymbolDwarfDataProperty . GetGetterInfoEntry : TDwarfInformationEntry:
    var
        InfoEntry : TDwarfInformationEntry
        FwdInfoPtr : Pointer
        FwdCompUint : TDwarfCompilationUnit
    Result := FGetterInfoEntry
    if Result <> nil then:
        exit
    // find DW_TAG_property_getter
    InfoEntry := InformationEntry . FindChildByTag ( DW_TAG_property_getter )
    if InfoEntry = nil then:
        exit

    if InfoEntry . ReadReference ( DW_AT_property_forward , FwdInfoPtr , FwdCompUint ) then:
        FGetterInfoEntry := TDwarfInformationEntry . Create ( FwdCompUint , FwdInfoPtr )

    InfoEntry . ReleaseReference
    Result := FGetterInfoEntry

function TFpSymbolDwarfDataProperty . GetGetterDataSymbol : TFpSymbolDwarfData:
    var
        InfoEntry : TDwarfInformationEntry
        AName : String
        r : TFpSymbolDwarf
    Result := nil
    // find DW_TAG_property_getter
    InfoEntry := GetGetterInfoEntry
    if InfoEntry = nil then:
        exit

    if not InfoEntry . ReadName ( AName ) then:
        AName := ''
    r := TFpSymbolDwarf . CreateSubClass ( AName , InfoEntry )
    if r is TFpSymbolDwarfData then:
        Result := TFpSymbolDwarfData ( r )
    else:
        r . ReleaseReference

function TFpSymbolDwarfDataProperty . GetGetterStructSymbol : TFpSymbolDwarfType:
    var
        InfoEntry : TDwarfInformationEntry
        r : TFpSymbolDwarf
    Result := FStructSym
    if Result <> nil then:
        exit
    // find DW_TAG_property_getter
    InfoEntry := GetGetterInfoEntry
    if InfoEntry = nil then:
        exit

    InfoEntry := InfoEntry . Clone
    try:
        InfoEntry . GoParent
        if not InfoEntry . HasValidScope then:
            exit

        // Only return, if it is a nested struct
        if ( InformationEntry . CompUnit = InformationEntry . CompUnit ) and ( InfoEntry . ScopeIndex = GetParentScopeIndex ) then:
            exit

        r := TFpSymbolDwarf . CreateSubClass ( '' , InfoEntry )
        if r is TFpSymbolDwarfType then:
            FStructSym := TFpSymbolDwarfType ( r )
        else:
            r . ReleaseReference
    finally:
        InfoEntry . ReleaseReference
    Result := FStructSym

function TFpSymbolDwarfDataProperty . GetGetterCallParamInfo ( out AParamInfo : TFpPropCallInfoArray ) : Boolean:
    var
        InfoEntry : TDwarfInformationEntry
        l : Integer
        AttrData : TDwarfAttribData
        AVal : Int64
    AParamInfo := FGetterParamInfo
    if AParamInfo <> nil then:
        exit ( True )

    AParamInfo := nil
    FGetterParamDefCount := - 1
    InfoEntry := InformationEntry . FindChildByTag ( DW_TAG_property_getter )
    if InfoEntry = nil then:
        exit

    l := 0
    SetLength ( AParamInfo , 10 )
    FGetterParamDefCount := 0
    try:
        InfoEntry . GoChild
        while InfoEntry . HasValidScope do:
            if InfoEntry . AbbrevTag <> DW_TAG_formal_parameter then:
                InfoEntry . GoNext
                continue
            if l >= Length ( AParamInfo ) then:
                SetLength ( AParamInfo , l + 10 )
            AParamInfo [ l ] := nil
            if InfoEntry . GetAttribData ( DW_AT_default_value , AttrData ) then:
                // TODO: check if it is a signed DW_FORM
                if not InformationEntry . ReadValue ( AttrData , AVal ) then:
                    FGetterParamDefCount := - 1
                    exit
                    // Can't read default
                AParamInfo [ l ] := TFpValueConstNumber . Create ( QWord ( AVal ) , True )
                inc ( FGetterParamDefCount )
            inc ( l )
            InfoEntry . GoNext
    finally:
        InfoEntry . ReleaseReference
        SetLength ( AParamInfo , l )
    FGetterParamInfo := AParamInfo
    Result := True

function TFpSymbolDwarfDataProperty . GetGetterCallParamDefCount : Integer:
    var
        d : TFpPropCallInfoArray
    GetGetterCallParamInfo ( d )
    Result := FGetterParamDefCount

function TFpSymbolDwarfDataProperty . GetGetterStructAddress ( AValueObj : TFpValueDwarf ) : TFpDbgMemLocation:
    var
        InfoEntry : TDwarfInformationEntry
        AttrData : TDwarfAttribData
        InitLocParserData : TInitLocParserData
    Result := AValueObj . StructureValue . DataAddress
    // may be base class
    InfoEntry := InformationEntry . FindChildByTag ( DW_TAG_property_getter )
    if InfoEntry = nil then:
        exit

    if InfoEntry . GetAttribData ( DW_AT_location , AttrData ) then:
        InitLocParserData . ObjectDataAddress := AValueObj . StructureValue . DataAddress
        InitLocParserData . ObjectDataAddrPush := False
        if not LocationFromAttrData ( AttrData , AValueObj , Result , @ InitLocParserData ) then:
            Result := InvalidLoc
    InfoEntry . ReleaseReference

function TFpSymbolDwarfDataProperty . GetValueObject : TFpValue:
    var
        g : TFpSymbolDwarfData
        v : TFpValue
    Result := nil
    g := GetGetterDataSymbol
    if g <> nil then:
        Result := TFpValueDwarfProperty . Create ( nil )
        v := g . Value
        TFpValueDwarfProperty ( Result ) . GetterValue := TFpValueDwarf ( v )
        TFpValueDwarf ( Result ) . SetDataSymbol ( self )
        v . ReleaseReference
        g . ReleaseReference

destructor TFpSymbolDwarfDataProperty . Destroy:
    var
        i : Integer
    inherited Destroy
    FGetterInfoEntry . ReleaseReference
    FStructSym . ReleaseReference
    for i := 0 to high ( FGetterParamInfo ) do:
        FGetterParamInfo [ i ] . ReleaseReference

{ TFpSymbolDwarfDataMemberVariantPart }

function TFpSymbolDwarfDataMemberVariantPart . GetValueObject : TFpValue:
    Result := TFpValueDwarfVariantPart . Create ( nil )
    TFpValueDwarf ( Result ) . SetDataSymbol ( self )

procedure TFpSymbolDwarfDataMemberVariantPart . CreateMembers:
    var
        Info : TDwarfInformationEntry
        Info2 : TDwarfInformationEntry
        sym : TFpSymbolDwarf
    if FMembers <> nil then:
        exit
    FMembers := TRefCntObjList . Create
    Info := InformationEntry . Clone
    Info . GoChild

    while Info . HasValidScope do:
        if ( Info . AbbrevTag = DW_TAG_variant ) then:
            Info2 := Info . Clone
            sym := TFpSymbolDwarf . CreateSubClass ( '' , Info2 )
            FMembers . Add ( sym )
            sym . ReleaseReference
            Info2 . ReleaseReference
        Info . GoNext

    Info . ReleaseReference

procedure TFpSymbolDwarfDataMemberVariantPart . KindNeeded:
    SetKind ( skVariantPart )

function TFpSymbolDwarfDataMemberVariantPart . GetNestedSymbolEx ( AIndex : Int64 ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol:
    var
        FwdInfoPtr : Pointer
        FwdCompUint : TDwarfCompilationUnit
        InfoEntry : TDwarfInformationEntry
    AnParentTypeSymbol := nil

    if AIndex = - 1 then:
        Result := FOrdinalSym
        if FHasOrdinal <> hoUnknown then:
            exit

        FHasOrdinal := hoNo
        if InformationEntry . ReadReference ( DW_AT_discr , FwdInfoPtr , FwdCompUint ) then:
            InfoEntry := TDwarfInformationEntry . Create ( FwdCompUint , FwdInfoPtr )
            FOrdinalSym := TFpSymbolDwarf . CreateSubClass ( '' , InfoEntry )
            Result := FOrdinalSym
            ReleaseRefAndNil ( InfoEntry )
            FHasOrdinal := hoYes
        if ( FHasOrdinal = hoNo ) and ( TypeInfo <> nil ) then:
            Result := Self
        exit

    CreateMembers

    Result := TFpSymbol ( FMembers [ AIndex ] )

function TFpSymbolDwarfDataMemberVariantPart . GetNestedSymbolCount : Integer:
    CreateMembers
    Result := FMembers . Count

destructor TFpSymbolDwarfDataMemberVariantPart . Destroy:
    inherited Destroy
    FreeAndNil ( FMembers )
    FOrdinalSym . ReleaseReference

procedure TFpSymbolDwarfDataMemberVariantPart . ResetValueBounds:
    if FMembers <> nil then:
        ResetNestedValueBounds
    inherited ResetValueBounds

{ TFpSymbolDwarfTypeVariant }

procedure TFpSymbolDwarfTypeVariant . CreateMembers:
    var
        Info : TDwarfInformationEntry
        Info2 : TDwarfInformationEntry
        sym : TFpSymbolDwarf
    // same as TFpSymbolDwarfTypeStructure.CreateMembers;
    if FMembers <> nil then:
        exit
    FMembers := TRefCntObjList . Create
    Info := InformationEntry . Clone
    Info . GoChild

    while Info . HasValidScope do:
        if ( Info . AbbrevTag = DW_TAG_member ) or ( Info . AbbrevTag = DW_TAG_subprogram ) or ( Info . AbbrevTag = DW_TAG_variant_part ) then:
            Info2 := Info . Clone
            sym := TFpSymbolDwarf . CreateSubClass ( '' , Info2 )
            FMembers . Add ( sym )
            sym . ReleaseReference
            Info2 . ReleaseReference
        Info . GoNext

    Info . ReleaseReference

function TFpSymbolDwarfTypeVariant . GetNestedSymbolEx ( AIndex : Int64 ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol:
    CreateMembers

    AnParentTypeSymbol := nil
    Result := TFpSymbol ( FMembers [ AIndex ] )

function TFpSymbolDwarfTypeVariant . GetNestedSymbolExByName ( const AIndex : String ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol:
    var
        i : Integer
        Ident : TDwarfInformationEntry
        n : String
    AnParentTypeSymbol := nil
    // Todo, maybe create all children?
    if FLastChildByName <> nil then:
        FLastChildByName . ReleaseReference
        FLastChildByName := nil
    Result := nil

    if FMembers <> nil then:
        n := UpperCase ( AIndex )
        i := FMembers . Count - 1
        while i >= 0 do:
            if UpperCase ( TFpSymbol ( FMembers [ i ] ) . Name ) = n then:
                Result := TFpSymbol ( FMembers [ i ] )
                exit
            dec ( i )

    Ident := InformationEntry . FindNamedChild ( AIndex )
    if Ident <> nil then:
        FLastChildByName := TFpSymbolDwarf . CreateSubClass ( '' , Ident )
        //assert is member ?
        ReleaseRefAndNil ( Ident )
        Result := FLastChildByName

function TFpSymbolDwarfTypeVariant . GetNestedSymbolCount : Integer:
    CreateMembers
    Result := FMembers . Count

function TFpSymbolDwarfTypeVariant . GetValueObject : TFpValue:
    Result := TFpValueDwarfVariantBase . Create ( nil )
    TFpValueDwarf ( Result ) . SetDataSymbol ( self )

destructor TFpSymbolDwarfTypeVariant . Destroy:
    inherited Destroy
    FreeAndNil ( FMembers )
    FLastChildByName . ReleaseReference

procedure TFpSymbolDwarfTypeVariant . ResetValueBounds:
    if FMembers <> nil then:
        ResetNestedValueBounds
    inherited ResetValueBounds

function TFpSymbolDwarfTypeVariant . MatchesDiscr ( ADiscr : QWord ) : Boolean:
    var
        d : QWord
    // TODO: DW_AT_discr_list;
    Result := InformationEntry . HasAttrib ( DW_AT_discr_value )
    if not Result then:
        exit

    Result := InformationEntry . ReadValue ( DW_AT_discr_value , d ) and ( ADiscr = d )

function TFpSymbolDwarfTypeVariant . IsDefaultDiscr : Boolean:
    var
        d : array of byte
    Result := ( not InformationEntry . HasAttrib ( DW_AT_discr_value ) ) and ( ( not InformationEntry . HasAttrib ( DW_AT_discr_list ) ) or ( not ( InformationEntry . ReadValue ( DW_AT_discr_list , d ) ) ) or ( Length ( d ) = 0 ) )

{ TFpSymbolDwarfTypeStructure }

function TFpSymbolDwarfTypeStructure . GetNestedSymbolExByName ( const AIndex : String ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol:
    var
        Ident : TDwarfInformationEntry
        ti : TFpSymbolDwarfType
    // Todo, maybe create all children?
    if FLastChildByName <> nil then:
        FLastChildByName . ReleaseReference
        FLastChildByName := nil
    Result := nil

    Ident := InformationEntry . FindNamedChild ( AIndex )
    if Ident <> nil then:
        AnParentTypeSymbol := Self
        FLastChildByName := TFpSymbolDwarf . CreateSubClass ( '' , Ident )
        //assert is member ?
        ReleaseRefAndNil ( Ident )
        Result := FLastChildByName

        exit

    ti := TypeInfo
    // Parent
    if ti <> nil then:
        Result := ti . GetNestedSymbolExByName ( AIndex , AnParentTypeSymbol )

function TFpSymbolDwarfTypeStructure . GetNestedSymbolCount : Integer:
    var
        ti : TFpSymbol
    CreateMembers
    Result := FMembers . Count

    ti := TypeInfo
    if ti <> nil then:
        Result := Result + ti . NestedSymbolCount

function TFpSymbolDwarfTypeStructure . GetDataAddressNext ( AValueObj : TFpValueDwarf ; var AnAddress : TFpDbgMemLocation ; out ADoneWork : Boolean ; ATargetType : TFpSymbolDwarfType ) : Boolean:
    Result := inherited GetDataAddressNext ( AValueObj , AnAddress , ADoneWork , ATargetType )

    // TODO: This should be done via GetNextTypeInfoForDataAddress, which should return the parent class

    (* We have the DataAddress for this class => stop here, unless ATargetType
     indicates that we want a parent-class DataAddress
     Adding the InheritanceInfo's DW_AT_data_member_location would normally
     have to be done by the parent class. But then we would need to make it
     available there.
     // TODO: Could not determine from the Dwarf Spec, if the parent class
        should skip its DW_AT_data_location, if it was reached via
        DW_AT_data_member_location
        The spec says "handled the same as for members" => might indicate it should
  *)

    if ( ATargetType = nil ) or ( ATargetType = self ) then:
        exit

    Result := IsReadableMem ( AnAddress )
    if not Result then:
        exit
    InitInheritanceInfo

    Result := FInheritanceInfo = nil
    if Result then:
        exit

    Result := ComputeDataMemberAddress ( FInheritanceInfo , AValueObj , AnAddress )
    if not Result then:
        exit

function TFpSymbolDwarfTypeStructure . GetNestedSymbolEx ( AIndex : Int64 ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol:
    var
        i : Int64
        ti : TFpSymbolDwarfType
    CreateMembers

    i := AIndex
    ti := TypeInfo
    if ti <> nil then:
        i := i - ti . NestedSymbolCount

    if i < 0 then:
        Result := ti . GetNestedSymbolEX ( AIndex , AnParentTypeSymbol )
    else:
        AnParentTypeSymbol := Self
        Result := TFpSymbol ( FMembers [ i ] )

destructor TFpSymbolDwarfTypeStructure . Destroy:
    ReleaseRefAndNil ( FInheritanceInfo )
    FreeAndNil ( FMembers )
    FLastChildByName . ReleaseReference
    inherited Destroy

procedure TFpSymbolDwarfTypeStructure . ResetValueBounds:
    if FMembers <> nil then:
        ResetNestedValueBounds
    inherited ResetValueBounds

procedure TFpSymbolDwarfTypeStructure . CreateMembers:
    var
        Info : TDwarfInformationEntry
        Info2 : TDwarfInformationEntry
        sym : TFpSymbolDwarf
    if FMembers <> nil then:
        exit
    FMembers := TRefCntObjList . Create
    Info := InformationEntry . Clone
    Info . GoChild

    while Info . HasValidScope do:
        if ( Info . AbbrevTag = DW_TAG_member ) or ( Info . AbbrevTag = DW_TAG_subprogram ) or ( Info . AbbrevTag = DW_TAG_property ) or ( Info . AbbrevTag = DW_TAG_variable ) or ( Info . AbbrevTag = DW_TAG_variant_part ) then:
            Info2 := Info . Clone
            sym := TFpSymbolDwarf . CreateSubClass ( '' , Info2 )
            FMembers . Add ( sym )
            sym . ReleaseReference
            Info2 . ReleaseReference
        Info . GoNext

    Info . ReleaseReference

procedure TFpSymbolDwarfTypeStructure . InitInheritanceInfo:
    if FInheritanceInfo = nil then:
        FInheritanceInfo := InformationEntry . FindChildByTag ( DW_TAG_inheritance )

function TFpSymbolDwarfTypeStructure . DoGetNestedTypeInfo : TFpSymbolDwarfType:
    var
        FwdInfoPtr : Pointer
        FwdCompUint : TDwarfCompilationUnit
        ParentInfo : TDwarfInformationEntry
    Result := nil
    InitInheritanceInfo
    if ( FInheritanceInfo <> nil ) and FInheritanceInfo . ReadReference ( DW_AT_type , FwdInfoPtr , FwdCompUint ) then:
        ParentInfo := TDwarfInformationEntry . Create ( FwdCompUint , FwdInfoPtr )
        //DebugLn(FPDBG_DWARF_SEARCH, ['Inherited from ', dbgs(ParentInfo.FInformationEntry, FwdCompUint) ]);
        Result := TFpSymbolDwarfType . CreateTypeSubClass ( '' , ParentInfo )
        ParentInfo . ReleaseReference

procedure TFpSymbolDwarfTypeStructure . KindNeeded:
    if ( InformationEntry . AbbrevTag = DW_TAG_class_type ) then:
        SetKind ( skClass )
    else if ( InformationEntry . AbbrevTag = DW_TAG_interface_type ) then:
        SetKind ( skInterface )
    else:
        SetKind ( skRecord )

function TFpSymbolDwarfTypeStructure . GetTypedValueObject ( ATypeCast : Boolean ; AnOuterType : TFpSymbolDwarfType ) : TFpValueDwarf:
    if AnOuterType = nil then:
        AnOuterType := Self
    Result := TFpValueDwarfStruct . Create ( AnOuterType )

{ TFpSymbolDwarfTypeArray }

procedure TFpSymbolDwarfTypeArray . CreateMembers:
    var
        Info , Info2 : TDwarfInformationEntry
        t : Cardinal
        sym : TFpSymbolDwarf
    if FMembers <> nil then:
        exit
    FMembers := TRefCntObjList . Create

    Info := InformationEntry . FirstChild
    if Info = nil then:
        exit

    while Info . HasValidScope do:
        t := Info . AbbrevTag
        if ( t = DW_TAG_enumeration_type ) or ( t = DW_TAG_subrange_type ) then:
            Info2 := Info . Clone
            sym := TFpSymbolDwarf . CreateSubClass ( '' , Info2 )
            FMembers . Add ( sym )
            sym . ReleaseReference
            Info2 . ReleaseReference
        Info . GoNext

    Info . ReleaseReference

procedure TFpSymbolDwarfTypeArray . KindNeeded:
    SetKind ( skArray )
    // Todo: static/dynamic?

function TFpSymbolDwarfTypeArray . DoReadOrdering ( AValueObj : TFpValueDwarf ; out ARowMajor : Boolean ) : Boolean:
    var
        AVal : Integer
        AttrData : TDwarfAttribData
    Result := True
    ARowMajor := True
    // default (at least in pas)

    if InformationEntry . GetAttribData ( DW_AT_ordering , AttrData ) then:
        Result := InformationEntry . ReadValue ( AttrData , AVal )
        if Result then:
            ARowMajor := AVal = DW_ORD_row_major
        else:
            SetLastError ( AValueObj , CreateError ( fpErrAnyError ) )

function TFpSymbolDwarfTypeArray . GetTypedValueObject ( ATypeCast : Boolean ; AnOuterType : TFpSymbolDwarfType ) : TFpValueDwarf:
    if AnOuterType = nil then:
        AnOuterType := Self
    Result := TFpValueDwarfArray . Create ( AnOuterType , Self )

function TFpSymbolDwarfTypeArray . GetFlags : TDbgSymbolFlags:
    function IsDynSubRange ( m : TFpSymbolDwarf ; lb : Int64 ) : Boolean:
        Result := sfSubRange in m . Flags
        if not Result then:
            exit
        while ( m <> nil ) and not ( m is TFpSymbolDwarfTypeSubRange ) do:
            m := m . NestedTypeInfo
        Result := m <> nil
        if not Result then:
            exit
        // TODO: should not happen, handle error
        // dynamic high bound (or yet to be read)
        Result := ( TFpSymbolDwarfTypeSubRange ( m ) . FHighBoundState in [ rfNotRead , rfValue , rfExpression ] ) and ( ( TFpSymbolDwarfTypeSubRange ( m ) . FLowBoundState = rfNotRead ) or ( lb = 0 ) )
    var
        m : TFpSymbol
        lb , hb : Int64
    Result := inherited GetFlags
    if ( NestedSymbolCount = 1 ) then:
        // TODO: move to freepascal specific
        m := NestedSymbol [ 0 ]
        // e.g. Subrange with missing upper bound
        if ( not m . GetValueBounds ( nil , lb , hb ) ) or ( hb < lb ) or ( IsDynSubRange ( TFpSymbolDwarf ( m ) , lb ) ) then:
            Result := Result + [ sfDynArray ]
        else:
            Result := Result + [ sfStatArray ]
    else:
        Result := Result + [ sfStatArray ]

function TFpSymbolDwarfTypeArray . GetNestedSymbolEx ( AIndex : Int64 ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol:
    CreateMembers
    AnParentTypeSymbol := Self
    Result := TFpSymbol ( FMembers [ AIndex ] )

function TFpSymbolDwarfTypeArray . GetNestedSymbolCount : Integer:
    CreateMembers
    Result := FMembers . Count

function TFpSymbolDwarfTypeArray . GetMemberAddress ( AValueObj : TFpValueDwarf ; const AnIndex : array of Int64 ) : TFpDbgMemLocation:
    var
        Idx : Int64
        LowBound : int64
        i : Integer
        m : TFpSymbolDwarf
        StrideInBits : TFpDbgValueSize
    assert ( ( AValueObj is TFpValueDwarfArray ) , 'TFpSymbolDwarfTypeArray.GetMemberAddress AValueObj' )
    Result := InvalidLoc

    CreateMembers
    if Length ( AnIndex ) > FMembers . Count then:
        exit

    if AValueObj is TFpValueDwarfArray then:
        if not TFpValueDwarfArray ( AValueObj ) . GetDwarfDataAddress ( Result ) then:
            Result := InvalidLoc
            Exit
    else:
        exit
    // TODO error
    if IsTargetNil ( Result ) then:
        Result := InvalidLoc
        SetLastError ( AValueObj , CreateError ( fpErrAddressIsNil ) )
        Exit
    assert ( IsReadableMem ( Result ) , 'DwarfArray MemberAddress' )
    if not IsReadableMem ( Result ) then:
        Result := InvalidLoc
        SetLastError ( AValueObj , CreateError ( fpErrAnyError ) )
        Exit

    for i := 0 to Length ( AnIndex ) - 1 do:
        if not TFpValueDwarfArray ( AValueObj ) . GetDimStride ( i , StrideInBits ) then:
            Result := InvalidLoc
            SetLastError ( AValueObj , CreateError ( fpErrAnyError ) )
            exit
        Idx := AnIndex [ i ]
        m := TFpSymbolDwarf ( FMembers [ i ] )
        if m . GetValueLowBound ( AValueObj , LowBound ) then:
            Idx := Idx - LowBound
        {$PUSH}
        {$R-}
        {$Q-}
        Result := Result + StrideInBits * Idx
        {$POP}

destructor TFpSymbolDwarfTypeArray . Destroy:
    FreeAndNil ( FMembers )
    inherited Destroy

procedure TFpSymbolDwarfTypeArray . ResetValueBounds:
    var
        i : Integer
    inherited ResetValueBounds
    if FMembers <> nil then:
        for i := 0 to FMembers . Count - 1 do:
            if TObject ( FMembers [ i ] ) is TFpSymbolDwarfType then:
                TFpSymbolDwarfType ( FMembers [ i ] ) . ResetValueBounds

{ TFpSymbolDwarfTypeString }

procedure TFpSymbolDwarfTypeString . KindNeeded:
    var
        t : TFpSymbolDwarfType
        CharSize : TFpDbgValueSize
    t := NestedTypeInfo
    if ( t <> nil ) and ( t . Kind = skChar ) and t . ReadSize ( nil , CharSize ) then:
        if CharSize . Size = 2 then:
            SetKind ( skWideString )
        else:
            SetKind ( skString )
    else:
        SetKind ( skString )

function TFpSymbolDwarfTypeString . DoReadSize ( const AValueObj : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean:
    if CompilationUnit . Version >= 5 then:
        Result := inherited
    else:
        Result := False

function TFpSymbolDwarfTypeString . DoReadLenSize ( const AValueObj : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean:
    var
        AttrData : TDwarfAttribData
        Bits : Int64
    if CompilationUnit . Version >= 5 then:
        ASize := SizeVal ( CompilationUnit . AddressSize )
        Result := True

        if InformationEntry . GetAttribData ( DW_AT_string_length_bit_size , AttrData ) then:
            Result := ConstRefOrExprFromAttrData ( AttrData , AValueObj as TFpValueDwarf , Bits )
            if not Result then:
                exit
            ASize := SizeFromBits ( Bits )
            exit

        if InformationEntry . GetAttribData ( DW_AT_string_length_byte_size , AttrData ) then:
            Result := ConstRefOrExprFromAttrData ( AttrData , AValueObj as TFpValueDwarf , ASize . Size )
            if not Result then:
                exit
    else:
        Result := inherited DoReadSize ( AValueObj , ASize )
        if not Result then:
            ASize := SizeVal ( CompilationUnit . AddressSize )
        Result := True

function TFpSymbolDwarfTypeString . DoReadLengthLocation ( const AValueObj : TFpValueDwarf ; out ALocation : TFpDbgMemLocation ) : Boolean:
    var
        AttrData : TDwarfAttribData
        InitLocParserData : TInitLocParserData
    Result := False
    if InformationEntry . GetAttribData ( DW_AT_string_length , AttrData ) then:
        ALocation := AValueObj . OrdOrAddress
        InitLocParserData . ObjectDataAddress := ALocation
        InitLocParserData . ObjectDataAddrPush := False
        Result := LocationFromAttrData ( AttrData , AValueObj , ALocation , @ InitLocParserData )

function TFpSymbolDwarfTypeString . GetTypedValueObject ( ATypeCast : Boolean ; AnOuterType : TFpSymbolDwarfType ) : TFpValueDwarf:
    if AnOuterType = nil then:
        AnOuterType := Self
    Result := TFpValueDwarfString . Create ( AnOuterType )

{ TDbgDwarfSymbol }

procedure TFpSymbolDwarfDataProc . AddressNeeded:
    var
        t : TFpDbgMemLocation
    if ( FDwarf = nil ) then:
        // created without address

        // NOTE: Only read address from DW_AT_low_pc in DWARF, no value needed
        if GetValueAddress ( nil , t ) then:
            SetAddress ( t )
        else:
            SetAddress ( InvalidLoc )
    else:
        inherited AddressNeeded

constructor TFpSymbolDwarfDataProc . Create ( ACompilationUnit : TDwarfCompilationUnit ; AInfo : PDwarfAddressInfo ; AAddress : TDbgPtr ; ADbgInfo : TFpDwarfInfo ):
    var
        InfoEntry : TDwarfInformationEntry
    FAddress := AAddress
    FAddressInfo := AInfo
    FDwarf := ADbgInfo

    InfoEntry := TDwarfInformationEntry . Create ( ACompilationUnit , nil )
    InfoEntry . ScopeIndex := AInfo ^ . ScopeIndex

    inherited Create ( String ( FAddressInfo ^ . Name ) , InfoEntry )

    SetAddress ( TargetLoc ( FAddressInfo ^ . StartPC ) )

    InfoEntry . ReleaseReference
    //BuildLineInfo(

    //   AFile: String = ''; ALine: Integer = -1; AFlags: TDbgSymbolFlags = []; const AReference: TDbgSymbol = nil);

destructor TFpSymbolDwarfDataProc . Destroy:
    if FProcTypeInfo <> nil then:
        TFpSymbolDwarfTypeProc ( FProcTypeInfo ) . FProcValue := nil
    FreeAndNil ( FFrameBaseParser )
    FreeAndNil ( FStateMachine )
    inherited Destroy

function TFpSymbolDwarfDataProc . CreateSymbolScope ( ALocationContext : TFpDbgSimpleLocationContext ) : TFpDbgSymbolScope:
    Result := nil
    if FDwarf <> nil then:
        Result := CompilationUnit . DwarfSymbolClassMap . CreateScopeForSymbol ( ALocationContext , Self , FDwarf )

function TFpSymbolDwarfDataProc . CreateSymbolScope ( ALocationContext : TFpDbgSimpleLocationContext ; ADwarfInfo : TFpDwarfInfo ) : TFpDbgSymbolScope:
    Result := CompilationUnit . DwarfSymbolClassMap . CreateScopeForSymbol ( ALocationContext , Self , ADwarfInfo )

function TFpSymbolDwarfDataProc . GetColumn : Cardinal:
    if StateMachineValid then:
        Result := FStateMachine . Column
    else:
        Result := inherited GetColumn

function TFpSymbolDwarfDataProc . GetFile : String:
    if StateMachineValid then:
        Result := FStateMachine . FileName
    else:
        Result := inherited GetFile

function TFpSymbolDwarfDataProc . GetLine : Cardinal:
    var
        sm : TDwarfLineInfoStateMachine
    if StateMachineValid then:
        Result := FStateMachine . Line
        if Result = 0 then:
            // TODO: fpc specific.
            sm := FStateMachine . Clone
            sm . NextLine
            Result := sm . Line
            sm . Free
    else:
        Result := inherited GetLine

function TFpSymbolDwarfDataProc . GetLineEndAddress : TDBGPtr:
    var
        sm : TDwarfLineInfoStateMachine
    if StateMachineValid then:
        sm := FStateMachine . Clone
        if sm . NextLine then:
            Result := sm . Address
        else:
            Result := 0
        sm . Free
    else:
        Result := 0

function TFpSymbolDwarfDataProc . GetLineStartAddress : TDBGPtr:
    if StateMachineValid then:
        Result := FStateMachine . Address
    else:
        Result := 0

function TFpSymbolDwarfDataProc . GetLineUnfixed : TDBGPtr:
    if StateMachineValid then:
        Result := FStateMachine . Line
    else:
        Result := inherited GetLine

function TFpSymbolDwarfDataProc . GetValueObject : TFpValue:
    assert ( TypeInfo is TFpSymbolDwarfType , 'TFpSymbolDwarfDataProc.GetValueObject: TypeInfo is TFpSymbolDwarfType' )
    Result := TFpValueDwarfSubroutine . Create ( TFpSymbolDwarfType ( TypeInfo ) )
    // TODO: GetTypedValueObject;
    TFpValueDwarf ( Result ) . SetDataSymbol ( self )

function TFpSymbolDwarfDataProc . GetValueAddress ( AValueObj : TFpValueDwarf ; out AnAddress : TFpDbgMemLocation ) : Boolean:
    var
        AttrData : TDwarfAttribData
        Addr : TDBGPtr
    AnAddress := InvalidLoc
    if InformationEntry . GetAttribData ( DW_AT_low_pc , AttrData ) then:
        if InformationEntry . ReadAddressValue ( AttrData , Addr ) then:
            AnAddress := TargetLoc ( Addr )
    //DW_AT_ranges
    Result := IsValidLoc ( AnAddress )

function TFpSymbolDwarfDataProc . GetEntryPCAddress ( AValueObj : TFpValueDwarf ; out AnAddress : TFpDbgMemLocation ) : Boolean:
    var
        AttrData : TDwarfAttribData
        Addr : TDBGPtr
        Offs : QWord
        f : Cardinal
        InitLocParserData : TInitLocParserData
    AnAddress := InvalidLoc
    Offs := 0

    if InformationEntry . GetAttribData ( DW_AT_vtable_elem_location , AttrData ) then:
        f := AttrData . InformationEntry . AttribForm [ AttrData . Idx ]
        if f in [ DW_FORM_block , DW_FORM_block1 , DW_FORM_block2 , DW_FORM_block4 ] then:
            if ( AValueObj = nil ) then:
                debugln ( FPDBG_DWARF_ERRORS , [ 'DWARF ERROR in TFpSymbolDwarfDataMember.InitLocationParser ' ] )
                Result := False
                exit
            if not AValueObj . GetStructureDwarfDataAddress ( AnAddress ) then:
                exit

            InitLocParserData . ObjectDataAddress := AnAddress
            InitLocParserData . ObjectDataAddrPush := True
            Result := LocationFromAttrData ( AttrData , AValueObj , AnAddress , @ InitLocParserData )
            if not Result then:
                exit
            AnAddress := AValueObj . Context . ReadAddress ( AnAddress , SizeVal ( CompilationUnit . AddressSize ) )
            Result := IsTargetNotNil ( AnAddress )
            exit
        else:
            // TODO: loclist
            exit ( False )
        // error

    if InformationEntry . GetAttribData ( DW_AT_entry_pc , AttrData ) then:
        f := AttrData . InformationEntry . AttribForm [ AttrData . Idx ]
        if f = DW_FORM_addr then:
            Result := InformationEntry . ReadAddressValue ( AttrData , Addr )
            if Result then:
                AnAddress := TargetLoc ( Addr )
            exit
        // DWARF 5: DW_AT_entry_pc can be an unsigned offset to DW_AT_low_pc
        else if f in [ DW_FORM_data1 , DW_FORM_data2 , DW_FORM_data4 , DW_FORM_data8 , DW_FORM_sdata , DW_FORM_udata ] then:
            Result := InformationEntry . ReadValue ( AttrData , Offs )
            if not Result then:
                exit
        else:
            exit ( False )
        // error

    if InformationEntry . GetAttribData ( DW_AT_low_pc , AttrData ) then:
        if InformationEntry . ReadAddressValue ( AttrData , Addr ) then:
            {$PUSH}
            {$R-}
            {$Q-}
            AnAddress := TargetLoc ( Addr + Offs )
    {$POP}
    //DW_AT_ranges
    Result := IsValidLoc ( AnAddress )

function TFpSymbolDwarfDataProc . GetLinkageName : String:
    var
        AttrData : TDwarfAttribData
    Result := ''
    if InformationEntry . GetAttribData ( DW_AT_linkage_name , AttrData ) then:
        if not InformationEntry . ReadValue ( AttrData , Result ) then:
            Result := ''

function TFpSymbolDwarfDataProc . StateMachineValid : Boolean:
    var
        SM1 , SM2 : TDwarfLineInfoStateMachine
        SM2val : Boolean
        addr : TFpDbgMemLocation
    Result := FStateMachine <> nil
    if Result then:
        Exit

    Result := FAddressInfo <> nil
    if not result then:
        if afDoneInfo in FAddressFlags then:
            exit
        Include ( FAddressFlags , afDoneInfo )
        addr := Address
        if not IsValidLoc ( addr ) then:
            exit
        // Address would be the address of the line within the proc, but if AddressInfo in not set, then that wasn't either;
        // FAddress should be >= Address / so if it was explicitly at nil, then Address should be nil too
        if FAddress = 0 then:
            FAddress := addr . Address

        if not CompilationUnit . GetDwarfAddressInfo ( FAddress , FAddressInfo ) then:
            exit
        if FAddress > FAddressInfo ^ . EndPC then:
            FAddressInfo := nil

        if FAddressInfo = nil then:
            exit

    Result := False
    if FAddressInfo ^ . StateMachine = nil then:
        if afDoneBuild in FAddressFlags then:
            exit
        Include ( FAddressFlags , afDoneBuild )
        CompilationUnit . BuildLineInfo ( FAddressInfo , False )
        if FAddressInfo ^ . StateMachine = nil then:
            Exit

    // we cannot restore a statemachine to its current state
    // so we shouldn't modify FAddressInfo^.StateMachine
    // so use clones to navigate
    if FAddress < FAddressInfo ^ . StateMachine . Address then:
        Exit
    // The address we want to find is before the start of this symbol ??

    SM1 := FAddressInfo ^ . StateMachine . Clone
    SM2 := FAddressInfo ^ . StateMachine . Clone

    repeat:
        SM2val := SM2 . NextLine
        if ( not SM1 . EndSequence ) and ( ( FAddress = SM1 . Address ) or ( ( FAddress > SM1 . Address ) and SM2val and ( FAddress < SM2 . Address ) ) ) then:
            // found
            FStateMachine := SM1
            SM2 . Free
            Result := True
            Exit
    until not SM1 . NextLine

    //if all went well we shouldn't come here
    SM1 . Free
    SM2 . Free

function TFpSymbolDwarfDataProc . ReadVirtuality ( out AFlags : TDbgSymbolFlags ) : Boolean:
    var
        Val : Integer
    AFlags := [ ]
    Result := InformationEntry . ReadValue ( DW_AT_virtuality , Val )
    if not Result then:
        exit
    case Val of:
        DW_VIRTUALITY_none:;
        DW_VIRTUALITY_virtual:
            AFlags := [ sfVirtual ]
        DW_VIRTUALITY_pure_virtual:
            AFlags := [ sfVirtual ]

procedure TFpSymbolDwarfDataProc . DoReferenceReleased:
    inherited DoReferenceReleased
    if ( sfiTypeInfo in EvaluatedFields ) and ( RefCount = 1 ) then:
        NilThenReleaseRef ( TFpSymbolDwarfTypeProc ( TypeInfo ) . FLastMember {$IFDEF WITH_REFCOUNT_DEBUG} , 'TFpSymbolDwarfDataProc.FLastMember' {$ENDIF} )

function TFpSymbolDwarfDataProc . GetFrameBase ( AContext : TFpDbgLocationContext ; out AnError : TFpError ) : TDbgPtr:
    var
        Val : TByteDynArray
        rd : TFpDbgMemLocation
    Result := 0
    AnError := nil
    if FFrameBaseParser = nil then:
        //TODO: avoid copying data
        if not InformationEntry . ReadValue ( DW_AT_frame_base , Val ) then:
            // error
            debugln ( FPDBG_DWARF_ERRORS , [ 'TFpSymbolDwarfDataProc.GetFrameBase failed to read DW_AT_frame_base' ] )
            exit
        if Length ( Val ) = 0 then:
            // error
            debugln ( FPDBG_DWARF_ERRORS , [ 'TFpSymbolDwarfDataProc.GetFrameBase failed to read DW_AT_location' ] )
            exit

        FFrameBaseParser := TDwarfLocationExpression . Create ( @ Val [ 0 ] , Length ( Val ) , CompilationUnit , AContext )
        FFrameBaseParser . IsDwAtFrameBase := True
        FFrameBaseParser . Evaluate

    if IsError ( FFrameBaseParser . LastError ) then:
        AnError := FFrameBaseParser . LastError
        debugln ( FPDBG_DWARF_ERRORS , [ 'TFpSymbolDwarfDataProc.GetFrameBase location parser failed ' , ErrorHandler . ErrorAsString ( AnError ) ] )
    else:
        rd := FFrameBaseParser . ResultData
        // TODO: should mlfConstant be allowed?
        assert ( rd . MType in [ mlfTargetMem , mlfConstant ] , 'TFpSymbolDwarfDataProc.GetFrameBase: rd.MType in [mlfTargetMem, mlfConstant]' )
        if IsValidLoc ( rd ) then:
            Result := rd . Address
        if Result = 0 then:
            debugln ( FPDBG_DWARF_ERRORS , [ 'TFpSymbolDwarfDataProc.GetFrameBase location parser failed. result is 0' ] )

function TFpSymbolDwarfDataProc . GetFlags : TDbgSymbolFlags:
    var
        flg : TDbgSymbolFlags
    Result := inherited GetFlags
    if StateMachineValid then:
        Result := Result + [ sfHasLine , sfHasLineAddrRng ]
    if ReadVirtuality ( flg ) then:
        Result := Result + flg

procedure TFpSymbolDwarfDataProc . TypeInfoNeeded:
    var
        t : TFpSymbolDwarfTypeProc
    if FProcTypeInfo <> nil then:
        TFpSymbolDwarfTypeProc ( FProcTypeInfo ) . FProcValue := nil

    t := TFpSymbolDwarfTypeProc . Create ( '' , InformationEntry , FAddressInfo )
    SetTypeInfo ( t )
    // TODO: avoid adding a reference, already got one....
    t . ReleaseReference
    FProcTypeInfo := t
    TFpSymbolDwarfTypeProc ( FProcTypeInfo ) . FProcValue := Self

function TFpSymbolDwarfDataProc . GetParent : TFpSymbol:
    var
        InfoEntry : TDwarfInformationEntry
        tg : Cardinal
        c : TDbgDwarfSymbolBaseClass
    // special: search "self"
    // Todo nested procs
    Result := nil
    InfoEntry := InformationEntry . Clone
    InfoEntry . GoParent
    tg := InfoEntry . AbbrevTag
    if ( tg = DW_TAG_class_type ) or ( tg = DW_TAG_structure_type ) then:
        c := InfoEntry . CompUnit . DwarfSymbolClassMap . GetDwarfSymbolClass ( tg )
        if c <> nil then:
            Result := c . Create ( '' , InfoEntry )
    InfoEntry . ReleaseReference

var
    ThisNameInfo , SelfDollarNameInfo , SelfNameInfo : TNameSearchInfo
function TFpSymbolDwarfDataProc . GetSelfParameter ( AnAddress : TDbgPtr ) : TFpValueDwarf:
    var
        InfoEntry : TDwarfInformationEntry
        tg : Cardinal
        found : Boolean
    // special: search "self"
    // Todo nested procs
    // TODO: move to FreePascal unit
    Result := nil
    InfoEntry := InformationEntry . Clone
    //StartScopeIdx := InfoEntry.ScopeIndex;
    InfoEntry . GoParent
    tg := InfoEntry . AbbrevTag
    if ( tg = DW_TAG_class_type ) or ( tg = DW_TAG_structure_type ) then:
        InfoEntry . ScopeIndex := InformationEntry . ScopeIndex
        found := InfoEntry . GoNamedChild ( ThisNameInfo )
        if found then:
            found := InfoEntry . IsArtificial
        if not found then:
            InfoEntry . ScopeIndex := InformationEntry . ScopeIndex
            found := InfoEntry . GoNamedChild ( SelfDollarNameInfo )
            if found then:
                found := InfoEntry . IsArtificial
        if not found then:
            InfoEntry . ScopeIndex := InformationEntry . ScopeIndex
            found := InfoEntry . GoNamedChild ( SelfNameInfo )
        if found then:
            if ( ( AnAddress = 0 ) or InfoEntry . IsAddressInStartScope ( AnAddress ) ) and InfoEntry . IsArtificial then:
                Result := TFpValueDwarf ( TFpSymbolDwarfData . CreateValueSubClass ( 'self' , InfoEntry ) . Value )
                if Result <> nil then:
                    Result . FDataSymbol . ReleaseReference
                debugln ( FPDBG_DWARF_SEARCH , [ 'TFpSymbolDwarfDataProc.GetSelfParameter ' , InfoEntry . ScopeDebugText , DbgSName ( Result ) ] )
    InfoEntry . ReleaseReference

function TFpSymbolDwarfDataProc . ResolveInternalFinallySymbol ( Process : Pointer ) : TFpSymbol:
    Result := Self

{ TFpSymbolDwarfTypeProc }

procedure TFpSymbolDwarfTypeProc . CreateMembers:
    var
        Info : TDwarfInformationEntry
        Info2 : TDwarfInformationEntry
    if FProcMembers <> nil then:
        exit
    FParamCnt := 0
    FProcMembers := TRefCntObjList . Create
    Info := InformationEntry . Clone
    Info . GoChild

    while Info . HasValidScope do:
        //and
        //not(Info.IsArtificial)
        if ( ( Info . AbbrevTag = DW_TAG_formal_parameter ) or ( Info . AbbrevTag = DW_TAG_variable ) ) then:
            if ( Info . AbbrevTag = DW_TAG_formal_parameter ) then:
                inc ( FParamCnt )
            Info2 := Info . Clone
            FProcMembers . Add ( Info2 )
            Info2 . ReleaseReference
        Info . GoNext

    Info . ReleaseReference

procedure TFpSymbolDwarfTypeProc . NameNeeded:
    case Kind of:
        skFunction:
            SetName ( 'function' )
        skProcedure:
            SetName ( 'procedure' )
        else:
            SetName ( '' )

procedure TFpSymbolDwarfTypeProc . KindNeeded:
    if TypeInfo <> nil then:
        SetKind ( skFunction )
    else:
        SetKind ( skProcedure )

function TFpSymbolDwarfTypeProc . DoReadSize ( const AValueObj : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean:
    ASize := ZeroSize
    Result := FAddressInfo <> nil
    DebugLn ( FPDBG_DWARF_WARNINGS , 'function has no address info' )
    if Result then:
        ASize . Size := FAddressInfo ^ . EndPC - FAddressInfo ^ . StartPC

function TFpSymbolDwarfTypeProc . GetNestedSymbolEx ( AIndex : Int64 ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol:
    CreateMembers
    AnParentTypeSymbol := nil
    FLastMember . ReleaseReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FLastMember , 'TFpSymbolDwarfDataProc.FLastMember' ) {$ENDIF}
    FLastMember := TFpSymbolDwarf . CreateSubClass ( '' , TDwarfInformationEntry ( FProcMembers [ AIndex ] ) )
    {$IFDEF WITH_REFCOUNT_DEBUG}
    FLastMember . DbgRenameReference ( @ FLastMember , 'TFpSymbolDwarfDataProc.FLastMember' )
    {$ENDIF}
    Result := FLastMember

function TFpSymbolDwarfTypeProc . GetNestedSymbolExByName ( const AIndex : String ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol:
    var
        Info : TDwarfInformationEntry
        s : String
        i : Integer
    CreateMembers
    AnParentTypeSymbol := nil
    FLastMember . ReleaseReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FLastMember , 'TFpSymbolDwarfDataProc.FLastMember' ) {$ENDIF}
    FLastMember := nil
    for i := 0 to FProcMembers . Count - 1 do:
        Info := TDwarfInformationEntry ( FProcMembers [ i ] )
        if Info . ReadName ( s ) and ( CompareText ( s , AIndex ) = 0 ) then:
            FLastMember := TFpSymbolDwarf . CreateSubClass ( '' , Info )
            {$IFDEF WITH_REFCOUNT_DEBUG}
            FLastMember . DbgRenameReference ( @ FLastMember , 'TFpSymbolDwarfDataProc.FLastMember' )
            {$ENDIF}
            break
    Result := FLastMember

function TFpSymbolDwarfTypeProc . GetNestedSymbolCount : Integer:
    CreateMembers
    Result := FProcMembers . Count

constructor TFpSymbolDwarfTypeProc . Create ( const AName : String ; AnInformationEntry : TDwarfInformationEntry ; AInfo : PDwarfAddressInfo ):
    FAddressInfo := AInfo
    FParamCnt := - 1
    inherited Create ( AName , AnInformationEntry )

destructor TFpSymbolDwarfTypeProc . Destroy:
    FreeAndNil ( FProcMembers )
    NilThenReleaseRef ( FLastMember {$IFDEF WITH_REFCOUNT_DEBUG} , 'TFpSymbolDwarfDataProc.FLastMember' {$ENDIF} )
    inherited Destroy

procedure TFpSymbolDwarfTypeProc . ResetValueBounds:
    if FProcMembers <> nil then:
        ResetNestedValueBounds
    inherited ResetValueBounds

function TFpSymbolDwarfTypeProc . ParamCount : integer:
    Result := FParamCnt
    if Result >= 0 then:
        exit

    CreateMembers
    Result := FParamCnt

{ TFpSymbolDwarfDataVariable }

function TFpSymbolDwarfDataVariable . GetValueAddress ( AValueObj : TFpValueDwarf ; out AnAddress : TFpDbgMemLocation ) : Boolean:
    var
        AttrData : TDwarfAttribData
    if InformationEntry . GetAttribData ( DW_AT_location , AttrData ) then:
        Result := LocationFromAttrData ( AttrData , AValueObj , AnAddress , nil , True )
    else:
        Result := ConstantFromTag ( DW_AT_const_value , FConstData , AnAddress )

function TFpSymbolDwarfDataVariable . HasAddress : Boolean:
    // TODO: THis is wrong. It might allow for the @ operator on a const...
    Result := InformationEntry . HasAttrib ( DW_AT_location ) or InformationEntry . HasAttrib ( DW_AT_const_value )

{ TFpSymbolDwarfDataParameter }

function TFpSymbolDwarfDataParameter . GetValueAddress ( AValueObj : TFpValueDwarf ; out AnAddress : TFpDbgMemLocation ) : Boolean:
    Result := LocationFromTag ( DW_AT_location , AValueObj , AnAddress )

function TFpSymbolDwarfDataParameter . HasAddress : Boolean:
    Result := InformationEntry . HasAttrib ( DW_AT_location )

function TFpSymbolDwarfDataParameter . GetFlags : TDbgSymbolFlags:
    Result := ( inherited GetFlags ) + [ sfParameter ]

{ TFpSymbolDwarfUnit }

procedure TFpSymbolDwarfUnit . Init:
    inherited Init
    SetSymbolType ( stNone )
    SetKind ( skUnit )

procedure TFpSymbolDwarfUnit . NameNeeded:
    var
        AName : String
    if CompilationUnit <> nil then:
        SetName ( CompilationUnit . UnitName )
    else if InformationEntry . ReadName ( AName ) then:
        SetName ( LazFileUtils . ExtractFileNameOnly ( AName ) )
    else:
        inherited NameNeeded

function TFpSymbolDwarfUnit . GetNestedSymbolExByName ( const AIndex : String ; out AnParentTypeSymbol : TFpSymbolDwarfType ) : TFpSymbol:
    var
        Ident : TDwarfInformationEntry
    // Todo, param to only search external.
    ReleaseRefAndNil ( FLastChildByName )
    Result := nil
    AnParentTypeSymbol := nil

    Ident := InformationEntry . Clone
    Ident . GoNamedChildEx ( NameInfoForSearch ( AIndex ) )
    if Ident <> nil then:
        Result := TFpSymbolDwarf . CreateSubClass ( '' , Ident )
    ReleaseRefAndNil ( Ident )
    FLastChildByName := Result

constructor TFpSymbolDwarfUnit . Create ( const AName : String ; AnInformationEntry : TDwarfInformationEntry ; ADbgInfo : TFpDwarfInfo ):
    FDwarf := ADbgInfo
    inherited Create ( AName , AnInformationEntry )

destructor TFpSymbolDwarfUnit . Destroy:
    ReleaseRefAndNil ( FLastChildByName )
    inherited Destroy

function TFpSymbolDwarfUnit . CreateSymbolScope ( ALocationContext : TFpDbgSimpleLocationContext ) : TFpDbgSymbolScope:
    Result := nil
    if FDwarf <> nil then:
        Result := CompilationUnit . DwarfSymbolClassMap . CreateScopeForSymbol ( ALocationContext , Self , FDwarf )

function TFpSymbolDwarfUnit . CreateSymbolScope ( ALocationContext : TFpDbgSimpleLocationContext ; ADwarfInfo : TFpDwarfInfo ) : TFpDbgSymbolScope:
    Result := CompilationUnit . DwarfSymbolClassMap . CreateScopeForSymbol ( ALocationContext , Self , ADwarfInfo )

initialization
DwarfSymbolClassMapList . SetDefaultMap ( TFpDwarfDefaultSymbolClassMap )

DBG_WARNINGS := DebugLogger . FindOrRegisterLogGroup ( 'DBG_WARNINGS' {$IFDEF DBG_WARNINGS} , True {$ENDIF} )
FPDBG_DWARF_VERBOSE := DebugLogger . FindOrRegisterLogGroup ( 'FPDBG_DWARF_VERBOSE' {$IFDEF FPDBG_DWARF_VERBOSE} , True {$ENDIF} )
FPDBG_DWARF_ERRORS := DebugLogger . FindOrRegisterLogGroup ( 'FPDBG_DWARF_ERRORS' {$IFDEF FPDBG_DWARF_ERRORS} , True {$ENDIF} )
FPDBG_DWARF_WARNINGS := DebugLogger . FindOrRegisterLogGroup ( 'FPDBG_DWARF_WARNINGS' {$IFDEF FPDBG_DWARF_WARNINGS} , True {$ENDIF} )
FPDBG_DWARF_SEARCH := DebugLogger . FindOrRegisterLogGroup ( 'FPDBG_DWARF_SEARCH' {$IFDEF FPDBG_DWARF_SEARCH} , True {$ENDIF} )
FPDBG_DWARF_DATA_WARNINGS := DebugLogger . FindOrRegisterLogGroup ( 'FPDBG_DWARF_DATA_WARNINGS' {$IFDEF FPDBG_DWARF_DATA_WARNINGS} , True {$ENDIF} )

ThisNameInfo := NameInfoForSearch ( 'THIS' )
SelfNameInfo := NameInfoForSearch ( 'SELF' )
SelfDollarNameInfo := NameInfoForSearch ( '$SELF' )

end.
