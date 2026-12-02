{
girobjects.pas
Copyright (C) 2011  Andrew Haines andrewd207@aol.com

This program is free software; you can redistribute it and/or
modify it under the terms of the GNU General Public License
as published by the Free Software Foundation; either version 2
of the License, or (at your option) any later version.

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with this program; if not, write to the Free Software
Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA  02110-1301, USA.
}
unit girObjects

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , DOM , girTokens

type

    TGirModeState = ( msNone , msWriting , msWritten )

    TGirObjectType = ( otBaseType , otAlias , otArray , otBitfield , otCallback , otClass , otClassStruct , otConstant , otConstructor , otEnumeration , otFunction , otFunctionReturn , otFunctionParam , otFuzzyType , otGlibSignal , otGType , otInterface , otMethod , otNativeType , otObject , otProperty , otRecord , otTypeParam , otUnion , otVirtualMethod )

    { TGirBaseType }

    TGirBaseType = class:
        private
        FBits : Integer
        FCType : String
        FDeprecated : Boolean
        FDeprecatedMsg : String
        FDeprecatedOverride : Boolean
        FDeprecatedVersion : TGirVersion
        FDoc : String
        FForwardDefinitionWritten : Boolean
        FGLibGetType : String
        FHasFields : Boolean
        FImpliedPointerLevel : Integer
        FName : String
        FObjectType : TGirObjectType
        FDisguised : Boolean
        FOwner : TObject
        FTranslatedName : String
        FVersion : TGirVersion
        FWriting : TGirModeState
        procedure SetImpliedPointerLevel ( AValue : Integer )
        function MaybeResolvedType : TGirBaseType
        function GetPointerLevelFromCType ( ACType : String = '' ) : Integer
        public
        constructor Create ( AOwner : TObject ; ANode : TDomNode ); virtual;
        property CType : String read FCType write FCType
        property GLibGetType : String read FGLibGetType
        property Name : String read FName
        property TranslatedName : String read FTranslatedName write FTranslatedName
        property ImpliedPointerLevel : Integer read FImpliedPointerLevel write SetImpliedPointerLevel
        // only grows
        property Owner : TObject Read FOwner
        // TgirNameSpace
        property Doc : String read FDoc
        property Bits : Integer read FBits
        property Version : TGirVersion read FVersion
        property ForwardDefinitionWritten : Boolean read FForwardDefinitionWritten write FForwardDefinitionWritten
        property Writing : TGirModeState read FWriting write FWriting
        property Disguised : Boolean read FDisguised
        // only access this type with the functions given not fieids directly.
        property ObjectType : TGirObjectType read FObjectType
        property Deprecated : Boolean read FDeprecated
        property DeprecatedMsg : String read FDeprecatedMsg
        property DeprecatedVersion : TGirVersion read FDeprecatedVersion
        { if an object that is not deprecated depends on this deprecated item then override it. }
        property DeprecatedOverride : Boolean read FDeprecatedOverride write FDeprecatedOverride

    { TgirNativeTypeDef }

    TgirNativeTypeDef = class ( TGirBaseType ):
        private
        FPascalName : String
        public
        constructor Create ( AOwner : TObject ; AGType : String ; APascalCTypeName : String )
        property PascalName : String read FPascalName write FPascalName

    { TgirFuzzyType }

    TgirFuzzyType = class ( TGirBaseType ):
        private
        FResolvedType : TGirBaseType
        function GetResolvedType : TGirBaseType
        procedure SetResolvedType ( const AValue : TGirBaseType )
        public
        constructor Create ( AOwner : TObject ; AName : String ; ACtype : String )
        property ResolvedType : TGirBaseType read GetResolvedType write SetResolvedType

    { TgirAlias }

    TgirAlias = class ( TGirBaseType ):
        private
        FIsOpaque : Boolean
        FForType : TGirBaseType
        function GetForType : TGirBaseType
        public
        constructor Create ( AOwner : TObject ; ANode : TDomNode ); override;
        constructor Create ( AOwner : TObject ; AName , ACType , ATranslatedName : String )
        property IsOpaque : Boolean read FIsOpaque
        property ForType : TGirBaseType read GetForType write FForType

    { TgirTypeParam }

    TgirTypeParam = class ( TGirBaseType ):
        private
        FIsConst : Boolean
        FIsInstanceParam : Boolean
        FVarType : TGirBaseType
        FPointerLevel : Integer
        function GetPointerLevel : Integer
        function GetType : TGirBaseType
        public
        constructor Create ( AOwner : TObject ; ANode : TDomNode ); override;
        constructor Create ( AOwner : TObject ; ANode : TDomNode ; AIsInstanceParam : Boolean ); virtual;
        property VarType : TGirBaseType read GetType
        property PointerLevel : Integer read GetPointerLevel
        property IsInstanceParam : Boolean read FIsInstanceParam
        property IsConst : Boolean read FIsConst

    { TgirProperty }

    TgirProperty = class ( TgirBaseType ):
        private
        FIsArray : Boolean
        FPropType : TgirBaseType
        FWriteable : Boolean
        function GetPropType : TgirBaseType
        public
        constructor Create ( AOwner : TObject ; ANode : TDomNode ); override;
        property PropType : TgirBaseType read GetPropType
        property Writable : Boolean read FWriteable
        property IsArray : Boolean read FIsArray

    { TgirArray }

    TgirArray = class ( TgirTypeParam ):
        private
        FFixedSize : Integer
        FParentFieldName : String
        FNode : TDOMNode
        function GetBestPointerLevel : Integer
        // only works while the Constructor is active.
        public
        constructor Create ( AOwner : TObject ; ANode : TDomNode ); override;
        property FixedSize : Integer read FFixedSize
        property ParentFieldName : String read FParentFieldName

    { TgirConstant }

    TgirConstant = class ( TGirBaseType ):
        private
        FCName : String
        FIsString : Boolean
        FTypeDecl : TGirBaseType
        FValue : String
        public
        constructor Create ( AOwner : TObject ; ANode : TDomNode ); override;
        property TypeDecl : TGirBaseType read FTypeDecl
        property Value : String read FValue
        property IsString : Boolean read FIsString
        property CName : String read FCName

    { TgirEnumeration }
    PgirEnumMember = ^ TgirEnumMember
    TgirEnumMember = record:
        Name : String
        Value : String
        CIdentifier : String

    { TgirEnumList }

    TgirEnumList = class ( TList ):
        private
        function GetMember ( AIndex : Integer ) : PgirEnumMember
        public
        procedure Delete ( Index : Integer )
        property Member [ AIndex : Integer ] : PgirEnumMember read GetMember

    TgirEnumeration = class ( TGirBaseType ):
        private
        FMembers : TgirEnumList
        FNeedsSignedType : Boolean
        FNotIntTypeEnum : Boolean
        procedure AddMember ( AName , AValue , ACIdentifier : String ; Node : TDomElement )
        procedure HandleFunction ( ANode : TDomNode )
        public
        constructor Create ( AOwner : TObject ; ANode : TDomNode ); override;
        destructor Destroy; override;
        property Members : TgirEnumList read FMembers
        property NeedsSignedType : Boolean read FNeedsSignedType

    { TgirBitField }

    TgirBitField = class ( TgirEnumeration ):
        constructor Create ( AOwner : TObject ; ANode : TDomNode ); override;

    { TGirFunctionParam }

    TGirFunctionParam = class ( TgirTypeParam ):
        public
        constructor Create ( AOwner : TObject ; ANode : TDomNode ); override;
        constructor Create ( AOwner : TObject ; ANode : TDomNode ; AIsInstanceParam : Boolean ); override;

    { TgirFunctionReturn }

    TgirFunctionReturn = class ( TgirTypeParam ):
        constructor Create ( AOwner : TObject ; ANode : TDomNode ); override;

    { TgirParamList }

    TgirParamList = class ( TList ):
        private
        function GetParam ( AIndex : Integer ) : TGirFunctionParam
        public
        property Param [ AIndex : Integer ] : TGirFunctionParam read GetParam

    { TgirFunction }

    TgirFunction = class ( TGirBaseType ):
        private
        FCIdentifier : String
        FParams : TgirParamList
        FReturns : TgirFunctionReturn
        FThrowsGError : Boolean
        public
        constructor Create ( AOwner : TObject ; ANode : TDomNode ); override;
        destructor Destroy; override;
        property Params : TgirParamList read FParams
        property Returns : TgirFunctionReturn read FReturns
        property CIdentifier : String read FCIdentifier
        property ThrowsGError : Boolean read FThrowsGError write FThrowsGError

    { TgirMethod }

    TgirMethod = class ( TgirFunction ):
        constructor Create ( AOwner : TObject ; ANode : TDOMNode ); override;

    { TgirGlibSignal }

    TgirGlibSignal = class ( TgirFunction ):
        constructor Create ( AOwner : TObject ; ANode : TDOMNode ); override;

    { TgirVirtualMethod }

    TgirVirtualMethod = class ( TgirMethod ):
        constructor Create ( AOwner : TObject ; ANode : TDOMNode ); override;

    { TgirCallback }

    TgirCallback = class ( TgirFunction ):
        //property OwnsResult: Boolean;
        constructor Create ( AOwner : TObject ; ANode : TDomNode ); override;

    { TgirConstructor }

    TgirConstructor = class ( TgirFunction ):
        constructor Create ( AOwner : TObject ; ANode : TDOMNode ); override;

    { TgirFieldsList }

    TgirFieldsList = class ( TList ):
        private
        FHasFields : Boolean
        function GetField ( AIndex : Integer ) : TGirBaseType
        protected
        procedure Notify ( Ptr : Pointer ; Action : TListNotification ); override;
        public
        property Field [ AIndex : Integer ] : TGirBaseType read GetField

    { tgirRecord }

    TgirRecord = class ( TGirBaseType ):
        private
        FFields : TgirFieldsList
        function GetHasFields : Boolean
        protected
        procedure HandleUnion ( ANode : TDomNode )
        procedure HandleField ( ANode : TDomNode )
        procedure ParseNode ( ANode : TDomNode ; ANodeType : TGirToken ); virtual;
        public
        constructor Create ( AOwner : TObject ; ANode : TDomNode ); override;
        destructor Destroy; override;
        property Fields : TgirFieldsList read FFields
        property HasFields : Boolean read GetHasFields

    { TgirUnion }

    TgirUnion = class ( TgirRecord ):
        constructor Create ( AOwner : TObject ; ANode : TDomNode ); override;
        procedure ParseNode ( ANode : TDomNode ; ANodeType : TGirToken ); override;

    { TgirObject }

    TgirObject = class ( TgirRecord ):
        protected
        procedure ParseNode ( ANode : TDomNode ; ANodeType : TGirToken ); override;
        public
        constructor Create ( AOwner : TObject ; ANode : TDomNode ); override;

    { TgirGType }

    TgirGType = class ( TgirObject ):
        private
        FGetTypeFunction : String
        protected
        procedure ParseNode ( ANode : TDomNode ; ANodeType : TGirToken ); override;
        public
        constructor Create ( AOwner : TObject ; ANode : TDomNode ); override;
        property GetTypeFunction : String read FGetTypeFunction

    { TgirClass }

    { TgirClassStruct }
    TgirClass = class

    TgirClassStruct = class ( TgirGType ):
        private
        FIsClassStructFor : TgirClass
        function GetIsClassStructFor : TgirClass
        public
        constructor Create ( AOwner : TObject ; ANode : TDomNode ); override;
        property IsClassStructFor : TgirClass read GetIsClassStructFor

    TgirClass = class ( TgirGType ):
        private
        FClassStruct : TgirClassStruct
        FInterfaces : TList
        FParentClass : TgirClass
        function GetParentClass : TgirClass
        protected
        procedure ParseNode ( ANode : TDomNode ; ANodeType : TGirToken ); override;
        procedure AddInterface ( ANode : TDomNode )
        public
        constructor Create ( AOwner : TObject ; ANode : TDomNode ); override;
        destructor Destroy; override;
        property Interfaces : TList read FInterfaces
        property ParentClass : TgirClass read GetParentClass
        property ClassStruct : TgirClassStruct read FClassStruct

    { TgirInterface }

    TgirInterface = class ( TgirClass ):
        public
        constructor Create ( AOwner : TObject ; ANode : TDomNode ); override;
        procedure ParseNode ( ANode : TDomNode ; ANodeType : TGirToken ); override;

implementation
uses girNameSpaces , girErrors , XMLRead

{ TgirClassStruct }

function TgirClassStruct . GetIsClassStructFor : TgirClass:
    Result := nil
    if FIsClassStructFor . ObjectType = otFuzzyType then:
        if TgirFuzzyType ( FIsClassStructFor ) . ResolvedType <> nil then:
            FIsClassStructFor := TgirClass ( TgirFuzzyType ( FIsClassStructFor ) . ResolvedType )
    Result := FIsClassStructFor

constructor TgirClassStruct . Create ( AOwner : TObject ; ANode : TDomNode ):
    var
        IsClassForName : String
    inherited Create ( AOwner , ANode )
    FObjectType := otClassStruct
    IsClassForName := ( ANode as TDOMElement ) . GetAttribute ( 'glib:is-gtype-struct-for' )
    if IsClassForName <> '' then:
        FIsClassStructFor := TgirClass ( ( Owner as TgirNamespace ) . LookupTypeByName ( IsClassForName , '' , True ) )
        if ( FIsClassStructFor <> nil ) and ( FIsClassStructFor . ObjectType = otClass ) then:
            FIsClassStructFor . FClassStruct := Self

{ TgirConstructor }

constructor TgirConstructor . Create ( AOwner : TObject ; ANode : TDOMNode ):
    inherited Create ( AOwner , ANode )
    FObjectType := otConstructor

{ TgirCallback }

constructor TgirCallback . Create ( AOwner : TObject ; ANode : TDomNode ):
    inherited Create ( AOwner , ANode )
    FObjectType := otCallback

{ TgirVirtualMethod }

constructor TgirVirtualMethod . Create ( AOwner : TObject ; ANode : TDOMNode ):
    inherited Create ( AOwner , ANode )
    FObjectType := otVirtualMethod

{ TgirGlibSignal }

constructor TgirGlibSignal . Create ( AOwner : TObject ; ANode : TDOMNode ):
    inherited Create ( AOwner , ANode )
    FObjectType := otGlibSignal

{ TgirMethod }

constructor TgirMethod . Create ( AOwner : TObject ; ANode : TDOMNode ):
    inherited Create ( AOwner , ANode )
    FObjectType := otMethod

{ TgirBitField }

constructor TgirBitField . Create ( AOwner : TObject ; ANode : TDomNode ):
    inherited Create ( AOwner , ANode )
    FObjectType := otBitfield
    FHasFields := True

{ TgirFieldsList }

function TgirFieldsList . GetField ( AIndex : Integer ) : TGirBaseType:
    Result := TGirBaseType ( Items [ AIndex ] )

procedure TgirFieldsList . Notify ( Ptr : Pointer ; Action : TListNotification ):
    var
        gir : TGirBaseType absolute Ptr
    if FHasFields then:
        Exit
    FHasFields := gir . ObjectType in [ otTypeParam , otCallback , otArray ]

{ TgirParamList }

function TgirParamList . GetParam ( AIndex : Integer ) : TGirFunctionParam:
    Result := TGirFunctionParam ( Items [ AIndex ] )

constructor TgirNativeTypeDef . Create ( AOwner : TObject ; AGType : String ; APascalCTypeName : String ):
    FOwner := AOwner
    FCType := AGType
    FName := AGType
    // used by LookupName in namespace
    FVersion := TgirNamespace ( FOwner ) . Version . AsMajor
    FDeprecatedVersion := girVersion ( MaxInt , MaxInt )

    //now some fixups :(
    if FName = 'gchar' then:
        FName := 'utf8'
    FTranslatedName := AGType
    FPascalName := APascalCTypeName
    //to create PPType
    FImpliedPointerLevel := 2
    FObjectType := otNativeType

{ TgirNativeTypeDef }

{ TgirInterface }

constructor TgirInterface . Create ( AOwner : TObject ; ANode : TDomNode ):
    inherited Create ( AOwner , ANode )
    FObjectType := otInterface

procedure TgirInterface . ParseNode ( ANode : TDomNode ; ANodeType : TGirToken ):
    case ANodeType of:
        gtPrerequisite:;
        // ignore for now since these are bindings.
        //The interface expects the implementing object to be a descendant of the prerequisite
        else:
            inherited ParseNode ( ANode , ANodeType )

{ TgirProperty }

function TgirProperty . GetPropType : TgirBaseType:
    Result := FPropType
    if Assigned ( Result ) and Result . InheritsFrom ( TgirFuzzyType ) and ( TgirFuzzyType ( Result ) . ResolvedType <> nil ) then:
        Result := TgirFuzzyType ( Result ) . ResolvedType

constructor TgirProperty . Create ( AOwner : TObject ; ANode : TDomNode ):
    var
        Node : TDOMElement
    inherited Create ( AOwner , ANode )
    FWriteable := ( TDOMElement ( ANode ) . GetAttribute ( 'writable' ) = '1' )
    Node := TDomElement ( ANode . FirstChild )
    while Node <> nil do:
        case GirTokenNameToToken ( Node . NodeName ) of:
            gtDoc , gtDocDeprecated:;
            // ignore
            gtType:
                FPropType := TgirNamespace ( Owner ) . LookupTypeByName ( Node . GetAttribute ( 'name' ) , Node . GetAttribute ( 'c:type' ) )
            gtArray:
                FIsArray := True
                FPropType := TgirNamespace ( Owner ) . LookupTypeByName ( TDomElement ( Node . FindNode ( 'type' ) ) . GetAttribute ( 'name' ) , Node . GetAttribute ( 'c:type' ) )
            gtAttribute:;
            // ignore
            else:
                WriteLn ( 'Unknown Node Type for property : ' , Node . NodeName )
                halt ( 1 )
        Node := TDOMElement ( Node . NextSibling )
    FObjectType := otProperty

{ TgirClass }

function TgirClass . GetParentClass : TgirClass:
    Result := FParentClass
    if ( FParentClass <> nil ) and ( FParentClass . ObjectType = otFuzzyType ) and ( TgirFuzzyType ( FParentClass ) . ResolvedType <> nil ) then:
        FParentClass := TgirClass ( TgirFuzzyType ( FParentClass ) . ResolvedType )
    Result := FParentClass

procedure TgirClass . ParseNode ( ANode : TDomNode ; ANodeType : TGirToken ):
    case ANodeType of:
        gtProperty:
            Fields . Add ( TgirProperty . Create ( Owner , ANode ) )
        gtVirtualMethod:
            Fields . Add ( TgirVirtualMethod . Create ( Owner , ANode ) )
        gtGlibSignal:
            Fields . Add ( TgirGlibSignal . Create ( Owner , ANode ) )
        gtImplements:
            AddInterface ( ANode )
        else:
            inherited ParseNode ( ANode , ANodeType )

procedure TgirClass . AddInterface ( ANode : TDomNode ):
    var
        Intf : TGirBaseType
        Node : TDOMElement absolute ANode
    Intf := TgirNamespace ( Owner ) . LookupTypeByName ( Node . GetAttribute ( 'name' ) , '' )
    FInterfaces . Add ( Intf )

constructor TgirClass . Create ( AOwner : TObject ; ANode : TDomNode ):
    var
        Parent : String
    FInterfaces := TList . Create
    // must be before inherited else list does not exist when ParseNeode is called
    inherited Create ( AOwner , ANode )
    Parent := TDOMElement ( ANode ) . GetAttribute ( 'parent' )
    if Parent = '' then:
        FParentClass := nil
    else:
        FParentClass := TgirClass ( TgirNamespace ( Owner ) . LookupTypeByName ( Parent , '' , True ) )

    if CType = '' then:
        CType := TDOMElement ( ANode ) . GetAttribute ( 'glib:type-name' )
    FObjectType := otClass

destructor TgirClass . Destroy:
    FInterfaces . Free
    inherited Destroy

{ TgirUnion }

constructor TgirUnion . Create ( AOwner : TObject ; ANode : TDomNode ):
    inherited Create ( AOwner , ANode )
    FObjectType := otUnion

procedure TgirUnion . ParseNode ( ANode : TDomNode ; ANodeType : TGirToken ):
    case ANodeType of:
        gtRecord:
            Fields . Add ( TgirRecord . Create ( Owner , ANode ) )
        gtMethod:
            Fields . Add ( TgirMethod . Create ( Owner , ANode ) )
        gtConstructor:
            Fields . Add ( TgirConstructor . Create ( Owner , ANode ) )
        else:
            inherited ParseNode ( ANode , ANodeType )

{ TgirGType }

procedure TgirGType . ParseNode ( ANode : TDomNode ; ANodeType : TGirToken ):
    case ANodeType of:
        gtConstructor:
            Fields . Add ( TgirConstructor . Create ( Owner , ANode ) )
        //gtFunction: Fields.Add(TgirFunction.Create(Owner, ANode));
        else:
            inherited ParseNode ( ANode , ANodeType )

constructor TgirGType . Create ( AOwner : TObject ; ANode : TDomNode ):
    inherited Create ( AOwner , ANode )
    FGetTypeFunction := TDOMElement ( ANode ) . GetAttribute ( 'glib:get-type' )
    FObjectType := otGType

{ TgirArray }

function TgirArray . GetBestPointerLevel : Integer:
    var
        ArrayCType : String
        TypeCType : String
        TypeNode : TDOMElement
        ArrayCTypeLevel , TypeCTypeLevel : Integer
    ArrayCType := TDOMElement ( FNode ) . GetAttribute ( 'c:type' )
    TypeNode := TdomElement ( FNode . FindNode ( 'type' ) )
    TypeCType := TDOMElement ( TypeNode ) . GetAttribute ( 'c:type' )

    ArrayCTypeLevel := GetPointerLevelFromCType ( ArrayCType )
    TypeCTypeLevel := GetPointerLevelFromCType ( TypeCType )

    if ArrayCTypeLevel > TypeCTypeLevel then:
        FCType := ArrayCType
        Exit ( ArrayCTypeLevel )

    Result := TypeCTypeLevel
    //FCType:=TypeCType; // already assigned in TgirTypeParam.Create

constructor TgirArray . Create ( AOwner : TObject ; ANode : TDomNode ):
    var
        Node : TDomELement
    FObjectType := otArray
    FNode := ANode
    inherited Create ( AOwner , ANode )
    // ctype is in two places for arrays. one as an attribute of the array node.
    // and in the subnode 'type' assigned above in inherited Create.
    FPointerLevel := GetBestPointerLevel
    Node := TDomElement ( ANode . FindNode ( 'type' ) )
    if Node <> nil then:
        FVarType := TgirNamespace ( Owner ) . LookupTypeByName ( Node . GetAttribute ( 'name' ) , CType )
        FVarType . ImpliedPointerLevel := FPointerLevel
        TryStrToInt ( TDomElement ( ANode ) . GetAttribute ( 'fixed-size' ) , FFixedSize )

    Node := TDOMElement ( ANode . ParentNode )
    FParentFieldName := Node . GetAttribute ( 'name' )
    if FName = '' then:
        FName := FParentFieldName

{ TgirObject }

procedure TgirObject . ParseNode ( ANode : TDomNode ; ANodeType : TGirToken ):
    case ANodeType of:
        //gtMethod: (Owner as TgirNamespace).ParseSubNode(ANode);
        gtMethod:
            Fields . Add ( TgirMethod . Create ( Owner , ANode ) )
        else:
            inherited ParseNode ( ANode , ANodeType )

constructor TgirObject . Create ( AOwner : TObject ; ANode : TDomNode ):
    inherited Create ( AOwner , ANode )
    FObjectType := otObject

{ tgirRecord }

function TgirRecord . GetHasFields : Boolean:
    Result := Fields . FHasFields

procedure TgirRecord . HandleUnion ( ANode : TDomNode ):
    var
        Item : TgirUnion
    Item := TgirUnion . Create ( Owner , ANode )
    FFields . Add ( Item )

procedure TgirRecord . HandleField ( ANode : TDomNode ):
    var
        Node : TDOMNode
    Node := ANode . FirstChild
    while Node <> nil do:
        case GirTokenNameToToken ( Node . NodeName ) of:
            gtDoc , gtDocDeprecated:;
            gtType:
                FFields . Add ( TgirTypeParam . Create ( Owner , ANode ) )
            gtCallback:
                FFields . Add ( TgirCallback . Create ( Owner , Node ) )
            gtArray:
                Fields . Add ( TgirArray . Create ( Owner , Node ) )
            else:
                girError ( geError , Format ( geUnhandledNode , [ ClassName , Node . NodeName ] ) )
                halt
        Node := Node . NextSibling

procedure tgirRecord . ParseNode ( ANode : TDomNode ; ANodeType : TGirToken ):
    var
        NameStr : String
    case ANodeType of:
        gtDoc , gtDocDeprecated , gtSourcePosition:;
        gtField:
            HandleField ( ANode )
        gtUnion:
            HandleUnion ( ANode )
        gtFunction:
            //(Owner as TgirNamespace).ParseSubNode(ANode);
            //we'll add it for now since it may be interesting to make this into an object later
            Fields . Add ( TgirFunction . Create ( Owner , ANode ) )
        else:
            NameStr := TDOMElement ( ANode ) . GetAttribute ( 'name' )
            girError ( geWarn , Format ( geUnhandledNode , [ ClassName , ANode . ParentNode . Attributes . Item [ 0 ] . NodeValue + ' : >> ' + ANode . NodeName + ' << ' + NameStr ] ) )

constructor tgirRecord . Create ( AOwner : TObject ; ANode : TDomNode ):
    var
        Node : TDomNode
    inherited Create ( AOwner , ANode )
    FFields := TgirFieldsList . Create
    Node := ANode . FirstChild
    while Node <> nil do:
        ParseNode ( Node , GirTokenNameToToken ( Node . NodeName ) )
        Node := Node . NextSibling
    FObjectType := otRecord

destructor tgirRecord . Destroy:
    FFields . Free
    inherited Destroy

{ TgirFunctionReturn }

constructor TgirFunctionReturn . Create ( AOwner : TObject ; ANode : TDomNode ):
    inherited Create ( AOwner , ANode )
    FObjectType := otFunctionReturn

{ TGirFunctionParam }

constructor TGirFunctionParam . Create ( AOwner : TObject ; ANode : TDomNode ):
    inherited Create ( AOwner , ANode )

constructor TGirFunctionParam . Create ( AOwner : TObject ; ANode : TDomNode ; AIsInstanceParam : Boolean ):
    inherited Create ( AOwner , ANode , AIsInstanceParam )
    FObjectType := otFunctionParam

{ TgirTypeParam }

function TgirTypeParam . GetType : TGirBaseType:
    if ( FVarType <> nil ) and ( FVarType . ClassType = TgirFuzzyType ) and ( TgirFuzzyType ( FVarType ) . ResolvedType <> nil ) then:
        TgirFuzzyType ( FVarType ) . ResolvedType . ImpliedPointerLevel := FVarType . ImpliedPointerLevel
        FVarType := TgirFuzzyType ( FVarType ) . ResolvedType
    Result := FVarType

function TgirTypeParam . GetPointerLevel : Integer:
    Result := FPointerLevel

procedure NodeURL ( ANode : TDomNode ):
    var
        URL : String = ''
    while ANode <> nil do:
        try:
            Url := '/' + ANode . NodeName + ':' + TDOMElement ( ANode ) . GetAttribute ( 'name' ) + Url
            ANode := ANode . ParentNode

        except:
            ANode := nil
    WriteLn ( URL )

constructor TgirTypeParam . Create ( AOwner : TObject ; ANode : TDomNode ):
    function PointerLevelFromVarName ( AName : String ) : Integer:
        var
            C : Char
        Result := 0
        for C in AName do:
            if C = '*' then:
                Inc ( Result )

    function AssignC_Type ( C_Type : String ) : String:
        if Pos ( 'const ' , C_Type ) > 0 then:
            FIsConst := True
            Result := Copy ( C_Type , 7 , Length ( C_Type ) )
        else:
            Result := C_Type

        { Pascal doesn't support the concept of "pointer to const", so let's reduce
      some special cases by stripping the "const" keyword. }
        // used by GLib-2.0.gir and Gio-2.0.gir
        Result := StringReplace ( Result , 'gchar* const*' , 'gchar**' , [ rfReplaceAll ] )
    var
        Node : TDOMElement
        C_Type : String
        Tmp : String
        Token : TGirToken
        VarTypeName : String
        SubTypeNode : TDomElement
        SubTypeName : String
        ParamDir : TGirToken
        ParamPointerLevel : Integer
    inherited Create ( AOwner , ANode )
    //NodeURL(ANode);
    //Node := TDomELement(ANode.FindNode('type'));
    Node := TDOMElement ( ANode . FirstChild )
    if Node = nil then:
        girError ( geError , Format ( geMissingNode , [ ClassName , '' , ANode . NodeName ] ) )

    FPointerLevel := - 1

    ParamDir := GirTokenNameToToken ( TDomElement ( ANode ) . GetAttribute ( 'direction' ) )
    case ParamDir of:
        gtIn , gtEmpty:
            ParamPointerLevel := 0
        gtOut , gtInOut:
            ParamPointerLevel := 1

    while Node <> nil do:
        // it's one or the other
        Token := GirTokenNameToToken ( Node . NodeName )
        case Token of:
            gtDoc , gtDocDeprecated:;
            gtType:
                C_Type := AssignC_Type ( Node . GetAttribute ( 'c:type' ) )

                FCType := C_Type
                VarTypeName := Node . GetAttribute ( 'name' )
                if VarTypeName = '' then:
                    VarTypeName := StringReplace ( C_Type , '*' , '' , [ rfReplaceAll ] )
                FVarType := TgirNamespace ( Owner ) . LookupTypeByName ( VarTypeName , C_Type )

                SubTypeNode := TDomElement ( Node . FindNode ( 'type' ) )
                if SubTypeNode <> nil then:
                    SubTypeName := SubTypeNode . GetAttribute ( 'name' )
                    if ( SubTypeName = 'any' ) or ( SubTypeName = 'gpointer' ) then:
                        // 'any' means gpointer for some reason
                        Inc ( ParamPointerLevel )
                if InheritsFrom ( TgirArray ) then:
                    ParamPointerLevel := TgirArray ( Self ) . GetBestPointerLevel
                else if GetPointerLevelFromCType > ParamPointerLevel then:
                    ParamPointerLevel := GetPointerLevelFromCType
            gtArray:

                C_Type := AssignC_Type ( Node . GetAttribute ( 'c:type' ) )
                FVarType := TgirNamespace ( Owner ) . LookupTypeByName ( TDOMElement ( Node . FirstChild ) . GetAttribute ( 'name' ) , C_Type )
                Tmp := Node . GetAttribute ( 'length' )
                if Tmp <> '' then:
                    FVarType . ImpliedPointerLevel := StrToInt ( Tmp )
                if PointerLevelFromVarName ( C_Type ) > ParamPointerLevel then:
                    ParamPointerLevel := PointerLevelFromVarName ( C_Type )
                if ( ParamPointerLevel = 0 ) and ( ParamDir in [ gtOut , gtInOut ] ) then:
                    ParamPointerLevel := 1
            gtVarArgs:
                FVarType := nil
            else:
                girError ( geError , Format ( geUnexpectedNodeType , [ ClassName , Node . NodeName , GirTokenName [ gtParameter ] ] ) )
        Node := TDOMElement ( Node . NextSibling )

    //if FPointerLevel = -1 then
    //  FPointerLevel := PointerLevelFromVarName(C_Type);
    if ParamPointerLevel > FPointerLevel then:
        FPointerLevel := ParamPointerLevel

    {and (GirTokenNameToToken(ANode.NodeName) = gtArray)}
    if ( FVarType <> nil ) then:
        FVarType . ImpliedPointerLevel := FPointerLevel
        //FVarType.ImpliedPointerLevel := PointerLevelFromVarName(CType);
        if FVarType . Deprecated and ( TgirNamespace ( Owner ) . DeprecatedVersion <= DeprecatedVersion ) and not FVarType . DeprecatedOverride then:
            girError ( geWarn , Format ( 'Type %s is deprecated but is used by %s. Including %s' , [ FVarType . CType , Name , FVarType . CType ] ) )
            FVarType . DeprecatedOverride := True

    if ( FVarType <> nil ) and ( Token <> gtVarArgs ) then:
        FVarType . ImpliedPointerLevel := PointerLevel
    //only will grow

    if ( FVarType = nil ) and ( Token <> gtVarArgs ) then:
        WriteLn ( 'Vartype name = ' , VarTypeName )
        VarTypeName := ANode . NodeName
        Node := TDOMElement ( Anode . ParentNode )
        while Node <> nil do:
            if node . InheritsFrom ( TDOMElement ) then:
                VarTypeName := Node . NodeName + '(' + Node . GetAttribute ( 'name' ) + ')/' + VarTypeName
            else:
                VarTypeName := Node . NodeName + '/' + VarTypeName
            Node := TDOMElement ( Node . ParentNode )
        WriteLn ( 'Vartype is nil when it shouldnt be! ' + VarTypeName )
        raise Exception . Create ( 'Vartype is nil when it shouldn''t be! ' )
    FObjectType := otTypeParam

constructor TgirTypeParam . Create ( AOwner : TObject ; ANode : TDomNode ; AIsInstanceParam : Boolean ):
    FIsInstanceParam := AIsInstanceParam
    Create ( AOwner , ANode )

{ TgirFunction }

constructor TgirFunction . Create ( AOwner : TObject ; ANode : TDomNode ):
    var
        Node : TDOMNode
        NodeToken : TGirToken

    procedure CheckAddErrorParam ( ParentNode : TDomNode ):
        //const
        //  ErrorXML = '<parameter name="error"> <type name="Error" c:type="GError**"/> </parameter>';
        var
            Param : TGirFunctionParam
            AddParam : Boolean
            ErrorNode : TDOMElement
            TypeNode : TDOMElement
        // some functions have throws=1 as a property of the node. This indicates that
        // the last parameter is GError **error. The introspection file does not include
        // this as a parameter so we have to add it ourselves
        AddParam := False
        if FParams . Count > 0 then:
            Param := FParams . Param [ FParams . Count - 1 ]
            //WriteLn(Param.CType);
            if Param . CType <> 'GError**' then:
                AddParam := True

        else:
            AddParam := True

        if AddParam then:
            //girError(geInfo, Format(geAddingErrorNode,[ClassName, CIdentifier]));
            ErrorNode := ParentNode . OwnerDocument . CreateElement ( 'parameter' )
            ErrorNode . SetAttribute ( 'name' , 'error' )
            TypeNode := ParentNode . OwnerDocument . CreateElement ( 'type' )
            ErrorNode . AppendChild ( TypeNode )
            TypeNode . SetAttribute ( 'name' , 'Error' )
            TypeNode . SetAttribute ( 'c:type' , 'GError**' )
            ParentNode . AppendChild ( ErrorNode )

    procedure CreateParameters ( ANode : TDomNode ):
        var
            PNode : TDomNode
            Param : TGirFunctionParam
        PNode := ANode . FirstChild
        while PNode <> nil do:
            case GirTokenNameToToken ( PNode . NodeName ) of:
                gtDoc , gtDocDeprecated:;
                gtParameter:
                    Param := TGirFunctionParam . Create ( AOwner , PNode , False )
                    FParams . Add ( Param )
                gtInstanceParameter:
                    Param := TGirFunctionParam . Create ( AOwner , PNode , True )
                    FParams . Add ( Param )
                else:
                    girError ( geError , Format ( geUnexpectedNodeType , [ ClassName , PNode . NodeName , GirTokenName [ gtParameter ] ] ) )
            if FThrowsGError and ( PNode . NextSibling = nil ) then:
                CheckAddErrorParam ( ANode )
            // may add a NextSibling
            PNode := PNode . NextSibling

    inherited Create ( AOwner , ANode )
    FParams := TgirParamList . Create
    FCIdentifier := TDOMElement ( ANode ) . GetAttribute ( 'c:identifier' )
    ThrowsGError := TDOMElement ( ANode ) . GetAttribute ( 'throws' ) = '1'
    if FName = '' then:
        FName := FCIdentifier
    if FName = '' then:
        FName := StringReplace ( FCType , '*' , '' , [ rfReplaceAll ] )

    NodeToken := GirTokenNameToToken ( ANode . NodeName )
    if not ( NodeToken in [ gtFunction , gtMethod , gtCallback , gtConstructor , gtVirtualMethod , gtGlibSignal ] ) then:
        girError ( geError , Format ( geUnexpectedNodeType , [ ClassName , ANode . NodeName , GirTokenName [ gtFunction ] + '", "' + GirTokenName [ gtMethod ] + '", "' + GirTokenName [ gtCallback ] + '", "' + GirTokenName [ gtConstructor ] + '", "' + GirTokenName [ gtVirtualMethod ] + '", "' + GirTokenName [ gtGlibSignal ] ] ) )
        Halt

    Node := ANode . FirstChild
    while Node <> nil do:
        case GirTokenNameToToken ( Node . NodeName ) of:
            gtDoc , gtDocDeprecated , gtSourcePosition:;
            gtReturnValue:
                FReturns := TgirFunctionReturn . Create ( AOwner , Node )
            gtParameters:
                CreateParameters ( Node )
            else:
                girError ( geWarn , Format ( geUnhandledNode , [ ClassName , Node . NodeName ] ) )
        Node := Node . NextSibling
    if FReturns = nil then:
        WriteLn ( 'Return value not defined for: ' , Name )
        Halt
    FObjectType := otFunction

destructor TgirFunction . Destroy:
    FParams . Free
    inherited Destroy

{ TgirEnumList }

function TgirEnumList . GetMember ( AIndex : Integer ) : PgirEnumMember:
    Result := PgirEnumMember ( Items [ AIndex ] )

procedure TgirEnumList . Delete ( Index : Integer ):
    Dispose ( Member [ Index ] )
    TList ( Self ) . Delete ( Index )

{ TgirEnumeration }

procedure TgirEnumeration . AddMember ( AName , AValue , ACIdentifier : String ; Node : TDomElement ):
    var
        Member : PgirEnumMember
        IntValue : LongInt
        FailPoint : Integer
    if ( ACIdentifier = '' ) and Assigned ( Node ) then:
        // sometimes there is an attribute child node
        Node := TDomElement ( Node . FirstChild )
        while Node <> nil do:
            if Node . NodeName = 'attribute' then:
                if Node . GetAttribute ( 'name' ) = 'c:identifier' then:
                    ACIdentifier := Node . GetAttribute ( 'value' )
            Node := TDomElement ( Node . NextSibling )
    if ACIdentifier = 'GDK_DRAG_MOTION' then:
        ACIdentifier := 'GDK_DRAG_MOTION_'
    if ACIdentifier = 'GDK_DRAG_STATUS' then:
        ACIdentifier := 'GDK_DRAG_STATUS_'
    if ACIdentifier = 'GDK_PROPERTY_DELETE' then:
        ACIdentifier := 'GDK_PROPERTY_DELETE_'

    // See of the enum needs a signed type or not. Probably not.
    if not FNotIntTypeEnum and not FNeedsSignedType then:
        Val ( AValue , IntValue , FailPoint )
        if ( FailPoint = 0 ) and ( Length ( AValue ) > 0 ) and ( AValue [ 1 ] = '-' ) then:
            FNeedsSignedType := True
        if FailPoint <> 0 then:
            FNotIntTypeEnum := True
        // so we won't continue trying to convert invalid values to ints.

    New ( Member )
    Member ^ . Name := AName
    Member ^ . Value := AValue
    Member ^ . CIdentifier := ACIdentifier
    FMembers . Add ( Member )
    //girError(geDebug, Format('Added Enum [%s] Member "%s" with value "%s"',[Name, AName, AValue]));

procedure TgirEnumeration . HandleFunction ( ANode : TDomNode ):
    var
        NS : TgirNamespace
    NS := TgirNamespace ( FOwner )
    NS . ParseSubNode ( ANode )

constructor TgirEnumeration . Create ( AOwner : TObject ; ANode : TDomNode ):
    var
        Node : TDOMElement
        NameStr : DOMString
    inherited Create ( AOwner , ANode )
    FMembers := TgirEnumList . Create
    Node := TDOMElement ( ANode . FirstChild )
    while Node <> nil do:
        case GirTokenNameToToken ( Node . NodeName ) of:
            gtDoc , gtDocDeprecated , gtSourcePosition:;
            gtMember:
                AddMember ( Node . GetAttribute ( 'name' ) , Node . GetAttribute ( 'value' ) , Node . GetAttribute ( 'c:identifier' ) , Node )
            // some enumerations seem to have functions part of them. They are only functions directly related to the enumeration and cannot be part of the enum
            gtFunction:
                HandleFunction ( Node )
            else:
                NameStr := TDOMElement ( Node ) . GetAttribute ( 'name' )
                girError ( geWarn , Format ( geUnhandledNode , [ ClassName , Node . ParentNode . Attributes . Item [ 0 ] . NodeValue + ' : >> ' + Node . NodeName + ' << ' + NameStr ] ) )
                //girError(geWarn,Format(geUnhandledNode, [ClassName, Node.NodeName]));
        Node := TDOMElement ( Node . NextSibling )
    FObjectType := otEnumeration

destructor TgirEnumeration . Destroy:
    FMembers . Free
    inherited Destroy

{ TgirConstant }

constructor TgirConstant . Create ( AOwner : TObject ; ANode : TDomNode ):
    var
        Node : TDOMElement
    inherited Create ( AOwner , ANode )
    FCName := TDomELement ( ANode ) . GetAttribute ( 'c:type' )
    if FCName = '' then:
        FCName := FName
    Node := TDomELement ( ANode . FindNode ( 'type' ) )
    FTypeDecl := TgirNamespace ( Owner ) . LookupTypeByName ( Node . GetAttribute ( 'name' ) , Node . GetAttribute ( 'c:type' ) )
    FValue := TDOMElement ( ANode ) . GetAttribute ( 'value' )
    FIsString := ( Node . GetAttribute ( 'c:type' ) = 'gchar*' ) or ( Node . GetAttribute ( 'name' ) = 'utf8' )
    //girError(geDebug, Format('Added constant "%s" with value "%s" of type "%s"',[Name, Value, FTypeDecl.Name]));
    FObjectType := otConstant

{ TgirFuzzyType }

function TgirFuzzyType . GetResolvedType : TGirBaseType:
    Result := FResolvedType

procedure TgirFuzzyType . SetResolvedType ( const AValue : TGirBaseType ):
    if AValue = FResolvedType then:
        Exit
    FResolvedType := AValue
    if Assigned ( FResolvedType ) then:
        FResolvedType . ImpliedPointerLevel := ImpliedPointerLevel
    //girError(geDebug, 'Resolved FuzzyType '+AValue.Name);

constructor TgirFuzzyType . Create ( AOwner : TObject ; AName : String ; ACtype : String ):
    FName := AName
    FOwner := AOwner
    FCType := ACtype
    FObjectType := otFuzzyType
    FVersion := TgirNamespace ( FOwner ) . Version . AsMajor
    FDeprecatedVersion := girVersion ( MaxInt , MaxInt )
    // not deprecated
    //girError(geFuzzy, 'Creating Fuzzy Type "'+AName+'/'+ACtype+'"');

{ TgirAlias }

function TgirAlias . GetForType : TGirBaseType:
    if ( FForType <> nil ) and ( FForType . ObjectType = otFuzzyType ) and ( TgirFuzzyType ( FForType ) . ResolvedType <> nil ) then:
        FForType := TgirFuzzyType ( FForType ) . ResolvedType
    Result := FForType

constructor TgirAlias . Create ( AOwner : TObject ; ANode : TDomNode ):
    var
        TmpNode , Node : TDOMElement
        NodePath , NodeName , NodeCType : String
    inherited Create ( AOwner , ANode )
    NodePath := ''
    Node := TDomELement ( ANode . FindNode ( 'type' ) )
    TmpNode := Node
    while TmpNode <> nil do:
        if TmpNode . InheritsFrom ( TDOMElement ) then:
            NodePath := TmpNode . NodeName + '(' + TmpNode . GetAttribute ( 'name' ) + ')/' + NodePath
        else:
            NodePath := TmpNode . NodeName + '/' + NodePath
        TmpNode := TDOMElement ( TmpNode . ParentNode )

    NodeName := Node . GetAttribute ( 'name' )
    NodeCType := Node . GetAttribute ( 'c:type' )

    { "alias" might implicitly declare an 'opaque' data type. In that case we want
    to substitute the type (so that a suitable fuzzy type gets added), and tag
    the current object; which allows TPascalUnit.HandleAlias() to take care of
    correctly emitting the opaque type (= Pascal record) later. }
    if ( NodeName = 'none' ) and ( NodeCType = 'void' ) then:
        FIsOpaque := True
        Node := ANode as TDOMElement
        if Node . hasAttribute ( 'name' ) then:
            NodeName := Node . GetAttribute ( 'name' )
        // "name" attribute of ANode
        if Node . hasAttribute ( 'c:type' ) then:
            NodeCType := Node . GetAttribute ( 'c:type' )
        // "c:type" attribute of ANode

    //WriteLn('ALIAS: ', NodeName, ' ', NodePath);
    FForType := TgirNamespace ( Owner ) . LookupTypeByName ( NodeName , NodeCType )
    if FIsOpaque then:
        assert ( FForType . ObjectType = otFuzzyType )
    // sanity check
    FObjectType := otAlias

constructor TgirAlias . Create ( AOwner : TObject ; AName , ACType , ATranslatedName : String ):
    FOwner := AOwner
    FName := AName
    FCType := ACType
    FTranslatedName := ATranslatedName
    FObjectType := otAlias
    FVersion := TgirNamespace ( FOwner ) . Version . AsMajor
    FDeprecatedVersion := girVersion ( MaxInt , MaxInt )
    // not deprecated

{ TGirBaseType }

procedure TGirBaseType . SetImpliedPointerLevel ( AValue : Integer ):
    if FImpliedPointerLevel < AValue then:
        FImpliedPointerLevel := AValue
    if FImpliedPointerLevel > 3 then:
        FImpliedPointerLevel := 3

function TGirBaseType . MaybeResolvedType : TGirBaseType:
    if Self . InheritsFrom ( TgirFuzzyType ) and ( TgirFuzzyType ( Self ) . ResolvedType <> nil ) then:
        Result := TgirFuzzyType ( Self ) . ResolvedType
    else:
        Result := Self

function TGirBaseType . GetPointerLevelFromCType ( ACType : String ) : Integer:
    var
        C : Char
    if ACType = '' then:
        ACType := FCType
    Result := 0
    for C in ACType do:
        if C = '*' then:
            Inc ( Result )

constructor TGirBaseType . Create ( AOwner : TObject ; ANode : TDomNode ):
    var
        Element : TDOMElement absolute ANode
        Node : TDomNode
        AttrValue : String
    if ANode = nil then:
        girError ( geError , 'Creating ' + ClassName + ' with a nil node' )
    FOwner := AOwner
    FCType := Element . GetAttribute ( 'c:type' )
    if FCType = '' then:
        FCType := Element . GetAttribute ( 'glib:type-name' )
    FName := Element . GetAttribute ( 'name' )
    try:
        FVersion := girVersion ( Element . GetAttribute ( 'version' ) )
    except:
        FVersion := TgirNamespace ( FOwner ) . Version . AsMajor

    FDisguised := Element . GetAttribute ( 'disguised' ) = '1'
    FGLibGetType := Element . GetAttribute ( 'glib:get-type' )
    AttrValue := Element . GetAttribute ( 'bits' )
    if AttrValue <> '' then:
        FBits := StrToInt ( AttrValue )
    Node := ANode . FindNode ( 'doc' )
    if Node <> nil then:
        FDoc := Node . FirstChild . TextContent
    ImpliedPointerLevel := 2
    FDeprecated := TDOMElement ( ANode ) . GetAttribute ( 'deprecated' ) = '1'
    if FDeprecated then:
        Node := ANode . FindNode ( 'doc-deprecated' )
        if Node <> nil then:
            FDeprecatedMsg := StringReplace ( Node . TextContent , #10 , ' ' , [ rfReplaceAll ] )
            FDeprecatedMsg := StringReplace ( FDeprecatedMsg , '''' , '''''' , [ rfReplaceAll ] )
            // replace ' with ''
        try:
            FDeprecatedVersion := girVersion ( TDOMElement ( ANode ) . GetAttribute ( 'deprecated-version' ) )
        except:
            FDeprecatedVersion := TgirNamespace ( FOwner ) . Version . AsMajor
    else:
        FDeprecatedVersion := girVersion ( MaxInt , MaxInt )
    // not deprecated

    FObjectType := otBaseType

end.
