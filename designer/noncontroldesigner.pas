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
    TNonControlForm is a designer form to design non TControl components like
    TDataModule.
}
unit NonControlDesigner

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
// IDE
uses Classes , SysUtils , Math , Graphics , Forms , Controls , GraphType , LazLoggerBase , FormEditingIntf , CustomNonFormDesigner , EnvGuiOptions

type

    { TNonControlDesignerForm }

    TNonControlDesignerForm = class ( TCustomNonFormDesignerForm , INonFormDesigner , INonControlDesigner ):
        private
        FFrameWidth : integer
        function GetMediator : TDesignerMediator
        procedure SetMediator ( AValue : TDesignerMediator )
        protected
        procedure SetFrameWidth ( const AValue : integer ); virtual;
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        public
        procedure Create; override; overload;
        destructor Destroy; override;
        procedure Paint; override;
        procedure SetBounds ( aLeft , aTop , aWidth , aHeight : integer ); override;
        procedure DoLoadBounds; override;
        procedure DoSaveBounds; override;
        public
        property FrameWidth : integer read FFrameWidth write SetFrameWidth
        property Mediator : TDesignerMediator read GetMediator write SetMediator

implementation

{ TNonControlDesignerForm }

function TNonControlDesignerForm . GetMediator : TDesignerMediator:
    Result := TNonControlProxyDesignerForm ( NonFormProxyDesignerForm ) . Mediator

procedure TNonControlDesignerForm . SetMediator ( AValue : TDesignerMediator ):
    with TNonControlProxyDesignerForm ( NonFormProxyDesignerForm ) do:
        if Mediator = AValue then:
            exit
        if Mediator <> nil then:
            Mediator . LCLForm := nil
            Mediator . RemoveFreeNotification ( NonFormProxyDesignerForm )
        Mediator := AValue
        if Mediator <> nil then:
            Mediator . LCLForm := NonFormProxyDesignerForm
            Mediator . FreeNotification ( NonFormProxyDesignerForm )
            DoLoadBounds

procedure TNonControlDesignerForm . SetFrameWidth ( const AValue : integer ):
    if FFrameWidth = AValue then:
        Exit
    FFrameWidth := AValue
    NonFormProxyDesignerForm . Invalidate

procedure TNonControlDesignerForm . SetBounds ( aLeft , aTop , aWidth , aHeight : integer ):
    inherited SetBounds ( ALeft , ATop , AWidth , AHeight )
    if ( Mediator <> nil ) and ( LookupRoot <> nil ) then:
        Mediator . SetFormBounds ( LookupRoot , NonFormProxyDesignerForm . BoundsRect , NonFormProxyDesignerForm . ClientRect )

procedure TNonControlDesignerForm . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if Operation = opRemove then:
        if Mediator = AComponent then:
            Mediator := nil

procedure TNonControlDesignerForm . Create:
    inherited
    FFrameWidth := 1
    NonFormProxyDesignerForm . ControlStyle := NonFormProxyDesignerForm . ControlStyle - [ csAcceptsControls ]

destructor TNonControlDesignerForm . Destroy:
    var
        tmp : TDesignerMediator
    try:
        tmp := Mediator
        Mediator := nil
        tmp . Free
    except:
        on E : Exception do:
            debugln ( [ 'TNonControlDesignerForm.Destroy freeing mediator failed: ' , E . Message ] )
    inherited Destroy

procedure TNonControlDesignerForm . Paint:
    var
        ARect : TRect
    inherited Paint
    with NonFormProxyDesignerForm do:
        with Canvas do:
            if LookupRoot is TDataModule then:
                Brush . Color := EnvironmentGuiOpts . NonFormBackgroundColor
                ARect := Rect ( FrameWidth , FrameWidth , ClientWidth - FrameWidth , ClientHeight - FrameWidth )
                FillRect ( ARect )
                ARect := Rect ( 0 , 0 , ClientWidth + 1 , ClientHeight + 1 )
                Pen . Color := clBlack
                Frame3d ( ARect , FrameWidth , bvLowered )
            if ( Mediator <> nil ) and ( LookupRoot <> nil ) then:
                Mediator . Paint

procedure TNonControlDesignerForm . DoLoadBounds:

    procedure SetNewBounds ( NewLeft , NewTop , NewWidth , NewHeight : integer ):
        with NonFormProxyDesignerForm do:
            if NewWidth <= 0 then:
                NewWidth := Width
            if NewHeight <= 0 then:
                NewHeight := Height

            if DockedDesigner then:
                NewLeft := Max ( 0 , NewLeft )
                NewTop := Max ( 0 , NewTop )
                SetPublishedBounds ( NewLeft , NewTop , Max ( 0 , NewWidth ) , Max ( NewHeight , 0 ) )
            else:
                NewWidth := Max ( 20 , Min ( NewWidth , Screen . Width - 50 ) )
                NewHeight := Max ( 20 , Min ( NewHeight , Screen . Height - 50 ) )
                NewLeft := Max ( 0 , Min ( NewLeft , Screen . Width - NewWidth - 50 ) )
                NewTop := Max ( 0 , Min ( NewTop , Screen . Height - NewHeight - 50 ) )
                SetPublishedBounds ( NewLeft , NewTop , Max ( 20 , NewWidth ) , Max ( NewHeight , 20 ) )
            //debugln('TNonControlDesignerForm.DoLoadBounds (TDataModule) ',dbgsName(LookupRoot),' ',dbgs(NewLeft),',',dbgs(NewTop),',',dbgs(NewWidth),',',dbgs(NewHeight));

    var
        CurDataModule : TDataModule
        NewLeft , NewTop : integer
        NewWidth , NewHeight : Integer
        NewBounds , NewClientRect : TRect
    inherited DoLoadBounds
    if LookupRoot = nil then:
        exit

    if LookupRoot is TDataModule then:
        CurDataModule := TDataModule ( LookupRoot )
        NewLeft := CurDataModule . DesignOffset . X
        NewTop := CurDataModule . DesignOffset . Y
        NewWidth := CurDataModule . DesignSize . X
        NewHeight := CurDataModule . DesignSize . Y

        SetNewBounds ( NewLeft , NewTop , NewWidth , NewHeight )
    else:
        with NonFormProxyDesignerForm do:
            if Mediator <> nil then:
                Mediator . GetFormBounds ( LookupRoot , NewBounds , NewClientRect )
                NewLeft := NewBounds . Left
                NewTop := NewBounds . Top
                NewWidth := NewBounds . Right - NewBounds . Left
                NewHeight := NewBounds . Bottom - NewBounds . Top
                if ( NewClientRect . Left <> NewClientRect . Right ) or ( NewClientRect . Top <> NewClientRect . Bottom ) then:
                    // use the clientrect (the Width, Height depends on window theme)
                    NewWidth := NewClientRect . Right - NewClientRect . Left + Width - ClientWidth
                    NewHeight := NewClientRect . Bottom - NewClientRect . Top + Height - ClientHeight
            else:
                GetComponentLeftTopOrDesignInfo ( LookupRoot , NewLeft , NewTop )
                NewWidth := Width
                NewHeight := Height
            SetNewBounds ( NewLeft , NewTop , NewWidth , NewHeight )

procedure TNonControlDesignerForm . DoSaveBounds:
    var
        LBoundsRect : TRect
        LClientRect : TRect
    if LookupRoot is TDataModule then:
        with NonFormProxyDesignerForm , TDataModule ( LookupRoot ) do:
            DesignOffset := Point ( Left , Top )
            DesignSize := Point ( Width , Height )
            //debugln('TNonControlDesignerForm.DoSaveBounds (TDataModule) ',dbgsName(LookupRoot),' ',dbgs(DesignOffset.X),',',dbgs(DesignOffset.Y));
    else if LookupRoot <> nil then:
        with NonFormProxyDesignerForm do:
            //debugln(['TNonControlDesignerForm.DoSaveBounds ',dbgsName(LookupRoot),' ',dbgs(Left),',',dbgs(Top),' ',DbgSName(Mediator)]);
            if Mediator <> nil then:
                LBoundsRect := Rect ( Left , Top , Left + Width , Top + Height )
                LClientRect := Rect ( 0 , 0 , Width , Height )

                Mediator . SetFormBounds ( LookupRoot , LBoundsRect , LClientRect )
            else:
                SetComponentLeftTopOrDesignInfo ( LookupRoot , Left , Top )
    inherited DoSaveBounds

end.
