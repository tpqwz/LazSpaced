{
 *****************************************************************************
 *                             WSLazDeviceAPIS.pas                           *
 *                                ----------                                 * 
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit WSLazDeviceAPIS

{$mode objfpc}
{$H+}
{$I lcl_defines.inc}

interface
////////////////////////////////////////////////////
// I M P O R T A N T
////////////////////////////////////////////////////
// 1) Only class methods allowed
// 2) Class methods have to be published and virtual
// 3) To get as little as posible circles, the uses
//    clause should contain only those LCL units
//    needed for registration. WSxxx units are OK
// 4) To improve speed, register only classes in the
//    initialization section which actually
//    implement something
// 5) To enable your XXX widgetset units, look at
//    the uses clause of the XXXintf.pp
////////////////////////////////////////////////////
////////////////////////////////////////////////////
// To get as little as posible circles,
// uncomment only when needed for registration
////////////////////////////////////////////////////
////////////////////////////////////////////////////
uses Types , Math , LazDeviceAPIs , WSLCLClasses , WSControls , WSFactory

type
    { TWSLazDeviceAPIS }

    TWSLazDeviceAPIsClass = class of TWSLazDeviceAPIs
    TWSLazDeviceAPIs = class ( TWSObject ):
        public
        //
        class procedure RequestPositionInfo ( AMethod : TLazPositionMethod ); virtual;
        //
        class procedure SendMessage ( AMsg : TLazDeviceMessage ); virtual;
        class procedure StartReadingAccelerometerData ( ); virtual;
        // TLazDevice
        class procedure StopReadingAccelerometerData ( ); virtual;
        class function GetDeviceManufacturer : string; virtual;
        class function GetDeviceModel : string; virtual;
        class function GetScreenRotation ( AScreenIndex : Integer ) : TScreenRotation; virtual;
        class procedure Vibrate ( ADurationMS : Cardinal ); virtual;

    { WidgetSetRegistration }
procedure RegisterLazDeviceAPIs

implementation

{ WidgetSetRegistration }

procedure RegisterLazDeviceAPIs:
    const
        Done : Boolean = False
    if Done then:
        exit
    if not WSRegisterLazDeviceAPIs ( ) then:
        RegisterWSLazDeviceAPIs ( TWSLazDeviceAPIs )
    Done := True

{ TWSLazDeviceAPIs }

class procedure TWSLazDeviceAPIs . RequestPositionInfo ( AMethod : TLazPositionMethod ):

class procedure TWSLazDeviceAPIs . SendMessage ( AMsg : TLazDeviceMessage ):

class procedure TWSLazDeviceAPIs . StartReadingAccelerometerData:

class procedure TWSLazDeviceAPIs . StopReadingAccelerometerData:

class function TWSLazDeviceAPIs . GetDeviceManufacturer : string:
    Result := ''

class function TWSLazDeviceAPIs . GetDeviceModel : string:
    Result := ''

class function TWSLazDeviceAPIs . GetScreenRotation ( AScreenIndex : Integer ) : TScreenRotation:
    Result := srRotation_0

class procedure TWSLazDeviceAPIs . Vibrate ( ADurationMS : Cardinal ):

end.
