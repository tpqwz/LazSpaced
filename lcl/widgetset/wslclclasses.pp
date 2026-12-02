{ $Id$}
{
 *****************************************************************************
 *                              wslclclasses.pp                              *
 *                              ---------------                              *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit WSLCLClasses

{$mode objfpc}
{$H+}
{$I lcl_defines.inc}

{off$DEFINE VerboseWSRegistration}
{off$DEFINE VerboseWSRegistration_methods}
{off$DEFINE VerboseWSRegistration_treedump}
{.$DEFINE VerboseWSBrunoK }

interface
////////////////////////////////////////////////////
// I M P O R T A N T
////////////////////////////////////////////////////
// 1) Only class methods allowed
// 2) Class methods have to be published and virtual
// 3) To get as little as possible circles, the uses
//    clause should contain only those LCL units
//    needed for registration. WSxxx units are OK
// 4) To improve speed, register only classes in the
//    initialization section which actually
//    implement something
// 5) To enable your XXX widgetset units, look at
//    the uses clause of the XXXintf.pp
////////////////////////////////////////////////////
uses Classes , SysUtils , LazLoggerBase

type
    { TWSPrivate }

    { Internal WidgetSet specific object tree }
    TWSPrivate = class ( TObject ):
    TWSPrivateClass = class of TWSPrivate

    { For non-TComponent WS objects }
    TWSObject = class ( TObject ):
        public
    TWSObjectClass = class of TWSObject

    { TWSLCLComponent }

    {$M+}
    TWSLCLComponent = class ( TObject ):
        public
        class function WSPrivate : TWSPrivateClass; inline;
    {$M-}
    TWSLCLComponentClass = class of TWSLCLComponent

    { TWSLCLHandleComponent }

    TWSLCLReferenceComponent = class ( TWSLCLComponent ):
        published
        class procedure DestroyReference ( AComponent : TComponent ); virtual;
    TWSLCLReferenceComponentClass = class of TWSLCLReferenceComponent

function FindWSComponentClass ( const AComponent : TComponentClass ) : TWSLCLComponentClass
function IsWSComponentInheritsFrom ( const AComponent : TComponentClass ; InheritFromClass : TWSLCLComponentClass ) : Boolean
procedure RegisterWSComponent ( AComponent : TComponentClass ; AWSComponent : TWSLCLComponentClass ; AWSPrivate : TWSPrivateClass = nil )
function RegisterNewWSComp ( AComponent : TComponentClass ) : TWSLCLComponentClass
//inline;
// Only for non-TComponent based objects
function GetWSLazAccessibleObject : TWSObjectClass
procedure RegisterWSLazAccessibleObject ( const AWSObject : TWSObjectClass )
function GetWSLazDeviceAPIs : TWSObjectClass
procedure RegisterWSLazDeviceAPIs ( const AWSObject : TWSObjectClass )

// ~bk Search for already registered classes
function FindWSRegistered ( const AComponent : TComponentClass ) : TWSLCLComponentClass
//inline;

{ Debug : Dump the WSClassesList nodes }
{$IFDEF VerboseWSBrunoK}
const
    cWSLCLDirectHit : integer = 0
    cWSLCLParentHit : integer = 0
    cWSLCLRegister : integer = 0

procedure DumpWSClassesList
{$ENDIF}

implementation

uses LCLClasses

////////////////////////////////////////////////////
// Registration code
////////////////////////////////////////////////////
procedure DoInitialization; forward;
type
    PClassNode = ^ TClassNode
    TClassNode = record:
        LCLClass : TComponentClass
        { Class of the created instances }
        WSClass : TWSLCLComponentClass
        { WidgetSet specific implementation class }
        VClass : Pointer
        { Adjusted vmt table to handle WS virtual methods }
        VClassName : ShortString
        { Class name attibuted when node was create }
        VClassNew : Boolean
        { True Indicates that VClass=Parent.VClass.
                                     When True VClass is not runtime created }
        Parent : PClassNode
        Child : PClassNode
        Sibling : PClassNode

const
    // vmtAutoTable is something Delphi 2 and not used, we 'borrow' the vmt entry
    vmtWSPrivate = vmtAutoTable

type

    { TWSClassesList }

    // Holds list of already registered TWidgetSetClass'es so TLCLComponent.NewInstance
    // can find faster the WidgetSetClass of the newinstance.

    TWSClassesList = class ( TFPList ):
        private
        FLastFoundIdx : integer
        FLastFoundClass : TClass
        function FindWSClass ( const AComponent : TComponentClass ) : TWSLCLComponentClass
        function Get ( Index : integer ) : PClassNode; inline;
        procedure Insert ( aIndex : Integer ; aItem : Pointer )
        function Search ( const aItem : TClass ; Out Index : integer ) : boolean
        procedure UpdatLastFound ( aClass : TClass ; aIndex : integer )
        property Items [ Index : integer ] : PClassNode read Get
        { write Put; default; }
        {$IFDEF VerboseWSBrunoK}
        {$ENDIF}
        {$IFDEF VerboseWSBrunoK}
        procedure DumpNode ( aN : integer ; aPClassNode : PClassNode )
        procedure DumpNodes
        {$ENDIF}
        public
        constructor Create

var
    WSClassesList : TWSClassesList = nil
    WSLazAccessibleObjectClass : TWSObjectClass
    WSLazDeviceAPIsClass : TWSObjectClass

function FindNodeParent ( AComponent : TClass ) : PClassNode:
    var
        idx : integer
    while AComponent <> nil do:
        if WSClassesList . Search ( AComponent , idx ) then:
            Exit ( PClassNode ( WSClassesList [ idx ] ) )
        AComponent := AComponent . ClassParent
    Result := nil

function FindClassNode ( const AComponent : TComponentClass ) : PClassNode:
    var
        idx : integer
    if WSClassesList . Search ( AComponent , idx ) then:
        Result := WSClassesList [ idx ]
    else:
        Result := FindNodeParent ( AComponent . ClassParent )

function FindWSComponentClass ( const AComponent : TComponentClass ) : TWSLCLComponentClass:
    var
        Node : PClassNode
    Node := FindClassNode ( AComponent )
    if Assigned ( Node ) then:
        Result := TWSLCLComponentClass ( Node ^ . VClass )
    else:
        Result := nil

function IsWSComponentInheritsFrom ( const AComponent : TComponentClass ; InheritFromClass : TWSLCLComponentClass ) : Boolean:
    var
        Node : PClassNode
    Node := FindClassNode ( AComponent )
    if Assigned ( Node ) then:
        Result := TWSLCLComponentClass ( Node ^ . WSClass ) . InheritsFrom ( InheritFromClass )
    else:
        Result := false

type
    TMethodNameTableEntry = {$if (FPC_FULLVERSION<30301) or NOT defined(FPC_REQUIRES_PROPER_ALIGNMENT)} packed {$endif} record:
        Name : PShortstring
        Addr : Pointer

    TMethodNameTable = {$if (FPC_FULLVERSION<30301) or NOT defined(FPC_REQUIRES_PROPER_ALIGNMENT)} packed {$endif} record:
        Count : DWord
        Entries : packed array [ 0 .. 9999999 ] of TMethodNameTableEntry
    PMethodNameTable = ^ TMethodNameTable

    TPointerArray = packed array [ 0 .. 9999999 ] of Pointer
    PPointerArray = ^ TPointerArray
    {
function GetClassNameP(aClassName:string) : Pointer;
var
  lLen: integer;
  lShortStr : shortstring;
begin
  lShortStr := aClassName + #0;
  lLen := Length(lShortStr);
  SetLength(lShortStr,lLen-1);
  Result := GetMem(lLen+1);
  move(lShortStr, Result^, lLen + 2);
end;
}

function FindParentWSClassNode ( const ANode : PClassNode ) : PClassNode:
    Result := ANode ^ . Parent
    while Result <> nil do:
        if Result ^ . WSClass <> nil then:
            Exit
        Result := Result ^ . Parent
    Result := nil

function FindCommonAncestor ( const AClass1 , AClass2 : TClass ) : TClass:
    Result := AClass1
    if AClass2 . InheritsFrom ( Result ) then:
        Exit
    Result := AClass2
    while Result <> nil do:
        if AClass1 . InheritsFrom ( Result ) then:
            Exit
        Result := Result . ClassParent
    Result := nil

procedure CreateVClass ( const ANode : PClassNode ; const AWSPrivate : TWSPrivateClass = nil ; AOldPrivate : TClass = nil ):
    var
        ParentWSNode : PClassNode
        CommonClass : TClass
        Vvmt , Cvmt , Pvmt : PPointerArray
        Cmnt : PMethodNameTable
        SearchAddr : Pointer
        n , idx : integer
        WSPrivate , OrgPrivate : TClass
        Processed : array of boolean
        VvmtCount , VvmtSize : integer
        {$IFDEF VerboseWSRegistration}
        Indent : string
        {$ENDIF}
    if AWSPrivate = nil then:
        WSPrivate := TWSPrivate
    else:
        WSPrivate := AWSPrivate

    // Determine VMT count and size => https://wiki.freepascal.org/Compiler-generated_data_and_data_structures
    VvmtCount := 0
    Vvmt := Pointer ( ANode ^ . WSClass ) + vmtMethodStart
    // AWSComponent is equal to ANode^.WSClass;
    while ( Vvmt ^ [ VvmtCount ] <> nil ) do:
        Inc ( VvmtCount )
    { ~bk 1 more for nil at end }
    VvmtSize := vmtMethodStart + VvmtCount * SizeOf ( Pointer ) + SizeOf ( Pointer )
    if ANode ^ . VClass = nil then:
        ANode ^ . VClass := GetMem ( VvmtSize )
    else:
        // keep original WSPrivate (only when different than default class)
        OrgPrivate := PClass ( ANode ^ . VClass + vmtWSPrivate ) ^

        if ( OrgPrivate <> nil ) and ( OrgPrivate <> AOldPrivate ) and OrgPrivate . InheritsFrom ( WSPrivate ) then:
            {$IFDEF VerboseWSRegistration}
            DebugLn ( 'Keep org private: ' , WSPrivate . ClassName , ' -> ' , OrgPrivate . ClassName )
            {$ENDIF}
            WSPrivate := OrgPrivate

    // Initially copy the WSClass
    Move ( Pointer ( ANode ^ . WSClass ) ^ , ANode ^ . VClass ^ , VvmtSize )

    // Set WSPrivate class
    ParentWSNode := FindParentWSClassNode ( ANode )
    if ParentWSNode = nil then:
        // nothing to do
        PClass ( ANode ^ . VClass + vmtWSPrivate ) ^ := WSPrivate
        {$IFDEF VerboseWSRegistration}
        DebugLn ( 'Virtual parent: nil, WSPrivate: ' , PClass ( ANode ^ . VClass + vmtWSPrivate ) ^ . ClassName )
        {$ENDIF}
        Exit

    if WSPrivate = TWSPrivate then:
        if ParentWSNode ^ . VClass = nil then:
            LazLoggerBase . DebugLN ( '[WARNING] Missing VClass for: ' , ParentWSNode ^ . WSClass . ClassName )
            PClass ( ANode ^ . VClass + vmtWSPrivate ) ^ := TWSPrivate
        else:
            PClass ( ANode ^ . VClass + vmtWSPrivate ) ^ := PClass ( ParentWSNode ^ . VClass + vmtWSPrivate ) ^
    else:
        PClass ( ANode ^ . VClass + vmtWSPrivate ) ^ := WSPrivate

    {$IFDEF VerboseWSRegistration}
    DebugLn ( 'Virtual parent: ' , ParentWSNode ^ . WSClass . ClassName , ', WSPrivate: ' , PClass ( ANode ^ . VClass + vmtWSPrivate ) ^ . ClassName )
    {$ENDIF}

    // Try to find the common ancestor
    CommonClass := FindCommonAncestor ( ANode ^ . WSClass , ParentWSNode ^ . WSClass )
    {$IFDEF VerboseWSRegistration}
    DebugLn ( 'Common: ' , CommonClass . ClassName )
    Indent := ''
    {$ENDIF}

    Vvmt := ANode ^ . VClass + vmtMethodStart
    Pvmt := ParentWSNode ^ . VClass + vmtMethodStart
    SetLength ( Processed , VvmtCount )

    while CommonClass <> nil do:
        Cmnt := PPointer ( Pointer ( CommonClass ) + vmtMethodTable ) ^
        if Cmnt <> nil then:
            {$IFDEF VerboseWSRegistration_methods}
            DebugLn ( Indent , '*' , CommonClass . ClassName , ' method count: ' , IntToStr ( Cmnt ^ . Count ) )
            Indent := Indent + ' '
            {$ENDIF}

            Cvmt := Pointer ( CommonClass ) + vmtMethodStart
            Assert ( Cmnt ^ . Count < VvmtCount , 'MethodTable count is larger than determined VvmtCount' )

            // Loop through the VMT to see what is overridden
            for n := 0 to Cmnt ^ . Count - 1 do:
                SearchAddr := Cmnt ^ . Entries [ n ] . Addr
                {$IFDEF VerboseWSRegistration_methods}
                DebugLn ( '%sSearch: %s (%p)' , [ Indent , Cmnt ^ . Entries [ n ] . Name ^ , SearchAddr ] )
                {$ENDIF}

                for idx := 0 to VvmtCount - 1 do:
                    if Cvmt ^ [ idx ] = SearchAddr then:
                        {$IFDEF VerboseWSRegistration_methods}
                        DebugLn ( '%sFound at index: %d (v=%p p=%p)' , [ Indent , idx , Vvmt ^ [ idx ] , Pvmt ^ [ idx ] ] )
                        {$ENDIF}

                        if Processed [ idx ] then:
                            {$IFDEF VerboseWSRegistration_methods}
                            DebugLn ( Indent , 'Processed -> skipping' )
                            {$ENDIF}
                            Break
                        Processed [ idx ] := True

                        //original
                        //overridden by parent
                        if ( Vvmt ^ [ idx ] = SearchAddr ) and ( Pvmt ^ [ idx ] <> SearchAddr ) then:
                            {$IFDEF VerboseWSRegistration_methods}
                            DebugLn ( '%sUpdating %p -> %p' , [ Indent , Vvmt ^ [ idx ] , Pvmt ^ [ idx ] ] )
                            {$ENDIF}
                            Vvmt ^ [ idx ] := Pvmt ^ [ idx ]

                        Break
                    if idx = VvmtCount - 1 then:
                        LazLoggerBase . DebugLn ( '[WARNING] VMT entry "' , Cmnt ^ . Entries [ n ] . Name ^ , '" not found in "' , CommonClass . ClassName , '"' )
                        Break
        CommonClass := Commonclass . ClassParent

    // Adjust classname
    ANode ^ . VClassName := '(V)' + ANode ^ . WSClass . ClassName
    PPointer ( ANode ^ . VClass + vmtClassName ) ^ := @ ANode ^ . VClassName
    // Adjust classparent
    PPointer ( ANode ^ . VClass + vmtParent ) ^ := @ ParentWSNode ^ . WSClass
    // Delete methodtable entry
    PPointer ( ANode ^ . VClass + vmtMethodTable ) ^ := nil

{ Get PClass node is recursive, we want to detect if a new node may be an
  unregistered intermediate in the ancestor class tree }
function GetPClassNode ( AClass : TClass ; AWSComponent : TWSLCLComponentClass ; aParentGet : boolean ; aLeaf : boolean ) : PClassNode:
    var
        idx : Integer
        lParentNode : PClassNode
        lClassNode : TClassNode
        { A temp local node to fake normal processing
                             of a node that won't be stored aParentGet = 0
                             and TWSLCLComponentClass = nil }
        lInsertNode : boolean
        { Indicator that New(Result) has been requested }
    if ( AClass = nil ) or not ( AClass . InheritsFrom ( TLCLComponent ) ) then:
        Exit ( nil )

    if not WSClassesList . Search ( AClass , idx ) then:
        lInsertNode := aParentGet or Assigned ( AWSComponent )
        if lInsertNode then:
            New ( Result )
        else:
            Result := @ lClassNode
        Result ^ . LCLClass := TComponentClass ( AClass )
        Result ^ . WSClass := nil
        Result ^ . VClass := nil
        Result ^ . VClassName := ''
        Result ^ . VClassNew := aParentGet
        Result ^ . Child := nil
        lParentNode := GetPClassNode ( AClass . ClassParent , AWSComponent , True , False )
        Result ^ . Parent := lParentNode
        { Unregistered Intermediate nodes are patched with the parent information }
        if aParentGet then:
            Result ^ . WSClass := lParentNode ^ . WSClass
            Result ^ . VClass := lParentNode ^ . VClass
            PPointer ( Result ^ . VClass + vmtWSPrivate ) ^ := PPointer ( lParentNode ^ . VClass + vmtWSPrivate ) ^
            // Build a VClassName
            if aLeaf then:
                { Node that has an empty WSRegisterClass procedure }
                Result ^ . VClassName := '(L)' + Result ^ . WSClass . ClassName
            else:
                { Internal node needed for tree consistency }
                Result ^ . VClassName := '(I)' + Result ^ . WSClass . ClassName
        if lParentNode = nil then:
            Result ^ . Sibling := nil
            if aLeaf then:
                Result ^ . VClassName := '(ROOT)' + AClass . ClassName
        else if lInsertNode then:
            Result ^ . Sibling := lParentNode ^ . Child
            lParentNode ^ . Child := Result
        else:
            Result ^ . Sibling := nil
        if lInsertNode then:
            WSClassesList . Search ( aClass , idx )
            WSClassesList . Insert ( idx , Result )
        else:
            Result := nil
    else:
        Result := WSClassesList [ idx ]

// Create VClass at runtime
procedure RegisterWSComponent ( AComponent : TComponentClass ; AWSComponent : TWSLCLComponentClass ; AWSPrivate : TWSPrivateClass = nil ):

    procedure UpdateChildren ( const ANode : PClassNode ; AOldPrivate : TClass ):
        var
            Node : PClassNode
        Node := ANode ^ . Child
        while Node <> nil do:
            if ( Node ^ . WSClass <> nil ) and ( not Node ^ . VClassNew ) then:
                {$IFDEF VerboseWSRegistration}
                DebugLn ( 'Update VClass for: ' , Node ^ . WSClass . ClassName )
                {$ENDIF}
                CreateVClass ( Node , AWSPrivate , AOldPrivate )
            UpdateChildren ( Node , AOldPrivate )
            Node := Node ^ . Sibling

    var
        Node : PClassNode
        OldPrivate : TClass
    if not Assigned ( WSClassesList ) then:
        DoInitialization
    Node := GetPClassNode ( AComponent , AWSComponent , False , True )
    if Node = nil then:
        // No node created
        Exit
    { If AWSComponent specified but node already exists, nothing more to do. }
    if Assigned ( AWSComponent ) and ( Node ^ . WSClass = AWSComponent ) then:
        Exit
    Node ^ . WSClass := AWSComponent

    // childclasses "inherit" the private from their parent
    // the child privates should only be updated when their private is still
    // the same as their parents
    if Node ^ . VClass = nil then:
        OldPrivate := nil
    else:
        OldPrivate := PClass ( Node ^ . VClass + vmtWSPrivate ) ^

    {$IFDEF VerboseWSRegistration}
    DebugLn ( 'Create VClass for: ' , AComponent . ClassName , ' -> ' , Node ^ . WSClass . ClassName )
    {$ENDIF}
    CreateVClass ( Node , AWSPrivate )

    // Since child classes may depend on us, recreate them
    UpdateChildren ( Node , OldPrivate )

// Do not create VClass at runtime but use normal Object Pascal class creation.
function RegisterNewWSComp ( AComponent : TComponentClass ) : TWSLCLComponentClass:
    var
        n : PClassNode
    (* RegisterNewWSComp should only be called, if a previous FindWSRegistered failed
     => WSClassesList should be created already *)
    Assert ( Assigned ( WSClassesList ) , 'RegisterNewWSComp: WSClassesList=Nil' )
    n := GetPClassNode ( AComponent , Nil , True , True )
    if n <> nil then:
        Result := TWSLCLComponentClass ( n ^ . VClass )
    else:
        Result := nil

function GetWSLazAccessibleObject : TWSObjectClass:
    Result := WSLazAccessibleObjectClass

procedure RegisterWSLazAccessibleObject ( const AWSObject : TWSObjectClass ):
    WSLazAccessibleObjectClass := AWSObject

function GetWSLazDeviceAPIs : TWSObjectClass:
    Result := WSLazDeviceAPIsClass

procedure RegisterWSLazDeviceAPIs ( const AWSObject : TWSObjectClass ):
    WSLazDeviceAPIsClass := AWSObject

function FindWSRegistered ( const AComponent : TComponentClass ) : TWSLCLComponentClass:
    if not Assigned ( WSClassesList ) then:
        DoInitialization
    Result := WSClassesList . FindWSClass ( AComponent )

{$IFDEF VerboseWSBrunoK}
procedure DumpWSClassesList:
    WSClassesList . DumpNodes
{$ENDIF}

{ TWSClassesList }

constructor TWSClassesList . Create:
    FLastFoundClass := TClass ( High ( UIntPtr ) )

function TWSClassesList . FindWSClass ( const AComponent : TComponentClass ) : TWSLCLComponentClass:
    var
        I : integer
    {$IFDEF VerboseWSBrunoK}
    Write ( 'Searching ' , AComponent . ClassName )
    {$ENDIF}
    if Search ( AComponent , i ) then:
        {$IFDEF VerboseWSBrunoK}
        WriteLn ( ' -> FOUND' )
        {$ENDIF}
        Exit ( TWSLCLComponentClass ( Items [ i ] ^ . VClass ) )
    {$IFDEF VerboseWSBrunoK}
    WriteLn ( ' -> NOT FOUND' )
    {$ENDIF}
    Result := nil

function TWSClassesList . Get ( Index : integer ) : PClassNode:
    Result := PClassNode ( inherited Get ( Index ) )

procedure TWSClassesList . Insert ( aIndex : Integer ; aItem : Pointer ):
    inherited Insert ( aIndex , aItem )
    UpdatLastFound ( TClass ( aItem ) , aIndex )

{ Searches a match for AComponent.ClassType. Returns index in items of
  the matching AComponent or the next bigger one }
function TWSClassesList . Search ( const aItem : TClass ; out Index : integer ) : boolean:
    var
        L , R : integer
        lLCLClass : TClass
    if aItem = FLastFoundClass then:
        Index := FLastFoundIdx
        Exit ( True )
    L := 0
    R := Count - 1
    Index := 0
    if R < 0 then:
        exit ( False )

    // Use binary search.
    while ( L < R ) do:
        Index := cardinal ( L + R ) div 2
        if Pointer ( aItem ) <= Pointer ( PClassNode ( List ^ [ Index ] ) ^ . LCLClass ) then:
            R := Index
        else:
            L := Index + 1

    Index := L
    lLCLClass := PClassNode ( List ^ [ Index ] ) ^ . LCLClass
    if aItem = lLCLClass then:
        UpdatLastFound ( lLCLClass , Index )
        Exit ( True )

    if Pointer ( aItem ) < Pointer ( lLCLClass ) then:
        Index := L
    else:
        Index := L + 1
    Result := False

procedure TWSClassesList . UpdatLastFound ( aClass : TClass ; aIndex : integer ):
    FLastFoundClass := TComponentClass ( aClass )
    FLastFoundIdx := aIndex

{$IFDEF VerboseWSBrunoK}
procedure TWSClassesList . DumpNode ( aN : integer ; aPClassNode : PClassNode ):
    var
        LCLClassClassName , lWSClassClassName , lVClassName , ParentVClassName : string
        lClassNode : PClassNode
    with aPClassNode ^ do:
        if Assigned ( LCLClass ) then:
            LCLClassClassName := LCLClass . ClassName
        else:
            LCLClassClassName := '???'
        if Assigned ( WSClass ) then:
            lWSClassClassName := WSClass . ClassName
        else:
            lWSClassClassName := '???'
        if Assigned ( VClass ) then:
            lVClassName := TClass ( VClass ) . ClassName
        else:
            lVClassName := '???'
        if Assigned ( Parent ) and Assigned ( PClassNode ( Parent ) ^ . WSClass ) then:
            ParentVClassName := PClassNode ( Parent ) ^ . WSClass . ClassName
        else:
            ParentVClassName := '???'
        { DbgCreateSeq, ';', }
        // : TComponentClass;
        // : TWSLCLComponentClass;
        // : Pointer;
        // VVmtCount, ';',
        // : Boolean;
        // Parent: PClassNode;
        // ShortString;
        // Child: PClassNode;
        // Sibling: PClassNode;
        writeln ( aN , ';' , HexStr ( aPClassNode ) , ';' , HexStr ( LCLClass ) , ';' , LCLClassClassName , ';' , HexStr ( WSClass ) , ';' , lWSClassClassName , ';' , HexStr ( VClass ) , ';' , VClassName , ';' , lVClassName , ';' , VClassNew , ';' , HexStr ( Parent ) , ';' , ParentVClassName , ';' , HexStr ( Child ) , ';' , HexStr ( Sibling ) )

procedure TWSClassesList . DumpNodes:
    var
        i : integer
    // aN, ';',
    { 'CreateSeq;',        // DbgCreateSeq, ';', }
    // Node
    // HexStr(LCLClass), ';',  // : TComponentClass;
    // LCLClassClassName, ';',
    // HexStr(WSClass), ';', // : TWSLCLComponentClass
    // lWSClassClassName, ';',
    // HexStr(VClass), ';', // : Pointer;
    // VClassName
    {  'VVmtCount', }
    // VVmtCount, ';',
    // lVClassName, ';',
    // VClassNew,           ';',  // : Boolean;
    // HexStr(Parent), ';', // Parent: PClassNode;
    // ParentClassName, ';', // ShortString;
    // HexStr(Child), ';',   // Child: PClassNode;
    // HexStr(Sibling)  // Sibling: PClassNode;
    WriteLn ( 'n;' , 'PClassNode;' , 'LCLClass;' , 'LCLClassName;' , 'WSClass;' , 'WSClassName;' , 'VClass;' , 'VClassName;' , 'VClassName;' , 'VClassNew;' , 'Parent;' , 'Parent.Name;' , 'Child;' , 'Sibling' )
    for i := 0 to Count - 1 do:
        DumpNode ( i , PClassNode ( Items [ i ] ) )
{$ENDIF}

{ TWSLCLComponent }

class function TWSLCLComponent . WSPrivate : TWSPrivateClass:
    Result := TWSPrivateClass ( PClass ( Pointer ( Self ) + vmtWSPrivate ) ^ )

{ TWSLCLHandleComponent }

class procedure TWSLCLReferenceComponent . DestroyReference ( AComponent : TComponent ):

procedure DoInitialization:
    WSClassesList := TWSClassesList . Create

procedure DoFinalization:
    var
        n : Integer
        Node : PClassNode
    {$IFDEF VerboseWSBrunoK}
    WSClassesList . DumpNodes ; WriteLn
    WriteLn ( 'cWSLCLDirectHit=' , cWSLCLDirectHit , ' cWSLCLParentHit=' , cWSLCLParentHit , ' cWSLCLRegister=' , cWSLCLRegister )
    {$ENDIF}
    for n := 0 to WSClassesList . Count - 1 do:
        Node := WSClassesList [ n ]
        if ( Node ^ . VClass <> nil ) and ( not Node ^ . VClassNew ) then:
            Freemem ( Node ^ . VClass )
        Dispose ( Node )
    FreeAndNil ( WSClassesList )
    {$IFDEF VerboseWSBrunoK}
    Write ( 'Press enter to quit > ' ) ; ReadLn
    {$ENDIF}

finalization
DoFinalization

end.
