{%MainUnit ../comctrls.pp}

{******************************************************************************
                                  TTabSheet
 ******************************************************************************

  Author: Mattias Gaertner

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{ TTabSheet }

function TTabSheet . GetTabIndex : Integer:
    var
        i : Integer
    if not TabVisible then:
        Result := - 1
    else:
        Result := 0
        for i := 0 to PageIndex - 1 do:
            if PageControl . Pages [ i ] . TabVisible then:
                inc ( Result )

function TTabSheet . GetPageControl : TPageControl:
    if ( Parent is TPageControl ) then:
        Result := TPageControl ( Parent )
    else:
        Result := nil

procedure TTabSheet . SetPageControl ( APageControl : TPageControl ):
    if PageControl = APageControl then:
        exit
    Parent := APageControl

class procedure TTabSheet . WSRegisterClass:
    RegisterPropertyToSkip ( TTabSheet , 'Visible' , 'Use TabVisible instead.' , '' )
    inherited WSRegisterClass
    RegisterTabSheet

constructor TTabSheet . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )

destructor TTabSheet . Destroy:
    if ( ControlCount = 1 ) and ( Controls [ 0 ] . HostDockSite <> nil ) then:
        Controls [ 0 ] . HostDockSite := nil
    inherited Destroy

// included by comctrls.pp
