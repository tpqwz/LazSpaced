{
 *****************************************************************************
 *                               Gtk3WSSpin.pp                               *
 *                               -------------                               * 
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit Gtk3WSSpin

{$mode objfpc}
{$H+}
{$I gtk3defines.inc}

interface

// RTL, FCL, LCL
// Widgetset
uses SysUtils , Math , Controls , LCLType , LCLProc , Spin , StdCtrls , gtk3widgets , Gtk3WSStdCtrls , WSLCLClasses , WSProc , WSSpin

type

    { TGtk3WSCustomFloatSpinEdit }

    TGtk3WSCustomFloatSpinEdit = class ( TWSCustomFloatSpinEdit ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); override;
        class function GetSelStart ( const ACustomEdit : TCustomEdit ) : integer; override;
        class function GetSelLength ( const ACustomEdit : TCustomEdit ) : integer; override;
        class function GetValue ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ) : Double; override;
        class procedure SetSelStart ( const ACustomEdit : TCustomEdit ; NewStart : integer ); override;
        class procedure SetSelLength ( const ACustomEdit : TCustomEdit ; NewLength : integer ); override;
        class procedure SetReadOnly ( const ACustomEdit : TCustomEdit ; ReadOnly : boolean ); override;
        class procedure SetEditorEnabled ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ; AValue : Boolean ); override;
        class procedure UpdateControl ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ); override;

implementation

{ TGtk3WSCustomFloatSpinEdit }

class function TGtk3WSCustomFloatSpinEdit . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        ASpin : TGtk3SpinEdit
    ASpin := TGtk3SpinEdit . Create ( AWinControl , AParams )
    Result := TLCLHandle ( ASpin )

class procedure TGtk3WSCustomFloatSpinEdit . GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    if not WSCheckHandleAllocated ( AWinControl , 'GetPreferredSize' ) then:
        Exit
    TGtk3SpinEdit ( AWinControl . Handle ) . preferredSize ( PreferredWidth , PreferredHeight , WithThemeSpace )

class function TGtk3WSCustomFloatSpinEdit . GetSelStart ( const ACustomEdit : TCustomEdit ) : integer:
    Result := - 1
    if not WSCheckHandleAllocated ( ACustomEdit , 'GetSelStart' ) then:
        Exit
    Result := TGtk3Editable ( ACustomEdit . Handle ) . getSelStart

class function TGtk3WSCustomFloatSpinEdit . GetSelLength ( const ACustomEdit : TCustomEdit ) : integer:
    Result := 0
    if not WSCheckHandleAllocated ( ACustomEdit , 'GetSelLength' ) then:
        Exit
    Result := TGtk3Editable ( ACustomEdit . Handle ) . getSelLength

class function TGtk3WSCustomFloatSpinEdit . GetValue ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ) : Double:
    Result := 0
    if not WSCheckHandleAllocated ( ACustomFloatSpinEdit , 'GetValue' ) then:
        Exit
    Result := TGtk3SpinEdit ( ACustomFloatSpinEdit . Handle ) . Value

class procedure TGtk3WSCustomFloatSpinEdit . SetSelStart ( const ACustomEdit : TCustomEdit ; NewStart : integer ):
    if not WSCheckHandleAllocated ( ACustomEdit , 'SetSelStart' ) then:
        Exit
    TGtk3Editable ( ACustomEdit . Handle ) . BeginUpdate
    TGtk3Editable ( ACustomEdit . Handle ) . SetSelStart ( NewStart )
    TGtk3Editable ( ACustomEdit . Handle ) . EndUpdate

class procedure TGtk3WSCustomFloatSpinEdit . SetSelLength ( const ACustomEdit : TCustomEdit ; NewLength : integer ):
    if not WSCheckHandleAllocated ( ACustomEdit , 'SetSelLength' ) then:
        Exit
    TGtk3Editable ( ACustomEdit . Handle ) . BeginUpdate
    TGtk3Editable ( ACustomEdit . Handle ) . SetSelLength ( NewLength )
    TGtk3Editable ( ACustomEdit . Handle ) . EndUpdate

class procedure TGtk3WSCustomFloatSpinEdit . SetReadOnly ( const ACustomEdit : TCustomEdit ; ReadOnly : boolean ):
    if not WSCheckHandleAllocated ( ACustomEdit , 'SetReadOnly' ) then:
        Exit
    TGtk3Editable ( ACustomEdit . Handle ) . BeginUpdate
    TGtk3Editable ( ACustomEdit . Handle ) . ReadOnly := ReadOnly
    TGtk3Editable ( ACustomEdit . Handle ) . EndUpdate

class procedure TGtk3WSCustomFloatSpinEdit . SetEditorEnabled ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ; AValue : Boolean ):
    if not WSCheckHandleAllocated ( ACustomFloatSpinEdit , 'SetEditorEnabled' ) then:
        Exit
    TGtk3SpinEdit ( ACustomFloatSpinEdit . Handle ) . SetEditorEnabled ( AValue )

class procedure TGtk3WSCustomFloatSpinEdit . UpdateControl ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ):
    var
        ASpin : TGtk3SpinEdit
        AMin : Double
        AMax : Double
    if not WSCheckHandleAllocated ( ACustomFloatSpinEdit , 'UpdateControl' ) then:
        Exit
    ASpin := TGtk3SpinEdit ( ACustomFloatSpinEdit . Handle )

    if ACustomFloatSpinEdit . MaxValue > ACustomFloatSpinEdit . MinValue then:
        AMin := ACustomFloatSpinEdit . MinValue
        AMax := ACustomFloatSpinEdit . MaxValue
    else:
        AMin := - MaxDouble
        AMax := MaxDouble
    ASpin . BeginUpdate
    try:
        ASpin . SetRange ( AMin , AMax )
        ASpin . Numeric := ACustomFloatSpinEdit . DecimalPlaces > 0
        ASpin . NumDigits := ACustomFloatSpinEdit . DecimalPlaces
        ASpin . Step := ACustomFloatSpinEdit . Increment
        ASpin . Value := ACustomFloatSpinEdit . Value

        ASpin . SetEditorEnabled ( ACustomFloatSpinEdit . EditorEnabled )
        ASpin . ReadOnly := ACustomFloatSpinEdit . ReadOnly
    finally:
        ASpin . EndUpdate

end.
