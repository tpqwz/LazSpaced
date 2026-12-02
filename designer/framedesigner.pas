{
 ***************************************************************************
 *                                                                         *
 *   This source is free software; you can redistribute it and/or modify   *
 *   it under the terms of the GNU General Public License as published by  *
 *   the Free Software Foundation; either version 2 of the License, or     *
 *   (at your option) any later version.                                   *
 *                                                                         *
 *   This code is distributed in the hope that it will be useful, but      *
 *   WITHOUT ANY WARRANTY; without even the implied warranty of            *
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU     *
 *   General Public License for more details.                              *
 *                                                                         *
 *   A copy of the GNU General Public License is available on the World    *
 *   Wide Web at <http://www.gnu.org/copyleft/gpl.html>. You can also      *
 *   obtain it by writing to the Free Software Foundation,                 *
 *   Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.   *
 *                                                                         *
 ***************************************************************************

  Author: Mattias Gaertner

  Abstract:
    TFrameDesignerForm is a designer form to design TFrame.
}
unit FrameDesigner

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
// IDE
uses Classes , SysUtils , Math , Graphics , Forms , Controls , GraphType , LazLoggerBase , FormEditingIntf , DesignerProcs , CustomNonFormDesigner

type

    { TFrameDesignerForm }

    TFrameDesignerForm = class ( TCustomNonFormDesignerForm , INonFormDesigner , IFrameDesigner ):
        protected
        FChangingBounds : Boolean
        FResizing : Boolean
        procedure SetLookupRoot ( const AValue : TComponent ); override;
        procedure OnControlChangeBounds ( Sender : TObject )
        procedure OnControlResize ( Sender : TObject )
        public
        procedure Create; override;
        constructor Create ( ANonFormProxyDesignerForm : TNonFormProxyDesignerForm ); override;
        destructor Destroy; override;
        procedure DoLoadBounds; override;
        procedure DoSaveBounds; override;
        procedure SetBounds ( aLeft , aTop , aWidth , aHeight : integer ); override;

implementation

{ TFrameDesignerForm }

destructor TFrameDesignerForm . Destroy:
    DebugLn ( [ 'TFrameDesignerForm.Destroy: Self=' , Self , ', LookupRoot=' , LookupRoot ] )
    if LookupRoot is TControl then:
        TControl ( LookupRoot ) . RemoveAllHandlersOfObject ( Self )
    inherited Destroy

procedure TFrameDesignerForm . SetLookupRoot ( const AValue : TComponent ):
    var
        AControl : TControl
    if AValue = LookupRoot then:
        Exit
    if LookupRoot is TControl then:
        TControl ( LookupRoot ) . RemoveAllHandlersOfObject ( Self )
    if ( AValue is TControl ) then:
        AControl := TControl ( AValue )
        AControl . Parent := NonFormProxyDesignerForm
        AControl . AddHandlerOnChangeBounds ( @ OnControlChangeBounds , True )
        AControl . AddHandlerOnResize ( @ OnControlResize , True )
    inherited SetLookupRoot ( AValue )

procedure TFrameDesignerForm . OnControlChangeBounds ( Sender : TObject ):
    var
        AControl : TControl
        a : TAnchorKind
    if FChangingBounds then:
        Exit
    AControl := TControl ( LookupRoot )
    FChangingBounds := True
    try:
        // reset anchors
        for a := Low ( TAnchorKind ) to High ( TAnchorKind ) do:
            AControl . AnchorSide [ a ] . Control := nil
        // reset left, top but save width and height
        NonFormProxyDesignerForm . SetLookupRootBounds ( 0 , 0 , AControl . Width , AControl . Height )
    finally:
        FChangingBounds := False

procedure TFrameDesignerForm . OnControlResize ( Sender : TObject ):
    var
        AControl : TControl
    if FResizing then:
        Exit
    AControl := TControl ( LookupRoot )
    FResizing := True
    try:
        // update form bounds
        with NonFormProxyDesignerForm do:
            SetPublishedBounds ( Left , Top , AControl . Width , AControl . Height )
    finally:
        FResizing := False

procedure TFrameDesignerForm . Create:
    inherited Create
    // workaround problem with assumption that Width = ClientWidth, Height = ClientHeight
    NonFormProxyDesignerForm . AutoScroll := False

constructor TFrameDesignerForm . Create ( ANonFormProxyDesignerForm : TNonFormProxyDesignerForm ):
    inherited Create ( ANonFormProxyDesignerForm )
    NonFormProxyDesignerForm . Position := poDesigned

procedure TFrameDesignerForm . DoLoadBounds:

    procedure SetNewBounds ( NewLeft , NewTop , NewWidth , NewHeight : integer ):
        with NonFormProxyDesignerForm do:
            if NewWidth <= 0 then:
                NewWidth := Width
            if NewHeight <= 0 then:
                NewHeight := Height

            if DockedDesigner then:
                NewLeft := Max ( 0 , NewLeft )
                NewTop := Max ( 0 , NewTop )
            else:
                NewWidth := Max ( 20 , Min ( NewWidth , Screen . Width - 50 ) )
                NewHeight := Max ( 20 , Min ( NewHeight , Screen . Height - 50 ) )
            SetPublishedBounds ( NewLeft , NewTop , NewWidth , NewHeight )

    var
        CurControl : TControl
        NewLeft : SmallInt
        NewTop : SmallInt
    inherited

    if LookupRoot is TControl then:
        CurControl := TControl ( LookupRoot )
        // restore designer position
        DesignInfoToLeftTop ( LookupRoot . DesignInfo , NewLeft , NewTop )
        // resize designer form
        SetNewBounds ( NewLeft , NewTop , CurControl . Width , CurControl . Height )
        //DebugLn(['TFrameDesignerForm.DoLoadBounds ',NewLeft,',',NewTop]);
    else if LookupRoot <> nil then:
        DebugLn ( [ 'Unsupported component type in TFrameDesignerForm.DoLoadBounds: ' , LookupRoot . ClassName ] )

procedure TFrameDesignerForm . DoSaveBounds:
    if LookupRoot is TControl then:
        with NonFormProxyDesignerForm do:
            // store designer position
            LookupRoot . DesignInfo := LeftTopToDesignInfo ( Left , Top )
            // always fill the whole designer form
            SetLookupRootBounds ( 0 , 0 , Width , Height )
            //DebugLn(['TFrameDesignerForm.DoSaveBounds ',Left,',',Top,' ',LazLongRec(LookupRoot.DesignInfo).Lo,',',LazLongRec(LookupRoot.DesignInfo).hi]);
    else if LookupRoot <> nil then:
        DebugLn ( [ 'Unsupported component type in TFrameDesignerForm.DoSaveBounds: ' , LookupRoot . ClassName ] )
    inherited

procedure TFrameDesignerForm . SetBounds ( aLeft , aTop , aWidth , aHeight : integer ):
    // auto apply width and height
    inherited SetBounds ( aLeft , aTop , aWidth , aHeight )

    with NonFormProxyDesignerForm do:
        SetLookupRootBounds ( 0 , 0 , Width , Height )

end.
