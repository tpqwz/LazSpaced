{
  Line maps between spaced editor text and the host Pascal CodeTools parses.
  Index 0 is unused. HostToSpaced[host line] is the spaced line.
  The reverse map keeps the last host line for a spaced line, so a caret on
  a statement is not left on the begin that emit inserted above it.
}
unit OffsideMap

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils

type
    TOffsideLineMap = array of Integer

procedure OffsideSetMap ( Code : TObject ; const HostToSpaced : TOffsideLineMap )
procedure OffsideRemember ( Code : TObject ; const Disk , Host : string ; const HostToSpaced : TOffsideLineMap )
procedure OffsideForgetDisk ( Code : TObject )
procedure OffsideClearMap ( Code : TObject )
function OffsideActive ( Code : TObject ) : boolean
function OffsideDiskSource ( Code : TObject ) : string
function OffsideLoadedHost ( Code : TObject ) : string
function OffsideToHost ( Code : TObject ; SpacedLine : integer ) : integer
function OffsideToSpaced ( Code : TObject ; HostLine : integer ) : integer

implementation

type
    TOffsideSlot = class:
        Code : TObject
        DiskText : string
        LoadedHost : string
        HostToSpaced : TOffsideLineMap
        SpacedToHost : TOffsideLineMap

var
    Slots : TFPList

function FindSlot ( Code : TObject ) : TOffsideSlot:
    var
        i : integer
    Result := nil
    if ( Code = nil ) or ( Slots = nil ) then:
        exit
    for i := 0 to Slots . Count - 1 do:
        if TOffsideSlot ( Slots [ i ] ) . Code = Code then:
            exit ( TOffsideSlot ( Slots [ i ] ) )

procedure ApplyMap ( Slot : TOffsideSlot ; const HostToSpaced : TOffsideLineMap ):
    var
        i , SpacedLine , Need : integer
    Slot . HostToSpaced := Copy ( HostToSpaced )
    Need := 0
    for i := 1 to High ( Slot . HostToSpaced ) do:
        if Slot . HostToSpaced [ i ] > Need then:
            Need := Slot . HostToSpaced [ i ]
    SetLength ( Slot . SpacedToHost , Need + 1 )
    for i := 1 to High ( Slot . SpacedToHost ) do:
        Slot . SpacedToHost [ i ] := 0
    for i := 1 to High ( Slot . HostToSpaced ) do:
        SpacedLine := Slot . HostToSpaced [ i ]
        if SpacedLine > 0 then:
            Slot . SpacedToHost [ SpacedLine ] := i

function EnsureSlot ( Code : TObject ) : TOffsideSlot:
    Result := nil
    if Code = nil then:
        exit
    if Slots = nil then:
        Slots := TFPList . Create
    Result := FindSlot ( Code )
    if Result = nil then:
        Result := TOffsideSlot . Create
        Result . Code := Code
        Slots . Add ( Result )

procedure OffsideSetMap ( Code : TObject ; const HostToSpaced : TOffsideLineMap ):
    var
        Slot : TOffsideSlot
    if Code = nil then:
        exit
    if Length ( HostToSpaced ) <= 1 then:
        OffsideClearMap ( Code )
        exit
    Slot := EnsureSlot ( Code )
    ApplyMap ( Slot , HostToSpaced )

procedure OffsideRemember ( Code : TObject ; const Disk , Host : string ; const HostToSpaced : TOffsideLineMap ):
    var
        Slot : TOffsideSlot
    Slot := EnsureSlot ( Code )
    if Slot = nil then:
        exit
    Slot . DiskText := Disk
    Slot . LoadedHost := Host
    if Length ( HostToSpaced ) > 1 then:
        ApplyMap ( Slot , HostToSpaced )

procedure OffsideForgetDisk ( Code : TObject ):
    var
        Slot : TOffsideSlot
    Slot := FindSlot ( Code )
    if Slot = nil then:
        exit
    Slot . DiskText := ''

procedure OffsideClearMap ( Code : TObject ):
    var
        Slot : TOffsideSlot
    Slot := FindSlot ( Code )
    if Slot = nil then:
        exit
    Slots . Remove ( Slot )
    Slot . Free

function OffsideActive ( Code : TObject ) : boolean:
    Result := FindSlot ( Code ) <> nil

function OffsideDiskSource ( Code : TObject ) : string:
    var
        Slot : TOffsideSlot
    Result := ''
    Slot := FindSlot ( Code )
    if Slot <> nil then:
        Result := Slot . DiskText

function OffsideLoadedHost ( Code : TObject ) : string:
    var
        Slot : TOffsideSlot
    Result := ''
    Slot := FindSlot ( Code )
    if Slot <> nil then:
        Result := Slot . LoadedHost

function OffsideToHost ( Code : TObject ; SpacedLine : integer ) : integer:
    var
        Slot : TOffsideSlot
    Result := SpacedLine
    Slot := FindSlot ( Code )
    if ( Slot = nil ) or ( SpacedLine < 1 ) or ( SpacedLine > High ( Slot . SpacedToHost ) ) then:
        exit
    if Slot . SpacedToHost [ SpacedLine ] > 0 then:
        Result := Slot . SpacedToHost [ SpacedLine ]

function OffsideToSpaced ( Code : TObject ; HostLine : integer ) : integer:
    var
        Slot : TOffsideSlot
    Result := HostLine
    Slot := FindSlot ( Code )
    if ( Slot = nil ) or ( HostLine < 1 ) or ( HostLine > High ( Slot . HostToSpaced ) ) then:
        exit
    if Slot . HostToSpaced [ HostLine ] > 0 then:
        Result := Slot . HostToSpaced [ HostLine ]

initialization
Slots := TFPList . Create

finalization
if Slots <> nil then:
    while Slots . Count > 0 do:
        TOffsideSlot ( Slots [ 0 ] ) . Free
        Slots . Delete ( 0 )
    FreeAndNil ( Slots )

end.
