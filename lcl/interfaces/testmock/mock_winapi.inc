{%MainUnit testmockint.pp}

{ $Id$ }
{******************************************************************************
                                  TWidgetSet

                                   WinApi stuff

  All Winapi related MOCKING goes here.

  !! In this file only winapi related code as defined in winapih.inc
  !! Keep this alphabetical !!
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
//##apiwiz##sps##   // Do not remove

function TTestMockWidgetSet . Arc ( DC : HDC ; Left , Top , Right , Bottom , Angle16Deg , Angle16DegLength : Integer ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . AngleChord ( DC : HDC ; x1 , y1 , x2 , y2 , angle1 , angle2 : Integer ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . BeginPaint ( Handle : hwnd ; var PS : TPaintStruct ) : hdc:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . BitBlt ( DestDC : HDC ; X , Y , Width , Height : Integer ; SrcDC : HDC ; XSrc , YSrc : Integer ; Rop : DWORD ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . CallNextHookEx ( hhk : HHOOK ; ncode : Integer ; WParam : WParam ; LParam : LParam ) : Integer:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . CallWindowProc ( lpPrevWndFunc : TFarProc ; Handle : HWND ; Msg : UINT ; WParam : WParam ; LParam : LParam ) : Integer:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

//function TTestMockWidgetSet.CharLower --> independent
//function TTestMockWidgetSet.CharLowerBuff --> independent
//function TTestMockWidgetSet.CharUpper --> independent
function TTestMockWidgetSet . ClientToScreen ( Handle : HWND ; var P : TPoint ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . CombineRgn ( Dest , Src1 , Src2 : HRGN ; fnCombineMode : Longint ) : Longint:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . CreateBitmap ( Width , Height : Integer ; Planes , BitCount : Longint ; BitmapBits : Pointer ) : HBITMAP:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . CreateBrushIndirect ( const LogBrush : TLogBrush ) : HBRUSH:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . CreateBrushWithRadialGradient ( const LogBrush : TLogRadialGradient ) : HBRUSH:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . CreateCaret ( Handle : HWND ; Bitmap : hBitmap ; width , Height : Integer ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . CreateCompatibleBitmap ( DC : HDC ; Width , Height : Integer ) : HBITMAP:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . CreateCompatibleDC ( DC : HDC ) : HDC:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . CreateDIBitmap ( DC : HDC ; var InfoHeader : TBitmapInfoHeader ; dwUsage : DWORD ; InitBits : PChar ; var InitInfo : TBitmapInfo ; wUsage : UINT ) : HBITMAP:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . CreateDIBSection ( DC : HDC ; const BitmapInfo : tagBitmapInfo ; Usage : UINT ; var Bits : Pointer ; SectionHandle : TLCLHandle ; Offset : DWORD ) : HBITMAP:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . CreateEllipticRgn ( X1 , Y1 , X2 , Y2 : Integer ) : HRGN:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

//function TTestMockWidgetSet.CreateEllipticRgnIndirect --> independent
//function TTestMockWidgetSet.CreateFont --> independent
function TTestMockWidgetSet . CreateFontIndirect ( const LogFont : TLogFont ) : HFONT:
    Result := HFONT ( TTestMockFontHandle . Create ( LogFont , '' ) )

function TTestMockWidgetSet . CreateFontIndirectEx ( const LogFont : TLogFont ; const LongFontName : string ) : HFONT:
    Result := HFONT ( TTestMockFontHandle . Create ( LogFont , LongFontName ) )

function TTestMockWidgetSet . CreateIconIndirect ( IconInfo : PIconInfo ) : HICON:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . CreatePalette ( const LogPalette : TLogPalette ) : HPalette:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . CreatePatternBrush ( ABitmap : HBITMAP ) : HBRUSH:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

//function TTestMockWidgetSet.CreatePen --> independent
function TTestMockWidgetSet . CreatePenIndirect ( const LogPen : TLogPen ) : HPEN:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . CreatePolygonRgn ( Points : PPoint ; NumPts : Integer ; FillMode : integer ) : HRGN:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . CreateRectRgn ( X1 , Y1 , X2 , Y2 : Integer ) : HRGN:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

//function TTestMockWidgetSet.CreateRectRgnIndirect --> independent
function TTestMockWidgetSet . CreateRoundRectRgn ( X1 , Y1 , X2 , Y2 , nWidthEllipse , nHeightEllipse : Integer ) : HRGN:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

procedure TTestMockWidgetSet . DeleteCriticalSection ( var CritSection : TCriticalSection ):
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    inherited

function TTestMockWidgetSet . DeleteDC ( hDC : HDC ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . DeleteObject ( GDIObject : HGDIOBJ ) : Boolean:
    //  assert(IsMockHandleOrNIl(GDIObject, TTestMockFontHandle), 'TTestMockWidgetSet.DeleteObject: IsMockHandleOrNIl(GDIObject, TTestMockFontHandle)');
    if ( GDIObject <> 0 ) and ( TObject ( GDIObject ) is TTestMockFontHandle ) then:
        TTestMockFontHandle ( GDIObject ) . Destroy
        Result := True
        exit

    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . DestroyCaret ( Handle : HWND ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . DestroyCursor ( Handle : HCURSOR ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . DestroyIcon ( Handle : HICON ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . DPtoLP ( DC : HDC ; var Points ; Count : Integer ) : BOOL:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . DrawFrameControl ( DC : HDC ; const Rect : TRect ; uType , uState : Cardinal ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . DrawFocusRect ( DC : HDC ; const Rect : TRect ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . DrawEdge ( DC : HDC ; var Rect : TRect ; edge : Cardinal ; grfFlags : Cardinal ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . DrawText ( DC : HDC ; Str : PChar ; Count : Integer ; var Rect : TRect ; Flags : Cardinal ) : Integer:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . EnableScrollBar ( Wnd : HWND ; wSBflags , wArrows : Cardinal ) : Boolean:
    var
        W : TTestMockWindowHandle
        n : TTestMockWindowHandle . TTestMockScrollBarBtns
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}

    if wSBflags AND SB_CTL <> 0 then:
        // TControlScrollBar
        {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
        assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
        {$ENDIF}
        Result := inherited
    else:
        assert ( IsMockHandle ( Wnd , TTestMockWindowHandle ) , 'TTestMockWidgetSet.EnableScrollBar: TObject(Wnd) is TTestMockWindowHandle' )
        w := TTestMockWindowHandle ( Wnd )
        case wArrows of:
            {ESB_ENABLE_BOTH}
            0:
                n := [ sbBtnUpLeft , sbBtnDownRight ]
            {ESB_DISABLE_LEFT}
            {ESB_DISABLE_LTUP}
            {ESB_DISABLE_UP}
            1:
                n := [ sbBtnUpLeft ]
            {ESB_DISABLE_DOWN}
            {ESB_DISABLE_RIGHT}
            {ESB_DISABLE_RTDN}
            2:
                n := [ sbBtnDownRight ]
            {ESB_DISABLE_BOTH}
            3:
                n := [ ]

        Result := False
        if wSBflags AND SB_Horz <> 0 then:
            Result := W . MockScrollBars [ sbHorizontal ] . ScrollBtnDisabled <> n
            W . MockScrollBars [ sbHorizontal ] . ScrollBtnDisabled := n
        if wSBflags AND SB_Vert <> 0 then:
            Result := W . MockScrollBars [ sbVertical ] . ScrollBtnDisabled <> n
            W . MockScrollBars [ sbVertical ] . ScrollBtnDisabled := n
        //TODO: redraw / send messages

function TTestMockWidgetSet . EnableWindow ( hWnd : HWND ; bEnable : Boolean ) : Boolean:
    assert ( IsMockHandle ( hWnd , TTestMockWindowHandle ) , 'TTestMockWidgetSet.EnableWindow: TObject(hWnd) is TTestMockWindowHandle' )

    Result := not TTestMockWindowHandle ( hWnd ) . Enabled
    TTestMockWindowHandle ( hWnd ) . Enabled := bEnable
    (* TODO: Send messages: WM_ENABLE then WM_CANCELMODE (if being disabled)  *)

function TTestMockWidgetSet . EndPaint ( Handle : hwnd ; var PS : TPaintStruct ) : Integer:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

procedure TTestMockWidgetSet . EnterCriticalSection ( var CritSection : TCriticalSection ):
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    inherited

function TTestMockWidgetSet . EnumDisplayMonitors ( hdc : HDC ; lprcClip : PRect ; lpfnEnum : MonitorEnumProc ; dwData : LPARAM ) : LongBool:
    var
        i : Integer
        m : TTestMockMonitor
        r : TRect
    for i := 0 to TestMockMonitorList . Count - 1 do:
        m := TestMockMonitorList [ i ]
        r := m . Bounds
        lpfnEnum ( HMONITOR ( m ) , 1 , @ r , dwData )
    Result := True

function TTestMockWidgetSet . EnumFontFamilies ( DC : HDC ; Family : Pchar ; EnumFontFamProc : FontEnumProc ; LParam : Lparam ) : longint:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . EnumFontFamiliesEx ( DC : HDC ; lpLogFont : PLogFont ; Callback : FontEnumExProc ; Lparam : LParam ; Flags : dword ) : longint:
    exit ( 0 )
    // TODO:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . Ellipse ( DC : HDC ; x1 , y1 , x2 , y2 : Integer ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

//function TTestMockWidgetSet.EqualRect --> independent
function TTestMockWidgetSet . EqualRgn ( Rgn1 : HRGN ; Rgn2 : HRGN ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . ExcludeClipRect ( dc : hdc ; Left , Top , Right , Bottom : Integer ) : Integer:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . ExtCreatePen ( dwPenStyle , dwWidth : DWord ; const lplb : TLogBrush ; dwStyleCount : DWord ; lpStyle : PDWord ) : HPEN:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . ExtTextOut ( DC : HDC ; X , Y : Integer ; Options : Longint ; Rect : PRect ; Str : PChar ; Count : Longint ; Dx : PInteger ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . ExtSelectClipRGN ( dc : hdc ; rgn : hrgn ; Mode : Longint ) : Integer:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . FillRect ( DC : HDC ; const Rect : TRect ; Brush : HBRUSH ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . FillRgn ( DC : HDC ; RegionHnd : HRGN ; hbr : HBRUSH ) : BOOL:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . FloodFill ( DC : HDC ; X , Y : Integer ; Color : TGraphicsColor ; FillStyle : TGraphicsFillStyle ; Brush : HBRUSH ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . FrameRect ( DC : HDC ; const ARect : TRect ; hBr : HBRUSH ) : Integer:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetActiveWindow : HWND:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetBitmapBits ( Bitmap : HBITMAP ; Count : Longint ; Bits : Pointer ) : Longint:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetBkColor ( DC : HDC ) : TColorRef:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetCapture : HWND:
    Result := 0
    //  {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE} assert(false, 'missing mock implementation for '+{$I %CurrentRoutine%}); {$ENDIF}

function TTestMockWidgetSet . GetCaretPos ( var lpPoint : TPoint ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetClientRect ( handle : HWND ; var Rect : TRect ) : Boolean:
    // TODO: Adjust for border // Allow custom adjustments
    assert ( IsMockHandle ( handle , TTestMockWindowHandle ) , 'TTestMockWidgetSet.GetClientRect: handle is TTestMockWindowHandle' )
    Rect := TTestMockWindowHandle ( handle ) . MockBounds
    Result := True

function TTestMockWidgetSet . GetClipBox ( DC : hDC ; lpRect : PRect ) : Longint:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetClipRGN ( DC : hDC ; RGN : hRGN ) : Longint:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetCompositorExtendedBorder ( handle : HWND ; var Borders : TRect ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetCurrentObject ( DC : HDC ; uObjectType : UINT ) : HGDIOBJ:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetCursorPos ( var lpPoint : TPoint ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetCharABCWidths ( DC : HDC ; p2 , p3 : UINT ; const ABCStructs ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

//pbd
function TTestMockWidgetSet . GetDC ( hWnd : HWND ) : HDC:
    assert ( IsMockHandleOrNIl ( hWnd , TTestMockWindowHandle ) , 'TTestMockWidgetSet.RemoveProp: TObject(Handle) is TTestMockWindowHandle' )

    Result := HDC ( TTestMockDeviceContext . Create ( TTestMockWindowHandle ( hWnd ) ) )

function TTestMockWidgetSet . GetDeviceCaps ( DC : HDC ; Index : Integer ) : Integer:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetDIBits ( DC : HDC ; Bitmap : HBitmap ; StartScan , NumScans : UINT ; Bits : Pointer ; var BitInfo : BitmapInfo ; Usage : UINT ) : Integer:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetDoubleClickTime : UINT:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetFocus : HWND:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetFontLanguageInfo ( DC : HDC ) : DWord:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetForegroundWindow : HWND:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetIconInfo ( AIcon : HICON ; AIconInfo : PIconInfo ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetKeyState ( nVirtKey : Integer ) : Smallint:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetMapMode ( DC : HDC ) : Integer:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetMonitorInfo ( hMonitor : HMONITOR ; lpmi : PMonitorInfo ) : Boolean:
    var
        m : TTestMockMonitor
        s : DWORD
    assert ( TObject ( hMonitor ) is TTestMockMonitor , 'TTestMockWidgetSet.GetMonitorInfo: TObject(hMonitor) is TTestMockMonitor' )
    m := TTestMockMonitor ( hMonitor )
    s := lpmi ^ . cbSize
    if s >= PtrUInt ( @ PMonitorInfo ( nil ) ^ . rcWork ) then:
        lpmi ^ . rcMonitor := m . Bounds
    if s >= PtrUInt ( @ PMonitorInfo ( nil ) ^ . dwFlags ) then:
        lpmi ^ . rcWork := m . Bounds
    if s >= SizeOf ( TMonitorInfo ) then:
        lpmi ^ . dwFlags := MONITORINFOF_PRIMARY
    Result := True

function TTestMockWidgetSet . GetDpiForMonitor ( hmonitor : HMONITOR ; dpiType : TMonitorDpiType ; out dpiX : UINT ; out dpiY : UINT ) : HRESULT:
    var
        m : TTestMockMonitor
    assert ( TObject ( hMonitor ) is TTestMockMonitor , 'TTestMockWidgetSet.GetDpiForMonitor: TObject(hMonitor) is TTestMockMonitor' )
    // TODO: dpi type
    m := TTestMockMonitor ( hMonitor )
    dpiX := m . DPI
    dpiY := m . DPI
    Result := S_OK

function TTestMockWidgetSet . GetObject ( GDIObject : HGDIOBJ ; BufSize : Integer ; Buf : Pointer ) : Integer:
    var
        M : TTestMockHandle absolute GDIObject
    assert ( IsMockHandle ( GDIObject , TTestMockHandle ) , 'TTestMockWidgetSet.GetObject: IsMockHandle(GDIObject)' )

    if M is TTestMockFontHandle then:
        Move ( TTestMockFontHandle ( M ) . FLogFont , Buf ^ , max ( BufSize , sizeof ( TLogFont ) ) )
        exit

    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetPaletteEntries ( Palette : HPALETTE ; StartIndex , NumEntries : UINT ; var PaletteEntries ) : UINT:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetParent ( Handle : HWND ) : HWND:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetProp ( Handle : hwnd ; Str : PChar ) : Pointer:
    assert ( IsMockHandle ( Handle , TTestMockWindowHandle ) , 'TTestMockWidgetSet.GetProp: TObject(Handle) is TTestMockWindowHandle' )
    Result := TTestMockWindowHandle ( Handle ) . GetProp ( Str )

function TTestMockWidgetSet . GetRgnBox ( RGN : HRGN ; lpRect : PRect ) : Longint:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetROP2 ( DC : HDC ) : integer:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetScrollInfo ( Handle : HWND ; SBStyle : Integer ; var ScrollInfo : TScrollInfo ) : Boolean:
    var
        w : TTestMockWindowHandle
    if SBStyle * SB_CTL <> 0 then:
        assert ( IsMockHandle ( Handle , TTestMockWindowHandle ) , 'TTestMockWidgetSet.GetScrollInfo: TObject(Handle) is TTestMockWindowHandle' )
        Result := inherited
    else:
        assert ( IsMockHandle ( Handle , TTestMockWindowHandle ) , 'TTestMockWidgetSet.SetScrollInfo: TObject(Handle) is TTestMockWindowHandle' )
        Result := False
        w := TTestMockWindowHandle ( Handle )
        if SBStyle * SB_Horz <> 0 then:
            ScrollInfo := w . MockScrollBars [ sbHorizontal ] . ScrollInfo
            Result := True
        if SBStyle * SB_Vert <> 0 then:
            ScrollInfo := w . MockScrollBars [ sbVertical ] . ScrollInfo
            Result := True

//function TTestMockWidgetSet.GetScrollPos --> independent
//function TTestMockWidgetSet.GetScrollRange --> independent
function TTestMockWidgetSet . GetStockObject ( Value : Integer ) : TLCLHandle:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetSysColor ( nIndex : Integer ) : DWORD:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetSysColorBrush ( nIndex : Integer ) : HBrush:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetSystemPaletteEntries ( DC : HDC ; StartIndex , NumEntries : UINT ; var PaletteEntries ) : UINT:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetSystemMetrics ( nIndex : Integer ) : Integer:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetTextColor ( DC : HDC ) : TColorRef:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetTextExtentExPoint ( DC : HDC ; Str : PChar ; Count , MaxWidth : Integer ; MaxCount , PartialWidths : PInteger ; var Size : TSize ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetTextExtentPoint ( DC : HDC ; Str : PChar ; Count : Integer ; var Size : TSize ) : Boolean:
    var
        tm : TTextMetric
    DebugLn ( [ 'WARNING: TTestMockWidgetSet.GetTextExtentPoint => use GetTextExtentPoint32' ] )
    //assert(False, 'TTestMockWidgetSet.GetTextExtentPoint: False');
    assert ( IsMockHandle ( DC , TTestMockDeviceContext ) , 'TTestMockWidgetSet.GetTextExtentPoint: IsMockHandle(DC, TTestMockDeviceContext)' )
    GetTextMetrics ( DC , tm )
    Size . cx := UTF8Length ( Str , Count ) * tm . tmWeight
    Size . cy := tm . tmHeight
    Result := True

function TTestMockWidgetSet . GetTextExtentPoint32 ( DC : HDC ; Str : PChar ; Count : Integer ; var Size : TSize ) : Boolean:
    var
        tm : TTextMetric
    assert ( IsMockHandle ( DC , TTestMockDeviceContext ) , 'TTestMockWidgetSet.GetTextExtentPoint32: IsMockHandle(DC, TTestMockDeviceContext)' )
    GetTextMetrics ( DC , tm )
    Size . cx := UTF8Length ( Str , Count ) * tm . tmWeight
    Size . cx := tm . tmHeight
    Result := True

function TTestMockWidgetSet . GetTextMetrics ( DC : HDC ; var TM : TTextMetric ) : Boolean:
    assert ( IsMockHandle ( DC , TTestMockDeviceContext ) , 'TTestMockWidgetSet.GetTextMetrics: IsMockHandle(DC, TTestMockDeviceContext)' )
    TM . tmHeight := 15
    TM . tmAscent := 10
    TM . tmDescent := 5
    TM . tmInternalLeading := 20
    TM . tmExternalLeading := 20
    TM . tmAveCharWidth := 20
    TM . tmMaxCharWidth := 20
    TM . tmWeight := 1
    TM . tmOverhang := 0
    TM . tmDigitizedAspectX := 1
    TM . tmDigitizedAspectY := 1
    TM . tmFirstChar := #32
    TM . tmLastChar := #127
    TM . tmDefaultChar := #32
    TM . tmBreakChar := #10
    TM . tmItalic := 0
    TM . tmUnderlined := 0
    TM . tmStruckOut := 0
    TM . tmPitchAndFamily := 0
    TM . tmCharSet := 0
    Result := True

function TTestMockWidgetSet . GetViewPortExtEx ( DC : HDC ; Size : PSize ) : Integer:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetViewPortOrgEx ( DC : HDC ; P : PPoint ) : Integer:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetWindowExtEx ( DC : HDC ; Size : PSize ) : Integer:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetWindowLong ( Handle : hwnd ; int : Integer ) : PtrInt:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetWindowRect ( Handle : hwnd ; var Rect : TRect ) : Integer:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetWindowSize ( Handle : hwnd ; var Width , Height : integer ) : boolean:
    var
        r : TRect
    assert ( IsMockHandle ( Handle , TTestMockWindowHandle ) , 'TTestMockWidgetSet.GetWindowSize: TObject(Handle) is TTestMockWindowHandle' )
    r := TTestMockWindowHandle ( Handle ) . MockBounds
    Width := r . Width
    Height := r . Height
    Result := True

function TTestMockWidgetSet . GetWindowOrgEx ( dc : hdc ; var P : TPoint ) : Integer:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

// because of delphi compatibility
function TTestMockWidgetSet . GetWindowOrgEx ( dc : hdc ; P : PPoint ) : Integer:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

// an old declaration
function TTestMockWidgetSet . GradientFill ( DC : HDC ; Vertices : PTriVertex ; NumVertices : Longint ; Meshes : Pointer ; NumMeshes : Longint ; Mode : Longint ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . HideCaret ( hWnd : HWND ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

//function TTestMockWidgetSet.IndexToOverlayMask --> independent
//function TTestMockWidgetSet.InflateRect --> independent
procedure TTestMockWidgetSet . InitializeCriticalSection ( var CritSection : TCriticalSection ):
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    inherited

function TTestMockWidgetSet . IntersectClipRect ( dc : hdc ; Left , Top , Right , Bottom : Integer ) : Integer:
    //exit(SimpleRegion); // or NullRegion;
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

//function TTestMockWidgetSet.IntersectRect --> independent
function TTestMockWidgetSet . InvalidateRect ( aHandle : HWND ; ARect : pRect ; bErase : Boolean ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . InvalidateRgn ( Handle : HWND ; Rgn : HRGN ; Erase : Boolean ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

//function TTestMockWidgetSet.IsCharAlphaNumeric --> independent
function TTestMockWidgetSet . IsDBCSLeadByte ( TestChar : Byte ) : boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

//function TTestMockWidgetSet.IsRectEmpty --> independent
function TTestMockWidgetSet . IsIconic ( handle : HWND ) : boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . IsWindow ( handle : HWND ) : boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . IsWindowEnabled ( handle : HWND ) : boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . IsWindowVisible ( handle : HWND ) : boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . IsZoomed ( handle : HWND ) : boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

//function TTestMockWidgetSet.KillTimer --> independent

procedure TTestMockWidgetSet . LeaveCriticalSection ( var CritSection : TCriticalSection ):
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    inherited

function TTestMockWidgetSet . LineTo ( DC : HDC ; X , Y : Integer ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . LoadBitmap ( hInstance : TLCLHandle ; lpBitmapName : PChar ) : HBitmap:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . LoadCursor ( hInstance : TLCLHandle ; lpCursorName : PChar ) : HCursor:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . LoadIcon ( hInstance : TLCLHandle ; lpIconName : PChar ) : HIcon:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . LPtoDP ( DC : HDC ; var Points ; Count : Integer ) : BOOL:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

//function TTestMockWidgetSet.MakeLong --> independent
//function TTestMockWidgetSet.MakeROP4 --> independent
//function TTestMockWidgetSet.MakeWord --> independent
function TTestMockWidgetSet . MaskBlt ( DestDC : HDC ; X , Y , Width , Height : Integer ; SrcDC : HDC ; XSrc , YSrc : Integer ; Mask : HBITMAP ; XMask , YMask : Integer ; Rop : DWORD ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . MaskBlt ( DestDC : HDC ; X , Y , Width , Height : Integer ; SrcDC : HDC ; XSrc , YSrc : Integer ; Mask : HBITMAP ; XMask , YMask : Integer ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . MessageBox ( hWnd : HWND ; lpText , lpCaption : PChar ; uType : Cardinal = MB_OK ) : integer:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . MonitorFromPoint ( ptScreenCoords : TPoint ; dwFlags : DWord ) : HMONITOR:
    var
        i : Integer
        m : TTestMockMonitor
        b : TRect
        d , Dist : Integer
    Result := 0
    Dist := 0
    for i := 0 to TestMockMonitorList . Count - 1 do:
        m := TestMockMonitorList [ i ]
        b := m . Bounds
        if b . Contains ( ptScreenCoords ) then:
            exit ( HMONITOR ( m ) )

        case dwFlags of:
            MONITOR_DEFAULTTOPRIMARY:
                if i = 0 then:
                    Result := HMONITOR ( m )
            // TODO: primary flag
            MONITOR_DEFAULTTONEAREST:
                d := min ( Min ( abs ( b . Top - ptScreenCoords . y ) , abs ( b . Bottom - ptScreenCoords . y ) ) , Min ( abs ( b . Left - ptScreenCoords . x ) , abs ( b . Right - ptScreenCoords . x ) ) )
                if ( Result = 0 ) or ( d < Dist ) then:
                    Result := HMONITOR ( m )
                    Dist := d

function TTestMockWidgetSet . MonitorFromRect ( lprcScreenCoords : PRect ; dwFlags : DWord ) : HMONITOR:
    var
        i : Integer
        m , best : TTestMockMonitor
        b , ScrRct , ISect : TRect
        d , Dist , o , Over : Integer
    Result := 0
    best := nil
    Dist := 0
    Over := 0
    ScrRct := lprcScreenCoords ^
    for i := 0 to TestMockMonitorList . Count - 1 do:
        m := TestMockMonitorList [ i ]
        b := m . Bounds
        IntersectRect ( ISect , b , ScrRct )
        o := ISect . Width * ISect . Height
        if o > Over then:
            best := m
            Over := o

        case dwFlags of:
            MONITOR_DEFAULTTOPRIMARY:
                if i = 0 then:
                    Result := HMONITOR ( m )
            // TODO: primary flag
            MONITOR_DEFAULTTONEAREST:
                d := min ( Min ( abs ( b . Top - ScrRct . Bottom ) , abs ( b . Bottom - ScrRct . Top ) ) , Min ( abs ( b . Left - ScrRct . Right ) , abs ( b . Right - ScrRct . Left ) ) )
                if ( Result = 0 ) or ( d < Dist ) then:
                    Result := HMONITOR ( m )
                    Dist := d
    if best <> nil then:
        Result := HMONITOR ( best )

function TTestMockWidgetSet . MonitorFromWindow ( hWnd : HWND ; dwFlags : DWord ) : HMONITOR:
    var
        b : TRect
    assert ( IsMockHandle ( hWnd , TTestMockWindowHandle ) , 'TTestMockWidgetSet.MonitorFromWindow: TObject(hWnd) is TTestMockWindowHandle' )
    b := TTestMockWindowHandle ( hWnd ) . MockBounds
    Result := MonitorFromRect ( @ b , dwFlags )

function TTestMockWidgetSet . MoveToEx ( DC : HDC ; X , Y : Integer ; OldPoint : PPoint ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

//function TTestMockWidgetSet.OffsetRect --> independent
function TTestMockWidgetSet . OffsetRgn ( RGN : HRGN ; nXOffset , nYOffset : Integer ) : Integer:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . PaintRgn ( DC : HDC ; RGN : HRGN ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . PeekMessage ( var lpMsg : TMsg ; Handle : HWND ; wMsgFilterMin , wMsgFilterMax , wRemoveMsg : UINT ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . Pie ( DC : HDC ; x1 , y1 , x2 , y2 , sx , sy , ex , ey : Integer ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . PolyBezier ( DC : HDC ; Points : PPoint ; NumPts : Integer ; Filled , Continuous : boolean ) : boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . Polygon ( DC : HDC ; Points : PPoint ; NumPts : Integer ; Winding : boolean ) : boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . Polyline ( DC : HDC ; Points : PPoint ; NumPts : Integer ) : boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . PostMessage ( Handle : HWND ; Msg : Cardinal ; WParam : WParam ; LParam : LParam ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . PtInRegion ( RGN : HRGN ; X , Y : Integer ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

//function TTestMockWidgetSet.PtInRect --> independent

function TTestMockWidgetSet . RealizePalette ( DC : HDC ) : Cardinal:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . Rectangle ( DC : HDC ; X1 , Y1 , X2 , Y2 : Integer ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . RectInRegion ( RGN : HRGN ; ARect : TRect ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . RectVisible ( DC : HDC ; const ARect : TRect ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . RedrawWindow ( Wnd : HWND ; lprcUpdate : PRECT ; hrgnUpdate : HRGN ; flags : UINT ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . ReleaseCapture : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . ReleaseDC ( hWnd : HWND ; DC : HDC ) : Integer:
    assert ( IsMockHandle ( DC , TTestMockDeviceContext ) , 'TTestMockWidgetSet.ReleaseDC: IsMockHandle(DC, TTestMockDeviceContext)' )
    assert ( IsMockHandleOrNIl ( hWnd , TTestMockWindowHandle ) , 'TTestMockWidgetSet.ReleaseDC: TObject(hWnd) is TTestMockWindowHandle' )

    if TTestMockDeviceContext ( DC ) . Handle <> hWnd then:
        assert ( False , 'TTestMockWidgetSet.ReleaseDC: wrong handle for releaseDC' )

    TTestMockDeviceContext ( DC ) . Free

function TTestMockWidgetSet . RemoveProp ( Handle : HWND ; Str : PChar ) : TLCLHandle:
    assert ( IsMockHandle ( Handle , TTestMockWindowHandle ) , 'TTestMockWidgetSet.RemoveProp: TObject(Handle) is TTestMockWindowHandle' )
    Result := TLCLHandle ( TTestMockWindowHandle ( Handle ) . RemoveProp ( Str ) )

function TTestMockWidgetSet . RestoreDC ( DC : HDC ; SavedDC : Integer ) : Boolean:
    Result := True
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    //  Result := inherited;

function TTestMockWidgetSet . RoundRect ( DC : hDC ; X1 , Y1 , X2 , Y2 : Integer ; RX , RY : Integer ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . SaveDC ( DC : HDC ) : Integer:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . ScreenToClient ( Handle : HWND ; var P : TPoint ) : Integer:
    Result := 1
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    //Result := inherited;

//function TTestMockWidgetSet.ScrollWindow --> independent deprecated calls ScrollWindowEx
function TTestMockWidgetSet . ScrollWindowEx ( hWnd : HWND ; dx , dy : Integer ; prcScroll , prcClip : PRect ; hrgnUpdate : HRGN ; prcUpdate : PRect ; flags : UINT ) : Boolean:
    assert ( TObject ( hWnd ) is TTestMockWindowHandle , 'TTestMockWidgetSet.ScrollWindowEx: TObject(hWnd) is TTestMockWindowHandle' )
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . SelectClipRGN ( DC : hDC ; RGN : HRGN ) : Longint:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . SelectObject ( DC : HDC ; GDIObj : HGDIOBJ ) : HGDIOBJ:
    assert ( IsMockHandle ( DC , TTestMockDeviceContext ) , 'TTestMockWidgetSet.SelectObject: IsMockHandle(DC, TTestMockDeviceContext)' )

    if ( GDIObj = HGDIOBJ ( TTestMockFontHandle ) ) then:
        // TODO: Always create a font for a DC
        Result := HGDIOBJ ( TTestMockDeviceContext ( DC ) . Mock_Font )
        if Result = 0 then:
            Result := HGDIOBJ ( TTestMockFontHandle )
        TTestMockDeviceContext ( DC ) . Mock_Font := nil
        exit
    if ( GDIObj <> 0 ) and ( TObject ( GDIObj ) is TTestMockFontHandle ) then:
        Result := HGDIOBJ ( TTestMockDeviceContext ( DC ) . Mock_Font )
        if Result = 0 then:
            Result := HGDIOBJ ( TTestMockFontHandle )
        TTestMockDeviceContext ( DC ) . Mock_Font := TTestMockFontHandle ( GDIObj )
        exit

    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . SelectPalette ( DC : HDC ; Palette : HPALETTE ; ForceBackground : Boolean ) : HPALETTE:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . SendMessage ( HandleWnd : HWND ; Msg : Cardinal ; WParam : WParam ; LParam : LParam ) : LResult:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . SetActiveWindow ( Handle : HWND ) : HWND:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . SetBkColor ( DC : HDC ; Color : TColorRef ) : TColorRef:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

//pbd
function TTestMockWidgetSet . SetBkMode ( DC : HDC ; bkMode : Integer ) : Integer:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . SetCapture ( AHandle : HWND ) : HWND:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . SetCaretPos ( X , Y : Integer ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . SetCaretPosEx ( handle : HWnd ; X , Y : Integer ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . SetCursor ( hCursor : HICON ) : HCURSOR:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . SetCursorPos ( X , Y : Integer ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . SetFocus ( hWnd : HWND ) : HWND:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . SetForegroundWindow ( hWnd : HWND ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . SetMapMode ( DC : HDC ; fnMapMode : Integer ) : Integer:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . SetMenu ( AWindowHandle : HWND ; AMenuHandle : HMENU ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . SetParent ( hWndChild : HWND ; hWndParent : HWND ) : HWND:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . SetProp ( Handle : hwnd ; Str : PChar ; Data : Pointer ) : Boolean:
    assert ( TObject ( Handle ) is TTestMockWindowHandle , 'TTestMockWidgetSet.SetProp: TObject(Handle) is TTestMockWindowHandle' )
    TTestMockWindowHandle ( Handle ) . SetProp ( Str , Data )

//function TTestMockWidgetSet.SetRect --> independent
function TTestMockWidgetSet . SetRectRgn ( aRGN : HRGN ; X1 , Y1 , X2 , Y2 : Integer ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

//function TTestMockWidgetSet.SetRectEmpty --> independent
function TTestMockWidgetSet . SetROP2 ( DC : HDC ; Mode : Integer ) : Integer:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . SetScrollInfo ( Handle : HWND ; SBStyle : Integer ; ScrollInfo : TScrollInfo ; Redraw : Boolean ) : Integer:
    var
        w : TTestMockWindowHandle
    if SBStyle AND SB_CTL <> 0 then:
        // TControlScrollBar
        {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
        assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
        {$ENDIF}
        Result := inherited
    else:
        assert ( IsMockHandle ( Handle , TTestMockWindowHandle ) , 'TTestMockWidgetSet.SetScrollInfo: TObject(Handle) is TTestMockWindowHandle' )
        w := TTestMockWindowHandle ( Handle )
        Result := 0
        if SBStyle AND SB_Horz <> 0 then:
            Result := W . MockScrollBars [ sbHorizontal ] . ScrollInfo . nPos
            W . MockScrollBars [ sbHorizontal ] . ScrollInfo := ScrollInfo
        if SBStyle AND SB_Vert <> 0 then:
            Result := W . MockScrollBars [ sbVertical ] . ScrollInfo . nPos
            W . MockScrollBars [ sbVertical ] . ScrollInfo := ScrollInfo
        // TODO: redraw / send messages

//function TTestMockWidgetSet.SetScrollPos --> independent
//function TTestMockWidgetSet.SetScrollRange --> independent
function TTestMockWidgetSet . SetStretchBltMode ( DC : HDC ; StretchMode : Integer ) : Integer:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . SetSysColors ( cElements : Integer ; const lpaElements ; const lpaRgbValues ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . SetTextCharacterExtra ( _hdc : hdc ; nCharExtra : Integer ) : Integer:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . SetTextColor ( DC : HDC ; Color : TColorRef ) : TColorRef:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

//function TTestMockWidgetSet.SetTimer --> independent
function TTestMockWidgetSet . SetWindowLong ( Handle : HWND ; Idx : Integer ; NewLong : PtrInt ) : PtrInt:
    assert ( TObject ( Handle ) is TTestMockWindowHandle , 'TTestMockWidgetSet.SetWindowLong: TObject(Handle) is TTestMockWindowHandle' )
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . SetViewPortExtEx ( DC : HDC ; XExtent , YExtent : Integer ; OldSize : PSize ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    inherited

function TTestMockWidgetSet . SetViewPortOrgEx ( DC : HDC ; NewX , NewY : Integer ; OldPoint : PPoint ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    inherited

function TTestMockWidgetSet . SetWindowExtEx ( DC : HDC ; XExtent , YExtent : Integer ; OldSize : PSize ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . SetWindowOrgEx ( dc : hdc ; NewX , NewY : Integer ; OldPoint : PPoint ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . SetWindowPos ( hWnd : HWND ; hWndInsertAfter : HWND ; X , Y , cx , cy : Integer ; uFlags : UINT ) : Boolean:
    var
        W : TTestMockWindowHandle absolute hWnd
    assert ( IsMockHandle ( hWnd , TTestMockWindowHandle ) , 'TTestMockWidgetSet.SetWindowPos: IsMockHandle(hWnd, TTestMockWindowHandle)' )

    // TODO : more flags SWP_NOZORDER or SWP_NOACTIVATE
    // TODO: messages depending on flags

    if uFlags * SWP_NOMOVE <> 0 then:
        X := W . MockBounds . Left
        Y := W . MockBounds . Top
    if uFlags * SWP_NOMOVE <> 0 then:
        cX := W . MockBounds . Width
        cY := W . MockBounds . Height
    W . MockBounds := Rect ( X , Y , cx , cy )

    TestMockMessageDispatcher . DoNewWindowPos ( W )
    // SWP_NOMOVE SWP_NOSIZE ?

    if uFlags * SWP_NOACTIVATE <> 0 then:
        //TODO : send activate message

    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . SetWindowRgn ( hWnd : HWND ; hRgn : HRGN ; bRedraw : Boolean ) : longint:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . ShowCaret ( hWnd : HWND ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . ShowScrollBar ( Handle : HWND ; wBar : Integer ; bShow : Boolean ) : Boolean:
    var
        W : TTestMockWindowHandle
    if wBar AND SB_CTL <> 0 then:
        // TControlScrollBar
        {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
        assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
        {$ENDIF}
        Result := inherited
    else:
        assert ( IsMockHandle ( Handle , TTestMockWindowHandle ) , 'TTestMockWidgetSet.ShowScrollBar: TObject(Handle) is TTestMockWindowHandle' )
        W := TTestMockWindowHandle ( Handle )
        Result := True
        if wBar AND SB_Horz <> 0 then:
            W . MockScrollBars [ sbHorizontal ] . ScrollVisible := bShow
        if wBar AND SB_Vert <> 0 then:
            W . MockScrollBars [ sbVertical ] . ScrollVisible := bShow
        // TODO: redraw / send messages

function TTestMockWidgetSet . ShowWindow ( hWnd : HWND ; nCmdShow : Integer ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . StretchBlt ( DestDC : HDC ; X , Y , Width , Height : Integer ; SrcDC : HDC ; XSrc , YSrc , SrcWidth , SrcHeight : Integer ; Rop : Cardinal ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . StretchDIBits ( DC : HDC ; DestX , DestY , DestWidth , DestHeight , SrcX , SrcY , SrcWidth , SrcHeight : Integer ; Bits : Pointer ; var BitsInfo : TBitmapInfo ; Usage : UINT ; Rop : DWORD ) : Integer:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

//function TTestMockWidgetSet.SubtractRect --> independent
function TTestMockWidgetSet . SystemParametersInfo ( uiAction : DWord ; uiParam : DWord ; pvParam : Pointer ; fWinIni : DWord ) : LongBool:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . TextOut ( DC : HDC ; X , Y : Integer ; Str : Pchar ; Count : Integer ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . UpdateWindow ( Handle : HWND ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

//function TTestMockWidgetSet.UnionRect --> independent

function TTestMockWidgetSet . WindowFromPoint ( Point : TPoint ) : HWND:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited
