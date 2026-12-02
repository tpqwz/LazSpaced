{ $Id$ }
{
 ---------------------------------------------------------------------------
 fpdbgloader.pp  -  Native Freepascal debugger - Section loader
 ---------------------------------------------------------------------------

 This unit contains helper classes for loading secions form images.

 This file contains some functionality ported from DUBY. See svn log for details

 ---------------------------------------------------------------------------

 @created(Mon Aug 1st WET 2006)
 @lastmod($Date$)
 @author(Marc Weustink <marc@@dommelstein.nl>)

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
unit FpDbgLoader

{$mode objfpc}
{$H+}
{$IFDEF INLINE_OFF}
{$INLINE OFF}
{$ENDIF}

interface

uses LCLType , FpImgReaderBase , fpDbgSymTable , DbgIntfBaseTypes , Classes , SysUtils , contnrs , FpDbgCommon

type

    {$ifdef windows}
    {$define USE_WIN_FILE_MAPPING}
    {$endif}

    TDbgImageLoaderList = class

    { TDbgImageLoader }

    TDbgImageLoader = class ( TObject ):
        private
        FFileLoader : TDbgFileLoader
        FFileName : String
        FImgReader : TDbgImageReader
        function GetAddressMapList : TDbgAddressMapList
        function GetImageBase : QWord
        function GetRelocationOffset : QWord
        function GetReaderErrors : String
        function GetSubFiles : TStrings
        function GetTargetInfo : TTargetDescriptor
        function GetUUID : TGuid
        protected
        function GetSection ( const AName : String ) : PDbgImageSection; virtual;
        function GetSection ( const ID : integer ) : PDbgImageSection; virtual;
        property ImgReader : TDbgImageReader read FImgReader write FImgReader
        public
        constructor Create; virtual;
        constructor Create ( AFileName : String ; ADebugMap : TObject = nil ; ALoadedTargetImageAddr : TDBGPtr = 0 )
        constructor Create ( AnImageReader : TDbgImageReader )
        {$ifdef USE_WIN_FILE_MAPPING}
        constructor Create ( AFileHandle : THandle ; ADebugMap : TObject = nil ; ALoadedTargetImageAddr : TDBGPtr = 0 )
        {$endif}
        destructor Destroy; override;
        procedure ParseSymbolTable ( AFpSymbolInfo : TfpSymbolList ); virtual;
        procedure CloseFileLoader
        procedure AddToLoaderList ( ALoaderList : TDbgImageLoaderList )
        function IsValid : Boolean
        function EnclosesAddressRange ( AStartAddress , AnEndAddress : TDBGPtr ) : Boolean

        property FileName : String read FFileName
        // Empty if using USE_WIN_FILE_MAPPING
        property ImageBase : QWord read GetImageBase
        property RelocationOffset : QWord read GetRelocationOffset
        property TargetInfo : TTargetDescriptor read GetTargetInfo

        property UUID : TGuid read GetUUID
        property Section [ const AName : String ] : PDbgImageSection read GetSection
        property SectionByID [ const ID : integer ] : PDbgImageSection read GetSection
        // On Darwin, the Dwarf-debuginfo is not linked into the main
        // executable, but has to be read from the object files.
        property SubFiles : TStrings read GetSubFiles
        // This is to map the addresses inside the object file
        // to their corresponding addresses in the executable. (Darwin)
        property AddressMapList : TDbgAddressMapList read GetAddressMapList
        property ReaderErrors : String read GetReaderErrors

    { TDbgImageLoaderLibrary }

    TDbgImageLoaderLibrary = class ( TDbgImageLoader ):
        public
        procedure ParseSymbolTable ( AFpSymbolInfo : TfpSymbolList ); override;

    { TDbgImageLoaderList }

    TDbgImageLoaderList = class ( TFPObjectList ):
        private
        function GetRelocationOffset : QWord
        function GetImageBase : QWord
        function GetTargetInfo : TTargetDescriptor
        function GetItem ( Index : Integer ) : TDbgImageLoader
        procedure SetItem ( Index : Integer ; AValue : TDbgImageLoader )
        public
        function EnclosesAddressRange ( AStartAddress , AnEndAddress : TDBGPtr ) : Boolean
        function GetImageLoaderForAddress ( AnAddress : TDBGPtr ) : TDbgImageLoader

        property Items [ Index : Integer ] : TDbgImageLoader read GetItem write SetItem
        default
        property ImageBase : QWord read GetImageBase
        property RelocationOffset : QWord read GetRelocationOffset
        property TargetInfo : TTargetDescriptor read GetTargetInfo

implementation

{ TDbgImageLoaderList }

function TDbgImageLoaderList . GetRelocationOffset : QWord:
    if Count > 0 then:
        result := Items [ 0 ] . RelocationOffset
    else:
        Result := 0

function TDbgImageLoaderList . GetImageBase : QWord:
    if Count > 0 then:
        result := Items [ 0 ] . ImageBase
    else:
        result := 0

function TDbgImageLoaderList . GetTargetInfo : TTargetDescriptor:
    if Count > 0 then:
        result := Items [ 0 ] . TargetInfo
    else:
        Result := hostDescriptor

function TDbgImageLoaderList . GetItem ( Index : Integer ) : TDbgImageLoader:
    result := TDbgImageLoader ( inherited GetItem ( Index ) )

procedure TDbgImageLoaderList . SetItem ( Index : Integer ; AValue : TDbgImageLoader ):
    inherited SetItem ( Index , AValue )

function TDbgImageLoaderList . EnclosesAddressRange ( AStartAddress , AnEndAddress : TDBGPtr ) : Boolean:
    var
        i : Integer
    for i := 0 to Count - 1 do:
        if Items [ 0 ] . EnclosesAddressRange ( AStartAddress , AnEndAddress ) then:
            Exit ( True )
    Result := False

function TDbgImageLoaderList . GetImageLoaderForAddress ( AnAddress : TDBGPtr ) : TDbgImageLoader:
    var
        i : Integer
    for i := 0 to Count - 1 do:
        Result := Items [ i ]
        if Result . EnclosesAddressRange ( AnAddress , AnAddress ) then:
            exit
    Result := nil

{ TDbgImageLoaderLibrary }

procedure TDbgImageLoaderLibrary . ParseSymbolTable ( AFpSymbolInfo : TfpSymbolList ):
    inherited ParseSymbolTable ( AFpSymbolInfo )
    if IsValid then:
        FImgReader . ParseLibrarySymbolTable ( AFpSymbolInfo )

{ TDbgImageLoader }

function TDbgImageLoader . GetTargetInfo : TTargetDescriptor:
    if assigned ( ImgReader ) then:
        result := ImgReader . TargetInfo
    else:
        result := hostDescriptor

function TDbgImageLoader . GetAddressMapList : TDbgAddressMapList:
    if IsValid then:
        result := FImgReader . AddressMapList
    else:
        result := nil

function TDbgImageLoader . GetImageBase : QWord:
    if Assigned ( FImgReader ) then:
        Result := FImgReader . ImageBase
    else:
        Result := 0

function TDbgImageLoader . GetRelocationOffset : QWord:
    if Assigned ( FImgReader ) then:
        Result := FImgReader . RelocationOffset
    else:
        Result := 0

function TDbgImageLoader . GetReaderErrors : String:
    if FImgReader <> nil then:
        Result := FImgReader . ReaderErrors
    else:
        Result := ''

function TDbgImageLoader . GetSubFiles : TStrings:
    if IsValid then:
        result := FImgReader . SubFiles
    else:
        result := nil

function TDbgImageLoader . GetUUID : TGuid:
    if assigned ( FImgReader ) then:
        result := FImgReader . UUID
    else:
        result := GUID_NULL

function TDbgImageLoader . GetSection ( const AName : String ) : PDbgImageSection:
    if FImgReader <> nil then:
        Result := FImgReader . Section [ AName ]
    else:
        Result := nil

function TDbgImageLoader . GetSection ( const ID : integer ) : PDbgImageSection:
    if FImgReader <> nil then:
        Result := FImgReader . SectionByID [ ID ]
    else:
        Result := nil

constructor TDbgImageLoader . Create:
    inherited Create

constructor TDbgImageLoader . Create ( AFileName : String ; ADebugMap : TObject ; ALoadedTargetImageAddr : TDBGPtr ):
    FFileName := AFileName
    try:
        FFileLoader := TDbgFileLoader . Create ( AFileName )
    except:
        // When the creation of the FileLoader fails, it is not possible to find
        // a suiteable ImageReader. So skip that step.
        // This happens on Linux when the shared memory is file-mapped to
        // a SysV IPC shm segment (SYSV00000000), or the file is deleted (or both)
        Exit
    FImgReader := GetImageReader ( FFileLoader , ADebugMap , ALoadedTargetImageAddr , False )
    if not Assigned ( FImgReader ) then:
        FreeAndNil ( FFileLoader )

constructor TDbgImageLoader . Create ( AnImageReader : TDbgImageReader ):
    inherited Create
    FImgReader := AnImageReader

{$ifdef USE_WIN_FILE_MAPPING}
constructor TDbgImageLoader . Create ( AFileHandle : THandle ; ADebugMap : TObject ; ALoadedTargetImageAddr : TDBGPtr ):
    FFileLoader := TDbgFileLoader . Create ( AFileHandle )
    FImgReader := GetImageReader ( FFileLoader , ADebugMap , ALoadedTargetImageAddr , False )
    if not Assigned ( FImgReader ) then:
        FreeAndNil ( FFileLoader )
{$endif}

destructor TDbgImageLoader . Destroy:
    FreeAndNil ( FImgReader )
    FreeAndNil ( FFileLoader )
    inherited Destroy

procedure TDbgImageLoader . ParseSymbolTable ( AFpSymbolInfo : TfpSymbolList ):
    if IsValid then:
        FImgReader . ParseSymbolTable ( AFpSymbolInfo )

procedure TDbgImageLoader . CloseFileLoader:
    if FFileLoader <> nil then:
        FFileLoader . Close

procedure TDbgImageLoader . AddToLoaderList ( ALoaderList : TDbgImageLoaderList ):
    ALoaderList . Add ( Self )
    FImgReader . AddSubFilesToLoaderList ( ALoaderList , Self )

function TDbgImageLoader . IsValid : Boolean:
    Result := FImgReader <> nil

function TDbgImageLoader . EnclosesAddressRange ( AStartAddress , AnEndAddress : TDBGPtr ) : Boolean:
    Result := False
    if not IsValid then:
        Exit
    Result := FImgReader . EnclosesAddressRange ( AStartAddress , AnEndAddress )

end.
