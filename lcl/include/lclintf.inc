{%MainUnit ../lclintf.pas}
{ $Id$
******************************************************************************
  All interface communication related stuff goes here.
  This file is used by LCLIntf.pas
  If a procedure is platform dependent then it should call:
    WidgetSet.MyDependentProc

  If a procedure insn't platform dependent, it is no part of InterfaseBase has
  to be implementerd here

  !! Keep this alphabetical !!

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

******************************************************************************
  These functions redirect to the platform specific interface object.

  Note:
    the section for not referring WidgetSet is at the end
 ******************************************************************************}
//##apiwiz##sps##   // Do not remove

function AddEventHandler ( AHandle : TLCLHandle ; AFlags : dword ; AEventHandler : TWaitHandleEvent ; AData : PtrInt ) : PEventHandler:
    Result := WidgetSet . AddEventHandler ( AHandle , AFlags , AEventHandler , AData )

function AddPipeEventHandler ( AHandle : TLCLHandle ; AEventHandler : TPipeEvent ; AData : PtrInt ) : PPipeEventHandler:
    Result := WidgetSet . AddPipeEventHandler ( AHandle , AEventHandler , AData )

function AddProcessEventHandler ( AHandle : TLCLHandle ; AEventHandler : TChildExitEvent ; AData : PtrInt ) : PProcessEventHandler:
    Result := WidgetSet . AddProcessEventHandler ( AHandle , AEventHandler , AData )

function AllocateHWnd ( Method : TLCLWndMethod ) : HWND:
    Result := WidgetSet . AllocateHWnd ( Method )

function AskUser ( const DialogCaption , DialogMessage : string ; DialogType : LongInt ; Buttons : TDialogButtons ; HelpCtx : Longint ) : LongInt:
    Result := WidgetSet . AskUser ( DialogCaption , DialogMessage , DialogType , Buttons , HelpCtx )

procedure CallDefaultWndHandler ( Sender : TObject ; var Message ):
    WidgetSet . CallDefaultWndHandler ( Sender , Message )

// the clipboard functions are internally used by TClipboard
function ClipboardFormatToMimeType ( FormatID : TClipboardFormat ) : string:
    Result := WidgetSet . ClipboardFormatToMimeType ( FormatID )

function ClipboardGetData ( ClipboardType : TClipboardType ; FormatID : TClipboardFormat ; Stream : TStream ) : boolean:
    Result := WidgetSet . ClipboardGetData ( ClipboardType , FormatID , Stream )

// ! List will be created. You must free it yourself with FreeMem(List) !
function ClipboardGetFormats ( ClipboardType : TClipboardType ; var Count : integer ; var List : PClipboardFormat ) : boolean:
    Result := WidgetSet . ClipboardGetFormats ( ClipboardType , Count , List )

function ClipboardGetOwnerShip ( ClipboardType : TClipboardType ; OnRequestProc : TClipboardRequestEvent ; FormatCount : integer ; Formats : PClipboardFormat ) : boolean:
    Result := WidgetSet . ClipboardGetOwnerShip ( ClipboardType , OnRequestProc , FormatCount , Formats )

function ClipboardRegisterFormat ( const AMimeType : string ) : TClipboardFormat:
    Result := WidgetSet . ClipboardRegisterFormat ( AMimeType )

function ClipboardFormatNeedsNullByte ( const AFormat : TPredefinedClipboardFormat ) : Boolean:
    Result := WidgetSet . ClipboardFormatNeedsNullByte ( AFormat )

function CreateEmptyRegion : hRGN:
    Result := WidgetSet . CreateEmptyRegion

function CreatePixmapIndirect ( const Data : Pointer ; const TransColor : Longint ) : HBITMAP:
    Result := WidgetSet . CreatePixmapIndirect ( Data , TransColor )

function CreateRegionCopy ( SrcRGN : hRGN ) : hRGN:
    Result := WidgetSet . CreateRegionCopy ( SrcRGN )

function CreateStandardCursor ( ACursor : SmallInt ) : hCursor:
    Result := WidgetSet . CreateStandardCursor ( ACursor )

function DCClipRegionValid ( DC : HDC ) : boolean:
    Result := WidgetSet . DCClipRegionValid ( DC )

function CreateRubberBand ( const ARect : TRect ; const ABrush : HBrush = 0 ) : HWND:
    Result := WidgetSet . CreateRubberBand ( ARect , ABrush )

procedure DeallocateHWnd ( Wnd : HWND ):
    WidgetSet . DeallocateHWnd ( Wnd )

procedure DestroyRubberBand ( ARubberBand : HWND ):
    WidgetSet . DestroyRubberBand ( ARubberBand )

procedure DrawDefaultDockImage ( AOldRect , ANewRect : TRect ; AOperation : TDockImageOperation ):
    WidgetSet . DrawDefaultDockImage ( AOldRect , ANewRect , AOperation )

procedure DrawGrid ( DC : HDC ; const R : TRect ; DX , DY : Integer ):
    WidgetSet . DrawGrid ( DC , R , DX , DY )

function ExtUTF8Out ( DC : HDC ; X , Y : Integer ; Options : Longint ; Rect : PRect ; Str : PChar ; Count : Longint ; Dx : PInteger ) : Boolean:
    Result := WidgetSet . ExtUTF8Out ( DC , X , Y , Options , Rect , Str , Count , Dx )

function RawImage_CreateBitmaps ( const ARawImage : TRawImage ; out ABitmap , AMask : HBitmap ; ASkipMask : Boolean ) : Boolean:
    Result := WidgetSet . RawImage_CreateBitmaps ( ARawImage , ABitmap , AMask , ASkipMask )

function RawImage_DescriptionFromBitmap ( ABitmap : HBITMAP ; out ADesc : TRawImageDescription ) : Boolean:
    Result := WidgetSet . RawImage_DescriptionFromBitmap ( ABitmap , ADesc )

function RawImage_DescriptionFromDevice ( ADC : HDC ; out ADesc : TRawImageDescription ) : Boolean:
    Result := WidgetSet . RawImage_DescriptionFromDevice ( ADC , ADesc )

function RawImage_FromBitmap ( out ARawImage : TRawImage ; ABitmap , AMask : HBITMAP ; ARect : PRect ) : Boolean:
    Result := WidgetSet . RawImage_FromBitmap ( ARawImage , ABitmap , AMask , ARect )

function RawImage_FromDevice ( out ARawImage : TRawImage ; ADC : HDC ; const ARect : TRect ) : Boolean:
    Result := WidgetSet . RawImage_FromDevice ( ARawImage , ADC , ARect )

function RawImage_QueryDescription ( AFlags : TRawImageQueryFlags ; var ADesc : TRawImageDescription ) : Boolean:
    Result := WidgetSet . RawImage_QueryDescription ( AFlags , ADesc )

function TextUTF8Out ( DC : HDC ; X , Y : Integer ; Str : PChar ; Count : Longint ) : Boolean:
    Result := WidgetSet . TextUTF8Out ( DC , X , Y , Str , Count )

function FontIsMonoSpace ( Font : HFont ) : boolean:
    Result := WidgetSet . FontIsMonoSpace ( Font )

function Frame3d ( DC : HDC ; var ARect : TRect ; const FrameWidth : integer ; const Style : TGraphicsBevelCut ) : boolean:
    Result := WidgetSet . Frame3d ( DC , ARect , FrameWidth , Style )

function GetAvailableNativeCanvasTypes ( DC : HDC ; AAllowFallbackToParent : Boolean ) : TNativeCanvasTypes:
    Result := Widgetset . GetAvailableNativeCanvasTypes ( DC , AAllowFallbackToParent )

function GetAvailableNativeHandleTypes ( Handle : HWND ; AAllowFallbackToParent : Boolean ) : TNativeHandleTypes:
    Result := Widgetset . GetAvailableNativeHandleTypes ( Handle , AAllowFallbackToParent )

function GetCaretRespondToFocus ( handle : HWND ; var ShowHideOnFocus : boolean ) : Boolean:
    Result := WidgetSet . GetCaretRespondToFocus ( handle , ShowHideOnFocus )

{------------------------------------------------------------------------------
  Function: GetClientBounds
  Params: handle:
          ARect:
          Result:
  Returns: true on success

  Returns the client bounds of a control. The client bounds is the rectangle of
  the inner area of a control, where the child controls are visible. The
  coordinates are relative to the control's left and top.
 ------------------------------------------------------------------------------}
function GetClientBounds ( Handle : HWND ; var ARect : TRect ) : Boolean:
    Result := WidgetSet . GetClientBounds ( Handle , ARect )

{------------------------------------------------------------------------------
  Function: GetCmdLineParamDescForInterface
  Params: none
  Returns: ansistring

  Returns a description of the command line parameters, that are understood by
  the interface.
 ------------------------------------------------------------------------------}
function GetCmdLineParamDescForInterface : TStringList:
    Result := WidgetSet . GetCmdLineParamDescForInterface

{------------------------------------------------------------------------------
  Function: GetControlConstraints
  Params: Constraints: TObject
  Returns: true on success

  Updates the constraints object (e.g. TSizeConstraints) with interface specific
  bounds. For instance, vertical scrollbars under gtk are fixed in width. So,
  it sets MinInterfaceWidth and MaxInterfaceWidth. This is used by the auto
  aligning/sizing algorithms of the LCL.
 ------------------------------------------------------------------------------}
function GetControlConstraints ( Constraints : TObject ) : boolean:
    Result := WidgetSet . GetControlConstraints ( Constraints )

function GetDCOpacity ( DC : HDC ) : Byte:
    Result := WidgetSet . GetDCOpacity ( DC )

function GetDCOriginRelativeToWindow ( PaintDC : HDC ; WindowHandle : HWND ; var OriginDiff : TPoint ) : boolean:
    Result := WidgetSet . GetDCOriginRelativeToWindow ( PaintDC , WindowHandle , OriginDiff )

function GetDesignerDC ( WindowHandle : HWND ) : HDC:
    Result := WidgetSet . GetDesignerDC ( WindowHandle )

function GetDeviceSize ( DC : HDC ; var p : TPoint ) : boolean:
    Result := WidgetSet . GetDeviceSize ( DC , p )

function GetLCLOwnerObject ( Handle : HWnd ) : TObject:
    Result := WidgetSet . GetLCLOwnerObject ( Handle )

function GetScrollBarSize ( Handle : HWND ; SBStyle : Integer ) : integer:
    Result := WidgetSet . GetScrollBarSize ( Handle , SBStyle )

function GetScrollbarVisible ( Handle : HWND ; SBStyle : Integer ) : boolean:
    Result := WidgetSet . GetScrollbarVisible ( Handle , SBStyle )

function GetAcceleratorString ( const AVKey : Byte ; const AShiftState : TShiftState ) : String:
    Result := WidgetSet . GetAcceleratorString ( AVKey , AShiftState )

function GetNativeCanvas ( DC : HDC ; AHandleType : TNativeCanvasType ; AAllowFallbackToParent : Boolean ) : PtrInt:
    Result := Widgetset . GetNativeCanvas ( DC , AHandleType , AAllowFallbackToParent )

function GetNativeHandle ( Handle : HWND ; AHandleType : TNativeHandleType ; AAllowFallbackToParent : Boolean ) : PtrInt:
    Result := Widgetset . GetNativeHandle ( Handle , AHandleType , AAllowFallbackToParent )

{------------------------------------------------------------------------------
  function GetWindowRelativePosition(Handle: hwnd;
    var Left, Top: integer): boolean;

  Returns the Left, Top, relative to the client origin of its parent.
------------------------------------------------------------------------------}
function GetWindowRelativePosition ( Handle : hwnd ; var Left , Top : integer ) : boolean:
    Result := WidgetSet . GetWindowRelativePosition ( Handle , Left , Top )

{------------------------------------------------------------------------------
  function InvalidateFrame(aHandle: HWND; ARect: pRect; bErase: Boolean;
    BorderWidth: integer): Boolean;

  Calls InvalidateRect for the borderframe.
------------------------------------------------------------------------------}
function InvalidateFrame ( aHandle : HWND ; ARect : pRect ; bErase : Boolean ; BorderWidth : integer ) : Boolean:
    Result := WidgetSet . InvalidateFrame ( aHandle , ARect , bErase , BorderWidth )

function IsDesignerDC ( WindowHandle : HWND ; DC : HDC ) : Boolean:
    Result := WidgetSet . IsDesignerDC ( WindowHandle , DC )

// Indicates of we have fullscreen-only forms like in a mobile platform
function IsMobilePlatform : Boolean:
    Result := WidgetSet . IsMobilePlatform ( )

function IsCDIntfControl ( AWinControl : TObject ) : Boolean:
    Result := WidgetSet . IsCDIntfControl ( AWinControl )

function MoveWindowOrgEx ( dc : hdc ; dX , dY : Integer ) : boolean:
    Result := WidgetSet . MoveWindowOrgEx ( DC , dX , dY )

function PromptUser ( const DialogMessage : String ; DialogType : longint ; Buttons : PLongint ; ButtonCount , DefaultIndex , EscapeResult : Longint ) : Longint:
    Result := WidgetSet . PromptUser ( '' , DialogMessage , DialogType , Buttons , ButtonCount , DefaultIndex , EscapeResult )

function PromptUser ( const DialogCaption , DialogMessage : String ; DialogType : longint ; Buttons : PLongint ; ButtonCount , DefaultIndex , EscapeResult : Longint ) : Longint:
    Result := WidgetSet . PromptUser ( DialogCaption , DialogMessage , DialogType , Buttons , ButtonCount , DefaultIndex , EscapeResult )

function PromptUserAtXY ( const DialogMessage : String ; DialogType : longint ; Buttons : PLongint ; ButtonCount , DefaultIndex , EscapeResult : Longint ; X , Y : Longint ) : Longint:
    Result := WidgetSet . PromptUserAtXY ( '' , DialogMessage , DialogType , Buttons , ButtonCount , DefaultIndex , EscapeResult , X , Y )

function PromptUserAtXY ( const DialogCaption , DialogMessage : String ; DialogType : longint ; Buttons : PLongint ; ButtonCount , DefaultIndex , EscapeResult : Longint ; X , Y : Longint ) : Longint:
    Result := WidgetSet . PromptUserAtXY ( DialogCaption , DialogMessage , DialogType , Buttons , ButtonCount , DefaultIndex , EscapeResult , X , Y )

function RadialChord ( DC : HDC ; x1 , y1 , x2 , y2 , sx , sy , ex , ey : Integer ) : Boolean:
    Result := WidgetSet . RadialChord ( DC , x1 , y1 , x2 , y2 , sx , sy , ex , ey )

function RadialArc ( DC : HDC ; left , top , right , bottom , sx , sy , ex , ey : Integer ) : Boolean:
    Result := WidgetSet . RadialArc ( DC , left , top , right , bottom , sx , sy , ex , ey )

function RadialPie ( DC : HDC ; x1 , y1 , x2 , y2 , Angle1 , Angle2 : Integer ) : Boolean:
    Result := WidgetSet . RadialPie ( DC , x1 , y1 , x2 , y2 , Angle1 , Angle2 )

function RegroupMenuItem ( hndMenu : HMENU ; GroupIndex : integer ) : Boolean:
    Result := WidgetSet . RegroupMenuItem ( hndMenu , GroupIndex )

function ReleaseDesignerDC ( hWnd : HWND ; DC : HDC ) : Integer:
    Result := WidgetSet . ReleaseDesignerDC ( hWnd , DC )

procedure RemoveEventHandler ( var AHandler : PEventHandler ):
    WidgetSet . RemoveEventHandler ( AHandler )

procedure RemoveProcessEventHandler ( var AHandler : PProcessEventHandler ):
    WidgetSet . RemoveProcessEventHandler ( AHandler )

procedure RemovePipeEventHandler ( var AHandler : PPipeEventHandler ):
    WidgetSet . RemovePipeEventHandler ( AHandler )

function RequestInput ( const InputCaption , InputPrompt : String ; MaskInput : Boolean ; var Value : String ) : Boolean:
    Result := WidgetSet . RequestInput ( InputCaption , InputPrompt , MaskInput , Value )

procedure SendCachedLCLMessages:

procedure SetCanvasScaleFactor ( DC : HDC ; const AScaleFactor : double ):
    WidgetSet . SetCanvasScaleFactor ( DC , AScaleFactor )

function SetCaretRespondToFocus ( Handle : hWnd ; ShowHideOnFocus : boolean ) : Boolean:
    Result := WidgetSet . SetCaretRespondToFocus ( Handle , ShowHideOnFocus )

function SetComboMinDropDownSize ( Handle : HWND ; MinItemsWidth , MinItemsHeight , MinItemCount : integer ) : boolean:
    Result := WidgetSet . SetComboMinDropDownSize ( Handle , MinItemsWidth , MinItemsHeight , MinItemCount )

procedure SetDCOpacity ( DC : HDC ; AOpacity : Byte ):
    WidgetSet . SetDCOpacity ( DC , AOpacity )

procedure SetEventHandlerFlags ( AHandler : PEventHandler ; NewFlags : dword ):
    WidgetSet . SetEventHandlerFlags ( AHandler , NewFlags )

procedure SetRubberBandRect ( const ARubberBand : HWND ; const ARect : TRect ):
    WidgetSet . SetRubberBandRect ( ARubberBand , ARect )

function ShowSelectItemDialog ( const AItems : TStrings ; APos : TPoint ) : Boolean:
    Result := Widgetset . ShowSelectItemDialog ( AItems , APos )

function StretchMaskBlt ( DestDC : HDC ; X , Y , Width , Height : Integer ; SrcDC : HDC ; XSrc , YSrc , SrcWidth , SrcHeight : Integer ; Mask : HBITMAP ; XMask , YMask : Integer ; Rop : DWORD ) : Boolean:
    Result := WidgetSet . StretchMaskBlt ( DestDC , X , Y , Width , Height , SrcDC , XSrc , YSrc , SrcWidth , SrcHeight , Mask , XMask , YMask , Rop )

//##apiwiz##eps##   // Do not remove

{******************************************************************************
  Platform independent stuff
 ******************************************************************************}

//##apiwiz##spi##   // Do not remove

{------------------------------------------------------------------------------
  Function: ExcludeClipRgn
  Params:  dc, RGN
  Returns: integer

  Subtracts all intersecting points of the passed Region from the Current
  clipping region in the device context (dc).

  The result can be one of the following constants
      Error
      NullRegion
      SimpleRegion
      ComplexRegion

 ------------------------------------------------------------------------------}
function ExcludeClipRgn ( dc : hdc ; rgn : hrgn ) : Integer:
    Result := ExtSelectClipRGN ( DC , RGN , RGN_DIFF )

procedure NotifyUser ( const DialogMessage : String ; DialogType : longint ):
    PromptUser ( DialogMessage , DialogType , [ idButtonOK ] , 0 , - 1 )

procedure NotifyUser ( const DialogCaption , DialogMessage : String ; DialogType : longint ):
    PromptUser ( DialogCaption , DialogMessage , DialogType , [ idButtonOK ] , 0 , - 1 )

procedure NotifyUserAtXY ( const DialogMessage : String ; DialogType : longint ; X , Y : Longint ):
    PromptUserAtXY ( DialogMessage , DialogType , [ idButtonOK ] , 0 , - 1 , X , Y )

procedure NotifyUserAtXY ( const DialogCaption , DialogMessage : String ; DialogType : longint ; X , Y : Longint ):
    PromptUserAtXY ( DialogCaption , DialogMessage , DialogType , [ idButtonOK ] , 0 , - 1 , X , Y )

function PromptUser ( const DialogMessage : String ; DialogType : longint ; Buttons : Array of Longint ; DefaultIndex , EscapeResult : Longint ) : Longint:
    Result := PromptUser ( DialogMessage , DialogType , @ Buttons [ Low ( Buttons ) ] , High ( Buttons ) - Low ( Buttons ) + 1 , DefaultIndex , EscapeResult )

function PromptUser ( const DialogCaption , DialogMessage : String ; DialogType : longint ; Buttons : Array of Longint ; DefaultIndex , EscapeResult : Longint ) : Longint:
    Result := PromptUser ( DialogCaption , DialogMessage , DialogType , @ Buttons [ Low ( Buttons ) ] , High ( Buttons ) - Low ( Buttons ) + 1 , DefaultIndex , EscapeResult )

function PromptUserAtXY ( const DialogMessage : String ; DialogType : longint ; Buttons : Array of Longint ; DefaultIndex , EscapeResult : Longint ; X , Y : Longint ) : Longint:
    Result := PromptUserAtXY ( DialogMessage , DialogType , @ Buttons [ Low ( Buttons ) ] , High ( Buttons ) - Low ( Buttons ) + 1 , DefaultIndex , EscapeResult , X , Y )

function PromptUserAtXY ( const DialogCaption , DialogMessage : String ; DialogType : longint ; Buttons : Array of Longint ; DefaultIndex , EscapeResult : Longint ; X , Y : Longint ) : Longint:
    Result := PromptUserAtXY ( DialogCaption , DialogMessage , DialogType , @ Buttons [ Low ( Buttons ) ] , High ( Buttons ) - Low ( Buttons ) + 1 , DefaultIndex , EscapeResult , X , Y )

//##apiwiz##epi##   // Do not remove
