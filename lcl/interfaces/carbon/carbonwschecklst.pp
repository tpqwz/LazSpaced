{
 *****************************************************************************
 *                              CarbonWSCheckLst.pp                          * 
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
unit CarbonWSCheckLst

{$mode objfpc}
{$H+}

interface

// defines
{$I carbondefines.inc}

//FCL+LCL
//widgetset
//LCL Carbon
uses Classes , Controls , StdCtrls , CheckLst , LCLType , WSCheckLst , WSLCLClasses , CarbonDef , CarbonListViews

type

    { TCarbonWSCustomCheckListBox }

    TCarbonWSCustomCheckListBox = class ( TWSCustomCheckListBox ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class function GetState ( const ACheckListBox : TCustomCheckListBox ; const AIndex : integer ) : TCheckBoxState; override;
        class procedure SetState ( const ACheckListBox : TCustomCheckListBox ; const AIndex : integer ; const AState : TCheckBoxState ); override;

implementation

{ TCarbonWSCustomCheckListBox }

{------------------------------------------------------------------------------
  Method:  TCarbonWSCustomCheckListBox.CreateHandle
  Params:  AWinControl - LCL control
           AParams     - Creation parameters
  Returns: Handle to the control in Carbon interface

  Creates new check list box in Carbon interface with the specified parameters
 ------------------------------------------------------------------------------}
class function TCarbonWSCustomCheckListBox . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    Result := TLCLHandle ( TCarbonCheckListBox . Create ( AWinControl , AParams ) )

{------------------------------------------------------------------------------
  Method:  TCarbonWSCustomCheckListBox.GetState
  Params:  ACustomCheckListBox - LCL custom check list box
           AIndex              - Item index
  Returns: If the specified item in check list box in Carbon interface is
           checked, grayed or unchecked
 ------------------------------------------------------------------------------}
class function TCarbonWSCustomCheckListBox . GetState ( const ACheckListBox : TCustomCheckListBox ; const AIndex : integer ) : TCheckBoxState:
    Result := cbUnchecked
    if not CheckHandle ( ACheckListBox , Self , 'GetState' ) then:
        Exit

    // TODO: grayed state
    if TCarbonCheckListBox ( ACheckListBox . Handle ) . GetItemChecked ( AIndex ) then:
        Result := cbChecked
    else:
        Result := cbUnchecked

{------------------------------------------------------------------------------
  Method:  TCarbonWSCustomCheckListBox.SetState
  Params:  ACustomCheckListBox - LCL custom check list box
           AIndex              - Item index to change checked value
           AChecked            - New checked value

  Changes checked value of item with the specified index of check list box in
  Carbon interface
 ------------------------------------------------------------------------------}
class procedure TCarbonWSCustomCheckListBox . SetState ( const ACheckListBox : TCustomCheckListBox ; const AIndex : integer ; const AState : TCheckBoxState ):
    if not CheckHandle ( ACheckListBox , Self , 'SetState' ) then:
        Exit

    // TODO: grayed state
    TCarbonCheckListBox ( ACheckListBox . Handle ) . SetItemChecked ( AIndex , AState <> cbUnchecked )

end.
