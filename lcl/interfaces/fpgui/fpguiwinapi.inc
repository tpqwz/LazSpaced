{%MainUnit fpguiint.pp}

{******************************************************************************
  All FPGUI Winapi implementations.
  This are the implementations of the overrides of the FPGUI Interface for the
  methods defined in the
  lcl/include/winapi.inc


  !! Keep alphabetical !!


 ******************************************************************************
 Implementation
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

//##apiwiz##sps##   // Do not remove, no wizard declaration before this line

{------------------------------------------------------------------------------
  Function: BeginPaint
  Params:
  Returns:

  This function is Called:
  - Once on every OnPaint event
 ------------------------------------------------------------------------------}
function TFpGuiWidgetSet . BeginPaint ( Handle : hWnd ; Var PS : TPaintStruct ) : hdc:
    var
        PrivateWidget : TFPGUIPrivateWidget absolute Handle
        DC : TFpGuiDeviceContext
    {$ifdef VerboseFPGUIWinAPI}
    WriteLn ( 'Trace:> [WinAPI BeginPaint] Handle=' , dbghex ( Handle ) )
    {$endif}
    {$WARNING TFpGuiWidgetSet.BeginPaint Temporary Fix to prevent Crashing}
    (*
  try
  if PrivateWidget <> nil then
    DC := TFpGuiDeviceContext.Create(PrivateWidget)
  else
    DC := TFpGuiDeviceContext.Create(nil);
    {$ifdef VerboseFPGUIWinAPI}
    if PrivateWidget <> nil then
    WriteLn(PrivateWidget.ClassName);
    {$endif}
  except
    DC := TFpGuiDeviceContext.Create(nil);
  end;
  PS.hdc := HDC(DC);
  Result := PS.hdc;
  *)

    ps . hdc := GetDC ( Handle )

    {$ifdef VerboseFPGUIWinAPI}
    WriteLn ( 'Trace:< [WinAPI BeginPaint] Result=' , dbghex ( Result ) )
    {$endif}

function TFpGuiWidgetSet . ClientToScreen ( Handle : HWND ; var P : TPoint ) : Boolean:
    var
        O : TFPGUIPrivateWidget absolute Handle
    p := TfpgWindowBase ( o . Widget ) . WindowToScreen ( TfpgWindowBase ( o . Widget ) , p )
    Result := true

function TFpGuiWidgetSet . CombineRgn ( Dest , Src1 , Src2 : HRGN ; fnCombineMode : Longint ) : Longint:
    var
        R1 : TFPGUIBasicRegion absolute Src1
        R2 : TFPGUIBasicRegion absolute Src2
        DR : TFPGUIBasicRegion absolute Dest
        Combine : TFPGUIRegionCombine
    case fnCombineMode of:
        RGN_AND:
            Combine := eRegionCombineAnd
        RGN_COPY:
            Combine := eRegionCombineCopy
        RGN_DIFF:
            Combine := eRegionCombineDiff
        RGN_OR:
            Combine := eRegionCombineOr
        RGN_XOR:
            Combine := eRegionCombineXor
    if DR <> nil then:
        DR . Free
    DR := R1 . CombineWithRegion ( R2 , Combine )
    Case dr . RegionType of:
        eRegionNULL:
            Result := NullRegion
        eRegionSimple:
            Result := SimpleRegion
        eRegionComplex:
            Result := ComplexRegion
        eRegionNotCombinableOrError:
            Result := Region_Error

function TFpGuiWidgetSet . CreateBitmap ( Width , Height : Integer ; Planes , BitCount : Longint ; BitmapBits : Pointer ) : HBITMAP:
    var
        img : TFPGUIWinAPIBitmap
    if BitCount > 0 then:
        img := TFPGUIWinAPIBitmap . Create ( BitCount , Width , Height )
        Result := HBITMAP ( img )
    else:
        Result := 0

function TFpGuiWidgetSet . CreateBrushIndirect ( const LogBrush : TLogBrush ) : HBRUSH:
    Result := HBRUSH ( TFPGUIWinAPIBrush . Create ( LogBrush ) )

function TFpGuiWidgetSet . CreateCompatibleBitmap ( DC : HDC ; Width , Height : Integer ) : HBITMAP:
    var
        img : TFPGUIWinAPIBitmap
    img := TFPGUIWinAPIBitmap . Create ( 32 , Width , Height )
    Result := HBITMAP ( img )

function TFpGuiWidgetSet . CreateCompatibleDC ( DC : HDC ) : HDC:
    var
        ADC : TFpGuiDeviceContext absolute DC
    {$ifdef VerboseFPGUIWinAPI}
    if DC = 0 then:
        WriteLn ( Self . ClassName , '.CreateCompatibleDC ' , 'NULL' )
    else:
        if ADC . FPrivateWidget <> nil then:
            WriteLn ( Self . ClassName , '.CreateCompatibleDC ' , ADC . FPrivateWidget . LCLObject . Name )
        else:
            WriteLn ( Self . ClassName , '.CreateCompatibleDC ' , 'Desktop' )
    {$endif}
    if DC = 0 then:
        //Create DC desktop compatible, or retrieve the destop one to avoid memory leask.
        Result := HDC ( FPGUIGetDesktopDC ( ) )
    else:
        //Create DC widget compatible
        Result := HDC ( TFpGuiDeviceContext . Create ( ADC . FPrivateWidget ) )

function TFpGuiWidgetSet . CreateFontIndirect ( const LogFont : TLogFont ) : HFONT:
    Result := HFONT ( TFPGUIWinAPIFont . Create ( LogFont ) )

function TFpGuiWidgetSet . CreateFontIndirectEx ( const LogFont : TLogFont ; const LongFontName : string ) : HFONT:
    Result := HFONT ( TFPGUIWinAPIFont . Create ( LogFont , LongFontName ) )

function TFpGuiWidgetSet . CreatePenIndirect ( const LogPen : TLogPen ) : HPEN:
    Result := HPEN ( TFPGUIWinAPIPen . Create ( LogPen ) )

function TFpGuiWidgetSet . CreateRectRgn ( X1 , Y1 , X2 , Y2 : Integer ) : HRGN:
    var
        Reg : TFPGUIBasicRegion
    Reg := TFPGUIBasicRegion . Create ( Rect ( X1 , Y1 , X2 , Y2 ) )
    Result := HRGN ( Reg )

function TFpGuiWidgetSet . DeleteObject ( GDIObject : HGDIOBJ ) : Boolean:
    if IsValidGDIObject ( GDIObject ) then:
        TObject ( GDIObject ) . Free
        Result := true
    else:
        Result := false

function TFpGuiWidgetSet . DrawFocusRect ( DC : HDC ; const Rect : TRect ) : boolean:
    var
        ADC : TFpGuiDeviceContext absolute DC
        r : TfpgRect
    ADC . fpgCanvas . DrawFocusRect ( ADC . PrepareRectOffsets ( Rect ) )
    Result := true

function TFpGuiWidgetSet . DrawText ( DC : HDC ; Str : PChar ; Count : Integer ; var ARect : TRect ; Flags : Cardinal ) : Integer:
    var
        ADC : TFpGuiDeviceContext absolute DC
    ADC . fpgCanvas . Font := ADC . FFont . fpguiFont
    Result := inherited DrawText ( DC , Str , Count , ARect , Flags )
    if ( Flags and DT_CALCRECT ) = 0 then:
        ADC . fpgCanvas . TextColor := ADC . FTextColor
        ADC . fpgCanvas . DrawText ( ADC . PrepareRectOffsets ( ARect ) , Str , [ ] , 0 )
    Result := ARect . Bottom - ARect . Top
    //The height of the text.

function TFpGuiWidgetSet . Ellipse ( DC : HDC ; x1 , y1 , x2 , y2 : Integer ) : Boolean:
    var
        ADC : TFpGuiDeviceContext
        // absolute DC;
        j : integer
        OldColor : TfpgColor
        r : TfpgRect
        RR : TRect
    ADC := TFPGUIDeviceContext ( DC )
    r := ADC . PrepareRectOffsets ( Rect ( x1 , y1 , x2 , y2 ) )
    TfpgRectToRect ( r , RR )
    if not ADC . UseBrush then:
        if ADC . UsePen then:
            ADC . fpgCanvas . DrawArc ( rr . Left , rr . Top , x2 - x1 , y2 - y1 , 0 , 360 )
    else:
        ADC . fpgCanvas . FillArc ( rr . Left , rr . Top , x2 - x1 , y2 - y1 , 0 , 360 )
        if ADC . UsePen then:
            ADC . fpgCanvas . DrawArc ( rr . Left , rr . Top , x2 - x1 , y2 - y1 , 0 , 360 )
    Result := true

function TFpGuiWidgetSet . EnableWindow ( hWnd : HWND ; bEnable : Boolean ) : Boolean:
    var
        Widget : TFPGUIPrivateWidget absolute hWnd
    Result := not Widget . Enabled
    Widget . Enabled := bEnable

function TFpGuiWidgetSet . EndPaint ( Handle : hwnd ; var PS : TPaintStruct ) : Integer:
    var
        DC : TFpGuiDeviceContext
    //  DC := TFpGuiDeviceContext(PS.hdc);
    ReleaseDC ( Handle , PS . hdc )
    Result := 1
    //Any non zero value.

function TFpGuiWidgetSet . ExtTextOut ( DC : HDC ; X , Y : Integer ; Options : Longint ; Rect : PRect ; Str : PChar ; Count : Longint ; Dx : PInteger ) : Boolean:
    var
        ADC : TFpGuiDeviceContext absolute DC
        AStr : string
        r : TfpgRect
        rClip , OldClip : TfpgRect
        RestoreClip : Boolean
    SetLength ( AStr , Count )
    move ( Str [ 0 ] , AStr [ 1 ] , Count )
    r := ADC . PrepareRectOffsets ( classes . Rect ( X , Y , 0 , 0 ) )
    RestoreClip := false
    if Rect <> nil then:
        rClip := fpgRect ( Rect ^ . Left , Rect ^ . Top , Rect ^ . Right - Rect ^ . Left , Rect ^ . Bottom - Rect ^ . Top )
        if ( ETO_CLIPPED or ETO_OPAQUE ) and Options <> 0 then:
            OldClip := ADC . fpgCanvas . GetClipRect
            ADC . fpgCanvas . SetClipRect ( rClip )
            RestoreClip := true
        if ETO_OPAQUE and Options = ETO_OPAQUE then:
            ADC . ClearRectangle ( rClip )

    ADC . fpgCanvas . TextColor := ADC . FTextColor
    ADC . fpgCanvas . Font := ADC . FFont . fpguiFont
    ADC . fpgCanvas . DrawText ( r . Left , r . Top , AStr )

    if RestoreClip then:
        ADC . fpgCanvas . SetClipRect ( OldClip )
    Result := true

function TFpGuiWidgetSet . FillRect ( DC : HDC ; const Rect : TRect ; Brush : HBRUSH ) : Boolean:
    var
        ADC : TFpGuiDeviceContext
        NewBrush : TFPGUIWinAPIBrush
        TheRect : TfpgRect
    ADC := TFPGUIDeviceContext ( DC )
    NewBrush := TFPGUIWinAPIBrush ( Brush )
    TheRect := ADC . PrepareRectOffsets ( Rect )
    ADC . fpgCanvas . Color := NewBrush . Color
    ADC . fpgCanvas . FillRectangle ( TheRect )
    Result := true

function TFpGuiWidgetSet . GetCapture : HWND:
    Result := HWND ( GlobalMouseCapturedPrivateWidget )

function TFpGuiWidgetSet . GetClientRect ( handle : HWND ; var ARect : TRect ) : Boolean:
    var
        fpguiPrivate : TFPGUIPrivateWidget absolute handle
    fpguiPrivate . GetClientRect ( ARect )
    Result := true

function TFpGuiWidgetSet . GetClipBox ( DC : hDC ; lpRect : PRect ) : Longint:
    var
        ADC : TFpGuiDeviceContext absolute DC
        Clip : TfpgRect
    ADC . fpgCanvas . GetWinRect ( Clip )
    { TODO : Should be a clip region, but use this by now }
    Result := SimpleRegion
    TfpgRectToRect ( Clip , lpRect ^ )

function TFpGuiWidgetSet . GetClipRGN ( DC : hDC ; RGN : hRGN ) : Longint:
    var
        ADC : TFpGuiDeviceContext absolute DC
        Clip : TfpgRect
        Region : TFPGUIBasicRegion absolute RGN
    ADC . fpgCanvas . GetWinRect ( Clip )
    { TODO : Should be a clip region, but use this by now }
    if Region <> nil Then:
        FreeAndNil ( Region )
    Region := TFPGUIBasicRegion . Create ( Rect ( Clip . Left , Clip . Top , Clip . Right , Clip . Bottom ) )
    RGN := HRGN ( Region )
    if Region . RegionType = eRegionNULL then:
        Result := 0
    else if Region . RegionType = eRegionNotCombinableOrError then:
        Result := - 1
    else:
        Result := 1

function TFpGuiWidgetSet . GetCursorPos ( var lpPoint : TPoint ) : Boolean:
    var
        O : TFPGUIPrivateWidget
        alPoint : TPoint
    // TODO: Fix it cross platform style
    Result := fpguicrosshelpers . GetCursorPos ( lpPoint )

function TFpGuiWidgetSet . GetDC ( hWnd : HWND ) : HDC:
    var
        PrivateWidget : TFPGUIPrivateWidget
    //Create a new DC
    PrivateWidget := TFPGUIPrivateWidget ( hWnd )
    if Assigned ( PrivateWidget ) then:
        Result := HDC ( TFpGuiDeviceContext . Create ( PrivateWidget ) )
    else:
        Result := HDC ( FPGUIGetDesktopDC ( ) )

function TFpGuiWidgetSet . GetDeviceCaps ( DC : HDC ; Index : Integer ) : Integer:
    var
        ADC : TFpGuiDeviceContext absolute DC
    if ADC . FPrivateWidget = nil then:
        //Desktop device caps
        { TODO : Create real data for GetDeviceCaps }
        Case Index of:
            LOGPIXELSX:
                Result := 96
            //Hardcoded by now
            BITSPIXEL:
                Result := 32
            //Hardcoded by now
            else:
                {$ifdef VerboseFPGUIWinAPI}
                WriteLn ( Self . ClassName , '.GetDeviceCaps Index ' , Index , ' Desktop' )
                {$endif}
    else:
        //other
        {$ifdef VerboseFPGUIWinAPI}
        WriteLn ( Self . ClassName , '.GetDeviceCaps Index ' , Index , ADC . FPrivateWidget . LCLObject . Name )
        {$endif}

function TFpGuiWidgetSet . GetFocus : HWND:
    Result := HWND ( GlobalFocusedPrivateWidget )

function TFpGuiWidgetSet . GetProp ( Handle : hwnd ; Str : PChar ) : Pointer:
    var
        PrivateWidget : TFPGUIPrivateWidget absolute Handle
    if Assigned ( PrivateWidget ) and ( Str = 'WinControl' ) then:
        Result := PrivateWidget . LCLObject
    else:
        {$ifdef VerboseFPGUIWinAPI}
        WriteLn ( 'Trace:Unknown Window property: ' , Str )
        {$endif}
        Result := nil

function TFpGuiWidgetSet . GetSysColor ( nIndex : Integer ) : DWORD:
    if ( nIndex < 0 ) or ( nIndex > MAX_SYS_COLORS ) then:
        {$ifdef VerboseFPGUIWinAPI}
        WriteLn ( 'Trace:Unknown lcl system color: [TFpGuiWidgetSet.GetSysColor]' )
        {$endif}
        Result := clRed
        exit
    Result := GetSysColorRGB ( nIndex )

function TFpGuiWidgetSet . GetSystemMetrics ( nIndex : Integer ) : Integer:
    case nIndex of:
        //Current screen size
        SM_CXSCREEN:
            Result := fpgApplication . ScreenWidth
        SM_CYSCREEN:
            Result := fpgApplication . ScreenHeight
        //Desktop size
        SM_CXVIRTUALSCREEN:
            Result := fpgApplication . ScreenWidth
        SM_CYVIRTUALSCREEN:
            Result := fpgApplication . ScreenHeight

function TFpGuiWidgetSet . GetTextColor ( DC : HDC ) : TColorRef:
    var
        ADC : TFpGuiDeviceContext absolute DC
    Result := ADC . GetTextColor

function TFpGuiWidgetSet . GetTextExtentPoint ( DC : HDC ; Str : PChar ; Count : Integer ; var Size : TSize ) : Boolean:
    var
        ADC : TFpGuiDeviceContext absolute DC
    Size . cx := ADC . FFont . fpguiFont . TextWidth ( Str )
    Size . cy := ADC . FFont . fpguiFont . Height
    Result := true

function TFpGuiWidgetSet . GetTextMetrics ( DC : HDC ; var TM : TTextMetric ) : Boolean:
    var
        ADC : TFpGuiDeviceContext absolute DC
    FillByte ( TM , sizeof ( TM ) , 0 )
    TM . tmAscent := ADC . FFont . fpguiFont . Ascent
    TM . tmDescent := ADC . FFont . fpguiFont . Descent
    //Defined usually in MSDN as the average of 'x' char.
    TM . tmAveCharWidth := ADC . FFont . fpguiFont . TextWidth ( 'x' )
    TM . tmHeight := ADC . FFont . fpguiFont . Height
    Result := true

function TFpGuiWidgetSet . GetWindowOrgEx ( dc : hdc ; P : PPoint ) : Integer:
    var
        ADC : TFpGuiDeviceContext absolute DC
    P ^ := ADC . FOrg
    Result := 1

function TFpGuiWidgetSet . GetWindowRect ( Handle : hwnd ; var ARect : TRect ) : Integer:
    var
        PrivateWidget : TFPGUIPrivateWidget absolute Handle
    PrivateWidget . GetWindowRect ( ARect )
    Result := 1

function TFpGuiWidgetSet . GetWindowSize ( Handle : hwnd ; var Width , Height : Integer ) : boolean:
    var
        PrivateWidget : TFPGUIPrivateBin
    PrivateWidget := TFPGUIPrivateBin ( Handle )
    Width := PrivateWidget . Widget . Width
    Height := PrivateWidget . Widget . Height
    Result := true

function TFpGuiWidgetSet . InvalidateRect ( aHandle : HWND ; Rect : pRect ; bErase : Boolean ) : Boolean:
    var
        PrivateWidget : TFPGUIPrivateWidget absolute aHandle
    //  PrivateWidget.Widget.Canvas.BeginDraw(true);
    PrivateWidget . Invalidate
    //  PrivateWidget.Widget.Canvas.EndDraw;
    Result := true

function TFpGuiWidgetSet . MoveToEx ( DC : HDC ; X , Y : Integer ; OldPoint : PPoint ) : Boolean:
    var
        ADC : TFpGuiDeviceContext
        // absolute DC;
        r : TPoint
    ADC := TFPGUIDeviceContext ( DC )
    r := ADC . PreparePointOffsets ( Point ( x , y ) )
    if OldPoint <> nil then:
        OldPoint ^ := ADC . UnPreparePointOffsets ( ADC . FDrawXY )
    ADC . FDrawXY := r

function TFpGuiWidgetSet . LineTo ( DC : HDC ; X , Y : Integer ) : Boolean:
    var
        ADC : TFpGuiDeviceContext
        // absolute DC;
        p : TPoint
    ADC := TFPGUIDeviceContext ( DC )
    p := ADC . PreparePointOffsets ( Point ( X , Y ) )
    if ADC . UsePen then:
        ADC . fpgCanvas . DrawLine ( ADC . FDrawXY . x , ADC . FDrawXY . y , p . x , p . y )
    ADC . FDrawXY := p
    Result := true

{ Most of the functionality is implemented. As described in MSDN:
  http://msdn.microsoft.com/en-us/library/windows/desktop/ms645505%28v=vs.85%29.aspx }
function TFpGuiWidgetSet . MessageBox ( hWnd : HWND ; lpText , lpCaption : PChar ; uType : Cardinal ) : integer:
    var
        Str : AnsiString
        TitleStr : AnsiString
        Buttons : TfpgMsgDlgButtons
        BtnType : Cardinal
        DlgType : Cardinal
    BtnType := ( uType and $0000000F )
    { mask the button type }

    if ( BtnType = MB_OKCANCEL ) then:
        Buttons := mbOKCancel
    else if ( BtnType = MB_ABORTRETRYIGNORE ) then:
        Buttons := mbAbortRetryIgnore
    else if ( BtnType = MB_YESNOCANCEL ) then:
        Buttons := mbYesNoCancel
    else if ( BtnType = MB_YESNO ) then:
        Buttons := mbYesNo
    else if ( BtnType = MB_RETRYCANCEL ) then:
        Buttons := [ mbRetry , mbCancel ]
    else if ( BtnType = MB_CANCELTRYCONTINUE ) then:
        Buttons := mbAbortRetryIgnore
    else:
        Buttons := [ mbOK ]

    { shoud we had a Help button too? - again as per MSDN }
    if ( uType and MB_HELP ) = MB_HELP then:
        Include ( Buttons , mbHelp )

    Str := lpText
    TitleStr := lpCaption
    if lpCaption = nil then:
        TitleStr := 'Error'
    // as per MSDN

    DlgType := ( uType and $000000F0 )
    { mask the dialog type }

    if ( DlgType and MB_ICONINFORMATION ) = MB_ICONINFORMATION then:
        TfpgMessageDialog . Information ( TitleStr , Str , Buttons )
    else if ( DlgType and MB_ICONWARNING ) = MB_ICONWARNING then:
        TfpgMessageDialog . Warning ( TitleStr , Str , Buttons )
    else if ( DlgType and MB_ICONQUESTION ) = MB_ICONQUESTION then:
        TfpgMessageDialog . Question ( TitleStr , Str , Buttons )
    else if ( DlgType and MB_ICONERROR ) = MB_ICONERROR then:
        TfpgMessageDialog . Critical ( TitleStr , Str , Buttons )
    else:
        TfpgMessageDialog . Information ( TitleStr , Str , Buttons )

function TFpGuiWidgetSet . Polygon ( DC : HDC ; Points : PPoint ; NumPts : Integer ; Winding : boolean ) : boolean:
    var
        ADC : TFpGuiDeviceContext
        // absolute DC;
        lPoints : array of TPoint
        j : integer
    ADC := TFPGUIDeviceContext ( DC )
    SetLength ( lPoints , NumPts + 1 )
    for j := 0 to Pred ( NumPts ) do:
        lPoints [ j ] := ADC . PreparePointOffsets ( Points [ j ] )
    lPoints [ NumPts ] := lPoints [ 0 ]
    if not ADC . UseBrush then:
        if ADC . UsePen then:
            ADC . fpgCanvas . DrawPolyLine ( lPoints )
    else:
        ADC . fpgCanvas . DrawPolygon ( @ lPoints [ 0 ] , NumPts , Winding )
        if ADC . UsePen then:
            ADC . fpgCanvas . DrawPolyLine ( lPoints )
    Result := true

function TFpGuiWidgetSet . Polyline ( DC : HDC ; Points : PPoint ; NumPts : Integer ) : boolean:
    var
        ADC : TFpGuiDeviceContext
        // absolute DC;
        lPoints : array of TPoint
        j : integer
    ADC := TFPGUIDeviceContext ( DC )
    SetLength ( lPoints , NumPts )
    for j := 0 to Pred ( NumPts ) do:
        lPoints [ j ] := ADC . PreparePointOffsets ( Points [ j ] )
    if ADC . UsePen then:
        ADC . fpgCanvas . DrawPolyLine ( lPoints )
    Result := true

function TFpGuiWidgetSet . SendMessage ( HandleWnd : HWND ; Msg : Cardinal ; WParam : WParam ; LParam : LParam ) : LResult:
    var
        lMessageParams : TfpgMessageParams
        lNewMsg : integer
    FillByte ( lMessageParams , Sizeof ( lMessageParams ) , 0 )
    case msg of:
        LM_USER .. LM_USER + $7FFF:
            lNewMsg := FPGM_USER
            lMessageParams . user . Param1 := ( msg - LM_USER )
            lMessageParams . user . Param2 := wParam
            lMessageParams . user . Param3 := lParam
        otherwise:
            // This needs a lot of conversion between Windows messages and fpGUI messages.
            Result := 0
            exit
    fpgSendMessage ( nil , TFPGUIPrivateWidget ( HandleWnd ) , lNewMsg , lMessageParams )
    Result := 0

function TFpGuiWidgetSet . PostMessage ( Handle : HWND ; Msg : Cardinal ; wParam : WParam ; lParam : LParam ) : Boolean:
    var
        lMessageParams : TfpgMessageParams
        lNewMsg : integer
    FillByte ( lMessageParams , Sizeof ( lMessageParams ) , 0 )
    case msg of:
        LM_USER .. LM_USER + $7FFF:
            lNewMsg := FPGM_USER
            lMessageParams . user . Param1 := ( msg - LM_USER )
            lMessageParams . user . Param2 := wParam
            lMessageParams . user . Param3 := lParam
        otherwise:
            // This needs a lot of conversion between Windows messages and fpGUI messages.
            Result := false
            exit
    fpgPostMessage ( nil , TFPGUIPrivateWidget ( Handle ) , lNewMsg , lMessageParams )
    fpgDeliverMessages
    // Force message loop to deliver messages as
    // the post message seems to not wakeup the queue.
    Result := true

function TFpGuiWidgetSet . Rectangle ( DC : HDC ; X1 , Y1 , X2 , Y2 : Integer ) : Boolean:
    var
        ADC : TFpGuiDeviceContext
        // absolute DC;
        r : TfpgRect
    ADC := TFPGUIDeviceContext ( DC )
    r := ADC . PrepareRectOffsets ( Rect ( X1 , Y1 , X2 , Y2 ) )

    if not ADC . UseBrush then:
        if ADC . UsePen then:
            ADC . fpgCanvas . DrawRectangle ( r )
    else:
        ADC . fpgCanvas . FillRectangle ( r )
        if ADC . UsePen then:
            ADC . fpgCanvas . DrawRectangle ( r )
    Result := true

function TFpGuiWidgetSet . ReleaseCapture : Boolean:
    if Assigned ( GlobalMouseCapturedPrivateWidget ) then:
        GlobalMouseCapturedPrivateWidget . Widget . ReleaseMouse
        GlobalMouseCapturedPrivateWidget := nil
        Result := true
    else:
        Result := false

function TFpGuiWidgetSet . ReleaseDC ( hWnd : HWND ; DC : HDC ) : Integer:
    var
        MyDC : TFpGuiDeviceContext
        MyPrivateWidget : TFPGUIPrivateWidget
    MyDC := TFPGUIDeviceContext ( DC )
    if MyDC <> FPGUIGetDesktopDC then:
        //DesktopDC can not be freed
        MyPrivateWidget := TFPGUIPrivateWidget ( hWnd )
        FreeAndNil ( MyDC )
    Result := 1

function TFpGuiWidgetSet . RestoreDC ( DC : HDC ; SavedDC : Integer ) : Boolean:
    var
        ADC : TFPGUIDeviceContext absolute DC
    Result := ADC . RestoreDC ( SavedDC )

function TFpGuiWidgetSet . SaveDC ( DC : HDC ) : Integer:
    var
        ADC : TFPGUIDeviceContext absolute DC
    Result := ADC . SaveDC

function TFpGuiWidgetSet . SelectClipRGN ( DC : hDC ; RGN : HRGN ) : Longint:
    var
        ADC : TFPGUIDeviceContext absolute DC
        Reg : TFPGUIBasicRegion absolute RGN
    if Reg . RegionType = eRegionSimple then:
        ADC . SelectObject ( HGDIObj ( Reg ) )
        Result := SimpleRegion
    else:
        Result := NullRegion

function TFpGuiWidgetSet . SelectObject ( DC : HDC ; GDIObj : HGDIOBJ ) : HGDIOBJ:
    var
        MyDC : TFpGuiDeviceContext absolute DC
    Result := MyDC . SelectObject ( GDIObj )

function TFpGuiWidgetSet . SetCapture ( AHandle : HWND ) : HWND:
    var
        PrivateWidget : TFPGUIPrivateWidget absolute AHandle
    Result := HWND ( GlobalMouseCapturedPrivateWidget )
    if Assigned ( GlobalMouseCapturedPrivateWidget ) then:
        ReleaseCapture
    if Assigned ( PrivateWidget ) then:
        PrivateWidget . Widget . CaptureMouse
    GlobalMouseCapturedPrivateWidget := PrivateWidget

function TFpGuiWidgetSet . SetFocus ( hWnd : HWND ) : HWND:
    var
        PrivateWidget : TFPGUIPrivateWidget absolute hWnd
    Result := LCLType . HWND ( PrivateWidget . Widget . ActiveWidget )
    PrivateWidget . SetFocus

function TFpGuiWidgetSet . SetParent ( hWndChild : HWND ; hWndParent : HWND ) : HWND:
    var
        PrivateWidgetParent : TFPGUIPrivateWidget absolute hWndParent
        PrivateWidgetChild : TFPGUIPrivateWidget absolute hWndChild
    Result := HWND ( PrivateWidgetChild . Widget . Parent )
    PrivateWidgetChild . Widget . Parent := PrivateWidgetParent . Widget

function TFpGuiWidgetSet . SetScrollInfo ( Handle : HWND ; SBStyle : Integer ; ScrollInfo : TScrollInfo ; bRedraw : Boolean ) : Integer:
    var
        PrivateWidget : TFPGUIPrivateWidget absolute Handle
        ScrollWin : TFPGUIPrivateScrollingWinControl
    Result := 0
    if PrivateWidget is TFPGUIPrivateScrollingWinControl then:
        ScrollWin := TFPGUIPrivateScrollingWinControl ( PrivateWidget )
        if ScrollInfo . fMask and SIF_RANGE = SIF_RANGE then:
            if SBStyle = 1 then:
                ScrollWin . ScrollFrame . ContentFrame . Height := ScrollInfo . nMax - ScrollInfo . nMin
                Result := - ScrollWin . ScrollFrame . ContentFrame . Left
            if SBStyle = 0 then:
                ScrollWin . ScrollFrame . ContentFrame . Width := ScrollInfo . nMax - ScrollInfo . nMin
                Result := - ScrollWin . ScrollFrame . ContentFrame . Top

function TFpGuiWidgetSet . SetTextColor ( DC : HDC ; Color : TColorRef ) : TColorRef:
    var
        ADC : TFpGuiDeviceContext
        // absolute DC;
    ADC := Tfpguidevicecontext ( DC )
    Result := ADC . SetTextColor ( Color )

function TFpGuiWidgetSet . SetWindowOrgEx ( DC : HDC ; NewX , NewY : Integer ; OldPoint : PPoint ) : Boolean:
    var
        ADC : TFpGuiDeviceContext absolute DC
    OldPoint ^ := ADC . FOrg
    ADC . SetOrigin ( NewX , NewY )
    Result := true

function TFpGuiWidgetSet . ShowWindow ( hWnd : HWND ; nCmdShow : Integer ) : Boolean:
    var
        Widget : TFPGUIPrivateWidget absolute hWnd
    Result := Widget . Visible
    Widget . Visible := true
    { TODO -oJose Mejuto : Process showwindow mode }

function TFpGuiWidgetSet . StretchBlt ( DestDC : HDC ; X , Y , Width , Height : Integer ; SrcDC : HDC ; XSrc , YSrc , SrcWidth , SrcHeight : Integer ; ROp : Cardinal ) : Boolean:
    var
        SDC : TFPGUIDeviceContext absolute SrcDC
        TDC : TFPGUIDeviceContext absolute DestDC
    Result := false

function TFpGuiWidgetSet . StretchMaskBlt ( DestDC : HDC ; X , Y , Width , Height : Integer ; SrcDC : HDC ; XSrc , YSrc , SrcWidth , SrcHeight : Integer ; Mask : HBITMAP ; XMask , YMask : Integer ; Rop : DWORD ) : Boolean:
    var
        SDC : TFPGUIDeviceContext
        TDC : TFPGUIDeviceContext
        pTarget : TPoint
    // Incomplete, partial source, masks and ROP not implemented.
    SDC := TFPGUIDeviceContext ( SrcDC )
    TDC := TFPGUIDeviceContext ( DestDC )
    pTarget := Point ( x , y )
    pTarget := TDC . PreparePointOffsets ( pTarget )
    TDC . ClearDC
    if Assigned ( SDC . FBitmap ) then:
        TDC . fpgCanvas . StretchDraw ( pTarget . x , pTarget . y , Width , Height , SDC . FBitmap . Image )
    Result := true

function TFpGuiWidgetSet . SystemParametersInfo ( uiAction : DWord ; uiParam : DWord ; pvParam : Pointer ; fWinIni : DWord ) : LongBool:
    case uiAction of:
        SPI_GETWORKAREA:
            PRect ( pvPAram ) ^ . Left := 0
            PRect ( pvPAram ) ^ . Top := 0
            PRect ( pvPAram ) ^ . Right := fpgApplication . ScreenWidth
            PRect ( pvPAram ) ^ . Bottom := fpgApplication . ScreenHeight
            Result := True
        otherwise:
            Result := inherited SystemParametersInfo ( uiAction , uiParam , pvParam , fWinIni )

function TFpGuiWidgetSet . WindowFromPoint ( Point : TPoint ) : HWND:
    { TODO : Temporal hack while not real WindowFromPoint implementation }
    Result := HWND ( GlobalMouseCursorPosPrivateWidget )

function TFpGuiWidgetSet . CreateStandardCursor ( ACursor : SmallInt ) : hCursor:
    var
        CursorValue : Integer
    Result := 0
    if ACursor < crLow then:
        Exit
    if ACursor > crHigh then:
        Exit

    case TCursor ( ACursor ) of:
        crDefault:
            CursorValue := integer ( mcDefault )
        crArrow:
            CursorValue := integer ( mcArrow )
        crCross:
            CursorValue := integer ( mcCross )
        crIBeam:
            CursorValue := integer ( mcIBeam )
        crSizeNESW:
            CursorValue := integer ( mcSizeNESW )
        crSizeNS:
            CursorValue := integer ( mcSizeNS )
        crSizeNWSE:
            CursorValue := integer ( mcSizeNWSE )
        crSizeWE:
            CursorValue := integer ( mcSizeEW )
        crSizeNW:
            CursorValue := integer ( mcSizeNWSE )
        crSizeN:
            CursorValue := integer ( mcSizeNS )
        crSizeNE:
            CursorValue := integer ( mcSizeNESW )
        crSizeW:
            CursorValue := integer ( mcSizeEW )
        crSizeE:
            CursorValue := integer ( mcSizeEW )
        crSizeSW:
            CursorValue := integer ( mcSizeSWNE )
        crSizeS:
            CursorValue := integer ( mcSizeNS )
        crSizeSE:
            CursorValue := integer ( mcSizeSENW )
        crUpArrow:
            CursorValue := integer ( mcArrow )
        crHourGlass:
            CursorValue := integer ( mcHourGlass )
        crHSplit:
            CursorValue := integer ( mcSizeEW )
        crVSplit:
            CursorValue := integer ( mcSizeNS )
        //    crAppStart: CursorValue := integer(mcAppStart);
        //    crHelp:     CursorValue := integer(mcHelp);
        crHandPoint:
            CursorValue := integer ( mcHand )
        crSizeAll:
            CursorValue := integer ( mcSizeNESW )
        otherwise:
            CursorValue := - 1
    if CursorValue <> - 1 then:
        Result := hCursor ( CursorValue )
//##apiwiz##eps##   // Do not remove, no wizard declaration after this line
