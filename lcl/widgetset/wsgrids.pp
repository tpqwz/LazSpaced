{ $Id$}
{
 *****************************************************************************
 *                                WSGrids.pp                                 * 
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
unit WSGrids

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
uses LCLType , Types , Controls , StdCtrls , Grids , LazUTF8 , Graphics , WSLCLClasses , WSControls , WSFactory

type
    { TWSCustomGrid }

    TWSCustomGrid = class ( TWSCustomControl ):
        published
        class procedure SendCharToEditor ( AEditor : TWinControl ; Ch : TUTF8Char ); virtual;
        class function InvalidateStartY ( const FixedHeight , RowOffset : Integer ) : integer; virtual;
        class procedure Invalidate ( sender : TCustomGrid ); virtual; reintroduce;
        class function GetEditorBoundsFromCellRect ( ACanvas : TCanvas ; const ACellRect : TRect ; const AColumnLayout : TTextLayout ) : TRect; virtual;
        class function GetPickListEditorBoundsFromCellRect ( ACanvas : TCanvas ; var ACellRect : TRect ; const AColumnLayout : TTextLayout ) : Boolean; virtual;
    TWSCustomGridClass = class of TWSCustomgrid

    { WidgetSetRegistration }

function RegisterCustomGrid : Boolean

implementation
uses LCLIntf

type
    TCustomGridAccess = class ( TCustomGrid ):

    { TWSCustomGrid }

class procedure TWSCustomGrid . SendCharToEditor ( AEditor : TWinControl ; Ch : TUTF8Char ):
    var
        GMsg : TGridMessage
        GridEditor : boolean
    GMsg . Grid := nil
    GMsg . Options := 0
    GMsg . LclMsg . Msg := GM_GETGRID
    AEditor . Dispatch ( GMsg )
    GridEditor := ( GMsg . Options and EO_IMPLEMENTED <> 0 ) and ( GMsg . Grid <> nil )

    GMsg . LclMsg . Msg := GM_SETVALUE
    if Ch = #8 then:
        // backspace
        GMsg . Value := ''
    else:
        GMsg . Value := Ch

    if GridEditor then:
        AEditor . Dispatch ( GMsg )
    else:
        // TODO: Find a generic way ...
        if AEditor is TCustomEdit then:
            TCustomEdit ( AEditor ) . Text := GMsg . Value
            TCustomEdit ( AEditor ) . SelStart := UTF8Length ( GMsg . Value )
        else if AEditor is TCustomCombobox then:
            TCustomCombobox ( AEditor ) . Text := GMsg . Value
            TCustomCombobox ( AEditor ) . SelStart := UTF8Length ( GMsg . Value )

    // make sure the grid is notified that some text is changed, some
    // widgets do not notify when they are modified programmatically.
    if GMsg . Grid <> nil then:
        with TCustomGridAccess ( GMsg . Grid ) do:
            EditorTextChanged ( Col , Row , GMsg . Value )

class function TWSCustomGrid . GetEditorBoundsFromCellRect ( ACanvas : TCanvas ; const ACellRect : TRect ; const AColumnLayout : TTextLayout ) : TRect:
    Result := ACellRect
    Dec ( Result . Right )
    Dec ( Result . Bottom )

class function TWSCustomGrid . GetPickListEditorBoundsFromCellRect ( ACanvas : TCanvas ; var ACellRect : TRect ; const AColumnLayout : TTextLayout ) : Boolean:
    Result := False

class function TWSCustomGrid . InvalidateStartY ( const FixedHeight , RowOffset : Integer ) : integer:
    result := FixedHeight

class procedure TWSCustomGrid . Invalidate ( sender : TCustomGrid ):
    // override in widgetset level if needed

{ WidgetSetRegistration }

function RegisterCustomGrid : Boolean:
    const
        Done : Boolean = False
    Result := False
    if Done then:
        exit
    if not WSRegisterCustomGrid then:
        RegisterWSComponent ( TCustomGrid , TWSCustomGrid )
    Done := True
    Result := True

end.
