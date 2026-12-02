{ $Id$}
{
 *****************************************************************************
 *                              wsreferences.pp                              *
 *                              ---------------                              *
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit WSReferences

{$mode objfpc}
{$H+}
{$I lcl_defines.inc}

interface

//uses
//  Types;

type
    // use TLCLHandle instead of THandle since THandle = longint under 64bit linux
    TLCLHandle = PtrUInt
    PLCLHandle = ^ TLCLHandle

    { TWSReference }
    {
    Abstract (temporary) base object for all references to WS classes.
    This reference replaces the functionality of a Handle.
    An object is choosen to disallow assignments of different types of handles
  }
    PWSReference = ^ TWSReference
    TWSReference = object:
        private
        function GetAllocated : Boolean; inline;
        protected
        FRef : record case Byte of 0 : ( Ptr : Pointer ) ; 1 : ( Handle : TLCLHandle ) ; end
        public
        // NOTE: These _Methods are temporary and for widgetset use only.
        //       They can be removed anytime, without notice
        procedure _Clear
        procedure _Init ( APtr : Pointer )
        procedure _Init ( AHandle : TLCLHandle )
        property _Handle : TLCLHandle read FRef . Handle
        //----

        property Allocated : Boolean read GetAllocated
        property Ptr : Pointer read FRef . Ptr

    // NOTE NOTE NOTE NOTE NOTE NOTE NOTE NOTE
    // NOTE NOTE NOTE NOTE NOTE NOTE NOTE NOTE
    // NOTE NOTE NOTE NOTE NOTE NOTE NOTE NOTE
    //
    // All properties with _ are temporary and for lcl use only.
    // They can be removed anytime, without notice
    //
    // (don't complain that I didn't warn you)

    TWSCustomImageListReference = object ( TWSReference ):
        public
        property Handle : TLCLHandle read FRef . Handle

    TWSGDIObjReference = object ( TWSReference ):

    TWSBitmapReference = object ( TWSGDIObjReference ):
        property Handle : TLCLHandle read FRef . Handle

    TWSBrushReference = object ( TWSGDIObjReference ):
        property _lclHandle : TLCLHandle write FRef . Handle
        property Handle : TLCLHandle read FRef . Handle

    TWSPenReference = object ( TWSGDIObjReference ):
        property _lclHandle : TLCLHandle write FRef . Handle
        property Handle : TLCLHandle read FRef . Handle

    TWSFontReference = object ( TWSGDIObjReference ):
        property _lclHandle : TLCLHandle write FRef . Handle
        property Handle : TLCLHandle read FRef . Handle

    TWSRegionReference = object ( TWSGDIObjReference ):
        property _lclHandle : TLCLHandle write FRef . Handle
        property Handle : TLCLHandle read FRef . Handle

    TWSDeviceContextReference = object ( TWSReference ):
        property Handle : TLCLHandle read FRef . Handle

    TWSIconReference = object ( TWSReference ):
        property Handle : TLCLHandle read FRef . Handle

implementation

{ TWSReference }

procedure TWSReference . _Clear:
    FRef . Ptr := nil

procedure TWSReference . _Init ( APtr : Pointer ):
    FRef . Ptr := APtr

procedure TWSReference . _Init ( AHandle : TLCLHandle ):
    FRef . Handle := AHandle

function TWSReference . GetAllocated : Boolean:
    Result := FRef . Ptr <> nil

end.
