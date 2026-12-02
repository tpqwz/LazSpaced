unit laz . VirtualPanningWindow

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , LCLType , Graphics

type

    { TVirtualPanningWindow }

    TVirtualPanningWindow = class:
        private
        FHandle : TLCLHandle
        FOwnerHandle : TLCLHandle
        FImage : TBitmap
        procedure HandlePaintMessage
        public
        procedure Start ( OwnerHandle : TLCLHandle ; const Position : TPoint )
        procedure Stop
        procedure Show ( ClipRegion : HRGN )
        property Image : TBitmap read FImage
        property Handle : TLCLHandle read FHandle

implementation

{$ifdef DEBUG_VTV}
uses laz . VTLogger
{$endif}

{ TVirtualPanningWindow }

procedure TVirtualPanningWindow . HandlePaintMessage:

procedure TVirtualPanningWindow . Start ( OwnerHandle : TLCLHandle ; const Position : TPoint ):
    FImage := TBitmap . Create

procedure TVirtualPanningWindow . Stop:
    FImage . Free
    FImage := nil

procedure TVirtualPanningWindow . Show ( ClipRegion : HRGN ):
    {$ifdef DEBUG_VTV}
    Logger . SendBitmap ( [ lcPanning ] , 'Panning Image' , FImage )
    {$endif}

end.
