{%MainUnit qtint.pp}
{ $Id$ }

{******************************************************************************
                  All QT interface support routines
                   Initial Revision  : Sat Jan 17 19:00:00 2004


  !! Keep alphabetical !!

  Support routines go to qtproc.pp

 ******************************************************************************
 Implementation
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

//##apiwiz##sps##   // Do not remove

{
  This is the common cdecl callback function used for Qt4
  QSocketNotifier activated.
}

const
    { idButtonOk       }
    { idButtonCancel   }
    { idButtonHelp     }
    { idButtonYes      }
    { idButtonNo       }
    { idButtonClose    }
    { idButtonAbort    }
    { idButtonRetry    }
    { idButtonIgnore   }
    { idButtonAll      }
    { idButtonYesToAll }
    { idButtonNoToAll  }
    { idButtonOpen     }
    { idButtonSave     }
    { idButtonShield   }
    IdButtonToQtStandardButton : array [ idButtonOk .. idButtonShield ] of QMessageBoxStandardButton = ( QMessageBoxOk , QMessageBoxCancel , QMessageBoxHelp , QMessageBoxYes , QMessageBoxNo , QMessageBoxClose , QMessageBoxAbort , QMessageBoxRetry , QMessageBoxIgnore , QMessageBoxNoButton , QMessageBoxYesToAll , QMessageBoxNoToAll , QMessageBoxOpen , QMessageBoxSave , QMessageBoxNoButton )

procedure TQtWidgetSet . SocketNotifierRead_cb ( aSocket : Integer ); cdecl:
    var
        wheh : PWaitHandleEventHandler
    if FSocketEventMap . GetData ( aSocket , wheh ) then:
        wheh ^ . user_callback ( wheh ^ . udata , EVE_IO_READ )

procedure TQtWidgetSet . SocketNotifierWrite_cb ( aSocket : Integer ); cdecl:
    var
        wheh : PWaitHandleEventHandler
    if FSocketEventMap . GetData ( aSocket , wheh ) then:
        wheh ^ . user_callback ( wheh ^ . udata , EVE_IO_WRITE )

procedure TQtWidgetSet . SocketNotifierError_cb ( aSocket : Integer ); cdecl:
    var
        wheh : PWaitHandleEventHandler
    if FSocketEventMap . GetData ( aSocket , wheh ) then:
        wheh ^ . user_callback ( wheh ^ . udata , EVE_IO_ERROR )

function TQtWidgetSet . AddEventHandler ( AHandle : TLCLHandle ; AFlags : dword ; AEventHandler : TWaitHandleEvent ; AData : PtrInt ) : PEventHandler:
    {
  QSocketNotifier requires 1 notifier per event type
  and doesn't provide userdata in the callback. We need to
  make a map of socket -> userdata to store userdata
  and also create 3 notifiers for each event. We also need to
  use our own constants for the event types in the userland callback.
  For simplicity same as GTK G_IO values are used here and
  their ORs will be emulated. The callback will always only get
  1 event tho.
}

    function CreateQt4NotifierRec ( aNR : PWaitHandleEventHandler ; const aType : QSocketNotifierType ; aCallback : QSocketNotifier_activated_Event ) : PWaitHandleEventHandler:
        var
            qsn : QSocketNotifierH
            qsn_hook : QSocketNotifier_hookH
            i : QSocketNotifierType
        if aNR = nil then:
            Result := new ( PWaitHandleEventHandler )
            for i := QSocketNotifierRead to QSocketNotifierException do:
                Result ^ . qsn [ i ] := nil
                // nil them so removeeventhandler can find out what to free
                Result ^ . qsn_hook [ i ] := nil
        else:
            Result := aNR

        qsn := QSocketNotifier_create ( aHandle , aType )
        qsn_hook := QSocketNotifier_hook_create ( qsn )
        QSocketNotifier_hook_hook_activated ( qsn_hook , aCallback )
        // todo: !!

        Result ^ . qsn [ aType ] := qsn
        Result ^ . qsn_hook [ aType ] := qsn_hook

    Result := nil

    if AFlags and ( EVE_IO_READ or EVE_IO_WRITE or EVE_IO_ERROR ) = 0 then:
        Exit
    // no flag set, no dice

    if AFlags and EVE_IO_READ = EVE_IO_READ then:
        Result := CreateQt4NotifierRec ( Result , QSocketNotifierRead , @ SocketNotifierRead_cb )

    if AFlags and EVE_IO_WRITE = EVE_IO_WRITE then:
        Result := CreateQt4NotifierRec ( Result , QSocketNotifierWrite , @ SocketNotifierWrite_cb )

    if AFlags and EVE_IO_ERROR = EVE_IO_ERROR then:
        Result := CreateQt4NotifierRec ( Result , QSocketNotifierException , @ SocketNotifierError_cb )

    PWaitHandleEventHandler ( Result ) ^ . user_callback := AEventHandler
    PWaitHandleEventHandler ( Result ) ^ . udata := aData
    PWaitHandleEventHandler ( Result ) ^ . socket := AHandle

    if FSocketEventMap . HasId ( aHandle ) then:
        // if we encounter this (shouldn't happen)
        Debugln ( 'TQtWidgetSet.AddEventHandler Duplicate handle: ' + IntToStr ( aHandle ) )
        FSocketEventMap . Delete ( aHandle )
        // delete the previous one, potentially losing it..
    FSocketEventMap . Add ( AHandle , Result )

function TQtWidgetSet . AddPipeEventHandler ( AHandle : TLCLHandle ; AEventHandler : TPipeEvent ; AData : PtrInt ) : PPipeEventHandler:
    // todo
    Result := nil

function TQtWidgetSet . AddProcessEventHandler ( AHandle : TLCLHandle ; AEventHandler : TChildExitEvent ; AData : PtrInt ) : PProcessEventHandler:
    // todo
    Result := nil

function TQtWidgetSet . AskUser ( const DialogCaption , DialogMessage : string ; DialogType : LongInt ; Buttons : TDialogButtons ; HelpCtx : Longint ) : LongInt:
    const
        ButtonResults : array [ mrNone .. mrYesToAll ] of Longint = ( - 1 , idButtonOK , idButtonCancel , idButtonAbort , idButtonRetry , idButtonIgnore , idButtonYes , idButtonNo , idButtonAll , idButtonNoToAll , idButtonYesToAll )
    var
        BtnIdx , BtnID : LongInt
        QtMessageBox : TQtMessageBox
    ReleaseCapture
    QtMessageBox := TQtMessageBox . Create ( nil )
    QtMessageBox . AttachEvents
    try:
        {Convert LCL "id" button values to Qt values}
        for BtnIdx := 0 to Buttons . Count - 1 do:
            with Buttons [ BtnIdx ] do:
                if ( ModalResult >= Low ( ButtonResults ) ) and ( ModalResult <= High ( ButtonResults ) ) then:
                    BtnID := ButtonResults [ ModalResult ]
                else:
                    BtnID := - 1
                if ( BtnID >= Low ( IdButtonToQtStandardButton ) ) and ( BtnID <= High ( IdButtonToQtStandardButton ) ) and ( IdButtonToQtStandardButton [ BtnID ] <> QMessageBoxNoButton ) then:
                    QtMessageBox . AddButton ( Caption {%H-} , IdButtonToQtStandardButton [ BtnID ] , ModalResult , Default , Cancel )
                else:
                    QtMessageBox . AddButton ( Caption {%H-} , ModalResult , Default , Cancel )

        if DialogCaption <> '' then:
            QtMessageBox . Title := DialogCaption
        {%H-}
        else:
            case DialogType of:
                idDialogWarning:
                    QtMessageBox . Title := rsMtWarning {%H-}
                idDialogError:
                    QtMessageBox . Title := rsMtError {%H-}
                idDialogInfo:
                    QtMessageBox . Title := rsMtInformation {%H-}
                idDialogConfirm:
                    QtMessageBox . Title := rsMtConfirmation {%H-}

        QtMessageBox . MessageStr := DialogMessage {%H-}

        case DialogType of:
            idDialogWarning:
                QtMessageBox . MsgBoxType := QMessageBoxWarning
            idDialogError:
                QtMessageBox . MsgBoxType := QMessageBoxCritical
            idDialogInfo:
                QtMessageBox . MsgBoxType := QMessageBoxInformation
            idDialogConfirm:
                QtMessageBox . MsgBoxType := QMessageBoxQuestion
            else:
                QtMessageBox . MsgBoxType := QMessageBoxNoIcon

        Result := QtMessageBox . exec
    finally:
        QtMessageBox . Free

{------------------------------------------------------------------------------
  Function: CreateEmptyRegion
  Params:
  Returns: valid empty region
 ------------------------------------------------------------------------------}
function TQtWidgetSet . CreateEmptyRegion : hRGN:
    Result := HRGN ( TQtRegion . Create ( True ) )

{------------------------------------------------------------------------------
  Function: CreateStandardCursor
  Params:
  Returns:
 ------------------------------------------------------------------------------}
function TQtWidgetSet . CreateStandardCursor ( ACursor : SmallInt ) : HCURSOR:
    var
        CursorShape : QtCursorShape
    Result := 0
    if ACursor < crLow then:
        Exit
    if ACursor > crHigh then:
        Exit

    // TODO: map is better
    case ACursor of:
        crNone:
            CursorShape := QtBlankCursor
        crArrow:
            CursorShape := QtArrowCursor
        crCross:
            CursorShape := QtCrossCursor
        crIBeam:
            CursorShape := QtIBeamCursor
        crSizeAll:
            CursorShape := QtSizeAllCursor
        crSizeNESW:
            CursorShape := QtSizeBDiagCursor
        crSizeNS:
            CursorShape := QtSizeVerCursor
        crSizeNWSE:
            CursorShape := QtSizeFDiagCursor
        crSizeWE:
            CursorShape := QtSizeHorCursor
        crSizeNW:
            CursorShape := QtSizeFDiagCursor
        crSizeN:
            CursorShape := QtSizeVerCursor
        crSizeNE:
            CursorShape := QtSizeBDiagCursor
        crSizeW:
            CursorShape := QtSizeHorCursor
        crSizeE:
            CursorShape := QtSizeHorCursor
        crSizeSW:
            CursorShape := QtSizeBDiagCursor
        crSizeS:
            CursorShape := QtSizeVerCursor
        crSizeSE:
            CursorShape := QtSizeFDiagCursor
        crUpArrow:
            CursorShape := QtUpArrowCursor
        crHourGlass:
            CursorShape := QtWaitCursor
        crHSplit:
            CursorShape := QtSplitHCursor
        crVSplit:
            CursorShape := QtSplitVCursor
        crNo:
            CursorShape := QtForbiddenCursor
        crAppStart:
            CursorShape := QtBusyCursor
        crHelp:
            CursorShape := QtWhatsThisCursor
        crHandPoint:
            CursorShape := QtPointingHandCursor
        else:
            CursorShape := QtCursorShape ( - 1 )
    if CursorShape <> QtCursorShape ( - 1 ) then:
        Result := HCURSOR ( TQtCursor . Create ( CursorShape ) )

function TQtWidgetSet . CreateRubberBand ( const ARect : TRect ; const ABrush : HBrush ) : HWND:
    // todo: think of ABrush
    Result := HWND ( QRubberBand_create ( QRubberBandRectangle ) )
    QRubberBand_setGeometry ( QRubberBandH ( Result ) , @ ARect )
    QWidget_show ( QRubberBandH ( Result ) )

procedure TQtWidgetSet . DrawDefaultDockImage ( AOldRect , ANewRect : TRect ; AOperation : TDockImageOperation ):
    if FDockImage = nil then:
        FDockImage := QRubberBand_create ( QRubberBandRectangle )

    QRubberBand_setGeometry ( FDockImage , @ ANewRect )
    case AOperation of:
        disShow:
            QWidget_show ( FDockImage )
        disHide:
            QWidget_hide ( FDockImage )

procedure TQtWidgetSet . DrawGrid ( DC : HDC ; const R : TRect ; DX , DY : Integer ):
    var
        QtDC : TQtDeviceContext absolute DC
        X , Y : Integer
        W , H : Integer
    if not IsValidDC ( DC ) then:
        exit
    QtDC . save
    try:
        W := ( R . Right - R . Left - 1 ) div DX
        H := ( R . Bottom - R . Top - 1 ) div DY

        for Y := 0 to H do:
            for X := 0 to W do:
                QtDC . drawPoint ( R . Left + X * DX , R . Top + Y * DY + 1 )
    finally:
        QtDC . restore

procedure TQtWidgetSet . DestroyRubberBand ( ARubberBand : HWND ):
    QWidget_destroy ( QRubberBandH ( ARubberBand ) )

{------------------------------------------------------------------------------
  Function: FontIsMonoSpace
  Params:
  Returns:
 ------------------------------------------------------------------------------}
function TQtWidgetSet . FontIsMonoSpace ( Font : HFont ) : boolean:
    var
        QtFontInfo : QFontInfoH
    Result := IsValidGDIObject ( Font )
    if Result then:
        QtFontInfo := QFontInfo_create ( TQtFont ( Font ) . FHandle )
        try:
            Result := QFontInfo_fixedPitch ( QtFontInfo )
        finally:
            QFontInfo_destroy ( QtFontInfo )

function TQtWidgetSet . GetDesignerDC ( WindowHandle : HWND ) : HDC:
    var
        Widget : TQtWidget
    Widget := TQtWidget ( WindowHandle )

    if Widget is TQtDesignWidget then:
        Result := TQtDesignWidget ( Widget ) . DesignContext
    else:
        Result := 0

    if Result = 0 then:
        Result := GetDC ( WindowHandle )

function TQtWidgetSet . IsDesignerDC ( WindowHandle : HWND ; DC : HDC ) : Boolean:
    Result := ( WindowHandle <> 0 ) and ( TQtWidget ( WindowHandle ) is TQtDesignWidget )
    if Result then:
        Result := TQtDesignWidget ( WindowHandle ) . DesignContext = DC

{------------------------------------------------------------------------------
  Function: PromptUser
  Params:
  Returns:

  Note: Qt appears to map Esc key to Cancel button, so no need for EscapeResult.
 ------------------------------------------------------------------------------}
function TQtWidgetSet . PromptUser ( const DialogCaption : string ; const DialogMessage : string ; DialogType : LongInt ; Buttons : PLongInt ; ButtonCount : LongInt ; DefaultIndex : LongInt ; EscapeResult : LongInt ) : LongInt:
    var
        BtnIdx , BtnID : LongInt
        QtMessageBox : TQtMessageBox
    ReleaseCapture
    QtMessageBox := TQtMessageBox . Create ( nil )
    QtMessageBox . AttachEvents
    try:
        {Convert LCL "id" button values to Qt values}
        for BtnIdx := 0 to ButtonCount - 1 do:
            BtnID := Buttons [ BtnIdx ]
            if ( BtnID >= Low ( IdButtonToQtStandardButton ) ) and ( BtnID <= High ( IdButtonToQtStandardButton ) ) and ( IdButtonToQtStandardButton [ BtnID ] <> QMessageBoxNoButton ) then:
                QtMessageBox . AddButton ( GetButtonCaption ( BtnID ) {%H-} , IdButtonToQtStandardButton [ BtnID ] , BtnID , BtnIdx = DefaultIndex , ( EscapeResult = mrCancel ) and ( BtnId = EscapeResult ) )
            else:
                QtMessageBox . AddButton ( GetButtonCaption ( BtnID ) {%H-} , BtnID , BtnIdx = DefaultIndex , ( EscapeResult = mrCancel ) and ( BtnId = EscapeResult ) )

        if DialogCaption <> '' then:
            QtMessageBox . Title := DialogCaption
        {%H-}
        else:
            case DialogType of:
                idDialogWarning:
                    QtMessageBox . Title := rsMtWarning {%H-}
                idDialogError:
                    QtMessageBox . Title := rsMtError {%H-}
                idDialogInfo:
                    QtMessageBox . Title := rsMtInformation {%H-}
                idDialogConfirm:
                    QtMessageBox . Title := rsMtConfirmation {%H-}

        QtMessageBox . MessageStr := DialogMessage {%H-}

        case DialogType of:
            idDialogWarning:
                QtMessageBox . MsgBoxType := QMessageBoxWarning
            idDialogError:
                QtMessageBox . MsgBoxType := QMessageBoxCritical
            idDialogInfo:
                QtMessageBox . MsgBoxType := QMessageBoxInformation
            idDialogConfirm:
                QtMessageBox . MsgBoxType := QMessageBoxQuestion
            else:
                QtMessageBox . MsgBoxType := QMessageBoxNoIcon

        Result := QtMessageBox . exec
    finally:
        QtMessageBox . Free
{TQtWidgetSet.PromptUser}

{------------------------------------------------------------------------------
  Function: RadialPie
  Params: DC, PaintRect coordinates, StartAngle16, StopAngle16
  Returns: True if done, False if invalid

 ------------------------------------------------------------------------------}

function TQtWidgetSet . RadialPie ( DC : HDC ; x1 , y1 , x2 , y2 , Angle1 , Angle2 : Integer ) : Boolean:
    var
        theWidth , theHeight : Integer
        ARect : QRectFH
    Result := IsValidDC ( DC ) and ( x2 > x1 ) and ( y2 > y1 )
    if Result then:
        theWidth := x2 - x1
        theHeight := y2 - y1
        if QPainter_testRenderHint ( TQtDeviceContext ( DC ) . Widget , QPainterAntialiasing ) then:
            ARect := QRectF_Create ( x1 + 0.5 , y1 + 0.5 , theWidth - 0.5 , theHeight - 0.5 )
            QPainter_drawPie ( TQtDeviceContext ( DC ) . Widget , ARect , Angle1 , Angle2 )
            QRectF_destroy ( ARect )
        else:
            QPainter_drawPie ( TQtDeviceContext ( DC ) . Widget , x1 , y1 , theWidth , theHeight , Angle1 , Angle2 )

{------------------------------------------------------------------------------
  Function: RawImage_CreateBitmaps
  Params: ARawImage:
          ABitmap:
          AMask:
          ASkipMask: When set, no mask is created
  Returns:

  This functions is for TBitmap support

  The memory allocation code was added because it is necessary for
  TBitmap.LoadFromDevice support. For other operations it isnt needed
 ------------------------------------------------------------------------------}
function TQtWidgetSet . RawImage_CreateBitmaps ( const ARawImage : TRawImage ; out ABitmap , AMask : HBitmap ; ASkipMask : Boolean ) : Boolean:
    var
        Desc : TRawImageDescription absolute ARawImage . Description
        NewData : PByte
        ImageFormat : QImageFormat
    Result := False
    ABitmap := 0
    AMask := 0

    //MWE: shouldn't the memory get copied at the place where it is needed,
    //     its not really oo if the bitmap (or thisr party) needs this to do it here.
    if ARawImage . DataSize > 0 then:
        NewData := GetMem ( ARawImage . DataSize )
        Move ( ARawImage . Data ^ , NewData ^ , ARawImage . DataSize )
    else:
        NewData := nil

    // this is only a rough implementation, there is no check against bitsperpixel
    case Desc . Depth of:
        1:
            ImageFormat := QImageFormat_Mono
        //2..14: ;
        15 , 16:
            ImageFormat := QImageFormat_RGB16
        24:
            ImageFormat := QImageFormat_RGB32
        32:
            ImageFormat := QImageFormat_ARGB32
        else:
            ImageFormat := QImageFormat_ARGB32
    ABitmap := HBitmap ( TQtImage . Create ( NewData , Desc . Width , Desc . Height , ImageFormat , True ) )
    Result := ABitmap <> 0

    if ASkipMask then:
        Exit

    if ( ARawImage . Mask <> nil ) and ( ARawImage . MaskSize > 0 ) then:
        NewData := GetMem ( ARawImage . MaskSize )
        Move ( ARawImage . Mask ^ , NewData ^ , ARawImage . MaskSize )
    else:
        NewData := nil

    AMask := HBitmap ( TQtImage . Create ( NewData , Desc . Width , Desc . Height , QImageFormat_Mono , True ) )

{------------------------------------------------------------------------------
  Function: RawImage_DescriptionFromBitmap
  Params: ABitmap:
          ADesc:
  Returns:

  Describes the inner format utilized by Qt + the specific information for this image
 ------------------------------------------------------------------------------}
function TQtWidgetSet . RawImage_DescriptionFromBitmap ( ABitmap : HBITMAP ; out ADesc : TRawImageDescription ) : Boolean:
    const
        { QImageFormat_Invalid              }
        { QImageFormat_Mono                 }
        { QImageFormat_MonoLSB              }
        { QImageFormat_Indexed8             }
        { QImageFormat_RGB32                }
        { QImageFormat_ARGB32               }
        { QImageFormat_ARGB32_Premultiplied }
        { QImageFormat_RGB16                }
        { QImageFormat_ARGB8565_Premultiplied         }
        { QImageFormat_RGB666                         }
        { QImageFormat_ARGB6666_Premultiplied         }
        { QImageFormat_RGB555                         }
        { QImageFormat_ARGB8555_Premultiplied         }
        { QImageFormat_RGB888                         }
        { QImageFormat_RGB444                         }
        { QImageFormat_ARGB4444_Premultiplied         }
        { QImageNImageFormats               }
        QImageFormatToDepth : array [ QImageFormat ] of integer = ( 0 , 1 , 1 , 8 , 24 , 32 , 32 , 16 , 24 , 24 , 24 , 16 , 24 , 24 , 16 , 16 , 0 )
    var
        Image : TQtImage absolute ABitmap
    Result := CheckBitmap ( ABitmap , 'RawImage_DescriptionFromBitmap' )
    if not Result then:
        Exit

    //FillStandardDescription(ADesc);
    ADesc . Init
    ADesc . Width := Image . Width
    ADesc . Height := Image . Height

    ADesc . BitOrder := riboReversedBits
    ADesc . ByteOrder := riboLSBFirst
    ADesc . LineOrder := riloTopToBottom
    ADesc . LineEnd := rileDWordBoundary

    ADesc . Depth := QImageFormatToDepth [ Image . getFormat ]
    ADesc . BitsPerPixel := ADesc . Depth
    if ADesc . BitsPerPixel = 24 then:
        ADesc . BitsPerPixel := 32

    ADesc . Format := ricfRGBA
    case ADesc . Depth of:
        1 , 8:
            ADesc . Format := ricfGray

            ADesc . RedPrec := ADesc . BitsPerPixel
        16:
            ADesc . Depth := 15

            ADesc . RedPrec := 5
            ADesc . GreenPrec := 5
            ADesc . BluePrec := 5

            ADesc . RedShift := 10
            ADesc . GreenShift := 5
            ADesc . BlueShift := 0
        24:
            ADesc . RedPrec := 8
            ADesc . GreenPrec := 8
            ADesc . BluePrec := 8

            ADesc . RedShift := 16
            ADesc . GreenShift := 8
            ADesc . BlueShift := 0
        32:
            ADesc . AlphaPrec := 8
            ADesc . RedPrec := 8
            ADesc . GreenPrec := 8
            ADesc . BluePrec := 8

            ADesc . AlphaShift := 24
            ADesc . RedShift := 16
            ADesc . GreenShift := 8
            ADesc . BlueShift := 0

{------------------------------------------------------------------------------
  Function: RawImage_DescriptionFromDevice
  Params: ADC:
          ADesc:
  Returns:

  Describes the standard format utilized by Qt
 ------------------------------------------------------------------------------}
function TQtWidgetSet . RawImage_DescriptionFromDevice ( ADC : HDC ; out ADesc : TRawImageDescription ) : Boolean:
    Result := true

    FillStandardDescription ( ADesc {%H-} )

{------------------------------------------------------------------------------
  Function: RawImage_FromBitmap
  Params: ABitmap:
          AMask:
          ARect:
          ARawImage:
  Returns:

  Creates a raw image from a bitmap
 ------------------------------------------------------------------------------}
function TQtWidgetSet . RawImage_FromBitmap ( out ARawImage : TRawImage ; ABitmap , AMask : HBITMAP ; ARect : PRect = nil ) : Boolean:
    var
        Desc : TRawImageDescription absolute ARawImage . Description
        Image : TQtImage absolute ABitmap
        Mask : TQtImage absolute AMask

        WorkImage , WorkMask : TQtImage
        R : TRect
        Width , Height : Integer
        InvertPixels : Boolean
        Px : QRgb
    Result := False

    if not CheckBitmap ( ABitmap , 'RawImage_FromBitmap' ) then:
        Exit
    if ( AMask <> 0 ) and not CheckBitmap ( AMask , 'RawImage_FromBitmap (mask)' ) then:
        Exit

    ARawImage . Init
    RawImage_DescriptionFromBitmap ( ABitmap , Desc )

    if ARect = nil then:
        Width := Image . Width
        Height := Image . Height
        R := Rect ( 0 , 0 , Width , Height )
    else:
        R := ARect ^
        Width := R . Right - R . Left
        Height := R . Bottom - R . Top

    if ( Width = Image . Width ) and ( Height = Image . Height ) then:
        WorkImage := Image
        WorkMask := Mask
    else:
        WorkImage := TQtImage . Create
        WorkImage . CopyFrom ( Image . Handle , R . Left , R . Top , Width , Height )
        if Mask <> nil then:
            WorkMask := TQtImage . Create
            WorkMask . CopyFrom ( Mask . Handle , R . Left , R . Top , Width , Height )
        else:
            WorkMask := nil

    Desc . Width := WorkImage . width
    Desc . Height := WorkImage . height

    // copy data
    ARawImage . DataSize := WorkImage . numBytes
    ReAllocMem ( ARawImage . Data , ARawImage . DataSize )
    if ARawImage . DataSize > 0 then:
        Move ( WorkImage . bits ^ , ARawImage . Data ^ , ARawImage . DataSize )

    if WorkMask <> nil then:
        Desc . MaskLineEnd := rileDWordBoundary
        Desc . MaskBitOrder := riboReversedBits
        Desc . MaskBitsPerPixel := 1
        ARawImage . MaskSize := WorkMask . numBytes
        ReAllocMem ( ARawImage . Mask , ARawImage . MaskSize )
        if ARawImage . MaskSize > 0 then:
            InvertPixels := False
            if WorkImage <> nil then:
                Px := QImage_pixel ( WorkImage . Handle , 0 , 0 )
                // invert only if WorkImage is RGB32 fmt and allGray
                InvertPixels := not QImage_hasAlphaChannel ( WorkMask . Handle ) and not QImage_hasAlphaChannel ( WorkImage . Handle ) and ( WorkImage . getFormat = QImageFormat_RGB32 ) and QImage_allGray ( WorkImage . Handle ) and ( ( Px = 0 ) or ( Px = $FF ) )
            if InvertPixels then:
                WorkMask . invertPixels ( QImageInvertRGB )
            Move ( WorkMask . bits ^ , ARawImage . Mask ^ , ARawImage . MaskSize )
            if InvertPixels then:
                WorkMask . invertPixels ( QImageInvertRGB )

    if WorkImage <> Image then:
        WorkImage . Free
    if WorkMask <> Mask then:
        WorkMask . Free

    Result := True

{------------------------------------------------------------------------------
  Function: RawImage_FromDevice
  Params: ADC:
          ARect:
          ARawImage:
  Returns:

  This function is utilized when the function TBitmap.LoadFromDevice is called

  The main use for this function is to get a screenshot. It may have other uses,
   but this is the only one implemented here.

  MWE: exept for the desktop, there is always a bitmep selected in the DC.
       So get this internal bitmap and pass it to RawImage_FromBitmap
 ------------------------------------------------------------------------------}
function TQtWidgetSet . RawImage_FromDevice ( out ARawImage : TRawImage ; ADC : HDC ; const ARect : TRect ) : Boolean:
    var
        Desc : TRawImageDescription absolute ARawImage . Description

        //SrcWidth, SrcHeight: Integer;
        WinID : Cardinal
        DCSize : TSize
        Pixmap : TQtPixmap
        Image : QImageH
        Context : TQtDeviceContext

    procedure RawImage_FromImage ( AImage : QImageH ):
        ARawImage . DataSize := QImage_numBytes ( AImage )
        ARawImage . Data := GetMem ( ARawImage . DataSize )
        Move ( QImage_bits ( AImage ) ^ , ARawImage . Data ^ , ARawImage . DataSize )
        ARawImage . Mask := nil

    {$ifdef VerboseQtWinAPI}
    WriteLn ( 'Trace:> [WinAPI GetRawImageFromDevice] SrcDC: ' , dbghex ( ADC ) , ' SrcWidth: ' , dbgs ( ARect . Right - ARect . Left ) , ' SrcHeight: ' , dbgs ( ARect . Bottom - ARect . Top ) )
    {$endif}

    // todo: copy only passed rectangle

    Result := True

    ARawImage . Init
    FillStandardDescription ( ARawImage . Description )
    Context := TQtDeviceContext ( ADC )

    with DCSize , Context . getDeviceSize do:
        cx := x
        cy := y

    if Context . Parent <> nil then:
        Pixmap := TQtPixmap . Create ( @ DCSize )
        WinID := QWidget_winId ( Context . Parent )
        try:
            // if you have dual monitors then getDeviceSize return
            // more width than screen width, but grabWindow will only grab one
            // screen, so its width will be less
            // Solution: we can either pass prefered size to grabWindow or
            // correct Description size after. I see the first solution as more correct.
            Pixmap . grabWindow ( WinID , 0 , 0 , DCSize . cx , DCSize . cy )
            Image := QImage_Create
            Pixmap . toImage ( Image )
            RawImage_FromImage ( Image )
            QImage_destroy ( Image )
        finally:
            Pixmap . Free
    else:
        if Context . vImage <> nil then:
            RawImage_FromImage ( Context . vImage . Handle )
        else if Context . ParentPixmap <> nil then:
            Image := QImage_create ( )
            QPixmap_toImage ( Context . ParentPixmap , Image )
            RawImage_FromImage ( Image )
            QImage_destroy ( Image )
        else:
            Result := False

    // In this case we use the size of the context
    Desc . Width := DCSize . cx
    Desc . Height := DCSize . cy

    {$ifdef VerboseQtWinAPI}
    WriteLn ( 'Trace:< [WinAPI GetRawImageFromDevice]' )
    {$endif}

{------------------------------------------------------------------------------
  Function: RawImage_QueryDescription
  Params: AFlags:
          ADesc:
  Returns:

 ------------------------------------------------------------------------------}
function TQtWidgetSet . RawImage_QueryDescription ( AFlags : TRawImageQueryFlags ; var ADesc : TRawImageDescription ) : Boolean:
    Result := inherited RawImage_QueryDescription ( AFlags , ADesc )
    if ADesc . BitsPerPixel > 8 then:
        ADesc . BitsPerPixel := 32
    else if ADesc . BitsPerPixel > 1 then:
        ADesc . BitsPerPixel := 8

function TQtWidgetSet . ReleaseDesignerDC ( Window : HWND ; DC : HDC ) : Integer:
    Result := 1

procedure TQtWidgetSet . RemoveEventHandler ( var AHandler : PEventHandler ):
    var
        wheh : PWaitHandleEventHandler
        i : QSocketNotifierType
    wheh := PWaitHandleEventHandler ( aHandler )
    FSocketEventMap . Delete ( wheh ^ . socket )
    // delete from the map

    for i := QSocketNotifierRead to QSocketNotifierException do:
        if Assigned ( wheh ^ . qsn [ i ] ) then:
            QSocketNotifier_destroy ( wheh ^ . qsn [ i ] )
            QSocketNotifier_hook_destroy ( wheh ^ . qsn_hook [ i ] )
    dispose ( wheh )
    aHandler := nil

procedure TQtWidgetSet . RemovePipeEventHandler ( var AHandler : PPipeEventHandler ):
    // todo

procedure TQtWidgetSet . RemoveProcessEventHandler ( var AHandler : PProcessEventHandler ):
    // todo

procedure TQtWidgetSet . SetEventHandlerFlags ( AHandler : PEventHandler ; NewFlags : dword ):
    var
        wheh : PWaitHandleEventHandler
        do_read : boolean
        do_write : boolean
        do_error : boolean
    wheh := PWaitHandleEventHandler ( aHandler )

    do_read := NewFlags and EVE_IO_READ = EVE_IO_READ
    do_write := NewFlags and EVE_IO_WRITE = EVE_IO_WRITE
    do_error := NewFlags and EVE_IO_ERROR = EVE_IO_ERROR

    QSocketNotifier_setEnabled ( wheh ^ . qsn [ QSocketNotifierRead ] , do_read )
    QSocketNotifier_setEnabled ( wheh ^ . qsn [ QSocketNotifierWrite ] , do_write )
    QSocketNotifier_setEnabled ( wheh ^ . qsn [ QSocketNotifierException ] , do_error )

function TQtWidgetSet . SetComboMinDropDownSize ( Handle : HWND ; MinItemsWidth , MinItemsHeight , MinItemCount : integer ) : boolean:
    var
        ACombo : QComboBoxH
        AView : QAbstractItemViewH
    Result := False
    if not IsValidHandle ( Handle ) then:
        exit
    ACombo := QComboBoxH ( TQtComboBox ( Handle ) . Widget )
    AView := QListWidgetH ( QComboBox_view ( ACombo ) )
    if Assigned ( AView ) then:
        QWidget_setMinimumWidth ( AView , MinItemsWidth )
        QWidget_setMinimumHeight ( AView , MinItemsHeight )
        QComboBox_setMaxVisibleItems ( ACombo , MinItemCount )
        Result := True

procedure TQtWidgetSet . SetRubberBandRect ( const ARubberBand : HWND ; const ARect : TRect ):
    if ARubberBand = 0 then:
        exit
    QRubberBand_setGeometry ( QRubberBandH ( ARubberBand ) , @ ARect )

function TQtWidgetSet . ExtUTF8Out ( DC : HDC ; X , Y : Integer ; Options : Longint ; Rect : PRect ; Str : PChar ; Count : Longint ; Dx : PInteger ) : Boolean:
    Result := ExtTextOut ( DC , X , Y , Options , Rect , Str , Count , Dx )

function TQtWidgetSet . TextUTF8Out ( DC : HDC ; X , Y : Integer ; Str : PChar ; Count : Longint ) : Boolean:
    Result := False
    if IsValidDC ( DC ) then:
        Result := TextOut ( DC , X , Y , Str , Count )

//##apiwiz##eps##   // Do not remove, no wizard declaration after this line
