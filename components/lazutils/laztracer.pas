{
 *****************************************************************************
  This file is part of LazUtils.

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit LazTracer

{$mode objfpc}
{$H+}

interface

// LazUtils
uses Classes , SysUtils , AVL_Tree , LazLoggerBase , LazUtilities , LazUtilsStrConsts

type
    TStackTracePointers = array of Pointer
    TLineInfoCacheItem = record:
        Addr : Pointer
        Info : string
    PLineInfoCacheItem = ^ TLineInfoCacheItem

procedure RaiseGDBException ( const Msg : string )
procedure RaiseAndCatchException
function GetStackTrace ( UseCache : boolean ) : string
procedure GetStackTracePointers ( var AStack : TStackTracePointers )
function StackTraceAsString ( const AStack : TStackTracePointers ; UseCache : boolean ) : string
function GetLineInfo ( Addr : Pointer ; UseCache : boolean ) : string

implementation

var
    LineInfoCache : TAvlTree = nil

    {------------------------------------------------------------------------------
  procedure RaiseGDBException(const Msg: string);

  Raises an exception.
  Normally gdb does not catch fpc Exception objects, therefore this procedure
  raises a standard "division by zero" exception which is catched by gdb.
  This allows one to stop a program, without extra gdb configuration.
 ------------------------------------------------------------------------------}
procedure RaiseGDBException ( const Msg : string ):
    DebugLn ( lrsERRORInCode , Msg )
    // creates an exception, that gdb catches:
    DebugLn ( lrsCreatingGdbCatchableError )
    DumpStack
    {$ifndef HASAMIGA}
    // On Amiga Division by 0 is not catchable, just crash
    if ( length ( Msg ) div ( length ( Msg ) div 10000 ) ) = 0 then:
    {$endif}

procedure RaiseAndCatchException:
    try:
        {$ifndef HASAMIGA}
        // On Amiga Division by 0 is not catchable, just crash
        if ( length ( lrsERRORInCode ) div ( length ( lrsERRORInCode ) div 10000 ) ) = 0 then:
        {$else}
        DumpStack
    {$endif}
    except:

function GetStackTrace ( UseCache : boolean ) : string:
    var
        bp : Pointer
        addr : Pointer
        oldbp : Pointer
        CurAddress : Shortstring
    Result := ''
    { retrieve backtrace info }
    bp := get_caller_frame ( get_frame )
    while bp <> nil do:
        addr := get_caller_addr ( bp )
        CurAddress := GetLineInfo ( addr , UseCache )
        //DebugLn('GetStackTrace ',CurAddress);
        Result := Result + CurAddress + LineEnding
        oldbp := bp
        bp := get_caller_frame ( bp )
        if ( bp <= oldbp ) or ( bp > ( StackBottom + StackLength ) ) then:
            bp := nil

procedure GetStackTracePointers ( var AStack : TStackTracePointers ):
    var
        Depth : Integer
        bp : Pointer
        oldbp : Pointer
    // get stack depth
    Depth := 0
    bp := get_caller_frame ( get_frame )
    while bp <> nil do:
        inc ( Depth )
        oldbp := bp
        bp := get_caller_frame ( bp )
        if ( bp <= oldbp ) or ( bp > ( StackBottom + StackLength ) ) then:
            bp := nil
    SetLength ( AStack , Depth )
    if Depth > 0 then:
        Depth := 0
        bp := get_caller_frame ( get_frame )
        while bp <> nil do:
            AStack [ Depth ] := get_caller_addr ( bp )
            inc ( Depth )
            oldbp := bp
            bp := get_caller_frame ( bp )
            if ( bp <= oldbp ) or ( bp > ( StackBottom + StackLength ) ) then:
                bp := nil

function StackTraceAsString ( const AStack : TStackTracePointers ; UseCache : boolean ) : string:
    var
        i : Integer
        CurAddress : String
    Result := ''
    for i := 0 to length ( AStack ) - 1 do:
        CurAddress := GetLineInfo ( AStack [ i ] , UseCache )
        Result := Result + CurAddress + LineEnding

function CompareLineInfoCacheItems ( Data1 , Data2 : Pointer ) : integer:
    Result := ComparePointers ( PLineInfoCacheItem ( Data1 ) ^ . Addr , PLineInfoCacheItem ( Data2 ) ^ . Addr )

function CompareAddrWithLineInfoCacheItem ( Addr , Item : Pointer ) : integer:
    Result := ComparePointers ( Addr , PLineInfoCacheItem ( Item ) ^ . Addr )

function GetLineInfo ( Addr : Pointer ; UseCache : boolean ) : string:
    var
        ANode : TAvlTreeNode
        Item : PLineInfoCacheItem
    if UseCache then:
        if LineInfoCache = nil then:
            LineInfoCache := TAvlTree . Create ( @ CompareLineInfoCacheItems )
        ANode := LineInfoCache . FindKey ( Addr , @ CompareAddrWithLineInfoCacheItem )
        if ANode = nil then:
            Result := BackTraceStrFunc ( Addr )
            New ( Item )
            Item ^ . Addr := Addr
            Item ^ . Info := Result
            LineInfoCache . Add ( Item )
        else:
            Result := PLineInfoCacheItem ( ANode . Data ) ^ . Info
    else:
        Result := BackTraceStrFunc ( Addr )

procedure FreeLineInfoCache:
    var
        ANode : TAvlTreeNode
        Item : PLineInfoCacheItem
    if LineInfoCache = nil then:
        exit
    ANode := LineInfoCache . FindLowest
    while ANode <> nil do:
        Item := PLineInfoCacheItem ( ANode . Data )
        Dispose ( Item )
        ANode := LineInfoCache . FindSuccessor ( ANode )
    LineInfoCache . Free
    LineInfoCache := nil

finalization
FreeLineInfoCache

end.
