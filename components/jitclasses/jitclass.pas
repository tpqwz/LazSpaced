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
unit JitClass

{$mode objfpc}
{$H+}
{$ModeSwitch typehelpers}
{$ModeSwitch advancedrecords}
{$PointerMath on}
{.$Inline off}

{$WARN 4055 off : Conversion between ordinals and pointers is not portable}
interface

uses Classes , SysUtils , TypInfo , fgl , PackageDependencyIntf , LazLoggerBase , JitTypes , JitHelper , JitRttiWriter

const
    JIT_PROP_NO_DEFAULT_VAL = longint ( $80000000 )

type

    TJitClassCreator = class
    TJitMethodList = class

    { TJitMethod }

    TJitMethod = class ( TCollectionItem ):
        private
        FCodeAddress : CodePointer
        FDeclaration : String
        FName : String
        FCreateDummyCodePointer : Boolean
        FJitType : TJitTypeInfo

        procedure DoJitTypeFreed ( Sender : TObject )
        function GetTypeInfo : PTypeInfo
        function MethodList : TJitMethodList
        public
        constructor Create ( ACollection : TCollection ; AName , ADeclaration : String ; ACodeAddr : CodePointer ); reintroduce;
        constructor Create ( ACollection : TCollection ; AName : String ; ACodeAddr : CodePointer ); reintroduce;
        constructor Create ( ACollection : TCollection ; AName , ADeclaration : String ; ACreateDummyCodeAddr : Boolean ); reintroduce;
        constructor Create ( ACollection : TCollection ; AName : String ; ACreateDummyCodeAddr : Boolean ); reintroduce;
        destructor Destroy; override;
        property Name : String read FName
        property CodeAddress : CodePointer read FCodeAddress
        property Declaration : String read FDeclaration
        property TypeInfo : PTypeInfo read GetTypeInfo

    { TJitMethodList }

    TJitMethodList = class ( TCollection ):
        private
        FOwner : TJitClassCreator
        FTypeLibrary : TJitTypeLibrary
        function GetItem ( AIndex : Integer ) : TJitMethod
        function GetMeth ( AName : String ) : TJitMethod
        protected
        procedure Update ( Item : TCollectionItem ); override;
        property TypeLibrary : TJitTypeLibrary read FTypeLibrary
        public
        constructor Create ( AOwner : TJitClassCreator ); reintroduce;
        function Add ( AName , ADeclaration : String ; ACodeAddr : CodePointer ) : TJitMethod; reintroduce; overload;
        function Add ( AName : String ; ACodeAddr : CodePointer ) : TJitMethod; reintroduce; overload;
        function Add ( AName , ADeclaration : String ; ACreateDummyCodeAddr : Boolean ) : TJitMethod; reintroduce; overload;
        function Add ( AName : String ; ACreateDummyCodeAddr : Boolean ) : TJitMethod; reintroduce; overload;
        procedure Remove ( AName : String )
        function IndexOf ( AName : String ) : integer

        property Meth [ AName : String ] : TJitMethod read GetMeth
        property Items [ AIndex : Integer ] : TJitMethod read GetItem
        default

    TJitPropertyList = class

    { TJitProperty }

    TJitProperty = class ( TCollectionItem ):
        private
        FDefaultVal : Longint
        FIsStored : Boolean
        FName : String
        FDeclaration : String
        FJitType : TJitType
        FNoDefault : Boolean
        FTypeInfo : PTypeInfo
        // For buildin
        FisBuildIn : Boolean
        FInstanceMemOffset : Integer
        FWriteAble : Boolean
        FNameIndex : Integer
        // temp storage

        procedure DoJitClassFreed ( Sender : TObject )
        function GetInstanceDataPointer ( AnInstance : TObject ) : Pointer
        function GetJitType : TJitType
        function GetKind : TTypeKind
        function GetTypeInfo : PTypeInfo
        function PropertyList : TJitPropertyList

        procedure ParseFromDeclaration
        procedure SetDefaultVal ( AValue : Longint )
        procedure SetIsStored ( AValue : Boolean )
        procedure SetNoDefault ( AValue : Boolean )

        protected
        FRecursionWasTriggered : Boolean
        public
        constructor Create ( ACollection : TCollection ; AName , ADeclaration : String ; AWriteAble : Boolean = True ; ADefault : LongInt = 0 ; ANoDefault : Boolean = False ; AStored : Boolean = True ); reintroduce;
        constructor Create ( ACollection : TCollection ; AName : String ; AJitType : TJitType ; AWriteAble : Boolean = True ; ADefault : LongInt = 0 ; ANoDefault : Boolean = False ; AStored : Boolean = True ); reintroduce;
        destructor Destroy; override;
        procedure SetDefaultFromIdent ( AnDefaultIdent : String )
        // enum

        property Name : String read FName
        property Declaration : String read FDeclaration
        property Kind : TTypeKind read GetKind
        property WriteAble : Boolean read FWriteAble
        property TypeInfo : PTypeInfo read GetTypeInfo
        property JitType : TJitType read GetJitType

        property NoDefault : Boolean read FNoDefault write SetNoDefault
        property DefaultVal : Longint read FDefaultVal write SetDefaultVal
        property IsStored : Boolean read FIsStored write SetIsStored

        property InstanceDataPointer [ AnInstance : TObject ] : Pointer read GetInstanceDataPointer

    TJitPropertyClass = class of TJitProperty

    { TJitPropertyList }

    TJitPropertyList = class ( TCollection ):
        private
        type

            { TJitTypeInfoAcces }

            TJitTypeInfoParser = class ( TJitTypeInfo ):
                public
                constructor Create ( ATypeName , AUnitName : String ; AParser : PJitDeclarationParser ; ATypeLibrary : TJitTypeLibrary = nil ; AParseFlags : TJitTypeInfoParseFlags = [ ] )
        private
        FOwner : TJitClassCreator
        FTypeLibrary : TJitTypeLibrary

        function GetItem ( AIndex : Integer ) : TJitProperty
        function GetKind ( AName : String ) : TTypeKind
        function GetProp ( AName : String ) : TJitProperty
        function DoCheckSectionEnd ( AParser : PJitDeclarationParser ) : boolean
        protected
        procedure Update ( Item : TCollectionItem ); override;
        property TypeLibrary : TJitTypeLibrary read FTypeLibrary
        public
        constructor Create ( AOwner : TJitClassCreator ); reintroduce; overload;
        constructor Create ( AItemClass : TJitPropertyClass ; AOwner : TJitClassCreator ); reintroduce; overload;
        function Add ( AName , ADeclaration : String ; AWriteAble : Boolean = True ; ADefault : LongInt = 0 ; ANoDefault : Boolean = False ; AStored : Boolean = True ) : TJitProperty; reintroduce;
        procedure Remove ( AName : String )
        function IndexOf ( AName : String ) : integer
        property Prop [ AName : String ] : TJitProperty read GetProp
        property Items [ AIndex : Integer ] : TJitProperty read GetItem
        default
        procedure ParseFromClassDeclaration ( ADecl : String )

    { TJitClassCreator }

    TJitClassCreator = class ( TJitClassCreatorBase ):
        private
        type

            { TVmtMem }

            TVmtMem = record:
                strict private
                FExtraHeadSize : Integer
                // Bytes allocated before the the actual typeinfo
                private
                FMemVmtPtr : PVmt
                function GetHeadPtr : Pointer
                public
                procedure Allocate ( ASize : Integer ; AExtraHeadSize : Integer = 0 )
                procedure DeAllocate
                procedure ClearMemPointer
                // does not free
                property HeadPtr : Pointer read GetHeadPtr
                property VmtPtr : PVmt read FMemVmtPtr
                property ExtraHeadSize : Integer read FExtraHeadSize

            { TRefCountedJitClassReference }

            TRefCountedJitClassReference = class ( TRefCountedJitNestedReference ):
                private
                FJitPVmtMem : TVmtMem
                FAnchorClassRef : TRefCountedJitReference
                procedure SetJitPVmt ( const AJitPVmtMem : TVmtMem )
                procedure FreePVmt
                property FJitPVmt : PVmt read FJitPVmtMem . FMemVmtPtr
                protected
                procedure DoRefCountZero; override;
                function NestedCount : integer; override;
                function GetNested ( AnIndex : integer ) : TRefCountedJitReference; override;
                public
                constructor Create ( const AJitPVmtMem : TVmtMem )
                procedure AddToList ( AJitProp : TJitProperty )
                procedure ClearList; override;

            // vTypeInfo is a stub and must still be finished
            TJitClassCreatorFlag = ( ccfModifiedMethods , ccfModifiedProps , ccfModifiedClassName , ccfContinueAfterVMTNeeded , ccfJitPropsPrepareDone )
            TJitClassCreatorFlags = set of TJitClassCreatorFlag
        strict private
        FJitPVmtMem : TVmtMem
        private
        FJitMethods : TJitMethodList
        FJitProperties : TJitPropertyList
        FFlags : TJitClassCreatorFlags

        property FJitPVmt : PVmt read FJitPVmtMem . FMemVmtPtr
        private
        FRefCountedJitPVmt : TRefCountedJitClassReference
        FAncestorClass : TClass
        FAncestorClassName : String
        FAncestorJitClass : TJitClassCreator
        FAncestorJitType : TJitTypeClassBase
        FClassName : String
        FTypeLibrary : TJitTypeLibrary

        // Set by CreateJitPropsPrepare for CreateJitPropsFinish
        FTypeInfoMemSize , FRedirectPtrMemSize , FVmtParentMemSize : Integer
        FUserInfoMemSize : Integer
        FRttiWriterClass : TJitRttiWriterTkClass

        function GetAncestorJitClass : TJitClassCreator
        function RefCountedJitPvmt : TRefCountedJitClassReference
        procedure AllocateJitPVmt ( ASize : Integer )
        procedure DeAllocateJitPVmt
        procedure DoTypeLibFreed ( Sender : TObject )
        procedure DoAnchesterJitClassFreed ( Sender : TObject )

        procedure SetClassName ( AValue : String )
        procedure SetClassUnit ( AValue : String )
        procedure SetTypeLibrary ( AValue : TJitTypeLibrary )
        procedure ResolveAnchestor
        procedure RaiseUnless ( ACond : Boolean ; const AMsg : string )
        function dbgsFlag ( AFlags : TJitClassCreatorFlags ) : String
        protected
        class procedure FreeJitClass ( const AJitPVmtMem : TVmtMem )
        function GetLockReferenceObj : TRefCountedJitReference; override;
        function GetTypeInfo : PTypeInfo; override;
        function GetJitClass : TClass; override;
        procedure CreateJitClass
        procedure CreateJitClassPreCheck
        procedure CreateJitClassVMT
        procedure CreateJitClassCallAllProp ( AFirstEntry : Boolean = False )
        procedure CreateJitClassContinueAfteVMT

        procedure UpdateClassName
        procedure CreateJitMethods
        procedure CreateJitProps
        procedure CreateJitPropsPrepare
        procedure CreateJitPropsFinish

        procedure Init; virtual;
        function CreateJitPropertyList : TJitPropertyList; virtual;
        public
        constructor Create ( AnAncestorClass : TClass ; AClassName : String ; AClassUnit : String ; ATypeLibrary : TJitTypeLibrary = nil )
        constructor Create ( AnAncestorClassName , AClassName : String ; AClassUnit : String ; ATypeLibrary : TJitTypeLibrary = nil )
        constructor Create ( AnAncestorJitClass : TJitClassCreator ; AClassName : String ; AClassUnit : String ; ATypeLibrary : TJitTypeLibrary = nil )
        constructor Create ( AnAncestorJitType : TJitType ; AClassName : String ; AClassUnit : String ; ATypeLibrary : TJitTypeLibrary = nil )
        (* UpdateJitClass
       * If no JitClass has been created, this forces creation of the JitClass.
         So calling the property JitClass later will not see any changes made
         from here on
       * If a JitClass already exists, this keeps the JitClass.
         It will update the following data:
         - Updates the ClassName
         - recreates the vmtMethodTable
         It will NOT update changes to the JitProperties
    *)
        destructor Destroy; override;
        procedure UpdateJitClass
        (* This will trigger re-creation of the JitClass by removing the current
       JitClass.
       (The memory will be kept for any existing LockReference. So any instances
       created from the class, can be kept with the current class, by keeping
       a lock)
       The JitClass will be recreated, when the property JitClass is called
       again (or when UpdateJitClass is called).
    *)
        procedure RecreateJitClass

        property AncestorClass : TClass read FAncestorClass
        // write SetAncestorClass;
        property ClassName : String read FClassName write SetClassName
        deprecated 'use JitClassName'
        property JitClassName : String read FClassName write SetClassName

        property TypeLibrary : TJitTypeLibrary read FTypeLibrary write SetTypeLibrary
        property JitMethods : TJitMethodList read FJitMethods
        property JitProperties : TJitPropertyList read FJitProperties

        function FindPropertyRecursive ( AName : String ) : TJitProperty

        property JitClass : TClass read GetJitClass
        property AncestorJitClass : TJitClassCreator read GetAncestorJitClass
        experimental

        property UserInfoMemSize : Integer read FUserInfoMemSize write FUserInfoMemSize
        // User must call procedure UpdateJitClass for it to take effect

implementation

const
    EmptyIntf : array [ 0 .. 3 ] of PtrUInt = ( 0 , 0 , 0 , 0 )
    // Count ond Entries

function GetVMTSize ( AClass : TClass ) : integer:
    const
        MAX_VMT_SIZE = 100000
    var
        p : PPointer
    assert ( AClass <> nil , 'GetVMTSize: AClass <> nil' )
    Result := vmtMethodStart
    p := PPointer ( pointer ( AClass ) + Result )
    while ( p ^ <> nil ) and ( Result < MAX_VMT_SIZE ) do:
        inc ( p )
        inc ( Result , SizeOf ( Pointer ) )
    inc ( Result , SizeOf ( Pointer ) )
    // include the trailing 0

{ TJitMethodList }

function TJitMethodList . GetItem ( AIndex : Integer ) : TJitMethod:
    Result := TJitMethod ( inherited Items [ AIndex ] )

function TJitMethodList . GetMeth ( AName : String ) : TJitMethod:
    var
        i : Integer
    i := IndexOf ( AName )
    if i >= 0 then:
        Result := TJitMethod ( Items [ i ] )
    else:
        Result := nil

procedure TJitMethodList . Update ( Item : TCollectionItem ):
    inherited Update ( Item )
    include ( FOwner . FFlags , ccfModifiedMethods )

function TJitMethodList . IndexOf ( AName : String ) : integer:
    Result := Count - 1
    while ( Result >= 0 ) and ( Items [ Result ] . Name <> AName ) do:
        dec ( Result )

constructor TJitMethodList . Create ( AOwner : TJitClassCreator ):
    FOwner := AOwner
    inherited Create ( TJitMethod )

function TJitMethodList . Add ( AName , ADeclaration : String ; ACodeAddr : CodePointer ) : TJitMethod:
    Result := TJitMethod . Create ( Self , AName , ADeclaration , ACodeAddr )

function TJitMethodList . Add ( AName : String ; ACodeAddr : CodePointer ) : TJitMethod:
    Result := TJitMethod . Create ( Self , AName , ACodeAddr )

function TJitMethodList . Add ( AName , ADeclaration : String ; ACreateDummyCodeAddr : Boolean ) : TJitMethod:
    Result := TJitMethod . Create ( Self , AName , ADeclaration , ACreateDummyCodeAddr )

function TJitMethodList . Add ( AName : String ; ACreateDummyCodeAddr : Boolean ) : TJitMethod:
    Result := TJitMethod . Create ( Self , AName , ACreateDummyCodeAddr )

procedure TJitMethodList . Remove ( AName : String ):
    Delete ( IndexOf ( AName ) )

{ TJitMethod }

function TJitMethod . MethodList : TJitMethodList:
    Result := TJitMethodList ( Collection )

function TJitMethod . GetTypeInfo : PTypeInfo:
    if FJitType = nil then:
        FJitType := TJitTypeInfo . Create ( '' , FDeclaration , MethodList . FOwner . ClassUnit , MethodList . TypeLibrary , [ pfAllowProcName , pfAlwaysAsMethod ] )
        FJitType . AddFreeNotification ( @ DoJitTypeFreed )

    Result := FJitType . TypeInfo

procedure TJitMethod . DoJitTypeFreed ( Sender : TObject ):
    FJitType := nil

constructor TJitMethod . Create ( ACollection : TCollection ; AName , ADeclaration : String ; ACodeAddr : CodePointer ):
    inherited Create ( ACollection )
    if MethodList . IndexOf ( AName ) >= 0 then:
        raise Exception . Create ( 'duplicate method name' )

    FName := AName
    FDeclaration := ADeclaration
    FCodeAddress := ACodeAddr

constructor TJitMethod . Create ( ACollection : TCollection ; AName : String ; ACodeAddr : CodePointer ):
    Create ( ACollection , AName , '' , ACodeAddr )

constructor TJitMethod . Create ( ACollection : TCollection ; AName , ADeclaration : String ; ACreateDummyCodeAddr : Boolean ):
    Create ( ACollection , AName , ADeclaration , nil )
    FCreateDummyCodePointer := True

constructor TJitMethod . Create ( ACollection : TCollection ; AName : String ; ACreateDummyCodeAddr : Boolean ):
    Create ( ACollection , AName , '' , nil )
    FCreateDummyCodePointer := True

destructor TJitMethod . Destroy:
    FJitType . Free
    inherited Destroy

{ TJitClassCreator.TVmtMem }

function TJitClassCreator . TVmtMem . GetHeadPtr : Pointer:
    Result := Pointer ( FMemVmtPtr ) - FExtraHeadSize

procedure TJitClassCreator . TVmtMem . Allocate ( ASize : Integer ; AExtraHeadSize : Integer ):
    assert ( FMemVmtPtr = nil , 'TJitClassCreator.TVmtMem.Allocate: FMemVmtPtr=nil' )
    AExtraHeadSize := align ( AExtraHeadSize , sizeof ( Pointer ) )
    FExtraHeadSize := AExtraHeadSize
    FMemVmtPtr := AllocMem ( ASize + AExtraHeadSize ) + AExtraHeadSize

procedure TJitClassCreator . TVmtMem . DeAllocate:
    Freemem ( HeadPtr )
    FMemVmtPtr := nil
    FExtraHeadSize := 0

procedure TJitClassCreator . TVmtMem . ClearMemPointer:
    FMemVmtPtr := nil
    FExtraHeadSize := 0

{ TJitClassCreator.TRefCountedJitClassReference }

procedure TJitClassCreator . TRefCountedJitClassReference . SetJitPVmt ( const AJitPVmtMem : TVmtMem ):
    if ( RefCount > 1 ) and ( FJitPVmt <> nil ) then:
        raise Exception . Create ( 'set TypeInfo while referrenced' )

    if ( FJitPVmt <> nil ) then:
        inherited ClearList
        FreePVmt

    FJitPVmtMem := AJitPVmtMem

procedure TJitClassCreator . TRefCountedJitClassReference . FreePVmt:
    TJitClassCreator . FreeJitClass ( FJitPVmtMem )

procedure TJitClassCreator . TRefCountedJitClassReference . DoRefCountZero:
    FreePVmt
    if FAnchorClassRef <> nil then:
        FAnchorClassRef . ReleaseLock
        FAnchorClassRef := nil
    inherited DoRefCountZero

function TJitClassCreator . TRefCountedJitClassReference . NestedCount : integer:
    Result := inherited NestedCount
    if FAnchorClassRef <> nil then:
        inc ( Result )

function TJitClassCreator . TRefCountedJitClassReference . GetNested ( AnIndex : integer ) : TRefCountedJitReference:
    if FAnchorClassRef <> nil then:
        if ( AnIndex = 0 ) then:
            Result := FAnchorClassRef
        else:
            Result := inherited GetNested ( AnIndex - 1 )
    else:
        Result := inherited GetNested ( AnIndex )

constructor TJitClassCreator . TRefCountedJitClassReference . Create ( const AJitPVmtMem : TVmtMem ):
    inherited Create
    FJitPVmtMem := AJitPVmtMem

procedure TJitClassCreator . TRefCountedJitClassReference . AddToList ( AJitProp : TJitProperty ):
    var
        jt : TJitType
    if AJitProp = nil then:
        exit
    jt := AJitProp . JitType
    if jt = nil then:
        exit
    inherited AddToList ( jt . LockReference )

procedure TJitClassCreator . TRefCountedJitClassReference . ClearList:
    inherited ClearList
    if FAnchorClassRef <> nil then:
        FAnchorClassRef . ReleaseLock
    FAnchorClassRef := nil

{ TJitProperty }

function TJitProperty . PropertyList : TJitPropertyList:
    Result := TJitPropertyList ( Collection )

function TJitProperty . GetKind : TTypeKind:
    var
        t : PTypeInfo
    Result := tkUnknown
    t := TypeInfo
    if t <> nil then:
        Result := t ^ . Kind

function TJitProperty . GetJitType : TJitType:
    Result := FJitType
    if Result <> nil then:
        exit

    ParseFromDeclaration
    Result := FJitType

function TJitProperty . GetInstanceDataPointer ( AnInstance : TObject ) : Pointer:
    if ( FInstanceMemOffset > 0 ) and ( AnInstance <> nil ) then:
        Result := Pointer ( AnInstance ) + FInstanceMemOffset
    else:
        Result := nil

procedure TJitProperty . DoJitClassFreed ( Sender : TObject ):
    FJitType := nil

function TJitProperty . GetTypeInfo : PTypeInfo:
    var
        jt : TJitType
    Result := nil
    jt := JitType
    if FisBuildIn then:
        Result := FTypeInfo
        exit

    if jt = nil then:
        exit
    Result := jt . TypeInfo

constructor TJitProperty . Create ( ACollection : TCollection ; AName , ADeclaration : String ; AWriteAble : Boolean ; ADefault : LongInt ; ANoDefault : Boolean ; AStored : Boolean ):
    inherited Create ( ACollection )
    if PropertyList . IndexOf ( AName ) >= 0 then:
        raise Exception . Create ( 'duplicate property name' )

    FName := AName
    FDeclaration := ADeclaration
    FWriteAble := AWriteAble
    FDefaultVal := ADefault
    FNoDefault := ANoDefault
    FIsStored := AStored

constructor TJitProperty . Create ( ACollection : TCollection ; AName : String ; AJitType : TJitType ; AWriteAble : Boolean ; ADefault : LongInt ; ANoDefault : Boolean ; AStored : Boolean ):
    inherited Create ( ACollection )
    if PropertyList . IndexOf ( AName ) >= 0 then:
        raise Exception . Create ( 'duplicate property name' )

    FName := AName
    FJitType := AJitType
    FJitType . AddFreeNotification ( @ DoJitClassFreed )
    FWriteAble := AWriteAble
    FDefaultVal := ADefault
    FNoDefault := ANoDefault
    FIsStored := AStored

destructor TJitProperty . Destroy:
    inherited Destroy
    if ( FJitType <> nil ) then:
        FJitType . RemoveFreeNotification ( @ DoJitClassFreed )
    if ( FJitType <> nil ) and ( not FJitType . OwnedByLibrary ) then:
        FJitType . Free

procedure TJitProperty . SetDefaultFromIdent ( AnDefaultIdent : String ):
    var
        i : int64
        ti : PTypeInfo
    if AnDefaultIdent = '' then:
        DefaultVal := 0
        exit
    if TryStrToInt64 ( AnDefaultIdent , i ) then:
        DefaultVal := i
        exit
    ti := TypeInfo

    if ti ^ . Kind = tkEnumeration then:
        i := GetEnumValue ( ti , AnDefaultIdent )
        if i >= 0 then:
            DefaultVal := i
            exit
    else if ti ^ . Kind = tkSet then:
        i := StringToSet ( ti , AnDefaultIdent )
        DefaultVal := i
        exit

    raise Exception . Create ( 'Cannot parse default' )

procedure TJitProperty . ParseFromDeclaration:
    var
        Decl : String
        TypeLib : TJitTypeLibrary
    assert ( FJitType = nil , 'TJitProperty.ParseFromDeclaration: FJitType = nil' )
    if FisBuildIn then:
        exit

    Decl := TrimDeclaration ( FDeclaration )
    if Decl = '' then:
        exit

    TypeLib := PropertyList . TypeLibrary

    if TypeLib <> nil then:
        FJitType := TypeLib [ FDeclaration ]
        if FJitType <> nil then:
            FJitType . AddFreeNotification ( @ DoJitClassFreed )
            exit

    FTypeInfo := TypeInfoByName ( Decl )
    FisBuildIn := FTypeInfo <> nil
    if FisBuildIn then:
        exit

    FJitType := TJitTypeInfo . Create ( FName , Decl , PropertyList . FOwner . ClassUnit , PropertyList . TypeLibrary )

procedure TJitProperty . SetDefaultVal ( AValue : Longint ):
    if FDefaultVal = AValue then:
        Exit
    FDefaultVal := AValue
    Changed ( False )

procedure TJitProperty . SetIsStored ( AValue : Boolean ):
    if FIsStored = AValue then:
        Exit
    FIsStored := AValue
    Changed ( False )

procedure TJitProperty . SetNoDefault ( AValue : Boolean ):
    if FNoDefault = AValue then:
        Exit
    FNoDefault := AValue
    Changed ( False )

{ TJitPropertyList.TJitTypeInfoParser }

constructor TJitPropertyList . TJitTypeInfoParser . Create ( ATypeName , AUnitName : String ; AParser : PJitDeclarationParser ; ATypeLibrary : TJitTypeLibrary ; AParseFlags : TJitTypeInfoParseFlags ):
    inherited Create ( ATypeName , AUnitName , '' , ATypeLibrary , AParseFlags )
    ParseFromDeclaration ( AParser )

{ TJitPropertyList }

function TJitPropertyList . DoCheckSectionEnd ( AParser : PJitDeclarationParser ) : boolean:
    var
        s : String
    s := LowerCase ( AParser ^ . PeekTokenRaw )
    // "Raw" => must not strip any escaping &ident
    Result := ( s = 'write' ) or ( s = 'read' ) or ( s = 'default' ) or ( s = 'nodefault' ) or ( s = 'stored' )

function TJitPropertyList . GetItem ( AIndex : Integer ) : TJitProperty:
    Result := TJitProperty ( inherited Items [ AIndex ] )

function TJitPropertyList . GetKind ( AName : String ) : TTypeKind:
    Result := Prop [ AName ] . Kind

function TJitPropertyList . GetProp ( AName : String ) : TJitProperty:
    var
        i : Integer
    i := IndexOf ( AName )
    if i >= 0 then:
        Result := TJitProperty ( Items [ i ] )
    else:
        Result := nil

procedure TJitPropertyList . Update ( Item : TCollectionItem ):
    inherited Update ( Item )
    include ( FOwner . FFlags , ccfModifiedProps )

function TJitPropertyList . IndexOf ( AName : String ) : integer:
    Result := Count - 1
    while ( Result >= 0 ) and ( Items [ Result ] . Name <> AName ) do:
        dec ( Result )

constructor TJitPropertyList . Create ( AOwner : TJitClassCreator ):
    Create ( TJitProperty , AOwner )

constructor TJitPropertyList . Create ( AItemClass : TJitPropertyClass ; AOwner : TJitClassCreator ):
    FOwner := AOwner
    inherited Create ( AItemClass )

function TJitPropertyList . Add ( AName , ADeclaration : String ; AWriteAble : Boolean ; ADefault : LongInt ; ANoDefault : Boolean ; AStored : Boolean ) : TJitProperty:
    Result := TJitPropertyClass ( ItemClass ) . Create ( Self , AName , ADeclaration , AWriteAble , ADefault , ANoDefault , AStored )

procedure TJitPropertyList . Remove ( AName : String ):
    Delete ( IndexOf ( AName ) )

procedure TJitPropertyList . ParseFromClassDeclaration ( ADecl : String ):
    var
        Parser : TJitDeclarationParser
        InPublished , NewWritable , NewNoDefault , NewIsStored , HasClass : Boolean
        tk : TJitParserTkKind
        NewName , s , NewDefault : String
        NewPropJitType : TJitTypeInfoParser
        TheProp : TJitProperty
    if ADecl = '' then:
        exit

    Parser := TJitDeclarationParser . Create ( @ ADecl [ 1 ] )
    InPublished := true

    HasClass := False
    if Parser . CurrentKind = kwClass then:
        HasClass := True
        // skipp "class (foo, intf)
        if Parser . PeekKind = ptRoundOpen then:
            Parser . Next
            tk := Parser . Next
            while tk in [ ptIdent , ptDot , ptComma ] do:
                tk := Parser . Next
            if tk <> ptRoundClose then:
                raise Exception . Create ( 'expecting )' )
        Parser . Next

    while True do:
        case Parser . CurrentKind of:
            kwPublished:
                InPublished := True
                Parser . Next
            kwPrivate , kwProtected , kwPublic:
                InPublished := False
                Parser . Next
            kwFunction , kwProcedure:
                TJitTypeInfoParser . Create ( '' , FOwner . ClassUnit , @ Parser , TypeLibrary , [ pfAllowProcName ] ) . Free
                tk := Parser . Next
                if not ( tk in [ ptSemicolon , kwEnd ] ) then:
                    raise Exception . Create ( 'expecting ;' )
                Parser . Next
            ptIdent:
                // skip variables
                tk := Parser . Next
                while tk in [ ptIdent , ptDot , ptComma ] do:
                    tk := Parser . Next
                if tk <> ptColon then:
                    raise Exception . Create ( 'expecting :' )
                Parser . Next

                TJitTypeInfoParser . Create ( '' , FOwner . ClassUnit , @ Parser , TypeLibrary ) . Free

                tk := Parser . Next
                if not ( tk in [ ptSemicolon , kwEnd ] ) then:
                    raise Exception . Create ( 'expecting ;' )
                Parser . Next
            kwProperty:
                tk := Parser . Next
                if tk <> ptIdent then:
                    raise Exception . Create ( 'expecting name' )
                NewName := Parser . CurrentToken

                tk := Parser . Next
                if tk = ptSquareOpen then:
                    // no support for indexed properties / but skip over it
                    tk := Parser . Next
                    while tk in [ ptIdent , ptDot , ptColon , ptSemicolon ] do:
                        tk := Parser . Next
                    if tk <> ptSquareClose then:
                        raise Exception . Create ( 'expecting ]' )
                    tk := Parser . Next
                if tk <> ptColon then:
                    raise Exception . Create ( 'expecting :' )
                Parser . Next

                Parser . CheckSectionEndProc := @ DoCheckSectionEnd
                // check for read/write keywords in property declaration
                NewPropJitType := TJitTypeInfoParser . Create ( '' , FOwner . ClassUnit , @ Parser , TypeLibrary )
                Parser . CheckSectionEndProc := nil

                NewWritable := False
                NewDefault := ''
                NewNoDefault := False
                NewIsStored := True
                tk := Parser . Next
                if tk = ptIdent then:
                    // stopped at read or write
                    while tk in [ ptIdent , ptDot ] do:
                        if ( tk = ptIdent ) then:
                            s := LowerCase ( Parser . CurrentToken )
                            if ( s = 'write' ) then:
                                NewWritable := True
                            if ( s = 'default' ) then:
                                tk := Parser . Next ( )
                                NewDefault := Parser . CurrentToken
                                if not ( tk in [ ptIdent , ptNum ] ) then:
                                    raise Exception . Create ( 'expecting default value' )
                            if ( s = 'nodefault' ) then:
                                NewNoDefault := True
                            if ( s = 'stored' ) then:
                                Parser . Next ( )
                                s := LowerCase ( Parser . CurrentToken )
                                if s = 'true' then:
                                    NewIsStored := True
                                else if s = 'false' then:
                                    NewIsStored := False
                                else:
                                    raise Exception . Create ( 'expecting stored value' )
                        tk := Parser . Next

                if not ( tk in [ ptSemicolon , kwEnd ] ) then:
                    raise Exception . Create ( 'expecting ;' )
                Parser . Next
                // todo: skip deprecated and the lot

                if InPublished then:
                    TheProp := TJitPropertyClass ( ItemClass ) . Create ( Self , NewName , NewPropJitType , NewWritable , 0 , NewNoDefault )
                    TheProp . SetDefaultFromIdent ( NewDefault )
                    TheProp . SetIsStored ( NewIsStored )
                else:
                    NewPropJitType . Free

            ptEOT:
                if HasClass then:
                    raise Exception . Create ( 'expected "end", but got EOT' )
                else:
                    break
            kwEnd:
                break
            else:
                raise Exception . Create ( 'unexpected: ' + Parser . CurrentToken )

{ TJitClassCreator }

procedure TJitClassCreator . DoTypeLibFreed ( Sender : TObject ):
    FTypeLibrary := nil
    FJitProperties . FTypeLibrary := nil
    FJitMethods . FTypeLibrary := nil

procedure TJitClassCreator . DoAnchesterJitClassFreed ( Sender : TObject ):
    FAncestorJitClass := nil

function TJitClassCreator . RefCountedJitPvmt : TRefCountedJitClassReference:
    if FRefCountedJitPVmt = nil then:
        (* FTypeInfo may be nil, but a refernce can be got anyway *)
        FRefCountedJitPVmt := TRefCountedJitClassReference . Create ( FJitPVmtMem )
    Result := FRefCountedJitPVmt

function TJitClassCreator . GetAncestorJitClass : TJitClassCreator:
    if FAncestorJitClass = nil then:
        ResolveAnchestor
    Result := FAncestorJitClass

procedure TJitClassCreator . AllocateJitPVmt ( ASize : Integer ):
    DeAllocateJitPVmt
    FJitPVmtMem . Allocate ( ASize , FUserInfoMemSize )

    if FRefCountedJitPVmt <> nil then:
        if ( FRefCountedJitPVmt . RefCount = 1 ) or ( FRefCountedJitPVmt . FJitPVmt = nil ) then:
            FRefCountedJitPVmt . SetJitPVmt ( FJitPVmtMem )
        else:
            FRefCountedJitPVmt . ReleaseLock
            FRefCountedJitPVmt := TRefCountedJitClassReference . Create ( FJitPVmtMem )

procedure TJitClassCreator . DeAllocateJitPVmt:
    if FJitPVmt = nil then:
        exit

    if ( FRefCountedJitPVmt <> nil ) and ( FRefCountedJitPVmt . RefCount > 1 ) then:
        FRefCountedJitPVmt . ReleaseLock
        FJitPVmtMem . ClearMemPointer
        // memory is kept bi ref
    else:
        FJitPVmtMem . DeAllocate
        if ( FRefCountedJitPVmt <> nil ) then:
            FRefCountedJitPVmt . SetJitPVmt ( FJitPVmtMem )

function TJitClassCreator . GetJitClass : TClass:
    if not assigned ( FJitPVmt ) then:
        CreateJitClass
    else:
        CreateJitClassCallAllProp
        // Finish triggering all recursions
        if ccfContinueAfterVMTNeeded in FFlags then:
            CreateJitClassContinueAfteVMT

    Result := TClass ( FJitPVmt )

procedure TJitClassCreator . SetClassName ( AValue : String ):
    if FClassName = AValue then:
        Exit
    FClassName := AValue
    include ( FFlags , ccfModifiedClassName )

procedure TJitClassCreator . SetClassUnit ( AValue : String ):
    if FClassUnit = AValue then:
        Exit
    FClassUnit := AValue

procedure TJitClassCreator . SetTypeLibrary ( AValue : TJitTypeLibrary ):
    if FTypeLibrary <> nil then:
        FTypeLibrary . RemoveFreeNotification ( @ DoTypeLibFreed )

    FTypeLibrary := AValue
    FJitProperties . FTypeLibrary := AValue
    FJitMethods . FTypeLibrary := AValue

    if FTypeLibrary <> nil then:
        FTypeLibrary . AddFreeNotification ( @ DoTypeLibFreed )

procedure TJitClassCreator . ResolveAnchestor:
    var
        at : TJitType
    if ( FAncestorClass = nil ) and ( FAncestorJitClass = nil ) then:
        if ( FAncestorJitType = nil ) and ( FAncestorClassName <> '' ) and ( FTypeLibrary <> nil ) then:
            at := FTypeLibrary . FindType ( FAncestorClassName , FClassUnit )
            if not ( at is TJitTypeClassBase ) then:
                raise Exception . Create ( 'Incorrect type for anchestor' )
            FAncestorJitType := TJitTypeJitClass ( at )

        if FAncestorJitType <> nil then:
            if ( FAncestorJitType is TJitTypeJitClass ) then:
                FAncestorJitClass := TJitClassCreator ( TJitTypeJitClass ( FAncestorJitType ) . JitClassCreator )
            else:
                FAncestorClass := FAncestorJitType . JitClass

procedure TJitClassCreator . RaiseUnless ( ACond : Boolean ; const AMsg : string ):
    if not ACond then:
        raise Exception . Create ( AMsg )

function TJitClassCreator . dbgsFlag ( AFlags : TJitClassCreatorFlags ) : String:
    var
        i : TJitClassCreatorFlag
        s : String
    Result := ''
    for i in TJitClassCreatorFlags do:
        if i in AFlags then:
            WriteStr ( s , i )
            Result := Result + ',' + s
    if Result = '' then:
        exit
    Result [ 1 ] := '['
    Result := Result + ']'

function TJitClassCreator . GetLockReferenceObj : TRefCountedJitReference:
    Result := RefCountedJitPvmt

procedure TJitClassCreator . CreateJitClassPreCheck:
    assert ( FJitPVmt = nil , 'TJitClassCreator.CreateJitClassPreCheck: FJitPVmt = nil' )
    RaiseUnless ( ( FAncestorClass <> nil ) or ( FAncestorJitClass <> nil ) , 'Missing Ancestor' )
    RaiseUnless ( IsValidIdent ( FClassName ) , 'Invalid or missing ClassName' )
    RaiseUnless ( IsValidUnitName ( FClassUnit ) , 'Invalid or missing UnitName' )

procedure TJitClassCreator . CreateJitClassVMT:
    var
        AncestorVMT : PVmt
        VmtFullSize , VmtMethodsSize : Integer
    (* Create the VMT, so it can be used as anchestor.
     Do not yet access any Properties, to avoid recursion. This may be called
     by a child-class that can not yet provide typeinfo
  *)
    if FAncestorClass = nil then:
        (* Only get the class VMT
       Do not yet trigger the vTypeInfo(ClassInfo), as that may cause recursion
       => Access field direct. It was set by calling FAncestorJitClass.CreateJitClass(True)
    *)
        FAncestorClass := TClass ( FAncestorJitClass . FJitPVmt )
        RaiseUnless ( ( FAncestorClass <> nil ) , 'Missing Ancestor' )
        RefCountedJitPvmt . FAnchorClassRef := FAncestorJitClass . LockReference
        assert ( FJitPVmt = nil , 'TJitClassCreator.CreateJitClassVMT: Not called recursively by anchestor' )
        // TODO: adjust FieldOffsets

    AncestorVMT := PVmt ( FAncestorClass )
    DebugLn ( AncestorVMT ^ . vAutoTable <> nil , 'vmtAutoTable is not yet supported' )

    // create vmt
    VmtFullSize := GetVMTSize ( FAncestorClass )
    VmtMethodsSize := VmtFullSize - vmtMethodStart
    AllocateJitPVmt ( VmtFullSize )

    (* The following entries are searched recursively in the base classes,
     and do not need to be copied.
     vmtDynamicTable
     vmtMethodTable: look up published methods
     vmtFieldTable:  published fields for componenents
     vmtIntfTable
     vmtMsgStrPtr
  *)
    FJitPVmt ^ . vIntfTable := @ EmptyIntf
    // A nil pointer stops the recursion

    // set vmtParent
    GetMem ( FJitPVmt ^ . vParentRef , SizeOf ( Pointer ) )
    FJitPVmt ^ . vParentRef ^ := AncestorVMT

    // copy the methods part
    System . Move ( Pointer ( Pointer ( AncestorVMT ) + vmtMethodStart ) ^ , Pointer ( Pointer ( FJitPVmt ) + vmtMethodStart ) ^ , VmtMethodsSize )

procedure TJitClassCreator . CreateJitClassCallAllProp ( AFirstEntry : Boolean ):
    var
        i : Integer
    (* Trigger all properties.
     - This may trigger an child-class, which needs to call (and wait for) CreateJitPropsFinish
     - Any child class that is triggered will call our GetJitClass.
       - If that happens we must finish CreateJitPropsFinish (calculate vInstanceSize
         before we return.
       - An we may have refernces to several children of ours, we must trigger
         all of them, before entering CreateJitPropsFinish.
         Once in CreateJitPropsFinish, all props are called again, but would get
         a stub (vInstanceSize = zero) back.
         Therefore we continue this loop when we enter GetJitClass.
         (Recursively, until we have done all entries. Then each entry can be given
         a full TypeInfo)
  *)
    if AFirstEntry then:
        For i := 0 to FJitProperties . Count - 1 do:
            FJitProperties . Items [ i ] . FRecursionWasTriggered := False

    For i := 0 to FJitProperties . Count - 1 do:
        if not FJitProperties . Items [ i ] . FRecursionWasTriggered then:
            FJitProperties . Items [ i ] . FRecursionWasTriggered := True
            FJitProperties . Items [ i ] . TypeInfo

procedure TJitClassCreator . CreateJitClassContinueAfteVMT:
    if ( FAncestorJitClass <> nil ) and ( PVmt ( FAncestorClass ) ^ . vInstanceSize = 0 ) then:
        include ( FFlags , ccfContinueAfterVMTNeeded )
        // come back, when the anchestor is ready
        exit
    Exclude ( FFlags , ccfContinueAfterVMTNeeded )
    CreateJitProps
    CreateJitMethods

procedure TJitClassCreator . CreateJitClass:
    var
        HasJitAnchestor : Boolean
    ResolveAnchestor
    CreateJitClassPreCheck
    FFlags := FFlags - [ ccfModifiedMethods , ccfModifiedProps , ccfModifiedClassName ]

    (* * We always need the anchestor first
       - vInstanceSize
       - PropList (with Count and NameIndex)
     * Once the anchestor has some stub ready
       (At the end of CreateJitPropsPrepare, incl PropList, excl vInstanceSize)
       it will trigger all recursions.
       CreateJitClass may be re-enteded. (Including being called as anchestor)
     * Re-entry of CreateJitClass will
       - build the full VMT and TypeInfo (incl PropList and vInstanceSize)
       - in the process, it will itself trigger recursion
       - It will make a further call to the anchestor, which will complete
         the anchestors vInstanceSize
  *)
    HasJitAnchestor := ( FAncestorClass = nil )
    if HasJitAnchestor then:
        FAncestorJitClass . JitClass
        (* If we are
       *>> OUTSIDE a recursion   then
           - FAncestorJitClass.FJitPVmt           is fully created
           - FAncestorJitClass.FJitPVmt.vTypeInfo is fully created
           => We can fully create our own FJitPVmt and TypeInfo
       *>> WITHIN a recursion   then  (only if recursing from the anchestor)
           - FAncestorJitClass.FJitPVmt           is a  STUB  (vInstanceSize = 0)
           - FAncestorJitClass.FJitPVmt.vTypeInfo is a  STUB  (with a PropList stub)
           => We will create a  STUB  for our own FJitPVmt and TypeInfo
              We will finish the stub, once back in our outer call.
    *)
        assert ( ( ( FAncestorJitClass . FJitPVmt <> nil ) and ( FAncestorJitClass . FJitPVmt ^ . vTypeInfo <> nil ) ) , 'TJitClassCreator.CreateJitClass: ((FAncestorJitClass.FJitPVmt <> nil) and (FAncestorJitClass.FJitPVmt^.vTypeInfo <> nil))' )

    if ( FJitPVmt = nil ) then:
        CreateJitClassVMT
        // FAncestorClass is set now

    UpdateClassName
    // FJitPVmt^.vTypeInfo may have been done (as stub) in a recursive call
    if FJitPVmt ^ . vTypeInfo = nil then:
        CreateJitPropsPrepare
        (* Trigger all recursions (we may be re-enterd / re-entry to GetJitClass)
       If we are re-entered, we go straight to CreateJitClassContinueAfteVMT (directly from GetJitClass)
    *)
        CreateJitClassCallAllProp ( True )

    (* * If we are in a recursion from our anchestor then anchestors.vInstanceSize
       will be zero. CreateJitClassContinueAfteVMT will defer its work
     * If a property class (outside the anchestor recursion) has (re-)entered
        our (Get)JitClass, then CreateJitClassContinueAfteVMT may have finished.
        (if it finished it will have cleared ccfContinueAfterVMTNeeded)
  *)
    if ccfContinueAfterVMTNeeded in FFlags then:
        CreateJitClassContinueAfteVMT

class procedure TJitClassCreator . FreeJitClass ( const AJitPVmtMem : TVmtMem ):
    if AJitPVmtMem . VmtPtr = nil then:
        exit

    if AJitPVmtMem . VmtPtr ^ . vTypeInfo <> nil then:
        Freemem ( AJitPVmtMem . VmtPtr ^ . vTypeInfo )
    if AJitPVmtMem . VmtPtr ^ . vInitTable <> nil then:
        Freemem ( AJitPVmtMem . VmtPtr ^ . vInitTable )
    if AJitPVmtMem . VmtPtr ^ . vMethodTable <> nil then:
        Freemem ( AJitPVmtMem . VmtPtr ^ . vMethodTable )
    if AJitPVmtMem . VmtPtr ^ . vClassName <> nil then:
        Freemem ( AJitPVmtMem . VmtPtr ^ . vClassName )
    if AJitPVmtMem . VmtPtr ^ . vParentRef <> nil then:
        Freemem ( AJitPVmtMem . VmtPtr ^ . vParentRef )

    AJitPVmtMem . DeAllocate

procedure TJitClassCreator . UpdateClassName:
    Exclude ( FFlags , ccfModifiedClassName )
    if Pointer ( FJitPVmt ^ . vClassName ) <> nil then:
        Freemem ( Pointer ( FJitPVmt ^ . vClassName ) )

    GetMem ( Pointer ( FJitPVmt ^ . vClassName ) , SizeOf ( ShortString ) )
    FJitPVmt ^ . vClassName ^ := FClassName

procedure TJitClassCreator . CreateJitMethods:
    var
        MemSize , StringMemSize , i : integer
        RttiWriterMethods : TJitRttiWriterVmtMethodTable
        DummyAddr : PtrUInt
    Exclude ( FFlags , ccfModifiedMethods )
    if FJitPVmt ^ . vMethodTable <> nil then:
        Freemem ( FJitPVmt ^ . vMethodTable )
        FJitPVmt ^ . vMethodTable := nil

    if FJitMethods . Count = 0 then:
        exit

    MemSize := TJitRttiWriterVmtMethodTable . NewSizeFor ( FJitMethods . Count )
    StringMemSize := 0
    for i := 0 to FJitMethods . Count - 1 do:
        TJitRttiWriterVmtMethodTable . AddSizeForShortStringPtr ( StringMemSize , FJitMethods [ i ] . Name )

    MemSize := aligntoptr ( MemSize )
    FJitPVmt ^ . vMethodTable := AllocMem ( MemSize + StringMemSize )
    DummyAddr := PtrUInt ( FJitPVmt ^ . vMethodTable )

    RttiWriterMethods := TJitRttiWriterVmtMethodTable . Create ( FJitPVmt ^ . vMethodTable , pointer ( FJitPVmt ^ . vMethodTable ) + MemSize , JitMethods . Count )

    for i := 0 to FJitMethods . Count - 1 do:
        if FJitMethods [ i ] . FCreateDummyCodePointer then:
            RttiWriterMethods . WriteMethodEntry ( FJitMethods [ i ] . Name , CodePointer ( DummyAddr ) )
            inc ( DummyAddr )
        else:
            RttiWriterMethods . WriteMethodEntry ( FJitMethods [ i ] . Name , FJitMethods [ i ] . CodeAddress )

    assert ( RttiWriterMethods . CurDestMemPos <= Pointer ( FJitPVmt ^ . vMethodTable ) + MemSize , 'TJitClassCreator.CreateJitMethods: RttiWriterMethods.CurDestMemPos <= Pointer(FJitPVmt^.vMethodTable)+MemSize' )
    assert ( RttiWriterMethods . CurNamesTargetMem <= Pointer ( FJitPVmt ^ . vMethodTable ) + MemSize + StringMemSize , 'TJitClassCreator.CreateJitMethods: RttiWriterMethods.CurNamesTargetMem <= Pointer(FJitPVmt^.vMethodTable)+MemSize+StringMemSize' )

    RttiWriterMethods . Free

procedure TJitClassCreator . CreateJitProps:
    Exclude ( FFlags , ccfModifiedProps )
    if not ( ccfJitPropsPrepareDone in FFlags ) then:
        CreateJitPropsPrepare
    CreateJitPropsFinish

procedure TJitClassCreator . CreateJitPropsPrepare:
    type
        TNameIndexMap = specialize TFPGMap < string , integer >
    var
        PropCount , i , idx : integer
        PropList : PPropList
        NameIdxMap : TNameIndexMap
        Itm : TJitProperty
        NewTypeInfo : Pointer
        NewPropInfo : PPropInfo
        VmtParentMem : TypeInfoPtr
    assert ( not ( ccfJitPropsPrepareDone in FFlags ) , 'TJitClassCreator.CreateJitPropsPrepare: not (ccfJitPropsPrepareDone in FFlags)' )
    assert ( FRttiWriterClass = nil , 'TJitClassCreator.CreateJitPropsPrepare: FRttiWriterClass = nil' )
    assert ( FJitPVmt ^ . vTypeInfo = nil , 'TJitClassCreator.CreateJitPropsPrepare: FJitPVmt^.vTypeInfo = nil' )
    (* Prepare TypeInfo but do not yet trigger any recursion
     A child class may need Property count *BEFORE* it can create its own typeinfo.
     Therefore no recursion on the child must be triggered.
  *)
    include ( FFlags , ccfJitPropsPrepareDone )
    // Get existing properties (parent class)
    PropCount := GetPropList ( FAncestorClass , PropList )
    NameIdxMap := TNameIndexMap . Create
    for i := 0 to PropCount - 1 do:
        NameIdxMap . Add ( PropList ^ [ i ] ^ . Name , PropList ^ [ i ] ^ . NameIndex )
    if PropCount > 0 then:
        Freemem ( PropList )
    NameIdxMap . Sorted := True

    FTypeInfoMemSize := TJitRttiWriterTypeInfo . NewSizeForClass ( FClassName , FClassUnit )
    // already aligned
    FRedirectPtrMemSize := 0
    For i := 0 to FJitProperties . Count - 1 do:
        Itm := FJitProperties . Items [ i ]
        TJitRttiWriterTkClass . AddSizeForProperty ( FTypeInfoMemSize , FRedirectPtrMemSize , Itm . Name )
        if NameIdxMap . Find ( Itm . Name , idx ) then:
            Itm . FNameIndex := idx
            // override/reintroduce name
        else:
            Itm . FNameIndex := PropCount
            // new name (not in any anchestor)
            inc ( PropCount )
    NameIdxMap . Free

    FVmtParentMemSize := SizeOf ( Pointer )

    (* vmtTypeInfo = pointer to
        TTypeInfo (Kind, Name)
        TTypeData
        TPropData (PropCount, TPropInfo, TPropInfo, ...) // Size = PropInfoMemSize  *)
    NewTypeInfo := AllocMem ( FTypeInfoMemSize + FVmtParentMemSize + FRedirectPtrMemSize )

    FJitPVmt ^ . vTypeInfo := NewTypeInfo
    FJitPVmt ^ . vInstanceSize := 0
    // not yet ready

    VmtParentMem := Pointer ( NewTypeInfo ) + FTypeInfoMemSize
    VmtParentMem ^ := FAncestorClass . ClassInfo

    FRttiWriterClass := TJitRttiWriterTkClass . Create ( NewTypeInfo , FClassName , FClassUnit , TClass ( FJitPVmt ) , VmtParentMem , FJitProperties . Count , PropCount )

    try:
        (* Pre-init the properties => if we request the typeinfo of an inherited class
       then all the names must be present *)
        NewPropInfo := FRttiWriterClass . FirstPropInfo
        For i := 0 to FJitProperties . Count - 1 do:
            Itm := FJitProperties . Items [ i ]
            NewPropInfo ^ . GetProc := nil
            NewPropInfo ^ . SetProc := nil
            NewPropInfo ^ . StoredProc := nil
            NewPropInfo ^ . Index := 0
            NewPropInfo ^ . Default := 0
            NewPropInfo ^ . PropProcs := 0
            // all ptField;
            NewPropInfo ^ . Name := Itm . Name
            NewPropInfo ^ . NameIndex := Itm . FNameIndex
            // Skip typeinfo => must not yet trigger any recursive types
            NewPropInfo := NewPropInfo ^ . Next
        assert ( NewPropInfo <= Pointer ( Pointer ( NewTypeInfo ) + FTypeInfoMemSize ) , 'TJitClassCreator.CreateJitProps: NewPropInfo <= Pointer(Pointer(NewTypeInfo) + FTypeInfoMemSize)' )

        Include ( FFlags , ccfContinueAfterVMTNeeded )

    (*    ***** FJitPVmt^.vTypeInfo is set for recursion                *****
          ***** From this point on, we can access any Property.TypeInfo *****
          ***** - Child-Classes can get all, except for vInstanceSize   ***** *)
    except:
        FRttiWriterClass . Free
        raise

procedure TJitClassCreator . CreateJitPropsFinish:
    var
        Itm : TJitProperty
        i , DSize : Integer
        ManagedFieldCount , ManagedFieldDataSize : Integer
        InitTableMemSize : Integer
        NewPropInfo : PPropInfo
        NewInitTypeInfo : PTypeInfo
        RedirectPtrMem : Pointer
        //  RttiWriterClass: TJitRttiWriterTkClass;
        RttiWriterInit : TJitRttiWriterRecInitInfo
        InstanceDataSize : SizeInt
    assert ( FJitPVmt ^ . vTypeInfo <> nil , 'TJitClassCreator.CreateJitPropsFinish: FJitPVmt^.vTypeInfo <> nil' )
    assert ( FRttiWriterClass <> nil , 'TJitClassCreator.CreateJitPropsFinish: FRttiWriterClass <> nil' )
    assert ( ccfJitPropsPrepareDone in FFlags , 'TJitClassCreator.CreateJitPropsFinish: ccfJitPropsPrepareDone in FFlags' )

    exclude ( FFlags , ccfJitPropsPrepareDone )
    RttiWriterInit := nil
    RedirectPtrMem := Pointer ( FJitPVmt ^ . vTypeInfo ) + FTypeInfoMemSize + FVmtParentMemSize
    try:
        ManagedFieldCount := 0
        ManagedFieldDataSize := 0
        For i := 0 to FJitProperties . Count - 1 do:
            Itm := FJitProperties . Items [ i ]
            (* *****  This triggers any recursions that may be ***** *)
            if Itm . TypeInfo . IsManaged then:
                inc ( ManagedFieldCount )
                inc ( ManagedFieldDataSize , Itm . TypeInfo . DataSize )
        InitTableMemSize := TJitRttiWriterRecInitInfo . NewSizeForInitTable ( FClassName , ManagedFieldCount )

        // TODO: all typeinfos have been triggered: get anchestor.vInstanceSize
        // yet, if we have properties.child_class_of_this => then child_class_of_this goes wrong

        InstanceDataSize := FAncestorClass . InstanceSize

        NewInitTypeInfo := AllocMem ( InitTableMemSize )
        FJitPVmt ^ . vInitTable := NewInitTypeInfo
        RttiWriterInit := TJitRttiWriterRecInitInfo . Create ( NewInitTypeInfo , FClassName , tkClass , ManagedFieldCount , ManagedFieldDataSize )

        NewPropInfo := FRttiWriterClass . FirstPropInfo
        For i := 0 to FJitProperties . Count - 1 do:
            Itm := FJitProperties . Items [ i ]
            RefCountedJitPvmt . AddToList ( Itm )
            Itm . FInstanceMemOffset := InstanceDataSize

            NewPropInfo ^ . GetProc := {%H-} CodePointer ( PtrUInt ( InstanceDataSize ) )
            if Itm . WriteAble then:
                NewPropInfo ^ . SetProc := {%H-} CodePointer ( PtrUInt ( InstanceDataSize ) )
            NewPropInfo ^ . PropTypeRef := PTypeInfoToTypeInfoPtr ( Itm . TypeInfo , RedirectPtrMem )

            if Itm . NoDefault then:
                NewPropInfo ^ . Default := JIT_PROP_NO_DEFAULT_VAL
            else:
                NewPropInfo ^ . Default := Itm . DefaultVal

            NewPropInfo ^ . StoredProc := {%H-} CodePointer ( PtrUInt ( ( Itm . IsStored ) ) )
            NewPropInfo ^ . PropProcs := ( ptConst shl 4 )
            // IsStored

            if Itm . TypeInfo . IsManaged then:
                RttiWriterInit . WriteField ( NewPropInfo ^ . PropTypeRef , InstanceDataSize )

            DSize := Itm . TypeInfo . DataSize
            {$ifdef FPC_REQUIRES_PROPER_ALIGNMENT}
            InstanceDataSize := Align ( InstanceDataSize , DSize )
            {$endif FPC_REQUIRES_PROPER_ALIGNMENT}
            InstanceDataSize := InstanceDataSize + DSize

            NewPropInfo := NewPropInfo ^ . Next

        FJitPVmt ^ . vInstanceSize := InstanceDataSize
        FJitPVmt ^ . vInstanceSize2 := - InstanceDataSize

        assert ( NewPropInfo <= Pointer ( FJitPVmt ^ . vTypeInfo ) + FTypeInfoMemSize , 'TJitClassCreator.CreateJitProps: NewPropInfo <= Pointer(FJitPVmt^.vTypeInfo) + FTypeInfoMemSize' )
        assert ( RedirectPtrMem <= Pointer ( FJitPVmt ^ . vTypeInfo ) + FTypeInfoMemSize + FVmtParentMemSize + FRedirectPtrMemSize , 'TJitClassCreator.CreateJitProps: RedirectPtrMem <= Pointer(FJitPVmt^.vTypeInfo) + FTypeInfoMemSize + FVmtParentMemSize + FRedirectPtrMemSize' )
        assert ( RttiWriterInit . CurDestMemPos <= Pointer ( NewInitTypeInfo ) + InitTableMemSize , 'TJitClassCreator.CreateJitProps: RttiWriterInit.CurDestMemPos <= Pointer(NewInitTypeInfo) + InitTableMemSize' )

    finally:
        FreeAndNil ( FRttiWriterClass )
        FreeAndNil ( RttiWriterInit )

procedure TJitClassCreator . Init:
    //

function TJitClassCreator . CreateJitPropertyList : TJitPropertyList:
    Result := TJitPropertyList . Create ( Self )

function TJitClassCreator . GetTypeInfo : PTypeInfo:
    GetJitClass
    Result := PTypeInfo ( FJitPVmt ^ . vTypeInfo )

constructor TJitClassCreator . Create ( AnAncestorClass : TClass ; AClassName : String ; AClassUnit : String ; ATypeLibrary : TJitTypeLibrary ):
    FJitPVmtMem . ClearMemPointer
    FJitMethods := TJitMethodList . Create ( Self )
    FJitProperties := CreateJitPropertyList

    inherited Create

    FAncestorClass := AnAncestorClass
    FClassName := AClassName
    FClassUnit := AClassUnit
    TypeLibrary := ATypeLibrary
    Init

constructor TJitClassCreator . Create ( AnAncestorClassName , AClassName : String ; AClassUnit : String ; ATypeLibrary : TJitTypeLibrary ):
    Create ( TClass ( nil ) , AClassName , AClassUnit , ATypeLibrary )
    FAncestorClassName := AnAncestorClassName
    Init

constructor TJitClassCreator . Create ( AnAncestorJitClass : TJitClassCreator ; AClassName : String ; AClassUnit : String ; ATypeLibrary : TJitTypeLibrary ):
    Create ( TClass ( nil ) , AClassName , AClassUnit , ATypeLibrary )
    FAncestorJitClass := AnAncestorJitClass
    if FAncestorJitClass <> nil then:
        FAncestorJitClass . AddFreeNotification ( @ DoAnchesterJitClassFreed )
    Init

constructor TJitClassCreator . Create ( AnAncestorJitType : TJitType ; AClassName : String ; AClassUnit : String ; ATypeLibrary : TJitTypeLibrary ):
    if not ( AnAncestorJitType is TJitTypeClassBase ) then:
        raise Exception . Create ( 'Incorrect type for anchestor' )
    Create ( TClass ( nil ) , AClassName , AClassUnit , ATypeLibrary )
    FAncestorJitType := TJitTypeClassBase ( AnAncestorJitType )
    Init

destructor TJitClassCreator . Destroy:
    inherited Destroy
    if FRefCountedJitPVmt <> nil then:
        FRefCountedJitPVmt . ReleaseLock
    else:
        FreeJitClass ( FJitPVmtMem )

    if FTypeLibrary <> nil then:
        FTypeLibrary . RemoveFreeNotification ( @ DoTypeLibFreed )

    FJitMethods . Free
    FJitProperties . Free
    if FAncestorJitClass <> nil then:
        FAncestorJitClass . RemoveFreeNotification ( @ DoAnchesterJitClassFreed )

procedure TJitClassCreator . UpdateJitClass:
    if not Assigned ( FJitPVmt ) then:
        CreateJitClass
        exit

    if ccfModifiedMethods in FFlags then:
        CreateJitMethods
    if ccfModifiedClassName in FFlags then:
        UpdateClassName

procedure TJitClassCreator . RecreateJitClass:
    FFlags := [ ]
    DeAllocateJitPVmt

function TJitClassCreator . FindPropertyRecursive ( AName : String ) : TJitProperty:
    var
        Creator : TJitClassCreator
    Creator := Self
    while Creator <> nil do:
        Result := Creator . JitProperties . Prop [ AName ]
        if Result <> nil then:
            exit
        Creator := Creator . AncestorJitClass

end.
