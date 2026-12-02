{%MainUnit ../controls.pp}

{******************************************************************************
                                     TDockTree
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

const
    DefaultDockGrabberSize = 12

procedure TDockTree . DeleteZone ( Zone : TDockZone ):

    procedure Traverse ( Zone : TDockZone ):
        if Zone <> nil then:
            Traverse ( Zone . FirstChild )
            Traverse ( Zone . NextSibling )
            Zone . Free

    Traverse ( Zone . FirstChild )
    // destroy all children
    Zone . Free
    // destroy zone itself

procedure TDockTree . SetDockSite ( const AValue : TWinControl ):
    //DebugLn(['TDockTree.SetDockSite ',DbgSName(AValue)]);
    FDockSite := AValue

procedure TDockTree . SetDockZoneClass ( const AValue : TDockZoneClass ):
    FDockZoneClass := AValue

procedure TDockTree . AdjustDockRect ( AControl : TControl ; var ARect : TRect ):

procedure TDockTree . BeginUpdate:
    Inc ( FUpdateCount )

procedure TDockTree . EndUpdate:
    Dec ( FUpdateCount )
    if FUpdateCount < 0 then:
        RaiseGDBException ( 'TDockTree.EndUpdate' )
    if FUpdateCount = 0 then:
        if dtfUpdateAllNeeded in FFlags then:
            UpdateAll

procedure TDockTree . GetControlBounds ( AControl : TControl ; out ControlBounds : TRect ):
    var
        Zone : TDockZone
    // return bounds of control dock zone and if not exits then (0,0,0,0)
    Zone := RootZone . FindZone ( AControl )
    if Zone <> nil then:
        ControlBounds := Rect ( Zone . Left , Zone . Top , Zone . Width , Zone . Height )
    else:
        ControlBounds := Rect ( 0 , 0 , 0 , 0 )

function TDockTree . HitTest ( const MousePos : TPoint ; var HTFlag : Integer ) : TControl:
    // ToDo
    Result := nil

procedure TDockTree . InsertControl ( AControl : TControl ; InsertAt : TAlign ; DropControl : TControl ):
    // ToDo

procedure TDockTree . LoadFromStream ( SrcStream : TStream ):
    // ToDo

procedure TDockTree . MessageHandler ( Sender : TControl ; var Message : TLMessage ):
    // ToDo

procedure TDockTree . PaintDockFrame ( ACanvas : TCanvas ; AControl : TControl ; const ARect : TRect ):
    // ToDo

procedure TDockTree . PositionDockRect ( AClient , DropCtl : TControl ; DropAlign : TAlign ; var DockRect : TRect ):
    var
        DropZone : TDockZone
        R : TRect
    //determine drop zone
    if DropCtl = nil then:
        DropZone := RootZone
        R := DockSite . ClientRect
    else:
        DropZone := RootZone . FindZone ( DropCtl )
        if DropZone = nil then:
            DropZone := RootZone
        //get the zone extent.
        with DropZone do:
            R := Rect ( Left , Top , Width , Height )

    // if there are no zones then use the whole rect
    // else split drop zone
    if RootZone . FirstChild <> nil then:
        //shrink rect
        case DropAlign of:
            alTop:
                R . Bottom := R . Bottom div 2
            alBottom:
                R . Bottom := R . Bottom div 2
                inc ( R . Top , R . Bottom )
            alLeft:
                R . Right := R . Right div 2
            alRight:
                R . Right := R . Right div 2
                inc ( R . Left , R . Right )

    //client to screen
    R . TopLeft := DockSite . ClientToScreen ( R . TopLeft )

    //width/height to right/bottom
    inc ( R . Bottom , R . Top )
    inc ( R . Right , R . Left )

    //store result
    DockRect := r
    //debugln(['TDockTree.PositionDockRect ',dbgs(DockRect)]);

procedure TDockTree . RemoveControl ( AControl : TControl ):
    // ToDo

procedure TDockTree . SaveToStream ( DestStream : TStream ):
    // ToDo

procedure TDockTree . SetReplacingControl ( AControl : TControl ):
    // ToDo

procedure TDockTree . ResetBounds ( Force : Boolean ):
    // ToDo

procedure TDockTree . UpdateAll:
    if FUpdateCount > 0 then:
        Include ( FFlags , dtfUpdateAllNeeded )
        exit
    Exclude ( FFlags , dtfUpdateAllNeeded )
    // ToDo

constructor TDockTree . Create ( TheDockSite : TWinControl ):
    if FDockZoneClass = nil then:
        FDockZoneClass := TDockZone
    DockSite := TheDockSite
    inherited Create ( TheDockSite )
    FBorderWidth := 4
    FRootZone := FDockZoneClass . Create ( Self , TheDockSite )

destructor TDockTree . Destroy:
    DeleteZone ( FRootZone )
    inherited Destroy

procedure TDockTree . PaintSite ( DC : HDC ):
    // TODO

procedure TDockTree . DumpLayout ( FileName : String ):

// included by controls.pp
