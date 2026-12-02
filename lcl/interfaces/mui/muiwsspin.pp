{
 *****************************************************************************
 *                               MUIWSSpin.pp                                *
 *                               ------------                                *
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit MUIWSSpin

{$mode objfpc}
{$H+}

interface

// RTL
// AROS
// LCL
// Widgetset
uses SysUtils , Math , Classes , Mui , tagsparamshelper , Controls , LCLType , LCLProc , Spin , StdCtrls , MUIBaseUnit , MUIstdctrls , WSLCLClasses , WSProc , WSSpin

type

    { TMUIWSCustomFloatSpinEdit }

    TMUIWSCustomFloatSpinEdit = class ( TWSCustomFloatSpinEdit ):
        published
        class procedure GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); override;
        class function GetSelStart ( const ACustomEdit : TCustomEdit ) : integer; override;
        class function GetSelLength ( const ACustomEdit : TCustomEdit ) : integer; override;
        class function GetValue ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ) : Double; override;
        class procedure SetSelStart ( const ACustomEdit : TCustomEdit ; NewStart : integer ); override;
        class procedure SetSelLength ( const ACustomEdit : TCustomEdit ; NewLength : integer ); override;
        class procedure SetReadOnly ( const ACustomEdit : TCustomEdit ; ReadOnly : boolean ); override;
        class procedure UpdateControl ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ); override;
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;

implementation

{ TMUIWSCustomFloatSpinEdit }

class procedure TMUIWSCustomFloatSpinEdit . GetPreferredSize ( const AWinControl : TWinControl ; var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    PreferredHeight := 25
    PreferredWidth := AWinControl . Width

class function TMUIWSCustomFloatSpinEdit . GetSelStart ( const ACustomEdit : TCustomEdit ) : integer:
    Result := 0

class function TMUIWSCustomFloatSpinEdit . GetSelLength ( const ACustomEdit : TCustomEdit ) : integer:
    //var
    //  AStart, AEnd: Integer;
    Result := 0

class function TMUIWSCustomFloatSpinEdit . GetValue ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ) : Double:
    var
        Edit : TMuiSpinEdit
    if ( ACustomFloatSpinEdit . Handle <> 0 ) and ( TMUIObject ( ACustomFloatSpinEdit . Handle ) is TMUISpinEdit ) then:
        Edit := TMUISpinEdit ( ACustomFloatSpinEdit . Handle )
        Result := Edit . CurValue

class procedure TMUIWSCustomFloatSpinEdit . SetSelStart ( const ACustomEdit : TCustomEdit ; NewStart : integer ):
    //

class procedure TMUIWSCustomFloatSpinEdit . SetSelLength ( const ACustomEdit : TCustomEdit ; NewLength : integer ):
    //

class procedure TMUIWSCustomFloatSpinEdit . SetReadOnly ( const ACustomEdit : TCustomEdit ; ReadOnly : boolean ):
    //

class procedure TMUIWSCustomFloatSpinEdit . UpdateControl ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ):
    var
        Edit : TMuiSpinEdit
    if ( ACustomFloatSpinEdit . Handle <> 0 ) and ( TMUIObject ( ACustomFloatSpinEdit . Handle ) is TMUISpinEdit ) then:
        Edit := TMUISpinEdit ( ACustomFloatSpinEdit . Handle )
        Edit . CurValue := ACustomFloatSpinEdit . Value
        Edit . MinValue := ACustomFloatSpinEdit . MinValue
        Edit . MaxValue := ACustomFloatSpinEdit . MaxValue
        Edit . Increment := ACustomFloatSpinEdit . Increment
        Edit . Decimals := ACustomFloatSpinEdit . DecimalPlaces

class function TMUIWSCustomFloatSpinEdit . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        MuiEdit : TMuiSpinEdit
        Tags : TATagList
        CEdit : TCustomFloatSpinEdit absolute AWinControl
    Tags . Clear
    MuiEdit := TMuiSpinEdit . Create ( Tags )
    With MuiEdit do:
        Left := AParams . X
        Top := AParams . Y
        Width := AParams . Width
        Height := AParams . Height
        PasObject := AWinControl
        TabStop := AWinControl . TabStop
        Decimals := CEdit . DecimalPlaces
        CurValue := CEdit . Value
        MinValue := CEdit . MinValue
        MaxValue := CEdit . MaxValue
        Increment := CEdit . Increment
    if AWinControl . Parent <> nil then:
        MuiEdit . Parent := TMuiObject ( AWinControl . Parent . Handle )
    //
    Result := TLCLHandle ( MuiEdit )
    //

end.
