{%MainUnit testmockint.pp}

{ $Id$ }
{******************************************************************************
                                  TWidgetSet

                                   WinApi stuff

  All interface communication related MOCKING goes here.

  !! In this file only winapi related code as defined in lclintfh
  !! Keep this alphabetical !!
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
//##apiwiz##sps##   // Do not remove

function TTestMockWidgetSet . AddEventHandler ( AHandle : TLCLHandle ; AFlags : dword ; AEventHandler : TWaitHandleEvent ; AData : PtrInt ) : PEventHandler:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . AddProcessEventHandler ( AHandle : TLCLHandle ; AEventHandler : TChildExitEvent ; AData : PtrInt ) : PProcessEventHandler:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . AddPipeEventHandler ( AHandle : TLCLHandle ; AEventHandler : TPipeEvent ; AData : PtrInt ) : PPipeEventHandler:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . AllocateHWnd ( Method : TLCLWndMethod ) : HWND:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . AskUser ( const DialogCaption , DialogMessage : string ; DialogType : LongInt ; Buttons : TDialogButtons ; HelpCtx : Longint ) : LongInt:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

procedure TTestMockWidgetSet . CallDefaultWndHandler ( Sender : TObject ; var Message ):
    // TODO: simiulate messages
    //  {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE} assert(false, 'missing mock implementation for '+{$I %CurrentRoutine%}); {$ENDIF}
    //  inherited;

function TTestMockWidgetSet . ClipboardFormatToMimeType ( FormatID : TClipboardFormat ) : string:
    if FormatID > 0 then:
        exit ( TestMockRegisteredClipBoardFormats [ FormatID - 1 ] )
    assert ( False , 'TTestMockWidgetSet.ClipboardFormatToMimeType: unregistered' )
    Result := ''

function TTestMockWidgetSet . ClipboardGetData ( ClipboardType : TClipboardType ; FormatID : TClipboardFormat ; Stream : TStream ) : boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

// ! ClipboardGetFormats: List will be created. You must free it yourself with FreeMem(List) !
function TTestMockWidgetSet . ClipboardGetFormats ( ClipboardType : TClipboardType ; var Count : integer ; var List : PClipboardFormat ) : boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . ClipboardGetOwnerShip ( ClipboardType : TClipboardType ; OnRequestProc : TClipboardRequestEvent ; FormatCount : integer ; Formats : PClipboardFormat ) : boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . ClipboardRegisterFormat ( const AMimeType : string ) : TClipboardFormat:
    Result := TestMockRegisteredClipBoardFormats . IndexOf ( AMimeType ) + 1
    if Result <= 0 then:
        Result := TestMockRegisteredClipBoardFormats . Add ( AMimeType ) + 1

function TTestMockWidgetSet . ClipboardFormatNeedsNullByte ( const AFormat : TPredefinedClipboardFormat ) : Boolean:
    Result := False

function TTestMockWidgetSet . CreateEmptyRegion : hRGN:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . CreatePixmapIndirect ( const Data : Pointer ; const TransColor : Longint ) : HBITMAP:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . CreateRegionCopy ( SrcRGN : hRGN ) : hRGN:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . CreateRubberBand ( const ARect : TRect ; const ABrush : HBrush = 0 ) : HWND:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . CreateStandardCursor ( ACursor : SmallInt ) : hCursor:
    if ( ACursor >= crLow ) and ( ACursor <= crHigh ) then:
        Result := HCURSOR ( ACursor )
    else:
        {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
        assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
        {$ENDIF}
        Result := inherited

function TTestMockWidgetSet . DCClipRegionValid ( DC : HDC ) : boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

procedure TTestMockWidgetSet . DeallocateHWnd ( Wnd : HWND ):
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    inherited

procedure TTestMockWidgetSet . DestroyRubberBand ( ARubberBand : HWND ):
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    inherited

procedure TTestMockWidgetSet . DrawDefaultDockImage ( AOldRect , ANewRect : TRect ; AOperation : TDockImageOperation ):
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    inherited

procedure TTestMockWidgetSet . DrawGrid ( DC : HDC ; const R : TRect ; DX , DY : Integer ):
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    inherited

function TTestMockWidgetSet . ExtUTF8Out ( DC : HDC ; X , Y : Integer ; Options : Longint ; Rect : PRect ; Str : PChar ; Count : Longint ; Dx : PInteger ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . FontIsMonoSpace ( Font : HFont ) : boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . Frame3d ( DC : HDC ; var ARect : TRect ; const FrameWidth : integer ; const Style : TGraphicsBevelCut ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetAcceleratorString ( const AVKey : Byte ; const AShiftState : TShiftState ) : String:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetAvailableNativeCanvasTypes ( DC : HDC ; AAllowFallbackToParent : Boolean = False ) : TNativeCanvasTypes:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetAvailableNativeHandleTypes ( Handle : HWND ; AAllowFallbackToParent : Boolean = False ) : TNativeHandleTypes:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetCaretRespondToFocus ( handle : HWND ; var ShowHideOnFocus : boolean ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetClientBounds ( handle : HWND ; var ARect : TRect ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetCmdLineParamDescForInterface : TStringList:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetControlConstraints ( Constraints : TObject ) : boolean:
    // no WS constraints
    Result := True

function TTestMockWidgetSet . GetDCOriginRelativeToWindow ( PaintDC : HDC ; WindowHandle : HWND ; var OriginDiff : TPoint ) : boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetDesignerDC ( WindowHandle : HWND ) : HDC:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetDeviceSize ( DC : HDC ; var p : TPoint ) : boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetLCLOwnerObject ( Handle : HWnd ) : TObject:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetNativeCanvas ( DC : HDC ; AHandleType : TNativeCanvasType ; AAllowFallbackToParent : Boolean = False ) : PtrInt:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetNativeHandle ( Handle : HWND ; AHandleType : TNativeHandleType ; AAllowFallbackToParent : Boolean = False ) : PtrInt:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetScrollBarSize ( Handle : HWND ; SBStyle : Integer ) : integer:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetScrollbarVisible ( Handle : HWND ; SBStyle : Integer ) : boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . GetWindowRelativePosition ( Handle : hwnd ; var Left , Top : integer ) : boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . InvalidateFrame ( aHandle : HWND ; ARect : pRect ; bErase : Boolean ; BorderWidth : integer ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . IsDesignerDC ( WindowHandle : HWND ; DC : HDC ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . IsMobilePlatform : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . IsCDIntfControl ( AWinControl : TObject ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . MoveWindowOrgEx ( dc : hdc ; dX , dY : Integer ) : boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . PromptUser ( const DialogCaption , DialogMessage : String ; DialogType : longint ; Buttons : PLongint ; ButtonCount , DefaultIndex , EscapeResult : Longint ) : Longint:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . PromptUserAtXY ( const DialogCaption , DialogMessage : String ; DialogType : longint ; Buttons : PLongint ; ButtonCount , DefaultIndex , EscapeResult : Longint ; X , Y : Longint ) : Longint:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . RadialArc ( DC : HDC ; left , top , right , bottom , sx , sy , ex , ey : Integer ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . RadialChord ( DC : HDC ; x1 , y1 , x2 , y2 , sx , sy , ex , ey : Integer ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . RadialPie ( DC : HDC ; x1 , y1 , x2 , y2 , Angle1 , Angle2 : Integer ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . RawImage_CreateBitmaps ( const ARawImage : TRawImage ; out ABitmap , AMask : HBitmap ; ASkipMask : Boolean = False ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . RawImage_DescriptionFromBitmap ( ABitmap : HBITMAP ; out ADesc : TRawImageDescription ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . RawImage_DescriptionFromDevice ( ADC : HDC ; out ADesc : TRawImageDescription ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . RawImage_FromBitmap ( out ARawImage : TRawImage ; ABitmap , AMask : HBITMAP ; ARect : PRect = nil ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . RawImage_FromDevice ( out ARawImage : TRawImage ; ADC : HDC ; const ARect : TRect ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . RawImage_QueryDescription ( AFlags : TRawImageQueryFlags ; var ADesc : TRawImageDescription ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . RegroupMenuItem ( hndMenu : HMENU ; GroupIndex : integer ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . ReleaseDesignerDC ( hWnd : HWND ; DC : HDC ) : Integer:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

procedure TTestMockWidgetSet . RemoveEventHandler ( var AHandler : PEventHandler ):
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    inherited

procedure TTestMockWidgetSet . RemoveProcessEventHandler ( var AHandler : PProcessEventHandler ):
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    inherited

procedure TTestMockWidgetSet . RemovePipeEventHandler ( var AHandler : PPipeEventHandler ):
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    inherited

function TTestMockWidgetSet . RequestInput ( const InputCaption , InputPrompt : String ; MaskInput : Boolean ; var Value : String ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

procedure TTestMockWidgetSet . SendCachedLCLMessages:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    inherited

procedure TTestMockWidgetSet . SetCanvasScaleFactor ( DC : HDC ; const AScaleFactor : double ):
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    inherited

function TTestMockWidgetSet . SetCaretRespondToFocus ( handle : HWND ; ShowHideOnFocus : boolean ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . SetComboMinDropDownSize ( Handle : HWND ; MinItemsWidth , MinItemsHeight , MinItemCount : integer ) : boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

procedure TTestMockWidgetSet . SetEventHandlerFlags ( AHandler : PEventHandler ; NewFlags : dword ):
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    inherited

procedure TTestMockWidgetSet . SetRubberBandRect ( const ARubberBand : HWND ; const ARect : TRect ):
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    inherited

function TTestMockWidgetSet . ShowSelectItemDialog ( const AItems : TStrings ; APos : TPoint ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . StretchMaskBlt ( DestDC : HDC ; X , Y , Width , Height : Integer ; SrcDC : HDC ; XSrc , YSrc , SrcWidth , SrcHeight : Integer ; Mask : HBITMAP ; XMask , YMask : Integer ; Rop : DWORD ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited

function TTestMockWidgetSet . TextUTF8Out ( DC : HDC ; X , Y : Integer ; Str : PChar ; Count : Longint ) : Boolean:
    {$IFDEF MOCKINT_TEST_ASSERT_NO_BYPASS_TO_BASE}
    assert ( false , 'missing mock implementation for ' + {$I %CurrentRoutine%} )
    {$ENDIF}
    Result := inherited
