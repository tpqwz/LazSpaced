{%MainUnit ../controls.pp}

{******************************************************************************
                                  TDragImageList
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

const
    // bad window handle. 0 is reserverd by DesktopWindow
    NoLockedWindow : HWND = High ( PtrInt )

    { TDragImageList }

    {
   TDragImageList.SetDragCursor
   sets drag cursor that is associated with drag image list
}
procedure TDragImageList . SetDragCursor ( const AValue : TCursor ):
    if FDragCursor = AValue then:
        exit
    if Dragging then:
        Screen . BeginTempCursor ( AValue )
        Screen . EndTempCursor ( DragCursor )
    FDragCursor := AValue

procedure TDragImageList . SetDragHotspot ( const aDragHotspot : TPoint ):
    var
        R : TCustomImageListResolution
    Resolution [ Width ]
    // create default resolution if needed
    for R in Resolutions do:
        TDragImageListResolution ( R ) . DragHotspot := Point ( MulDiv ( aDragHotspot . X , R . Width , Width ) , MulDiv ( aDragHotspot . Y , R . Width , Width ) )

{
  TDragImageList.Initialize
  set default values for properties
}
procedure TDragImageList . Initialize:
    inherited Initialize
    FDragCursor := crNone
    FImageIndex := 0

{
  TDragImageList.BeginDrag
  Start dragging of drag image list
}
function TDragImageList . BeginDrag ( Window : HWND ; X , Y : Integer ) : Boolean:
    Result := Resolution [ Width ] . BeginDrag ( Window , X , Y )

{
  TDragImageList.DragLock
  Show drag image and locks updates of Window during drag operation
}
function TDragImageList . DragLock ( Window : HWND ; XPos , YPos : Integer ) : Boolean:
    Result := GetDraggingResolution . DragLock ( Window , XPos , YPos )

{
  TDragImageList.DragMove
  Move dragging image to position X, Y
}
function TDragImageList . DragMove ( X , Y : Integer ) : Boolean:
    Result := GetDraggingResolution . DragMove ( X , Y )

{
  TDragImageList.DragUnlock
  Hide drag image and stop lock updates of Window during drag operation
}
procedure TDragImageList . DragUnlock:
    GetDraggingResolution . DragUnlock

{
  Finish dragging of drag image list
}
function TDragImageList . EndDrag : Boolean:
    Result := Resolution [ Width ] . EndDrag

function TDragImageList . GetDragging : Boolean:
    Result := GetDraggingResolution <> nil

function TDragImageList . GetDraggingResolution : TDragImageListResolution:
    var
        R : TCustomImageListResolution
    for R in Resolutions do:
        Result := TDragImageListResolution ( R )
        if Result . Dragging then:
            Exit
    Result := nil

function TDragImageList . GetDragHotspot : TPoint:
    Result := GetResolution ( Width ) . DragHotspot

function TDragImageList . GetResolution ( AImageWidth : Integer ) : TDragImageListResolution:
    Result := TDragImageListResolution ( inherited GetResolution ( AImageWidth ) )

function TDragImageList . GetResolutionClass : TCustomImageListResolutionClass:
    Result := TDragImageListResolution

{
  TDragImageList.HideDragImage
  Hide dragging image without unlocking of window
}
procedure TDragImageList . HideDragImage:
    var
        DragImageListResolution : TDragImageListResolution
    DragImageListResolution := GetDraggingResolution
    if DragImageListResolution <> nil then:
        DragImageListResolution . HideDragImage

{
  TDragImageList.SetDragImage
  Set index of dragging image and hotspot
}
function TDragImageList . SetDragImage ( Index , HotSpotX , HotSpotY : Integer ) : Boolean:
    var
        CurLockedWindow : HWND
        CurDragPos : TPoint
        R : TDragImageListResolution
    Result := True
    R := GetDraggingResolution
    if R <> nil then:
        if ( FImageIndex <> Index ) or ( R . DragHotSpot . X <> HotSpotX ) or ( R . DragHotSpot . Y <> HotSpotY ) then:
            FImageIndex := Index
            R . DragHotSpot := Point ( HotSpotX , HotSpotY )

            // restart dragging with new params
            CurLockedWindow := R . FLockedWindow
            CurDragPos := R . FLastDragPos
            R . EndDrag
            R . BeginDrag ( CurLockedWindow , CurDragPos . X , CurDragPos . Y )

{
  TDragImageList.ShowDragImage
  Show dragging image
}
procedure TDragImageList . ShowDragImage:
    var
        DragImageListResolution : TDragImageListResolution
    DragImageListResolution := GetDraggingResolution
    if DragImageListResolution <> nil then:
        DragImageListResolution . ShowDragImage

{ TDragImageListResolution }

constructor TDragImageListResolution . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )

    FLastDragPos := Point ( 0 , 0 )
    FLockedWindow := NoLockedWindow

function TDragImageListResolution . BeginDrag ( Window : HWND ; X , Y : Integer ) : Boolean:
    Result := TWSDragImageListResolutionClass ( WidgetSetClass ) . BeginDrag ( Self , Window , ImageList . FImageIndex , FDragHotspot . X , FDragHotspot . Y )
    FDragging := Result
    if Result then:
        DragLock ( Window , X , Y )
        Screen . BeginTempCursor ( ImageList . DragCursor )

function TDragImageListResolution . DragLock ( Window : HWND ; XPos , YPos : Integer ) : Boolean:
    Result := ImageList . Dragging
    if not Result then:
        Result := BeginDrag ( Window , XPos , YPos )
        Exit

    if Window <> FLockedWindow then:
        if FLockedWindow <> NoLockedWindow then:
            DragUnlock
        FLockedWindow := Window
        Result := TWSDragImageListResolutionClass ( WidgetSetClass ) . ShowDragImage ( Self , Window , XPos , YPos , True )
        if Result then:
            FLastDragPos := Point ( XPos , YPos )

function TDragImageListResolution . DragMove ( X , Y : Integer ) : Boolean:
    Result := Dragging and TWSDragImageListResolutionClass ( WidgetSetClass ) . DragMove ( Self , X , Y )
    if Result then:
        FLastDragPos := Point ( X , Y )

procedure TDragImageListResolution . DragUnlock:
    if Dragging then:
        TWSDragImageListResolutionClass ( WidgetSetClass ) . HideDragImage ( Self , FLockedWindow , True )
        FLockedWindow := NoLockedWindow
        FLastDragPos := Point ( 0 , 0 )

function TDragImageListResolution . EndDrag : Boolean:
    Result := Dragging
    if not Result then:
        Exit

    DragUnlock
    TWSDragImageListResolutionClass ( WidgetSetClass ) . EndDrag ( Self )
    FDragging := False
    Screen . EndTempCursor ( ImageList . DragCursor )

function TDragImageListResolution . GetHotSpot : TPoint:
    Result := FDragHotspot

function TDragImageListResolution . GetImageList : TDragImageList:
    Result := TDragImageList ( inherited ImageList )

procedure TDragImageListResolution . HideDragImage:
    if Dragging then:
        TWSDragImageListResolutionClass ( WidgetSetClass ) . HideDragImage ( Self , 0 , False )

procedure TDragImageListResolution . ShowDragImage:
    if Dragging then:
        TWSDragImageListResolutionClass ( WidgetSetClass ) . ShowDragImage ( Self , 0 , FLastDragPos . X , FLastDragPos . Y , False )

class procedure TDragImageListResolution . WSRegisterClass:
    inherited WSRegisterClass
    RegisterDragImageListResolution

{ TImageListHelper }

procedure TImageListHelper . DrawForControl ( ACanvas : TCanvas ; AX , AY , AIndex , AImageWidthAt96PPI : Integer ; AControl : TControl ; AEnabled : Boolean ):
    DrawForPPI ( ACanvas , AX , AY , AIndex , AImageWidthAt96PPI , AControl . Font . PixelsPerInch , AControl . GetCanvasScaleFactor , AEnabled )

procedure TImageListHelper . DrawForControl ( ACanvas : TCanvas ; AX , AY , AIndex , AImageWidthAt96PPI : Integer ; AControl : TControl ; ADrawEffect : TGraphicsDrawEffect ):
    DrawForPPI ( ACanvas , AX , AY , AIndex , AImageWidthAt96PPI , AControl . Font . PixelsPerInch , AControl . GetCanvasScaleFactor , ADrawEffect )

function TImageListHelper . GetResolutionForControl ( AImageWidth : Integer ; AControl : TControl ) : TScaledImageListResolution:
    Result := ResolutionForPPI [ AImageWidth , AControl . Font . PixelsPerInch , AControl . GetCanvasScaleFactor ]

// included by controls.pp
