{
 ---------------------------------------------------------------------------
 fpdbgdwarfdataclasses.pas  -  Native Freepascal debugger - Dwarf symbol reader
 ---------------------------------------------------------------------------

 This unit contains helper classes for loading and resolving of DWARF debug
 symbols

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
unit FpDbgDwarfDataClasses

{$mode objfpc}
{$H+}
{$IFOPT T+}
{$ERROR Typedaddress (-Sy) not allowed}
{$ENDIF}
{$ModeSwitch advancedrecords}
{$IFDEF INLINE_OFF}
{$INLINE OFF}
{$ENDIF}
{$IF FPC_Fullversion=30202}
{$Optimization NOPEEPHOLE}
{$ENDIF}
{off $DEFINE USE_ABBREV_TMAP}

interface

// LazUtils
// FpDebug
uses Classes , Types , SysUtils , Contnrs , Math , fgl , Generics . Collections , Maps , LazClasses , LazFileUtils , LazUTF8 , LazCollections , {$ifdef FORCE_LAZLOGGER_DUMMY} LazLoggerDummy {$else} LazLoggerBase {$endif} , FpDbgUtil , FpDbgInfo , FpDbgDwarfConst , FpDbgCommon , FpDbgDwarfCFI , FpDbgLoader , FpImgReaderBase , FpdMemoryTools , FpErrorMessages , DbgIntfBaseTypes

type
    TDwarfSection = ( dsAbbrev , dsARanges , dsFrame , dsInfo , dsLine , dsLoc , dsMacinfo , dsPubNames , dsPubTypes , dsRanges , dsStr , dsLineStr )

const
    DWARF_SECTION_NAME : array [ TDwarfSection ] of String = ( '.debug_abbrev' , '.debug_aranges' , '.debug_frame' , '.debug_info' , '.debug_line' , '.debug_loc' , '.debug_macinfo' , '.debug_pubnames' , '.debug_pubtypes' , '.debug_ranges' , '.debug_str' , '.debug_line_str' )

type
    TFpDwarfInfo = class
    TDwarfCompilationUnit = class

    {%region Dwarf Header Structures }
    // compilation unit header
    // In version 5 of the Dwarf-specification, the header has been changed.
    {$PACKRECORDS 1}
    PDwarfCUHeader32 = ^ TDwarfCUHeader32
    TDwarfCUHeader32 = record:
        Length : LongWord
        Version : Word
        AbbrevOffset : LongWord
        AddressSize : Byte

    PDwarfCUHeader32v5 = ^ TDwarfCUHeader32v5
    TDwarfCUHeader32v5 = record:
        Length : LongWord
        Version : Word
        unit_type : Byte
        AddressSize : Byte
        AbbrevOffset : LongWord

    PDwarfCUHeader64 = ^ TDwarfCUHeader64
    TDwarfCUHeader64 = record:
        Signature : LongWord
        Length : QWord
        Version : Word
        AbbrevOffset : QWord
        AddressSize : Byte

    PDwarfCUHeader64v5 = ^ TDwarfCUHeader64v5
    TDwarfCUHeader64v5 = record:
        Signature : LongWord
        Length : QWord
        Version : Word
        unit_type : Byte
        AddressSize : Byte
        AbbrevOffset : QWord

    // Line number program header
    PDwarfLNPInfoHeader = ^ TDwarfLNPInfoHeader
    TDwarfLNPInfoHeader = record:
        MinimumInstructionLength : Byte
        //MaximumInstructionLength: Byte; // Version 4 and up
        DefaultIsStmt : Byte
        LineBase : ShortInt
        LineRange : Byte
        OpcodeBase : Byte
        StandardOpcodeLengths : record end
        {array[1..OpcodeBase-1] of Byte}
        {IncludeDirectories: asciiz, asciiz..z}
        {FileNames: asciiz, asciiz..z}

    PDwarfLNPHeader32 = ^ TDwarfLNPHeader32
    TDwarfLNPHeader32 = record:
        UnitLength : LongWord
        Version : Word
        HeaderLength : LongWord
        Info : TDwarfLNPInfoHeader

    PDwarfLNPHeader32_v5 = ^ TDwarfLNPHeader32_v5
    TDwarfLNPHeader32_v5 = record:
        UnitLength : LongWord
        Version : Word
        AddressSize : byte
        SegmentSelectorSize : byte
        HeaderLength : LongWord
        Info : TDwarfLNPInfoHeader

    PDwarfLNPHeader64 = ^ TDwarfLNPHeader64
    TDwarfLNPHeader64 = record:
        Signature : LongWord
        UnitLength : QWord
        Version : Word
        HeaderLength : QWord
        Info : TDwarfLNPInfoHeader

    PDwarfLNPHeader64_v5 = ^ TDwarfLNPHeader64_v5
    TDwarfLNPHeader64_v5 = record:
        Signature : LongWord
        UnitLength : QWord
        AddressSize : byte
        SegmentSelectorSize : byte
        Version : Word
        HeaderLength : QWord
        Info : TDwarfLNPInfoHeader

    {$PACKRECORDS C}
    {%endregion Dwarf Header Structures }

const
    KnownNameHashesBitMask = $7FF
    // 256 bytes
type
    TKnownNameHashesArray = bitpacked array [ 0 .. KnownNameHashesBitMask ] of Boolean
    PKnownNameHashesArray = ^ TKnownNameHashesArray

    {%region Abbreviation Data / Section "debug_abbrev"}
    { TDwarfAbbrev }
    TDwarfAbbrevFlag = ( dafHasChildren , dafHasName , dafHasArtifical , dafHasLowAddr , dafHasStartScope , dafHasAbstractOrigin )
    TDwarfAbbrevFlags = set of TDwarfAbbrevFlag

    TDwarfAbbrev = record:
        tag : Cardinal
        index : Integer
        count : SmallInt
        // Integer;
        flags : TDwarfAbbrevFlags
    PDwarfAbbrev = ^ TDwarfAbbrev

    TDwarfAbbrevEntry = record:
        Attribute : Cardinal
        Form : Cardinal
    PDwarfAbbrevEntry = ^ TDwarfAbbrevEntry

    TLeb128TableEntry = record:
        LeadLow , LeadHigh : Byte
        // bytes >= 128, more to follow
        EndLow , EndHigh : Byte
        // bytes < 128, pointer to data
        LeadIndex : cardinal
        // first index in LeadTableData
        EndIndex : cardinal
        // first index in EndTableData
    PLeb128TableEntry = ^ TLeb128TableEntry

    TPointerDynArray = array of Pointer
    TAttribPointerList = record:
        List : TPointerDynArray
        Abbrev : PDwarfAbbrev
        EvalCount : Integer

    { TLEB128PreFixTree }

    TLEB128PreFixTree = class:
        strict private
        FTableList : Array of TLeb128TableEntry
        FTableListGaps : Array of record LeadTable , EndTable : Byte ; end
        FTableListNextFreeIndex : Cardinal

        FLeadTableData : Array of Cardinal
        //  Next Table number
        FLeadTableNextFreeIndex : Cardinal
        FEndTableData : Array of TDwarfAbbrev
        //Pointer;
        FEndTableNextFreeIndex : Cardinal

        FDataGrowStep , FTableListGrowStep : Cardinal
        strict protected
        function AddLeb128FromPointer ( APointer : Pointer ; const AData : TDwarfAbbrev ) : Pointer
        procedure SetCapacity ( ACapacity : integer )
        procedure Finish
        public
        function FindLe128bFromPointer ( APointer : Pointer ; out AData : PDwarfAbbrev ) : Pointer
        // returnns pointer to first address after LEB128
        // returnns pointer to first address after LEB128
        function FindLe128bFromPointer ( APointer : Pointer ; out AData : TDwarfAbbrev ) : Pointer; inline;

    { TDwarfAbbrevList }

    TDwarfAbbrevList = class {$IFnDEF USE_ABBREV_TMAP} ( TLEB128PreFixTree ) {$Endif}:
        strict private
        FAbbrDataEnd : Pointer
        {$IFDEF USE_ABBREV_TMAP}
        FMap : TMap
        // Abbrevs
        {$Endif}
        FDefinitions : array of TDwarfAbbrevEntry
        FValid : Boolean
        function GetEntryPointer ( AIndex : Integer ) : PDwarfAbbrevEntry; inline;
        procedure LoadAbbrevs ( AnAbbrevDataPtr : Pointer )
        public
        constructor Create ( AnAbbrData , AnAbbrDataEnd : Pointer ; AnAbbrevOffset , AInfoLen : QWord )
        destructor Destroy; override;
        {$IFDEF USE_ABBREV_TMAP}
        {Pointer}
        function FindLe128bFromPointer ( AnAbbrevPtr : Pointer ; out AData : TDwarfAbbrev ) : Pointer; reintroduce; {$Endif}
        property EntryPointer [ AIndex : Integer ] : PDwarfAbbrevEntry read GetEntryPointer
        property Valid : Boolean read FValid
    {%endregion Abbreviation Data / Section "debug_abbrev"}

    TNameSearchInfo = record:
        NameUpper , NameLower : String
        NameHash : Word

    {%region Information Entry / Section "debug_info"}
    (* Link, can either be
     - "Next Sibling" (for the parent): Link will be greater than current index
     - "Parent": Link will be smaller than current index

     By Default link is "Parent".
     A first child does not need a "Parent" link (Parent is always at CurrentIndex - 1),
      it will therefore store "Parent"."Next Sibling"
     A first Child of a parent with no Next sibling, has Link = Parent

     "Next Sibling" is either CurrentIndex + 1 (no children), or can be found via
      the first childs link.
     A Sibling has the same Parent. (If there is no child, and CurrentIndex+1 has
      a diff parent, then there is no Next)

     TopLevel Scopes have Link=-1
  *)
    TDwarfScopeInfoRec = record:
        Link : Integer
        NameHash : Word
        Entry : Pointer
    PDwarfScopeInfoRec = ^ TDwarfScopeInfoRec
    TDwarfScopeArray = Array of TDwarfScopeInfoRec

    PDwarfScopeList = ^ TDwarfScopeList

    { TDwarfScopeInfo }

    TDwarfScopeInfo = object:
        private
        FScopeListPtr : PDwarfScopeList
        FIndex : Integer
        function GetChild : TDwarfScopeInfo; inline;
        function GetChildIndex : Integer; inline;
        function GetCurrent : PDwarfScopeInfoRec
        function GetEntry : Pointer; inline;
        function GetNext : TDwarfScopeInfo; inline;
        function GetNextIndex : Integer; inline;
        function GetParent : TDwarfScopeInfo; inline;
        function GetParentIndex : Integer
        procedure SetIndex ( AIndex : Integer )
        public
        procedure Init ( AScopeListPtr : PDwarfScopeList )

        function IsEqual ( AnOther : TDwarfScopeInfo ) : Boolean

        function IsValid : Boolean; inline;
        property Index : Integer read FIndex write SetIndex
        property Entry : Pointer read GetEntry
        property Current : PDwarfScopeInfoRec read GetCurrent

        function HasParent : Boolean; inline;
        function HasNext : Boolean; inline;
        function HasChild : Boolean; inline;
        procedure GoParent; inline;
        procedure GoNext; inline;
        procedure GoChild; inline;
        property Parent : TDwarfScopeInfo read GetParent
        property ParentIndex : Integer read GetParentIndex
        property Next : TDwarfScopeInfo read GetNext
        property NextIndex : Integer read GetNextIndex
        property Child : TDwarfScopeInfo read GetChild
        property ChildIndex : Integer read GetChildIndex
        property ScopeListPtr : PDwarfScopeList read FScopeListPtr

    { TDwarfScopeList }

    TDwarfScopeList = record:
        strict private
        FList : TDwarfScopeArray
        FHighestKnown : Integer
        function CreateScopeForEntry ( AEntry : Pointer ; ALink : Integer ) : Integer; inline;
        function CreateNextForEntry ( AScope : TDwarfScopeInfo ; AEntry : Pointer ) : Integer; inline;
        function CreateChildForEntry ( AScope : TDwarfScopeInfo ; AEntry : Pointer ) : Integer; inline;
        private
        (* BuildList:
       Once the complete list is scanned, all access is readonly.
       TDwarfScopeList can be accessed from multiple threads  (once build)
    *)
        function BuildList ( AnAbbrevList : TDwarfAbbrevList ; AnInfoData : Pointer ; ALength : QWord ; AnAddressSize : Byte ; AnIsDwarf64 : Boolean ; AVersion : Word ; AnUntilTagFound : Cardinal = 0 ) : TDwarfScopeInfo
        public
        property HighestKnown : Integer read FHighestKnown
        property List : TDwarfScopeArray read FList
        // NameHash will be updated by a thread

    { TDwarfInformationEntry }
    TDwarfInformationEntry = class

    (* Search options for TDwarfInformationEntry.GoNamedChildEx.
     gncOnlySubroutines must be applied while scanning: the scan stops at the
     first entry whose name matches, so a procedure that sits behind a variable
     or a type of the same name can not be recovered by filtering the result. *)
    TGoNamedChildFlag = ( gncSkipArtificial , gncSkipEnumMembers , gncSkipScopedEnumMembers , gncOnlySubroutines )
    TGoNamedChildFlags = set of TGoNamedChildFlag

    TDwarfAttribData = record:
        Idx : Integer
        InfoPointer : pointer
        InformationEntry : TDwarfInformationEntry

    TDwarfInformationEntry = class ( TRefCountedObject ):
        private
        FCompUnit : TDwarfCompilationUnit
        FInformationEntry : Pointer
        // pointer to the LEB128 Abbrev at the start of an Information entry in debug_info
        FInformationData : Pointer
        // poinetr after the LEB128
        FScope : TDwarfScopeInfo
        FScopeCurrentInfoPtr : PDwarfScopeInfoRec
        // only valid after GoNext/Child[Fast]
        FAbbrev : PDwarfAbbrev
        FAbbrevData : PDwarfAbbrevEntry
        FAbstractOrigin : TDwarfInformationEntry
        FFlags : set of ( dieAbbrevValid , dieAbbrevDataValid , dieAbstractOriginValid )

        function GetAttribForm ( AnIdx : Integer ) : Cardinal
        procedure PrepareAbbrev; inline;
        function PrepareAbbrevData : Boolean; inline;
        // Onli call, if abbrev is valid AND dafHasAbstractOrigin set
        function PrepareAbstractOrigin : Boolean; inline;
        function SearchScope : Boolean
        function MaybeSearchScope : Boolean; inline;
        procedure ScopeChanged; inline;
        function GetAbbrevTag : Cardinal; inline;
        function GetScopeIndex : Integer
        procedure SetScopeIndex ( AValue : Integer )

        function DoReadReference ( InfoIdx : Integer ; InfoData : pointer ; out AValue : Pointer ; out ACompUnit : TDwarfCompilationUnit ) : Boolean
        public
        constructor Create ( ACompUnit : TDwarfCompilationUnit ; AnInformationEntry : Pointer )
        constructor Create ( ACompUnit : TDwarfCompilationUnit ; AScope : TDwarfScopeInfo )
        destructor Destroy; override;
        property CompUnit : TDwarfCompilationUnit read FCompUnit

        function GetAttribData ( AnAttrib : Cardinal ; out AnAttribData : TDwarfAttribData ) : Boolean
        function HasAttrib ( AnAttrib : Cardinal ) : Boolean; inline;
        property AttribForm [ AnIdx : Integer ] : Cardinal read GetAttribForm

        procedure ComputeKnownHashes ( AKNownHashes : PKnownNameHashesArray )

        function GoNamedChild ( const ANameInfo : TNameSearchInfo ) : Boolean
        // find in enum too
        function GoNamedChildEx ( const ANameInfo : TNameSearchInfo ; ASkipArtificial : Boolean = False ; ASkipEnumMembers : Boolean = False ; ASkipScopedEnumMembers : Boolean = False ) : Boolean; overload; inline;
        // GoNamedChildMatchCaseEx will use
        // - UpperName for Hash
        // - LowerName for compare
        // GoNamedChildMatchCaseEx does not search in enums
        function GoNamedChildEx ( const ANameInfo : TNameSearchInfo ; AFlags : TGoNamedChildFlags ) : Boolean; overload;
        function GoNamedChildMatchCaseEx ( const ANameInfo : TNameSearchInfo ) : Boolean

        function FindNamedChild ( const AName : String ) : TDwarfInformationEntry
        function FindChildByTag ( ATag : Cardinal ) : TDwarfInformationEntry
        function FirstChild : TDwarfInformationEntry
        function Clone : TDwarfInformationEntry

        property AbbrevTag : Cardinal read GetAbbrevTag
        property InfoScope : TDwarfScopeInfo read FScope

        function ReadValue ( const AnAttribData : TDwarfAttribData ; out AValue : Integer ) : Boolean; inline;
        function ReadValue ( const AnAttribData : TDwarfAttribData ; out AValue : Int64 ) : Boolean; inline;
        function ReadValue ( const AnAttribData : TDwarfAttribData ; out AValue : Cardinal ) : Boolean; inline;
        function ReadValue ( const AnAttribData : TDwarfAttribData ; out AValue : QWord ) : Boolean; inline;
        function ReadValue ( const AnAttribData : TDwarfAttribData ; out AValue : PChar ) : Boolean; inline;
        function ReadValue ( const AnAttribData : TDwarfAttribData ; out AValue : String ) : Boolean; inline;
        function ReadValue ( const AnAttribData : TDwarfAttribData ; out AValue : TByteDynArray ; AnFormString : Boolean = False ) : Boolean; inline;
        function ReadAddressValue ( const AnAttribData : TDwarfAttribData ; out AValue : TDBGPtr ) : Boolean; inline;
        function ReadReference ( const AnAttribData : TDwarfAttribData ; out AValue : Pointer ; out ACompUnit : TDwarfCompilationUnit ) : Boolean; inline;
        function ReadValue ( AnAttrib : Cardinal ; out AValue : Integer ) : Boolean; inline;
        function ReadValue ( AnAttrib : Cardinal ; out AValue : Int64 ) : Boolean; inline;
        function ReadValue ( AnAttrib : Cardinal ; out AValue : Cardinal ) : Boolean; inline;
        function ReadValue ( AnAttrib : Cardinal ; out AValue : QWord ) : Boolean; inline;
        function ReadValue ( AnAttrib : Cardinal ; out AValue : PChar ) : Boolean; inline;
        function ReadValue ( AnAttrib : Cardinal ; out AValue : String ) : Boolean; inline;
        function ReadValue ( AnAttrib : Cardinal ; out AValue : TByteDynArray ; AnFormString : Boolean = False ) : Boolean; inline;
        function ReadReference ( AnAttrib : Cardinal ; out AValue : Pointer ; out ACompUnit : TDwarfCompilationUnit ) : Boolean; inline;
        function ReadName ( out AName : String ) : Boolean; inline;
        function ReadName ( out AName : PChar ) : Boolean; inline;
        function ReadStartScope ( out AStartScope : TDbgPtr ) : Boolean; inline;
        function IsAddressInStartScope ( AnAddress : TDbgPtr ) : Boolean; inline;
        function IsArtificial : Boolean; inline;
        function IsEqual ( AnOther : TDwarfInformationEntry ) : Boolean; inline;
        public
        // Scope
        procedure GoParent; inline;
        procedure GoNext; inline;
        procedure GoChild; inline;
        // Only if we know we have a valid scope
        procedure GoNextFast; inline;
        // Only if we know we have a valid scope
        procedure GoChildFast; inline;
        function HasValidScope : Boolean; inline;
        property ScopeIndex : Integer read GetScopeIndex write SetScopeIndex

        function ScopeDebugText : String
    {%endregion Information Entry / Section "debug_info"}

    {%region Line Info / Section "debug_line"}
    { TDwarfLineInfoStateMachine }

    TDwarfLineInfoStateMachine = class ( TObject ):
        private
        FOwner : TDwarfCompilationUnit
        FLineInfoPtr : Pointer
        FMaxPtr : Pointer
        FEnded : Boolean

        FAddress : QWord
        FFileName : String
        FLine : Cardinal
        FColumn : Cardinal
        FIsStmt : Boolean
        FBasicBlock : Boolean
        FEndSequence : Boolean
        FPrologueEnd : Boolean
        FEpilogueBegin : Boolean
        FIsa : QWord

        procedure SetFileName ( AIndex : Cardinal )
        protected
        public
        constructor Create ( AOwner : TDwarfCompilationUnit ; ALineInfoPtr , AMaxPtr : Pointer )
        function Clone : TDwarfLineInfoStateMachine
        function NextLine : Boolean
        procedure Reset

        property Address : QWord read FAddress
        property FileName : String read FFileName
        property Line : Cardinal read FLine
        property Column : Cardinal read FColumn
        property IsStmt : Boolean read FIsStmt
        property BasicBlock : Boolean read FBasicBlock
        property EndSequence : Boolean read FEndSequence
        property PrologueEnd : Boolean read FPrologueEnd
        property EpilogueBegin : Boolean read FEpilogueBegin
        property Isa : QWord read FIsa

        property Ended : Boolean read FEnded

    PDwarfAddressInfo = ^ TDwarfAddressInfo
    TDwarfAddressInfo = record:
        ScopeIndex : Integer
        ScopeList : PDwarfScopeList
        StartPC : QWord
        EndPC : QWord
        StateMachine : TDwarfLineInfoStateMachine
        // set if info found
        Name : PChar

    PDWarfLineMap = ^ TDWarfLineMap

    { TDWarfLineMap }

    TDWarfLineMap = object:
        private
        const PAGE_SIZE = 128
        PAGE_SHIFT = 7
        PAGE_MASK = 127
        LIST_FLAG = $80
        MAX_PAGE_LINE = 1000000
        // safety cap - don't grow the array for unlikely high numbers
        private
        type
            TLineMapPage = record:
                AddrCnt : Int16
                Map : array [ 0 .. PAGE_SIZE - 1 ] of byte
                Addresses : array [ 0 .. PAGE_SIZE - 1 ] of TDBGPtr
            PLineMapPage = ^ TLineMapPage

            TLineNumberAddrMapEntry = packed record:
                Addr : TDBGPtr
                IsList : ByteBool
            TLineNumberAddrMap = specialize TDictionary < Cardinal , TLineNumberAddrMapEntry >
        private
        FLinePageList : Array of PLineMapPage
        FHighNumberMap : TLineNumberAddrMap
        FHighNumberMin , FHighNumberMax : Cardinal

        FNextMap : PDWarfLineMap
        // https:/bugs.freepascal.org/view.php?id=37658
        protected
        function CheckIsSameProc ( const IsList : Boolean ; const FndAddr : TDBGPtr ; const ADbgInfo : TFpDwarfInfo ; const ALine : Cardinal ) : Boolean
        function GetAddressesForHighLine ( ALine : Cardinal ; var AResultList : TDBGPtrArray ; NoData : Boolean = False ; AFindSibling : TGetLineAddrFindSibling = fsNone ; AFoundLine : PInteger = nil ; AMaxSiblingDistance : integer = 0 ; ADbgInfo : TFpDwarfInfo = nil ) : Boolean; inline;
        public
        procedure Init
        procedure Free
        procedure SetAddressForLine ( ALine : Cardinal ; AnAddress : TDBGPtr ); inline;
        // NoData: only return True/False, but nothing in AResultList
        function GetAddressesForLine ( ALine : Cardinal ; var AResultList : TDBGPtrArray ; NoData : Boolean = False ; AFindSibling : TGetLineAddrFindSibling = fsNone ; AFoundLine : PInteger = nil ; AMaxSiblingDistance : integer = 0 ; ADbgInfo : TFpDwarfInfo = nil ; ASkipHighLines : Boolean = False ) : Boolean; inline;
    {%endregion Line Info / Section "debug_line"}

    {%region Base classes for handling Symbols in unit FPDbgDwarf}
    { TDbgDwarfSymbolBase }

    TDbgDwarfSymbolBase = class ( TFpSymbolForwarder ):
        private
        FCU : TDwarfCompilationUnit
        FInformationEntry : TDwarfInformationEntry
        protected
        procedure Init; virtual;
        public
        constructor Create ( const AName : String ); overload;
        constructor Create ( const AName : String ; AnInformationEntry : TDwarfInformationEntry ); overload;
        constructor Create ( const AName : String ; AnInformationEntry : TDwarfInformationEntry ; AKind : TDbgSymbolKind ; const AAddress : TFpDbgMemLocation ); overload;
        destructor Destroy; override;
        function CreateSymbolScope ( ALocationContext : TFpDbgSimpleLocationContext ; ADwarfInfo : TFpDwarfInfo ) : TFpDbgSymbolScope; virtual; overload;
        function IsEqual ( AnOther : TFpSymbol ) : Boolean; override;
        property CompilationUnit : TDwarfCompilationUnit read FCU
        property InformationEntry : TDwarfInformationEntry read FInformationEntry
    TDbgDwarfSymbolBaseClass = class of TDbgDwarfSymbolBase

    { TFpSymbolDwarfDataLineInfo }
    // Not strictly a Symbol...

    TFpSymbolDwarfDataLineInfo = class ( TDbgDwarfSymbolBase ):
        private
        FLine , FNextLine : Cardinal
        FLineStartAddress , FLineEndAddress : TDBGPtr
        FFile : String
        FFound : Boolean
        protected
        //function GetColumn: Cardinal; override;
        function GetFlags : TDbgSymbolFlags; override;
        function GetFile : String; override;
        function GetLine : Cardinal; override;
        function GetLineStartAddress : TDBGPtr; override;
        function GetLineEndAddress : TDBGPtr; override;
        public
        constructor Create ( AnAddress : TDbgPtr ; AStateMachine : TDwarfLineInfoStateMachine ; ACU : TDwarfCompilationUnit )

    TFpDwarfInfoSymbolScopeBase = class ( TFpDbgSymbolScope ):
        protected
        function FindExportedSymbolInUnits ( const AName : String ; const ANameInfo : TNameSearchInfo ; SkipCompUnit : TDwarfCompilationUnit ; out ADbgSymbol : TFpSymbol ; const OnlyUnitNameLower : String = '' ; AFindFlags : TFindExportedSymbolsFlags = [ ] ) : Boolean; virtual; abstract;

    { TFpSymbolDwarfClassMap
    Provides Symbol and VAlue evaluation classes depending on the compiler
  }

    TFpSymbolDwarfClassMapCuInfo = class:

    PFpDwarfSymbolClassMap = ^ TFpSymbolDwarfClassMap

    TFpSymbolDwarfClassMap = class:
        private
        NextExistingClassMap : TFpSymbolDwarfClassMap
        protected
        function CanHandleCompUnit ( ACU : TDwarfCompilationUnit ; AHelperData : Pointer ) : Boolean; virtual;
        // Each class must have its own storage
        class function GetExistingClassMap : PFpDwarfSymbolClassMap; virtual; abstract;
        class function DoGetInstanceForCompUnit ( ACU : TDwarfCompilationUnit ; AHelperData : Pointer ) : TFpSymbolDwarfClassMap
        public
        class function GetInstanceForCompUnit ( ACU : TDwarfCompilationUnit ) : TFpSymbolDwarfClassMap; virtual;
        class procedure FreeAllInstances
        class function ClassCanHandleCompUnit ( ACU : TDwarfCompilationUnit ) : Boolean; virtual; abstract;
        public
        constructor Create ( ACU : TDwarfCompilationUnit ; AHelperData : Pointer ); virtual;
        procedure InitCompUnit ( ACU : TDwarfCompilationUnit ; var AClassMapInfo : TFpSymbolDwarfClassMapCuInfo ); virtual;
        function IgnoreCfiStackEnd : boolean; virtual;
        function GetDwarfSymbolClass ( ATag : Cardinal ) : TDbgDwarfSymbolBaseClass; virtual; abstract;
        function CreateScopeForSymbol ( ALocationContext : TFpDbgSimpleLocationContext ; ASymbol : TFpSymbol ; ADwarf : TFpDwarfInfo ) : TFpDwarfInfoSymbolScopeBase; virtual; abstract;
        function CreateProcSymbol ( ACompilationUnit : TDwarfCompilationUnit ; AInfo : PDwarfAddressInfo ; AAddress : TDbgPtr ; ADbgInfo : TFpDwarfInfo ) : TDbgDwarfSymbolBase; virtual; abstract;
        function CreateUnitSymbol ( ACompilationUnit : TDwarfCompilationUnit ; AInfoEntry : TDwarfInformationEntry ; ADbgInfo : TFpDwarfInfo ) : TDbgDwarfSymbolBase; virtual; abstract;
    TFpSymbolDwarfClassMapClass = class of TFpSymbolDwarfClassMap

    { TFpSymbolDwarfClassMapList }

    TFpSymbolDwarfClassMapList = class:
        private
        FDefaultMap : TFpSymbolDwarfClassMapClass
        FMapList : array of TFpSymbolDwarfClassMapClass
        public
        destructor Destroy; override;
        function FindMapForCompUnit ( ACU : TDwarfCompilationUnit ) : TFpSymbolDwarfClassMap
        procedure FreeAllInstances
        procedure AddMap ( AMap : TFpSymbolDwarfClassMapClass )
        procedure SetDefaultMap ( AMap : TFpSymbolDwarfClassMapClass )
    {%endregion Base classes for handling Symbols in unit FPDbgDwarf}

    TDwarfSectionInfo = record:
        Section : TDwarfSection
        VirtualAddress : QWord
        Size : QWord
        // the virtual size
        RawData : Pointer
    PDwarfSectionInfo = ^ TDwarfSectionInfo

    TDwarfDebugFile = record:
        Sections : array [ TDwarfSection ] of TDwarfSectionInfo
        AddressMapList : TDbgAddressMapList
    PDwarfDebugFile = ^ TDwarfDebugFile

    { TFpThreadWorkerComputeNameHashes }

    TFpThreadWorkerComputeNameHashes = class ( TFpThreadWorkerItem ):
        strict private
        FCU : TDwarfCompilationUnit
        FScanScopeList : TDwarfScopeList
        FReadyToRun : Cardinal
        protected
        procedure DoExecute; override;
        public
        constructor Create ( CU : TDwarfCompilationUnit )
        procedure SetScopeList ( const AScanScopeList : TDwarfScopeList )
        // will queue to run on the 2nd call
        procedure MarkReadyToRun
        // will queue to run on the 2nd call

    { TFpThreadWorkerScanAll }

    TFpThreadWorkerScanAll = class ( TFpThreadWorkerItem ):
        strict private
        FCU : TDwarfCompilationUnit
        FScanScopeList : TDwarfScopeList
        FCompNameHashWorker : TFpThreadWorkerComputeNameHashes
        protected
        procedure DoExecute; override;
        public
        constructor Create ( CU : TDwarfCompilationUnit ; ACompNameHashWorker : TFpThreadWorkerComputeNameHashes )
        function FindCompileUnit ( var AScopeList : TDwarfScopeList ) : TDwarfScopeInfo
        // To be called ONLY before the thread starts
        procedure UpdateScopeList ( var AScopeList : TDwarfScopeList )
        // To be called ONLY before the thread starts

    TWaitRequirement = ( wrScan , wrAddrMap )
    TWaitRequirements = set of TWaitRequirement

    { TDwarfCompilationUnit }

    TDwarfCompilationUnitClass = class of TDwarfCompilationUnit
    TDwarfCompilationUnit = class:
        strict private
        FWaitForScopeScanSection : TWaitableSection
        FWaitForComputeHashesSection : TWaitableSection
        FBuildAddressMapSection : TWaitableSection
        private
        FClassMapInfo : TFpSymbolDwarfClassMapCuInfo
        FOwner : TFpDwarfInfo
        FDebugFile : PDwarfDebugFile
        FDwarfSymbolClassMap : TFpSymbolDwarfClassMap
        FValid : Boolean
        // set if the compilationunit has compile unit tag.

        // --- Header ---
        FLength : QWord
        // length of info
        FVersion : Word
        FHeaderSize : Integer
        FAbbrevOffset : QWord
        FAddressSize : Byte
        // the address size of the target in bytes
        FIsDwarf64 : Boolean
        // Set if the dwarf info in this unit is 64bit
        // ------

        FInfoData : Pointer
        FFileName : String
        FCompDir : String
        FUnitName : String
        FIdentifierCase : Integer
        FLanguageId : Integer
        FProducer : String

        FAbbrevList : TDwarfAbbrevList

        {$IFDEF DwarfTestAccess}
        public
        {$ENDIF}
        // Dwarf 4
        //record end; {array[1..OpcodeBase-1] of Byte}
        // the line info is build incrementy when needed
        // list of state machines to be freed
        FLineInfo : record Header : Pointer ; DataStart : Pointer ; DataEnd : Pointer ; Valid : Boolean ; Version : Word ; Addr64 : Boolean ; AddrSize : Byte ; MinimumInstructionLength : Byte ; MaximumInstructionLength : Byte ; DefaultIsStmt : Boolean ; LineBase : ShortInt ; LineRange : Byte ; StandardOpcodeLengths : array of Byte ; Directories : TStringList ; FileNames : TStringList ; StateMachine : TDwarfLineInfoStateMachine ; StateMachines : TFPObjectList ; end
        {$IFDEF DwarfTestAccess}
        private
        {$ENDIF}
        FInitialStateMachine : TDwarfLineInfoStateMachine

        FAddressMap : TMap
        // Holds a key for each DW_TAG_subprogram / TFpSymbolDwarfDataProc, stores TDwarfAddressInfo
        FAddressMapBuild : Boolean

        FMinPC : TDBGPtr
        // the min and max PC value found in this unit.
        FMaxPC : TDBGPtr
        //
        FFirstScope : TDwarfScopeInfo
        FScopeList : TDwarfScopeList
        FCompUnitScope : TDwarfScopeInfo
        FKnownNameHashes : TKnownNameHashesArray

        FScanAllWorker : TFpThreadWorkerScanAll
        FComputeNameHashesWorker : TFpThreadWorkerComputeNameHashes

        function GetFirstScope : TDwarfScopeInfo; inline;
        procedure DoWaitForScopeScan
        procedure DoWaitForComputeHashes
        procedure BuildAddressMap; inline;
        procedure _Internal_BuildAddressMap
        function GetAddressMap : TMap
        function GetKnownNameHashes : PKnownNameHashesArray; inline;
        function GetUnitName : String
        function ReadTargetAddressFromDwarfSection ( var AData : Pointer ; AIncPointer : Boolean = False ) : TFpDbgMemLocation
        function ReadDwarfSectionOffsetOrLenFromDwarfSection ( var AData : Pointer ; AIncPointer : Boolean = False ) : TFpDbgMemLocation
        protected
        function InitLocateAttributeList ( AEntry : Pointer ; var AList : TAttribPointerList ) : Boolean
        function LocateAttribute ( AEntry : Pointer ; AAttribute : Cardinal ; var AList : TAttribPointerList ; out AAttribPtr : Pointer ; out AForm : Cardinal ) : Boolean
        function LocateAttribute ( AEntry : Pointer ; AAttribute : Cardinal ; out AAttribPtr : Pointer ; out AForm : Cardinal ) : Boolean

        function ReadValue ( AAttribute : Pointer ; AForm : Cardinal ; out AValue : Integer ) : Boolean
        function ReadValue ( AAttribute : Pointer ; AForm : Cardinal ; out AValue : Int64 ) : Boolean
        function ReadValue ( AAttribute : Pointer ; AForm : Cardinal ; out AValue : Cardinal ) : Boolean
        function ReadValue ( AAttribute : Pointer ; AForm : Cardinal ; out AValue : QWord ) : Boolean
        function ReadValue ( AAttribute : Pointer ; AForm : Cardinal ; out AValue : String ) : Boolean
        function ReadValue ( AAttribute : Pointer ; AForm : Cardinal ; out AValue : PChar ) : Boolean
        // Same as: out AValue: String
        function ReadValue ( AAttribute : Pointer ; AForm : Cardinal ; out AValue : TByteDynArray ; AnFormString : Boolean = False ) : Boolean
        // Read a value that contains an address. The address is evaluated using MapAddressToNewValue
        function ReadAddressValue ( AAttribute : Pointer ; AForm : Cardinal ; out AValue : QWord ) : Boolean
        public
        constructor Create ( AOwner : TFpDwarfInfo ; ADebugFile : PDwarfDebugFile ; ADataOffset : QWord ; ALength : QWord ; AVersion : Word ; AAbbrevOffset : QWord ; AAddressSize : Byte ; AIsDwarf64 : Boolean ); virtual;
        destructor Destroy; override;
        // MUST be called, before accessing the CU
        procedure WaitForScopeScan; inline;
        procedure WaitForComputeHashes; inline;
        function GetDefinition ( AAbbrevPtr : Pointer ; out ADefinition : TDwarfAbbrev ) : Boolean; inline;
        procedure BuildLineInfo ( AAddressInfo : PDwarfAddressInfo ; ADoAll : Boolean )
        // On Darwin it could be that the debug-information is not included into the executable by the linker.
        // This function is to map object-file addresses into the corresponding addresses in the executable.
        function MapAddressToNewValue ( AValue : QWord ) : QWord
        // Calculates an address taking the relocation after being loaded (dynamically)
        // into memory into account, based on the library's ImageBase.
        // Conceptually it would be better to let the TDbgLibrary take the relocation
        // into account. But it was chosen to do the relocation during the loading of
        // the Dwarf-information due to performance reasons. And because of consistency
        // with the symbol-information. In which the relocation also takes place while
        // the debug-info is loaded.
        // Get start/end addresses of proc
        function CalculateRelocatedAddress ( AValue : QWord ) : QWord; inline;
        function GetDwarfAddressInfo ( AnAddress : TDBGPtr ; out AnDwarfAddressInfoPtr : PDwarfAddressInfo ) : boolean; inline;
        function GetProcStartEnd ( const AAddress : TDBGPtr ; out AStartPC , AEndPC : TDBGPtr ) : boolean

        function HasAddress ( AAddress : TDbgPtr ; AWaitFor : TWaitRequirements = [ ] ) : Boolean; inline;
        property Valid : Boolean read FValid
        property FileName : String read FFileName
        property UnitName : String read GetUnitName
        property IdentifierCase : Integer read FIdentifierCase
        property LanguageId : Integer read FLanguageId
        property Producer : String read FProducer
        property BaseAddress : TDBGPtr read FMinPC

        property Version : Word read FVersion
        //property AbbrevOffset: QWord read FAbbrevOffset;
        property AddressSize : Byte read FAddressSize
        // the address size of the target in bytes
        (* IsDwarf64, From the spec:
     In the 64-bit DWARF format, all values that
 *** "represent lengths of DWARF sections and offsets relative to the beginning of DWARF sections" ***
     are represented using 64-bits.

     A special convention applies to the initial length field of certain DWARF sections, as well as the CIE and FDE structures,
     so that the 32-bit and 64-bit DWARF formats can coexist and be distinguished within a single linked object.
    *)
        property IsDwarf64 : Boolean read FIsDwarf64
        // Set if the dwarf info in this unit is 64bit
        property Owner : TFpDwarfInfo read FOwner
        property DebugFile : PDwarfDebugFile read FDebugFile

        property DwarfSymbolClassMap : TFpSymbolDwarfClassMap read FDwarfSymbolClassMap
        property ClassMapInfo : TFpSymbolDwarfClassMapCuInfo read FClassMapInfo
        property FirstScope : TDwarfScopeInfo read GetFirstScope

        // public for FpDbgDwarfVerbosePrinter
        property HeaderSize : Integer read FHeaderSize
        property InfoData : Pointer read FInfoData
        property InfoDataLength : QWord read FLength
        // length of info
        property AddressMap : TMap read GetAddressMap
        property AbbrevList : TDwarfAbbrevList read FAbbrevList
        property KnownNameHashes : PKnownNameHashesArray read GetKnownNameHashes
        // Only for TOP-LEVEL entries

    TLineNumberFileMap = specialize TDictionary < AnsiString , PDWarfLineMap >

    { TFpDwarfInfo }

    TFpDwarfInfo = class ( TDbgInfo ):
        strict private
        //TODO: FCompilationUnits sort by start address
        FCompilationUnits : TList
        // any access must be guarded by Item[n].WaitForScopeScan
        FCompilationUnitsByAddr : array of record MinPc , GreatestMaxPC : TDBGPtr ; CU : TDwarfCompilationUnit ; end
        FCompilationUnitsByAddrHighestUnknown : integer
        FCallFrameInformationList : TList
        FWorkQueue : TFpGlobalThreadWorkerQueue
        FFiles : array of TDwarfDebugFile
        private
        FLineNumberMap : TLineNumberFileMap
        FLineNumberMapDone : Boolean
        FImageBase : QWord
        FRelocationOffset : QWord
        function GetCompilationUnit ( AIndex : Integer ) : TDwarfCompilationUnit; inline;
        protected
        function GetCompilationUnitClass : TDwarfCompilationUnitClass; virtual;
        function FindCompilationUnitByOffs ( AOffs : QWord ) : TDwarfCompilationUnit
        function FindDwarfUnitSymbol ( AAddress : TDbgPtr ) : TDbgDwarfSymbolBase; inline;
        public
        constructor Create ( ALoaderList : TDbgImageLoaderList ; AMemManager : TFpDbgMemManager ; AMemModel : TFpDbgMemModel ); override;
        destructor Destroy; override;
        function FindSymbolScope ( ALocationContext : TFpDbgSimpleLocationContext ; AAddress : TDbgPtr = 0 ) : TFpDbgSymbolScope; override;
        function FindDwarfProcSymbol ( AAddress : TDbgPtr ) : TDbgDwarfSymbolBase; inline;
        function FindProcSymbol ( AAddress : TDbgPtr ) : TFpSymbol; override; overload;
        function FindNamedProcSymbol ( const AName : String ; AFlags : TFpProcSearchFlags = [ ] ) : TFpSymbol; override;
        function FindProcStartEndPC ( const AAddress : TDbgPtr ; out AStartPC , AEndPC : TDBGPtr ) : boolean; override;
        function FindLineInfo ( AAddress : TDbgPtr ) : TFpSymbol; override;
        //function FindSymbol(const AName: String): TDbgSymbol; override; overload;
        function FindCallFrameInfo ( AnAddress : TDBGPtr ; out CIE : TDwarfCIE ; out Row : TDwarfCallFrameInformationRow ) : Boolean; virtual;
        function GetLineAddresses ( const AFileName : String ; ALine : Cardinal ; var AResultList : TDBGPtrArray ; AFindSibling : TGetLineAddrFindSibling = fsNone ; AFoundLine : PInteger = nil ; AFoundFilename : PBoolean = nil ; AMaxSiblingDistance : integer = 0 ) : Boolean; override;
        function GetLineAddressMap ( const AFileName : String ) : PDWarfLineMap
        procedure LoadCallFrameInstructions
        function LoadCompilationUnits : Integer
        function HighIndexOfCompilationUnitForAddr ( AnAddr : TDBGPtr ) : integer; inline;
        function CompilationUnitForAddr ( AnAddr : TDBGPtr ; AWaitFor : TWaitRequirements = [ ] ) : TDwarfCompilationUnit
        function CompilationUnitsCount : Integer; inline;
        property CompilationUnits [ AIndex : Integer ] : TDwarfCompilationUnit read GetCompilationUnit

        property ImageBase : QWord read FImageBase
        property RelocationOffset : QWord read FRelocationOffset
        property WorkQueue : TFpGlobalThreadWorkerQueue read FWorkQueue

    TDwarfLocationExpression = class

    { TDwarfLocationStack }

    TDwarfLocationStack = object:
        private
        FList : array of TFpDbgMemLocation
        //TDwarfLocationStackEntry;
        FCount : Integer
        FError : TFpErrorCode
        procedure IncCapacity
        public
        procedure Clear
        function Count : Integer; inline;
        function Pop : TFpDbgMemLocation
        function PopForDeref : TFpDbgMemLocation
        procedure Push ( const AEntry : TFpDbgMemLocation )
        procedure PushCopy ( AFromIndex : Integer )
        procedure PushConst ( const AVal : TDBGPtr )
        procedure PushSignedConst ( const AVal : Int64 ); inline;
        procedure PushTargetMem ( const AVal : TDBGPtr )
        procedure PushTargetRegister ( const ARegNum : Cardinal )
        function Peek : PFpDbgMemLocation
        function PeekForDeref : PFpDbgMemLocation
        function PeekKind : TFpDbgMemLocationType
        // Can be called on empty stack
        function Peek ( AIndex : Integer ) : PFpDbgMemLocation
        procedure Modify ( AIndex : Integer ; const AEntry : TFpDbgMemLocation )
        procedure Copy ( AFromIndex , AIndex : Integer )

    { TDwarfLocationExpression }

    TDwarfLocationExpression = class:
        private
        FContext : TFpDbgLocationContext
        FCurrentObjectAddress : TFpDbgMemLocation
        FFrameBase : TDbgPtr
        FIsDwAtFrameBase : Boolean
        FLastError : TFpError
        FStack : TDwarfLocationStack
        FCU : TDwarfCompilationUnit
        FData : PByte
        FMaxData : PByte
        public
        //TODO: caller keeps data, and determines livetime of data
        constructor Create ( AExpressionData : Pointer ; AMaxCount : Integer ; ACU : TDwarfCompilationUnit ; AContext : TFpDbgLocationContext )
        procedure SetLastError ( ALastError : TFpError )
        procedure Evaluate
        function ResultData : TFpDbgMemLocation
        procedure Push ( const AValue : TFpDbgMemLocation )
        //property  FrameBase: TDbgPtr read FFrameBase write FFrameBase;
        property LastError : TFpError read FLastError
        property Context : TFpDbgLocationContext read FContext write FContext
        // for DW_OP_push_object_address
        property CurrentObjectAddress : TFpDbgMemLocation read FCurrentObjectAddress write FCurrentObjectAddress
        property IsDwAtFrameBase : Boolean read FIsDwAtFrameBase write FIsDwAtFrameBase

function Dbgs ( AInfoData : Pointer ; ACompUnit : TDwarfCompilationUnit ) : String; overload;
function Dbgs ( AScope : TDwarfScopeInfo ; ACompUnit : TDwarfCompilationUnit ) : String; overload;
function Dbgs ( AInfoEntry : TDwarfInformationEntry ; ACompUnit : TDwarfCompilationUnit ) : String; overload;
function DbgsDump ( AScope : TDwarfScopeInfo ; ACompUnit : TDwarfCompilationUnit ) : String; overload;
function GetDwarfSymbolClassMapList : TFpSymbolDwarfClassMapList; inline;
function NameInfoForSearch ( const AName : String ) : TNameSearchInfo

function DW_Form_IsLocationList ( AForm : Cardinal ; ADwarfVersion : integer ) : Boolean

property DwarfSymbolClassMapList : TFpSymbolDwarfClassMapList read GetDwarfSymbolClassMapList

implementation

var
    // FPDBG_DWARF_DATA_WARNINGS,
    FPDBG_DWARF_ERRORS , FPDBG_DWARF_WARNINGS , FPDBG_DWARF_SEARCH , FPDBG_DWARF_VERBOSE , FPDBG_DWARF_VERBOSE_LOAD : PLazLoggerLogGroup

var
    TheDwarfSymbolClassMapList : TFpSymbolDwarfClassMapList = nil
    CachedRtlEvent : PRTLEvent = nil

const
    SCOPE_ALLOC_BLOCK_SIZE = 4096
    // Increase scopelist in steps of

function GetDwarfSymbolClassMapList : TFpSymbolDwarfClassMapList:
    if not Assigned ( TheDwarfSymbolClassMapList ) then:
        TheDwarfSymbolClassMapList := TFpSymbolDwarfClassMapList . Create
    Result := TheDwarfSymbolClassMapList

function NameInfoForSearch ( const AName : String ) : TNameSearchInfo:
    Result . NameLower := UTF8LowerCaseFast ( AName )
    Result . NameUpper := UTF8UpperCaseFast ( AName )
    Result . NameHash := objpas . Hash ( Result . NameUpper ) and $7fff or $8000

function DW_Form_IsLocationList ( AForm : Cardinal ; ADwarfVersion : integer ) : Boolean:
    (* In DWARF V3 the forms DW_FORM_data4 and DW_FORM_data8 were members of either
     class constant or one of the classes lineptr, loclistptr, macptr or rangelistptr,
     depending on context.
     In DWARF V4 DW_FORM_data4 and DW_FORM_data8 are members of class constant in all cases.
     The new DW_FORM_sec_offset replaces their usage for the other classes.
  *)
    Result := ( AForm = DW_FORM_sec_offset ) or ( ( ADwarfVersion < 4 ) and ( AForm in [ DW_FORM_data4 , DW_FORM_data8 ] ) )

function Dbgs ( AInfoData : Pointer ; ACompUnit : TDwarfCompilationUnit ) : String:
    var
        Attrib : Pointer
        Form : Cardinal
        Name : String
        Def : TDwarfAbbrev
    Result := ''

    if ACompUnit . LocateAttribute ( AInfoData , DW_AT_name , Attrib , Form ) then:
        if ( Form = DW_FORM_string ) or ( Form = DW_FORM_strp ) then:
            ACompUnit . ReadValue ( Attrib , Form , Name )

    if ACompUnit . GetDefinition ( AInfoData , Def ) then:
        Result := Format ( 'Tag=%s Name=%s' , [ DwarfTagToString ( Def . tag ) , Name ] )
    else:
        Result := Format ( 'Name=%s' , [ Name ] )

function dbgs ( AScope : TDwarfScopeInfo ; ACompUnit : TDwarfCompilationUnit ) : String:
    if not AScope . IsValid then:
        exit ( 'Invalid-Scope' )
    Result := Format ( 'AScope(Idx=%d %s)' , [ AScope . Index , dbgs ( AScope . Entry , ACompUnit ) ] )

function Dbgs ( AInfoEntry : TDwarfInformationEntry ; ACompUnit : TDwarfCompilationUnit ) : String:
    if AInfoEntry . HasValidScope then:
        Result := Dbgs ( AInfoEntry . FScope , ACompUnit )
    else:
        Result := Dbgs ( AInfoEntry . FInformationEntry , ACompUnit )

function DbgsDump ( AScope : TDwarfScopeInfo ; ACompUnit : TDwarfCompilationUnit ) : String:
    var
        Def : TDwarfAbbrev
        i : Integer
    Result := ''
    if not AScope . IsValid then:
        exit ( 'Invalid-Scope' )

    if ACompUnit . GetDefinition ( AScope . Entry , Def ) then:
        Result := LineEnding
        for i := Def . index to Def . index + Def . count - 1 do:
            Result := Result + DwarfAttributeToString ( ACompUnit . FAbbrevList . EntryPointer [ i ] ^ . Attribute ) + ' ' + DwarfAttributeFormToString ( ACompUnit . FAbbrevList . EntryPointer [ i ] ^ . Form ) + LineEnding

function SkipEntryDataForForm ( var AEntryData : Pointer ; AForm : Cardinal ; AddrSize : Byte ; IsDwarf64 : boolean ; Version : word ) : Boolean; inline:
    var
        UValue : QWord
    Result := True
    case AForm of:
        DW_FORM_addr:
            Inc ( AEntryData , AddrSize )
        DW_FORM_block , DW_FORM_exprloc:
            UValue := ULEB128toOrdinal ( AEntryData )
            Inc ( AEntryData , UValue )
        DW_FORM_block1:
            Inc ( AEntryData , PByte ( AEntryData ) ^ + 1 )
        DW_FORM_block2:
            Inc ( AEntryData , PWord ( AEntryData ) ^ + 2 )
        DW_FORM_block4:
            Inc ( AEntryData , PLongWord ( AEntryData ) ^ + 4 )
        DW_FORM_data1:
            Inc ( AEntryData , 1 )
        DW_FORM_data2:
            Inc ( AEntryData , 2 )
        DW_FORM_data4:
            Inc ( AEntryData , 4 )
        DW_FORM_data8:
            Inc ( AEntryData , 8 )
        DW_FORM_sdata:
            while ( PByte ( AEntryData ) ^ and $80 ) <> 0 do:
                Inc ( AEntryData )
            Inc ( AEntryData )
        DW_FORM_udata:
            while ( PByte ( AEntryData ) ^ and $80 ) <> 0 do:
                Inc ( AEntryData )
            Inc ( AEntryData )
        DW_FORM_flag:
            Inc ( AEntryData , 1 )
        DW_FORM_ref1:
            Inc ( AEntryData , 1 )
        DW_FORM_ref2:
            Inc ( AEntryData , 2 )
        DW_FORM_ref4:
            Inc ( AEntryData , 4 )
        DW_FORM_ref8:
            Inc ( AEntryData , 8 )
        DW_FORM_ref_udata:
            while ( PByte ( AEntryData ) ^ and $80 ) <> 0 do:
                Inc ( AEntryData )
            Inc ( AEntryData )
        DW_FORM_ref_sig8:
            Inc ( AEntryData , 8 )
        // DWARF-5
        // DWARF-5
        DW_FORM_strp , DW_FORM_line_strp , DW_FORM_strp_sup , DW_FORM_sec_offset:
            if IsDwarf64 then:
                Inc ( AEntryData , 8 )
            else:
                Inc ( AEntryData , 4 )
        DW_FORM_ref_addr:
            // In Dwarf-version 3 and higher, the size of a DW_FORM_ref_addr depends
            // on the Dwarf-format. In prior Dwarf-versions it is equal to the
            // Addres-size.
            if Version > 2 then:
                if IsDwarf64 then:
                    Inc ( AEntryData , 8 )
                else:
                    Inc ( AEntryData , 4 )
            else:
                Inc ( AEntryData , AddrSize )
        DW_FORM_string:
            while PByte ( AEntryData ) ^ <> 0 do:
                Inc ( AEntryData )
            Inc ( AEntryData )
        DW_FORM_indirect:
            while AForm = DW_FORM_indirect do:
                AForm := ULEB128toOrdinal ( AEntryData )
            Result := SkipEntryDataForForm ( AEntryData , AForm , AddrSize , IsDwarf64 , Version )
        DW_FORM_flag_present:;
        // No data
        // DWARF-5
        DW_FORM_ref_sup4:
            Inc ( AEntryData , 4 )
        DW_FORM_ref_sup8:
            Inc ( AEntryData , 8 )
        DW_FORM_data16:
            Inc ( AEntryData , 16 )
        DW_FORM_implicit_const:;
        // no inc => the value is in the attrib-spec (after the form)
        DW_FORM_loclistx , DW_FORM_rnglistx:
            ULEB128toOrdinal ( AEntryData )
        DW_FORM_strx:
            ULEB128toOrdinal ( AEntryData )
        DW_FORM_strx1:
            inc ( AEntryData , 1 )
        DW_FORM_strx2:
            inc ( AEntryData , 2 )
        DW_FORM_strx3:
            inc ( AEntryData , 3 )
        DW_FORM_strx4:
            inc ( AEntryData , 4 )
        DW_FORM_addrx:
            ULEB128toOrdinal ( AEntryData )
        DW_FORM_addrx1:
            inc ( AEntryData , 1 )
        DW_FORM_addrx2:
            inc ( AEntryData , 2 )
        DW_FORM_addrx3:
            inc ( AEntryData , 3 )
        DW_FORM_addrx4:
            inc ( AEntryData , 4 )
        else:
            DebugLn ( FPDBG_DWARF_WARNINGS , [ 'Error: Unknown Form: ' , AForm ] )
            Result := False

{ TFpSymbolDwarfClassMap }

class function TFpSymbolDwarfClassMap . GetInstanceForCompUnit ( ACU : TDwarfCompilationUnit ) : TFpSymbolDwarfClassMap:
    Result := DoGetInstanceForCompUnit ( ACU , nil )

class procedure TFpSymbolDwarfClassMap . FreeAllInstances:
    var
        pm , next : TFpSymbolDwarfClassMap
    pm := GetExistingClassMap ^
    while pm <> nil do:
        next := pm . NextExistingClassMap
        pm . Destroy
        pm := next
    GetExistingClassMap ^ := nil

function TFpSymbolDwarfClassMap . IgnoreCfiStackEnd : boolean:
    Result := False

constructor TFpSymbolDwarfClassMap . Create ( ACU : TDwarfCompilationUnit ; AHelperData : Pointer ):
    inherited Create

procedure TFpSymbolDwarfClassMap . InitCompUnit ( ACU : TDwarfCompilationUnit ; var AClassMapInfo : TFpSymbolDwarfClassMapCuInfo ):
    //

function TFpSymbolDwarfClassMap . CanHandleCompUnit ( ACU : TDwarfCompilationUnit ; AHelperData : Pointer ) : Boolean:
    Result := True

class function TFpSymbolDwarfClassMap . DoGetInstanceForCompUnit ( ACU : TDwarfCompilationUnit ; AHelperData : Pointer ) : TFpSymbolDwarfClassMap:
    var
        pm : PFpDwarfSymbolClassMap
    pm := GetExistingClassMap
    while pm ^ <> nil do:
        if pm ^ . CanHandleCompUnit ( ACU , AHelperData ) then:
            exit ( pm ^ )
        pm := @ pm ^ . NextExistingClassMap
    Result := Self . Create ( ACU , AHelperData )
    pm ^ := Result

{ TLEB128PreFixTree }

procedure TLEB128PreFixTree . SetCapacity ( ACapacity : integer ):
    FDataGrowStep := Min ( 512 , Max ( 64 , ACapacity ) )
    FTableListGrowStep := Min ( 32 , Max ( 4 , ACapacity div 128 ) )
    //debugln(['TLEB128PreFixTree.SetCapacity ', ACapacity, '  ', FDataGrowStep, ' ', FTableListGrowStep]);

    SetLength ( FTableList , 1 )
    //FTableListGrowStep div 2);
    SetLength ( FTableListGaps , 1 )
    //FTableListGrowStep div 2);
    SetLength ( FEndTableData , FDataGrowStep div 4 )

    FTableList [ 0 ] . LeadLow := 255
    FTableList [ 0 ] . LeadHigh := 0
    FTableList [ 0 ] . EndLow := 255
    FTableList [ 0 ] . EndHigh := 0

    FTableListGaps [ 0 ] . LeadTable := 0
    FTableListGaps [ 0 ] . EndTable := 0

    FLeadTableNextFreeIndex := 0
    // first 16 are reserved
    FEndTableNextFreeIndex := 0
    FTableListNextFreeIndex := 1

procedure TLEB128PreFixTree . Finish:
    //debugln(['TLEB128PreFixTree.Finish ',' t:', Length(FTableList) ,' => ', FTableListNextFreeIndex,' p:', Length(FLeadTableData) ,' => ', FLeadTableNextFreeIndex,' e:', Length(FEndTableData) ,' => ', FEndTableNextFreeIndex]);
    dec ( FLeadTableNextFreeIndex , FTableListGaps [ FTableListNextFreeIndex - 1 ] . LeadTable )
    dec ( FEndTableNextFreeIndex , FTableListGaps [ FTableListNextFreeIndex - 1 ] . EndTable )
    SetLength ( FTableList , FTableListNextFreeIndex )
    SetLength ( FLeadTableData , FLeadTableNextFreeIndex )
    SetLength ( FEndTableData , FEndTableNextFreeIndex )
    // TODO: clear gaps
    SetLength ( FTableListGaps , 0 )

function TLEB128PreFixTree . AddLeb128FromPointer ( APointer : Pointer ; const AData : TDwarfAbbrev ) : Pointer:
    var
        TableListLen : Integer

    procedure AllocLeadTableIndexes ( AnAmount : Integer ); inline:
        inc ( FLeadTableNextFreeIndex , AnAmount )
        if Length ( FLeadTableData ) < FLeadTableNextFreeIndex then:
            SetLength ( FLeadTableData , FLeadTableNextFreeIndex + FDataGrowStep )
            //debugln(['IncreaseLeadTableListSize ', DbgS(self), ' ', FLeadTableNextFreeIndex ]);

    procedure AllocEndTableIndexes ( AnAmount : Integer ); inline:
        inc ( FEndTableNextFreeIndex , AnAmount )
        if Length ( FEndTableData ) < FEndTableNextFreeIndex then:
            SetLength ( FEndTableData , FEndTableNextFreeIndex + FDataGrowStep )
            //debugln(['IncreaseEndTableListSize ', DbgS(self), ' ', FEndTableNextFreeIndex ]);

    function NewEntryInTableList : Cardinal; inline:
        if FTableListNextFreeIndex >= TableListLen then:
            //debugln(['inc(TableListLen, 512) ', DbgS(self), ' ', TableListLen]);
            inc ( TableListLen , FTableListGrowStep )
            SetLength ( FTableList , TableListLen )
            SetLength ( FTableListGaps , TableListLen )

        Result := FTableListNextFreeIndex
        FTableList [ Result ] . LeadLow := 255
        FTableList [ Result ] . LeadHigh := 0
        FTableList [ Result ] . EndLow := 255
        FTableList [ Result ] . EndHigh := 0
        FTableListGaps [ Result ] . LeadTable := 0
        FTableListGaps [ Result ] . EndTable := 0
        inc ( FTableListNextFreeIndex )

    procedure AppendToLeadTable ( ATableListIndex : Cardinal ; AEntry : PLeb128TableEntry ; ALeadByte : Byte ; ATarget : Cardinal ):
        //inline;
        var
            GapAvail , ANeeded : Integer
            AtEnd : Boolean
            i , NewIndex : Cardinal
        if AEntry ^ . LeadLow > AEntry ^ . LeadHigh then:
            // empty table // create new
            AEntry ^ . LeadLow := ALeadByte
            AEntry ^ . LeadIndex := FLeadTableNextFreeIndex
            AllocLeadTableIndexes ( 16 )
            FTableListGaps [ ATableListIndex ] . LeadTable := 15
            // 16-1
        else:
            // append to existing
            GapAvail := FTableListGaps [ ATableListIndex ] . LeadTable
            assert ( AEntry ^ . LeadIndex + AEntry ^ . LeadHigh - AEntry ^ . LeadLow + 1 + GapAvail <= FLeadTableNextFreeIndex )
            AtEnd := AEntry ^ . LeadIndex + AEntry ^ . LeadHigh - AEntry ^ . LeadLow + 1 + GapAvail = FLeadTableNextFreeIndex
            ANeeded := ALeadByte - AEntry ^ . LeadHigh

            if ANeeded <= GapAvail then:
                dec ( FTableListGaps [ ATableListIndex ] . LeadTable , ANeeded )
            else if AtEnd then:
                AllocLeadTableIndexes ( ANeeded + 16 )
                FTableListGaps [ ATableListIndex ] . LeadTable := 16
            else:
                // Todo deal with the GAP at the old location
                i := AEntry ^ . LeadHigh - AEntry ^ . LeadLow + 1
                // Current Size
                NewIndex := FLeadTableNextFreeIndex
                //DebugLn(['MOVING LEAD', DbgS(self), ' From: ', AEntry^.LeadIndex, ' To: ', NewIndex] );
                AllocLeadTableIndexes ( i + ANeeded + 16 )
                move ( FLeadTableData [ AEntry ^ . LeadIndex ] , FLeadTableData [ NewIndex ] , i * SizeOf ( FLeadTableData [ 0 ] ) )
                AEntry ^ . LeadIndex := NewIndex
                FTableListGaps [ ATableListIndex ] . LeadTable := 16
        // append to existing

        AEntry ^ . LeadHigh := ALeadByte
        i := AEntry ^ . LeadIndex + ALeadByte - AEntry ^ . LeadLow
        FLeadTableData [ i ] := ATarget

    procedure PrependToLeadTable ( ATableListIndex : Cardinal ; AEntry : PLeb128TableEntry ; ALeadByte : Byte ; ATarget : Cardinal ):
        //inline;
        var
            GapAvail , ANeeded : Integer
            AtEnd : Boolean
            i , NewIndex : Cardinal
        Assert ( AEntry ^ . LeadLow <= AEntry ^ . LeadHigh , 'emty table must be handled by append' )
        GapAvail := FTableListGaps [ ATableListIndex ] . LeadTable
        assert ( AEntry ^ . LeadIndex + AEntry ^ . LeadHigh - AEntry ^ . LeadLow + 1 + GapAvail <= FLeadTableNextFreeIndex )
        AtEnd := AEntry ^ . LeadIndex + AEntry ^ . LeadHigh - AEntry ^ . LeadLow + 1 + GapAvail = FLeadTableNextFreeIndex
        ANeeded := AEntry ^ . LeadLow - ALeadByte

        if ( ANeeded <= GapAvail ) or AtEnd then:
            if ( ANeeded > GapAvail ) then:
                AllocLeadTableIndexes ( ANeeded + 16 )
                FTableListGaps [ ATableListIndex ] . LeadTable := 16
            else:
                dec ( FTableListGaps [ ATableListIndex ] . LeadTable , ANeeded )
            NewIndex := AEntry ^ . LeadIndex + ANeeded
            i := AEntry ^ . LeadHigh - AEntry ^ . LeadLow + 1
            // Current size
            move ( FLeadTableData [ AEntry ^ . LeadIndex ] , FLeadTableData [ NewIndex ] , i * SizeOf ( FLeadTableData [ 0 ] ) )
            FillByte ( FLeadTableData [ AEntry ^ . LeadIndex + 1 ] , Min ( i , ANeeded - 1 ) * SizeOf ( FLeadTableData [ 0 ] ) , 0 )
        else:
            // Todo deal with the GAP at the old location
            i := AEntry ^ . LeadHigh - AEntry ^ . LeadLow + 1
            // Current Size
            NewIndex := FLeadTableNextFreeIndex
            //DebugLn(['MOVING LEAD', DbgS(self), ' From: ', AEntry^.LeadIndex, ' To: ', NewIndex] );
            AllocLeadTableIndexes ( i + ANeeded + 16 )
            move ( FLeadTableData [ AEntry ^ . LeadIndex ] , FLeadTableData [ NewIndex + ANeeded ] , i * SizeOf ( FLeadTableData [ 0 ] ) )
            // FillByte only neede, if gap will be reclaimed
            //FillByte(FLeadTableData[AEntry^.LeadIndex], i * SizeOf(FLeadTableData[0]), 0);
            AEntry ^ . LeadIndex := NewIndex
            FTableListGaps [ ATableListIndex ] . LeadTable := 16

        AEntry ^ . LeadLow := ALeadByte
        FLeadTableData [ AEntry ^ . LeadIndex ] := ATarget

    {Pointer}
    procedure AppendToEndTable ( ATableListIndex : Cardinal ; AEntry : PLeb128TableEntry ; ALeadByte : Byte ; const AData : TDwarfAbbrev ):
        //inline;
        var
            GapAvail , ANeeded : Integer
            AtEnd : Boolean
            i , NewIndex : Cardinal
        if AEntry ^ . EndLow > AEntry ^ . EndHigh then:
            // empty table // create new
            AEntry ^ . EndLow := ALeadByte
            AEntry ^ . EndIndex := FEndTableNextFreeIndex
            AllocEndTableIndexes ( 16 )
            FTableListGaps [ ATableListIndex ] . EndTable := 15
            // 16-1
        else:
            // append to existing
            GapAvail := FTableListGaps [ ATableListIndex ] . EndTable
            assert ( Int64 ( AEntry ^ . EndIndex ) + Int64 ( AEntry ^ . LeadHigh ) - Int64 ( AEntry ^ . LeadLow ) + 1 + GapAvail <= FEndTableNextFreeIndex )
            AtEnd := Int64 ( AEntry ^ . EndIndex ) + Int64 ( AEntry ^ . EndHigh ) - Int64 ( AEntry ^ . EndLow ) + 1 + GapAvail = FEndTableNextFreeIndex
            ANeeded := ALeadByte - AEntry ^ . EndHigh

            if ANeeded <= GapAvail then:
                dec ( FTableListGaps [ ATableListIndex ] . EndTable , ANeeded )
            else if AtEnd then:
                AllocEndTableIndexes ( ANeeded + 16 )
                FTableListGaps [ ATableListIndex ] . EndTable := 16
            else:
                // Todo deal with the GAP at the old location
                i := AEntry ^ . EndHigh - AEntry ^ . EndLow + 1
                // Current Size
                NewIndex := FEndTableNextFreeIndex
                //DebugLn(['MOVING END',  DbgS(self), ' From: ', AEntry^.EndIndex, ' To: ', NewIndex ]);
                AllocEndTableIndexes ( i + ANeeded + 16 )
                move ( FEndTableData [ AEntry ^ . EndIndex ] , FEndTableData [ NewIndex ] , i * SizeOf ( FEndTableData [ 0 ] ) )
                AEntry ^ . EndIndex := NewIndex
                FTableListGaps [ ATableListIndex ] . EndTable := 16
        // append to existing

        AEntry ^ . EndHigh := ALeadByte
        i := AEntry ^ . EndIndex + ALeadByte - AEntry ^ . EndLow
        FEndTableData [ i ] := AData

    procedure PrependToEndTable ( ATableListIndex : Cardinal ; AEntry : PLeb128TableEntry ; AEndByte : Byte ; const AData : TDwarfAbbrev ):
        //inline;
        var
            GapAvail , ANeeded : Integer
            AtEnd : Boolean
            i , NewIndex : Cardinal
        Assert ( AEntry ^ . EndLow <= AEntry ^ . EndHigh , 'emty table must be handled by append' )
        GapAvail := FTableListGaps [ ATableListIndex ] . EndTable
        assert ( AEntry ^ . EndIndex + AEntry ^ . EndHigh - AEntry ^ . EndLow + 1 + GapAvail <= FEndTableNextFreeIndex )
        AtEnd := AEntry ^ . EndIndex + AEntry ^ . EndHigh - AEntry ^ . EndLow + 1 + GapAvail = FEndTableNextFreeIndex
        ANeeded := AEntry ^ . EndLow - AEndByte

        if ( ANeeded <= GapAvail ) or AtEnd then:
            if ( ANeeded > GapAvail ) then:
                AllocEndTableIndexes ( ANeeded + 16 )
                FTableListGaps [ ATableListIndex ] . EndTable := 16
            else:
                dec ( FTableListGaps [ ATableListIndex ] . EndTable , ANeeded )
            NewIndex := AEntry ^ . EndIndex + ANeeded
            i := AEntry ^ . EndHigh - AEntry ^ . EndLow + 1
            // Current size
            move ( FEndTableData [ AEntry ^ . EndIndex ] , FEndTableData [ NewIndex ] , i * SizeOf ( FEndTableData [ 0 ] ) )
            FillByte ( FEndTableData [ AEntry ^ . EndIndex + 1 ] , Min ( i , ANeeded - 1 ) * SizeOf ( FEndTableData [ 0 ] ) , 0 )
        else:
            // Todo deal with the GAP at the old location
            i := AEntry ^ . EndHigh - AEntry ^ . EndLow + 1
            // Current Size
            NewIndex := FEndTableNextFreeIndex
            //DebugLn(['MOVING END', DbgS(self), ' From: ', AEntry^.EndIndex, ' To: ', NewIndex] );
            AllocEndTableIndexes ( i + ANeeded + 16 )
            move ( FEndTableData [ AEntry ^ . EndIndex ] , FEndTableData [ NewIndex + ANeeded ] , i * SizeOf ( FEndTableData [ 0 ] ) )
            // FillByte only neede, if gap will be reclaimed
            //FillByte(FEndTableData[AEntry^.EndIndex], i * SizeOf(FEndTableData[0]), 0);
            AEntry ^ . EndIndex := NewIndex
            FTableListGaps [ ATableListIndex ] . EndTable := 16

        AEntry ^ . EndLow := AEndByte
        FEndTableData [ AEntry ^ . EndIndex ] := AData

    var
        LEB128 : PByte
        b : Byte
        TableListIndex : Integer
        e : PLeb128TableEntry
        i , NewIdx : Cardinal
    LEB128 := APointer
    i := 16
    // Just an abort condition, for malformed data.
    while ( LEB128 ^ >= 128 ) do:
        inc ( LEB128 )
        dec ( i )
        if i = 0 then:
            DebugLn ( FPDBG_DWARF_WARNINGS , [ 'ENDLESS LEB128' ] )
            exit ( nil )
    Result := LEB128 + 1

    TableListIndex := 0
    TableListLen := Length ( FTableList )

    while ( LEB128 > APointer ) and ( ( LEB128 ^ and $7f ) = 0 ) do:
        dec ( LEB128 )

    // LeadByte
    while LEB128 > APointer do:
        b := LEB128 ^ and $7f

        Assert ( TableListIndex < TableListLen )
        e := @ FTableList [ TableListIndex ]
        if ( b > e ^ . LeadHigh ) or ( e ^ . LeadHigh < e ^ . LeadLow ) then:
            NewIdx := NewEntryInTableList
            e := @ FTableList [ TableListIndex ]
            AppendToLeadTable ( TableListIndex , e , b , NewIdx )
            TableListIndex := NewIdx
        else if ( b < e ^ . LeadLow ) then:
            NewIdx := NewEntryInTableList
            e := @ FTableList [ TableListIndex ]
            PrependToLeadTable ( TableListIndex , e , b , NewIdx )
            TableListIndex := NewIdx
        else:
            // existing entry
            i := e ^ . LeadIndex + b - e ^ . LeadLow
            TableListIndex := FLeadTableData [ i ]
            if TableListIndex = 0 then:
                // not yet assigned (not allowed to point back to 0)
                TableListIndex := NewEntryInTableList
                FLeadTableData [ i ] := TableListIndex

        dec ( LEB128 )

    // EndByte
    //if AData = nil then AData := LEB128;
    Assert ( TableListIndex < TableListLen )
    b := LEB128 ^ and $7f
    e := @ FTableList [ TableListIndex ]
    if ( b > e ^ . EndHigh ) or ( e ^ . EndHigh < e ^ . EndLow ) then:
        AppendToEndTable ( TableListIndex , e , b , AData )
    else if ( b < e ^ . EndLow ) then:
        PrependToEndTable ( TableListIndex , e , b , AData )
    else:
        // in existingc range
        i := e ^ . EndIndex + b - e ^ . EndLow
        //assert(FEndTableData[i] = nil, 'Duplicate LEB128');
        FEndTableData [ i ] := AData

function TLEB128PreFixTree . FindLe128bFromPointer ( APointer : Pointer ; out AData : PDwarfAbbrev ) : Pointer:
    var
        LEB128 : PByte
        b : Byte
        TableListIndex : Integer
        e : PLeb128TableEntry
        i : Cardinal
        TableListLen : Integer
        LEB128End : PByte
    AData := nil
    Result := nil

    TableListLen := Length ( FTableList )
    if TableListLen = 0 then:
        exit

    LEB128 := APointer
    i := 16
    // Just an abort condition, for malformed data.
    while ( LEB128 ^ >= 128 ) do:
        inc ( LEB128 )
        dec ( i )
        if i = 0 then:
            DebugLn ( FPDBG_DWARF_WARNINGS , [ 'ENDLESS LEB128' ] )
            exit
    LEB128End := LEB128

    while ( LEB128 > APointer ) and ( ( LEB128 ^ and $7f ) = 0 ) do:
        dec ( LEB128 )

    TableListIndex := 0
    // LeadByte
    while LEB128 > APointer do:
        b := LEB128 ^ and $7f

        Assert ( TableListIndex < TableListLen )
        e := @ FTableList [ TableListIndex ]
        if ( b > e ^ . LeadHigh ) or ( b < e ^ . LeadLow ) then:
            //debugln('1 OUT OF RANGE / NOT FOUND!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!');
            exit
        else:
            TableListIndex := FLeadTableData [ e ^ . LeadIndex + b - e ^ . LeadLow ]
            if TableListIndex = 0 then:
                // not yet assigned (not allowed to point back to 0)
                //debugln('3 OUT OF RANGE / NOT FOUND!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!');
                exit

        dec ( LEB128 )

    // EndByte
    Assert ( TableListIndex < TableListLen )
    b := LEB128 ^ and $7f
    e := @ FTableList [ TableListIndex ]
    if ( b > e ^ . EndHigh ) or ( b < e ^ . EndLow ) then:
        //debugln('4 OUT OF RANGE / NOT FOUND!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!');
        exit
    else:
        i := e ^ . EndIndex + b - e ^ . EndLow
        //assert(FEndTableData[i] = nil, 'Duplicate LEB128');
        AData := @ FEndTableData [ i ]
        if AData ^ . tag > 0 then:
            // tag 0 does not exist
            Result := LEB128End + 1

function TLEB128PreFixTree . FindLe128bFromPointer ( APointer : Pointer ; out AData : TDwarfAbbrev ) : Pointer:
    var
        p : PDwarfAbbrev
    Result := FindLe128bFromPointer ( APointer , p )
    if p = nil then:
        AData . index := - 1
        AData . tag := 0
        AData . count := 0
        AData . flags := [ ]
    else:
        AData := p ^

{ TDwarfAbbrevList }

function TDwarfAbbrevList . GetEntryPointer ( AIndex : Integer ) : PDwarfAbbrevEntry:
    Result := @ FDefinitions [ AIndex ]

procedure TDwarfAbbrevList . LoadAbbrevs ( AnAbbrevDataPtr : Pointer ):
    procedure MakeRoom ( AMinSize : Integer ):
        var
            len : Integer
        len := Length ( FDefinitions )
        if len > AMinSize then:
            Exit
        if len > $4000 then:
            Inc ( len , $4000 )
        else:
            len := len * 2
        SetLength ( FDefinitions , len )
    var
        p : Pointer
        Def : TDwarfAbbrev
        Def2 : PDwarfAbbrev
        abbrev , attrib , form : Cardinal
        n : Integer
        CurAbbrevIndex : Integer
        DbgVerbose : Boolean
        f : TDwarfAbbrevFlags
    FValid := False
    abbrev := 0
    CurAbbrevIndex := 0
    DbgVerbose := ( FPDBG_DWARF_VERBOSE_LOAD <> nil ) and ( FPDBG_DWARF_VERBOSE_LOAD ^ . Enabled )

    while ( pbyte ( AnAbbrevDataPtr ) < FAbbrDataEnd ) and ( pbyte ( AnAbbrevDataPtr ) ^ <> 0 ) do:
        p := AnAbbrevDataPtr
        abbrev := ULEB128toOrdinal ( pbyte ( AnAbbrevDataPtr ) )
        Def . tag := ULEB128toOrdinal ( pbyte ( AnAbbrevDataPtr ) )

        {$IFDEF USE_ABBREV_TMAP}
        if FMap . HasId ( abbrev ) {$ELSE} if FindLe128bFromPointer ( p , Def2 ) <> nil {$Endif} then:
            DebugLn ( FPDBG_DWARF_WARNINGS , [ 'Duplicate abbrev=' , abbrev , ' found. Ignoring....' ] )
            while pword ( AnAbbrevDataPtr ) ^ <> 0 do:
                Inc ( pword ( AnAbbrevDataPtr ) )
            Inc ( pword ( AnAbbrevDataPtr ) )
            Continue

        if DbgVerbose then:
            DebugLn ( FPDBG_DWARF_VERBOSE_LOAD , [ ' abbrev: ' , abbrev ] )
            DebugLn ( FPDBG_DWARF_VERBOSE_LOAD , [ ' tag: ' , Def . tag , '=' , DwarfTagToString ( Def . tag ) ] )
            DebugLn ( FPDBG_DWARF_VERBOSE_LOAD , [ ' children:' , pbyte ( AnAbbrevDataPtr ) ^ , '=' , DwarfChildrenToString ( pbyte ( AnAbbrevDataPtr ) ^ ) ] )
        if pbyte ( AnAbbrevDataPtr ) ^ = DW_CHILDREN_yes then:
            f := [ dafHasChildren ]
        else:
            f := [ ]
        Inc ( pbyte ( AnAbbrevDataPtr ) )

        n := 0
        Def . Index := CurAbbrevIndex

        while pword ( AnAbbrevDataPtr ) ^ <> 0 do:
            attrib := ULEB128toOrdinal ( pbyte ( AnAbbrevDataPtr ) )
            if attrib = DW_AT_name then:
                Include ( f , dafHasName )
            else if attrib = DW_AT_artificial then:
                Include ( f , dafHasArtifical )
            else if attrib = DW_AT_low_pc then:
                Include ( f , dafHasLowAddr )
            else if attrib = DW_AT_start_scope then:
                Include ( f , dafHasStartScope )
            else if attrib = DW_AT_abstract_origin then:
                Include ( f , dafHasAbstractOrigin )

            form := ULEB128toOrdinal ( pbyte ( AnAbbrevDataPtr ) )
            if form = DW_FORM_implicit_const then:
                SLEB128toOrdinal ( pbyte ( AnAbbrevDataPtr ) )
            // read the implicit constant
            if form > DW_FORM_MAX then:
                DebugLn ( FPDBG_DWARF_WARNINGS , [ 'Unknown FW_FORM: ' , form , ' found. Aborting' ] )
                exit

            MakeRoom ( CurAbbrevIndex + 1 )
            FDefinitions [ CurAbbrevIndex ] . Attribute := attrib
            FDefinitions [ CurAbbrevIndex ] . Form := form
            Inc ( CurAbbrevIndex )

            if DbgVerbose then:
                DebugLn ( FPDBG_DWARF_VERBOSE_LOAD , [ ' [' , n , '] attrib: ' , attrib , '=' , DwarfAttributeToString ( attrib ) , ', form: ' , form , '=' , DwarfAttributeFormToString ( form ) ] )
            Inc ( n )
        Def . Count := n
        Def . flags := f
        {$IFDEF USE_ABBREV_TMAP}
        FMap . Add ( abbrev , Def )
        {$ELSE}
        AddLeb128FromPointer ( p , Def )
        {$Endif}

        Inc ( pword ( AnAbbrevDataPtr ) )
    FValid := True

constructor TDwarfAbbrevList . Create ( AnAbbrData , AnAbbrDataEnd : Pointer ; AnAbbrevOffset , AInfoLen : QWord ):
    inherited Create
    FAbbrDataEnd := AnAbbrDataEnd
    {$IFDEF USE_ABBREV_TMAP}
    FMap := TMap . Create ( itu4 , SizeOf ( TDwarfAbbrev ) )
    {$ELSE}
    SetCapacity ( AInfoLen div 16 + 1 )
    {$Endif}
    SetLength ( FDefinitions , 256 )
    LoadAbbrevs ( AnAbbrData + AnAbbrevOffset )
    {$IFnDEF USE_ABBREV_TMAP}
    Finish
    {$Endif}

destructor TDwarfAbbrevList . Destroy:
    {$IFDEF USE_ABBREV_TMAP}
    FreeAndNil ( FMap )
    {$Endif}
    inherited Destroy

{$IFDEF USE_ABBREV_TMAP}
function TDwarfAbbrevList . FindLe128bFromPointer ( AnAbbrevPtr : Pointer ; out AData : TDwarfAbbrev ) : Pointer:
    Result := AnAbbrevPtr
    if not FMap . GetData ( ULEB128toOrdinal ( Result ) , AData ) then:
        Result := nil
{$Endif}

{ TDwarfScopeInfo }

procedure TDwarfScopeInfo . Init ( AScopeListPtr : PDwarfScopeList ):
    FIndex := - 1
    FScopeListPtr := AScopeListPtr

function TDwarfScopeInfo . IsEqual ( AnOther : TDwarfScopeInfo ) : Boolean:
    Result := IsValid and AnOther . IsValid and ( FIndex = AnOther . FIndex )

function TDwarfScopeInfo . IsValid : Boolean:
    Result := FIndex >= 0

function TDwarfScopeInfo . GetNextIndex : Integer:
    var
        l : Integer
        p : PDwarfScopeInfoRec
    Result := - 1
    if ( not IsValid ) or ( FScopeListPtr ^ . HighestKnown = FIndex ) then:
        exit
    // Use pointer, to avoid calculating the index twice
    p := @ FScopeListPtr ^ . List [ FIndex + 1 ]
    Result := p ^ . Link
    assert ( Result <= FScopeListPtr ^ . HighestKnown )
    if ( Result > FIndex + 1 ) then:
        // Index+1 is First Child, with pointer to Next
        exit

    l := ( p - 1 ) ^ . Link
    // GetParent  (or -1 for toplevel)
    assert ( l <= FScopeListPtr ^ . HighestKnown )
    if l > Index then:
        l := Index - 1
    // This is a first child, make l = parent
    if ( Result = l ) then:
        // Index + 1 has same parent
        Result := Index + 1
        exit

    Result := - 1

function TDwarfScopeInfo . GetNext : TDwarfScopeInfo:
    Result . Init ( FScopeListPtr )
    if IsValid then:
        Result . Index := GetNextIndex

function TDwarfScopeInfo . GetEntry : Pointer:
    Result := nil
    if IsValid then:
        Result := FScopeListPtr ^ . List [ FIndex ] . Entry

function TDwarfScopeInfo . HasChild : Boolean:
    var
        l2 : Integer
    Result := ( IsValid ) and ( FScopeListPtr ^ . HighestKnown > FIndex )
    if not Result then:
        exit
    l2 := FScopeListPtr ^ . List [ FIndex + 1 ] . Link
    assert ( l2 <= FScopeListPtr ^ . HighestKnown )
    // Index+1 is First Child, with pointer to Next
    Result := ( l2 > FIndex + 1 ) or ( l2 = FIndex )
    // Index+1 is First Child, with pointer to parent (self)

function TDwarfScopeInfo . GetChild : TDwarfScopeInfo:
    Result . Init ( FScopeListPtr )
    if HasChild then:
        Result . Index := FIndex + 1
        assert ( Result . Parent . Index = FIndex , 'child has self as parent' )

function TDwarfScopeInfo . GetChildIndex : Integer:
    if HasChild then:
        Result := FIndex + 1
    else:
        Result := - 1

function TDwarfScopeInfo . GetCurrent : PDwarfScopeInfoRec:
    Result := nil
    if IsValid then:
        Result := @ FScopeListPtr ^ . List [ FIndex ]

function TDwarfScopeInfo . GetParent : TDwarfScopeInfo:
    var
        l : Integer
    Result . Init ( FScopeListPtr )
    if not IsValid then:
        exit
    l := FScopeListPtr ^ . List [ FIndex ] . Link
    // GetParent  (or -1 for toplevel)
    assert ( l <= FScopeListPtr ^ . HighestKnown )
    if l > Index then:
        l := Index - 1
    // This is a first child, make l = parent
    Result . Index := l

function TDwarfScopeInfo . GetParentIndex : Integer:
    Result := - 1
    if not IsValid then:
        exit
    Result := FScopeListPtr ^ . List [ FIndex ] . Link
    // GetParent  (or -1 for toplevel)
    assert ( Result <= FScopeListPtr ^ . HighestKnown )
    if Result > Index then:
        Result := Index - 1
    // This is a first child, make l = parent

procedure TDwarfScopeInfo . SetIndex ( AIndex : Integer ):
    if ( AIndex >= 0 ) and ( AIndex <= FScopeListPtr ^ . HighestKnown ) then:
        FIndex := AIndex
    else:
        FIndex := - 1

function TDwarfScopeInfo . HasParent : Boolean:
    var
        l : Integer
    Result := ( IsValid )
    if not Result then:
        exit
    l := FScopeListPtr ^ . List [ FIndex ] . Link
    assert ( l <= FScopeListPtr ^ . HighestKnown )
    Result := ( l >= 0 )

function TDwarfScopeInfo . HasNext : Boolean:
    var
        l , l2 : Integer
    Result := ( IsValid ) and ( FScopeListPtr ^ . HighestKnown > FIndex )
    if not Result then:
        exit
    l2 := FScopeListPtr ^ . List [ FIndex + 1 ] . Link
    assert ( l2 <= FScopeListPtr ^ . HighestKnown )
    Result := ( l2 > FIndex + 1 )
    // Index+1 is First Child, with pointer to Next
    if Result then:
        exit

    l := FScopeListPtr ^ . List [ FIndex ] . Link
    // GetParent  (or -1 for toplevel)
    assert ( l <= FScopeListPtr ^ . HighestKnown )
    if l > Index then:
        l := Index - 1
    // This is a first child, make l = parent
    Result := ( l2 = l )
    // Index + 1 has same parent

procedure TDwarfScopeInfo . GoParent:
    var
        l : Integer
    if not IsValid then:
        exit
    l := FScopeListPtr ^ . List [ FIndex ] . Link
    // GetParent  (or -1 for toplevel)
    assert ( l <= FScopeListPtr ^ . HighestKnown )
    if l > Index then:
        l := Index - 1
    // This is a first child, make l = parent
    FIndex := l

procedure TDwarfScopeInfo . GoNext:
    FIndex := GetNextIndex

procedure TDwarfScopeInfo . GoChild:
    if HasChild then:
        FIndex := FIndex + 1
    else:
        FIndex := - 1

{ TDwarfScopeList }

function TDwarfScopeList . CreateScopeForEntry ( AEntry : Pointer ; ALink : Integer ) : Integer:
    inc ( FHighestKnown )
    Result := HighestKnown
    if Result >= Length ( List ) then:
        SetLength ( FList , Result + SCOPE_ALLOC_BLOCK_SIZE )
    FList [ Result ] . Entry := AEntry
    FList [ Result ] . Link := ALink

function TDwarfScopeList . CreateNextForEntry ( AScope : TDwarfScopeInfo ; AEntry : Pointer ) : Integer:
    var
        l : Integer
    assert ( AScope . IsValid , 'Creating Child for invalid scope' )
    assert ( AScope . NextIndex < 0 , 'Next already set' )
    l := List [ AScope . Index ] . Link
    // GetParent (or -1 for toplevel)
    assert ( l <= HighestKnown )
    if l > AScope . Index then:
        l := AScope . Index - 1
    // This is a first child, make l = parent
    Result := CreateScopeForEntry ( AEntry , l )
    if Result > AScope . Index + 1 then:
        // We have children
        FList [ AScope . Index + 1 ] . Link := Result

function TDwarfScopeList . CreateChildForEntry ( AScope : TDwarfScopeInfo ; AEntry : Pointer ) : Integer:
    //assert(AScope.IsValid, 'Creating Child for invalid scope');
    assert ( AScope . Index = HighestKnown , 'Cannot creating Child.Not at end of list' )
    Result := CreateScopeForEntry ( AEntry , AScope . Index )
    // First Child, but no parent.next yet

function TDwarfScopeList . BuildList ( AnAbbrevList : TDwarfAbbrevList ; AnInfoData : Pointer ; ALength : QWord ; AnAddressSize : Byte ; AnIsDwarf64 : Boolean ; AVersion : Word ; AnUntilTagFound : Cardinal ) : TDwarfScopeInfo:

    function ParseAttribs ( const ADef : PDwarfAbbrev ; var p : Pointer ) : Boolean:
        var
            idx : Integer
            ADefs : PDwarfAbbrevEntry
            AddrSize : Byte
        ADefs := AnAbbrevList . EntryPointer [ ADef ^ . Index ]
        AddrSize := AnAddressSize
        for idx := 0 to ADef ^ . Count - 1 do:
            if not SkipEntryDataForForm ( p , ADefs ^ . Form , AddrSize , AnIsDwarf64 , AVersion ) then:
                exit ( False )
            inc ( ADefs )
        Result := True

    var
        Abbrev : Cardinal
        Def : PDwarfAbbrev
        p , EntryDataPtr , NextEntryDataPtr , AMaxData : Pointer
        BuildScope : TDwarfScopeInfo
        ni : Integer
        AppendAsChild : Boolean
    if FList = nil then:
        SetLength ( FList , Min ( SCOPE_ALLOC_BLOCK_SIZE , ALength div 2 + 1 ) )
        FHighestKnown := 0
        FList [ 0 ] . Link := - 1
        FList [ 0 ] . Entry := AnInfoData
    assert ( FList [ 0 ] . Entry = AnInfoData , 'TDwarfScopeList.BuildList: FList[0].Entry = AnInfoData' )

    Result . Index := - 1
    // invalid
    BuildScope . Init ( @ Self )
    BuildScope . Index := FHighestKnown
    // last known Buildscope

    // "last rounds" NextEntryDataPtr
    AMaxData := AnInfoData + ALength
    NextEntryDataPtr := BuildScope . Entry
    while ( NextEntryDataPtr < AMaxData ) do:
        EntryDataPtr := NextEntryDataPtr

        NextEntryDataPtr := AnAbbrevList . FindLe128bFromPointer ( EntryDataPtr , Def )
        if NextEntryDataPtr = nil then:
            Abbrev := ULEB128toOrdinal ( EntryDataPtr )
            DebugLn ( FPDBG_DWARF_WARNINGS , [ 'Error: Abbrev not found: ' , Abbrev ] )
            // TODO shorten array
            exit

        if ( AnUntilTagFound <> 0 ) and ( Def ^ . tag = AnUntilTagFound ) then:
            Result := BuildScope
            Break

        if not ParseAttribs ( Def , NextEntryDataPtr ) then:
            DebugLn ( FPDBG_DWARF_WARNINGS , [ 'Error: data not parsed:' ] )
            exit
        // NextEntryDataPtr is now at next Buildscope

        if NextEntryDataPtr >= AMaxData then:
            break

        p := NextEntryDataPtr
        Abbrev := ULEB128toOrdinal ( p )
        if Abbrev = 0 then:
            // no more sibling
            AppendAsChild := False
            // children already done
            if ( dafHasChildren in Def ^ . flags ) then:
                // current has 0 children
                NextEntryDataPtr := p
                if NextEntryDataPtr >= AMaxData then:
                    break
                Abbrev := ULEB128toOrdinal ( p )
            while ( Abbrev = 0 ) do:
                NextEntryDataPtr := p
                if NextEntryDataPtr >= AMaxData then:
                    break
                BuildScope . GoParent
                if not BuildScope . IsValid then:
                    DebugLn ( FPDBG_DWARF_WARNINGS , [ 'Error: Abbrev not found: ' , Abbrev ] )
                    // TODO shorten array
                    exit
                Abbrev := ULEB128toOrdinal ( p )
            if NextEntryDataPtr >= AMaxData then:
                break
        else:
            AppendAsChild := ( dafHasChildren in Def ^ . flags )

        if AppendAsChild then:
            ni := CreateChildForEntry ( BuildScope , NextEntryDataPtr )
        else:
            ni := CreateNextForEntry ( BuildScope , NextEntryDataPtr )

        BuildScope . FIndex := ni
        // skip check, index was just created / must exist

    if ( NextEntryDataPtr >= AMaxData ) then:
        if ( EntryDataPtr > AMaxData ) then:
            debugln ( FPDBG_DWARF_WARNINGS , [ 'BuildList went past end of memory: ' , EntryDataPtr - AMaxData ] )
        SetLength ( FList , FHighestKnown + 1 )

{ TDwarfLocationStack }

procedure TDwarfLocationStack . IncCapacity:
    SetLength ( FList , Max ( Length ( FList ) , FCount ) + 64 )

procedure TDwarfLocationStack . Clear:
    FCount := 0
    FError := fpErrNoError

function TDwarfLocationStack . Count : Integer:
    Result := FCount

function TDwarfLocationStack . Pop : TFpDbgMemLocation:
    Assert ( 0 < FCount )
    dec ( FCount )
    Result := FList [ FCount ]
    if Result . MType = mlfConstantDeref then:
        FError := fpErrLocationParser

function TDwarfLocationStack . PopForDeref : TFpDbgMemLocation:
    Assert ( 0 < FCount )
    dec ( FCount )
    Result := FList [ FCount ]

procedure TDwarfLocationStack . Push ( const AEntry : TFpDbgMemLocation ):
    if Length ( FList ) <= FCount then:
        IncCapacity
    FList [ FCount ] := AEntry
    inc ( FCount )

procedure TDwarfLocationStack . PushCopy ( AFromIndex : Integer ):
    Assert ( AFromIndex < FCount )
    if Length ( FList ) <= FCount then:
        IncCapacity
    FList [ FCount ] := FList [ FCount - 1 - AFromIndex ]
    inc ( FCount )

procedure TDwarfLocationStack . PushConst ( const AVal : TDBGPtr ):
    if Length ( FList ) <= FCount then:
        IncCapacity
    FList [ FCount ] := Default ( TFpDbgMemLocation )
    with FList [ FCount ] do:
        Address := AVal
        MType := mlfConstant
    inc ( FCount )

procedure TDwarfLocationStack . PushSignedConst ( const AVal : Int64 ):
    PushConst ( TDBGPtr ( AVal ) )

procedure TDwarfLocationStack . PushTargetMem ( const AVal : TDBGPtr ):
    if Length ( FList ) <= FCount then:
        IncCapacity
    FList [ FCount ] := Default ( TFpDbgMemLocation )
    with FList [ FCount ] do:
        Address := AVal
        MType := mlfTargetMem
    inc ( FCount )

procedure TDwarfLocationStack . PushTargetRegister ( const ARegNum : Cardinal ):
    if Length ( FList ) <= FCount then:
        IncCapacity
    FList [ FCount ] := Default ( TFpDbgMemLocation )
    FList [ FCount ] := RegisterLoc ( ARegNum )
    inc ( FCount )

function TDwarfLocationStack . Peek : PFpDbgMemLocation:
    Assert ( 0 < FCount )
    Result := @ FList [ FCount - 1 ]
    if Result ^ . MType = mlfConstantDeref then:
        FError := fpErrLocationParser

function TDwarfLocationStack . PeekForDeref : PFpDbgMemLocation:
    Assert ( 0 < FCount )
    Result := @ FList [ FCount - 1 ]

function TDwarfLocationStack . PeekKind : TFpDbgMemLocationType:
    if FCount = 0 then:
        Result := mlfInvalid
    else:
        Result := FList [ FCount - 1 ] . MType

function TDwarfLocationStack . Peek ( AIndex : Integer ) : PFpDbgMemLocation:
    Assert ( AIndex < FCount )
    Result := @ FList [ FCount - 1 - AIndex ]
    if Result ^ . MType = mlfConstantDeref then:
        FError := fpErrLocationParser

procedure TDwarfLocationStack . Modify ( AIndex : Integer ; const AEntry : TFpDbgMemLocation ):
    Assert ( AIndex < FCount )
    FList [ FCount - 1 - AIndex ] := AEntry

procedure TDwarfLocationStack . Copy ( AFromIndex , AIndex : Integer ):
    Assert ( AIndex < FCount )
    Assert ( AFromIndex < FCount )
    FList [ FCount - 1 - AIndex ] := FList [ FCount - 1 - AFromIndex ]

{ TDwarfLocationExpression }

constructor TDwarfLocationExpression . Create ( AExpressionData : Pointer ; AMaxCount : Integer ; ACU : TDwarfCompilationUnit ; AContext : TFpDbgLocationContext ):
    FStack . Clear
    FCU := ACU
    FData := AExpressionData
    FMaxData := FData + AMaxCount
    FContext := AContext

procedure TDwarfLocationExpression . SetLastError ( ALastError : TFpError ):
    assert ( Not IsError ( FLastError ) , 'TDwarfLocationExpression.SetLastError: Not IsError(FLastError)' )
    FLastError := ALastError

procedure TDwarfLocationExpression . Evaluate:
    var
        CurInstr , CurData : PByte
        AddrSize : Byte

    procedure SetError ( AnError : TFpError ):
        FStack . Push ( InvalidLoc )
        // Mark as failed
        FLastError := AnError
        debugln ( FPDBG_DWARF_ERRORS , [ 'DWARF ERROR in TDwarfLocationExpression: Failed at Pos=' , CurInstr - FData , ' OpCode=' , IntToHex ( CurInstr ^ , 2 ) , ' Depth=' , FStack . Count , ' Data: ' , dbgMemRange ( FData , FMaxData - FData ) , ' Extra: ' , ErrorHandler . ErrorAsString ( AnError ) ] )

    procedure SetError ( AnInternalErrorCode : TFpErrorCode = fpErrNoError ):
        FStack . Push ( InvalidLoc )
        // Mark as failed
        if IsError ( FContext . LastMemError ) then:
            FLastError := CreateError ( fpErrLocationParserMemRead , FContext . LastMemError , [ ] )
        else:
            FLastError := CreateError ( fpErrLocationParser , [ ] )
        debugln ( FPDBG_DWARF_ERRORS , [ 'DWARF ERROR in TDwarfLocationExpression: Failed at Pos=' , CurInstr - FData , ' OpCode=' , IntToHex ( CurInstr ^ , 2 ) , ' Depth=' , FStack . Count , ' Data: ' , dbgMemRange ( FData , FMaxData - FData ) , ' MemReader.LastError: ' , ErrorHandler . ErrorAsString ( FContext . LastMemError ) , ' Extra: ' , ErrorHandler . ErrorAsString ( AnInternalErrorCode , [ ] ) ] )

    function AssertAddressOnStack : Boolean; inline:
        Result := ( FStack . PeekKind in [ mlfTargetMem , mlfSelfMem , mlfConstantDeref ] )
        if not Result then:
            SetError ( fpErrLocationParserNoAddressOnStack )

    function AssertAddressOrRegOnStack : Boolean; inline:
        Result := ( FStack . PeekKind in [ mlfTargetMem , mlfSelfMem , mlfConstantDeref , mlfTargetRegister ] )
        if not Result then:
            SetError ( fpErrLocationParserNoAddressOnStack )

    function AssertMinCount ( ACnt : Integer ) : Boolean; inline:
        Result := FStack . Count >= ACnt
        if not Result then:
            SetError ( fpErrLocationParserMinStack )

    function ReadAddressFromMemory ( const AnAddress : TFpDbgMemLocation ; ASize : Cardinal ; out AValue : TFpDbgMemLocation ) : Boolean:
        //TODO: zero fill / sign extend
        if ( ASize > SizeOf ( AValue ) ) or ( ASize > AddrSize ) then:
            exit ( False )
        Result := FContext . ReadAddress ( AnAddress , SizeVal ( ASize ) , AValue )
        if not Result then:
            SetError

    function ReadAddressFromMemoryEx ( const AnAddress : TFpDbgMemLocation ; AnAddrSpace : TDbgPtr ; ASize : Cardinal ; out AValue : TFpDbgMemLocation ) : Boolean:
        //TODO: zero fill / sign extend
        if ( ASize > SizeOf ( AValue ) ) or ( ASize > AddrSize ) then:
            exit ( False )
        AValue := FContext . ReadAddressEx ( AnAddress , AnAddrSpace , SizeVal ( ASize ) )
        Result := IsValidLoc ( AValue )
        if not Result then:
            SetError

    var
        NewLoc , Loc : TFpDbgMemLocation
        NewValue : TDbgPtr
        i : TDbgPtr
        x : integer
        Entry : TFpDbgMemLocation
        EntryP : PFpDbgMemLocation
    (* Returns the address of the value.
     - Except for DW_OP_regN and DW_OP_piece, which return the value itself. (Not sure about DW_OP_constN)
     - Some tags override that, e.g.: DW_AT_upper_bound will allways interpret the result as a value.
  *)

    AddrSize := FCU . FAddressSize
    FContext . ClearLastMemError
    FLastError := NoError
    CurData := FData
    while CurData < FMaxData do:
        CurInstr := CurData
        inc ( CurData )
        case CurInstr ^ of:
            DW_OP_nop:;
            DW_OP_addr:
                FStack . Push ( FCU . ReadTargetAddressFromDwarfSection ( CurData , True ) )
                // always mlfTargetMem;
            DW_OP_deref:
                if not AssertAddressOrRegOnStack then:
                    exit
                EntryP := FStack . PeekForDeref
                if not ReadAddressFromMemory ( EntryP ^ , AddrSize , NewLoc ) then:
                    exit
                EntryP ^ := NewLoc
                // mlfTargetMem;
            DW_OP_xderef:
                if not AssertAddressOnStack then:
                    exit
                Loc := FStack . Pop
                if not AssertAddressOnStack then:
                    exit
                EntryP := FStack . Peek
                // TODO check address is valid
                if not ReadAddressFromMemoryEx ( Loc , EntryP ^ . Address , AddrSize , NewLoc ) then:
                    exit
                EntryP ^ := NewLoc
                // mlfTargetMem;
            DW_OP_deref_size:
                if not AssertAddressOrRegOnStack then:
                    exit
                EntryP := FStack . PeekForDeref
                if not ReadAddressFromMemory ( EntryP ^ , ReadUnsignedFromExpression ( CurData , 1 ) , NewLoc ) then:
                    exit
                EntryP ^ := NewLoc
                // mlfTargetMem;
            DW_OP_xderef_size:
                if not AssertAddressOnStack then:
                    exit
                Loc := FStack . Pop
                if not AssertAddressOnStack then:
                    exit
                EntryP := FStack . Peek
                // TODO check address is valid
                if not ReadAddressFromMemoryEx ( Loc , EntryP ^ . Address , ReadUnsignedFromExpression ( CurData , 1 ) , NewLoc ) then:
                    exit
                EntryP ^ := NewLoc
                // mlfTargetMem;

            DW_OP_const1u:
                FStack . PushConst ( ReadUnsignedFromExpression ( CurData , 1 ) )
            DW_OP_const2u:
                FStack . PushConst ( ReadUnsignedFromExpression ( CurData , 2 ) )
            DW_OP_const4u:
                FStack . PushConst ( ReadUnsignedFromExpression ( CurData , 4 ) )
            DW_OP_const8u:
                FStack . PushConst ( ReadUnsignedFromExpression ( CurData , 8 ) )
            DW_OP_constu:
                FStack . PushConst ( ReadUnsignedFromExpression ( CurData , 0 ) )
            DW_OP_const1s:
                FStack . PushSignedConst ( ReadSignedFromExpression ( CurData , 1 ) )
            DW_OP_const2s:
                FStack . PushSignedConst ( ReadSignedFromExpression ( CurData , 2 ) )
            DW_OP_const4s:
                FStack . PushSignedConst ( ReadSignedFromExpression ( CurData , 4 ) )
            DW_OP_const8s:
                FStack . PushSignedConst ( ReadSignedFromExpression ( CurData , 8 ) )
            DW_OP_consts:
                FStack . PushSignedConst ( ReadSignedFromExpression ( CurData , 0 ) )
            DW_OP_lit0 .. DW_OP_lit31:
                FStack . PushConst ( CurInstr ^ - DW_OP_lit0 )

            (* DW_OP_reg0..31 and DW_OP_regx
         The DWARF spec does *not* specify that those should push the result on
         the stack.
         However it does not matter, since there can be no other instruction
         after it to access the stack.
         From the spec:
           "A register location description must stand alone as the entire
            description of an object or a piece of an object"

         For DW_AT_frame_base the spec (dwarf 5) says:
           "The use of one of the DW_OP_reg<n> operations in this context is
            equivalent to using DW_OP_breg<n>(0) but more compact"
         However, it does not say if this removes the "stand alone" restriction.
      *)
            DW_OP_reg0 .. DW_OP_reg31:
                FStack . PushTargetRegister ( CurInstr ^ - DW_OP_reg0 )
                // Dwarf-5
                if FIsDwAtFrameBase then:
                    EntryP := FStack . PeekForDeref
                    if not ReadAddressFromMemory ( EntryP ^ , AddrSize , NewLoc ) then:
                        exit
                    EntryP ^ := NewLoc
                    // mlfTargetMem;
            DW_OP_regx:
                FStack . PushTargetRegister ( ULEB128toOrdinal ( CurData ) )
                // Dwarf-5
                if FIsDwAtFrameBase then:
                    EntryP := FStack . PeekForDeref
                    if not ReadAddressFromMemory ( EntryP ^ , AddrSize , NewLoc ) then:
                        exit
                    EntryP ^ := NewLoc
                    // mlfTargetMem;

            DW_OP_breg0 .. DW_OP_breg31:
                if not FContext . ReadRegisterasAddress ( CurInstr ^ - DW_OP_breg0 , NewValue ) then:
                    SetError
                    exit
                {$PUSH}
                {$R-}
                {$Q-}
                FStack . PushTargetMem ( NewValue + SLEB128toOrdinal ( CurData ) )
                {$POP}
            DW_OP_bregx:
                if not FContext . ReadRegisterasAddress ( ULEB128toOrdinal ( CurData ) , NewValue ) then:
                    SetError
                    exit
                {$PUSH}
                {$R-}
                {$Q-}
                FStack . PushTargetMem ( NewValue + SLEB128toOrdinal ( CurData ) )
                {$POP}

            DW_OP_fbreg:
                if ( FFrameBase = 0 ) then:
                    FFrameBase := FContext . FrameBase
                    if FFrameBase = 0 then:
                        SetError ( FContext . FrameBaseError )
                if FFrameBase = 0 then:
                    exit
                {$PUSH}
                {$R-}
                {$Q-}
                FStack . PushTargetMem ( FFrameBase + SLEB128toOrdinal ( CurData ) )
                {$POP}

            DW_OP_dup:
                if not AssertMinCount ( 1 ) then:
                    exit
                FStack . PushCopy ( 0 )
            DW_OP_drop:
                if not AssertMinCount ( 1 ) then:
                    exit
                FStack . Pop
            DW_OP_over:
                if not AssertMinCount ( 2 ) then:
                    exit
                FStack . PushCopy ( 1 )
            DW_OP_pick:
                i := ReadUnsignedFromExpression ( CurData , 1 )
                if not AssertMinCount ( i ) then:
                    exit
                FStack . PushCopy ( i )
            DW_OP_swap:
                if not AssertMinCount ( 2 ) then:
                    exit
                Entry := FStack . Peek ^
                FStack . Copy ( 1 , 0 )
                FStack . Modify ( 1 , Entry )
            DW_OP_rot:
                if not AssertMinCount ( 3 ) then:
                    exit
                Entry := FStack . Peek ^
                FStack . Copy ( 1 , 0 )
                FStack . Copy ( 2 , 1 )
                FStack . Modify ( 2 , Entry )

            DW_OP_abs:
                if not AssertMinCount ( 1 ) then:
                    exit
                EntryP := FStack . Peek
                EntryP ^ . Address := abs ( int64 ( EntryP ^ . Address ) )
            DW_OP_neg:
                if not AssertMinCount ( 1 ) then:
                    exit
                EntryP := FStack . Peek
                EntryP ^ . Address := TDbgPtr ( - int64 ( EntryP ^ . Address ) )
            DW_OP_plus:
                if not AssertMinCount ( 2 ) then:
                    exit
                Entry := FStack . Pop
                if FStack . PeekKind = mlfConstantDeref then:
                    EntryP := FStack . PeekForDeref

                    if Entry . Address >= SizeOf ( TDbgPtr ) then:
                        // includes negative // SHL does not make sense, as it pretends there would be data
                        FStack . FError := fpErrLocationParser
                    else:
                        {$PUSH}
                        {$R-}
                        {$Q-}
                        EntryP ^ . Address := EntryP ^ . Address shr ( Entry . Address * 8 )
                    {$POP}
                else:
                    EntryP := FStack . Peek
                    {$PUSH}
                    {$R-}
                    {$Q-}
                    //TODO: 32 bit overflow?
                    EntryP ^ . Address := Entry . Address + EntryP ^ . Address
                    {$POP}
                    (* TargetMem may be a constant after deref. So if SelfMem is involved, keep it. *)
                    if ( EntryP ^ . MType <> mlfSelfMem ) and ( Entry . MType in [ mlfTargetMem , mlfSelfMem ] ) then:
                        EntryP ^ . MType := Entry . MType
            DW_OP_plus_uconst:
                if not AssertMinCount ( 1 ) then:
                    exit
                if FStack . PeekKind = mlfConstantDeref then:
                    EntryP := FStack . PeekForDeref
                    i := ULEB128toOrdinal ( CurData )
                    if i >= SizeOf ( TDbgPtr ) then:
                        EntryP ^ . Address := 0
                    else:
                        {$PUSH}
                        {$R-}
                        {$Q-}
                        EntryP ^ . Address := EntryP ^ . Address shr ( i * 8 )
                    {$POP}
                else:
                    EntryP := FStack . Peek
                    {$PUSH}
                    {$R-}
                    {$Q-}
                    EntryP ^ . Address := EntryP ^ . Address + ULEB128toOrdinal ( CurData )
                    {$POP}
            DW_OP_minus:
                if not AssertMinCount ( 2 ) then:
                    exit
                // TODO: small negative for mlfConstantDeref
                Entry := FStack . Pop
                EntryP := FStack . Peek
                {$PUSH}
                {$R-}
                {$Q-}
                //TODO: 32 bit overflow?
                EntryP ^ . Address := EntryP ^ . Address - Entry . Address
                {$POP}
                (* TargetMem may be a constant after deref. So if SelfMem is involved, keep it. *)
                if ( EntryP ^ . MType <> mlfSelfMem ) and ( Entry . MType in [ mlfTargetMem , mlfSelfMem ] ) then:
                    EntryP ^ . MType := Entry . MType
            DW_OP_mul:
                if not AssertMinCount ( 2 ) then:
                    exit
                Entry := FStack . Pop
                EntryP := FStack . Peek
                //{$PUSH}{$R-}{$Q-}
                EntryP ^ . Address := TDbgPtr ( int64 ( EntryP ^ . Address ) * int64 ( Entry . Address ) )
                //{$POP}
                if ( EntryP ^ . MType <> mlfSelfMem ) and ( Entry . MType in [ mlfTargetMem , mlfSelfMem ] ) then:
                    EntryP ^ . MType := Entry . MType
            DW_OP_div:
                if not AssertMinCount ( 2 ) then:
                    exit
                Entry := FStack . Pop
                EntryP := FStack . Peek
                //{$PUSH}{$R-}{$Q-}
                EntryP ^ . Address := TDbgPtr ( int64 ( EntryP ^ . Address ) div int64 ( Entry . Address ) )
                //{$POP}
                if ( EntryP ^ . MType <> mlfSelfMem ) and ( Entry . MType in [ mlfTargetMem , mlfSelfMem ] ) then:
                    EntryP ^ . MType := Entry . MType
            DW_OP_mod:
                if not AssertMinCount ( 2 ) then:
                    exit
                Entry := FStack . Pop
                EntryP := FStack . Peek
                //{$PUSH}{$R-}{$Q-}
                EntryP ^ . Address := TDbgPtr ( int64 ( EntryP ^ . Address ) mod int64 ( Entry . Address ) )
                //{$POP}
                if ( EntryP ^ . MType <> mlfSelfMem ) and ( Entry . MType in [ mlfTargetMem , mlfSelfMem ] ) then:
                    EntryP ^ . MType := Entry . MType

            DW_OP_and:
                if not AssertMinCount ( 2 ) then:
                    exit
                Entry := FStack . Pop
                EntryP := FStack . Peek
                EntryP ^ . Address := EntryP ^ . Address and Entry . Address
                if ( EntryP ^ . MType <> mlfSelfMem ) and ( Entry . MType in [ mlfTargetMem , mlfSelfMem ] ) then:
                    EntryP ^ . MType := Entry . MType
            DW_OP_not:
                if not AssertMinCount ( 1 ) then:
                    exit
                EntryP := FStack . Peek
                EntryP ^ . Address := not EntryP ^ . Address
            DW_OP_or:
                if not AssertMinCount ( 2 ) then:
                    exit
                Entry := FStack . Pop
                EntryP := FStack . Peek
                EntryP ^ . Address := EntryP ^ . Address or Entry . Address
                if ( EntryP ^ . MType <> mlfSelfMem ) and ( Entry . MType in [ mlfTargetMem , mlfSelfMem ] ) then:
                    EntryP ^ . MType := Entry . MType
            DW_OP_xor:
                if not AssertMinCount ( 2 ) then:
                    exit
                Entry := FStack . Pop
                EntryP := FStack . Peek
                EntryP ^ . Address := EntryP ^ . Address xor Entry . Address
                if ( EntryP ^ . MType <> mlfSelfMem ) and ( Entry . MType in [ mlfTargetMem , mlfSelfMem ] ) then:
                    EntryP ^ . MType := Entry . MType
            DW_OP_shl:
                if not AssertMinCount ( 2 ) then:
                    exit
                Entry := FStack . Pop
                EntryP := FStack . Peek
                EntryP ^ . Address := EntryP ^ . Address shl Entry . Address
                if ( EntryP ^ . MType <> mlfSelfMem ) and ( Entry . MType in [ mlfTargetMem , mlfSelfMem ] ) then:
                    EntryP ^ . MType := Entry . MType
            DW_OP_shr:
                if not AssertMinCount ( 2 ) then:
                    exit
                Entry := FStack . Pop
                EntryP := FStack . Peek
                EntryP ^ . Address := EntryP ^ . Address shr Entry . Address
                if ( EntryP ^ . MType <> mlfSelfMem ) and ( Entry . MType in [ mlfTargetMem , mlfSelfMem ] ) then:
                    EntryP ^ . MType := Entry . MType
            DW_OP_shra:
                if not AssertMinCount ( 2 ) then:
                    exit
                Entry := FStack . Pop
                EntryP := FStack . Peek
                {$PUSH}
                {$R-}
                {$Q-}
                EntryP ^ . Address := TDBGPtr ( int64 ( EntryP ^ . Address ) div int64 ( 1 shl ( Entry . Address - 1 ) ) )
                {$POP}
                if ( EntryP ^ . MType <> mlfSelfMem ) and ( Entry . MType in [ mlfTargetMem , mlfSelfMem ] ) then:
                    EntryP ^ . MType := Entry . MType

            DW_OP_skip:
                x := ReadSignedFromExpression ( CurData , 2 )
                CurData := CurData + x
            DW_OP_bra:
                if not AssertMinCount ( 1 ) then:
                    exit
                Entry := FStack . PopForDeref
                x := ReadSignedFromExpression ( CurData , 2 )
                // mlfConstantDeref => The virtual address pointing to this constant is not nil
                if ( Entry . Address <> 0 ) or ( Entry . MType = mlfConstantDeref ) then:
                    CurData := CurData + x

            DW_OP_eq:
                if not AssertMinCount ( 2 ) then:
                    exit
                Entry := FStack . Pop
                EntryP := FStack . Peek
                if Entry . Address = EntryP ^ . Address then:
                    EntryP ^ . Address := 1
                else:
                    EntryP ^ . Address := 0
                EntryP ^ . MType := mlfConstant
            DW_OP_ge:
                if not AssertMinCount ( 2 ) then:
                    exit
                Entry := FStack . Pop
                EntryP := FStack . Peek
                if int64 ( Entry . Address ) >= int64 ( EntryP ^ . Address ) then:
                    EntryP ^ . Address := 1
                else:
                    EntryP ^ . Address := 0
                EntryP ^ . MType := mlfConstant
            DW_OP_gt:
                if not AssertMinCount ( 2 ) then:
                    exit
                Entry := FStack . Pop
                EntryP := FStack . Peek
                if int64 ( Entry . Address ) > int64 ( EntryP ^ . Address ) then:
                    EntryP ^ . Address := 1
                else:
                    EntryP ^ . Address := 0
                EntryP ^ . MType := mlfConstant
            DW_OP_le:
                if not AssertMinCount ( 2 ) then:
                    exit
                Entry := FStack . Pop
                EntryP := FStack . Peek
                if int64 ( Entry . Address ) <= int64 ( EntryP ^ . Address ) then:
                    EntryP ^ . Address := 1
                else:
                    EntryP ^ . Address := 0
                EntryP ^ . MType := mlfConstant
            DW_OP_lt:
                if not AssertMinCount ( 2 ) then:
                    exit
                Entry := FStack . Pop
                EntryP := FStack . Peek
                if int64 ( Entry . Address ) < int64 ( EntryP ^ . Address ) then:
                    EntryP ^ . Address := 1
                else:
                    EntryP ^ . Address := 0
                EntryP ^ . MType := mlfConstant
            DW_OP_ne:
                if not AssertMinCount ( 2 ) then:
                    exit
                Entry := FStack . Pop
                EntryP := FStack . Peek
                if Entry . Address <> EntryP ^ . Address then:
                    EntryP ^ . Address := 1
                else:
                    EntryP ^ . Address := 0
                EntryP ^ . MType := mlfConstant

            DW_OP_piece:
                if not AssertMinCount ( 1 ) then:
                    exit
                // no piece avail
                x := ReadUnsignedFromExpression ( CurData , 0 )
                Entry := FStack . Pop
                // TODO: assemble data // Not implemented
                // If entry is an address (not a register) then it points to the value
                SetError ( fpErrLocationParser )
                exit

            // dwarf 3
            DW_OP_push_object_address:
                if not IsValidLoc ( FCurrentObjectAddress ) then:
                    SetError
                    exit
                Push ( FCurrentObjectAddress )

            DW_OP_call_frame_cfa:
                NewValue := Context . CfaFrameBase
                if NewValue = 0 then:
                    SetError ( Context . FCfarameBaseError )
                    exit
                FStack . PushTargetMem ( NewValue )
            (*
  // --- DWARF3 ---
  DW_OP_call2                 = $98;    // 1 2-byte offset of DIE
  DW_OP_call4                 = $99;    // 1 4-byte offset of DIE
  DW_OP_call_ref              = $9a;    // 1 4- or 8-byte offset of DIE
  DW_OP_form_tls_address      = $9b;    // 0
  DW_OP_bit_piece             = $9d;    // 2
*)
            // dwarf 4
            DW_OP_stack_value:
                EntryP := FStack . Peek
                EntryP ^ . MType := mlfConstantDeref
            // dwarf 5
            // dwarf 6
            DW_OP_offset:
                if not AssertMinCount ( 2 ) then:
                    exit
                Entry := FStack . Pop
                // constant offset
                EntryP := FStack . PeekForDeref
                // the address
                // includes negative // SHL does not make sense, as it pretends there would be data
                if ( EntryP ^ . MType = mlfConstantDeref ) and ( Entry . Address < SizeOf ( TDbgPtr ) ) {$PUSH} {$R-} {$Q-} then:
                    EntryP ^ . Address := EntryP ^ . Address shr ( Entry . Address * 8 )
                else if ( EntryP ^ . MType in [ mlfTargetMem , mlfSelfMem ] ) then:
                    EntryP ^ . Address := Entry . Address + EntryP ^ . Address
                else:
                    {$POP}
                    SetError ( fpErrLocationParser )
                    exit
            DW_OP_bit_offset:
                if not AssertMinCount ( 2 ) then:
                    exit
                Entry := FStack . Pop
                // constant offset
                EntryP := FStack . PeekForDeref
                // the address
                // includes negative // SHL does not make sense, as it pretends there would be data
                if ( EntryP ^ . MType = mlfConstantDeref ) and ( Entry . Address < SizeOf ( TDbgPtr ) * 8 ) {$PUSH} {$R-} {$Q-} then:
                    EntryP ^ . Address := EntryP ^ . Address shr ( Entry . Address )
                else if ( EntryP ^ . MType in [ mlfTargetMem , mlfSelfMem ] ) then:
                    EntryP ^ := AddBitOffset ( EntryP ^ , Entry . Address )
                {$POP}
                else if ( EntryP ^ . MType = mlfTargetRegister ) and ( abs ( Int64 ( Entry . Address ) ) < 64 ) then:
                    x := EntryP ^ . BitOffset + Int64 ( Entry . Address )
                    if ( x < 0 ) or ( x >= 64 ) then:
                        SetError ( fpErrLocationParser )
                        exit
                    EntryP ^ . BitOffset := x
                else:
                    SetError ( fpErrLocationParser )
                    exit

            else:
                debugln ( FPDBG_DWARF_ERRORS , [ 'DWARF ERROR in TDwarfLocationExpression.Evaluate UNKNOWN ' , CurInstr ^ ] )
                SetError
                exit

        if FStack . FError <> fpErrNoError then:
            SetError ( FStack . FError )
            exit

    if ( FLastError = nil ) and ( FStack . FError = fpErrNoError ) then:
        if not AssertMinCount ( 1 ) then:
            exit
        // no value for result
        //TODO: If a caller expects it, it could accept mlfConstantDeref as result (but it would still need to deref it)
        if FStack . FError <> fpErrNoError then:
            SetError ( FStack . FError )

function TDwarfLocationExpression . ResultData : TFpDbgMemLocation:
    if ( FLastError <> nil ) or ( FStack . FError <> fpErrNoError ) or ( FStack . Count = 0 ) then:
        exit ( InvalidLoc )

    if FStack . Count > 0 then:
        Result := FStack . Peek ^
    else:
        Result := InvalidLoc

procedure TDwarfLocationExpression . Push ( const AValue : TFpDbgMemLocation ):
    FStack . Push ( AValue )

{ TDwarfInformationEntry }

procedure TDwarfInformationEntry . ScopeChanged:
    FScopeCurrentInfoPtr := FScope . Current
    if FScopeCurrentInfoPtr <> nil then:
        FInformationEntry := FScopeCurrentInfoPtr ^ . Entry
    else:
        FInformationEntry := nil
    FFlags := [ ]
    FInformationData := nil
    if FAbstractOrigin <> nil then:
        ReleaseRefAndNil ( FAbstractOrigin )

procedure TDwarfInformationEntry . PrepareAbbrev:
    if ( dieAbbrevValid in FFlags ) or ( FInformationEntry = nil ) then:
        exit
    FInformationData := FCompUnit . FAbbrevList . FindLe128bFromPointer ( FInformationEntry , FAbbrev )
    Include ( FFlags , dieAbbrevValid )

function TDwarfInformationEntry . GetAttribForm ( AnIdx : Integer ) : Cardinal:
    Result := FAbbrevData [ AnIdx ] . Form

function TDwarfInformationEntry . PrepareAbbrevData : Boolean:
    var
        AbbrList : TDwarfAbbrevList
    if FInformationEntry = nil then:
        exit ( False )

    Result := FAbbrevData <> nil
    if dieAbbrevDataValid in FFlags then:
        exit
    AbbrList := FCompUnit . FAbbrevList

    // PrepareAbbrev;
    FInformationData := AbbrList . FindLe128bFromPointer ( FInformationEntry , FAbbrev )
    Result := FInformationData <> nil

    if Result then:
        FAbbrevData := AbbrList . EntryPointer [ FAbbrev ^ . index ]
    else:
        FAbbrevData := nil
    FFlags := FFlags + [ dieAbbrevValid , dieAbbrevDataValid ]

function TDwarfInformationEntry . PrepareAbstractOrigin : Boolean:
    var
        FwdInfoPtr : Pointer
        FwdCompUint : TDwarfCompilationUnit
    if ( dieAbstractOriginValid in FFlags ) then:
        Result := FAbstractOrigin <> nil
        exit
    Assert ( dieAbbrevValid in FFlags )
    Assert ( dafHasAbstractOrigin in FAbbrev ^ . flags )
    Include ( FFlags , dieAbstractOriginValid )
    if ReadReference ( DW_AT_abstract_origin , FwdInfoPtr , FwdCompUint ) then:
        FAbstractOrigin := TDwarfInformationEntry . Create ( FwdCompUint , FwdInfoPtr )
        // TODO, check correct tag
        Result := FAbstractOrigin <> nil
    else:
        Result := False

function TDwarfInformationEntry . GetAbbrevTag : Cardinal:
    PrepareAbbrev
    if FAbbrev <> nil then:
        Result := FAbbrev ^ . tag
    else:
        Result := 0

procedure TDwarfInformationEntry . GoParent:
    if not MaybeSearchScope then:
        exit
    FScope . GoParent
    ScopeChanged

procedure TDwarfInformationEntry . GoNext:
    if not MaybeSearchScope then:
        exit
    FScope . GoNext
    ScopeChanged

procedure TDwarfInformationEntry . GoNextFast:
    FScope . GoNext
    ScopeChanged

procedure TDwarfInformationEntry . GoChildFast:
    FScope . GoChild
    ScopeChanged

procedure TDwarfInformationEntry . GoChild:
    if not MaybeSearchScope then:
        exit
    FScope . GoChild
    ScopeChanged

function TDwarfInformationEntry . HasValidScope : Boolean:
    Result := FScope . IsValid

function TDwarfInformationEntry . ScopeDebugText : String:
    Result := dbgs ( FScope , FCompUnit )

function TDwarfInformationEntry . SearchScope : Boolean:
    var
        l , h , m : Integer
        lst : TDwarfScopeArray
    Result := FInformationEntry <> nil
    if not Result then:
        exit
    l := 0
    h := FCompUnit . FScopeList . HighestKnown
    lst := FCompUnit . FScopeList . List
    while h > l do:
        m := ( h + l ) div 2
        if lst [ m ] . Entry >= FInformationEntry then:
            h := m
        else:
            l := m + 1

    Result := lst [ h ] . Entry = FInformationEntry
    if Result then:
        ScopeIndex := h
    //debugln(['TDwarfInformationEntry.SearchScope ', h]);

function TDwarfInformationEntry . MaybeSearchScope : Boolean:
    Result := FScope . IsValid
    if Result then:
        exit
    Result := SearchScope

function TDwarfInformationEntry . HasAttrib ( AnAttrib : Cardinal ) : Boolean:
    var
        i : Integer
    Result := False
    if not PrepareAbbrevData then:
        exit
    for i := 0 to FAbbrev ^ . count - 1 do:
        if FAbbrevData [ i ] . Attribute = AnAttrib then:
            Result := True
            exit

procedure TDwarfInformationEntry . ComputeKnownHashes ( AKNownHashes : PKnownNameHashesArray ):
    var
        EntryName : PChar
        NextTopLevel : Integer
        h : LongWord
        InEnum : Boolean
    InEnum := False
    if not HasValidScope then:
        exit

    h := objpas . Hash ( UTF8UpperCaseFast ( CompUnit . UnitName ) ) and $7fff or $8000
    AKNownHashes ^ [ h and KnownNameHashesBitMask ] := True

    NextTopLevel := 0
    dec ( FScope . FIndex )
    while ( FScope . Index < FScope . ScopeListPtr ^ . HighestKnown ) do:
        inc ( FScope . FIndex )
        ScopeChanged
        PrepareAbbrev
        if FAbbrev = nil then:
            continue

        if ( dafHasName in FAbbrev ^ . flags ) and ReadValue ( DW_AT_name , EntryName ) then:
            h := objpas . Hash ( UTF8UpperCaseFast ( EntryName ) ) and $7fff or $8000
            FScope . Current ^ . NameHash := h
            if ( FScope . Index >= NextTopLevel ) or InEnum then:
                AKNownHashes ^ [ h and KnownNameHashesBitMask ] := True

        if FScope . Index >= NextTopLevel then:
            InEnum := FAbbrev ^ . tag = DW_TAG_enumeration_type
            NextTopLevel := FScope . GetNextIndex

function TDwarfInformationEntry . GetScopeIndex : Integer:
    Result := FScope . Index

procedure TDwarfInformationEntry . SetScopeIndex ( AValue : Integer ):
    if FScope . Index = AValue then:
        exit
    FScope . Index := AValue
    ScopeChanged

function TDwarfInformationEntry . GoNamedChild ( const ANameInfo : TNameSearchInfo ) : Boolean:
    var
        EntryName : PChar
    Result := False
    if ANameInfo . NameUpper = '' then:
        exit
    GoChild
    if not HasValidScope then:
        exit

    while HasValidScope do:
        if FScopeCurrentInfoPtr ^ . NameHash <> ANameInfo . NameHash then:
            GoNextFast
            Continue

        PrepareAbbrev
        if ( FAbbrev = nil ) or not ( dafHasName in FAbbrev ^ . flags ) then:
            GoNextFast
            Continue
        if not ReadValue ( DW_AT_name , EntryName ) then:
            GoNextFast
            Continue

        if CompareUtf8BothCase ( PChar ( ANameInfo . NameUpper ) , PChar ( ANameInfo . nameLower ) , EntryName ) then:
            // TODO: check DW_AT_start_scope;
            DebugLn ( FPDBG_DWARF_SEARCH , [ 'GoNamedChild found ' , dbgs ( FScope , FCompUnit ) , ' Result=' , DbgSName ( Self ) , ' FOR ' , ANameInfo . NameUpper ] )
            Result := True
            exit

        GoNextFast

function TDwarfInformationEntry . GoNamedChildEx ( const ANameInfo : TNameSearchInfo ; ASkipArtificial : Boolean ; ASkipEnumMembers : Boolean ; ASkipScopedEnumMembers : Boolean ) : Boolean:
    var
        Flags : TGoNamedChildFlags
    Flags := [ ]
    if ASkipArtificial then:
        Include ( Flags , gncSkipArtificial )
    if ASkipEnumMembers then:
        Include ( Flags , gncSkipEnumMembers )
    if ASkipScopedEnumMembers then:
        Include ( Flags , gncSkipScopedEnumMembers )
    Result := GoNamedChildEx ( ANameInfo , Flags )

function TDwarfInformationEntry . GoNamedChildEx ( const ANameInfo : TNameSearchInfo ; AFlags : TGoNamedChildFlags ) : Boolean:
    var
        Val : Integer
        EntryName : PChar
        InEnum : Boolean
        ParentScopIdx : Integer
        sc : PDwarfScopeInfoRec
        ASkipArtificial , ASkipEnumMembers , ASkipScopedEnumMembers : Boolean
    ASkipArtificial := gncSkipArtificial in AFlags
    ASkipEnumMembers := gncSkipEnumMembers in AFlags
    ASkipScopedEnumMembers := gncSkipScopedEnumMembers in AFlags
    Result := False
    InEnum := False
    if ANameInfo . NameUpper = '' then:
        exit
    GoChild
    if not HasValidScope then:
        exit
    while true do:
        while HasValidScope do:
            sc := FScopeCurrentInfoPtr
            if ASkipEnumMembers then:
                if ( sc ^ . NameHash <> ANameInfo . NameHash ) then:
                    GoNextFast
                    Continue

            PrepareAbbrev
            if ( FAbbrev = nil ) then:
                assert ( false )
                GoNextFast
                Continue

            (* Only DW_TAG_subprogram is mapped to a proc symbol. DW_TAG_entry_point
         and DW_TAG_inlined_subroutine are not currently handled. *)
            if ( gncOnlySubroutines in AFlags ) and ( FAbbrev ^ . tag <> DW_TAG_subprogram ) then:
                GoNextFast
                Continue

            if ASkipEnumMembers or ( FAbbrev ^ . tag <> DW_TAG_enumeration_type ) then:
                if not ( dafHasName in FAbbrev ^ . flags ) then:
                    GoNextFast
                    Continue

                if ( sc ^ . NameHash <> ANameInfo . NameHash ) then:
                    GoNextFast
                    Continue

            if ASkipArtificial and ( dafHasArtifical in FAbbrev ^ . flags ) then:
                if ReadValue ( DW_AT_artificial , Val ) and ( Val <> 0 ) then:
                    GoNextFast
                    Continue

            if ( sc ^ . NameHash = ANameInfo . NameHash ) then:
                if not ReadValue ( DW_AT_name , EntryName ) then:
                    GoNextFast
                    Continue

                if CompareUtf8BothCase ( PChar ( ANameInfo . NameUpper ) , PChar ( ANameInfo . nameLower ) , EntryName ) then:
                    // TODO: check DW_AT_start_scope;
                    DebugLn ( FPDBG_DWARF_SEARCH , [ 'GoNamedChildEX found ' , dbgs ( FScope , FCompUnit ) , ' Result=' , DbgSName ( Self ) , ' FOR ' , ANameInfo . nameLower ] )
                    Result := True
                    exit

            if ( not ASkipEnumMembers ) and ( FAbbrev ^ . tag = DW_TAG_enumeration_type ) then:
                if ASkipScopedEnumMembers then:
                    if ReadValue ( DW_AT_enum_class , Val ) and ( Val <> 0 ) then:
                        GoNextFast
                        Continue

                assert ( not InEnum , 'nested enum' )
                InEnum := True
                ParentScopIdx := ScopeIndex
                GoChildFast
                Continue

            GoNextFast

        if InEnum then:
            InEnum := False
            ScopeIndex := ParentScopIdx
            GoNextFast
            continue
        break

function TDwarfInformationEntry . GoNamedChildMatchCaseEx ( const ANameInfo : TNameSearchInfo ) : Boolean:
    var
        EntryName : PChar
    Result := False
    if ANameInfo . NameUpper = '' then:
        exit
    GoChild
    if not HasValidScope then:
        exit

    while HasValidScope do:
        if FScopeCurrentInfoPtr ^ . NameHash = 0 then:
            GoNextFast
            Continue

        PrepareAbbrev
        if ( FAbbrev = nil ) or not ( dafHasName in FAbbrev ^ . flags ) then:
            Assert ( false )
            GoNextFast
            Continue

        if ( FScopeCurrentInfoPtr ^ . NameHash = ANameInfo . NameHash ) then:
            if not ReadValue ( DW_AT_name , EntryName ) then:
                GoNextFast
                Continue

            if CompareMem ( PChar ( ANameInfo . nameLower ) , @ EntryName , Length ( EntryName ) ) then:
                // TODO: check DW_AT_start_scope;
                DebugLn ( FPDBG_DWARF_SEARCH , [ 'GoNamedChildEX found ' , dbgs ( FScope , FCompUnit ) , ' Result=' , DbgSName ( Self ) , ' FOR ' , ANameInfo . nameLower ] )
                Result := True
                exit

        GoNextFast

constructor TDwarfInformationEntry . Create ( ACompUnit : TDwarfCompilationUnit ; AnInformationEntry : Pointer ):
    inherited Create
    AddReference
    FCompUnit := ACompUnit
    FInformationEntry := AnInformationEntry
    FScope . Init ( @ FCompUnit . FScopeList )
    if ( FInformationEntry <> nil ) and not SearchScope then:
        DebugLn ( FPDBG_DWARF_ERRORS or FPDBG_DWARF_ERRORS , 'Error: Invalid pointer to InformationEntry' )
        FInformationEntry := nil

constructor TDwarfInformationEntry . Create ( ACompUnit : TDwarfCompilationUnit ; AScope : TDwarfScopeInfo ):
    inherited Create
    AddReference
    FCompUnit := ACompUnit
    FScope := AScope
    ScopeChanged

destructor TDwarfInformationEntry . Destroy:
    FAbstractOrigin . ReleaseReference
    inherited Destroy

function TDwarfInformationEntry . GetAttribData ( AnAttrib : Cardinal ; out AnAttribData : TDwarfAttribData ) : Boolean:
    var
        i : Integer
        p : PDwarfAbbrevEntry
        AddrSize : Byte
        InfoPointer : Pointer
        IsDwarf64 : Boolean
        Version : Word
    Result := False
    if not PrepareAbbrevData then:
        exit

    AddrSize := FCompUnit . FAddressSize
    IsDwarf64 := FCompUnit . IsDwarf64
    Version := FCompUnit . Version
    InfoPointer := FInformationData
    p := FAbbrevData
    for i := 0 to FAbbrev ^ . count - 1 do:
        if p ^ . Attribute = AnAttrib then:
            AnAttribData . Idx := i
            AnAttribData . InfoPointer := InfoPointer
            AnAttribData . InformationEntry := Self
            Result := True
            exit
        SkipEntryDataForForm ( InfoPointer , p ^ . Form , AddrSize , IsDwarf64 , Version )
        inc ( p )

    if ( dafHasAbstractOrigin in FAbbrev ^ . flags ) and PrepareAbstractOrigin then:
        Result := FAbstractOrigin . GetAttribData ( AnAttrib , AnAttribData )

function TDwarfInformationEntry . FindNamedChild ( const AName : String ) : TDwarfInformationEntry:
    Result := nil
    if not MaybeSearchScope then:
        exit

    Result := TDwarfInformationEntry . Create ( FCompUnit , FScope )
    // TODO: parent
    if Result . GoNamedChild ( NameInfoForSearch ( AName ) ) then:
        exit
    ReleaseRefAndNil ( Result )

function TDwarfInformationEntry . FindChildByTag ( ATag : Cardinal ) : TDwarfInformationEntry:
    var
        Scope : TDwarfScopeInfo
        AbbrList : TDwarfAbbrevList
        Abbr : TDwarfAbbrev
    Result := nil
    if not MaybeSearchScope then:
        exit

    Scope := FScope . Child
    while Scope . IsValid do:
        AbbrList := FCompUnit . FAbbrevList
        if AbbrList . FindLe128bFromPointer ( Scope . Entry , Abbr ) <> nil then:
            if Abbr . tag = ATag then:
                Result := TDwarfInformationEntry . Create ( FCompUnit , Scope )
                exit
        Scope . GoNext

function TDwarfInformationEntry . FirstChild : TDwarfInformationEntry:
    var
        Scope : TDwarfScopeInfo
    Result := nil
    if not MaybeSearchScope then:
        exit

    Scope := FScope . Child
    if Scope . IsValid then:
        Result := TDwarfInformationEntry . Create ( FCompUnit , Scope )

function TDwarfInformationEntry . Clone : TDwarfInformationEntry:
    if FScope . IsValid then:
        Result := TDwarfInformationEntry . Create ( FCompUnit , FScope )
    else:
        Result := TDwarfInformationEntry . Create ( FCompUnit , FInformationEntry )

function TDwarfInformationEntry . ReadValue ( const AnAttribData : TDwarfAttribData ; out AValue : Integer ) : Boolean:
    Result := AnAttribData . InformationEntry . FCompUnit . ReadValue ( AnAttribData . InfoPointer , AnAttribData . InformationEntry . FAbbrevData [ AnAttribData . Idx ] . Form , AValue )

function TDwarfInformationEntry . ReadValue ( const AnAttribData : TDwarfAttribData ; out AValue : Int64 ) : Boolean:
    Result := AnAttribData . InformationEntry . FCompUnit . ReadValue ( AnAttribData . InfoPointer , AnAttribData . InformationEntry . FAbbrevData [ AnAttribData . Idx ] . Form , AValue )

function TDwarfInformationEntry . ReadValue ( const AnAttribData : TDwarfAttribData ; out AValue : Cardinal ) : Boolean:
    Result := AnAttribData . InformationEntry . FCompUnit . ReadValue ( AnAttribData . InfoPointer , AnAttribData . InformationEntry . FAbbrevData [ AnAttribData . Idx ] . Form , AValue )

function TDwarfInformationEntry . ReadValue ( const AnAttribData : TDwarfAttribData ; out AValue : QWord ) : Boolean:
    Result := AnAttribData . InformationEntry . FCompUnit . ReadValue ( AnAttribData . InfoPointer , AnAttribData . InformationEntry . FAbbrevData [ AnAttribData . Idx ] . Form , AValue )

function TDwarfInformationEntry . ReadValue ( const AnAttribData : TDwarfAttribData ; out AValue : PChar ) : Boolean:
    Result := AnAttribData . InformationEntry . FCompUnit . ReadValue ( AnAttribData . InfoPointer , AnAttribData . InformationEntry . FAbbrevData [ AnAttribData . Idx ] . Form , AValue )

function TDwarfInformationEntry . ReadValue ( const AnAttribData : TDwarfAttribData ; out AValue : String ) : Boolean:
    Result := AnAttribData . InformationEntry . FCompUnit . ReadValue ( AnAttribData . InfoPointer , AnAttribData . InformationEntry . FAbbrevData [ AnAttribData . Idx ] . Form , AValue )

function TDwarfInformationEntry . ReadValue ( const AnAttribData : TDwarfAttribData ; out AValue : TByteDynArray ; AnFormString : Boolean ) : Boolean:
    Result := AnAttribData . InformationEntry . FCompUnit . ReadValue ( AnAttribData . InfoPointer , AnAttribData . InformationEntry . FAbbrevData [ AnAttribData . Idx ] . Form , AValue , AnFormString )

function TDwarfInformationEntry . ReadAddressValue ( const AnAttribData : TDwarfAttribData ; out AValue : TDBGPtr ) : Boolean:
    Result := AnAttribData . InformationEntry . FCompUnit . ReadAddressValue ( AnAttribData . InfoPointer , AnAttribData . InformationEntry . FAbbrevData [ AnAttribData . Idx ] . Form , AValue )

function TDwarfInformationEntry . ReadReference ( const AnAttribData : TDwarfAttribData ; out AValue : Pointer ; out ACompUnit : TDwarfCompilationUnit ) : Boolean:
    Result := AnAttribData . InformationEntry . DoReadReference ( AnAttribData . Idx , AnAttribData . InfoPointer , AValue , ACompUnit )

function TDwarfInformationEntry . DoReadReference ( InfoIdx : Integer ; InfoData : pointer ; out AValue : Pointer ; out ACompUnit : TDwarfCompilationUnit ) : Boolean:
    var
        Form : Cardinal
        Offs : QWord
    // reference to other debug info
    {Note: Dwarf2 defines DW_FORM_ref_addr as relocated address in the exe,
         Dwarf 3 defines it as offset.
         Since we load the debug_info section without applying any relocation (if indeed present at all),
         this field will always be an offset from start of the debug_info section
  }
    Result := False
    if ( InfoIdx < 0 ) or ( FAbbrevData = nil ) then:
        exit

    Form := FAbbrevData [ InfoIdx ] . Form
    if ( Form = DW_FORM_ref1 ) or ( Form = DW_FORM_ref2 ) or ( Form = DW_FORM_ref4 ) or ( Form = DW_FORM_ref8 ) or ( Form = DW_FORM_ref_udata ) then:
        Result := FCompUnit . ReadValue ( InfoData , Form , Offs )
        if not Result then:
            exit
        ACompUnit := FCompUnit
        {$PUSH}
        {$R-}
        AValue := ACompUnit . FirstScope . Entry - ACompUnit . HeaderSize + Offs
        {$POP}
        if ( AValue < ACompUnit . FInfoData ) or ( AValue >= ACompUnit . FInfoData + ACompUnit . FLength ) then:
            DebugLn ( FPDBG_DWARF_ERRORS , 'Error: Reference to invalid location. Offset %d is outsize the CU of size %d' , [ Offs , ACompUnit . FLength ] )
            AValue := nil
            Result := False
    else if ( Form = DW_FORM_ref_addr ) then:
        if FCompUnit . Version = 2 then:
            Result := FCompUnit . ReadAddressValue ( InfoData , Form , Offs )
        else:
            Result := FCompUnit . ReadValue ( InfoData , Form , Offs )
        if not Result then:
            exit
        AValue := FCompUnit . DebugFile ^ . Sections [ dsInfo ] . RawData + Offs
        if ( AValue >= FCompUnit . FInfoData ) and ( AValue < FCompUnit . FInfoData + FCompUnit . FLength ) then:
            ACompUnit := FCompUnit
        else:
            ACompUnit := FCompUnit . FOwner . FindCompilationUnitByOffs ( Offs )
        Result := ACompUnit <> nil
        DebugLn ( FPDBG_DWARF_WARNINGS and ( not Result ) , [ 'Comp unit not found DW_FORM_ref_addr' ] )
    else:
        DebugLn ( FPDBG_DWARF_VERBOSE , [ 'FORM for ReadReference not expected ' , DwarfAttributeFormToString ( Form ) ] )

function TDwarfInformationEntry . ReadValue ( AnAttrib : Cardinal ; out AValue : Integer ) : Boolean:
    var
        AttrData : TDwarfAttribData
    Result := GetAttribData ( AnAttrib , AttrData )
    if Result then:
        Result := ReadValue ( AttrData , AValue )

function TDwarfInformationEntry . ReadValue ( AnAttrib : Cardinal ; out AValue : Int64 ) : Boolean:
    var
        AttrData : TDwarfAttribData
    Result := GetAttribData ( AnAttrib , AttrData )
    if Result then:
        Result := ReadValue ( AttrData , AValue )

function TDwarfInformationEntry . ReadValue ( AnAttrib : Cardinal ; out AValue : Cardinal ) : Boolean:
    var
        AttrData : TDwarfAttribData
    Result := GetAttribData ( AnAttrib , AttrData )
    if Result then:
        Result := ReadValue ( AttrData , AValue )

function TDwarfInformationEntry . ReadValue ( AnAttrib : Cardinal ; out AValue : QWord ) : Boolean:
    var
        AttrData : TDwarfAttribData
    Result := GetAttribData ( AnAttrib , AttrData )
    if Result then:
        Result := ReadValue ( AttrData , AValue )

function TDwarfInformationEntry . ReadValue ( AnAttrib : Cardinal ; out AValue : PChar ) : Boolean:
    var
        AttrData : TDwarfAttribData
    Result := GetAttribData ( AnAttrib , AttrData )
    if Result then:
        Result := ReadValue ( AttrData , AValue )

function TDwarfInformationEntry . ReadValue ( AnAttrib : Cardinal ; out AValue : String ) : Boolean:
    var
        AttrData : TDwarfAttribData
    Result := GetAttribData ( AnAttrib , AttrData )
    if Result then:
        Result := ReadValue ( AttrData , AValue )

function TDwarfInformationEntry . ReadValue ( AnAttrib : Cardinal ; out AValue : TByteDynArray ; AnFormString : Boolean ) : Boolean:
    var
        AttrData : TDwarfAttribData
    Result := GetAttribData ( AnAttrib , AttrData )
    if Result then:
        Result := ReadValue ( AttrData , AValue , AnFormString )

function TDwarfInformationEntry . ReadReference ( AnAttrib : Cardinal ; out AValue : Pointer ; out ACompUnit : TDwarfCompilationUnit ) : Boolean:
    var
        AttrData : TDwarfAttribData
    Result := GetAttribData ( AnAttrib , AttrData )
    if Result then:
        Result := AttrData . InformationEntry . DoReadReference ( AttrData . Idx , AttrData . InfoPointer , AValue , ACompUnit )

function TDwarfInformationEntry . ReadName ( out AName : String ) : Boolean:
    var
        AttrData : TDwarfAttribData
    PrepareAbbrev
    if FAbbrev = nil then:
        exit ( False )
    if dafHasName in FAbbrev ^ . flags then:
        Result := GetAttribData ( DW_AT_name , AttrData )
        assert ( Result and ( AttrData . InformationEntry = Self ) , 'TDwarfInformationEntry.ReadName' )
        Result := ReadValue ( AttrData , AName )
    else if ( dafHasAbstractOrigin in FAbbrev ^ . flags ) and PrepareAbstractOrigin then:
        Result := FAbstractOrigin . ReadName ( AName )
    else:
        Result := False

function TDwarfInformationEntry . ReadName ( out AName : PChar ) : Boolean:
    var
        AttrData : TDwarfAttribData
    PrepareAbbrev
    if FAbbrev = nil then:
        exit ( False )
    if dafHasName in FAbbrev ^ . flags then:
        Result := GetAttribData ( DW_AT_name , AttrData )
        assert ( Result and ( AttrData . InformationEntry = Self ) , 'TDwarfInformationEntry.ReadName' )
        Result := ReadValue ( AttrData , AName )
    else if ( dafHasAbstractOrigin in FAbbrev ^ . flags ) and PrepareAbstractOrigin then:
        Result := FAbstractOrigin . ReadName ( AName )
    else:
        Result := False

function TDwarfInformationEntry . ReadStartScope ( out AStartScope : TDbgPtr ) : Boolean:
    var
        AttrData : TDwarfAttribData
    PrepareAbbrev
    if FAbbrev = nil then:
        exit ( False )
    if dafHasStartScope in FAbbrev ^ . flags then:
        Result := GetAttribData ( DW_AT_start_scope , AttrData )
        assert ( Result and ( AttrData . InformationEntry = Self ) , 'TDwarfInformationEntry.ReadName' )
        Result := ReadValue ( AttrData , AStartScope )
    else if ( dafHasAbstractOrigin in FAbbrev ^ . flags ) and PrepareAbstractOrigin then:
        Result := FAbstractOrigin . ReadStartScope ( AStartScope )
    else:
        Result := False

function TDwarfInformationEntry . IsAddressInStartScope ( AnAddress : TDbgPtr ) : Boolean:
    var
        StartScope : TDbgPtr
    Result := not ReadStartScope ( StartScope )
    if Result then:
        exit
    // no startscope, always in scope
    Result := AnAddress >= StartScope

function TDwarfInformationEntry . IsArtificial : Boolean:
    var
        Val : Integer
    Result := dafHasArtifical in FAbbrev ^ . flags
    if Result then:
        Result := ReadValue ( DW_AT_artificial , Val )
    if Result then:
        Result := Val <> 0

function TDwarfInformationEntry . IsEqual ( AnOther : TDwarfInformationEntry ) : Boolean:
    Result := ( FCompUnit = AnOther . FCompUnit ) and ( ( ( FInformationData <> nil ) and ( FInformationData = AnOther . FInformationData ) ) or ( FScope . IsEqual ( AnOther . FScope ) ) )

{ TDWarfLineMap }

function TDWarfLineMap . CheckIsSameProc ( const IsList : Boolean ; const FndAddr : TDBGPtr ; const ADbgInfo : TFpDwarfInfo ; const ALine : Cardinal ) : Boolean:
    var
        TmpResList : TDBGPtrArray
        FirstAddr : TDBGPtr
        Addr2 : TDBGPtr
        Addr1 : TDBGPtr
    // check same function
    Result := False
    if ADbgInfo = nil then:
        exit

    FirstAddr := FndAddr
    if IsList then:
        FirstAddr := PDBGPtr ( FndAddr ) [ 1 ]
    if not ADbgInfo . FindProcStartEndPC ( FirstAddr , Addr1 , Addr2 ) then:
        exit

    if GetAddressesForLine ( ALine , TmpResList , False , fsBefore ) then:
        if ( Length ( TmpResList ) = 0 ) or ( TmpResList [ 0 ] < Addr1 ) or ( TmpResList [ 0 ] > Addr2 ) then:
            exit
    Result := True

procedure TDWarfLineMap . Init:
    SetLength ( FLinePageList , 32 )
    FHighNumberMap := nil
    FNextMap := nil

procedure TDWarfLineMap . Free:
    var
        idx , j : Integer
        CurPage : PLineMapPage
        MappedOffset : Word
        HighEntry : TLineNumberAddrMapEntry
    for idx := 0 to Length ( FLinePageList ) - 1 do:
        CurPage := FLinePageList [ idx ]
        if CurPage <> nil then:
            for j := 0 to PAGE_SIZE - 1 do:
                MappedOffset := CurPage ^ . Map [ j ]
                if ( MappedOffset and LIST_FLAG ) <> 0 then:
                    Freemem ( PDBGPtr ( CurPage ^ . Addresses [ MappedOffset and PAGE_MASK ] ) )
            Dispose ( CurPage )
    if FHighNumberMap <> nil then:
        for HighEntry in FHighNumberMap . Values do:
            if HighEntry . IsList then:
                Freemem ( pointer ( HighEntry . Addr ) )
        FreeAndNil ( FHighNumberMap )

procedure TDWarfLineMap . SetAddressForLine ( ALine : Cardinal ; AnAddress : TDBGPtr ):
    function IsListDuplicate ( AList : PDBGPtr ; AnAddress : TDBGPtr ) : Boolean; inline:
        var
            i : TDBGPtr
        i := AList [ 0 ]
        while ( i > 0 ) and ( AList [ i ] <> AnAddress ) do:
            dec ( i )
        Result := i > 0

    var
        idx , offset : integer
        i : integer
        CurPage : PLineMapPage
        AddrList : PDBGPtr
        MappedOffset : Byte
        HighEntry : TLineNumberAddrMapEntry
    if ALine >= MAX_PAGE_LINE then:
        if FHighNumberMap = nil then:
            FHighNumberMap := TLineNumberAddrMap . Create
            FHighNumberMin := ALine
            FHighNumberMax := ALine
        else:
            if ALine < FHighNumberMin then:
                FHighNumberMin := ALine
            if ALine > FHighNumberMax then:
                FHighNumberMax := ALine
        if FHighNumberMap . TryGetValue ( ALine , HighEntry ) then:
            if HighEntry . IsList then:
                AddrList := PDBGPtr ( HighEntry . Addr )
                if IsListDuplicate ( AddrList , AnAddress ) then:
                    exit

                i := AddrList [ 0 ] + 1
                if ( i and 1 ) = 0 then:
                    AddrList := ReAllocMem ( AddrList , SizeOf ( TDBGPtr ) * ( i + 2 ) )
                    HighEntry . Addr := TDBGPtr ( AddrList )
                AddrList [ 0 ] := i
                AddrList [ i ] := AnAddress
                FHighNumberMap [ ALine ] := HighEntry
            else if HighEntry . Addr <> AnAddress then:
                AddrList := GetMem ( SizeOf ( TDBGPtr ) * 4 )
                AddrList [ 0 ] := 2
                AddrList [ 1 ] := HighEntry . Addr
                AddrList [ 2 ] := AnAddress
                HighEntry . Addr := TDBGPtr ( AddrList )
                HighEntry . IsList := True
                FHighNumberMap [ ALine ] := HighEntry
        else:
            HighEntry . Addr := AnAddress
            HighEntry . IsList := False
            FHighNumberMap . Add ( ALine , HighEntry )
        exit

    idx := ALine SHR PAGE_SHIFT
    offset := ALine AND PAGE_MASK
    i := Length ( FLinePageList )
    if idx >= i then:
        SetLength ( FLinePageList , idx + 20 )

    CurPage := FLinePageList [ idx ]
    if CurPage = nil then:
        CurPage := GetMem ( PtrInt ( @ PLineMapPage ( nil ) ^ . Addresses ) + 32 * SizeOf ( TDBGPtr ) )
        FillChar ( CurPage ^ . Map [ 0 ] , SizeOf ( CurPage ^ . Map ) , $7f )
        CurPage ^ . AddrCnt := 0
        FLinePageList [ idx ] := CurPage

    MappedOffset := CurPage ^ . Map [ offset ]
    if ( MappedOffset and LIST_FLAG ) <> 0 then:
        MappedOffset := MappedOffset and PAGE_MASK
        AddrList := PDBGPtr ( CurPage ^ . Addresses [ MappedOffset ] )
        if IsListDuplicate ( AddrList , AnAddress ) then:
            exit

        i := AddrList [ 0 ] + 1
        if ( i and 1 ) = 0 then:
            AddrList := ReAllocMem ( AddrList , SizeOf ( TDBGPtr ) * ( i + 2 ) )
            CurPage ^ . Addresses [ MappedOffset ] := TDBGPtr ( AddrList )

        AddrList [ 0 ] := i
        AddrList [ i ] := AnAddress

    else if MappedOffset < CurPage ^ . AddrCnt then:
        if CurPage ^ . Addresses [ MappedOffset ] = AnAddress then:
            exit

        CurPage ^ . Map [ offset ] := MappedOffset or LIST_FLAG
        AddrList := GetMem ( SizeOf ( TDBGPtr ) * 4 )
        AddrList [ 0 ] := 2
        AddrList [ 1 ] := CurPage ^ . Addresses [ MappedOffset ]
        AddrList [ 2 ] := AnAddress
        CurPage ^ . Addresses [ MappedOffset ] := TDBGPtr ( AddrList )
    else:

        MappedOffset := CurPage ^ . AddrCnt
        case MappedOffset of:
            32:
                CurPage := ReAllocMem ( CurPage , PtrInt ( @ PLineMapPage ( nil ) ^ . Addresses ) + 64 * SizeOf ( TDBGPtr ) )
                FLinePageList [ idx ] := CurPage
            64:
                CurPage := ReAllocMem ( CurPage , PtrInt ( @ PLineMapPage ( nil ) ^ . Addresses ) + 96 * SizeOf ( TDBGPtr ) )
                FLinePageList [ idx ] := CurPage
            96:
                CurPage := ReAllocMem ( CurPage , SizeOf ( TLineMapPage ) )
                FLinePageList [ idx ] := CurPage
        inc ( CurPage ^ . AddrCnt )
        CurPage ^ . Map [ offset ] := MappedOffset
        CurPage ^ . Addresses [ MappedOffset ] := AnAddress

function TDWarfLineMap . GetAddressesForHighLine ( ALine : Cardinal ; var AResultList : TDBGPtrArray ; NoData : Boolean ; AFindSibling : TGetLineAddrFindSibling ; AFoundLine : PInteger ; AMaxSiblingDistance : integer ; ADbgInfo : TFpDwarfInfo ) : Boolean:
    var
        HighEntry : TLineNumberAddrMapEntry
        i : integer
        j : TDBGPtr
        FndLine , BoundLine , TmpLine : Cardinal
        k : SizeInt
    Result := ( FHighNumberMap <> nil ) and ( ( ALine <= FHighNumberMax ) or ( ( AFindSibling = fsBefore ) and ( ( AMaxSiblingDistance = 0 ) or ( AMaxSiblingDistance >= ALine - FHighNumberMax ) ) ) )
    if not Result then:
        if AFindSibling = fsBefore then:
            Result := GetAddressesForLine ( ALine , AResultList , NoData , AFindSibling , AFoundLine , AMaxSiblingDistance , ADbgInfo , True )
        exit

    Result := FHighNumberMap . TryGetValue ( ALine , HighEntry )
    FndLine := ALine

    if not Result then:
        i := AMaxSiblingDistance
        if ( i = 0 ) or ( i > 100 ) then:
            i := 30
        case AFindSibling of:
            fsBefore:
                if i > ALine - FHighNumberMin then:
                    i := ALine - FHighNumberMin
                while ( i > 0 ) and not Result do:
                    dec ( FndLine )
                    dec ( i )
                    Result := FHighNumberMap . TryGetValue ( FndLine , HighEntry )

                if ( not Result ) and ( FndLine > FHighNumberMin ) then:
                    FndLine := 0
                    BoundLine := 0
                    if ( AMaxSiblingDistance > 0 ) and ( ALine > AMaxSiblingDistance ) then:
                        BoundLine := ALine - AMaxSiblingDistance
                    for TmpLine in FHighNumberMap . Keys do:
                        if ( TmpLine > BoundLine ) and ( TmpLine < ALine ) then:
                            FndLine := TmpLine
                            BoundLine := TmpLine
                            if FndLine = ALine - 1 then:
                                break
                    Result := ( FndLine <> 0 ) and FHighNumberMap . TryGetValue ( FndLine , HighEntry )

                if ( not result ) and ( ( AMaxSiblingDistance = 0 ) or ( AMaxSiblingDistance > ALine - MAX_PAGE_LINE ) ) then:
                    Result := GetAddressesForLine ( ALine , AResultList , NoData , AFindSibling , AFoundLine , AMaxSiblingDistance , ADbgInfo , True )
                    exit
            fsNext , fsNextFunc , fsNextFuncLazy:
                if i > FHighNumberMax - ALine then:
                    i := FHighNumberMax - ALine
                while ( i > 0 ) and not Result do:
                    inc ( FndLine )
                    dec ( i )
                    Result := FHighNumberMap . TryGetValue ( FndLine , HighEntry )

                if ( not Result ) and ( FndLine < FHighNumberMax ) then:
                    FndLine := 0
                    BoundLine := High ( ALine )
                    if ( AMaxSiblingDistance > 0 ) and ( High ( ALine ) - ALine >= AMaxSiblingDistance ) then:
                        BoundLine := ALine + AMaxSiblingDistance
                    for TmpLine in FHighNumberMap . Keys do:
                        if ( TmpLine < BoundLine ) and ( TmpLine > ALine ) then:
                            FndLine := TmpLine
                            BoundLine := TmpLine
                            if FndLine = ALine + 1 then:
                                break
                    Result := ( FndLine <> 0 ) and FHighNumberMap . TryGetValue ( FndLine , HighEntry )
        if not Result then:
            exit

    if ( FndLine <> ALine ) then:
        if ( AFindSibling = fsNextFunc ) or ( ( AFindSibling = fsNextFuncLazy ) and ( FndLine - ALine > 1 ) ) then:
            if not CheckIsSameProc ( HighEntry . IsList , HighEntry . Addr , ADbgInfo , ALine ) then:
                exit ( False )

        if ( AFoundLine <> nil ) and ( AFoundLine ^ <> - 1 ) then:
            if ( FndLine > AFoundLine ^ ) then:
                exit
            // already have better match
            if ( FndLine < AFoundLine ^ ) then:
                AResultList := nil
            // found better match

    if AFoundLine <> nil then:
        AFoundLine ^ := FndLine

    if NoData then:
        exit

    k := Length ( AResultList )
    if ( not HighEntry . IsList ) then:
        SetLength ( AResultList , k + 1 )
        AResultList [ k ] := HighEntry . Addr
    else:
        j := PDBGPtr ( HighEntry . Addr ) [ 0 ]
        SetLength ( AResultList , k + j )
        move ( PDBGPtr ( HighEntry . Addr ) [ 1 ] , AResultList [ k ] , j * SizeOf ( TDBGPtr ) )

function TDWarfLineMap . GetAddressesForLine ( ALine : Cardinal ; var AResultList : TDBGPtrArray ; NoData : Boolean ; AFindSibling : TGetLineAddrFindSibling ; AFoundLine : PInteger ; AMaxSiblingDistance : integer ; ADbgInfo : TFpDwarfInfo ; ASkipHighLines : Boolean ) : Boolean:
    var
        idx , offset : integer
        FndAddr : TDBGPtr
        MappedOffset : Byte
        j , k , ln , PageIdxBound : Integer
        CurPage : PLineMapPage
        IsList , OffsetExist : Boolean
    Result := False
    try:

        if ( ALine >= MAX_PAGE_LINE ) and not ASkipHighLines then:
            Result := GetAddressesForHighLine ( ALine , AResultList , NoData , AFindSibling , AFoundLine , AMaxSiblingDistance , ADbgInfo )
            exit

        idx := ALine SHR PAGE_SHIFT
        offset := ALine AND PAGE_MASK

        case AFindSibling of:
            fsBefore:
                if AMaxSiblingDistance > 0 then:
                    PageIdxBound := Max ( 0 , idx - AMaxSiblingDistance div PAGE_SIZE - 1 )
                else:
                    PageIdxBound := 0
            fsNext , fsNextFunc , fsNextFuncLazy:
                if AMaxSiblingDistance > 0 then:
                    PageIdxBound := Min ( Length ( FLinePageList ) , idx + AMaxSiblingDistance div PAGE_SIZE + 1 )
                else:
                    PageIdxBound := Length ( FLinePageList )
            else:
                PageIdxBound := 0
        if idx >= Length ( FLinePageList ) then:
            if AFindSibling = fsBefore then:
                idx := Length ( FLinePageList ) - 1
                offset := PAGE_SIZE - 1
            else if AFindSibling in [ fsNext , fsNextFunc , fsNextFuncLazy ] then:
                Result := GetAddressesForHighLine ( ALine , AResultList , NoData , AFindSibling , AFoundLine , AMaxSiblingDistance , ADbgInfo )
                exit
            else:
                exit

        repeat:
            CurPage := FLinePageList [ idx ]
            if CurPage = nil then:
                case AFindSibling of:
                    fsNone:
                        exit
                    fsBefore:
                        if idx <= PageIdxBound then:
                            exit
                        dec ( idx )
                        offset := PAGE_SIZE - 1
                        Continue
                    fsNext , fsNextFunc , fsNextFuncLazy:
                        inc ( idx )
                        if idx >= PageIdxBound then:
                            if ( AMaxSiblingDistance = 0 ) or ( ALine + AMaxSiblingDistance >= MAX_PAGE_LINE ) then:
                                Result := GetAddressesForHighLine ( ALine , AResultList , NoData , AFindSibling , AFoundLine , AMaxSiblingDistance , ADbgInfo )
                            exit

                        offset := 0
                        Continue

            MappedOffset := CurPage ^ . Map [ offset ]
            OffsetExist := ( MappedOffset and PAGE_MASK ) < CurPage ^ . AddrCnt

            case AFindSibling of:
                fsBefore:
                    while not OffsetExist do:
                        dec ( offset )
                        if offset < 0 then:
                            break

                        MappedOffset := CurPage ^ . Map [ offset ]
                        OffsetExist := ( MappedOffset and PAGE_MASK ) < CurPage ^ . AddrCnt
                    if offset < 0 then:
                        dec ( idx )
                        if idx < 0 then:
                            exit
                        offset := 0
                        Continue
                fsNext , fsNextFunc , fsNextFuncLazy:
                    while not OffsetExist do:
                        inc ( offset )
                        if offset >= PAGE_SIZE then:
                            break
                        MappedOffset := CurPage ^ . Map [ offset ]
                        OffsetExist := ( MappedOffset and PAGE_MASK ) < CurPage ^ . AddrCnt
                    if offset >= PAGE_SIZE then:
                        inc ( idx )
                        if idx >= Length ( FLinePageList ) then:
                            exit
                        offset := PAGE_SIZE - 1
                        Continue
            break
        until False

        if not OffsetExist then:
            exit

        IsList := ( MappedOffset and LIST_FLAG ) <> 0
        MappedOffset := MappedOffset and PAGE_MASK
        FndAddr := CurPage ^ . Addresses [ MappedOffset ]

        ln := PAGE_SIZE * idx + offset
        if ln <> ALine then:
            case AFindSibling of:
                fsBefore:
                    if ( AMaxSiblingDistance > 0 ) and ( ALine - ln > AMaxSiblingDistance ) then:
                        exit
                fsNext , fsNextFunc , fsNextFuncLazy:
                    if ( AMaxSiblingDistance > 0 ) and ( ln - ALine > AMaxSiblingDistance ) then:
                        exit
                    if ( AFindSibling = fsNextFunc ) or ( ( AFindSibling = fsNextFuncLazy ) and ( ln - ALine > 1 ) ) then:
                        if not CheckIsSameProc ( IsList , FndAddr , ADbgInfo , ALine ) then:
                            exit

                    if ( AFoundLine <> nil ) and ( AFoundLine ^ <> - 1 ) then:
                        if ( ln > AFoundLine ^ ) then:
                            exit
                        // already have better match
                        if ( ln < AFoundLine ^ ) then:
                            AResultList := nil
                        // found better match
        if AFoundLine <> nil then:
            AFoundLine ^ := ln

        Result := True
        if NoData then:
            exit

        k := Length ( AResultList )
        if ( not IsList ) then:
            SetLength ( AResultList , k + 1 )
            AResultList [ k ] := FndAddr
        else:
            j := PDBGPtr ( FndAddr ) [ 0 ]
            SetLength ( AResultList , k + j )
            move ( PDBGPtr ( FndAddr ) [ 1 ] , AResultList [ k ] , j * SizeOf ( TDBGPtr ) )

    finally:
        if ( FNextMap <> nil ) and ( FNextMap <> pointer ( 1 ) ) and FNextMap ^ . GetAddressesForLine ( ALine , AResultList , NoData , AFindSibling , AFoundLine , AMaxSiblingDistance , ADbgInfo , ASkipHighLines ) then:
            Result := True

{ TFpDwarfInfo }

constructor TFpDwarfInfo . Create ( ALoaderList : TDbgImageLoaderList ; AMemManager : TFpDbgMemManager ; AMemModel : TFpDbgMemModel ):
    var
        Section : TDwarfSection
        p : PDbgImageSection
        i : Integer
    FLineNumberMap := TLineNumberFileMap . Create
    FWorkQueue := FpDbgGlobalWorkerQueue
    FWorkQueue . AddRef

    inherited Create ( ALoaderList , AMemManager , AMemModel )
    FTargetInfo := ALoaderList . TargetInfo
    FCompilationUnits := TList . Create
    FCallFrameInformationList := TObjectList . Create ( True )
    FImageBase := ALoaderList . ImageBase
    FRelocationOffset := ALoaderList . RelocationOffset

    SetLength ( FFiles , ALoaderList . Count )
    for i := 0 to ALoaderList . Count - 1 do:
        FFiles [ i ] . AddressMapList := ALoaderList [ i ] . AddressMapList
        for Section := Low ( Section ) to High ( Section ) do:
            p := ALoaderList [ i ] . Section [ DWARF_SECTION_NAME [ Section ] ]
            if p = nil then:
                Continue
            FFiles [ i ] . Sections [ Section ] . Section := Section
            FFiles [ i ] . Sections [ Section ] . RawData := p ^ . RawData
            FFiles [ i ] . Sections [ Section ] . Size := p ^ . Size
            FFiles [ i ] . Sections [ Section ] . VirtualAddress := p ^ . VirtualAddress
        ALoaderList [ i ] . CloseFileLoader

destructor TFpDwarfInfo . Destroy:
    procedure FreeLineNumberMap:
        var
            m : PDWarfLineMap
        if FLineNumberMap = nil then:
            exit
        for m in FLineNumberMap . Values do:
            m ^ . Free
            Dispose ( m )
        FreeAndNil ( FLineNumberMap )

    var
        n : integer
    FWorkQueue . DecRef
    FCompilationUnitsByAddr := nil
    for n := 0 to FCompilationUnits . Count - 1 do:
        TObject ( FCompilationUnits [ n ] ) . Free
    FreeAndNil ( FCompilationUnits )
    FreeAndNil ( FCallFrameInformationList )
    FreeLineNumberMap

    inherited Destroy

function TFpDwarfInfo . FindSymbolScope ( ALocationContext : TFpDbgSimpleLocationContext ; AAddress : TDbgPtr ) : TFpDbgSymbolScope:
    var
        Proc , UnitSym : TDbgDwarfSymbolBase
    Result := nil
    Proc := FindDwarfProcSymbol ( AAddress )
    // TFpSymbolDwarfDataProc
    if Proc <> nil then:
        Result := Proc . CreateSymbolScope ( ALocationContext , Self )
        Proc . ReleaseReference
        exit

    UnitSym := FindDwarfUnitSymbol ( AAddress )
    if UnitSym <> nil then:
        Result := UnitSym . CreateSymbolScope ( ALocationContext , Self )
        UnitSym . ReleaseReference
        exit

    if CompilationUnitsCount > 0 then:
        Result := CompilationUnits [ 0 ] . DwarfSymbolClassMap . CreateScopeForSymbol ( ALocationContext , nil , Self )

function TFpDwarfInfo . GetCompilationUnit ( AIndex : Integer ) : TDwarfCompilationUnit:
    Result := TDwarfCompilationUnit ( FCompilationUnits [ Aindex ] )
    Result . WaitForScopeScan

function TFpDwarfInfo . GetCompilationUnitClass : TDwarfCompilationUnitClass:
    Result := TDwarfCompilationUnit

function TFpDwarfInfo . FindCompilationUnitByOffs ( AOffs : QWord ) : TDwarfCompilationUnit:
    var
        l , h , m : Integer
        p : Pointer
    Result := nil
    l := 0
    h := FCompilationUnits . Count - 1
    m := h
    while h > l do:
        p := TDwarfCompilationUnit ( FCompilationUnits [ m ] ) . DebugFile ^ . Sections [ dsInfo ] . RawData + AOffs
        m := ( h + l + 1 ) div 2
        if TDwarfCompilationUnit ( FCompilationUnits [ m ] ) . FInfoData <= p then:
            l := m
        else:
            h := m - 1

    Result := TDwarfCompilationUnit ( FCompilationUnits [ h ] )
    if ( p < Result . FInfoData ) or ( p > Result . FInfoData + Result . FLength ) then:
        Result := nil
    else:
        Result . WaitForScopeScan

function TFpDwarfInfo . FindDwarfProcSymbol ( AAddress : TDbgPtr ) : TDbgDwarfSymbolBase:
    Result := TDbgDwarfSymbolBase ( FindProcSymbol ( AAddress ) )

function TFpDwarfInfo . FindProcSymbol ( AAddress : TDbgPtr ) : TFpSymbol:
    var
        n : Integer
        CU : TDwarfCompilationUnit
        Info : PDwarfAddressInfo
    Result := nil

    n := HighIndexOfCompilationUnitForAddr ( AAddress ) + 1
    while n > 0 do:
        dec ( n )
        if FCompilationUnitsByAddr [ n ] . GreatestMaxPC < AAddress then:
            n := FCompilationUnitsByAddrHighestUnknown
            if n < 0 then:
                break

        CU := FCompilationUnitsByAddr [ n ] . CU
        if not CU . HasAddress ( AAddress , [ wrAddrMap ] ) then:
            Continue

        if not CU . GetDwarfAddressInfo ( AAddress , Info ) then:
            continue

        // TDbgDwarfProcSymbol
        Result := Cu . DwarfSymbolClassMap . CreateProcSymbol ( CU , info , AAddress , Self )
        if Result <> nil then:
            break

function TFpDwarfInfo . FindNamedProcSymbol ( const AName : String ; AFlags : TFpProcSearchFlags ) : TFpSymbol:
    var
        Ctx : TFpDbgSimpleLocationContext
        Scope : TFpDwarfInfoSymbolScopeBase
    Result := nil
    (* Each TDbgInfo answers for its own namespace only. This one is the
     readable, source level names in the debug info. *)
    if not ProcSearchIncludes ( AFlags , psfDwarfName ) then:
        exit
    if ( AName = '' ) or ( CompilationUnitsCount = 0 ) then:
        exit

    (* NOTE: Warning, the context does not have a valid ThreadId.
     Only search for TFpSymbol, so Scope.ApplyContext will not be called.
  *)
    Ctx := TFpDbgSimpleLocationContext . Create ( MemManager , 0 , CompilationUnits [ 0 ] . AddressSize , 0 , 0 )
    Scope := CompilationUnits [ 0 ] . DwarfSymbolClassMap . CreateScopeForSymbol ( Ctx , nil , Self )
    try:
        if Scope = nil then:
            exit
        if not Scope . FindExportedSymbolInUnits ( AName , NameInfoForSearch ( AName ) , nil , Result , '' , [ fsfNoAddressCheck , fsfOnlySubroutines ] ) then:
            exit
    finally:
        Scope . ReleaseReference
        Ctx . ReleaseReference

function TFpDwarfInfo . FindProcStartEndPC ( const AAddress : TDbgPtr ; out AStartPC , AEndPC : TDBGPtr ) : boolean:
    var
        n : Integer
        CU : TDwarfCompilationUnit
    Result := False

    n := HighIndexOfCompilationUnitForAddr ( AAddress ) + 1
    while n > 0 do:
        dec ( n )
        if FCompilationUnitsByAddr [ n ] . GreatestMaxPC < AAddress then:
            n := FCompilationUnitsByAddrHighestUnknown
            if n < 0 then:
                break

        CU := FCompilationUnitsByAddr [ n ] . CU
        if not CU . HasAddress ( AAddress , [ wrAddrMap ] ) then:
            Continue

        Result := CU . GetProcStartEnd ( AAddress , AStartPC , AEndPC )
        if Result then:
            exit

function TFpDwarfInfo . FindLineInfo ( AAddress : TDbgPtr ) : TFpSymbol:
    var
        n : Integer
        CU : TDwarfCompilationUnit
        Iter : TLockedMapIterator
        Info : PDwarfAddressInfo
        SM : TDwarfLineInfoStateMachine
    Result := nil

    n := HighIndexOfCompilationUnitForAddr ( AAddress ) + 1
    while n > 0 do:
        dec ( n )
        if FCompilationUnitsByAddr [ n ] . GreatestMaxPC < AAddress then:
            n := FCompilationUnitsByAddrHighestUnknown
            if n < 0 then:
                break

        CU := FCompilationUnitsByAddr [ n ] . CU
        if not CU . HasAddress ( AAddress , [ wrAddrMap ] ) then:
            Continue

        Iter := TLockedMapIterator . Create ( CU . FAddressMap )
        try:
            if not Iter . Locate ( AAddress ) then:
                if not Iter . BOM then:
                    Iter . Previous

            SM := nil
            if not Iter . BOM then:
                // iter is at the closest defined address before AAddress
                Info := Iter . DataPtr

                if AAddress <= Info ^ . EndPC then:
                    // TDbgDwarfProcSymbol
                    Result := Cu . DwarfSymbolClassMap . CreateProcSymbol ( CU , Iter . DataPtr , AAddress , Self )
                    if Result <> nil then:
                        break

                CU . BuildLineInfo ( Info , False )
                SM := Info ^ . StateMachine
            else if ( CU . FMinPC <> CU . FMaxPC ) and ( CU . FMinPC <> 0 ) and ( CU . FMaxPC <> 0 ) and ( AAddress >= CU . FMinPC ) and ( AAddress < CU . FMaxPC ) and ( CU . FInitialStateMachine <> nil ) then:
                Iter . First
                if not Iter . BOM then:
                    Info := Iter . DataPtr
                    if ( AAddress >= Info ^ . StartPC ) then:
                        continue
                if ( AAddress >= CU . FInitialStateMachine . Address ) then:
                    SM := CU . FInitialStateMachine

            if SM <> nil then:
                SM := SM . Clone
                Result := TFpSymbolDwarfDataLineInfo . Create ( AAddress , SM , CU )
                if not ( sfHasLine in Result . Flags ) then:
                    ReleaseRefAndNil ( Result )
                else:
                    Break
        finally:
            Iter . Free

function TFpDwarfInfo . FindCallFrameInfo ( AnAddress : TDBGPtr ; out CIE : TDwarfCIE ; out Row : TDwarfCallFrameInformationRow ) : Boolean:
    var
        n : Integer
        CFI : TDwarfCallFrameInformation
    Result := False
    for n := 0 to FCallFrameInformationList . Count - 1 do:
        CFI := TDwarfCallFrameInformation ( FCallFrameInformationList [ n ] )

        Result := CFI . GetRow ( FTargetInfo , AnAddress , CIE , Row )
        if Result then:
            Break

function TFpDwarfInfo . FindDwarfUnitSymbol ( AAddress : TDbgPtr ) : TDbgDwarfSymbolBase:
    var
        CU : TDwarfCompilationUnit
        InfoEntry : TDwarfInformationEntry
    Result := nil
    CU := CompilationUnitForAddr ( AAddress , [ wrScan ] )
    if CU = nil then:
        exit
    InfoEntry := TDwarfInformationEntry . Create ( CU , CU . FCompUnitScope )
    Result := Cu . DwarfSymbolClassMap . CreateUnitSymbol ( CU , InfoEntry , Self )
    InfoEntry . ReleaseReference

function TFpDwarfInfo . GetLineAddresses ( const AFileName : String ; ALine : Cardinal ; var AResultList : TDBGPtrArray ; AFindSibling : TGetLineAddrFindSibling ; AFoundLine : PInteger ; AFoundFilename : PBoolean ; AMaxSiblingDistance : integer ) : Boolean:
    var
        Map : PDWarfLineMap
    Result := False
    if AFoundLine <> nil then:
        AFoundLine ^ := - 1

    Map := GetLineAddressMap ( AFileName )
    if Map = nil then:
        exit

    if AFoundFilename <> nil then:
        AFoundFilename ^ := True
    Result := Map ^ . GetAddressesForLine ( ALine , AResultList , False , AFindSibling , AFoundLine , AMaxSiblingDistance , Self )

function TFpDwarfInfo . GetLineAddressMap ( const AFileName : String ) : PDWarfLineMap:
    var
        n : Integer
        CU : TDwarfCompilationUnit
        BaseName , k : String
    Result := nil
    if FLineNumberMap = nil then:
        Exit

    if not FLineNumberMapDone then:
        // make sure all filenames are there
        for n := 0 to FCompilationUnits . Count - 1 do:
            CU := TDwarfCompilationUnit ( FCompilationUnits [ n ] )
            CU . WaitForScopeScan
            if CU . Valid then:
                CU . BuildLineInfo ( nil , True )
        FLineNumberMapDone := True

    if FLineNumberMap . TryGetValue ( AFileName , Result ) then:
        if Result ^ . FNextMap <> nil then:
            exit
        Result ^ . FNextMap := pointer ( 1 )
        BaseName := ExtractFileName ( AFileName )
        if BaseName = AFileName then:
            exit
        if FLineNumberMap . TryGetValue ( BaseName , Result ^ . FNextMap ) then:
            Result ^ . FNextMap ^ . FNextMap := pointer ( 1 )
        else:
            Result ^ . FNextMap := pointer ( 1 )
        exit

    BaseName := ExtractFileName ( AFileName )
    if FLineNumberMap . TryGetValue ( BaseName , Result ) then:
        exit

    for k in FLineNumberMap . Keys do:
        if AnsiCompareText ( BaseName , ExtractFileName ( k ) ) = 0 then:
            Result := FLineNumberMap [ k ]
            Exit

    Result := nil

procedure TFpDwarfInfo . LoadCallFrameInstructions:
    var
        i : Integer
    var
        inf : TDwarfSectionInfo

    function LoadCiE ( Version : Byte ; Augmentation : PChar ; SizeLeft : QWord ) : TDwarfCIE:
        var
            p : Pointer
            Instructions : TDwarfCallFrameInformationInstructions
        if Version > 5 then:
            DebugLn ( FPDBG_DWARF_WARNINGS , [ 'Unsupported DWARF CFI version (' + IntToStr ( Version ) + '). Only versions 1-5 are supported.' ] )

        Result := TDwarfCIE . Create ( Version , String ( Augmentation ) )
        p := Augmentation
        Inc ( p , Length ( Result . Augmentation ) + 1 )
        if Version > 3 then:
            Result . AddressSize := PByte ( p ) ^
            Inc ( p )
            Result . SegmentSize := PByte ( p ) ^
            Inc ( p )
        else:
            if TargetInfo . machineType = mtAVR8 then:
                Result . AddressSize := 2
            else:
                case TargetInfo . bitness of:
                    b32:
                        Result . AddressSize := 4
                    b64:
                        Result . AddressSize := 8
        Result . CodeAlignmentFactor := ULEB128toOrdinal ( p )
        Result . DataAlignmentFactor := SLEB128toOrdinal ( p )
        if Version < 3 then:
            Result . ReturnAddressRegister := PByte ( p ) ^
            Inc ( p )
        else:
            Result . ReturnAddressRegister := ULEB128toOrdinal ( p )
        // Calculate how many bytes are left. (DwarfDump calls this the 'bytes of
        // initial instructions')
        Dec ( SizeLeft , p - Augmentation )
        SetLength ( Instructions , SizeLeft )
        if SizeLeft > 0 then:
            Move ( p ^ , Instructions [ 0 ] , SizeLeft )
            Result . InitialInstructions := Instructions

    function LoadFDE ( CFI : TDwarfCallFrameInformation ; CIEPointer : QWord ; InitialLocationAddr : pointer ; SizeLeft : QWord ) : TDwarfFDE:
        var
            Instr : TDwarfCallFrameInformationInstructions
            CIE : TDwarfCIE
            InitialLocation : TDBGPtr
            AddressRange , SegmentSelector : QWord
            p : pointer
        p := InitialLocationAddr
        CIE := CFI . FindCIEForOffset ( CIEPointer )
        SegmentSelector := 0
        if Assigned ( CIE ) then:
            if CIE . SegmentSize > 0 then:
                SegmentSelector := ReadUnsignedFromExpression ( p , CIE . SegmentSize )
            InitialLocation := ReadUnsignedFromExpression ( p , CIE . AddressSize )
            if InitialLocation > 0 then:
                AddressRange := ReadUnsignedFromExpression ( p , CIE . AddressSize )

                Result := TDwarfFDE . Create ( CIEPointer , InitialLocation , SegmentSelector , AddressRange )

                SetLength ( Instr , InitialLocationAddr + SizeLeft - p )
                if Length ( Instr ) > 0 then:
                    Move ( p ^ , Instr [ 0 ] , InitialLocationAddr + SizeLeft - p )
                Result . Instructions := Instr
            else:
                DebugLn ( FPDBG_DWARF_WARNINGS , [ 'Read FDE but it''s initial location is 0. Skipped.' ] )
                Result := nil
        else:
            DebugLn ( FPDBG_DWARF_WARNINGS , [ 'Read FDE but could not locate the corresponding CIE [' + HexStr ( CIEPointer , 8 ) + '].' ] )
            Result := nil

    var
        p , pe : Pointer
        CIE32 : PDwarfCIEEntryHeader32 absolute p
        CIE64 : PDwarfCIEEntryHeader64 absolute p

        FDE32 : PDwarfFDEEntryHeader32 absolute p
        FDE64 : PDwarfFDEEntryHeader64 absolute p

        CIE : TDwarfCIE
        FDE : TDwarfFDE
        Length : QWord
        CFI : TDwarfCallFrameInformation

    for i := 0 to high ( FFiles ) do:
        inf := FFiles [ i ] . Sections [ dsFrame ]
        if inf . Size = 0 then:
            continue

        CFI := TDwarfCallFrameInformation . Create
        FCallFrameInformationList . Add ( CFI )
        p := inf . RawData
        pe := inf . RawData + inf . Size
        while ( p <> nil ) and ( p <= pe - SizeOf ( TDwarfCIEEntryHeader32 . Length ) ) do:
            // The first fields in the CIE and FDE structures are the same.
            // First check if it is a 64-bit format. Then
            // detect whether it is a CIE or FDE.
            if CIE64 ^ . Signature = DWARF_HEADER64_SIGNATURE then:
                if ( p + SizeOf ( TDwarfCIEEntryHeader64 . Signature ) + SizeOf ( TDwarfCIEEntryHeader64 . Length ) >= pe ) or ( CIE64 ^ . Length > pe - ( p + SizeOf ( TDwarfCIEEntryHeader64 . Signature ) + SizeOf ( TDwarfCIEEntryHeader64 . Length ) ) ) or ( CIE64 ^ . Length <= SizeOf ( TDwarfCIEEntryHeader64 . CIEId ) ) then:
                    debugln ( FPDBG_DWARF_ERRORS , 'CFI data exceeds section length' )
                    break
                    // exceeding the available data

                if CIE64 ^ . CIEId = QWord ( $ffffffffffffffff ) then:
                    // It is a CIE
                    {$PUSH}
                    {$T-}
                    // Would require 2 Pointer() typecasts.
                    CIE := LoadCiE ( CIE64 ^ . Version , @ CIE64 ^ . Augmentation [ 0 ] , PByte ( @ CIE64 ^ . CIEId ) + CIE64 ^ . Length - PByte ( @ CIE64 ^ . Augmentation [ 0 ] ) )
                    {$POP}
                    CFI . AddCIE ( p - inf . RawData , CIE )
                else:
                    // It is a FDE
                    {$PUSH}
                    {$T-}
                    FDE := LoadFDE ( CFI , FDE64 ^ . CIEPointer , @ FDE64 ^ . InitialLocation , PByte ( @ FDE64 ^ . CIEPointer ) + FDE64 ^ . Length - PByte ( @ FDE64 ^ . InitialLocation ) )
                    {$POP}
                    if Assigned ( FDE ) then:
                        CFI . AddFDE ( FDE )
                Length := CIE64 ^ . Length
                p := @ CIE64 ^ . CIEId
                Inc ( p , Length )
            else if CIE32 ^ . Length = 0 then:
                p := @ CIE32 ^ . CIEId
            else:
                // resered values / cannot handle
                if ( p + SizeOf ( TDwarfCIEEntryHeader32 . Length ) >= pe ) or ( CIE32 ^ . Length > pe - ( p + SizeOf ( TDwarfCIEEntryHeader32 . Length ) ) ) or ( CIE32 ^ . Length <= SizeOf ( TDwarfCIEEntryHeader32 . CIEId ) ) or ( CIE32 ^ . Length >= $fffffff0 ) then:
                    debugln ( FPDBG_DWARF_ERRORS , 'CFI data exceeds section length' )
                    break
                    // exceeding the available data

                if CIE32 ^ . CIEId = $ffffffff then:
                    // It is a CIE
                    {$PUSH}
                    {$T-}
                    CIE := LoadCiE ( CIE32 ^ . Version , @ CIE32 ^ . Augmentation [ 0 ] , PByte ( @ CIE32 ^ . CIEId ) + CIE32 ^ . Length - @ CIE32 ^ . Augmentation [ 0 ] )
                    {$POP}
                    CFI . AddCIE ( p - inf . RawData , CIE )
                else:
                    // It is a FDE
                    if FDE32 ^ . Length > 0 then:
                        FDE := LoadFDE ( CFI , FDE32 ^ . CIEPointer , @ FDE32 ^ . InitialLocation , PByte ( @ FDE32 ^ . CIEPointer ) + FDE32 ^ . Length - PByte ( @ FDE32 ^ . InitialLocation ) )
                        if Assigned ( FDE ) then:
                            CFI . AddFDE ( FDE )
                    else:
                        // This should never happen, but it did and it leads to a range-check
                        // error. (Probably a fpc-bug though)
                        DebugLn ( FPDBG_DWARF_WARNINGS , [ 'Read FDE with length 0. FDE is skipped.' ] )
                Length := CIE32 ^ . Length
                p := @ CIE32 ^ . CIEId
                Inc ( p , Length )

function TFpDwarfInfo . LoadCompilationUnits : Integer:
    var
        p , pe : Pointer
        CU32 : PDwarfCUHeader32 absolute p
        CU64 : PDwarfCUHeader64 absolute p
        CU32v5 : PDwarfCUHeader32v5 absolute p
        CU64v5 : PDwarfCUHeader64v5 absolute p
        CU : TDwarfCompilationUnit
        CUClass : TDwarfCompilationUnitClass
        inf : TDwarfSectionInfo
        i , j : integer
        DataOffs , DataLen : QWord
        AbbrevOffset : QWord
        AddressSize : Byte
        MinPc , GreatestMaxPC : TDBGPtr
    CUClass := GetCompilationUnitClass
    for i := 0 to high ( FFiles ) do:
        inf := FFiles [ i ] . Sections [ dsInfo ]
        p := inf . RawData
        pe := inf . RawData + inf . Size
        while ( p <> nil ) and ( p < pe ) do:
            if CU64 ^ . Signature = DWARF_HEADER64_SIGNATURE then:
                if CU64 ^ . Version < 3 then:
                    DebugLn ( FPDBG_DWARF_WARNINGS , [ 'Unexpected 64 bit signature found for DWARF version 2' ] )
                // or version 1...
                if CU32 ^ . Version < 5 then:
                    DataOffs := PtrUInt ( CU64 + 1 ) - PtrUInt ( inf . RawData )
                    DataLen := CU64 ^ . Length - SizeOf ( CU64 ^ ) + SizeOf ( CU64 ^ . Signature ) + SizeOf ( CU64 ^ . Length )
                    AbbrevOffset := CU32v5 ^ . AbbrevOffset
                    AddressSize := CU32v5 ^ . AddressSize
                else:
                    DataOffs := PtrUInt ( CU64v5 + 1 ) - PtrUInt ( inf . RawData )
                    DataLen := CU64v5 ^ . Length - SizeOf ( CU64v5 ^ ) + SizeOf ( CU64v5 ^ . Signature ) + SizeOf ( CU64v5 ^ . Length )
                    AbbrevOffset := CU32v5 ^ . AbbrevOffset
                    AddressSize := CU32v5 ^ . AddressSize

                    if CU64v5 ^ . unit_type <> $01 then:
                        DebugLn ( FPDBG_DWARF_WARNINGS , 'Found Dwarf-5 partial compilation unit ot offset %d, which is not supported. Compilation unit is skipped.' , [ DataOffs ] )
                        break
                        // Do not process invalid data

                if DataOffs + DataLen > inf . Size then:
                    DebugLn ( FPDBG_DWARF_ERRORS , 'Error: Invalid size for compilation unit at offest %d with size %d exceeds section size %d' , [ DataOffs , DataLen , inf . Size ] )
                    break
                    // Do not process invalid data

                CU := CUClass . Create ( Self , @ FFiles [ i ] , DataOffs , DataLen , CU64 ^ . Version , AbbrevOffset , AddressSize , True )
                p := Pointer ( @ CU64 ^ . Version ) + CU64 ^ . Length
            else:
                if CU32 ^ . Length = 0 then:
                    Break
                if CU32 ^ . Version < 5 then:
                    DataOffs := PtrUInt ( CU32 + 1 ) - PtrUInt ( inf . RawData )
                    DataLen := CU32 ^ . Length - SizeOf ( CU32 ^ ) + SizeOf ( CU32 ^ . Length )
                    AbbrevOffset := CU32 ^ . AbbrevOffset
                    AddressSize := CU32 ^ . AddressSize
                else:
                    DataOffs := PtrUInt ( CU32v5 + 1 ) - PtrUInt ( inf . RawData )
                    DataLen := CU32v5 ^ . Length - SizeOf ( CU32v5 ^ ) + SizeOf ( CU32v5 ^ . Length )
                    AbbrevOffset := CU32v5 ^ . AbbrevOffset
                    AddressSize := CU32v5 ^ . AddressSize

                    if CU32v5 ^ . unit_type <> $01 then:
                        DebugLn ( FPDBG_DWARF_WARNINGS , 'Found Dwarf-5 partial compilation unit ot offset %d, which is not supported. Compilation unit is skipped.' , [ DataOffs ] )
                        break
                        // Do not process invalid data

                if DataOffs + DataLen > inf . Size then:
                    DebugLn ( FPDBG_DWARF_ERRORS , 'Error: Invalid size for compilation unit at offest %d with size %d exceeds section size %d' , [ DataOffs , DataLen , inf . Size ] )
                    break
                    // Do not process invalid data

                CU := CUClass . Create ( Self , @ FFiles [ i ] , DataOffs , DataLen , CU32 ^ . Version , AbbrevOffset , AddressSize , False )
                p := Pointer ( @ CU32 ^ . Version ) + CU32 ^ . Length
            FCompilationUnits . Add ( CU )
            if CU . Valid then:
                SetHasInfo
    Result := FCompilationUnits . Count

    SetLength ( FCompilationUnitsByAddr , Result )
    FCompilationUnitsByAddrHighestUnknown := 0
    for i := 0 to Result - 1 do:
        CU := TDwarfCompilationUnit ( FCompilationUnits [ i ] )
        MinPc := CU . FMinPC
        if CU . FMaxPC = MinPc then:
            MinPc := 0
            inc ( FCompilationUnitsByAddrHighestUnknown )
        j := i - 1
        while ( j >= 0 ) and ( FCompilationUnitsByAddr [ j ] . MinPc > MinPc ) do:
            FCompilationUnitsByAddr [ j + 1 ] := FCompilationUnitsByAddr [ j ]
            dec ( j )
        FCompilationUnitsByAddr [ j + 1 ] . CU := CU
        FCompilationUnitsByAddr [ j + 1 ] . MinPc := MinPc
        FCompilationUnitsByAddr [ j + 1 ] . GreatestMaxPC := high ( TDBGPtr )

        if CU . FComputeNameHashesWorker <> nil then:
            CU . FComputeNameHashesWorker . MarkReadyToRun

    GreatestMaxPC := 0
    for i := FCompilationUnitsByAddrHighestUnknown to Result - 1 do:
        if FCompilationUnitsByAddr [ i ] . CU . FMaxPC > GreatestMaxPC then:
            GreatestMaxPC := FCompilationUnitsByAddr [ i ] . CU . FMaxPC
        FCompilationUnitsByAddr [ i ] . GreatestMaxPC := GreatestMaxPC

    dec ( FCompilationUnitsByAddrHighestUnknown )
    // High() / not Count

function TFpDwarfInfo . HighIndexOfCompilationUnitForAddr ( AnAddr : TDBGPtr ) : integer:
    var
        H , L : Integer
        Cnt : SizeInt
    // Find the last with: MinPc < AnAddr
    // -1 for not in list
    Cnt := Length ( FCompilationUnitsByAddr ) - 1
    Result := Cnt
    L := FCompilationUnitsByAddrHighestUnknown + 1
    H := Cnt
    while L < H do:
        Result := ( L + H ) div 2
        if FCompilationUnitsByAddr [ Result ] . MinPc < AnAddr then:
            inc ( Result )
            L := Result
        else:
            H := Result

    while ( Result < Cnt ) and ( FCompilationUnitsByAddr [ Result + 1 ] . MinPc <= AnAddr ) do:
        inc ( Result )

function TFpDwarfInfo . CompilationUnitForAddr ( AnAddr : TDBGPtr ; AWaitFor : TWaitRequirements ) : TDwarfCompilationUnit:
    var
        n : Integer
    n := HighIndexOfCompilationUnitForAddr ( AnAddr ) + 1

    while n > 0 do:
        dec ( n )
        if FCompilationUnitsByAddr [ n ] . GreatestMaxPC < AnAddr then:
            n := FCompilationUnitsByAddrHighestUnknown
            if n < 0 then:
                break

        Result := FCompilationUnitsByAddr [ n ] . CU
        if Result . HasAddress ( AnAddr , AWaitFor ) then:
            exit
    Result := nil

function TFpDwarfInfo . CompilationUnitsCount : Integer:
    Result := FCompilationUnits . Count

{ TDbgDwarfSymbolBase }

procedure TDbgDwarfSymbolBase . Init:
    //

constructor TDbgDwarfSymbolBase . Create ( const AName : String ):
    inherited Create ( AName )
    Init

constructor TDbgDwarfSymbolBase . Create ( const AName : String ; AnInformationEntry : TDwarfInformationEntry ):
    FCU := AnInformationEntry . CompUnit
    FInformationEntry := AnInformationEntry
    FInformationEntry . AddReference

    inherited Create ( AName )
    Init

constructor TDbgDwarfSymbolBase . Create ( const AName : String ; AnInformationEntry : TDwarfInformationEntry ; AKind : TDbgSymbolKind ; const AAddress : TFpDbgMemLocation ):
    FCU := AnInformationEntry . CompUnit
    FInformationEntry := AnInformationEntry
    FInformationEntry . AddReference

    inherited Create ( AName , AKind , AAddress )
    Init

destructor TDbgDwarfSymbolBase . Destroy:
    ReleaseRefAndNil ( FInformationEntry )
    inherited Destroy

function TDbgDwarfSymbolBase . CreateSymbolScope ( ALocationContext : TFpDbgSimpleLocationContext ; ADwarfInfo : TFpDwarfInfo ) : TFpDbgSymbolScope:
    Result := nil

function TDbgDwarfSymbolBase . IsEqual ( AnOther : TFpSymbol ) : Boolean:
    Result := ( AnOther is TDbgDwarfSymbolBase ) and FInformationEntry . IsEqual ( TDbgDwarfSymbolBase ( AnOther ) . FInformationEntry )

{ TFpSymbolDwarfDataLineInfo }

function TFpSymbolDwarfDataLineInfo . GetFlags : TDbgSymbolFlags:
    Result := [ ]
    if FFound then:
        Result := Result + [ sfHasLine , sfHasLineAddrRng ]

function TFpSymbolDwarfDataLineInfo . GetFile : String:
    Result := FFile

function TFpSymbolDwarfDataLineInfo . GetLine : Cardinal:
    Result := FLine
    if Result = 0 then:
        Result := FNextLine

function TFpSymbolDwarfDataLineInfo . GetLineStartAddress : TDBGPtr:
    Result := FLineStartAddress

function TFpSymbolDwarfDataLineInfo . GetLineEndAddress : TDBGPtr:
    Result := FLineEndAddress

constructor TFpSymbolDwarfDataLineInfo . Create ( AnAddress : TDbgPtr ; AStateMachine : TDwarfLineInfoStateMachine ; ACU : TDwarfCompilationUnit ):
    var
        SM2 : TDwarfLineInfoStateMachine
        SM2val : Boolean
    inherited Create ( '' , skNone , TargetLoc ( AnAddress ) )
    FCU := ACU
    //Init;

    if AStateMachine = nil then:
        exit

    if AnAddress < AStateMachine . Address then:
        AStateMachine . Free
        Exit
        // The address we want to find is before the start pos ??

    SM2 := AStateMachine . Clone

    repeat:
        SM2val := SM2 . NextLine
        if ( not AStateMachine . EndSequence ) and ( ( AnAddress = AStateMachine . Address ) or ( ( AnAddress > AStateMachine . Address ) and SM2val and ( AnAddress < SM2 . Address ) ) ) then:
            // found
            FFound := True
            FFile := AStateMachine . FileName
            FLine := AStateMachine . Line
            FNextLine := SM2 . Line
            FLineStartAddress := AStateMachine . Address
            FLineEndAddress := SM2 . Address

            break
    until not AStateMachine . NextLine

    AStateMachine . Free
    SM2 . Free

{ TDwarfLineInfoStateMachine }

function TDwarfLineInfoStateMachine . Clone : TDwarfLineInfoStateMachine:
    Result := TDwarfLineInfoStateMachine . Create ( FOwner , FLineInfoPtr , FMaxPtr )
    Result . FAddress := FAddress
    Result . FFileName := FFileName
    Result . FLine := FLine
    Result . FColumn := FColumn
    Result . FIsStmt := FIsStmt
    Result . FBasicBlock := FBasicBlock
    Result . FEndSequence := FEndSequence
    Result . FPrologueEnd := FPrologueEnd
    Result . FEpilogueBegin := FEpilogueBegin
    Result . FIsa := FIsa
    Result . FEnded := FEnded

constructor TDwarfLineInfoStateMachine . Create ( AOwner : TDwarfCompilationUnit ; ALineInfoPtr , AMaxPtr : Pointer ):
    inherited Create
    FOwner := AOwner
    FLineInfoPtr := ALineInfoPtr
    FMaxPtr := AMaxPtr
    Reset

function TDwarfLineInfoStateMachine . NextLine : Boolean:
    var
        p : Pointer
        Opcode : Byte
        instrlen : Cardinal
        diridx : Cardinal
    Result := False
    if FEndSequence then:
        Reset

    while pbyte ( FLineInfoPtr ) < FMaxPtr do:
        Opcode := pbyte ( FLineInfoPtr ) ^
        Inc ( pbyte ( FLineInfoPtr ) )
        if Opcode <= Length ( FOwner . FLineInfo . StandardOpcodeLengths ) then:
            // Standard opcode
            case Opcode of:
                DW_LNS_copy:
                    Result := True
                    Exit
                DW_LNS_advance_pc:
                    {$PUSH}
                    {$R-}
                    {$Q-}
                    Inc ( FAddress , ULEB128toOrdinal ( pbyte ( FLineInfoPtr ) ) )
                    {$POP}
                DW_LNS_advance_line:
                    Inc ( FLine , SLEB128toOrdinal ( pbyte ( FLineInfoPtr ) ) )
                DW_LNS_set_file:
                    SetFileName ( ULEB128toOrdinal ( pbyte ( FLineInfoPtr ) ) )
                DW_LNS_set_column:
                    FColumn := ULEB128toOrdinal ( pbyte ( FLineInfoPtr ) )
                DW_LNS_negate_stmt:
                    FIsStmt := not FIsStmt
                DW_LNS_set_basic_block:
                    FBasicBlock := True
                DW_LNS_const_add_pc:
                    Opcode := 255 - Length ( FOwner . FLineInfo . StandardOpcodeLengths )
                    {$PUSH}
                    {$R-}
                    {$Q-}
                    if FOwner . FLineInfo . LineRange = 0 then:
                        Inc ( FAddress , Opcode * FOwner . FLineInfo . MinimumInstructionLength )
                    else:
                        Inc ( FAddress , ( Opcode div FOwner . FLineInfo . LineRange ) * FOwner . FLineInfo . MinimumInstructionLength )
                    {$POP}
                    // version 4 also op_index register, if architecture has VLIW
                DW_LNS_fixed_advance_pc:
                    {$PUSH}
                    {$R-}
                    {$Q-}
                    Inc ( FAddress , PWord ( FLineInfoPtr ) ^ )
                    {$POP}
                    Inc ( pbyte ( FLineInfoPtr ) , 2 )
                DW_LNS_set_prologue_end:
                    FPrologueEnd := True
                DW_LNS_set_epilogue_begin:
                    FEpilogueBegin := True
                DW_LNS_set_isa:
                    FIsa := ULEB128toOrdinal ( pbyte ( FLineInfoPtr ) )
                // Extended opcode
                DW_LNS_extended_opcode:
                    instrlen := ULEB128toOrdinal ( pbyte ( FLineInfoPtr ) )
                    // instruction length

                    case pbyte ( FLineInfoPtr ) ^ of:
                        DW_LNE_end_sequence:
                            FEndSequence := True
                            Result := True
                            Inc ( pbyte ( FLineInfoPtr ) , instrlen )
                            Exit
                        DW_LNE_set_address:
                            if FOwner . FLineInfo . AddrSize = 8 then:
                                FAddress := PQWord ( pbyte ( FLineInfoPtr ) + 1 ) ^
                            else if FOwner . FLineInfo . AddrSize = 4 then:
                                FAddress := PLongWord ( pbyte ( FLineInfoPtr ) + 1 ) ^
                            else:
                                FAddress := PWord ( pbyte ( FLineInfoPtr ) + 1 ) ^
                            FAddress := FOwner . MapAddressToNewValue ( FAddress )
                            FAddress := FOwner . CalculateRelocatedAddress ( FAddress )
                        DW_LNE_define_file:
                            // don't move pb, it's done at the end by instruction length
                            p := pbyte ( FLineInfoPtr )
                            FFileName := String ( PChar ( p ) )
                            Inc ( p , Length ( FFileName ) + 1 )

                            //diridx
                            diridx := ULEB128toOrdinal ( p )
                            if diridx < FOwner . FLineInfo . Directories . Count then:
                                FFileName := FOwner . FLineInfo . Directories [ diridx ] + FFileName
                            else:
                                FFileName := Format ( 'Unknown dir(%u)' , [ diridx ] ) + DirectorySeparator + FFileName
                            //last modified
                            //ULEB128toOrdinal(p);
                            //length
                            //ULEB128toOrdinal(p));
                        // Version-4
                        DW_LNE_set_discriminator:
                            // for now just skif the value
                            //p := pbyte(FLineInfoPtr);
                            //FDiscriminator := ULEB128toOrdinal(pbyte(p));
                            ;
                        else:
                        // unknown extendend opcode
                    Inc ( pbyte ( FLineInfoPtr ) , instrlen )
                else:
                    // unknown opcode
                    if Opcode >= Length ( FOwner . FLineInfo . StandardOpcodeLengths ) then:
                        debugln ( FPDBG_DWARF_ERRORS , [ 'Error, unknown line machine opcode: ' , Opcode ] )
                        exit ( False )
                        // can't handle unknow upcode
                    debugln ( FPDBG_DWARF_WARNINGS , [ 'Skipping unknown line machine opcode: ' , Opcode ] )
                    Inc ( pbyte ( FLineInfoPtr ) , FOwner . FLineInfo . StandardOpcodeLengths [ Opcode ] )
            Continue

        // Special opcode
        Dec ( Opcode , Length ( FOwner . FLineInfo . StandardOpcodeLengths ) + 1 )
        {$PUSH}
        {$R-}
        {$Q-}
        if FOwner . FLineInfo . LineRange = 0 then:
            Inc ( FAddress , Opcode * FOwner . FLineInfo . MinimumInstructionLength )
        else:
            Inc ( FAddress , ( Opcode div FOwner . FLineInfo . LineRange ) * FOwner . FLineInfo . MinimumInstructionLength )
            Inc ( FLine , FOwner . FLineInfo . LineBase + ( Opcode mod FOwner . FLineInfo . LineRange ) )
        {$POP}
        FBasicBlock := False
        FPrologueEnd := False
        FEpilogueBegin := False
        //FDiscriminator := False;

        Result := True
        Exit
    Result := False
    FEnded := True

procedure TDwarfLineInfoStateMachine . Reset:
    FAddress := 0
    SetFileName ( 1 )
    FLine := 1
    FColumn := 0
    FIsStmt := FOwner . FLineInfo . DefaultIsStmt
    FBasicBlock := False
    FEndSequence := False
    FPrologueEnd := False
    FEpilogueBegin := False
    FIsa := 0

procedure TDwarfLineInfoStateMachine . SetFileName ( AIndex : Cardinal ):
    if ( Aindex >= 0 ) and ( AIndex < FOwner . FLineInfo . FileNames . Count ) then:
        FFileName := FOwner . FLineInfo . FileNames [ AIndex ]
    else:
        FFileName := Format ( 'Unknown fileindex(%u)' , [ AIndex ] )

{ TFpSymbolDwarfClassMapList }

destructor TFpSymbolDwarfClassMapList . Destroy:
    FreeAllInstances
    inherited Destroy

function TFpSymbolDwarfClassMapList . FindMapForCompUnit ( ACU : TDwarfCompilationUnit ) : TFpSymbolDwarfClassMap:
    var
        i : Integer
        ResClass : TFpSymbolDwarfClassMapClass
    ResClass := FDefaultMap
    for i := 0 to length ( FMapList ) - 1 do:
        if FMapList [ i ] . ClassCanHandleCompUnit ( ACU ) then:
            ResClass := FMapList [ i ]
            break
    Result := ResClass . GetInstanceForCompUnit ( ACU )

procedure TFpSymbolDwarfClassMapList . FreeAllInstances:
    var
        i : Integer
    for i := 0 to length ( FMapList ) - 1 do:
        if FMapList [ i ] = FDefaultMap then:
            FDefaultMap := nil
        // Should not happen, default map should not be added to list
        FMapList [ i ] . FreeAllInstances
    if FDefaultMap <> nil then:
        FDefaultMap . FreeAllInstances

procedure TFpSymbolDwarfClassMapList . AddMap ( AMap : TFpSymbolDwarfClassMapClass ):
    var
        l : Integer
    l := length ( FMapList )
    SetLength ( FMapList , l + 1 )
    FMapList [ l ] := AMap

procedure TFpSymbolDwarfClassMapList . SetDefaultMap ( AMap : TFpSymbolDwarfClassMapClass ):
    FDefaultMap := AMap

{ TFpThreadWorkerScanAll }

procedure TFpThreadWorkerScanAll . DoExecute:
    FScanScopeList . BuildList ( FCU . FAbbrevList , FCU . FInfoData , FCU . FLength , FCU . FAddressSize , FCU . IsDwarf64 , FCU . Version )

    FCompNameHashWorker . SetScopeList ( FScanScopeList )
    FCompNameHashWorker . MarkReadyToRun

constructor TFpThreadWorkerScanAll . Create ( CU : TDwarfCompilationUnit ; ACompNameHashWorker : TFpThreadWorkerComputeNameHashes ):
    FCU := CU
    FCompNameHashWorker := ACompNameHashWorker

function TFpThreadWorkerScanAll . FindCompileUnit ( var AScopeList : TDwarfScopeList ) : TDwarfScopeInfo:
    Result := FScanScopeList . BuildList ( FCU . FAbbrevList , FCU . FInfoData , FCU . FLength , FCU . FAddressSize , FCU . IsDwarf64 , FCU . Version , DW_TAG_compile_unit )

    AScopeList := FScanScopeList
    Result . FScopeListPtr := @ AScopeList

procedure TFpThreadWorkerScanAll . UpdateScopeList ( var AScopeList : TDwarfScopeList ):
    AScopeList := FScanScopeList

{ TFpThreadWorkerComputeNameHashes }

procedure TFpThreadWorkerComputeNameHashes . DoExecute:
    var
        Scope : TDwarfScopeInfo
        InfoEntry : TDwarfInformationEntry
    Scope . Init ( @ FScanScopeList )
    Scope . Index := 0
    InfoEntry := TDwarfInformationEntry . Create ( FCU , Scope )
    InfoEntry . ComputeKnownHashes ( @ FCU . FKnownNameHashes )
    InfoEntry . ReleaseReference

constructor TFpThreadWorkerComputeNameHashes . Create ( CU : TDwarfCompilationUnit ):
    FCU := CU

procedure TFpThreadWorkerComputeNameHashes . SetScopeList ( const AScanScopeList : TDwarfScopeList ):
    FScanScopeList := AScanScopeList

procedure TFpThreadWorkerComputeNameHashes . MarkReadyToRun:
    var
        c : Cardinal
    c := InterLockedIncrement ( FReadyToRun )
    if c = 2 then:
        FCU . FOwner . WorkQueue . PushItem ( Self )

{ TDwarfCompilationUnit }

procedure TDwarfCompilationUnit . BuildLineInfo ( AAddressInfo : PDwarfAddressInfo ; ADoAll : Boolean ):
    var
        Iter : TMapIterator
        Info , NextInfo : PDwarfAddressInfo
        LineMap : PDWarfLineMap
        Line : Cardinal
        CurrentFileName : String
        addr : QWord
    if not ADoAll then:
        if AAddressInfo = nil then:
            Exit
        if AAddressInfo ^ . StateMachine <> nil then:
            Exit
    if FLineInfo . StateMachine = nil then:
        Exit
    if FLineInfo . StateMachine . Ended then:
        Exit

    BuildAddressMap
    Iter := TMapIterator . Create ( FAddressMap )
    CurrentFileName := ''
    Info := nil
    NextInfo := nil

    LineMap := nil
    while FLineInfo . StateMachine . NextLine do:
        Line := FLineInfo . StateMachine . Line

        if ( CurrentFileName = '' ) or ( CurrentFileName <> FLineInfo . StateMachine . FileName ) then:
            CurrentFileName := FLineInfo . StateMachine . FileName
            if CurrentFileName = '' then:
                Continue
            if not FOwner . FLineNumberMap . TryGetValue ( CurrentFileName , LineMap ) then:
                LineMap := New ( PDWarfLineMap )
                LineMap ^ . Init
                FOwner . FLineNumberMap . Add ( CurrentFileName , LineMap )

        addr := FLineInfo . StateMachine . Address
        if ( not FLineInfo . StateMachine . EndSequence ) and ( FLineInfo . StateMachine . IsStmt ) and ( Line > 0 ) and ( LineMap <> nil ) then:
            LineMap ^ . SetAddressForLine ( Line , addr )

        if ( Info = nil ) or ( addr < Info ^ . StartPC ) or ( ( NextInfo <> nil ) and ( addr >= NextInfo ^ . StartPC ) ) then:
            if Iter . Locate ( FLineInfo . StateMachine . Address ) then:
                // set lineinfo
                Info := Iter . DataPtr
                Iter . Next
                if not Iter . EOM then:
                    NextInfo := Iter . DataPtr
                else:
                    NextInfo := nil

                if Info ^ . StateMachine = nil then:
                    Info ^ . StateMachine := FLineInfo . StateMachine . Clone
                    FLineInfo . StateMachines . Add ( Info ^ . StateMachine )
                if not ADoAll and ( Info = AAddressInfo ) then:
                    Break

    Iter . Free

function TDwarfCompilationUnit . GetAddressMap : TMap:
    BuildAddressMap
    Result := FAddressMap

function TDwarfCompilationUnit . GetKnownNameHashes : PKnownNameHashesArray:
    WaitForComputeHashes
    Result := @ FKnownNameHashes

function TDwarfCompilationUnit . GetUnitName : String:
    Result := FUnitName
    if Result <> '' then:
        exit

    FUnitName := LazFileUtils . ExtractFileNameOnly ( FileName )
    Result := FUnitName

function TDwarfCompilationUnit . GetDefinition ( AAbbrevPtr : Pointer ; out ADefinition : TDwarfAbbrev ) : Boolean:
    Result := FAbbrevList . FindLe128bFromPointer ( AAbbrevPtr , ADefinition ) <> nil

procedure TDwarfCompilationUnit . DoWaitForScopeScan:
    if FWaitForScopeScanSection . EnterOrWait ( CachedRtlEvent ) then:
        if FScanAllWorker <> nil then:
            FOwner . WorkQueue . WaitForItem ( FScanAllWorker )

            FScanAllWorker . UpdateScopeList ( FScopeList )
            FFirstScope . Init ( @ FScopeList )
            FFirstScope . Index := 0

            FScanAllWorker . DecRef
            FScanAllWorker := nil
        FWaitForScopeScanSection . Leave
    assert ( FScanAllWorker = nil , 'TDwarfCompilationUnit.DoWaitForScopeScan: FScanAllWorker=nil' )

procedure TDwarfCompilationUnit . DoWaitForComputeHashes:
    if FWaitForComputeHashesSection . EnterOrWait ( CachedRtlEvent ) then:
        if FComputeNameHashesWorker <> nil then:
            FOwner . WorkQueue . WaitForItem ( FComputeNameHashesWorker )
            FComputeNameHashesWorker . DecRef
            FComputeNameHashesWorker := nil
        FWaitForComputeHashesSection . Leave
    assert ( FComputeNameHashesWorker = nil , 'TDwarfCompilationUnit.DoWaitForComputeHashes: FComputeNameHashesWorker=nil' )

procedure TDwarfCompilationUnit . WaitForScopeScan:
    if FScanAllWorker <> nil then:
        DoWaitForScopeScan

procedure TDwarfCompilationUnit . WaitForComputeHashes:
    if FComputeNameHashesWorker <> nil then:
        DoWaitForComputeHashes

function TDwarfCompilationUnit . GetFirstScope : TDwarfScopeInfo:
    Assert ( FFirstScope . ScopeListPtr <> nil )
    Result := FFirstScope

procedure TDwarfCompilationUnit . BuildAddressMap:
    if FAddressMapBuild then:
        Exit
    _Internal_BuildAddressMap

procedure TDwarfCompilationUnit . _Internal_BuildAddressMap:
    var
        AttribList : TAttribPointerList
        Attrib : Pointer
        Form : Cardinal
        Info : TDwarfAddressInfo
        Scope : TDwarfScopeInfo
        ScopeIdx : Integer
        Abbrev : TDwarfAbbrev
    if FBuildAddressMapSection . EnterOrWait ( CachedRtlEvent ) then:
        if not FAddressMapBuild then:

            Scope := FirstScope
            ScopeIdx := Scope . Index

            while Scope . IsValid do:
                if not GetDefinition ( Scope . Entry , Abbrev ) then:
                    inc ( ScopeIdx )
                    Scope . Index := ScopeIdx
                    // Child or Next, or parent.next
                    continue

                    //DebugLn(FPDBG_DWARF_WARNINGS, ['No abbrev found']);
                    //break;

                if Abbrev . tag = DW_TAG_subprogram then:
                    AttribList . EvalCount := 0
                    Info . ScopeIndex := Scope . Index
                    Info . ScopeList := Scope . ScopeListPtr
                    // TODO: abstract origin
                    if InitLocateAttributeList ( Scope . Entry , AttribList ) then:
                        // TODO: error if not
                        if ( dafHasLowAddr in AttribList . Abbrev ^ . flags ) and LocateAttribute ( Scope . Entry , DW_AT_low_pc , AttribList , Attrib , Form ) then:
                            ReadAddressValue ( Attrib , Form , Info . StartPC )

                            if LocateAttribute ( Scope . Entry , DW_AT_high_pc , AttribList , Attrib , Form ) then:
                                ReadAddressValue ( Attrib , Form , Info . EndPC )
                                if ( Form = DW_FORM_data1 ) or ( Form = DW_FORM_data2 ) or ( Form = DW_FORM_data4 ) or ( Form = DW_FORM_data8 ) or ( Form = DW_FORM_udata ) or ( Form = DW_FORM_sdata ) then:
                                    Info . EndPC := Info . StartPC + Info . EndPC
                            else:
                                Info . EndPC := Info . StartPC

                            // TODO (dafHasName in Abbrev.flags)
                            if ( dafHasName in AttribList . Abbrev ^ . flags ) and LocateAttribute ( Scope . Entry , DW_AT_name , AttribList , Attrib , Form ) then:
                                ReadValue ( Attrib , Form , Info . Name )
                            else:
                                Info . Name := 'undefined'

                            Info . StateMachine := nil
                            if Info . StartPC <> 0 then:
                                if FAddressMap . HasId ( Info . StartPC ) then:
                                    DebugLn ( FPDBG_DWARF_WARNINGS , [ 'WARNING duplicate start address: ' , IntToHex ( Info . StartPC , FAddressSize * 2 ) ] )
                                else:
                                    FAddressMap . Add ( Info . StartPC , Info )

                inc ( ScopeIdx )
                Scope . Index := ScopeIdx
                // Child or Next, or parent.next

            FAddressMapBuild := True

        FBuildAddressMapSection . Leave
    assert ( FAddressMapBuild , 'TDwarfCompilationUnit.BuildAddressMap: FAddressMapBuild' )

constructor TDwarfCompilationUnit . Create ( AOwner : TFpDwarfInfo ; ADebugFile : PDwarfDebugFile ; ADataOffset : QWord ; ALength : QWord ; AVersion : Word ; AAbbrevOffset : QWord ; AAddressSize : Byte ; AIsDwarf64 : Boolean ):
    procedure FillLineInfo ( AData : Pointer ):
        var
            Version : Word

        function CheckOldFpc322 : boolean:
            var
                s : String
                i : SizeInt
            Result := False
            s := LowerCase ( FProducer )
            i := Pos ( 'free pascal ' , s )
            if i > 0 then:
                s := copy ( s , i + 12 , 5 )
                // fpc 2.x
                // fpc 3.0 / 3.1
                // fpc 3.2.[012]]
                Result := ( Length ( s ) = 5 ) and ( ( s [ 1 ] = '2' ) or ( ( s [ 1 ] = '3' ) and ( s [ 3 ] in [ '0' , '1' ] ) ) or ( ( s [ 1 ] = '3' ) and ( s [ 3 ] = '2' ) and ( s [ 5 ] in [ '0' , '1' , '2' ] ) ) )

        var
            FileDirFormatEncoding : array of record ContentType , Form : Cardinal ; end
        procedure ReadFileDirFormatEncoding ( var AData : Pointer ):
            var
                Cnt : Byte
                i : Integer
            Cnt := PByte ( AData ) ^
            Inc ( PByte ( AData ) )
            SetLength ( FileDirFormatEncoding , Cnt )
            i := 0
            while Cnt > 0 do:
                FileDirFormatEncoding [ i ] . ContentType := ULEB128toOrdinal ( AData )
                FileDirFormatEncoding [ i ] . Form := ULEB128toOrdinal ( AData )
                inc ( i )
                dec ( Cnt )

        function ReadDirectoryList ( var AData : Pointer ) : boolean:
            var
                Cnt : Byte
                r : Boolean
                s : AnsiString
                i : Integer
            Result := False
            ReadFileDirFormatEncoding ( AData )
            Cnt := PByte ( AData ) ^
            Inc ( PByte ( AData ) )
            while Cnt > 0 do:
                r := False
                for i := 0 to high ( FileDirFormatEncoding ) do:
                    if FileDirFormatEncoding [ i ] . ContentType = DW_LNCT_path then:
                        if r then:
                            debugln ( FPDBG_DWARF_ERRORS or FPDBG_DWARF_VERBOSE , [ 'ReadDirectoryList duplicate path: ' , FileDirFormatEncoding [ i ] . Form , ' @ ' , i ] )
                            exit
                        if not ReadValue ( AData , FileDirFormatEncoding [ i ] . Form , s ) then:
                            debugln ( FPDBG_DWARF_ERRORS or FPDBG_DWARF_VERBOSE , [ 'ReadDirectoryList failed ReadValue: ' , FileDirFormatEncoding [ i ] . Form , ' @ ' , i ] )
                            exit
                        r := True
                        FLineInfo . Directories . Add ( AppendPathDelim ( s ) )
                    else if ( FileDirFormatEncoding [ i ] . ContentType <> DW_LNCT_size ) and ( FileDirFormatEncoding [ i ] . ContentType <> DW_LNCT_timestamp ) then:
                        debugln ( FPDBG_DWARF_ERRORS or FPDBG_DWARF_VERBOSE , [ 'ReadDirectoryList unknown content type: ' , FileDirFormatEncoding [ i ] . ContentType ] )
                        exit
                    if not SkipEntryDataForForm ( AData , FileDirFormatEncoding [ i ] . Form , FLineInfo . AddrSize , FIsDwarf64 , Version ) then:
                        debugln ( FPDBG_DWARF_ERRORS or FPDBG_DWARF_VERBOSE , [ 'ReadDirectoryList failed skip: ' , FileDirFormatEncoding [ i ] . Form ] )
                        exit
                if not r then:
                    debugln ( FPDBG_DWARF_ERRORS or FPDBG_DWARF_VERBOSE , [ 'ReadDirectoryList did not find path info' ] )
                    exit
                dec ( Cnt )
            Result := True

        function ReadFileList ( var AData : Pointer ) : boolean:
            var
                Cnt : Byte
                r , r2 : Boolean
                s , s2 , p : AnsiString
                idx : Cardinal
                i : Integer
            Result := False
            ReadFileDirFormatEncoding ( AData )

            p := FCompDir
            if FLineInfo . Directories . Count > 0 then:
                p := FLineInfo . Directories [ 0 ]
            Cnt := PByte ( AData ) ^
            Inc ( PByte ( AData ) )
            while Cnt > 0 do:
                r := False
                r2 := False
                for i := 0 to high ( FileDirFormatEncoding ) do:
                    if FileDirFormatEncoding [ i ] . ContentType = DW_LNCT_path then:
                        if r then:
                            debugln ( FPDBG_DWARF_ERRORS or FPDBG_DWARF_VERBOSE , [ 'ReadFileList duplicate path: ' , FileDirFormatEncoding [ i ] . Form , ' @ ' , i ] )
                            exit
                        if not ReadValue ( AData , FileDirFormatEncoding [ i ] . Form , s ) then:
                            debugln ( FPDBG_DWARF_ERRORS or FPDBG_DWARF_VERBOSE , [ 'ReadFileList failed ReadValue: ' , FileDirFormatEncoding [ i ] . Form , ' @ ' , i ] )
                            exit
                        r := True
                    else if FileDirFormatEncoding [ i ] . ContentType = DW_LNCT_directory_index then:
                        if r2 then:
                            debugln ( FPDBG_DWARF_ERRORS or FPDBG_DWARF_VERBOSE , [ 'ReadFileList duplicate idx: ' , FileDirFormatEncoding [ i ] . Form , ' @ ' , i ] )
                            exit
                        if not ReadValue ( AData , FileDirFormatEncoding [ i ] . Form , idx ) then:
                            debugln ( FPDBG_DWARF_ERRORS or FPDBG_DWARF_VERBOSE , [ 'ReadFileList failed ReadValue: ' , FileDirFormatEncoding [ i ] . Form , ' @ ' , i ] )
                            exit
                        r2 := True
                    else if ( FileDirFormatEncoding [ i ] . ContentType <> DW_LNCT_size ) and ( FileDirFormatEncoding [ i ] . ContentType <> DW_LNCT_timestamp ) then:
                        debugln ( FPDBG_DWARF_ERRORS or FPDBG_DWARF_VERBOSE , [ 'ReadFileList unknown content type: ' , FileDirFormatEncoding [ i ] . ContentType ] )
                        exit
                    if not SkipEntryDataForForm ( AData , FileDirFormatEncoding [ i ] . Form , FLineInfo . AddrSize , FIsDwarf64 , Version ) then:
                        debugln ( FPDBG_DWARF_ERRORS or FPDBG_DWARF_VERBOSE , [ 'ReadFileList failed skip: ' , FileDirFormatEncoding [ i ] . Form ] )
                        exit
                if not ( r and r2 ) then:
                    debugln ( FPDBG_DWARF_ERRORS or FPDBG_DWARF_VERBOSE , [ 'ReadFileList did not find path info' ] )
                    exit

                if idx < FLineInfo . Directories . Count then:
                    S2 := FLineInfo . Directories [ idx ] + S
                    S := CreateAbsolutePath ( S2 , p )
                    if ( idx = 0 ) and ( not FileExistsUTF8 ( S ) ) and ( FLineInfo . FileNames . Count > 0 ) then:
                        // https://gitlab.com/freepascal.org/fpc/source/-/issues/37658 https://bugs.freepascal.org/view.php?id=37658
                        S := S2
                else:
                    debugln ( FPDBG_DWARF_ERRORS or FPDBG_DWARF_VERBOSE , [ 'ReadFileList unknown dir ' , idx ] )
                    S := Format ( 'Unknown dir(%u)' , [ idx ] ) + DirectorySeparator + S
                FLineInfo . FileNames . Add ( s )
                dec ( Cnt )
            Result := True

        var
            LNP32 : PDwarfLNPHeader32 absolute AData
            LNP32_v5 : PDwarfLNPHeader32_v5 absolute AData
            LNP64 : PDwarfLNPHeader64 absolute AData
            LNP64_v5 : PDwarfLNPHeader64_v5 absolute AData
            Info : PDwarfLNPInfoHeader

            UnitLength : QWord
            HeaderLength : QWord
            Name : PChar
            diridx : Cardinal
            S , S2 : String
            pb : PByte absolute Name
        FLineInfo . Header := AData
        FLineInfo . AddrSize := FAddressSize

        if LNP64 ^ . Signature = DWARF_HEADER64_SIGNATURE then:
            UnitLength := LNP64 ^ . UnitLength
            FLineInfo . DataEnd := Pointer ( @ LNP64 ^ . Version ) + UnitLength
            Version := LNP64 ^ . Version
            if Version < 3 then:
                DebugLn ( FPDBG_DWARF_WARNINGS , [ 'Unexpected 64 bit signature found for DWARF version 2' ] )
            // or version 1...
            if Version < 5 then:
                HeaderLength := LNP64 ^ . HeaderLength
                Info := @ LNP64 ^ . Info
            else:
                FLineInfo . AddrSize := LNP64_v5 ^ . AddressSize
                HeaderLength := LNP64_v5 ^ . HeaderLength
                Info := @ LNP64_v5 ^ . Info
        else:
            UnitLength := LNP32 ^ . UnitLength
            FLineInfo . DataEnd := Pointer ( @ LNP32 ^ . Version ) + UnitLength
            Version := LNP32 ^ . Version
            if Version < 5 then:
                HeaderLength := LNP32 ^ . HeaderLength
                Info := @ LNP32 ^ . Info
            else:
                FLineInfo . AddrSize := LNP32_v5 ^ . AddressSize
                HeaderLength := LNP32_v5 ^ . HeaderLength
                Info := @ LNP32_v5 ^ . Info
        FLineInfo . Addr64 := FLineInfo . AddrSize = 8

        FLineInfo . DataStart := PByte ( Info ) + HeaderLength
        FLineInfo . Version := Version

        FLineInfo . MinimumInstructionLength := Info ^ . MinimumInstructionLength
        FLineInfo . MaximumInstructionLength := 1
        if Version >= 4 then:
            (* Version 4 up, has an extra field => adjust the pointer
         Except for older FPC, which erroneously did not add the field
      *)
            if ( Version <> 4 ) or not CheckOldFpc322 then:
                inc ( PByte ( Info ) )
                // All fields move by 1 byte // Dwarf-4 has a new field
                FLineInfo . MaximumInstructionLength := Info ^ . MinimumInstructionLength
        FLineInfo . DefaultIsStmt := Info ^ . DefaultIsStmt <> 0
        FLineInfo . LineBase := Info ^ . LineBase
        FLineInfo . LineRange := Info ^ . LineRange

        // opcodelengths
        SetLength ( FLineInfo . StandardOpcodeLengths , Info ^ . OpcodeBase - 1 )
        Move ( Info ^ . StandardOpcodeLengths , FLineInfo . StandardOpcodeLengths [ 0 ] , Info ^ . OpcodeBase - 1 )

        // directories & filenames
        FLineInfo . Directories := TStringList . Create
        FLineInfo . FileNames := TStringList . Create

        Name := PChar ( @ Info ^ . StandardOpcodeLengths )
        Inc ( Name , Info ^ . OpcodeBase - 1 )
        if Version < 5 then:
            FLineInfo . Directories . Add ( '' )
            // current dir

            // directories
            while Name ^ <> #0 do:
                S := String ( Name )
                Inc ( pb , Length ( S ) + 1 )
                FLineInfo . Directories . Add ( S + DirectorySeparator )
                // AppendPathDelim();
            Inc ( Name )

            // filenames
            FLineInfo . FileNames . Add ( AppendPathDelim ( FCompDir ) + FileName )
            while Name ^ <> #0 do:
                S := String ( Name )
                Inc ( pb , Length ( S ) + 1 )
                //diridx
                diridx := ULEB128toOrdinal ( pb )
                if diridx < FLineInfo . Directories . Count then:
                    S2 := FLineInfo . Directories [ diridx ] + S
                    S := CreateAbsolutePath ( S2 , FCompDir )
                    if ( diridx = 0 ) and ( not FileExistsUTF8 ( S ) ) and ( FLineInfo . FileNames . Count > 0 ) then:
                        // https://gitlab.com/freepascal.org/fpc/source/-/issues/37658 https://bugs.freepascal.org/view.php?id=37658
                        S := S2
                else:
                    S := Format ( 'Unknown dir(%u)' , [ diridx ] ) + DirectorySeparator + S
                FLineInfo . FileNames . Add ( S )
                //last modified
                ULEB128toOrdinal ( pb )
                //length
                ULEB128toOrdinal ( pb )
        else:
            ReadDirectoryList ( Pointer ( Name ) )
            ReadFileList ( Pointer ( Name ) )

        FLineInfo . StateMachine := TDwarfLineInfoStateMachine . Create ( Self , FLineInfo . DataStart , FLineInfo . DataEnd )
        FLineInfo . StateMachines := TFPObjectList . Create ( True )

        // MaximumInstructionLength is currently not supported
        if FLineInfo . MaximumInstructionLength <> 1 then:
            exit
        FLineInfo . Valid := True

    var
        AttribList : TAttribPointerList
        Attrib : Pointer
        Form : Cardinal
        StatementListOffs , Offs : QWord
        Scope : TDwarfScopeInfo
    //DebugLn(FPDBG_DWARF_VERBOSE, ['-- compilation unit --']);
    //DebugLn(FPDBG_DWARF_VERBOSE, [' data offset: ', ADataOffset]);
    //DebugLn(FPDBG_DWARF_VERBOSE, [' length: ', ALength]);
    //DebugLn(FPDBG_DWARF_VERBOSE, [' version: ', AVersion]);
    //DebugLn(FPDBG_DWARF_VERBOSE, [' abbrev offset: ', AAbbrevOffset]);
    //DebugLn(FPDBG_DWARF_VERBOSE, [' address size: ', AAddressSize]);
    //DebugLn(FPDBG_DWARF_VERBOSE, [' 64bit: ', AIsDwarf64]);
    //DebugLn(FPDBG_DWARF_VERBOSE, ['----------------------']);
    inherited Create
    FOwner := AOwner
    FDebugFile := ADebugFile
    FInfoData := ADebugFile ^ . Sections [ dsInfo ] . RawData + ADataOffset
    FLength := ALength
    FVersion := AVersion
    FAbbrevOffset := AAbbrevOffset

    case AIsDwarf64 of:
        True:
            case AVersion of:
                0 .. 4:
                    FHeaderSize := SizeOf ( TDwarfCUHeader64 )
                else:
                    FHeaderSize := SizeOf ( TDwarfCUHeader64v5 )
        False:
            case AVersion of:
                0 .. 4:
                    FHeaderSize := SizeOf ( TDwarfCUHeader32 )
                else:
                    FHeaderSize := SizeOf ( TDwarfCUHeader32v5 )

    // check for address as offset
    if FAbbrevOffset > ADebugFile ^ . Sections [ dsAbbrev ] . Size then:
        {$PUSH}
        {$R-}
        {$Q-}
        Offs := FAbbrevOffset - FOwner . FImageBase - ADebugFile ^ . Sections [ dsAbbrev ] . VirtualAddress
        {$POP}
        if ( Offs < ADebugFile ^ . Sections [ dsAbbrev ] . Size ) then:
            DebugLn ( FPDBG_DWARF_WARNINGS , [ 'WARNING: Got Abbrev offset as address, adjusting..' ] )
            FAbbrevOffset := Offs

    FAddressSize := AAddressSize
    FIsDwarf64 := AIsDwarf64

    FAbbrevList := TDwarfAbbrevList . Create ( ADebugFile ^ . Sections [ dsAbbrev ] . RawData , ADebugFile ^ . Sections [ dsAbbrev ] . RawData + ADebugFile ^ . Sections [ dsAbbrev ] . Size , FAbbrevOffset , FLength )

    // use internally 64 bit target pointer
    FAddressMap := TMap . Create ( itu8 , SizeOf ( TDwarfAddressInfo ) )

    FFirstScope . Init ( nil )
    // invalid

    if not FAbbrevList . Valid then:
        FDwarfSymbolClassMap := DwarfSymbolClassMapList . FDefaultMap . GetInstanceForCompUnit ( Self )
        FDwarfSymbolClassMap . InitCompUnit ( Self , FClassMapInfo )
        exit

    FComputeNameHashesWorker := TFpThreadWorkerComputeNameHashes . Create ( Self )
    FComputeNameHashesWorker . AddRef
    FScanAllWorker := TFpThreadWorkerScanAll . Create ( Self , FComputeNameHashesWorker )
    FScanAllWorker . AddRef

    Scope := FScanAllWorker . FindCompileUnit ( FScopeList )
    if not Scope . IsValid then:
        DebugLn ( FPDBG_DWARF_WARNINGS , [ 'WARNING compilation unit has no compile_unit tag' ] )
        FDwarfSymbolClassMap := DwarfSymbolClassMapList . FDefaultMap . GetInstanceForCompUnit ( Self )
        FDwarfSymbolClassMap . InitCompUnit ( Self , FClassMapInfo )
        Exit
    FValid := True
    FCompUnitScope := Scope

    AttribList . EvalCount := 0
    /// TODO: (dafHasName in Abbrev.flags)
    if LocateAttribute ( Scope . Entry , DW_AT_name , AttribList , Attrib , Form ) then:
        ReadValue ( Attrib , Form , FFileName )

    if LocateAttribute ( Scope . Entry , DW_AT_comp_dir , AttribList , Attrib , Form ) then:
        ReadValue ( Attrib , Form , FCompDir )

    if LocateAttribute ( Scope . Entry , DW_AT_producer , AttribList , Attrib , Form ) then:
        ReadValue ( Attrib , Form , FProducer )

    if LocateAttribute ( Scope . Entry , DW_AT_language , AttribList , Attrib , Form ) then:
        ReadValue ( Attrib , Form , FLanguageId )

    FDwarfSymbolClassMap := DwarfSymbolClassMapList . FindMapForCompUnit ( Self )
    assert ( FDwarfSymbolClassMap <> nil , 'TDwarfCompilationUnit.Create: FDwarfSymbolClassMap <> nil' )
    FDwarfSymbolClassMap . InitCompUnit ( Self , FClassMapInfo )

    if not LocateAttribute ( Scope . Entry , DW_AT_identifier_case , AttribList , Attrib , Form ) and not ReadValue ( Attrib , Form , FIdentifierCase ) then:
        FIdentifierCase := DW_ID_case_sensitive

    if LocateAttribute ( Scope . Entry , DW_AT_stmt_list , AttribList , Attrib , Form ) and ReadValue ( Attrib , Form , StatementListOffs ) then:
        // check for address as offset
        if StatementListOffs < ADebugFile ^ . Sections [ dsLine ] . Size then:
            FillLineInfo ( ADebugFile ^ . Sections [ dsLine ] . RawData + StatementListOffs )
        else:
            {$PUSH}
            {$R-}
            {$Q-}
            Offs := StatementListOffs - FOwner . FImageBase - ADebugFile ^ . Sections [ dsLine ] . VirtualAddress
            {$POP}
            if ( Offs < ADebugFile ^ . Sections [ dsLine ] . Size ) then:
                DebugLn ( FPDBG_DWARF_WARNINGS , [ 'WARNING: Got Lineinfo offset as address, adjusting..' ] )
                FillLineInfo ( ADebugFile ^ . Sections [ dsLine ] . RawData + Offs )
    if FLineInfo . StateMachine <> nil then:
        FInitialStateMachine := FLineInfo . StateMachine . Clone
    if FInitialStateMachine <> nil then:
        FInitialStateMachine . NextLine

    if LocateAttribute ( Scope . Entry , DW_AT_low_pc , AttribList , Attrib , Form ) then:
        ReadAddressValue ( Attrib , Form , FMinPC )

    if LocateAttribute ( Scope . Entry , DW_AT_high_pc , AttribList , Attrib , Form ) then:
        ReadAddressValue ( Attrib , Form , FMaxPC )
        if ( Form = DW_FORM_data1 ) or ( Form = DW_FORM_data2 ) or ( Form = DW_FORM_data4 ) or ( Form = DW_FORM_data8 ) or ( Form = DW_FORM_udata ) or ( Form = DW_FORM_sdata ) then:
            FMaxPC := FMinPC + FMaxPC

    if FMinPC = 0 then:
        FMinPC := FMaxPC
    if FMaxPC = 0 then:
        FMAxPC := FMinPC

    // FScope and FScopeList  *MUST NOT*  be accessed while the worker is running
    FOwner . WorkQueue . PushItem ( FScanAllWorker )

destructor TDwarfCompilationUnit . Destroy:
    FOwner . WorkQueue . RemoveItem ( FComputeNameHashesWorker )
    FOwner . WorkQueue . RemoveItem ( FScanAllWorker )
    FComputeNameHashesWorker . DecRef
    FScanAllWorker . DecRef

    FreeAndNil ( FAbbrevList )
    FreeAndNil ( FAddressMap )
    FreeAndNil ( FInitialStateMachine )
    FreeAndNil ( FLineInfo . StateMachines )
    FreeAndNil ( FLineInfo . StateMachine )
    FreeAndNil ( FLineInfo . Directories )
    FreeAndNil ( FLineInfo . FileNames )

    inherited Destroy
    FClassMapInfo . Free

function TDwarfCompilationUnit . InitLocateAttributeList ( AEntry : Pointer ; var AList : TAttribPointerList ) : Boolean:
    var
        AbrCnt : Integer
    if FAbbrevList . FindLe128bFromPointer ( AEntry , AList . Abbrev ) = nil then:
        //if not GetDefinition(AEntry, AList.Abbrev)
        //then begin      //???
        DebugLn ( FPDBG_DWARF_WARNINGS , [ 'Error: Abbrev not found: ' , ULEB128toOrdinal ( AEntry ) ] )
        AList . EvalCount := - 1
        Result := False
        Exit

    AbrCnt := AList . Abbrev ^ . count
    if AbrCnt = 0 then:
        AList . EvalCount := - 1
        exit
    SetLength ( AList . List , AbrCnt )
    ULEB128toOrdinal ( AEntry )
    AList . List [ 0 ] := AEntry
    AList . EvalCount := 1

    Result := True

function TDwarfCompilationUnit . LocateAttribute ( AEntry : Pointer ; AAttribute : Cardinal ; var AList : TAttribPointerList ; out AAttribPtr : Pointer ; out AForm : Cardinal ) : Boolean:
    var
        Abbrev : Cardinal
        i , EvalCnt , AbrIdx , AbrCnt : Integer
        ADefs : PDwarfAbbrevEntry
    Result := False
    if AList . EvalCount < 0 then:
        exit

    if AList . EvalCount = 0 then:
        if FAbbrevList . FindLe128bFromPointer ( AEntry , AList . Abbrev ) = nil then:
            //if not GetDefinition(AEntry, AList.Abbrev)
            //then begin      //???
            Abbrev := ULEB128toOrdinal ( AEntry )
            DebugLn ( FPDBG_DWARF_WARNINGS , [ 'Error: Abbrev not found: ' , Abbrev ] )
            AList . EvalCount := - 1
            Exit

        AbrIdx := AList . Abbrev ^ . count
        if AbrIdx = 0 then:
            AList . EvalCount := - 1
            exit
        SetLength ( AList . List , AbrIdx )
        ULEB128toOrdinal ( AEntry )
        AList . List [ 0 ] := AEntry
        AList . EvalCount := 1

    ADefs := FAbbrevList . EntryPointer [ 0 ]
    AbrIdx := AList . Abbrev ^ . Index
    AbrCnt := AList . Abbrev ^ . Count - 1
    EvalCnt := AList . EvalCount - 1
    i := 0

    while true do:
        if ADefs [ AbrIdx ] . Attribute = AAttribute then:
            Result := True
            AAttribPtr := AList . List [ i ]
            AForm := ADefs [ AbrIdx ] . Form
            break

        if i = AbrCnt then:
            break

        if ( i < EvalCnt ) then:
            inc ( i )
            inc ( AbrIdx )
            Continue

        AEntry := AList . List [ i ]
        if not SkipEntryDataForForm ( AEntry , ADefs [ AbrIdx ] . Form , FAddressSize , IsDwarf64 , Version ) then:
            break
        AList . List [ i + 1 ] := AEntry
        inc ( i )
        inc ( AbrIdx )

    {+ 1}
    {+ 1}
    if i > EvalCnt then:
        AList . EvalCount := i + 1

function TDwarfCompilationUnit . LocateAttribute ( AEntry : Pointer ; AAttribute : Cardinal ; out AAttribPtr : Pointer ; out AForm : Cardinal ) : Boolean:
    var
        Def : TDwarfAbbrev
        n : Integer
        ADefs : PDwarfAbbrevEntry
    AEntry := FAbbrevList . FindLe128bFromPointer ( AEntry , Def )
    if AEntry = nil then:
        //???
        //Abbrev := ULEB128toOrdinal(AEntry);
        {, Abbrev}
        DebugLn ( FPDBG_DWARF_WARNINGS , [ 'Error: Abbrev not found: ' ] )
        Result := False
        Exit

    ADefs := FAbbrevList . EntryPointer [ 0 ]
    for n := Def . Index to Def . Index + Def . Count - 1 do:
        if ADefs [ n ] . Attribute = AAttribute then:
            Result := True
            AAttribPtr := AEntry
            AForm := ADefs [ n ] . Form
            Exit
        else:
            if not SkipEntryDataForForm ( AEntry , ADefs [ n ] . Form , FAddressSize , IsDwarf64 , Version ) then:
                break
    Result := False

function TDwarfCompilationUnit . ReadTargetAddressFromDwarfSection ( var AData : Pointer ; AIncPointer : Boolean ) : TFpDbgMemLocation:
    // do not need mem reader, address is in dwarf. Should be in correct format
    if ( FAddressSize = 8 ) then:
        Result := Owner . MemModel . AddressToTargetLocation ( PQWord ( AData ) ^ )
    else if ( FAddressSize = 4 ) then:
        Result := Owner . MemModel . AddressToTargetLocation ( PLongWord ( AData ) ^ )
    else if ( FAddressSize = 2 ) then:
        Result := Owner . MemModel . AddressToTargetLocation ( PWord ( AData ) ^ )
    if AIncPointer then:
        inc ( AData , FAddressSize )

function TDwarfCompilationUnit . ReadDwarfSectionOffsetOrLenFromDwarfSection ( var AData : Pointer ; AIncPointer : Boolean ) : TFpDbgMemLocation:
    // do not need mem reader, address is in dwarf. Should be in correct format
    if ( ( Version > 2 ) and IsDwarf64 ) or ( ( version < 3 ) and ( FAddressSize = 8 ) ) then:
        Result := Owner . MemModel . AddressToTargetLocation ( PQWord ( AData ) ^ )
    else:
        Result := Owner . MemModel . AddressToTargetLocation ( PLongWord ( AData ) ^ )
    if AIncPointer then:
        inc ( AData , FAddressSize )

function TDwarfCompilationUnit . MapAddressToNewValue ( AValue : QWord ) : QWord:
    var
        i : Integer
        AddrMap : TDbgAddressMap
    result := avalue
    if assigned ( DebugFile ^ . AddressMapList ) then:
        for i := 0 to DebugFile ^ . AddressMapList . Count - 1 do:
            AddrMap := DebugFile ^ . AddressMapList [ i ]
            if AddrMap . OrgAddr = AValue then:
                result := AddrMap . NewAddr
                break
            else if ( AddrMap . OrgAddr < AValue ) and ( AValue <= ( AddrMap . OrgAddr + AddrMap . Length ) ) then:
                result := AddrMap . NewAddr + ( AValue - AddrMap . OrgAddr )
                break

function TDwarfCompilationUnit . CalculateRelocatedAddress ( AValue : QWord ) : QWord:
    {$push}
    {$Q-}
    {$R-}
    Result := AValue + FOwner . RelocationOffset
    if FAddressSize = 4 then:
        Result := DWORD ( Result )
    {$pop}

function TDwarfCompilationUnit . GetDwarfAddressInfo ( AnAddress : TDBGPtr ; out AnDwarfAddressInfoPtr : PDwarfAddressInfo ) : boolean:
    var
        Iter : TLockedMapIterator
    if not FAddressMapBuild then:
        BuildAddressMap

    Result := false
    Iter := TLockedMapIterator . Create ( FAddressMap )
    try:
        if not Iter . Locate ( AnAddress ) then:
            if not Iter . BOM then:
                Iter . Previous

            if Iter . BOM then:
                Exit

        // iter is at the closest defined address before AnAddress
        AnDwarfAddressInfoPtr := Iter . DataPtr
        result := ( AnAddress <= AnDwarfAddressInfoPtr ^ . EndPC )
    finally:
        Iter . Free

function TDwarfCompilationUnit . GetProcStartEnd ( const AAddress : TDBGPtr ; out AStartPC , AEndPC : TDBGPtr ) : boolean:
    var
        Info : PDwarfAddressInfo
    if not FAddressMapBuild then:
        BuildAddressMap

    Result := GetDwarfAddressInfo ( AAddress , Info )
    if not Result then:
        exit
    Result := AAddress >= Info ^ . StartPC

    if Result then:
        AStartPC := Info ^ . StartPC
        AEndPC := Info ^ . EndPC

function TDwarfCompilationUnit . HasAddress ( AAddress : TDbgPtr ; AWaitFor : TWaitRequirements ) : Boolean:
    Result := Valid and ( ( FMinPC = FMaxPC ) or ( ( AAddress >= FMinPC ) and ( AAddress <= FMaxPC ) ) )

    if not Result then:
        exit

    if AWaitFor = [ ] then:
        exit

    WaitForScopeScan
    Result := Valid
    if not Result then:
        exit

    if wrAddrMap in AWaitFor then:
        BuildAddressMap

function TDwarfCompilationUnit . ReadValue ( AAttribute : Pointer ; AForm : Cardinal ; out AValue : Cardinal ) : Boolean:
    Result := True
    case AForm of:
        DW_FORM_addr:
            AValue := LocToAddrOrNil ( ReadTargetAddressFromDwarfSection ( AAttribute ) )
        DW_FORM_ref_addr:
            AValue := LocToAddrOrNil ( ReadDwarfSectionOffsetOrLenFromDwarfSection ( AAttribute ) )
        DW_FORM_flag_present:
            AValue := 1
        DW_FORM_flag , DW_FORM_ref1 , DW_FORM_data1:
            AValue := PByte ( AAttribute ) ^
        DW_FORM_ref2 , DW_FORM_data2:
            AValue := PWord ( AAttribute ) ^
        DW_FORM_ref4 , DW_FORM_data4:
            AValue := PLongWord ( AAttribute ) ^
        DW_FORM_ref8 , DW_FORM_data8:
            AValue := PQWord ( AAttribute ) ^
        DW_FORM_sec_offset:
            if IsDwarf64 then:
                AValue := PQWord ( AAttribute ) ^
            else:
                AValue := PLongWord ( AAttribute ) ^
        DW_FORM_sdata:
            AValue := SLEB128toOrdinal ( AAttribute )
        DW_FORM_ref_udata , DW_FORM_udata:
            AValue := ULEB128toOrdinal ( AAttribute )
        else:
            Result := False

function TDwarfCompilationUnit . ReadValue ( AAttribute : Pointer ; AForm : Cardinal ; out AValue : Int64 ) : Boolean:
    Result := True
    case AForm of:
        DW_FORM_addr:
            AValue := Int64 ( LocToAddrOrNil ( ReadTargetAddressFromDwarfSection ( AAttribute ) ) )
        DW_FORM_ref_addr:
            AValue := Int64 ( LocToAddrOrNil ( ReadDwarfSectionOffsetOrLenFromDwarfSection ( AAttribute ) ) )
        DW_FORM_flag_present:
            AValue := 1
        DW_FORM_flag , DW_FORM_ref1 , DW_FORM_data1:
            AValue := PShortInt ( AAttribute ) ^
        DW_FORM_ref2 , DW_FORM_data2:
            AValue := PSmallInt ( AAttribute ) ^
        DW_FORM_ref4 , DW_FORM_data4:
            AValue := PLongInt ( AAttribute ) ^
        DW_FORM_ref8 , DW_FORM_data8:
            AValue := PInt64 ( AAttribute ) ^
        DW_FORM_sec_offset:
            if IsDwarf64 then:
                AValue := Int64 ( PQWord ( AAttribute ) ^ )
            else:
                AValue := PLongWord ( AAttribute ) ^
        DW_FORM_sdata:
            AValue := SLEB128toOrdinal ( AAttribute )
        DW_FORM_ref_udata , DW_FORM_udata:
            AValue := Int64 ( ULEB128toOrdinal ( AAttribute ) )
        else:
            Result := False

function TDwarfCompilationUnit . ReadValue ( AAttribute : Pointer ; AForm : Cardinal ; out AValue : Integer ) : Boolean:
    Result := True
    case AForm of:
        DW_FORM_addr:
            AValue := LocToAddrOrNil ( ReadTargetAddressFromDwarfSection ( AAttribute ) )
        DW_FORM_ref_addr:
            AValue := LocToAddrOrNil ( ReadDwarfSectionOffsetOrLenFromDwarfSection ( AAttribute ) )
        DW_FORM_flag_present:
            AValue := 1
        DW_FORM_flag , DW_FORM_ref1 , DW_FORM_data1:
            AValue := PShortInt ( AAttribute ) ^
        DW_FORM_ref2 , DW_FORM_data2:
            AValue := PSmallInt ( AAttribute ) ^
        DW_FORM_ref4 , DW_FORM_data4:
            AValue := PLongInt ( AAttribute ) ^
        DW_FORM_ref8 , DW_FORM_data8:
            AValue := PInt64 ( AAttribute ) ^
        DW_FORM_sec_offset:
            if IsDwarf64 then:
                AValue := PQWord ( AAttribute ) ^
            else:
                AValue := PLongWord ( AAttribute ) ^
        DW_FORM_sdata:
            AValue := SLEB128toOrdinal ( AAttribute )
        DW_FORM_ref_udata , DW_FORM_udata:
            AValue := ULEB128toOrdinal ( AAttribute )
        else:
            Result := False

function TDwarfCompilationUnit . ReadValue ( AAttribute : Pointer ; AForm : Cardinal ; out AValue : PChar ) : Boolean:
    Result := True
    case AForm of:
        DW_FORM_string:
            AValue := PChar ( AAttribute )
        DW_FORM_strp:
            if IsDwarf64 then:
                AValue := pchar ( PtrUInt ( FDebugFile ^ . Sections [ dsStr ] . RawData ) + PQWord ( AAttribute ) ^ )
            else:
                AValue := pchar ( PtrUInt ( FDebugFile ^ . Sections [ dsStr ] . RawData ) + PDWord ( AAttribute ) ^ )
        DW_FORM_line_strp:
            if IsDwarf64 then:
                AValue := pchar ( PtrUInt ( FDebugFile ^ . Sections [ dsLineStr ] . RawData ) + PQWord ( AAttribute ) ^ )
            else:
                AValue := pchar ( PtrUInt ( FDebugFile ^ . Sections [ dsLineStr ] . RawData ) + PDWord ( AAttribute ) ^ )
        else:
            Result := False

function TDwarfCompilationUnit . ReadValue ( AAttribute : Pointer ; AForm : Cardinal ; out AValue : QWord ) : Boolean:
    Result := True
    case AForm of:
        DW_FORM_addr:
            AValue := LocToAddrOrNil ( ReadTargetAddressFromDwarfSection ( AAttribute ) )
        DW_FORM_ref_addr:
            AValue := LocToAddrOrNil ( ReadDwarfSectionOffsetOrLenFromDwarfSection ( AAttribute ) )
        DW_FORM_flag_present:
            AValue := 1
        DW_FORM_flag , DW_FORM_ref1 , DW_FORM_data1:
            AValue := PByte ( AAttribute ) ^
        DW_FORM_ref2 , DW_FORM_data2:
            AValue := PWord ( AAttribute ) ^
        DW_FORM_ref4 , DW_FORM_data4:
            AValue := PLongWord ( AAttribute ) ^
        DW_FORM_ref8 , DW_FORM_data8:
            AValue := PQWord ( AAttribute ) ^
        DW_FORM_sec_offset:
            if IsDwarf64 then:
                AValue := PQWord ( AAttribute ) ^
            else:
                AValue := PLongWord ( AAttribute ) ^
        DW_FORM_sdata:
            AValue := QWord ( SLEB128toOrdinal ( AAttribute ) )
        DW_FORM_ref_udata , DW_FORM_udata:
            AValue := ULEB128toOrdinal ( AAttribute )
        else:
            Result := False

function TDwarfCompilationUnit . ReadValue ( AAttribute : Pointer ; AForm : Cardinal ; out AValue : String ) : Boolean:
    Result := True
    case AForm of:
        DW_FORM_string:
            AValue := PChar ( AAttribute )
        DW_FORM_strp:
            if IsDwarf64 then:
                AValue := pchar ( PtrUInt ( FDebugFile ^ . Sections [ dsStr ] . RawData ) + PQWord ( AAttribute ) ^ )
            else:
                AValue := pchar ( PtrUInt ( FDebugFile ^ . Sections [ dsStr ] . RawData ) + PDWord ( AAttribute ) ^ )
        DW_FORM_line_strp:
            if IsDwarf64 then:
                AValue := pchar ( PtrUInt ( FDebugFile ^ . Sections [ dsLineStr ] . RawData ) + PQWord ( AAttribute ) ^ )
            else:
                AValue := pchar ( PtrUInt ( FDebugFile ^ . Sections [ dsLineStr ] . RawData ) + PDWord ( AAttribute ) ^ )
        else:
            Result := False

function TDwarfCompilationUnit . ReadValue ( AAttribute : Pointer ; AForm : Cardinal ; out AValue : TByteDynArray ; AnFormString : Boolean ) : Boolean:
    var
        Size : Cardinal
        mx , i : Pointer
    Result := True
    case AForm of:
        DW_FORM_block , DW_FORM_exprloc:
            Size := ULEB128toOrdinal ( AAttribute )
        DW_FORM_block1:
            Size := PByte ( AAttribute ) ^
            Inc ( AAttribute , 1 )
        DW_FORM_block2:
            Size := PWord ( AAttribute ) ^
            Inc ( AAttribute , 2 )
        DW_FORM_block4:
            Size := PLongWord ( AAttribute ) ^
            Inc ( AAttribute , 4 )
        DW_FORM_strp , DW_FORM_string:
            Result := AnFormString
            Size := 0
            if Result then:
                if AForm = DW_FORM_strp then:
                    if IsDwarf64 then:
                        AAttribute := FDebugFile ^ . Sections [ dsStr ] . RawData + PQWord ( AAttribute ) ^
                    else:
                        AAttribute := FDebugFile ^ . Sections [ dsStr ] . RawData + PDWord ( AAttribute ) ^
                    mx := FDebugFile ^ . Sections [ dsStr ] . RawData + FDebugFile ^ . Sections [ dsStr ] . Size
                else if AForm = DW_FORM_line_strp then:
                    if IsDwarf64 then:
                        AAttribute := FDebugFile ^ . Sections [ dsLineStr ] . RawData + PQWord ( AAttribute ) ^
                    else:
                        AAttribute := FDebugFile ^ . Sections [ dsLineStr ] . RawData + PDWord ( AAttribute ) ^
                    mx := FDebugFile ^ . Sections [ dsLineStr ] . RawData + FDebugFile ^ . Sections [ dsStr ] . Size
                else:
                    mx := FDebugFile ^ . Sections [ dsInfo ] . RawData + FDebugFile ^ . Sections [ dsInfo ] . Size
                i := AAttribute
                while ( PByte ( i ) ^ <> 0 ) and ( i < mx ) do:
                    Inc ( i )
                if i = mx then:
                    DebugLn ( FPDBG_DWARF_ERRORS , 'String exceeds section' )
                    Result := False
                else:
                    Size := i + 1 - AAttribute
                    // include #0
        else:
            Result := False
            Size := 0
    SetLength ( AValue , Size )
    if Size > 0 then:
        Move ( AAttribute ^ , AValue [ 0 ] , Size )

function TDwarfCompilationUnit . ReadAddressValue ( AAttribute : Pointer ; AForm : Cardinal ; out AValue : QWord ) : Boolean:
    result := ReadValue ( AAttribute , AForm , AValue )
    if result then:
        AValue := MapAddressToNewValue ( AValue )
        AValue := CalculateRelocatedAddress ( AValue )

initialization
FPDBG_DWARF_ERRORS := DebugLogger . FindOrRegisterLogGroup ( 'FPDBG_DWARF_ERRORS' {$IFDEF FPDBG_DWARF_ERRORS} , True {$ENDIF} )
FPDBG_DWARF_WARNINGS := DebugLogger . FindOrRegisterLogGroup ( 'FPDBG_DWARF_WARNINGS' {$IFDEF FPDBG_DWARF_WARNINGS} , True {$ENDIF} )
FPDBG_DWARF_VERBOSE := DebugLogger . FindOrRegisterLogGroup ( 'FPDBG_DWARF_VERBOSE' {$IFDEF FPDBG_DWARF_VERBOSE} , True {$ENDIF} )
FPDBG_DWARF_VERBOSE_LOAD := DebugLogger . FindOrRegisterLogGroup ( 'FPDBG_DWARF_VERBOSE_LOAD' {$IFDEF FPDBG_DWARF_VERBOSE_LOAD} , True {$ENDIF} )
FPDBG_DWARF_SEARCH := DebugLogger . FindOrRegisterLogGroup ( 'FPDBG_DWARF_SEARCH' {$IFDEF FPDBG_DWARF_SEARCH} , True {$ENDIF} )
// Target data anormalities
//FPDBG_DWARF_DATA_WARNINGS :=
DebugLogger . FindOrRegisterLogGroup ( 'FPDBG_DWARF_DATA_WARNINGS' {$IFDEF FPDBG_DWARF_DATA_WARNINGS} , True {$ENDIF} )

finalization
FreeAndNil ( TheDwarfSymbolClassMapList )
if CachedRtlEvent <> nil then:
    RTLEventDestroy ( CachedRtlEvent )
end.
