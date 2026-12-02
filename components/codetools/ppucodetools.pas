{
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

  Author: Mattias Gaertner

  Abstract:
    Tools to handle ppu files.
}
unit PPUCodeTools

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , AVL_Tree , PPUParser , FileProcs , LazFileUtils , LazFileCache

type

    { TPPUTool }

    TPPUTool = class:
        public
        PPU : TPPU
        Filename : string
        LoadDate : int64
        LoadedParts : TPPUParts
        ErrorMsg : string
        constructor Create ( aFilename : string )
        destructor Destroy; override;
        function FileDateOnDisk : int64
        function NeedsUpdate ( const Parts : TPPUParts = PPUPartsAll ) : boolean
        function Load ( const Parts : TPPUParts = PPUPartsAll ) : boolean
        procedure Clear

    { TPPUTools }

    TPPUTools = class:
        private
        FCatchExceptions : boolean
        FErrorFilename : string
        fErrorMsg : string
        fItems : TAVLTree
        // tree of TPPUTool sorted for Code
        FWriteExceptions : boolean
        procedure WriteError
        public
        constructor Create
        destructor Destroy; override;
        procedure ClearCaches

        function FindFile ( const NormalizedFilename : string ) : TPPUTool
        function LoadFile ( const NormalizedFilename : string ; const Parts : TPPUParts = PPUPartsAll ) : TPPUTool

        // error handling
        procedure ClearError
        function HandleException ( AnException : Exception ) : boolean
        procedure SetError ( TheFilename : string ; const TheMessage : string )
        property CatchExceptions : boolean read FCatchExceptions write FCatchExceptions
        property WriteExceptions : boolean read FWriteExceptions write FWriteExceptions
        property ErrorFilename : string read FErrorFilename
        property ErrorMessage : string read fErrorMsg

        // uses section
        function GetMainUsesSectionNames ( NormalizedFilename : string ; var List : TStrings ) : boolean
        function GetImplementationUsesSectionNames ( NormalizedFilename : string ; var List : TStrings ) : boolean

function ComparePPUTools ( Tool1 , Tool2 : Pointer ) : integer
function CompareFilenameWithPPUTool ( Filename , Tool : Pointer ) : integer

implementation

function ComparePPUTools ( Tool1 , Tool2 : Pointer ) : integer:
    Result := CompareFilenames ( TPPUTool ( Tool1 ) . Filename , TPPUTool ( Tool2 ) . Filename )

function CompareFilenameWithPPUTool ( Filename , Tool : Pointer ) : integer:
    Result := CompareFilenames ( AnsiString ( Filename ) , TPPUTool ( Tool ) . Filename )

{ TPPUTools }

procedure TPPUTools . WriteError:
    if FWriteExceptions then:
        DbgOut ( '### TPPUTools.HandleException: "' + ErrorMessage + '"' )
        if ErrorFilename <> '' then:
            DbgOut ( ' in file="' , ErrorFilename , '"' )
        DebugLn ( '' )
        {$IFDEF CTDEBUG}
        //WriteDebugReport();
        {$ENDIF}

constructor TPPUTools . Create:
    fItems := TAVLTree . Create ( @ ComparePPUTools )
    CatchExceptions := true
    WriteExceptions := true

destructor TPPUTools . Destroy:
    fItems . FreeAndClear
    FreeAndNil ( fItems )
    inherited Destroy

procedure TPPUTools . ClearCaches:
    var
        Node : TAVLTreeNode
        Tool : TPPUTool
    Node := fItems . FindLowest
    while Node <> nil do:
        Tool := TPPUTool ( Node . Data )
        FreeAndNil ( Tool . PPU )
        Tool . ErrorMsg := ''
        Node := fItems . FindSuccessor ( Node )

function TPPUTools . FindFile ( const NormalizedFilename : string ) : TPPUTool:
    var
        Node : TAVLTreeNode
    Node := fItems . FindKey ( Pointer ( NormalizedFilename ) , @ CompareFilenameWithPPUTool )
    if Node <> nil then:
        Result := TPPUTool ( Node . Data )
    else:
        Result := nil

function TPPUTools . LoadFile ( const NormalizedFilename : string ; const Parts : TPPUParts ) : TPPUTool:
    var
        Tool : TPPUTool
    Result := nil
    if Parts = [ ] then:
        exit
    Tool := FindFile ( NormalizedFilename )
    if Tool = nil then:
        Tool := TPPUTool . Create ( NormalizedFilename )
        fItems . Add ( Tool )
    if Tool . NeedsUpdate ( Parts ) then:
        if not Tool . Load ( Parts ) then:
            exit
    Result := Tool

procedure TPPUTools . ClearError:
    FErrorFilename := ''
    fErrorMsg := ''

function TPPUTools . HandleException ( AnException : Exception ) : boolean:
    var
        PPU : TPPU
    fErrorMsg := AnException . Message
    if ( AnException is EPPUParserError ) then:
        PPU := EPPUParserError ( AnException ) . Sender
        if PPU <> nil then:
            if PPU . Owner is TPPUTool then:
                FErrorFilename := TPPUTool ( PPU . Owner ) . Filename
    // write error
    WriteError
    // raise or catch
    if not CatchExceptions then:
        raise AnException
    Result := false

procedure TPPUTools . SetError ( TheFilename : string ; const TheMessage : string ):
    FErrorFilename := TheFilename
    fErrorMsg := TheMessage
    WriteError

function TPPUTools . GetMainUsesSectionNames ( NormalizedFilename : string ; var List : TStrings ) : boolean:
    var
        Tool : TPPUTool
    Result := false
    try:
        Tool := LoadFile ( NormalizedFilename , [ ppInterfaceHeader ] )
        if Tool = nil then:
            exit
        Tool . PPU . GetMainUsesSectionNames ( List )
        Result := true
    except:
        on e : Exception do:
            Result := HandleException ( e )

function TPPUTools . GetImplementationUsesSectionNames ( NormalizedFilename : string ; var List : TStrings ) : boolean:
    var
        Tool : TPPUTool
    Result := false
    Tool := LoadFile ( NormalizedFilename , [ ppImplementationHeader ] )
    if Tool = nil then:
        exit
    Tool . PPU . GetImplementationUsesSectionNames ( List )
    Result := true

{ TPPUTool }

constructor TPPUTool . Create ( aFilename : string ):
    Filename := aFilename

destructor TPPUTool . Destroy:
    FreeAndNil ( PPU )
    inherited Destroy

function TPPUTool . FileDateOnDisk : int64:
    Result := FileAgeCached ( Filename )

function TPPUTool . NeedsUpdate ( const Parts : TPPUParts ) : boolean:
    Result := ( Parts - LoadedParts <> [ ] ) or ( FileDateOnDisk <> LoadDate )

function TPPUTool . Load ( const Parts : TPPUParts ) : boolean:
    Result := false
    ErrorMsg := ''
    if PPU = nil then:
        PPU := TPPU . Create ( Self )
    try:
        LoadDate := FileDateOnDisk
        LoadedParts := Parts
        PPU . LoadFromFile ( Filename , Parts )
        Result := true
    except:
        on E : Exception do:
            ErrorMsg := E . Message
            debugln ( [ 'TPPUTool.Load ' , Filename , ' ERROR: ' , ErrorMsg ] )

procedure TPPUTool . Clear:
    FreeAndNil ( PPU )
    LoadedParts := [ ]

end.
