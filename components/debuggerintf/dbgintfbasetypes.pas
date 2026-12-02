unit DbgIntfBaseTypes
(*                 DebuggerTypes

  Basic types for any Pascal debugger. (not just IDE)

*)
{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , LazDebuggerIntfBaseTypes

type
    (* TDBGPtr
     datatype pointing to data on the target
  *)
    TDBGPtr = LazDebuggerIntfBaseTypes . TDBGPtr
    PDBGPtr = LazDebuggerIntfBaseTypes . PDBGPtr
    TDBGPtrArray = LazDebuggerIntfBaseTypes . TDBGPtrArray

    (* TDbgSymbolKind
     Enum of types that a value can have.
  *)

    // undefined type
    // Not a value, but a type description
    //skUser,          // userdefined type, this sym refers to another sym defined elswhere
    //--------------------------------------------------------------------------
    // the main exe/dll, containing all other syms
    // contains syms defined in this unit
    // an actual procedure, with an address // NOT just the type of a procedure
    // a variable containing (a reference to a) procedure (some debuggers may return skProcedure)
    //--------------------------------------------------------------------------
    //----------------- Basic types, these cannot have references or children
    // Any of the below (in this group), the dbg does not know more detailed
    // FpDebug only: a DW_TAG_variant_part
    //--------------------------------------------------------------------------
    // Variable holding an enum / enum type
    // a single element from an enum
    //--------------------------------------------------------------------------
    // the address member is the relative location within the
    // structure: type TFoo=object end; // may also be reported as record
    //--------------------------------------------------------------------------
    //--------------------------------------------------------------------------
    // the Address member is the register number
    //--------------------------------------------------------------------------
    // untyped data at an address (differs from pointer, when being typecasted)
    TDbgSymbolKind = ( skNone , skType , skInstance , skUnit , skProcedure , skFunction , skProcedureRef , skFunctionRef , skSimple , skPointer , skInteger , skCardinal , skBoolean , skChar , skFloat , skString , skAnsiString , skCurrency , skVariant , skVariantPart , skWideString , skEnum , skEnumValue , skSet , skRecord , skObject , skClass , skInterface , skArray , skRegister , skAddress )

implementation

end.
