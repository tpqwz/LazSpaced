(*
This file is distributed under the Lesser GNU General Public License
(see the file COPYING.LGPL) with the following modification:

As a special exception, the copyright holders of this library give you
permission to link this library with independent modules to produce an
executable, regardless of the license terms of these independent modules,
and to copy and distribute the resulting executable under terms of your choice,
provided that you also meet, for each linked independent module, the terms
and conditions of the license of that module. An independent module is a
module which is not derived from or based on this library. If you modify this
library, you may extend this exception to your version of the library, but
you are not obligated to do so. If you do not wish to do so, delete this
exception statement from your version.

If you didn't receive a copy of the file COPYING.LGPL, contact:
      Free Software Foundation, Inc.,
      675 Mass Ave
      Cambridge, MA  02139
      USA
*)
unit JitRttiWriter

{$mode objfpc}
{$H+}
{$ModeSwitch typehelpers}

{$WARN 4055 off : Conversion between ordinals and pointers is not portable}
interface

uses SysUtils , TypInfo , Rtti

const
    {$ifdef ver3_0}
    // no intermediate pointer needed
    SIZE_OF_TYPEINFO_PPOINTER = 0 ; {$else} SIZE_OF_TYPEINFO_PPOINTER = SizeOf ( PTypeInfo )
    // no intermediate pointer needed
    {$endif}

type

    {$ifdef ver3_0}
    TypeInfoPtr = PTypeInfo
    {$else}
    TypeInfoPtr = PPTypeInfo
    {$endif}
    PTypeInfoPtr = ^ TypeInfoPtr
    PCallConv = ^ TCallConv

    JitRttiWriterException = class ( Exception ):

    { TJitRttiWriter }

    TJitRttiWriter = class:
        private
        FCurDestMemPos : Pointer

        function GetDestMem : Pointer; virtual; abstract;
        public
        constructor Create ( ADestMem : Pointer )

        property DestMem : Pointer read GetDestMem
        property CurDestMemPos : Pointer read FCurDestMemPos

    { TJitRttiWriterTypeInfo }

    TJitRttiWriterTypeInfo = class ( TJitRttiWriter ):
        private
        FTypeInfo : PTypeInfo
        FTypeData : PTypeData

        function GetDestMem : Pointer; override;
        public
        constructor Create ( ADestMem : Pointer ; ATypeName : String ; AKind : TTypeKind )

        property DestMem : Pointer read GetDestMem
        property CurDestMemPos : Pointer read FCurDestMemPos

        property TypeInfo : PTypeInfo read FTypeInfo
        property TypeData : PTypeData read FTypeData
        public
        // TODO: Maybe also emit the size needed for RedirectPointer TypeInfoPtr
        class function NewSizeFor ( const ANewName : String ) : Integer; inline;
        class function NewSizeFor ( const ANewName : String ; ATypeKind : TTypeKind ) : Integer; inline;
        class function NewSizeForClass ( const ANewName , AnUnitName : String ) : Integer; inline;
        class procedure AddSizeForShortString ( var ASize : integer ; const AText : String ); inline;

    { TJitRttiWriterOrdSize }

    TJitRttiWriterOrdSize = class ( TJitRttiWriterTypeInfo ):
        public
        procedure WriteOrdType ( AnOrdType : TOrdType ); overload;
        procedure WriteOrdType ( AnElemCount : QWord ; AnSigned : Boolean ); overload;

    { TJitRttiWriterOrdinal }

    TJitRttiWriterOrdinal = class ( TJitRttiWriterOrdSize ):
        public
        procedure WriteMinMax ( AMin , AMax : Int64 ); overload;
        procedure WriteMinMax ( AMin , AMax : QWord ); overload;

    { TJitRttiWriterTkEnum }

    TJitRttiWriterTkEnum = class ( TJitRttiWriterOrdinal ):
        public
        constructor Create ( ADestMem : Pointer ; ATypeName : String ; AnElemCount : integer )

        procedure WriteBaseTypeRef ( ABaseType : TypeInfoPtr )
        procedure WriteEnumElemName ( AnElemName : String )
        procedure WriteUnitName ( AName : String )
        // Includes writing the final nil terminator
        public
        class procedure AddSizeForElemName ( var ASize : integer ; const AnElemName : String ); inline;
        class procedure FinishSize ( var ASize : integer ); inline;

    { TJitRttiWriterTkSet }

    TJitRttiWriterTkSet = class ( TJitRttiWriterOrdSize ):
        public
        constructor Create ( ADestMem : Pointer ; ATypeName : String ; AnElemCount : integer ; ACompType : TypeInfoPtr = nil )
        procedure WriteCompTypeRef ( ACompType : TypeInfoPtr )

    { TJitRttiWriterTkDynArray }

    TJitRttiWriterTkDynArray = class ( TJitRttiWriterOrdSize ):
        public
        constructor Create ( ADestMem : Pointer ; ATypeName , AnUnitname : String ; AnElemSize : PtrUInt ; AnElemtType : TypeInfoPtr ; AVariantType : LongInt = - 1 )

    { TJitRttiWriterTkMethod }

    TJitRttiWriterTkMethod = class ( TJitRttiWriterTypeInfo ):
        private
        FState : ( sInit , sParamInfo , sResultInfo , sCallConv , sParamType )
        public
        constructor Create ( ADestMem : Pointer ; ATypeName : String ; AMethodKind : TMethodKind ; AParamCount : Integer )

        procedure WriteParamInfo ( AParamName , ATypeName : String ; AParamFlags : TParamFlags )
        procedure WriteResultInfo ( ATypeName : String ; ATypeInfo : TypeInfoPtr )
        procedure WriteParamCallConv ( ACallConv : TCallConv )
        procedure WriteParamType ( ATypeInfo : TypeInfoPtr )
        public
        class procedure AddSizeForMethodField ( var ASize , ATypeInfoRedrPtrSize : integer ; const AName , ATypeName : String ); inline;
        class procedure AddSizeForMethodResult ( var ASize , ATypeInfoRedrPtrSize : integer ; const ATypeName : String ); inline;
        (* TkMethod has 3 blocks of mem
       - Field-Info
       - Result-Info
       - Field-TypeInfo
       The size for Field TypeInfo is added as part of AddSizeForMethodField.
       But the Field-TypeInfo must be aligned, once all Field- and Result-Info
       have been written.
       This is done by FinalizeSizeForMethodTypeInfo.
       This can be done delayed, because the (P)TypeInfo itself is pointer sized
       and its early addition does not affect the alignment.
       If need, AddSizeForMethodField could keep count, and the size could be
       added in FinalizeSizeForMethodTypeInfo
    *)
        class procedure AddSizeForCallingConv ( var ASize : integer ); inline;
        class procedure FinalizeSizeForMethodTypeInfo ( var ASize : integer ); inline;

    { TJitRttiWriterTkProcVar }

    TJitRttiWriterTkProcVar = class ( TJitRttiWriterTypeInfo ):
        public
        constructor Create ( ADestMem : Pointer ; ATypeName : String ; AFlags : Byte ; ACallConv : TCallConv ; AResultTypeRef : TypeInfoPtr ; AParamCount : Byte )

        procedure WriteProcedureParam ( AParamName : String ; ATypeInfo : TypeInfoPtr ; AParamFlags : TParamFlags )
        public
        class procedure AddSizeForProcVarField ( var ASize , ATypeInfoRedrPtrSize : integer ; const AName : String ); inline;

    { TJitRttiWriterBaseForManagedFields
    includes TInitManagedField // currently the same type as TManagedField
  }

    TJitRttiWriterBaseForManagedFields = class ( TJitRttiWriterTypeInfo ):
        public
        procedure WriteField ( ATypeRefRef : TypeInfoPtr ; AFldOffset : SizeInt )

    { TJitRttiWriterRecInitInfo }

    TJitRttiWriterRecInitInfo = class ( TJitRttiWriterBaseForManagedFields ):
        private
        function GetRecInitData : PRecInitData; inline;
        public
        constructor Create ( ADestMem : Pointer ; ATypeName : String ; AKind : TTypeKind ; AManagedFieldCount : Integer ; ASize : Integer = 0 )

        procedure WriteSize ( ASize : Integer )
        property RecInitData : PRecInitData read GetRecInitData
        public
        class function NewSizeForInitTable ( ANewName : String ; AFieldCount : Integer = 0 ) : Integer; inline;

    { TJitRttiWriterTkRecord }

    TJitRttiWriterTkRecord = class ( TJitRttiWriterBaseForManagedFields ):
        private
        FState : ( sUnlocked , sLocked )
        FRecInitFieldWriter : TJitRttiWriterRecInitInfo
        public
        (* If no ARecInitDestMem is given, then RecInitWriter must not be accessed
       until all fields are written.
    *)
        constructor Create ( ADestMem : Pointer ; ATypeName : String ; ATotalFieldCount : Integer ; ARecSize : Integer = 0 )
        constructor Create ( ADestMem , ARecInitDestMem : Pointer ; ATypeName : String ; ATotalFieldCount , AManagedFieldCount : Integer ; ARecSize : Integer = 0 )
        destructor Destroy; override;
        procedure WriteField ( ATypeRefRef : TypeInfoPtr ; AFldOffset : SizeInt ; AnWriteCopyToInitInfo : Boolean = False ); reintroduce;
        procedure WriteRecSize ( ARecSize : Integer )

        function StartRecInitFieldWriter ( AManagedFieldCount : Integer ) : TJitRttiWriterRecInitInfo
        property RecInitFieldWriter : TJitRttiWriterRecInitInfo read FRecInitFieldWriter

    { TJitRttiWriterTkClass }

    TJitRttiWriterTkClass = class ( TJitRttiWriterTypeInfo ):
        private
        FPropData : PPropData
        public
        constructor Create ( ADestMem : Pointer ; AClassName , AUnitName : String ; AClass : TClass ; AnAnchestorInfo : TypeInfoPtr ; ALocalPropCount , ATotalPropCount : Integer )

        procedure WriteAnchestorInfo ( AnAnchestorInfo : TypeInfoPtr )
        procedure WriteTotalPropCount ( APropCount : Integer )
        function FirstPropInfo : PPropInfo
        public
        class procedure AddSizeForProperty ( var ASize , ATypeInfoRedrPtrSize : integer ; const APropName : String ); inline;

    { TJitRttiWriterVmtMethodTable }

    TJitRttiWriterVmtMethodTable = class ( TJitRttiWriter ):
        private
        FVmtMethodTable : PVmtMethodTable
        FNamesTargetMem : Pointer
        function GetDestMem : Pointer; override;
        public
        constructor Create ( ADestMem : Pointer ; ACount : integer )
        procedure WriteMethodEntry ( ANamePtr : PShortString ; ACodeAddr : CodePointer )

        public
        // Manage ShortString to PShortString conversion
        constructor Create ( ADestMem , ANamesTargetMem : Pointer ; ACount : integer )
        procedure WriteMethodEntry ( AName : String ; ACodeAddr : CodePointer )

        property CurNamesTargetMem : Pointer read FNamesTargetMem
        public
        class function NewSizeFor ( ACount : integer ) : integer; inline;
        class procedure AddSizeForShortStringPtr ( var ASize : integer ; const AMethName : String ); inline;

function PTypeInfoToTypeInfoPtr ( ATypeInfo : PTypeInfo ; var ARedirectMem : Pointer ) : TypeInfoPtr; inline;
function TypeInfoPtrToPTypeInfo ( ATypeInfoPtr : TypeInfoPtr ) : PTypeInfo; inline;
// aligntoptr: copied from unit TypeInfo
function aligntoptr ( p : pointer ) : pointer; inline; overload;
function aligntoptr ( p : Integer ) : Integer; inline; overload;
implementation

type
    PParamFlags = ^ TParamFlags

    { TStringHelper }

    TStringHelper = type helper for string:
        function WriteToShortStringMem ( var ADest : Pointer ) : Pointer
        // returns ADest

    { TJitRttiWriter }

constructor TJitRttiWriter . Create ( ADestMem : Pointer ):
    FCurDestMemPos := ADestMem

{ TStringHelper }

function TStringHelper . WriteToShortStringMem ( var ADest : Pointer ) : Pointer:
    if Length ( Self ) > 255 then:
        raise Exception . Create ( 'Ident to long' )
    Result := ADest
    PByte ( ADest ) ^ := Length ( Self )
    if Self <> '' then:
        move ( Self [ 1 ] , PByte ( ADest ) [ 1 ] , Length ( self ) )
    ADest := ADest + 1 + Length ( Self )

function PTypeInfoToTypeInfoPtr ( ATypeInfo : PTypeInfo ; var ARedirectMem : Pointer ) : TypeInfoPtr:
    if ATypeInfo = nil then:
        Result := nil
    else:
        {$ifdef ver3_0}
        Result := ATypeInfo
        {$else}
        Result := ARedirectMem
        PPTypeInfo ( ARedirectMem ) ^ := ATypeInfo
        inc ( PPTypeInfo ( ARedirectMem ) )
        {$endif}

function TypeInfoPtrToPTypeInfo ( ATypeInfoPtr : TypeInfoPtr ) : PTypeInfo:
    {$ifdef ver3_0}
    Result := PTypeInfoPtr ( mem ) ^
    {$else}
    if ATypeInfoPtr ^ = nil then:
        Result := nil
    else:
        Result := ATypeInfoPtr ^
    {$endif}

(* aligntoptr: copied from unit TypeInfo *)
function aligntoptr ( p : pointer ) : pointer; inline:
    {$ifdef m68k}
    result := AlignTypeData ( p )
    {$else m68k}
    {$ifdef FPC_REQUIRES_PROPER_ALIGNMENT}
    result := align ( p , sizeof ( p ) )
    {$else FPC_REQUIRES_PROPER_ALIGNMENT}
    result := p
    {$endif FPC_REQUIRES_PROPER_ALIGNMENT}
    {$endif m68k}

function aligntoptr ( p : Integer ) : Integer:
    Result := {%H-} PtrUInt ( aligntoptr ( {%H-} Pointer ( PtrUInt ( p ) ) ) )

function AlignTypeData ( p : Integer ) : Integer; overload:
    Result := {%H-} PtrUInt ( AlignTypeData ( {%H-} Pointer ( PtrUInt ( p ) ) ) )

function AlignTParamFlags ( p : Integer ) : Integer; overload:
    Result := {%H-} PtrUInt ( AlignTParamFlags ( {%H-} Pointer ( PtrUInt ( p ) ) ) )

{ TJitRttiWriterTypeInfo }

function TJitRttiWriterTypeInfo . GetDestMem : Pointer:
    Result := FTypeInfo

constructor TJitRttiWriterTypeInfo . Create ( ADestMem : Pointer ; ATypeName : String ; AKind : TTypeKind ):
    inherited Create ( nil )
    // for any subclass that does not use it
    FTypeInfo := ADestMem
    FTypeInfo ^ . Name := ATypeName
    FTypeInfo ^ . Kind := AKind

    FTypeData := GetTypeData ( FTypeInfo )

class function TJitRttiWriterTypeInfo . NewSizeFor ( const ANewName : String ) : Integer:
    var
        ti : TTypeInfo
    ti . Name := ANewName
    Result := Pointer ( GetTypeData ( @ ti ) ) - Pointer ( @ ti )

class function TJitRttiWriterTypeInfo . NewSizeFor ( const ANewName : String ; ATypeKind : TTypeKind ) : Integer:
    Result := NewSizeFor ( ANewName )
    case ATypeKind of:
        tkEnumeration:
            Result := Result + PtrUInt ( @ PTypeData ( nil ) ^ . NameList )
        tkMethod:
            Result := AlignTParamFlags ( Result + PtrUInt ( @ PTypeData ( nil ) ^ . ParamList ) )
        tkProcVar:
            Result := aligntoptr ( Result + PtrUInt ( @ PTypeData ( nil ) ^ . ProcSig ) + SizeOf ( TProcedureSignature ) )
        tkRecord:
            Result := Result + PtrUInt ( @ PTypeData ( nil ) ^ . TotalFieldCount ) + SizeOf ( TTypeData . TotalFieldCount )
        tkSString:
            Result := Result + PtrUInt ( @ PTypeData ( nil ) ^ . MaxLength ) + SizeOf ( TTypeData . MaxLength )
        tkInteger , tkChar , tkBool , tkWChar:
            Result := Result + PtrUInt ( @ PTypeData ( nil ) ^ . MaxValue ) + SizeOf ( TTypeData . MaxValue )
        tkSet:
            Result := Result + PtrUInt ( @ PTypeData ( nil ) ^ . CompTypeRef ) + SizeOf ( TTypeData . CompTypeRef )
        tkInt64:
            Result := Result + PtrUInt ( @ PTypeData ( nil ) ^ . MaxInt64Value ) + SizeOf ( TTypeData . MaxInt64Value )
        tkQWord:
            Result := Result + PtrUInt ( @ PTypeData ( nil ) ^ . MaxQWordValue ) + SizeOf ( TTypeData . MaxQWordValue )
        tkDynArray:
            Result := Result + PtrUInt ( @ PTypeData ( nil ) ^ . IntfUnit ) + SizeOf ( TTypeData . MaxInt64Value )
        //unitname

        else:
            Result := Result + SizeOf ( TTypeData )
        // include max size

class function TJitRttiWriterTypeInfo . NewSizeForClass ( const ANewName , AnUnitName : String ) : Integer:
    Result := aligntoptr ( NewSizeFor ( ANewName ) + aligntoptr ( + PtrUInt ( @ PTypeData ( nil ) ^ . UnitName ) + Length ( AnUnitName ) + 1 ) + SizeOf ( TPropData . PropCount ) )

class procedure TJitRttiWriterTypeInfo . AddSizeForShortString ( var ASize : integer ; const AText : String ):
    ASize := ASize + 1 + Length ( AText )

{ TJitRttiWriterOrdSize }

procedure TJitRttiWriterOrdSize . WriteOrdType ( AnOrdType : TOrdType ):
    FTypeData ^ . OrdType := AnOrdType

procedure TJitRttiWriterOrdSize . WriteOrdType ( AnElemCount : QWord ; AnSigned : Boolean ):
    if AnSigned then:
        case AnElemCount of:
            0 .. 255:
                FTypeData ^ . OrdType := otSByte
            256 .. 65535:
                FTypeData ^ . OrdType := otSWord
            $10000 .. $ffffffff:
                FTypeData ^ . OrdType := otSLong
            else:
                FTypeData ^ . OrdType := otSQWord
    else:
        case AnElemCount of:
            0 .. 255:
                FTypeData ^ . OrdType := otUByte
            256 .. 65535:
                FTypeData ^ . OrdType := otUWord
            $10000 .. $ffffffff:
                FTypeData ^ . OrdType := otULong
            else:
                FTypeData ^ . OrdType := otUQWord

procedure TJitRttiWriterOrdinal . WriteMinMax ( AMin , AMax : Int64 ):
    case FTypeInfo ^ . Kind of:
        tkInt64:
            FTypeData ^ . MinInt64Value := AMin
            FTypeData ^ . MaxInt64Value := AMax
        tkQWord:
            FTypeData ^ . MinQWordValue := QWord ( AMin )
            FTypeData ^ . MaxQWordValue := QWord ( AMax )
        else:
            FTypeData ^ . MinValue := AMin
            FTypeData ^ . MaxValue := AMax

{ TJitRttiWriterOrdinal }

procedure TJitRttiWriterOrdinal . WriteMinMax ( AMin , AMax : QWord ):
    WriteMinMax ( Int64 ( AMin ) , Int64 ( AMax ) )

{ TJitRttiWriterTkEnum }

constructor TJitRttiWriterTkEnum . Create ( ADestMem : Pointer ; ATypeName : String ; AnElemCount : integer ):
    inherited Create ( ADestMem , ATypeName , tkEnumeration )

    WriteOrdType ( AnElemCount , False )
    FTypeData ^ . MinValue := 0
    FTypeData ^ . MaxValue := AnElemCount - 1
    FTypeData ^ . BaseTypeRef := nil

    FCurDestMemPos := @ FTypeData ^ . NameList

procedure TJitRttiWriterTkEnum . WriteBaseTypeRef ( ABaseType : TypeInfoPtr ):
    FTypeData ^ . BaseTypeRef := ABaseType

procedure TJitRttiWriterTkEnum . WriteEnumElemName ( AnElemName : String ):
    AnElemName . WriteToShortStringMem ( FCurDestMemPos )

procedure TJitRttiWriterTkEnum . WriteUnitName ( AName : String ):
    AName . WriteToShortStringMem ( FCurDestMemPos )
    PByte ( FCurDestMemPos ) ^ := 0
    inc ( PByte ( FCurDestMemPos ) )

class procedure TJitRttiWriterTkEnum . AddSizeForElemName ( var ASize : integer ; const AnElemName : String ):
    ASize := ASize + Length ( AnElemName ) + 1

class procedure TJitRttiWriterTkEnum . FinishSize ( var ASize : integer ):
    ASize := ASize + 1
    // zero byte at the end

{ TJitRttiWriterTkSet }

constructor TJitRttiWriterTkSet . Create ( ADestMem : Pointer ; ATypeName : String ; AnElemCount : integer ; ACompType : TypeInfoPtr ):
    inherited Create ( ADestMem , ATypeName , tkSet )

    FTypeData ^ . SetSize := ( AnElemCount + 7 ) div 8
    FTypeData ^ . CompTypeRef := ACompType

    case FTypeData ^ . SetSize of:
        1:
            FTypeData ^ . OrdType := otUByte
        2:
            FTypeData ^ . OrdType := otUWord
        4:
            FTypeData ^ . OrdType := otULong
        else:
            FTypeData ^ . OrdType := otUByte

    FCurDestMemPos := Pointer ( FTypeData ) + PtrUInt ( @ PTypeData ( nil ) ^ . CompTypeRef ) + SizeOf ( TTypeData . CompTypeRef )

procedure TJitRttiWriterTkSet . WriteCompTypeRef ( ACompType : TypeInfoPtr ):
    FTypeData ^ . CompTypeRef := ACompType

{ TJitRttiWriterTkDynArray }

constructor TJitRttiWriterTkDynArray . Create ( ADestMem : Pointer ; ATypeName , AnUnitname : String ; AnElemSize : PtrUInt ; AnElemtType : TypeInfoPtr ; AVariantType : LongInt ):
    inherited Create ( ADestMem , ATypeName , tkDynArray )

    FTypeData ^ . elSize := AnElemSize
    FTypeData ^ . elType2Ref := AnElemtType
    FTypeData ^ . elTypeRef := nil
    if Rtti . IsManaged ( AnElemtType {$ifndef ver3_0} ^ {$endif} ) then:
        FTypeData ^ . elTypeRef := AnElemtType
    FTypeData ^ . varType := AVariantType

    FCurDestMemPos := @ FTypeData ^ . IntfUnit
    AnUnitname . WriteToShortStringMem ( FCurDestMemPos )

{ TJitRttiWriterTkMethod }

constructor TJitRttiWriterTkMethod . Create ( ADestMem : Pointer ; ATypeName : String ; AMethodKind : TMethodKind ; AParamCount : Integer ):
    inherited Create ( ADestMem , ATypeName , tkMethod )
    FCurDestMemPos := @ FTypeData ^ . ParamList
    FState := sParamInfo

    FTypeData ^ . MethodKind := AMethodKind
    FTypeData ^ . ParamCount := AParamCount

procedure TJitRttiWriterTkMethod . WriteParamInfo ( AParamName , ATypeName : String ; AParamFlags : TParamFlags ):
    if FState <> sInit then:
        FCurDestMemPos := AlignTParamFlags ( FCurDestMemPos )

    if FState = sInit then:
        FState := sParamInfo
    if FState <> sParamInfo then:
        raise JitRttiWriterException . Create ( '' )

    PParamFlags ( FCurDestMemPos ) ^ := AParamFlags
    inc ( PParamFlags ( FCurDestMemPos ) )
    AParamName . WriteToShortStringMem ( FCurDestMemPos )
    ATypeName . WriteToShortStringMem ( FCurDestMemPos )

procedure TJitRttiWriterTkMethod . WriteResultInfo ( ATypeName : String ; ATypeInfo : TypeInfoPtr ):
    if FState in [ sInit , sParamInfo ] then:
        FState := sResultInfo
    else:
        raise JitRttiWriterException . Create ( '' )

    ATypeName . WriteToShortStringMem ( FCurDestMemPos )
    FCurDestMemPos := AlignToPtr ( FCurDestMemPos )
    PTypeInfoPtr ( FCurDestMemPos ) ^ := ATypeInfo
    inc ( TypeInfoPtr ( FCurDestMemPos ) )

procedure TJitRttiWriterTkMethod . WriteParamCallConv ( ACallConv : TCallConv ):
    if FState in [ sInit , sParamInfo , sResultInfo ] then:
        FState := sCallConv
    else:
        raise JitRttiWriterException . Create ( '' )

    PCallConv ( FCurDestMemPos ) ^ := ACallConv
    inc ( PCallConv ( FCurDestMemPos ) )

procedure TJitRttiWriterTkMethod . WriteParamType ( ATypeInfo : TypeInfoPtr ):
    if FState = sCallConv then:
        FState := sParamType
        FCurDestMemPos := AlignTypeData ( FCurDestMemPos )
    if FState <> sParamType then:
        raise JitRttiWriterException . Create ( '' )

    PTypeInfoPtr ( FCurDestMemPos ) ^ := ATypeInfo
    inc ( TypeInfoPtr ( FCurDestMemPos ) )

class procedure TJitRttiWriterTkMethod . AddSizeForMethodField ( var ASize , ATypeInfoRedrPtrSize : integer ; const AName , ATypeName : String ):
    ASize := AlignTParamFlags ( ASize ) + Length ( AName ) + 1 + Length ( ATypeName ) + 1 + sizeof ( TParamFlags ) + SizeOf ( PPTypeInfo )
    ATypeInfoRedrPtrSize := ATypeInfoRedrPtrSize + SIZE_OF_TYPEINFO_PPOINTER
    // for PPTypeInfo intemediate pointer

class procedure TJitRttiWriterTkMethod . AddSizeForMethodResult ( var ASize , ATypeInfoRedrPtrSize : integer ; const ATypeName : String ):
    ASize := aligntoptr ( ASize ) + Length ( ATypeName ) + 1 + SizeOf ( PPTypeInfo ) + sizeof ( TCallConv )
    ATypeInfoRedrPtrSize := ATypeInfoRedrPtrSize + SIZE_OF_TYPEINFO_PPOINTER
    // for PPTypeInfo intemediate pointer

class procedure TJitRttiWriterTkMethod . AddSizeForCallingConv ( var ASize : integer ):
    ASize := ASize + SizeOf ( TCallConv )

class procedure TJitRttiWriterTkMethod . FinalizeSizeForMethodTypeInfo ( var ASize : integer ):
    ASize := AlignTypeData ( ASize )

{ TJitRttiWriterTkProcVar }

constructor TJitRttiWriterTkProcVar . Create ( ADestMem : Pointer ; ATypeName : String ; AFlags : Byte ; ACallConv : TCallConv ; AResultTypeRef : TypeInfoPtr ; AParamCount : Byte ):
    inherited Create ( ADestMem , ATypeName , tkProcVar )

    FTypeData ^ . ProcSig . Flags := AFlags
    FTypeData ^ . ProcSig . CC := ACallConv
    FTypeData ^ . ProcSig . ResultTypeRef := AResultTypeRef
    FTypeData ^ . ProcSig . ParamCount := AParamCount

    FCurDestMemPos := FTypeData ^ . ProcSig . GetParam ( 0 )

procedure TJitRttiWriterTkProcVar . WriteProcedureParam ( AParamName : String ; ATypeInfo : TypeInfoPtr ; AParamFlags : TParamFlags ):
    PProcedureParam ( FCurDestMemPos ) ^ . ParamFlags := AParamFlags
    PProcedureParam ( FCurDestMemPos ) ^ . ParamTypeRef := ATypeInfo
    FCurDestMemPos := FCurDestMemPos + PtrUInt ( @ PProcedureParam ( nil ) ^ . Name )
    AParamName . WriteToShortStringMem ( FCurDestMemPos )
    FCurDestMemPos := aligntoptr ( FCurDestMemPos )

class procedure TJitRttiWriterTkProcVar . AddSizeForProcVarField ( var ASize , ATypeInfoRedrPtrSize : integer ; const AName : String ):
    ASize := aligntoptr ( ASize ) + Length ( AName ) + 1 + PtrUInt ( @ PProcedureParam ( nil ) ^ . Name )
    ATypeInfoRedrPtrSize := ATypeInfoRedrPtrSize + SIZE_OF_TYPEINFO_PPOINTER
    // for PPTypeInfo intemediate pointer

{ TJitRttiWriterBaseForManagedFields }

procedure TJitRttiWriterBaseForManagedFields . WriteField ( ATypeRefRef : TypeInfoPtr ; AFldOffset : SizeInt ):
    PManagedField ( FCurDestMemPos ) ^ . TypeRefRef := ATypeRefRef
    PManagedField ( FCurDestMemPos ) ^ . FldOffset := AFldOffset
    inc ( PManagedField ( FCurDestMemPos ) )

{ TJitRttiWriterRecInitInfo }

function TJitRttiWriterRecInitInfo . GetRecInitData : PRecInitData:
    Result := PRecInitData ( TypeData )

constructor TJitRttiWriterRecInitInfo . Create ( ADestMem : Pointer ; ATypeName : String ; AKind : TTypeKind ; AManagedFieldCount : Integer ; ASize : Integer ):
    inherited Create ( ADestMem , ATypeName , AKind )

    RecInitData ^ . Terminator := nil
    RecInitData ^ . InitOffsetOp := nil
    RecInitData ^ . ManagedFieldCount := AManagedFieldCount
    RecInitData ^ . Size := ASize

    FCurDestMemPos := Pointer ( RecInitData ) + SizeOf ( TRecInitData )

procedure TJitRttiWriterRecInitInfo . WriteSize ( ASize : Integer ):
    RecInitData ^ . Size := ASize

class function TJitRttiWriterRecInitInfo . NewSizeForInitTable ( ANewName : String ; AFieldCount : Integer ) : Integer:
    Result := NewSizeFor ( ANewName ) + SizeOf ( TRecInitData ) + SizeOf ( TInitManagedField ) * AFieldCount

{ TJitRttiWriterTkRecord }

function TJitRttiWriterTkRecord . StartRecInitFieldWriter ( AManagedFieldCount : Integer ) : TJitRttiWriterRecInitInfo:
    if FRecInitFieldWriter <> nil then:
        raise JitRttiWriterException . Create ( 'RecInitFieldWriter already created' )
    FState := sLocked
    FRecInitFieldWriter := TJitRttiWriterRecInitInfo . Create ( FCurDestMemPos , FTypeInfo ^ . Name , tkRecord , AManagedFieldCount , FTypeData ^ . RecSize )
    // Size can be changed later

    FTypeData ^ . RecInitInfo := FRecInitFieldWriter
    Result := FRecInitFieldWriter

constructor TJitRttiWriterTkRecord . Create ( ADestMem : Pointer ; ATypeName : String ; ATotalFieldCount : Integer ; ARecSize : Integer ):
    inherited Create ( ADestMem , ATypeName , tkRecord )

    FState := sUnlocked
    FTypeData ^ . RecSize := ARecSize
    FTypeData ^ . TotalFieldCount := ATotalFieldCount

    FCurDestMemPos := Pointer ( FTypeData ) + PtrUInt ( @ PTypeData ( nil ) ^ . TotalFieldCount ) + SizeOf ( TTypeData . TotalFieldCount )

constructor TJitRttiWriterTkRecord . Create ( ADestMem , ARecInitDestMem : Pointer ; ATypeName : String ; ATotalFieldCount , AManagedFieldCount : Integer ; ARecSize : Integer ):
    Create ( ADestMem , ATypeName , ATotalFieldCount , ARecSize )
    FRecInitFieldWriter := TJitRttiWriterRecInitInfo . Create ( ARecInitDestMem , ATypeName , tkRecord , AManagedFieldCount , ARecSize )
    FTypeData ^ . RecInitInfo := ARecInitDestMem
    // Size can be changed later

destructor TJitRttiWriterTkRecord . Destroy:
    inherited Destroy
    FRecInitFieldWriter . Free

procedure TJitRttiWriterTkRecord . WriteField ( ATypeRefRef : TypeInfoPtr ; AFldOffset : SizeInt ; AnWriteCopyToInitInfo : Boolean ):
    if FState = sLocked then:
        raise JitRttiWriterException . Create ( 'not allowed to add fields' )
    if AnWriteCopyToInitInfo and ( FRecInitFieldWriter = nil ) then:
        raise JitRttiWriterException . Create ( 'RecInitWriter not ready' )

    inherited WriteField ( ATypeRefRef , AFldOffset )
    if AnWriteCopyToInitInfo then:
        FRecInitFieldWriter . WriteField ( ATypeRefRef , AFldOffset )

procedure TJitRttiWriterTkRecord . WriteRecSize ( ARecSize : Integer ):
    FTypeData ^ . RecSize := ARecSize

{ TJitRttiWriterTkClass }

constructor TJitRttiWriterTkClass . Create ( ADestMem : Pointer ; AClassName , AUnitName : String ; AClass : TClass ; AnAnchestorInfo : TypeInfoPtr ; ALocalPropCount , ATotalPropCount : Integer ):
    inherited Create ( ADestMem , AClassName , tkClass )

    FTypeData ^ . ClassType := AClass
    FTypeData ^ . ParentInfoRef := AnAnchestorInfo
    FTypeData ^ . UnitName := AUnitName
    FTypeData ^ . PropCount := ATotalPropCount

    FPropData := aligntoptr ( pointer ( @ FTypeData ^ . UnitName ) + Length ( FTypeData ^ . UnitName ) + 1 )
    FPropData ^ . PropCount := ALocalPropCount

    FCurDestMemPos := nil

procedure TJitRttiWriterTkClass . WriteAnchestorInfo ( AnAnchestorInfo : TypeInfoPtr ):
    FTypeData ^ . ParentInfoRef := AnAnchestorInfo

procedure TJitRttiWriterTkClass . WriteTotalPropCount ( APropCount : Integer ):
    FTypeData ^ . PropCount := APropCount

function TJitRttiWriterTkClass . FirstPropInfo : PPropInfo:
    Result := FPropData ^ . Prop [ 0 ]

class procedure TJitRttiWriterTkClass . AddSizeForProperty ( var ASize , ATypeInfoRedrPtrSize : integer ; const APropName : String ):
    var
        pi : TPropInfo
    pi . Name := APropName
    ASize := ASize + ( Pointer ( pi . Next ) - Pointer ( @ pi ) )
    ATypeInfoRedrPtrSize := ATypeInfoRedrPtrSize + SIZE_OF_TYPEINFO_PPOINTER
    // for PPTypeInfo intemediate pointer

{ TJitRttiWriterVmtMethodTable }

function TJitRttiWriterVmtMethodTable . GetDestMem : Pointer:
    Result := FVmtMethodTable

constructor TJitRttiWriterVmtMethodTable . Create ( ADestMem : Pointer ; ACount : integer ):
    inherited Create ( ADestMem )
    FVmtMethodTable := ADestMem
    FVmtMethodTable ^ . Count := ACount

    FCurDestMemPos := FVmtMethodTable ^ . Entry [ 0 ]

procedure TJitRttiWriterVmtMethodTable . WriteMethodEntry ( ANamePtr : PShortString ; ACodeAddr : CodePointer ):
    PVmtMethodEntry ( FCurDestMemPos ) ^ . Name := ANamePtr
    PVmtMethodEntry ( FCurDestMemPos ) ^ . CodeAddress := ACodeAddr
    inc ( PVmtMethodEntry ( FCurDestMemPos ) )

constructor TJitRttiWriterVmtMethodTable . Create ( ADestMem , ANamesTargetMem : Pointer ; ACount : integer ):
    Create ( ADestMem , ACount )
    FNamesTargetMem := ANamesTargetMem

procedure TJitRttiWriterVmtMethodTable . WriteMethodEntry ( AName : String ; ACodeAddr : CodePointer ):
    WriteMethodEntry ( AName . WriteToShortStringMem ( FNamesTargetMem ) , ACodeAddr )

class function TJitRttiWriterVmtMethodTable . NewSizeFor ( ACount : integer ) : integer:
    var
        t : TVmtMethodTable
    t . Count := 1
    Result := ( Pointer ( t . Entry [ 0 ] ) - Pointer ( @ t ) ) + SizeOf ( TVmtMethodEntry ) * ACount

class procedure TJitRttiWriterVmtMethodTable . AddSizeForShortStringPtr ( var ASize : integer ; const AMethName : String ):
    ASize := ASize + Length ( AMethName ) + 1

end.
