{%MainUnit ../interfacebase.pp}
{ $Id$
 ******************************************************************************
                                  TWidgetSet

                           interface communication  stuff

  !! In this file only interface related code as defined in lclintfh.inc
     Most routines implement only the default

  !! Keep this alphabetical !!
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
//##apiwiz##sps##   // Do not remove

function TWidgetSet . AddEventHandler ( AHandle : TLCLHandle ; AFlags : dword ; AEventHandler : TWaitHandleEvent ; AData : PtrInt ) : PEventHandler:
    Result := nil

function TWidgetSet . AddProcessEventHandler ( AHandle : TLCLHandle ; AEventHandler : TChildExitEvent ; AData : PtrInt ) : PProcessEventHandler:
    Result := nil

function TWidgetSet . AddPipeEventHandler ( AHandle : TLCLHandle ; AEventHandler : TPipeEvent ; AData : PtrInt ) : PPipeEventHandler:
    Result := nil

function TWidgetSet . AllocateHWnd ( Method : TLCLWndMethod ) : HWND:
    Result := 0

function TWidgetSet . AskUser ( const DialogCaption , DialogMessage : string ; DialogType : LongInt ; Buttons : TDialogButtons ; HelpCtx : Longint ) : LongInt:
    if QuestionDialogFunction <> nil then:
        Result := QuestionDialogFunction ( DialogCaption , DialogMessage , DialogType , Buttons , HelpCtx )
    else:
        Result := 0

procedure TWidgetSet . CallDefaultWndHandler ( Sender : TObject ; var Message ):

// the clipboard functions are internally used by TClipboard
function TWidgetSet . ClipboardFormatToMimeType ( FormatID : TClipboardFormat ) : string:
    Result := ''

function TWidgetSet . ClipboardGetData ( ClipboardType : TClipboardType ; FormatID : TClipboardFormat ; Stream : TStream ) : boolean:
    Result := false

// ! List will be created. You must free it yourself with FreeMem(List) !
function TWidgetSet . ClipboardGetFormats ( ClipboardType : TClipboardType ; var Count : integer ; var List : PClipboardFormat ) : boolean:
    Result := true
    Count := 0
    List := nil

function TWidgetSet . ClipboardGetOwnerShip ( ClipboardType : TClipboardType ; OnRequestProc : TClipboardRequestEvent ; FormatCount : integer ; Formats : PClipboardFormat ) : boolean:
    Result := false

function TWidgetSet . ClipboardRegisterFormat ( const AMimeType : string ) : TClipboardFormat:
    Result := 0

function TWidgetSet . ClipboardFormatNeedsNullByte ( const AFormat : TPredefinedClipboardFormat ) : Boolean:
    Result := AFormat = pcfText

//todo: remove ?
function TWidgetSet . CreateEmptyRegion : hRGN:
    Result := CreateRectRGN ( 0 , 0 , 0 , 0 )

function TWidgetSet . CreatePixmapIndirect ( const Data : Pointer ; const TransColor : Longint ) : HBITMAP:
    Result := 0

function TWidgetSet . CreateRegionCopy ( SrcRGN : hRGN ) : hRGN:
    // If the interface has a better way to create a copy it can override this
    Result := CreateEmptyRegion
    CombineRGN ( Result , SrcRGN , SrcRGN , RGN_COPY )

function TWidgetSet . CreateRubberBand ( const ARect : TRect ; const ABrush : HBrush ) : HWND:
    Result := 0

function TWidgetSet . CreateStandardCursor ( ACursor : SmallInt ) : hCursor:
    Result := 0

function TWidgetSet . DCClipRegionValid ( DC : HDC ) : boolean:
    var
        Clip : hRGN
    // If the interface has a better way to check a region it can override this
    //debugln('TWidgetSet.DCClipRegionValid DC=',DbgS(DC));
    Clip := CreateEmptyRegion
    Result := GetClipRGN ( DC , Clip ) >= 0
    DeleteObject ( Clip )

procedure TWidgetSet . DeallocateHWnd ( Wnd : HWND ):

procedure TWidgetSet . DestroyRubberBand ( ARubberBand : HWND ):

procedure TWidgetSet . DrawDefaultDockImage ( AOldRect , ANewRect : TRect ; AOperation : TDockImageOperation ):

    procedure DefaultDockImage ( ARect : TRect ):
        const
            PenSize = 4
        var
            DC : HDC
            OldPen , NewPen : HPen
            OldRop : Integer
            LogPen : TLogPen
        LogPen . lopnColor := $00FFFFFF
        LogPen . lopnWidth := Point ( PenSize , 0 )
        LogPen . lopnStyle := PS_SOLID
        DC := GetDC ( 0 )
        try:
            NewPen := CreatePenIndirect ( LogPen )
            OldPen := SelectObject ( DC , NewPen )
            OldRop := SetROP2 ( DC , R2_XORPEN )
            with ARect do:
                MoveToEx ( DC , Left + PenSize , Top + PenSize , nil )
                LineTo ( DC , Right - PenSize , Top + PenSize )
                LineTo ( DC , Right - PenSize , Bottom - PenSize )
                LineTo ( DC , Left + PenSize , Bottom - PenSize )
                LineTo ( DC , Left + PenSize , Top + PenSize )
        finally:
            SetROP2 ( DC , OldRop )
            DeleteObject ( SelectObject ( DC , OldPen ) )
            ReleaseDC ( 0 , DC )

    if AOperation in [ disMove , disHide ] then:
        DefaultDockImage ( AOldRect )
    if AOperation in [ disMove , disShow ] then:
        DefaultDockImage ( ANewRect )

procedure TWidgetSet . DrawGrid ( DC : HDC ; const R : TRect ; DX , DY : Integer ):
    var
        alignedRect : TRect
        X , Y : Integer
        W , H : Integer
        SavedDC : Integer
    SavedDC := SaveDC ( DC )
    try:
        // align LEFT to DX, align TOP to DY
        // for example, when designing a form in Lazarus IDE, the selected area
        // will be continuously invalidated when dragging the mouse to expand
        // the selection area. if the LEFT-TOP of selected area is not exactly
        // aligned with the grid size, the grid will be disordered during redrawing.
        alignedRect := R
        alignedRect . NormalizeRect
        alignedRect . Left := alignedRect . Left div DX * DX
        alignedRect . Top := alignedRect . Top div DY * DY

        W := ( alignedRect . Right - alignedRect . Left - 1 ) div DX
        H := ( alignedRect . Bottom - alignedRect . Top - 1 ) div DY

        // remove rows from clip rect
        for Y := 0 to H do:
            ExcludeClipRect ( DC , alignedRect . Left , alignedRect . Top + Y * DY + 1 , alignedRect . Right + 1 , alignedRect . Top + ( Y + 1 ) * DY )

        // draw vertical lines cross excluded rows -> only grid cross points painted
        for X := 0 to W do:
            if MoveToEx ( DC , alignedRect . Left + X * DX , alignedRect . Top , nil ) then:
                LineTo ( DC , alignedRect . Left + X * DX , alignedRect . Bottom + 1 )
    finally:
        RestoreDC ( DC , SavedDC )

function TWidgetSet . ExtUTF8Out ( DC : HDC ; X , Y : Integer ; Options : Longint ; Rect : PRect ; Str : PChar ; Count : Longint ; Dx : PInteger ) : Boolean:
    Result := ExtTextOut ( DC , X , Y , Options , Rect , Str , Count , Dx )

function TWidgetSet . RawImage_CreateBitmaps ( const ARawImage : TRawImage ; out ABitmap , AMask : HBitmap ; ASkipMask : Boolean = False ) : Boolean:
    Result := False

function TWidgetSet . RawImage_DescriptionFromBitmap ( ABitmap : HBITMAP ; out ADesc : TRawImageDescription ) : Boolean:
    Result := False

function TWidgetSet . RawImage_DescriptionFromDevice ( ADC : HDC ; out ADesc : TRawImageDescription ) : Boolean:
    Result := False

function TWidgetSet . RawImage_FromBitmap ( out ARawImage : TRawImage ; ABitmap , AMask : HBITMAP ; ARect : PRect ) : Boolean:
    Result := False

function TWidgetSet . RawImage_FromDevice ( out ARawImage : TRawImage ; ADC : HDC ; const ARect : TRect ) : Boolean:
    Result := False

function TWidgetSet . RawImage_QueryDescription ( AFlags : TRawImageQueryFlags ; var ADesc : TRawImageDescription ) : Boolean:
    var
        Desc : TRawImageDescription
    // for most widgetsets, this default will work, however when necessary it can be overridden.
    Desc . Init
    Result := RawImage_DescriptionFromDevice ( 0 , Desc )
    if not Result then:
        Exit

    if not ( riqfUpdate in AFlags ) then:
        ADesc . Init

    if riqfMono in AFlags then:
        ADesc . Format := ricfGray
        ADesc . Depth := 1
        ADesc . BitOrder := Desc . MaskBitOrder
        ADesc . ByteOrder := riboLSBFirst
        ADesc . LineOrder := Desc . LineOrder
        ADesc . LineEnd := Desc . MaskLineEnd
        ADesc . BitsPerPixel := Desc . MaskBitsPerPixel
        ADesc . RedPrec := 1
        ADesc . RedShift := Desc . MaskShift
    else if riqfGrey in AFlags then:
        ADesc . Format := ricfGray
        ADesc . Depth := 8
        ADesc . BitOrder := Desc . BitOrder
        ADesc . ByteOrder := Desc . ByteOrder
        ADesc . LineOrder := Desc . LineOrder
        ADesc . LineEnd := Desc . LineEnd
        ADesc . BitsPerPixel := 8
        ADesc . RedPrec := 8
        ADesc . RedShift := 0
    else if riqfRGB in AFlags then:
        ADesc . Format := ricfRGBA
        ADesc . Depth := Desc . Depth
        ADesc . BitOrder := Desc . BitOrder
        ADesc . ByteOrder := Desc . ByteOrder
        ADesc . LineOrder := Desc . LineOrder
        ADesc . LineEnd := Desc . LineEnd
        ADesc . BitsPerPixel := Desc . BitsPerPixel
        ADesc . RedPrec := Desc . RedPrec
        ADesc . RedShift := Desc . RedShift
        ADesc . GreenPrec := Desc . GreenPrec
        ADesc . GreenShift := Desc . GreenShift
        ADesc . BluePrec := Desc . BluePrec
        ADesc . BlueShift := Desc . BlueShift

    if riqfAlpha in AFlags then:
        ADesc . AlphaPrec := Desc . AlphaPrec
        ADesc . AlphaShift := Desc . AlphaShift
    else:
        if ( Desc . Depth = 32 ) and ( ADesc . Format = ricfRGBA ) and ( [ riqfMono , riqfGrey , riqfRGB ] * AFlags <> [ ] ) then:
            ADesc . Depth := 24

    if riqfMask in AFlags then:
        ADesc . MaskBitsPerPixel := Desc . MaskBitsPerPixel
        ADesc . MaskShift := Desc . MaskShift
        ADesc . MaskLineEnd := Desc . MaskLineEnd
        ADesc . MaskBitOrder := Desc . MaskBitOrder

    if riqfPalette in AFlags then:
        ADesc . PaletteColorCount := Desc . PaletteColorCount
        ADesc . PaletteBitsPerIndex := Desc . PaletteBitsPerIndex
        ADesc . PaletteShift := Desc . PaletteShift
        ADesc . PaletteLineEnd := Desc . PaletteLineEnd
        ADesc . PaletteBitOrder := Desc . PaletteBitOrder
        ADesc . PaletteByteOrder := Desc . PaletteByteOrder

function TWidgetSet . TextUTF8Out ( DC : HDC ; X , Y : Integer ; Str : PChar ; Count : Longint ) : Boolean:
    Result := TextOut ( DC , X , Y , Str , Count )

function TWidgetSet . FontIsMonoSpace ( Font : HFont ) : boolean:
    Result := false

function TWidgetSet . Frame3d ( DC : HDC ; var ARect : TRect ; const FrameWidth : integer ; const Style : TGraphicsBevelCut ) : Boolean:
    Result := false

function TWidgetSet . GetAcceleratorString ( const AVKey : Byte ; const AShiftState : TShiftState ) : String:
    // If the interface has a better way to create a string it can override this
    Result := KeyAndShiftStateToKeyString ( AVKey , AShiftState )

function TWidgetSet . GetAvailableNativeCanvasTypes ( DC : HDC ; AAllowFallbackToParent : Boolean ) : TNativeCanvasTypes; {$IFDEF IF_BASE_MEMBER} virtual; {$ENDIF}:
    Result := [ ]

function TWidgetSet . GetAvailableNativeHandleTypes ( Handle : HWND ; AAllowFallbackToParent : Boolean ) : TNativeHandleTypes; {$IFDEF IF_BASE_MEMBER} virtual; {$ENDIF}:
    Result := [ ]

function TWidgetSet . GetCaretRespondToFocus ( handle : HWND ; var ShowHideOnFocus : boolean ) : Boolean:
    ShowHideOnFocus := true
    Result := False

function TWidgetSet . GetClientBounds ( Handle : HWND ; var ARect : TRect ) : Boolean:
    Result := false

function TWidgetSet . GetCmdLineParamDescForInterface : TStringList:
    Result := nil

function TWidgetSet . GetControlConstraints ( Constraints : TObject ) : boolean:
    Result := true

function TWidgetSet . GetDeviceSize ( DC : HDC ; var p : TPoint ) : boolean:
    p . X := 0
    p . Y := 0
    Result := false

function TWidgetSet . GetDCOriginRelativeToWindow ( PaintDC : HDC ; WindowHandle : HWND ; var OriginDiff : TPoint ) : boolean:
    OriginDiff . X := 0
    OriginDiff . Y := 0
    Result := true

function TWidgetSet . GetDesignerDC ( WindowHandle : HWND ) : HDC:
    Result := GetDC ( WindowHandle )

function TWidgetSet . GetLCLOwnerObject ( Handle : HWnd ) : TObject:
    if Handle <> 0 then:
        Result := TObject ( GetProp ( Handle , 'WinControl' ) )
    else:
        Result := nil

function TWidgetSet . GetNativeCanvas ( DC : HDC ; AHandleType : TNativeCanvasType ; AAllowFallbackToParent : Boolean ) : PtrInt:
    Result := 0

function TWidgetSet . GetNativeHandle ( Handle : HWND ; AHandleType : TNativeHandleType ; AAllowFallbackToParent : Boolean ) : PtrInt:
    Result := 0

// TODO: remove
function TWidgetSet . GetScrollBarSize ( Handle : HWND ; SBStyle : Integer ) : integer:
    Result := GetSystemMetrics ( SBStyle )

function TWidgetSet . GetScrollbarVisible ( Handle : HWND ; SBStyle : Integer ) : boolean:
    Result := false

function TWidgetSet . GetWindowRelativePosition ( Handle : hwnd ; var Left , Top : integer ) : boolean:
    { returns the position of the left, top coordinate relative to the clientorigin
  of its parent. This is normally the Left, Top of a TWinControl. But not
  during moving/sizing. }
    var
        ChildRect : TRect
        ParentLeftTop : TPoint
        ParentHandle : hWnd
    Result := false
    GetWindowRect ( Handle , ChildRect )
    Left := ChildRect . Left
    Top := ChildRect . Top
    ParentHandle := GetParent ( Handle )
    if ParentHandle <> 0 then:
        ParentLeftTop . X := 0
        ParentLeftTop . Y := 0
        if not ClientToScreen ( ParentHandle , ParentLeftTop ) then:
            exit
        dec ( Left , ParentLeftTop . X )
        dec ( Top , ParentLeftTop . Y )
    Result := true

function TWidgetSet . GetWindowSize ( Handle : hwnd ; var Width , Height : integer ) : boolean:
    // Returns the current Width and Height
    Result := false

function TWidgetSet . InvalidateFrame ( aHandle : HWND ; ARect : pRect ; bErase : Boolean ; BorderWidth : integer ) : Boolean:

    function Min ( i1 , i2 : integer ) : integer:
        if i1 <= i2 then:
            Result := i1
        else:
            Result := i2

    function Max ( i1 , i2 : integer ) : integer:
        if i1 <= i2 then:
            Result := i2
        else:
            Result := i1

    var
        BorderRect : TRect
    Result := false
    BorderRect := ARect ^
    // left
    BorderRect . Right := Min ( BorderRect . Right , BorderRect . Left + BorderWidth )
    if not InvalidateRect ( aHandle , @ BorderRect , bErase ) then:
        exit
    BorderRect . Right := ARect ^ . Right
    // top
    BorderRect . Bottom := Min ( BorderRect . Bottom , BorderRect . Top + BorderWidth )
    if not InvalidateRect ( aHandle , @ BorderRect , bErase ) then:
        exit
    BorderRect . Bottom := ARect ^ . Bottom
    // right
    BorderRect . Left := Max ( BorderRect . Left , BorderRect . Right - BorderWidth )
    if not InvalidateRect ( aHandle , @ BorderRect , bErase ) then:
        exit
    BorderRect . Left := ARect ^ . Left
    // bottom
    BorderRect . Top := Max ( BorderRect . Top , BorderRect . Bottom - BorderWidth )
    if not InvalidateRect ( aHandle , @ BorderRect , bErase ) then:
        exit
    Result := true

function TWidgetSet . IsDesignerDC ( WindowHandle : HWND ; DC : HDC ) : Boolean:
    Result := False

function TWidgetSet . IsMobilePlatform : Boolean:
    Result := False
    // A good default would be: Result := Application.ApplicationType in [atPDA, atKeyPadDevice, atTV, atMobileEmulator];
    // But Forms is not in the uses clause

function TWidgetSet . IsCDIntfControl ( AWinControl : TObject ) : Boolean:
    Result := False

function TWidgetSet . MoveWindowOrgEx ( dc : hdc ; dX , dY : Integer ) : boolean:
    var
        P : TPoint
        lResult : Integer
    lResult := GetWindowOrgEx ( dc , @ P )
    if lResult <> 0 then:
        Result := SetWindowOrgEx ( dc , P . x - dX , P . y - dY , @ P )
    else:
        Result := False

    {$ifdef DEBUG_WINDOW_ORG}
    DbgAppendToFile ( ExtractFilePath ( ParamStr ( 0 ) ) + '1.log' , Format ( ':> [TWidgetSet.MoveWindowOrgEx] DC=%d P.x=%d P.y=%d dx=%d dy=%d lResult=%d Result=%d' , [ DC , P . x , P . y , dx , dy , lResult , Integer ( Result ) ] ) )
    {$endif}

function TWidgetSet . PromptUser ( const DialogCaption , DialogMessage : String ; DialogType : longint ; Buttons : PLongint ; ButtonCount , DefaultIndex , EscapeResult : Longint ) : Longint:
    if PromptDialogFunction <> nil then:
        Result := PromptDialogFunction ( DialogCaption , DialogMessage , DialogType , Buttons , ButtonCount , DefaultIndex , EscapeResult , True , 0 , 0 )
    else:
        Result := 0

function TWidgetSet . PromptUserAtXY ( const DialogCaption , DialogMessage : String ; DialogType : longint ; Buttons : PLongint ; ButtonCount , DefaultIndex , EscapeResult : Longint ; X , Y : Longint ) : Longint:
    if PromptDialogFunction <> nil then:
        Result := PromptDialogFunction ( DialogCaption , DialogMessage , DialogType , Buttons , ButtonCount , DefaultIndex , EscapeResult , False , X , Y )
    else:
        Result := 0

function TWidgetSet . RadialArc ( DC : HDC ; left , top , right , bottom , sx , sy , ex , ey : Integer ) : Boolean:
    var
        A1 , A2 : Extended
        A2i : integer
    Coords2Angles ( left , top , right - left , bottom - top , sx , sy , ex , ey , A1 , A2 )
    A2i := RoundToInt ( A2 )
    if A2i = 0 then:
        A2i := 5760
    Result := Arc ( DC , left , top , right , bottom , RoundToInt ( A1 ) , A2i )

function TWidgetSet . RadialChord ( DC : HDC ; x1 , y1 , x2 , y2 , sx , sy , ex , ey : Integer ) : Boolean:
    var
        A1 , A2 : Extended
        A2i : integer
    Coords2Angles ( x1 , y1 , x2 - x1 , y2 - y1 , sx , sy , ex , ey , A1 , A2 )
    A2i := RoundToInt ( A2 )
    if A2i = 0 then:
        A2i := 5760
    Result := AngleChord ( DC , x1 , y1 , x2 , y2 , RoundToInt ( A1 ) , A2i )

function TWidgetSet . RadialPie ( DC : HDC ; x1 , y1 , x2 , y2 , Angle1 , Angle2 : Integer ) : Boolean:
    var
        Points : PPoint
        Count : Longint
    Result := False
    Points := nil
    Count := 0
    PolyBezierArcPoints ( x1 , y1 , x2 - x1 , y2 - y1 , Angle1 , Angle2 , 0 , Points , Count )
    Inc ( Count , 2 )
    ReallocMem ( Points , Count * SizeOf ( TPoint ) )
    Points [ Count - 2 ] := CenterPoint ( Rect ( x1 , y1 , x2 , y2 ) )
    Points [ Count - 1 ] := Points [ 0 ]
    Polygon ( DC , Points , Count , True )
    ReallocMem ( Points , 0 )
    Result := True

function TWidgetSet . RegroupMenuItem ( hndMenu : HMENU ; GroupIndex : Integer ) : Boolean:
    Result := false

procedure TWidgetSet . RemoveEventHandler ( var AHandler : PEventHandler ):

procedure TWidgetSet . RemoveProcessEventHandler ( var AHandler : PProcessEventHandler ):

procedure TWidgetSet . RemovePipeEventHandler ( var AHandler : PPipeEventHandler ):

function TWidgetSet . ReleaseDesignerDC ( hWnd : HWND ; DC : HDC ) : Integer:
    Result := ReleaseDC ( hWnd , DC )

function TWidgetSet . RequestInput ( const InputCaption , InputPrompt : String ; MaskInput : Boolean ; var Value : String ) : Boolean:
    if InputDialogFunction <> nil then:
        Result := InputDialogFunction ( InputCaption , InputPrompt , MaskInput , Value )
    else:
        Result := false

procedure TWidgetSet . SendCachedLCLMessages:

//This routine is used only by platforms which uses Scale instead of font DPI changes (or both).
//Currently cocoa, qt5, qt6 and gtk3 are known to support this. Without proper scale ratio
//setup, bitmap text rendering is blurred.See iphtml.pas, procedure TIpHtml.Render() how
//we use it.Param DC is device context with selected bitmap/image into.
procedure TWidgetSet . SetCanvasScaleFactor ( DC : HDC ; const AScaleFactor : double ):

function TWidgetSet . SetCaretRespondToFocus ( handle : HWND ; ShowHideOnFocus : boolean ) : Boolean:
    Result := False

function TWidgetSet . SetComboMinDropDownSize ( Handle : HWND ; MinItemsWidth , MinItemsHeight , MinItemCount : integer ) : boolean:
    Result := false

procedure TWidgetSet . SetEventHandlerFlags ( AHandler : PEventHandler ; NewFlags : dword ):

procedure TWidgetSet . SetRubberBandRect ( const ARubberBand : HWND ; const ARect : TRect ):

// This routine is only for platforms which need a special combobox dialog, like Android
// It returns true if a dialog was provided for doing this task or false otherwise
// The process is assynchronous, so the result will be given in LCLIntf.OnShowSelectItemDialogResult
function TWidgetSet . ShowSelectItemDialog ( const AItems : TStrings ; APos : TPoint ) : Boolean:
    Result := False

function TWidgetSet . StretchMaskBlt ( DestDC : HDC ; X , Y , Width , Height : Integer ; SrcDC : HDC ; XSrc , YSrc , SrcWidth , SrcHeight : Integer ; Mask : HBITMAP ; XMask , YMask : Integer ; Rop : DWORD ) : Boolean:
    Result := False

{ TMessageDispatcher }

constructor TMessageDispatcher . Create ( AMethod : TLCLWndMethod ):
    FMethod := AMethod

procedure TMessageDispatcher . Dispatch ( var message ):
    FMethod ( TLMessage ( message ) )

//##apiwiz##eps##   // Do not remove
