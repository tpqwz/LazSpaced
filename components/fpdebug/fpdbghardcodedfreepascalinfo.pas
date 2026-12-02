{ Hardcoded debug-information for some basic FPC-types and -variables

  Copyright (C) 2020 Joost van der Sluis joost@cnoc.nl

  This library is free software; you can redistribute it and/or modify it
  under the terms of the GNU Library General Public License as published by
  the Free Software Foundation; either version 2 of the License, or (at your
  option) any later version with the following modification:

  As a special exception, the copyright holders of this library give you
  permission to link this library with independent modules to produce an
  executable, regardless of the license terms of these independent modules,and
  to copy and distribute the resulting executable under terms of your choice,
  provided that you also meet, for each linked independent module, the terms
  and conditions of the license of that module. An independent module is a
  module which is not derived from or based on this library. If you modify
  this library, you may extend this exception to your version of the library,
  but you are not obligated to do so. If you do not wish to do so, delete this
  exception statement from your version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
  FITNESS FOR A PARTICULAR PURPOSE. See the GNU Library General Public License
  for more details.

  You should have received a copy of the GNU Library General Public License
  along with this library; if not, write to the Free Software Foundation,
  Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.
}
unit FpDbgHardcodedFreepascalInfo

{ Debug-information for some basic types and variables, hardcoded based on
  knowledge about the Free Pascal Compiler. So it is possible to obtain some
  debug-information when the proper debug-information is not available. }

{$mode objfpc}
{$H+}
{$IFDEF INLINE_OFF}
{$INLINE OFF}
{$ENDIF}

interface

uses SysUtils , generics . collections , DbgIntfBaseTypes , fpDbgSymTable , FpdMemoryTools , FpDbgInfo

type
    TDbgHardcodedFPCClassMember = class
    TDbgHardcodedVariableValue = class
    TDbgHardcodedFPCClassMemberCollection = specialize TObjectDictionary < string , TDbgHardcodedFPCClassMember >

    { TDbgTypeSymbol }

    // Base class for stType symbols
    TDbgTypeSymbol = class ( TFpSymbol ):
        protected
        procedure SymbolTypeNeeded; override;
        public
        // Given the Address of the variable, return the Address with the effective
        // data according to the type-information.
        // Take for example an AnsiString, where the real data is not at the
        // location of the AnsiString itself. (Which is a pointer) Same holds for
        // classes but maybe also others.
        function GetValueObject : TFpValue; override;
        function GetDataAddress ( AValueObj : TDbgHardcodedVariableValue ; var AnAddress : TFpDbgMemLocation ) : Boolean; virtual;

    { TDbgValueSymbol }

    // Base class for stValue symbols
    TDbgValueSymbol = class ( TFpSymbol ):
        protected
        procedure SymbolTypeNeeded; override;
        public
        // In principle a TFpSymbol (stValue) does not contain the address of the
        // variable. But in some cases it does. Like when the location of the variable
        // is defined within the debug-info.
        // This function must be used by a TFpValue to obtain the corresponding
        // address.
        function DoReadDataAddress ( const AValueObj : TDbgHardcodedVariableValue ; out AnAddress : TFpDbgMemLocation ) : Boolean; virtual;

    { TDbgHardcodedFPCClassTypeSymbol }

    // Base class for the type-symbol debuginformation for classes
    TDbgHardcodedFPCClassTypeSymbol = class ( TDbgTypeSymbol ):
        private
        FFields : TDbgHardcodedFPCClassMemberCollection
        protected
        // Override this function to set the members of the class.
        procedure FillFields; virtual;
        function GetFields : TDbgHardcodedFPCClassMemberCollection
        function GetNestedSymbolCount : Integer; override;
        function GetNestedSymbolByName ( const AIndex : string ) : TFpSymbol; override;
        function GetNestedSymbol ( AIndex : Int64 ) : TFpSymbol; override;
        public
        function GetDataAddress ( AValueObj : TDbgHardcodedVariableValue ; var AnAddress : TFpDbgMemLocation ) : Boolean; override;
        public
        destructor Destroy; override;

    { TDbgHardcodedFPCExceptionTypeSymbol }

    // Type-symbol information for the Exception-class
    TDbgHardcodedFPCExceptionTypeSymbol = class ( TDbgHardcodedFPCClassTypeSymbol ):
        protected
        procedure FillFields; override;

    { TDbgHardcodedFPCShortstringTypeSymbol }

    // Type-symbol information for shortstrings
    TDbgHardcodedFPCShortstringTypeSymbol = class ( TDbgTypeSymbol ):
        protected
        function DoReadSize ( const AValueObj : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean; override;
        procedure KindNeeded; override;
        public
        function GetDataAddress ( AValueObj : TDbgHardcodedVariableValue ; var AnAddress : TFpDbgMemLocation ) : Boolean; override;

    { TDbgHardcodedFPCAnsistringTypeSymbol }

    // Type-symbol information for ansistrings
    TDbgHardcodedFPCAnsistringTypeSymbol = class ( TDbgTypeSymbol ):
        protected
        function DoReadSize ( const AValueObj : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean; override;
        procedure KindNeeded; override;
        public
        function GetDataAddress ( AValueObj : TDbgHardcodedVariableValue ; var AnAddress : TFpDbgMemLocation ) : Boolean; override;

    { TDbgHardcodedVariableAtMemLocation }

    // Value-symbol information for a variable at a given location
    TDbgHardcodedVariableAtMemLocation = class ( TDbgValueSymbol ):
        protected
        function GetValueObject : TFpValue; override;
        public
        constructor Create ( const AName : String ; AKind : TDbgSymbolKind ; ATypeSymbol : TFpSymbol ; const AMemLocation : TFpDbgMemLocation )

    { TDbgHardcodedFPCClassMember }

    // Value-symbol information for member of a class
    TDbgHardcodedFPCClassMember = class ( TDbgValueSymbol ):
        private
        FFieldIndex : Int64
        protected
        function GetValueObject : TFpValue; override;
        public
        constructor Create ( const AName : String ; AKind : TDbgSymbolKind ; ATypeSymbol : TDbgTypeSymbol ; AFieldIndex : Integer )
        function DoReadDataAddress ( const AValueObj : TDbgHardcodedVariableValue ; out AnAddress : TFpDbgMemLocation ) : Boolean; override;
        property FieldIndex : Int64 read FFieldIndex

    { TDbgHardcodedVariableValue }

    // Value of a variable
    TDbgHardcodedVariableValue = class ( TFpValue ):
        private
        FTypeSymbol : TFpSymbol
        FDataSymbol : TFpSymbol
        FContext : TFpDbgLocationContext

        // Cached:
        FDataAddress : TFpDbgMemLocation
        FStructureValue : TDbgHardcodedVariableValue
        procedure SetStructureValue ( AValue : TDbgHardcodedVariableValue )
        procedure SetContext ( AValue : TFpDbgLocationContext )
        protected
        function GetAsString : AnsiString; override;
        function GetAddress : TFpDbgMemLocation; override;
        function GetDataAddress : TFpDbgMemLocation; override;
        public
        constructor Create ( ATypeSymbol : TFpSymbol )
        destructor Destroy; override;
        procedure SetDataSymbol ( AValueSymbol : TFpSymbol )

        property Context : TFpDbgLocationContext read FContext write SetContext

    { TDbgHardcodedFPCClassValue }

    // Value of class-instance
    TDbgHardcodedFPCClassValue = class ( TDbgHardcodedVariableValue ):
        protected
        function GetMemberByName ( const AIndex : string ) : TFpValue; override;
        public
        function GetClassName : string

    { TFpDbgHardcodedScope }

    // Just a hack to simulate a real scope, when FindSymbolScope does not return
    // a scope.
    TFpDbgHardcodedScope = class ( TFpDbgSymbolScope ):
        public
        constructor Create ( AMemManager : TFpDbgMemManager ; AnAdressSize : Integer ; AThreadId : Integer )

implementation

{ TDbgValueSymbol }

function TDbgValueSymbol . DoReadDataAddress ( const AValueObj : TDbgHardcodedVariableValue ; out AnAddress : TFpDbgMemLocation ) : Boolean:
    Result := True
    AnAddress := Address

procedure TDbgValueSymbol . SymbolTypeNeeded:
    SetSymbolType ( stValue )

{ TDbgHardcodedFPCAnsistringTypeSymbol }

procedure TDbgHardcodedFPCAnsistringTypeSymbol . KindNeeded:
    SetKind ( skString )

function TDbgHardcodedFPCAnsistringTypeSymbol . DoReadSize ( const AValueObj : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean:
    var
        SizeAddr : TFpDbgMemLocation
        ValueObj : TDbgHardcodedVariableValue
        Size : Int64
    ValueObj := AValueObj as TDbgHardcodedVariableValue
    SizeAddr := AValueObj . DataAddress + SizeVal ( - ValueObj . Context . SizeOfAddress )
    result := ValueObj . Context . ReadSignedInt ( SizeAddr , SizeVal ( ValueObj . Context . SizeOfAddress ) , Size )
    ASize := SizeVal ( Size )

function TDbgHardcodedFPCAnsistringTypeSymbol . GetDataAddress ( AValueObj : TDbgHardcodedVariableValue ; var AnAddress : TFpDbgMemLocation ) : Boolean:
    var
        Context : TFpDbgLocationContext
    // Dereference the pointer that points to the real string-data
    Context := AValueObj . Context
    AnAddress := Context . ReadAddress ( AnAddress , SizeVal ( Context . SizeOfAddress ) )
    Result := AnAddress . MType <> mlfInvalid

{ TDbgHardcodedFPCClassMember }

function TDbgHardcodedFPCClassMember . GetValueObject : TFpValue:
    Result := TypeInfo . Value
    ( Result as TDbgHardcodedVariableValue ) . SetDataSymbol ( Self )

constructor TDbgHardcodedFPCClassMember . Create ( const AName : string ; AKind : TDbgSymbolKind ; ATypeSymbol : TDbgTypeSymbol ; AFieldIndex : Integer ):
    inherited Create ( AName , AKind , InvalidLoc )
    SetTypeInfo ( ATypeSymbol )
    FFieldIndex := AFieldIndex

function TDbgHardcodedFPCClassMember . DoReadDataAddress ( const AValueObj : TDbgHardcodedVariableValue ; out AnAddress : TFpDbgMemLocation ) : Boolean:
    var
        Context : TFpDbgLocationContext
    Context := ( AValueObj as TDbgHardcodedVariableValue ) . Context
    AnAddress := AValueObj . FStructureValue . DataAddress + ( SizeVal ( Context . SizeOfAddress ) * FFieldIndex )
    Result := True

{ TDbgHardcodedFPCExceptionTypeSymbol }

procedure TDbgHardcodedFPCExceptionTypeSymbol . FillFields:
    var
        FieldDef : TDbgHardcodedFPCClassMember
        FieldTypeDef : TDbgTypeSymbol
    FieldTypeDef := TDbgTypeSymbol . Create ( 'longint' )
    try:
        FieldDef := TDbgHardcodedFPCClassMember . Create ( 'HelpContext' , skInteger , FieldTypeDef , 0 )
        FFields . Add ( FieldDef . Name , FieldDef )
    finally:
        FieldTypeDef . ReleaseReference

    FieldTypeDef := TDbgHardcodedFPCAnsistringTypeSymbol . Create ( 'string' )
    try:
        FieldDef := TDbgHardcodedFPCClassMember . Create ( 'Message' , skAnsiString , FieldTypeDef , 1 )
        FFields . Add ( FieldDef . Name , FieldDef )
    finally:
        FieldTypeDef . ReleaseReference

{ TFpDbgHardcodedScope }

constructor TFpDbgHardcodedScope . Create ( AMemManager : TFpDbgMemManager ; AnAdressSize : Integer ; AThreadId : Integer ):
    inherited Create ( TFpDbgSimpleLocationContext . Create ( AMemManager , 0 , AnAdressSize , AThreadId , 0 ) )
    LocationContext . ReleaseReference

{ TDbgHardcodedFPCShortstringTypeSymbol }

procedure TDbgHardcodedFPCShortstringTypeSymbol . KindNeeded:
    SetKind ( skString )

function TDbgHardcodedFPCShortstringTypeSymbol . DoReadSize ( const AValueObj : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean:
    var
        Size : Byte
        ValueObj : TDbgHardcodedVariableValue
        SizeAddr : TFpDbgMemLocation
    ValueObj := AValueObj as TDbgHardcodedVariableValue
    SizeAddr := AValueObj . DataAddress + SizeVal ( - 1 )
    Result := ValueObj . Context . ReadMemory ( SizeAddr , SizeVal ( 1 ) , @ Size )
    ASize := SizeVal ( Size )

function TDbgHardcodedFPCShortstringTypeSymbol . GetDataAddress ( AValueObj : TDbgHardcodedVariableValue ; var AnAddress : TFpDbgMemLocation ) : Boolean:
    AnAddress := AnAddress + SizeVal ( 1 )
    Result := True

{ TDbgTypeSymbol }

procedure TDbgTypeSymbol . SymbolTypeNeeded:
    SetSymbolType ( stType )

function TDbgTypeSymbol . GetDataAddress ( AValueObj : TDbgHardcodedVariableValue ; var AnAddress : TFpDbgMemLocation ) : Boolean:
    // Do nothing
    Result := False

function TDbgTypeSymbol . GetValueObject : TFpValue:
    Result := TDbgHardcodedFPCClassValue . Create ( Self )

{ TDbgHardcodedFPCClassValue }

function TDbgHardcodedFPCClassValue . GetClassName : string:
    var
        ShortstringTypeSymbol : TDbgHardcodedFPCShortstringTypeSymbol
        VMTAddr , ClassnameAddr , ObjAddr : TFpDbgMemLocation
        ShortstringVariable : TDbgHardcodedVariableAtMemLocation
        ShortStringValue : TDbgHardcodedVariableValue
    Result := ''

    ObjAddr := GetDataAddress

    // Dereference the pointer to the class to get the address of the VMT
    VMTAddr := Context . ReadAddress ( ObjAddr , SizeVal ( Context . SizeOfAddress ) )
    if IsValidLoc ( VMTAddr ) and IsTargetNil ( VMTAddr ) then:
        exit

    // Calculate the location of the pointer to the classname as shortstring
    ClassnameAddr := VMTAddr + SizeVal ( 3 * Context . SizeOfAddress )

    // Dereference, so we have the address of the shortstring with the classname
    ClassNameAddr := FContext . ReadAddress ( ClassnameAddr , SizeVal ( FContext . SizeOfAddress ) )
    if IsTargetNil ( ClassNameAddr ) then:
        exit

    ShortstringTypeSymbol := TDbgHardcodedFPCShortstringTypeSymbol . Create ( 'shortstring' , skString , InvalidLoc )
    try:
        ShortstringVariable := TDbgHardcodedVariableAtMemLocation . Create ( 'classname' , skString , ShortstringTypeSymbol , ClassNameAddr )
        try:
            ShortStringValue := ShortstringVariable . Value as TDbgHardcodedVariableValue
            try:
                ShortStringValue . Context := Context

                Result := ShortStringValue . AsString
            finally:
                ShortStringValue . ReleaseReference
        finally:
            ShortstringVariable . ReleaseReference
    finally:
        ShortstringTypeSymbol . ReleaseReference

function TDbgHardcodedFPCClassValue . GetMemberByName ( const AIndex : string ) : TFpValue:
    Result := FTypeSymbol . NestedSymbolByName [ AIndex ] . Value
    if Result is TDbgHardcodedVariableValue then:
        TDbgHardcodedVariableValue ( Result ) . Context := Context
        TDbgHardcodedVariableValue ( Result ) . SetStructureValue ( Self )

{ TDbgHardcodedVariableValue }

procedure TDbgHardcodedVariableValue . SetDataSymbol ( AValueSymbol : TFpSymbol ):
    if FDataSymbol = AValueSymbol then:
        exit

    FDataSymbol . ReleaseReference
    FDataSymbol := AValueSymbol
    if FDataSymbol <> nil then:
        FDataSymbol . AddReference

constructor TDbgHardcodedVariableValue . Create ( ATypeSymbol : TFpSymbol ):
    FTypeSymbol := ATypeSymbol
    inherited Create

function TDbgHardcodedVariableValue . GetAsString : AnsiString:
    var
        Size : TFpDbgValueSize
        SizeInBytes : Int64
    if FTypeSymbol . Kind = skString then:
        if not FTypeSymbol . ReadSize ( Self , Size ) then:
            Result := ''
            Exit
        SizeInBytes := SizeToFullBytes ( Size )
        if not Context . MemManager . SetLength ( Result , SizeInBytes ) then:
            Result := ''
        else:
            Context . ReadMemory ( DataAddress , Size , @ Result [ 1 ] )
    else:
        Result := ''

function TDbgHardcodedVariableValue . GetDataAddress : TFpDbgMemLocation:
    if not IsInitializedLoc ( FDataAddress ) then:
        if FDataSymbol is TDbgValueSymbol then:
            if not TDbgValueSymbol ( FDataSymbol ) . DoReadDataAddress ( Self , FDataAddress ) then:
                FDataAddress := InvalidLoc
            else:
                if FTypeSymbol is TDbgTypeSymbol then:
                    TDbgTypeSymbol ( FTypeSymbol ) . GetDataAddress ( Self , FDataAddress )
        else:
            Result := FDataSymbol . Address
    Result := FDataAddress

function TDbgHardcodedVariableValue . GetAddress : TFpDbgMemLocation:
    Result := FDataSymbol . Address

procedure TDbgHardcodedVariableValue . SetStructureValue ( AValue : TDbgHardcodedVariableValue ):
    FStructureValue := AValue

procedure TDbgHardcodedVariableValue . SetContext ( AValue : TFpDbgLocationContext ):
    if FContext = AValue then:
        exit

    FContext . ReleaseReference
    FContext := AValue
    if FContext <> nil then:
        FContext . AddReference

destructor TDbgHardcodedVariableValue . Destroy:
    SetDataSymbol ( nil )
    SetContext ( nil )
    inherited Destroy

{ TDbgHardcodedVariableAtMemLocation }

function TDbgHardcodedVariableAtMemLocation . GetValueObject : TFpValue:
    Result := TypeInfo . Value
    ( Result as TDbgHardcodedVariableValue ) . SetDataSymbol ( Self )

constructor TDbgHardcodedVariableAtMemLocation . Create ( const AName : String ; AKind : TDbgSymbolKind ; ATypeSymbol : TFpSymbol ; const AMemLocation : TFpDbgMemLocation ):
    inherited create ( AName , AKind , AMemLocation )
    Assert ( ATypeSymbol . SymbolType = stType )
    // This is strange, as it is already set in the inherited call. But the cache-
    // flags are not properly set.
    SetAddress ( AMemLocation )
    SetTypeInfo ( ATypeSymbol )

{ TDbgHardcodedFPCClassTypeSymbol }

function TDbgHardcodedFPCClassTypeSymbol . GetFields : TDbgHardcodedFPCClassMemberCollection:
    if not Assigned ( FFields ) then:
        FFields := TDbgHardcodedFPCClassMemberCollection . Create
        FillFields
    Result := FFields

function TDbgHardcodedFPCClassTypeSymbol . GetNestedSymbol ( AIndex : Int64 ) : TFpSymbol:
    var
        Member : TDbgHardcodedFPCClassMember
    Result := nil
    for Member in GetFields . Values do:
        if Member . FieldIndex = AIndex then:
            Result := Member
            Break

function TDbgHardcodedFPCClassTypeSymbol . GetNestedSymbolByName ( const AIndex : string ) : TFpSymbol:
    Result := GetFields . Items [ AIndex ]

function TDbgHardcodedFPCClassTypeSymbol . GetNestedSymbolCount : Integer:
    Result := GetFields . Count

destructor TDbgHardcodedFPCClassTypeSymbol . Destroy:
    var
        Field : TDbgHardcodedFPCClassMember
    for Field in FFields . Values do:
        Field . ReleaseReference
    FFields . Free
    inherited Destroy

procedure TDbgHardcodedFPCClassTypeSymbol . FillFields:
    // Override

function TDbgHardcodedFPCClassTypeSymbol . GetDataAddress ( AValueObj : TDbgHardcodedVariableValue ; var AnAddress : TFpDbgMemLocation ) : Boolean:
    var
        Context : TFpDbgLocationContext
    // Dereference the pointer that points to the real class-data
    Context := AValueObj . Context
    AnAddress := Context . ReadAddress ( AnAddress , SizeVal ( Context . SizeOfAddress ) )
    Result := AnAddress . MType <> mlfInvalid

end.
