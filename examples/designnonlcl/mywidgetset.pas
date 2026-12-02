{ Example widgetset.
  It does not have any useful implementation, it only provides the classes
  and published properties to define a child-parent relationship and some
  coordinates. The Lazarus designer will do the rest:
  Opening, closing, editing forms of this example widgetset.
  At designtime the TMyWidgetMediator will paint.


  Copyright (C) 2009 Mattias Gaertner mattias@freepascal.org

  This library is free software; you can redistribute it and/or modify it
  under the terms of the GNU Library General Public License as published by
  the Free Software Foundation; either version 2 of the License, or (at your
  option) any later version with the following modification:
  As a special exception, the copyright holders of this library give you
  permission to link this library with independent modules to produce an
  executable, regardless of the license terms of these independent modules,and
  to copy and distribute the resulting executable under terms of your choice,
  provided that you also meet, for each linked independent module, the terms
  and conditions of the license of that module. An independent module is a
  module which is not derived from or based on this library. If you modify
  this library, you may extend this exception to your version of the library,
  but you are not obligated to do so. If you do not wish to do so, delete this
  exception statement from your version.
  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
  FITNESS FOR A PARTICULAR PURPOSE. See the GNU Library General Public License
  for more details.
  You should have received a copy of the GNU Library General Public License
  along with this library; if not, write to the Free Software Foundation,
  Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.
}
unit MyWidgetSet

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Math , types

type
    IMyWidgetDesigner = interface ( IUnknown ):
        procedure InvalidateRect ( Sender : TObject ; ARect : TRect ; Erase : boolean )

    { TMyWidget }

    TMyWidget = class ( TComponent ):
        private
        FAcceptChildrenAtDesignTime : boolean
        FBorderBottom : integer
        FBorderLeft : integer
        FBorderRight : integer
        FBorderTop : integer
        FCaption : string
        FChilds : TFPList
        // list of TMyWidget
        FHeight : integer
        FLeft : integer
        FParent : TMyWidget
        FTop : integer
        FVisible : boolean
        FWidth : integer
        function GetChilds ( Index : integer ) : TMyWidget
        procedure SetBorderBottom ( const AValue : integer )
        procedure SetBorderLeft ( const AValue : integer )
        procedure SetBorderRight ( const AValue : integer )
        procedure SetBorderTop ( const AValue : integer )
        procedure SetCaption ( const AValue : string )
        procedure SetHeight ( const AValue : integer )
        procedure SetLeft ( const AValue : integer )
        procedure SetParent ( const AValue : TMyWidget )
        procedure SetTop ( const AValue : integer )
        procedure SetVisible ( const AValue : boolean )
        procedure SetWidth ( const AValue : integer )
        protected
        procedure InternalInvalidateRect ( {%H-} ARect : TRect ; {%H-} Erase : boolean ); virtual;
        procedure SetName ( const NewName : TComponentName ); override;
        procedure SetParentComponent ( Value : TComponent ); override;
        procedure GetChildren ( Proc : TGetChildProc ; Root : TComponent ); override;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        property Parent : TMyWidget read FParent write SetParent
        function ChildCount : integer
        property Children [ Index : integer ] : TMyWidget read GetChilds
        function HasParent : Boolean; override;
        function GetParentComponent : TComponent; override;
        procedure SetBounds ( NewLeft , NewTop , NewWidth , NewHeight : integer ); virtual;
        procedure InvalidateRect ( ARect : TRect ; Erase : boolean )
        procedure Invalidate
        property AcceptChildrenAtDesignTime : boolean read FAcceptChildrenAtDesignTime
        published
        property Left : integer read FLeft write SetLeft
        property Top : integer read FTop write SetTop
        property Width : integer read FWidth write SetWidth
        property Height : integer read FHeight write SetHeight
        property Visible : boolean read FVisible write SetVisible
        property BorderLeft : integer read FBorderLeft write SetBorderLeft default 5
        property BorderRight : integer read FBorderRight write SetBorderRight default 5
        property BorderTop : integer read FBorderTop write SetBorderTop default 20
        property BorderBottom : integer read FBorderBottom write SetBorderBottom default 5
        property Caption : string read FCaption write SetCaption
    TMyWidgetClass = class of TMyWidget

    { TMyForm }

    TMyForm = class ( TMyWidget ):
        private
        FDesigner : IMyWidgetDesigner
        protected
        procedure InternalInvalidateRect ( ARect : TRect ; Erase : boolean ); override;
        public
        constructor Create ( AOwner : TComponent ); override;
        property Designer : IMyWidgetDesigner read FDesigner write FDesigner

    { TMyButton
    A widget that does not allow children at design time }

    TMyButton = class ( TMyWidget ):
        public
        constructor Create ( AOwner : TComponent ); override;

    { TMyGroupBox
    A widget that does allow children at design time }

    TMyGroupBox = class ( TMyWidget ):

implementation

{ TMyWidget }

function TMyWidget . GetChilds ( Index : integer ) : TMyWidget:
    Result := TMyWidget ( FChilds [ Index ] )

procedure TMyWidget . SetBorderBottom ( const AValue : integer ):
    if FBorderBottom = AValue then:
        exit
    FBorderBottom := AValue
    Invalidate

procedure TMyWidget . SetBorderLeft ( const AValue : integer ):
    if FBorderLeft = AValue then:
        exit
    FBorderLeft := AValue
    Invalidate

procedure TMyWidget . SetBorderRight ( const AValue : integer ):
    if FBorderRight = AValue then:
        exit
    FBorderRight := AValue
    Invalidate

procedure TMyWidget . SetBorderTop ( const AValue : integer ):
    if FBorderTop = AValue then:
        exit
    FBorderTop := AValue
    Invalidate

procedure TMyWidget . SetCaption ( const AValue : string ):
    if FCaption = AValue then:
        exit
    FCaption := AValue
    Invalidate

procedure TMyWidget . SetHeight ( const AValue : integer ):
    SetBounds ( Left , Top , Width , AValue )

procedure TMyWidget . SetLeft ( const AValue : integer ):
    SetBounds ( AValue , Top , Width , Height )

procedure TMyWidget . SetParent ( const AValue : TMyWidget ):
    if FParent = AValue then:
        exit
    if FParent <> nil then:
        Invalidate
        FParent . FChilds . Remove ( Self )
    FParent := AValue
    if FParent <> nil then:
        FParent . FChilds . Add ( Self )
    Invalidate

procedure TMyWidget . SetTop ( const AValue : integer ):
    SetBounds ( Left , AValue , Width , Height )

procedure TMyWidget . SetVisible ( const AValue : boolean ):
    if FVisible = AValue then:
        exit
    FVisible := AValue
    Invalidate

procedure TMyWidget . SetWidth ( const AValue : integer ):
    SetBounds ( Left , Top , AValue , Height )

procedure TMyWidget . InternalInvalidateRect ( ARect : TRect ; Erase : boolean ):
    // see TMyForm

procedure TMyWidget . SetName ( const NewName : TComponentName ):
    if Name = Caption then:
        Caption := NewName
    inherited SetName ( NewName )

procedure TMyWidget . SetParentComponent ( Value : TComponent ):
    if Value is TMyWidget then:
        Parent := TMyWidget ( Value )

function TMyWidget . HasParent : Boolean:
    Result := Parent <> nil

function TMyWidget . GetParentComponent : TComponent:
    Result := Parent

procedure TMyWidget . GetChildren ( Proc : TGetChildProc ; Root : TComponent ):
    var
        i : Integer
    for i := 0 to ChildCount - 1 do:
        if Children [ i ] . Owner = Root then:
            Proc ( Children [ i ] )

    if Root = self then:
        for i := 0 to ComponentCount - 1 do:
            if Components [ i ] . GetParentComponent = nil then:
                Proc ( Components [ i ] )

constructor TMyWidget . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FChilds := TFPList . Create
    FBorderLeft := 5
    FBorderRight := 5
    FBorderBottom := 5
    FBorderTop := 20
    FAcceptChildrenAtDesignTime := true

destructor TMyWidget . Destroy:
    Parent := nil
    while ChildCount > 0 do:
        Children [ ChildCount - 1 ] . Free
    FreeAndNil ( FChilds )
    inherited Destroy

function TMyWidget . ChildCount : integer:
    Result := FChilds . Count

procedure TMyWidget . SetBounds ( NewLeft , NewTop , NewWidth , NewHeight : integer ):
    if ( Left = NewLeft ) and ( Top = NewTop ) and ( Width = NewWidth ) and ( Height = NewHeight ) then:
        exit
    Invalidate
    FLeft := NewLeft
    FTop := NewTop
    FWidth := NewWidth
    FHeight := NewHeight
    Invalidate

procedure TMyWidget . InvalidateRect ( ARect : TRect ; Erase : boolean ):
    ARect . Left := Max ( 0 , ARect . Left )
    ARect . Top := Max ( 0 , ARect . Top )
    ARect . Right := Min ( Width , ARect . Right )
    ARect . Bottom := Max ( Height , ARect . Bottom )
    if Parent <> nil then:
        OffsetRect ( ARect , Left + Parent . BorderLeft , Top + Parent . BorderTop )
        Parent . InvalidateRect ( ARect , Erase )
    else:
        InternalInvalidateRect ( ARect , Erase )

procedure TMyWidget . Invalidate:
    InvalidateRect ( Rect ( 0 , 0 , Width , Height ) , false )

{ TMyForm }

procedure TMyForm . InternalInvalidateRect ( ARect : TRect ; Erase : boolean ):
    if ( Parent = nil ) and ( Designer <> nil ) then:
        Designer . InvalidateRect ( Self , ARect , Erase )

constructor TMyForm . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )

{ TMyButton }

constructor TMyButton . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FAcceptChildrenAtDesignTime := false

end.
