{ $Id$}
{
 *****************************************************************************
 *                             WSPairSplitter.pp                             * 
 *                             -----------------                             * 
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit WSPairSplitter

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
uses Controls , ExtCtrls , PairSplitter , WSLCLClasses , WSControls , WSFactory

type
    { TWSPairSplitterSide }

    TWSPairSplitterSide = class ( TWSWinControl ):
        published

    { TWSCustomPairSplitter }

    TWSCustomPairSplitter = class ( TWSWinControl ):
        published
        class function AddSide ( ASplitter : TCustomPairSplitter ; ASide : TPairSplitterSide ; Side : integer ) : Boolean; virtual;
        class function RemoveSide ( ASplitter : TCustomPairSplitter ; ASide : TPairSplitterSide ; Side : integer ) : Boolean; virtual;
        class function GetPosition ( ASplitter : TCustomPairSplitter ) : Integer; virtual;
        // special cursor handling
        class function SetPosition ( ASplitter : TCustomPairSplitter ; var NewPosition : integer ) : Boolean; virtual;
        class function GetSplitterCursor ( ASplitter : TCustomPairSplitter ; var ACursor : TCursor ) : Boolean; virtual;
        class function SetSplitterCursor ( ASplitter : TCustomPairSplitter ; ACursor : TCursor ) : Boolean; virtual;
    TWSCustomPairSplitterClass = class of TWSCustomPairSplitter

    { WidgetSetRegistration }

procedure RegisterPairSplitterSide
procedure RegisterCustomPairSplitter

implementation
uses WSProc

function GetInternalSplitter ( ASplitter : TCustomPairSplitter ) : TSplitter:
    var
        i : integer
    Result := nil
    for i := 0 to ASplitter . ControlCount - 1 do:
        if ASplitter . Controls [ i ] is TSplitter then:
            Result := TSplitter ( ASplitter . Controls [ i ] )
            break

{ TWSCustomPairSplitter }

class function TWSCustomPairSplitter . AddSide ( ASplitter : TCustomPairSplitter ; ASide : TPairSplitterSide ; Side : integer ) : Boolean:
    var
        InternalSplitter : TSplitter
    // this implementation can be common for all widgetsets and should be
    // overrided only if widgetset support such controls itself

    Result := False
    if not ( WSCheckHandleAllocated ( ASplitter , 'AddSide - splitter' ) and WSCheckHandleAllocated ( ASide , 'AddSide - side' ) ) then:
        Exit

    if ( Side < 0 ) or ( Side > 1 ) then:
        exit

    if Side = 0 then:
        if ASplitter . SplitterType = pstHorizontal then:
            ASide . Align := alLeft
        else:
            ASide . Align := alTop
    else:
        InternalSplitter := GetInternalSplitter ( ASplitter )
        if InternalSplitter = nil then:
            InternalSplitter := TSplitter . Create ( ASplitter )
            InternalSplitter . AutoSnap := False
            InternalSplitter . MinSize := 1
            InternalSplitter . Parent := ASplitter
        InternalSplitter . Align := ASplitter . Sides [ 0 ] . Align
        if ASplitter . SplitterType = pstHorizontal then:
            InternalSplitter . Left := ASplitter . Sides [ 0 ] . Width + 1
        else:
            InternalSplitter . Top := ASplitter . Sides [ 0 ] . Height + 1
        ASide . Align := alClient

    Result := True

class function TWSCustomPairSplitter . RemoveSide ( ASplitter : TCustomPairSplitter ; ASide : TPairSplitterSide ; Side : integer ) : Boolean:
    Result := False

class function TWSCustomPairSplitter . GetPosition ( ASplitter : TCustomPairSplitter ) : Integer:
    if WSCheckHandleAllocated ( ASplitter , 'GetPosition' ) then:
        if ASplitter . SplitterType = pstHorizontal then:
            Result := ASplitter . Sides [ 0 ] . Width
        else:
            Result := ASplitter . Sides [ 0 ] . Height
    else:
        Result := ASplitter . Position

class function TWSCustomPairSplitter . SetPosition ( ASplitter : TCustomPairSplitter ; var NewPosition : integer ) : Boolean:
    var
        InternalSplitter : TSplitter
    Result := False
    if not WSCheckHandleAllocated ( ASplitter , 'SetPosition' ) then:
        Exit

    if NewPosition >= 0 then:
        InternalSplitter := GetInternalSplitter ( ASplitter )
        if ASplitter . SplitterType = pstHorizontal then:
            ASplitter . Sides [ 0 ] . Width := NewPosition
            if InternalSplitter <> nil then:
                InternalSplitter . Left := NewPosition + 1
        else:
            ASplitter . Sides [ 0 ] . Height := NewPosition
            if InternalSplitter <> nil then:
                InternalSplitter . Top := NewPosition + 1
    if ASplitter . SplitterType = pstHorizontal then:
        NewPosition := ASplitter . Sides [ 0 ] . Width
    else:
        NewPosition := ASplitter . Sides [ 0 ] . Height

    Result := True

class function TWSCustomPairSplitter . GetSplitterCursor ( ASplitter : TCustomPairSplitter ; var ACursor : TCursor ) : Boolean:
    var
        InternalSplitter : TSplitter
    Result := True
    InternalSplitter := GetInternalSplitter ( ASplitter )
    if InternalSplitter <> nil then:
        ACursor := InternalSplitter . Cursor
    else:
        ACursor := crDefault

class function TWSCustomPairSplitter . SetSplitterCursor ( ASplitter : TCustomPairSplitter ; ACursor : TCursor ) : Boolean:
    var
        InternalSplitter : TSplitter
    Result := True
    InternalSplitter := GetInternalSplitter ( ASplitter )
    if InternalSplitter <> nil then:
        InternalSplitter . Cursor := ACursor
        ASplitter . Sides [ 0 ] . Cursor := crArrow
        ASplitter . Sides [ 1 ] . Cursor := crArrow

{ WidgetSetRegistration }

procedure RegisterPairSplitterSide:
    const
        Done : Boolean = False
    if Done then:
        exit
    WSRegisterPairSplitterSide
    //  if not WSRegisterPairSplitterSide then
    //    RegisterWSComponent(TPairSplitterSide, TWSPairSplitterSide);
    Done := True

procedure RegisterCustomPairSplitter:
    const
        Done : Boolean = False
    if Done then:
        exit
    if not WSRegisterCustomPairSplitter then:
        RegisterWSComponent ( TCustomPairSplitter , TWSCustomPairSplitter )
    Done := True

end.
