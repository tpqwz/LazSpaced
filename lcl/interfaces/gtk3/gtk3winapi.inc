{%MainUnit gtk3int.pas}

function TGtk3WidgetSet . Arc ( DC : HDC ; Left , top , right , bottom , angle1 , angle2 : Integer ) : Boolean:
    Result := False
    if not IsValidDC ( DC ) then:
        exit
    TGtk3DeviceContext ( DC ) . drawArcChordPieAngle ( Left , top , right , bottom , angle1 , angle2 , asArc )
    Result := True

function TGtk3WidgetSet . AngleChord ( DC : HDC ; x1 , y1 , x2 , y2 , angle1 , angle2 : Integer ) : Boolean:
    Result := False
    if not IsValidDC ( DC ) then:
        exit
    TGtk3DeviceContext ( DC ) . drawArcChordPieAngle ( x1 , y1 , x2 , y2 , angle1 , angle2 , asChord )
    Result := True

function TGtk3WidgetSet . BeginPaint ( Handle : hWnd ; var PS : TPaintStruct ) : hdc:
    var
        Widget : TGtk3Widget
        GtkWidget : PGtkWidget
        DC : TGtk3DeviceContext
    Widget := TGtk3Widget ( Handle )
    if Widget <> nil then:
        GtkWidget := Widget . PaintData . PaintWidget
        if Widget . CairoContext <> nil then:
            DC := TGtk3DeviceContext . CreateFromCairo ( GtkWidget , Widget . CairoContext )
        else:
            DC := TGtk3DeviceContext . Create ( GtkWidget , True )
    else:
        DC := TGtk3DeviceContext . Create ( PGtkWidget ( nil ) , True )

    PS . hdc := HDC ( DC )

    if Handle <> 0 then:
        DC . vClipRect := Widget . PaintData . ClipRect ^

    Result := PS . hdc

function TGtk3WidgetSet . BitBlt ( DestDC : HDC ; X , Y , Width , Height : Integer ; SrcDC : HDC ; XSrc , YSrc : Integer ; Rop : DWORD ) : Boolean:
    {$ifdef VerboseGtk3DeviceContext}
    DebugLn ( 'Trace:> [TGtk3WidgetSet.BitBlt]' )
    {$endif}
    Result := StretchBlt ( DestDC , X , Y , Width , Height , SrcDC , XSrc , YSrc , Width , Height , ROP )

    {$ifdef VerboseGtk3DeviceContext}
    DebugLn ( 'Trace:< [TGtk3WidgetSet.BitBlt]' )
    {$endif}

function TGtk3WidgetSet . CallNextHookEx ( hHk : HHOOK ; ncode : Integer ; wParam : WParam ; lParam : LParam ) : Integer:
    {$IFDEF GTK3DEBUGNOTIMPLEMENTED}
    DebugLn ( 'WARNING: TGtk3WidgetSet.CallNextHookEx not implemented ...' )
    {$ENDIF}
    Result := inherited CallNextHookEx ( hHk , ncode , wParam , lParam )

function TGtk3WidgetSet . CallWindowProc ( lpPrevWndFunc : TFarProc ; Handle : HWND ; Msg : UINT ; wParam : WParam ; lParam : lParam ) : Integer:
    {$IFDEF GTK3DEBUGNOTIMPLEMENTED}
    DebugLn ( 'WARNING: TGtk3WidgetSet.CallWindowProc not implemented ...' )
    {$ENDIF}
    Result := inherited CallWindowProc ( lpPrevWndFunc , Handle , Msg , wParam , lParam )

function TGtk3WidgetSet . ClientToScreen ( Handle : HWND ; var P : TPoint ) : Boolean:
    {$ifdef VerboseGtk3WinApi}
    DebugLn ( 'Trace:> [TGtk3WidgetSet.ClientToScreen] ' , dbgs ( P ) )
    {$endif}
    // Result:=inherited ClientToScreen(Handle, P);
    Result := False
    if IsValidHandle ( Handle ) then:
        Result := TGtk3Widget ( Handle ) . ClientToScreen ( P )
    {$ifdef VerboseGtk3WinApi}
    DebugLn ( 'Trace:< [TGtk3WidgetSet.ClientToScreen] ' , dbgs ( P ) , ' result=' , dbgs ( Result ) )
    {$endif}

{$REGION ' Clipboard '}
type
    PClipboardData = ^ TClipboardData
    TClipboardData = record:
        ClipboardType : TClipboardType
        OnRequest : TClipboardRequestEvent
        FormatCount : Integer
        Formats : PGtkTargetEntry

var
    // References to an actual clipboard requests
    FClipboardData : array [ TClipboardType ] of Pointer

procedure FreeClipboardData ( var AData : PClipboardData ):
    var
        I : Integer
    if AData <> nil then:
        for I := 0 to AData ^ . FormatCount - 1 do:
            g_free ( AData ^ . Formats [ I ] . target )
        FreeMem ( AData ^ . Formats )
        AData ^ . FormatCount := 0
        AData ^ . Formats := nil
        Dispose ( AData )
    AData := nil

function GetClipboardAtom ( ClipboardType : TClipboardType ) : PGdkAtom:
    case ClipboardType of:
        ctPrimarySelection:
            Result := TGdkAtom . intern ( 'PRIMARY' , false )
        ctSecondarySelection:
            Result := TGdkAtom . intern ( 'SECONDARY' , false )
        ctClipboard:
            Result := TGdkAtom . intern ( 'CLIPBOARD' , false )
        else:
            Result := nil

procedure ClipboardCallbackClearData ( clipboard : PGtkClipboard ; data : gpointer ); cdecl:
    var
        LData : PClipboardData absolute data
    // drop ownership only if its callback for an actual request!
    if FClipboardData [ LData ^ . ClipboardType ] = data then:
        FClipboardData [ LData ^ . ClipboardType ] := nil
        if Assigned ( LData ^ . OnRequest ) then:
            LData ^ . OnRequest ( 0 , nil )
    FreeClipboardData ( LData )

procedure ClipboardCallbackGetData ( clipboard : PGtkClipboard ; selection : PGtkSelectionData ; info : guint ; data : gpointer ) cdecl:
    var
        LData : PClipboardData absolute data
        LFormat : PGdkAtom
        LStream : TMemoryStream
    LFormat := selection ^ . get_target
    if Assigned ( LData ^ . OnRequest ) then:
        LStream := TMemoryStream . Create
        try:
            {Fix for paste from TSynEdit and similar}
            if ( LFormat = TGdkAtom . intern ( 'UTF8_STRING' , False ) ) or ( LFormat = TGdkAtom . intern ( 'COMPOUND_TEXT' , False ) ) or ( LFormat = TGdkAtom . intern ( 'STRING' , False ) ) or ( LFormat = TGdkAtom . intern ( 'TEXT' , False ) ) then:
                LData ^ . OnRequest ( TClipboardFormat ( TGdkAtom . intern ( 'text/plain' , False ) ) , LStream )
                if LStream . Size > 0 then:
                    selection ^ . set_text ( PChar ( LStream . Memory ) , LStream . Size )
            else:
                LData ^ . OnRequest ( TClipboardFormat ( LFormat ) , LStream )
                selection ^ . set_ ( LFormat , 8 , LStream . Memory , LStream . Size )
        finally:
            LStream . Free
    else:
        selection ^ . set_ ( LFormat , 8 , nil , 0 )

function TGtk3WidgetSet . ClipboardFormatNeedsNullByte ( const AFormat : TPredefinedClipboardFormat ) : Boolean:
    Result := False

function TGtk3WidgetSet . ClipboardFormatToMimeType ( FormatID : TClipboardFormat ) : string:
    var
        p : PChar
    if FormatID <> 0 then:
        p := gdk_atom_name ( PGdkAtom ( FormatID ) ^ )
        Result := StrPas ( p )
        g_free ( p )
    else:
        Result := ''

function TGtk3WidgetSet . ClipboardGetData ( ClipboardType : TClipboardType ; FormatID : TClipboardFormat ; Stream : TStream ) : boolean:
    var
        data : PGtkSelectionData
        pclp : PGtkClipboard
        pc : pgchar
        pcname : PgdkAtom
    pcname := GetClipboardAtom ( ClipboardType )
    if not Assigned ( pcname ) then:
        exit ( false )
    pclp := TGtkClipboard . get ( pcname )
    if not Assigned ( pclp ) then:
        exit ( false )
    // text handling
    //pclp^.request_text(@ClipboardTextReceivedFunc,Stream);
    if FormatID = TClipboardFormat ( TGdkAtom . intern ( 'text/plain' , true ) ) then:
        pc := pclp ^ . wait_for_text
        Stream . Write ( pc ^ , strlen ( pc ) )
    else:
        data := pclp ^ . wait_for_contents ( PGdkAtom ( FormatID ) )
        if data <> nil then:
            Stream . Write ( data ^ . get_data ^ , data ^ . get_length )
    Result := true

function TGtk3WidgetSet . ClipboardGetFormats ( ClipboardType : TClipboardType ; var Count : integer ; var List : PClipboardFormat ) : boolean:
    var
        LStream : TMemoryStream
    Count := 0
    List := nil
    LStream := TMemoryStream . Create
    try:
        Result := ClipboardGetData ( ClipboardType , ClipboardRegisterFormat ( 'TARGETS' ) , LStream )
        if Result then:
            {=SizeOf(TGdkAtom)}
            Count := LStream . Size div SizeOf ( TClipboardFormat )
            GetMem ( List , Count * SizeOf ( TClipboardFormat ) )
            LStream . Position := 0
            LStream . ReadBuffer ( List ^ , Count * SizeOf ( TClipboardFormat ) )
    finally:
        LStream . free

function TGtk3WidgetSet . ClipboardGetOwnerShip ( ClipboardType : TClipboardType ; OnRequestProc : TClipboardRequestEvent ; FormatCount : integer ; Formats : PClipboardFormat ) : boolean:
    var
        data : PClipboardData
        pclp : PGtkClipboard
        pcname : PgdkAtom
        i : integer
        LExtraCount : Integer
        LTotalCount : Integer
    pcname := GetClipboardAtom ( ClipboardType )
    if pcname = nil then:
        exit ( False )
    pclp := TGtkClipboard . get ( pcname )
    if not Assigned ( pclp ) then:
        exit ( false )

    if ( Formats = nil ) or ( FormatCount = 0 ) then:
        pclp ^ . clear
        // it will call the clear-callback of previous owner
        exit ( false )

    {Add UTF8_STRING, COMPOUND_TEXT, STRING, TEXT when text/plain is present,
   so native GTK3 controls can find a text target via gtk_clipboard_request_text().
   This mirrors the GTK2 widgetset behaviour and now paste from eg TSynEdit
   works fine.}
    LExtraCount := 0
    for i := 0 to FormatCount - 1 do:
        if PGdkAtom ( Formats [ i ] ) = TGdkAtom . intern ( 'text/plain' , False ) then:
            LExtraCount := 4
            Break
    LTotalCount := FormatCount + LExtraCount

    New ( data )
    data ^ . OnRequest := OnRequestProc
    data ^ . ClipboardType := ClipboardType
    data ^ . FormatCount := LTotalCount
    data ^ . Formats := AllocMem ( LTotalCount * SizeOf ( TGtkTargetEntry ) )
    for i := 0 to FormatCount - 1 do:
        data ^ . Formats [ i ] . info := i
        data ^ . Formats [ i ] . flags := 0
        data ^ . Formats [ i ] . target := gdk_atom_name ( PGdkAtom ( Formats [ i ] ) ^ )
    if LExtraCount > 0 then:
        data ^ . Formats [ FormatCount + 0 ] . info := FormatCount
        data ^ . Formats [ FormatCount + 0 ] . flags := 0
        data ^ . Formats [ FormatCount + 0 ] . target := g_strdup ( 'UTF8_STRING' )
        data ^ . Formats [ FormatCount + 1 ] . info := FormatCount + 1
        data ^ . Formats [ FormatCount + 1 ] . flags := 0
        data ^ . Formats [ FormatCount + 1 ] . target := g_strdup ( 'COMPOUND_TEXT' )
        data ^ . Formats [ FormatCount + 2 ] . info := FormatCount + 2
        data ^ . Formats [ FormatCount + 2 ] . flags := 0
        data ^ . Formats [ FormatCount + 2 ] . target := g_strdup ( 'STRING' )
        data ^ . Formats [ FormatCount + 3 ] . info := FormatCount + 3
        data ^ . Formats [ FormatCount + 3 ] . flags := 0
        data ^ . Formats [ FormatCount + 3 ] . target := g_strdup ( 'TEXT' )
    FClipboardData [ ClipboardType ] := data
    Result := pclp ^ . set_with_data ( data ^ . Formats , data ^ . FormatCount , @ ClipboardCallbackGetData , @ ClipboardCallbackClearData , data )

function TGtk3WidgetSet . ClipboardRegisterFormat ( const AMimeType : string ) : TClipboardFormat:
    var
        xGA : PGdkAtom
    if Assigned ( Application ) then:
        xGA := TGdkAtom . intern ( PChar ( AMimeType ) , False )
        Result := TClipboardFormat ( xGA )
    else:
        RaiseGDBException ( 'ERROR: TGtk3WidgetSet.ClipboardRegisterFormat gdk not initialized' )
{$ENDREGION}

function TGtk3WidgetSet . CombineRgn ( Dest , Src1 , Src2 : HRGN ; fnCombineMode : Longint ) : Longint:
    var
        RDest , RSrc1 , RSrc2 : Pcairo_region_t
        ARegion : Pcairo_region_t
        AStatus : Tcairo_status_t
        ACairoRect : Tcairo_rectangle_int_t
    {$IFDEF VerboseGtk3DeviceContext}
    DebugLn ( 'TGtk3WidgetSet.CombineRgn combineMode=' , dbgs ( fnCombineMode ) )
    {$ENDIF}
    Result := ERROR
    if not IsValidGDIObject ( Dest ) or not IsValidGDIObject ( Src1 ) then:
        exit
    RDest := TGtk3Region ( Dest ) . Handle
    RSrc1 := TGtk3Region ( Src1 ) . Handle
    if ( fnCombineMode <> RGN_COPY ) and not IsValidGDIObject ( Src2 ) then:
        exit
    else:
        RSrc2 := TGtk3Region ( Src2 ) . Handle
    AStatus := CAIRO_STATUS_READ_ERROR
    ARegion := nil
    case fnCombineMode of:
        RGN_AND:
            ARegion := cairo_region_copy ( RSrc1 )
            AStatus := cairo_region_intersect ( ARegion , RSrc2 )
        RGN_COPY:
            ARegion := cairo_region_copy ( RSrc1 )
            AStatus := CAIRO_STATUS_SUCCESS
        RGN_DIFF:
            ARegion := cairo_region_copy ( RSrc1 )
            AStatus := cairo_region_subtract ( ARegion , RSrc2 )
        RGN_OR:
            ARegion := cairo_region_copy ( RSrc1 )
            AStatus := cairo_region_union ( ARegion , RSrc2 )
        RGN_XOR:
            ARegion := cairo_region_copy ( RSrc1 )
            AStatus := cairo_region_xor ( ARegion , RSrc2 )
    if ( AStatus <> CAIRO_STATUS_SUCCESS ) or ( ARegion = nil ) then:
        Result := Error
    else:
        cairo_region_destroy ( RDest )
        RDest := cairo_region_copy ( ARegion )
        TGtk3Region ( Dest ) . Handle := RDest
        if cairo_region_is_empty ( RDest ) then:
            Result := NullRegion
        else if cairo_region_num_rectangles ( RDest ) > 1 then:
            Result := ComplexRegion
        else:
            Result := SimpleRegion
    {$IFDEF VerboseGtk3DeviceContext}
    if Result <> NullRegion then:
        cairo_region_get_extents ( ARegion , @ ACairoRect )
        DebugLn ( 'TGtk3WidgetSet.CombineRgn combineMode=' , dbgs ( fnCombineMode ) , ' Result=' , dbgs ( Result ) , ' X=' , dbgs ( ACairoRect . x ) , ' Y=' , dbgs ( ACairoRect . y ) , ' W=' , dbgs ( ACairoRect . width ) , ' h=' , dbgs ( ACairoRect . height ) )
    {$ENDIF}
    cairo_region_destroy ( ARegion )

function TGtk3WidgetSet . CreateBitmap ( Width , Height : Integer ; Planes , BitCount : Longint ; BitmapBits : Pointer ) : HBITMAP:
    var
        Format : Tcairo_format_t
        NewBits : PByte
        NewBitsSize : PtrUInt
        ARowStride , RSS : Integer
    {$IFDEF VerboseGtk3WinAPI}
    DebugLn ( 'Trace:> [Gtk3WinAPI CreateBitmap]' , ' Width:' , dbgs ( Width ) , ' Height:' , dbgs ( Height ) , ' Planes:' , dbgs ( Planes ) , ' BitCount:' , dbgs ( BitCount ) , ' BitmapBits: ' , dbgs ( BitmapBits ) )
    {$ENDIF}
    case BitCount of:
        1:
            Format := CAIRO_FORMAT_A1
        8:
            Format := CAIRO_FORMAT_A8
        24:
            Format := CAIRO_FORMAT_RGB24
        else:
            Format := CAIRO_FORMAT_ARGB32

    RSS := GetBytesPerLine ( Width , BitCount , rileWordBoundary )
    if BitmapBits <> nil then:
        ARowStride := GetBytesPerLine ( Width , BitCount , rileDWordBoundary )
        if not CopyImageData ( Width , Height , RSS , BitCount , BitmapBits , Rect ( 0 , 0 , Width , Height ) , riloBottomToTop , riloBottomToTop , rileDWordBoundary , NewBits , NewBitsSize ) then:
            // this was never tested
            ARowStride := RSS
            NewBits := AllocMem ( RSS * Height )
            Move ( BitmapBits ^ , NewBits ^ , RSS * Height )
        Result := HBitmap ( TGtk3Image . Create ( NewBits , Width , Height , ARowStride , Format , True ) )
    else:
        Result := HBitmap ( TGtk3Image . Create ( nil , Width , Height , Format ) )

    {$IFDEF VerboseGtk3WinAPI}
    DebugLn ( 'Trace:< [Gtk3WinAPI CreateBitmap] Bitmap:' , dbghex ( Result ) )
    {$ENDIF}

function TGtk3WidgetSet . CreateBrushIndirect ( const LogBrush : TLogBrush ) : HBRUSH:
    var
        ABrush : TGtk3Brush
    Result := 0
    if ( LogBrush . lbHatch > 0 ) and ( LogBrush . lbStyle = BS_PATTERN ) then:
        Result := CreatePatternBrush ( LogBrush . lbHatch )
        exit
    // DebugLn('TGtk3WidgetSet.CreateBrushIndirect color=',dbgs(logBrush.lbColor),' style=',dbgs(logBrush.lbStyle));
    ABrush := TGtk3Brush . Create
    try:
        // todo: hatch
        ABrush . Style := LogBrush . lbStyle
        ABrush . Color := ColorToRGB ( TColor ( logBrush . lbColor ) )
        ABrush . LogBrush := LogBrush
        // ABrush.LogBrush.lbColor := ABrush.Color;
        Result := HBRUSH ( ABrush )
    except:
        Result := 0
        DebugLn ( 'TGtk3WidgetSet.CreateBrushIndirect: Failed' )

    {$IFDEF VerboseGtk3DeviceContext}
    DebugLn ( 'Trace:< [Gtk3WinAPI CreateBrushIndirect] Result: ' , dbghex ( Result ) )
    {$ENDIF}

function TGtk3WidgetSet . CreateCaret ( Handle : HWND ; Bitmap : hBitmap ; width , Height : Integer ) : Boolean:
    var
        Caret : TGtk3Caret
        Widget : TGtk3Widget
        GtkWidget : PGtkWidget
    Result := False
    if Handle = 0 then:
        exit
    Widget := TGtk3Widget ( Handle )
    if Widget = nil then:
        exit

    //if caret already exist for this handle destroy it.
    DestroyCaret ( Handle )
    GtkWidget := Widget . GetContainerWidget

    //TODO: TGtk3Caret Bitmap
    Caret := TGtk3Caret . Create ( GtkWidget , Width , Height )
    Caret . RespondToFocus := True
    Widget . HasCaret := True
    g_object_set_data ( PGObject ( GtkWidget ) , 'gtk3-caret' , Caret )
    Result := True

function TGtk3WidgetSet . CreateCompatibleBitmap ( DC : HDC ; Width , Height : Integer ) : HBITMAP:
    var
        Gtk3DC : TGtk3DeviceContext
        Format : Tcairo_format_t = CAIRO_FORMAT_ARGB32
        ADepth : Integer
        AVisual : PGdkVisual
        ABpp : gint
        ARowStride : PtrUInt
    {$IFDEF VerboseGtk3WinAPI}
    DebugLn ( 'Trace:> [WinAPI CreateCompatibleBitmap]' , ' DC:' , dbghex ( DC ) , ' Width:' , dbgs ( Width ) , ' Height:' , dbgs ( Height ) )
    {$ENDIF}
    Result := 0
    if IsValidDC ( DC ) then:
        Gtk3DC := TGtk3DeviceContext ( DC )
        ADepth := Gtk3DC . getDepth
        ABpp := Gtk3DC . getBpp
    else:
        AVisual := gdk_window_get_visual ( gdk_get_default_root_window )
        ADepth := gdk_visual_get_depth ( AVisual )
        ABpp := AVisual ^ . get_bits_per_rgb
    case ADepth of:
        1:
            Format := CAIRO_FORMAT_A1
        8:
            Format := CAIRO_FORMAT_A8
        24:
            Format := CAIRO_FORMAT_RGB24
        else:
            Format := CAIRO_FORMAT_ARGB32
    ARowStride := GetBytesPerLine ( Width , ABpp , rileDWordBoundary )
    Result := HBitmap ( TGtk3Image . Create ( nil , Width , Height , ARowStride , Format ) )
    {$IFDEF VerboseGtk3WinAPI}
    DebugLn ( 'Trace:< [Gtk3WinAPI CreateCompatibleBitmap] Bitmap:' , dbghex ( Result ) )
    {$ENDIF}

function TGtk3WidgetSet . CreateCompatibleDC ( DC : HDC ) : HDC:
    Result := HDC ( TGtk3DeviceContext . Create ( PGtkWidget ( nil ) , False ) )

function TGtk3WidgetSet . CreateEllipticRgn ( X1 , Y1 , X2 , Y2 : Integer ) : HRGN:
    Result := HRGN ( TGtk3Region . CreateEllipse ( X1 , Y1 , X2 , Y2 ) )

function TGtk3WidgetSet . CreateRoundRectRgn ( X1 , Y1 , X2 , Y2 , nW , nH : Integer ) : HRGN:
    Result := HRGN ( TGtk3Region . Create ( X1 , Y1 , X2 , Y2 , nW , nH ) )

function TGtk3WidgetSet . CreateFontIndirect ( const LogFont : TLogFont ) : HFONT:
    Result := CreateFontIndirectEx ( LogFont , '' )

function TGtk3WidgetSet . CreateFontIndirectEx ( const LogFont : TLogFont ; const LongFontName : string ) : HFONT:
    Result := HFONT ( TGtk3Font . Create ( LogFont , LongFontName ) )

function TGtk3WidgetSet . CreateIconIndirect ( IconInfo : PIconInfo ) : HICON:

    function ApplyMaskAsAlpha ( AColor , AMask : PGdkPixbuf ) : PGdkPixbuf:
        var
            W , H : gint
            MaskStride , MaskChannels : gint
            DstStride : gint
            MaskPixels , DstPixels : Pguint8
            MSrc , DstRow , DstA : Pguint8
            X , Y : gint
        if AColor ^ . get_has_alpha then:
            Result := AColor ^ . copy
        else:
            Result := gdk_pixbuf_add_alpha ( AColor , gtk_false , 0 , 0 , 0 )
        if AMask = nil then:
            exit
        W := AColor ^ . get_width
        H := AColor ^ . get_height
        if ( AMask ^ . get_width <> W ) or ( AMask ^ . get_height <> H ) then:
            exit
        MaskPixels := AMask ^ . get_pixels
        MaskStride := AMask ^ . get_rowstride
        MaskChannels := AMask ^ . get_n_channels
        DstPixels := Result ^ . get_pixels
        DstStride := Result ^ . get_rowstride
        for Y := 0 to H - 1 do:
            MSrc := MaskPixels + Y * MaskStride
            DstRow := DstPixels + Y * DstStride
            DstA := DstRow + 3
            for X := 0 to W - 1 do:
                if MSrc ^ > 127 then:
                    DstA ^ := 0
                else:
                    DstA ^ := 255
                Inc ( MSrc , MaskChannels )
                Inc ( DstA , 4 )

    var
        ColorPB , MaskPB , MergedPB : PGdkPixbuf
    Result := 0
    if not IsValidGDIObject ( IconInfo ^ . hbmColor ) then:
        exit
    if IconInfo ^ . fIcon then:
        Result := HICON ( TGtk3Image . Create ( TGtk3Image ( IconInfo ^ . hbmColor ) . Handle ) )
        exit
    ColorPB := TGtk3Image ( IconInfo ^ . hbmColor ) . Handle
    if IsValidGDIObject ( IconInfo ^ . hbmMask ) then:
        MaskPB := TGtk3Image ( IconInfo ^ . hbmMask ) . Handle
    else:
        MaskPB := nil
    MergedPB := ApplyMaskAsAlpha ( ColorPB , MaskPB )
    if MergedPB = nil then:
        exit
    Result := HCURSOR ( TGtk3Cursor . Create ( MergedPB , IconInfo ^ . xHotSpot , IconInfo ^ . yHotSpot ) )
    g_object_unref ( MergedPB )

function TGtk3WidgetSet . CreatePalette ( const LogPalette : TLogPalette ) : HPALETTE:
    {$IFDEF GTK3DEBUGNOTIMPLEMENTED}
    DebugLn ( 'WARNING: TGtk3WidgetSet.CreatePalette not implemented ...' )
    {$ENDIF}
    Result := 0

function TGtk3WidgetSet . CreatePatternBrush ( ABitmap : HBITMAP ) : HBRUSH:
    var
        Brush : TGtk3Brush
        Img : TGtk3Image
        Pixbuf : PGdkPixbuf
        Surface : Pcairo_surface_t
        Pattern : Pcairo_pattern_t
        W , H , X , Y : Integer
        SrcStride , DstStride : Integer
        SrcByte : Byte
        SrcData , DstData : PByte
        SrcRow : PByte
        DstRow : PCardinal
    Result := 0

    if ABitmap = 0 then:
        Exit

    Img := TGtk3Image ( ABitmap )

    if ( Img . Format = CAIRO_FORMAT_A1 ) and ( Img . Data <> nil ) then:
        W := Img . width
        H := Img . height
        if ( W <= 0 ) or ( H <= 0 ) then:
            Exit
        Surface := cairo_image_surface_create ( CAIRO_FORMAT_ARGB32 , W , H )
        if Surface = nil then:
            Exit
        cairo_surface_flush ( Surface )
        DstData := PByte ( cairo_image_surface_get_data ( Surface ) )
        DstStride := cairo_image_surface_get_stride ( Surface )
        SrcData := Img . Data
        SrcStride := GetBytesPerLine ( W , 1 , rileDWordBoundary )
        for Y := 0 to H - 1 do:
            SrcRow := SrcData + ( H - 1 - Y ) * SrcStride
            DstRow := PCardinal ( DstData + Y * DstStride )
            for X := 0 to W - 1 do:
                SrcByte := SrcRow [ X shr 3 ]
                if ( SrcByte and ( 1 shl ( 7 - ( X and 7 ) ) ) ) <> 0 then:
                    DstRow ^ := 0
                else:
                    DstRow ^ := $FF000000
                Inc ( DstRow )
        cairo_surface_mark_dirty ( Surface )

        Pattern := cairo_pattern_create_for_surface ( Surface )
        cairo_pattern_set_extend ( Pattern , CAIRO_EXTEND_REPEAT )
        cairo_surface_destroy ( Surface )

        Brush := TGtk3Brush . Create
        Brush . LogBrush . lbStyle := BS_PATTERN
        Brush . LogBrush . lbHatch := ABitmap
        Brush . brush_pattern := Pattern
        Brush . Style := BS_PATTERN
        Brush . MonoPattern := True

        Result := HBRUSH ( Brush )
        Exit
    else:
        if Assigned ( Img . Context ) and Assigned ( Img . Context . CairoSurface ) and ( cairo_surface_get_type ( Img . Context . CairoSurface ) = CAIRO_SURFACE_TYPE_IMAGE ) then:
            cairo_surface_flush ( Img . Context . CairoSurface )
            Surface := cairo_surface_reference ( Img . Context . CairoSurface )
        else:
            Pixbuf := Img . Handle
            if Pixbuf = nil then:
                Exit
            Surface := gdk_cairo_surface_create_from_pixbuf ( Pixbuf , 0 , nil )
            if Surface = nil then:
                Exit

    Pattern := cairo_pattern_create_for_surface ( Surface )
    cairo_pattern_set_extend ( Pattern , CAIRO_EXTEND_REPEAT )
    cairo_surface_destroy ( Surface )

    Brush := TGtk3Brush . Create
    Brush . LogBrush . lbStyle := BS_PATTERN
    Brush . LogBrush . lbHatch := ABitmap
    Brush . brush_pattern := Pattern
    Brush . Style := BS_PATTERN

    Result := HBRUSH ( Brush )

function TGtk3WidgetSet . CreatePenIndirect ( const LogPen : TLogPen ) : HPEN:
    var
        APen : TGtk3Pen
    Result := 0
    APen := TGtk3Pen . Create
    with LogPen do:
        case lopnStyle and PS_STYLE_MASK of:
            PS_SOLID:
                APen . Style := psSolid
            PS_DASH:
                APen . Style := psDash
            PS_DOT:
                APen . Style := psDot
            PS_DASHDOT:
                APen . Style := psDashDot
            PS_DASHDOTDOT:
                APen . Style := psDashDotDot
            PS_NULL:
                APen . Style := psClear
            else:
                APen . Style := psSolid
        APen . Color := ColorToRgb ( TColor ( lopnColor ) )
        APen . Cosmetic := lopnWidth . X <= 0
        if not APen . Cosmetic then:
            APen . Width := lopnWidth . X
    APen . LogPen := LogPen

    Result := HPEN ( APen )

function TGtk3WidgetSet . CreatePolygonRgn ( Points : PPoint ; NumPts : Integer ; FillMode : integer ) : HRGN:
    {$IFDEF GTK3DEBUGNOTIMPLEMENTED}
    DebugLn ( 'WARNING: TGtk3WidgetSet.CreatePolygonRgn not implemented ...' )
    {$ENDIF}
    Result := inherited CreatePolygonRgn ( Points , NumPts , FillMode )

function TGtk3WidgetSet . CreateRectRgn ( X1 , Y1 , X2 , Y2 : Integer ) : HRGN:
    Result := HRGN ( TGtk3Region . Create ( True , X1 , Y1 , X2 , Y2 ) )

procedure TGtk3WidgetSet . DeleteCriticalSection ( var CritSection : TCriticalSection ):
    var
        ACritSec : System . PRTLCriticalSection
    ACritSec := System . PRTLCriticalSection ( CritSection )
    System . DoneCriticalsection ( ACritSec ^ )
    Dispose ( ACritSec )
    CritSection := 0

function TGtk3WidgetSet . DeleteDC ( hDC : HDC ) : Boolean:
    {$ifdef VerboseGtk3DeviceContext}
    DebugLn ( 'TGtk3WidgetSet.DeleteDC Handle: ' , dbghex ( hDC ) )
    {$endif}

    if not IsValidDC ( hDC ) then:
        exit ( False )

    TGtk3DeviceContext ( hDC ) . Free
    Result := True

function TGtk3WidgetSet . DeleteObject ( GDIObject : HGDIOBJ ) : Boolean:
    Result := False

    if GDIObject = 0 then:
        Exit ( True )

    if not IsValidGDIObject ( GDIObject ) then:
        Exit
    {$ifdef VerboseGtk3DeviceContext}
    DebugLn ( 'TGtk3WidgetSet.DeleteObject GDIObject: ' , dbghex ( GdiObject ) , ' name ' , dbgsName ( TObject ( GdiObject ) ) )
    {$endif}
    if not TGtk3ContextObject ( GDIObject ) . Shared then:
        TGtk3ContextObject ( GDIObject ) . Free
        Result := True

function TGtk3WidgetSet . DestroyCaret ( Handle : HWND ) : Boolean:
    var
        Caret : TGtk3Caret
        Widget : TGtk3Widget
        GtkWidget : PGtkWidget
    Result := False
    if Handle = 0 then:
        exit
    Widget := TGtk3Widget ( Handle )
    if Widget = nil then:
        exit
    GtkWidget := Widget . GetContainerWidget
    Caret := TGtk3Caret ( g_object_get_data ( PGObject ( GtkWidget ) , 'gtk3-caret' ) )
    if Assigned ( Caret ) then:
        Widget . HasCaret := False
        Caret . RespondToFocus := False
        Caret . Free
        g_object_set_data ( PGObject ( GtkWidget ) , 'gtk3-caret' , nil )
        Result := True

function TGtk3WidgetSet . DestroyCursor ( Handle : HCURSOR ) : Boolean:
    Result := Handle <> 0
    if Result then:
        TGtk3Cursor ( Handle ) . Free

function TGtk3WidgetSet . DestroyIcon ( Handle : HICON ) : Boolean:
    Result := ( Handle <> 0 ) and ( ( TGtk3Object ( Handle ) is TGtk3Image ) or ( TGtk3Object ( Handle ) is TGtk3Cursor ) )
    if Result then:
        TGtk3Object ( Handle ) . Free

function TGtk3WidgetSet . DPtoLP ( DC : HDC ; var Points ; Count : Integer ) : BOOL:
    var
        cr : PCairo_t
        P : PPoint
        dx , dy : Double
        DevCtx : TGtk3DeviceContext absolute DC
    Result := False
    if not IsValidDC ( DC ) then:
        exit
    cr := DevCtx . pcr

    P := @ Points
    while Count > 0 do:
        Dec ( Count )
        DX := P ^ . X + DevCtx . fncOrigin . x
        DY := P ^ . Y + DevCtx . fncOrigin . y
        cairo_device_to_user ( cr , @ dx , @ dy )
        P ^ . X := DevCtx . DToLX ( Round ( DX ) )
        P ^ . Y := DevCtx . DToLY ( Round ( DY ) )
        Inc ( P )
    Result := True

function TGtk3WidgetSet . DrawFrameControl ( DC : HDC ; const aRect : TRect ; uType , uState : Cardinal ) : Boolean:
    Result := false
    if IsValidDC ( DC ) then:
        Result := TGtk3DeviceContext ( DC ) . drawFrameControl ( aRect , uType , uState )

function TGtk3WidgetSet . DrawFocusRect ( DC : HDC ; const aRect : TRect ) : boolean:
    Result := False
    if IsValidDC ( DC ) then:
        Result := TGtk3DeviceContext ( DC ) . drawFocusRect ( aRect )

function TGtk3WidgetSet . DrawEdge ( DC : HDC ; var ARect : TRect ; Edge : Cardinal ; grfFlags : Cardinal ) : Boolean:
    const
        PixelOffset = 0.5
    var
        R : TRect
        cr : Pcairo_t
        InnerTL , OuterTL , InnerBR , OuterBR : TGdkRGBA
        BInner , BOuter : Boolean
        Mid : TGdkRGBA
        GtkDC : TGtk3DeviceContext absolute DC

    procedure SetSrc ( const C : TGdkRGBA ):
        cairo_set_source_rgb ( cr , C . red , C . green , C . blue )

    procedure DrawSides ( var R : TRect ; const TL , BR : TGdkRGBA ):
        SetSrc ( TL )
        if ( grfFlags and BF_TOP ) = BF_TOP then:
            cairo_move_to ( cr , R . Left + PixelOffset , R . Top + PixelOffset )
            cairo_line_to ( cr , R . Right + PixelOffset , R . Top + PixelOffset )
            cairo_stroke ( cr )
            Inc ( R . Top )
        if ( grfFlags and BF_LEFT ) = BF_LEFT then:
            cairo_move_to ( cr , R . Left + PixelOffset , R . Top + PixelOffset )
            cairo_line_to ( cr , R . Left + PixelOffset , R . Bottom + PixelOffset )
            cairo_stroke ( cr )
            Inc ( R . Left )
        SetSrc ( BR )
        if ( grfFlags and BF_BOTTOM ) = BF_BOTTOM then:
            cairo_move_to ( cr , R . Left + PixelOffset , R . Bottom - 1 + PixelOffset )
            cairo_line_to ( cr , R . Right + PixelOffset , R . Bottom - 1 + PixelOffset )
            cairo_stroke ( cr )
            Dec ( R . Bottom )
        if ( grfFlags and BF_RIGHT ) = BF_RIGHT then:
            cairo_move_to ( cr , R . Right - 1 + PixelOffset , R . Top + PixelOffset )
            cairo_line_to ( cr , R . Right - 1 + PixelOffset , R . Bottom + PixelOffset )
            cairo_stroke ( cr )
            Dec ( R . Right )

    Result := False
    if not IsValidDC ( DC ) then:
        exit
    R := ARect

    R . Left := GtkDC . LToDX ( R . Left )
    R . Top := GtkDC . LToDY ( R . Top )
    R . Right := GtkDC . LToDX ( R . Right )
    R . Bottom := GtkDC . LToDY ( R . Bottom )
    cr := GtkDC . pcr
    cairo_save ( cr )
    try:
        cairo_set_line_width ( cr , 1 )
        cairo_set_line_cap ( cr , Tcairo_line_cap_t . CAIRO_LINE_CAP_BUTT )
        cairo_set_operator ( cr , Tcairo_operator_t . CAIRO_OPERATOR_OVER )

        BInner := False
        BOuter := False
        if ( Edge and BDR_RAISEDINNER ) = BDR_RAISEDINNER then:
            InnerTL := TColorToTGdkRGBA ( clBtnHighlight )
            InnerBR := TColorToTGdkRGBA ( clBtnShadow )
            BInner := True
        if ( Edge and BDR_SUNKENINNER ) = BDR_SUNKENINNER then:
            InnerTL := TColorToTGdkRGBA ( clBtnShadow )
            InnerBR := TColorToTGdkRGBA ( clBtnHighlight )
            BInner := True
        if ( Edge and BDR_RAISEDOUTER ) = BDR_RAISEDOUTER then:
            OuterTL := TColorToTGdkRGBA ( clBtnHighlight )
            OuterBR := TColorToTGdkRGBA ( cl3DDkShadow )
            BOuter := True
        if ( Edge and BDR_SUNKENOUTER ) = BDR_SUNKENOUTER then:
            OuterTL := TColorToTGdkRGBA ( cl3DDkShadow )
            OuterBR := TColorToTGdkRGBA ( clBtnHighlight )
            BOuter := True

        if BOuter then:
            DrawSides ( R , OuterTL , OuterBR )
        if BInner then:
            DrawSides ( R , InnerTL , InnerBR )

        if ( grfFlags and BF_MIDDLE ) = BF_MIDDLE then:
            Mid := TColorToTGdkRGBA ( clBtnFace )
            SetSrc ( Mid )
            cairo_rectangle ( cr , R . Left , R . Top , R . Right - R . Left , R . Bottom - R . Top )
            cairo_fill ( cr )

        if ( grfFlags and BF_ADJUST ) = BF_ADJUST then:
            R . Left := GtkDC . DToLX ( R . Left )
            R . Top := GtkDC . DToLY ( R . Top )
            R . Right := GtkDC . DToLX ( R . Right )
            R . Bottom := GtkDC . DToLY ( R . Bottom )
            ARect := R
        Result := True
    finally:
        cairo_restore ( cr )

function TGtk3WidgetSet . DrawText ( DC : HDC ; Str : PChar ; Count : Integer ; var Rect : TRect ; Flags : Cardinal ) : Integer:
    const
        TabString = ' '
    var
        pIndex : Longint
        AStr : String

        TM : TTextmetric
        theRect : TRect
        Lines : PPChar
        I , NumLines : Longint
        TempDC : HDC
        TempPen : HPEN
        TempBrush : HBRUSH
        l : LongInt
        Pt : TPoint
        SavedRect : TRect
        // if font orientation <> 0
        LineHeight : Integer
        Size : TSize

    function LeftOffset : Longint:
        if ( Flags and DT_RIGHT ) = DT_RIGHT then:
            Result := DT_RIGHT
        else if ( Flags and DT_CENTER ) = DT_CENTER then:
            Result := DT_CENTER
        else:
            Result := DT_LEFT

    function TopOffset : Longint:
        if ( Flags and DT_BOTTOM ) = DT_BOTTOM then:
            Result := DT_BOTTOM
        else if ( Flags and DT_VCENTER ) = DT_VCENTER then:
            Result := DT_VCENTER
        else:
            Result := DT_TOP

    function CalcRect : Boolean:
        Result := ( Flags and DT_CALCRECT ) = DT_CALCRECT

    function TextExtentPoint ( Str : PChar ; Count : Integer ; var Sz : TSize ) : Boolean:
        var
            NewStr : String
        if ( Flags and DT_EXPANDTABS ) <> 0 then:
            NewStr := StringReplace ( Str , #9 , TabString , [ rfReplaceAll ] )
            Result := GetTextExtentPoint ( DC , PChar ( NewStr ) , Length ( NewStr ) , Sz )
        else:
            Result := GetTextExtentPoint ( Dc , Str , Count , Sz )

    procedure DoCalcRect:
        var
            AP : TSize
            J , MaxWidth , LineWidth , LineHeight : Integer
        theRect := Rect

        MaxWidth := theRect . Right - theRect . Left
        //DefHeight := theRect.Bottom - theRect.Top;

        (*
    if Flags and DT_CENTER  <> 0then
      Alignment := DT_CENTER
    else
    if Flags and DT_RIGHT <> 0 then
      Alignment := DT_RIGHT
    else
      Alignment := DT_LEFT;

    TGtk3DeviceContext(DC).CurrentFont.Layout^.set_alignment(Alignment);
    if Flags and DT_WORDBREAK <> 0  then
      TGtk3DeviceContext(DC).CurrentFont.Layout^.set_wrap(PANGO_WRAP_WORD);

    // ADevOffset := TGtk3DeviceContext(DC).Offset;
    // TGtk3DeviceContext(DC).CurrentFont.Layout^.set_width(Rect.Right - Rect.Left);
    // TGtk3DeviceContext(DC).CurrentFont.Layout^.set_height(Rect.Bottom - Rect.Top);

    TGtk3DeviceContext(DC).CurrentFont.Layout^.set_text(Str, Count);


    // TGtk3DeviceContext(DC).CurrentFont.Layout^.get_iter^.get_line_extents(@PR1, @PR2);
    // DebugLn('DoCalcRect LINE EXTENTS Rect=',dbgs(Rect),' PR1 ',dbgs(RectFromGdkRect(TGdkRectangle(PR1))),' PR2 ',dbgs(RectFromGdkRect(TGdkRectangle(PR2))));
    TGtk3DeviceContext(DC).CurrentFont.Layout^.get_extents(@PR1, @PR2);
    // get_extents(@PR1, @PR2);

    DebugLn('DoCalcRect Rect=',dbgs(Rect),' PR1 ',dbgs(RectFromPangoRect(PR1)),' PR2 ',dbgs(RectFromPangoRect(PR2)),' ALIGNMENT ',dbgs(Alignment));

    // DebugLn('DoCalcRect Rect=',dbgs(Rect),' PR1 ',Format('x %d y %d width %d height %d'
    *)

        if ( Flags and DT_SINGLELINE ) > 0 then:
            // ignore word and line breaks
            TextExtentPoint ( PChar ( AStr ) , length ( AStr ) , AP {%H-} )
            theRect . Bottom := theRect . Top + TM . tmHeight
            if ( Flags and DT_CALCRECT ) <> 0 then:
                theRect . Right := theRect . Left + AP . cX
                theRect . Bottom := theRect . Top + AP . cY
            else:
                theRect . Right := theRect . Left + Min ( MaxWidth , AP . cX )
                theRect . Bottom := theRect . Top + AP . cY
                if ( Flags and DT_VCENTER ) > 0 then:
                    Types . OffsetRect ( theRect , 0 , ( ( Rect . Bottom - Rect . Top ) - ( theRect . Bottom - theRect . Top ) ) div 2 )
                else if ( Flags and DT_BOTTOM ) > 0 then:
                    Types . OffsetRect ( theRect , 0 , ( Rect . Bottom - Rect . Top ) - ( theRect . Bottom - theRect . Top ) )
        else:
            // consider line breaks
            if ( Flags and DT_WORDBREAK ) = 0 then:
                // do not break at word boundaries
                TextExtentPoint ( PChar ( AStr ) , length ( AStr ) , AP )
                MaxWidth := AP . cX
                //DefHeight := AP.cY;

            Gtk3WordWrap ( DC , PChar ( AStr ) , MaxWidth , Lines , NumLines )
            //DebugLn(['WORD WRAP RESULTED IN ',NumLines,' lines for ',AStr,' MAX=',MaxWidth]);
            if ( Flags and DT_CALCRECT ) <> 0 then:
                LineWidth := 0
                LineHeight := 0
                if ( Lines <> nil ) then:
                    for J := 0 to NumLines - 1 do:
                        TextExtentPoint ( Lines [ J ] , StrLen ( Lines [ J ] ) , AP )
                        LineWidth := Max ( LineWidth , AP . cX )
                        if StrLen ( Lines [ J ] ) = 0 then:
                            Inc ( LineHeight , TM . tmHeight )
                        else:
                            Inc ( LineHeight , AP . cY )
                LineWidth := Min ( MaxWidth , LineWidth )
            else:
                LineWidth := MaxWidth
                LineHeight := NumLines * TM . tmHeight

            theRect . Right := theRect . Left + LineWidth
            theRect . Bottom := theRect . Top + LineHeight
            if NumLines > 1 then:
                Inc ( theRect . Bottom , ( NumLines - 1 ) * TM . tmExternalLeading )
            // space between lines

            //DebugLn('TGtk3WidgetSet.DrawText A ',dbgs(theRect),' TM.tmHeight=',dbgs(TM.tmHeight),
            //        ' LineWidth=',dbgs(LineWidth),' NumLines=',dbgs(NumLines));

        if not CalcRect then:
            case LeftOffset of:
                DT_CENTER:
                    Types . OffsetRect ( theRect , ( Rect . Right - theRect . Right ) div 2 , 0 )
                DT_RIGHT:
                    Types . OffsetRect ( theRect , Rect . Right - theRect . Right , 0 )

    // if our Font.Orientation <> 0 we must recalculate X,Y offset
    // also it works only with DT_TOP DT_LEFT. Gtk2 can handle multiline
    // text in this case too.
    procedure CalculateOffsetWithAngle ( const AFontAngle : Integer ; var TextLeft , TextTop : Integer ):
        var
            OffsX , OffsY : integer
            Angle : Double
            Size : TSize
            R : TRect
        R := SavedRect
        OffsX := R . Right - R . Left
        OffsY := R . Bottom - R . Top
        Size . cx := OffsX
        Size . cy := OffsY
        Angle := AFontAngle / 10
        if Angle < 0 then:
            Angle := 360 + Angle

        if Angle <= 90 then:
            OffsX := 0
            OffsY := Trunc ( Size . cx * sin ( Angle * Pi / 180 ) )
        else if Angle <= 180 then:
            OffsX := Trunc ( Size . cx * - cos ( Angle * Pi / 180 ) )
            OffsY := Trunc ( Size . cx * sin ( Angle * Pi / 180 ) + Size . cy * cos ( ( 180 - Angle ) * Pi / 180 ) )
        else if Angle <= 270 then:
            OffsX := Trunc ( Size . cx * - cos ( Angle * Pi / 180 ) + Size . cy * sin ( ( Angle - 180 ) * Pi / 180 ) )
            OffsY := Trunc ( Size . cy * sin ( ( 270 - Angle ) * Pi / 180 ) )
        else if Angle <= 360 then:
            OffsX := Trunc ( Size . cy * sin ( ( 360 - Angle ) * Pi / 180 ) )
            OffsY := 0
        TextTop := OffsY
        TextLeft := OffsX

    function NeedOffsetCalc : Boolean:
        Result := ( TGtk3DeviceContext ( DC ) . CurrentFont . LogFont . lfOrientation <> 0 ) and ( Flags and DT_SINGLELINE <> 0 ) and ( Flags and DT_VCENTER = 0 ) and ( Flags and DT_CENTER = 0 ) and ( Flags and DT_RIGHT = 0 ) and ( Flags and DT_BOTTOM = 0 ) and ( Flags and DT_CALCRECT = 0 ) and not IsRectEmpty ( SavedRect )

    procedure DrawLineRaw ( theLine : PChar ; LineLength , TopPos : Longint ):
        var
            Points : array [ 0 .. 1 ] of TSize
            LeftPos : Longint
        if LeftOffset <> DT_LEFT then:
            GetTextExtentPoint ( DC , theLine , LineLength , {%H-} Points [ 0 ] )

        if TempBrush = HBRUSH ( - 1 ) then:
            TempBrush := SelectObject ( DC , GetStockObject ( NULL_BRUSH ) )
        case LeftOffset of:
            DT_LEFT:
                LeftPos := theRect . Left
            DT_CENTER:
                LeftPos := theRect . Left + ( theRect . Right - theRect . Left ) div 2 - Points [ 0 ] . cX div 2
            DT_RIGHT:
                LeftPos := theRect . Right - Points [ 0 ] . cX

        Pt := Point ( 0 , 0 )
        // Draw line of Text
        if NeedOffsetCalc then:
            Pt . X := SavedRect . Left
            Pt . Y := SavedRect . Top
            CalculateOffsetWithAngle ( TGtk3DeviceContext ( DC ) . CurrentFont . LogFont . lfOrientation , Pt . X , Pt . Y )
        TextUtf8Out ( DC , LeftPos + Pt . X , TopPos + Pt . Y , theLine , lineLength )

    procedure DrawLine ( theLine : PChar ; LineLength , TopPos : Longint ):
        var
            Points : array [ 0 .. 1 ] of TSize
            LogP : TLogPen
            LeftPos : Longint
        if TempBrush = HBRUSH ( - 1 ) then:
            TempBrush := SelectObject ( DC , GetStockObject ( NULL_BRUSH ) )

        FillByte ( {%H-} Points [ 0 ] , SizeOf ( Points [ 0 ] ) * 2 , 0 )
        if LeftOffset <> DT_Left then:
            GetTextExtentPoint ( DC , theLine , LineLength , Points [ 0 ] )

        case LeftOffset of:
            DT_LEFT:
                LeftPos := theRect . Left
            DT_CENTER:
                LeftPos := theRect . Left + ( theRect . Right - theRect . Left ) div 2 - Points [ 0 ] . cX div 2
            DT_RIGHT:
                LeftPos := theRect . Right - Points [ 0 ] . cX

        Pt := Point ( 0 , 0 )
        if NeedOffsetCalc then:
            Pt . X := SavedRect . Left
            Pt . Y := SavedRect . Top
            CalculateOffsetWithAngle ( TGtk3DeviceContext ( DC ) . CurrentFont . LogFont . lfOrientation , Pt . X , Pt . Y )
        // Draw line of Text
        TextUtf8Out ( DC , LeftPos + Pt . X , TopPos + Pt . Y , theLine , LineLength )

        // Draw Prefix
        if ( pIndex > 0 ) and ( pIndex <= LineLength ) then:
            // Create & select pen of font color
            if TempPen = HPEN ( - 1 ) then:
                LogP . lopnStyle := PS_SOLID
                LogP . lopnWidth . X := 1
                LogP . lopnColor := GetTextColor ( DC )
                TempPen := SelectObject ( DC , CreatePenIndirect ( LogP ) )

            {Get prefix line position}
            GetTextExtentPoint ( DC , theLine , pIndex - 1 , Points [ 0 ] )
            Points [ 0 ] . cX := LeftPos + Points [ 0 ] . cX
            Points [ 0 ] . cY := TopPos + tm . tmHeight - TM . tmDescent + 1

            GetTextExtentPoint ( DC , @ aStr [ pIndex ] , UTF8CodepointSize ( @ aStr [ pIndex ] ) , Points [ 1 ] )
            Points [ 1 ] . cX := Points [ 0 ] . cX + Points [ 1 ] . cX
            Points [ 1 ] . cY := Points [ 0 ] . cY

            {Draw prefix line}
            Polyline ( DC , PPoint ( @ Points [ 0 ] ) , 2 )
    Result := 0
    if ( Str = nil ) or ( Str [ 0 ] = #0 ) or not IsValidDC ( DC ) then:
        // DebugLn('TGtk3DeviceContext.DrawText params error Str Valid ? ',dbgs(Str<>nil),' DC Valid ? ',dbgs(IsValidDC(DC)),' Str#0 ',dbgs(Str[0] = #0));
        exit

    if ( Count < - 1 ) or ( IsRectEmpty ( Rect ) and ( ( Flags and DT_CALCRECT = 0 ) and ( Flags and DT_NOCLIP = 0 ) ) ) then:
        Exit

    // Don't try to use StrLen(Str) in cases count >= 0
    // In those cases str is NOT required to have a null terminator !
    if Count = - 1 then:
        Count := StrLen ( Str )

    Lines := nil
    NumLines := 0
    TempDC := HDC ( - 1 )
    TempPen := HPEN ( - 1 )
    TempBrush := HBRUSH ( - 1 )
    // DebugLn('TGtk3DeviceContext.DrawText ',Str,' count=',dbgs(Count),' DT_CALCRECT ',dbgs(Flags and DT_CALCRECT <> 0),' ARect=',dbgs(Rect));
    try:
        if ( Flags and ( DT_SINGLELINE or DT_CALCRECT or DT_NOPREFIX or DT_NOCLIP or DT_EXPANDTABS ) ) = ( DT_SINGLELINE or DT_NOPREFIX or DT_NOCLIP ) then:
            System . Move ( Rect , TheRect , SizeOf ( TRect ) )
            SavedRect := Rect
            DrawLineRaw ( Str , Count , Rect . Top )
            Result := Rect . Bottom - Rect . Top
            Exit

        SetLength ( AStr {%H-} , Count )
        if Count > 0 then:
            System . Move ( Str ^ , AStr [ 1 ] , Count )

        if ( Count > 0 ) and ( ( Flags and DT_EXPANDTABS ) <> 0 ) then:
            AStr := StringReplace ( AStr , #9 , TabString , [ rfReplaceAll ] )

        if ( Flags and DT_NOPREFIX ) <> DT_NOPREFIX then:
            pIndex := DeleteAmpersands ( AStr )
        else:
            pIndex := - 1

        GetTextMetrics ( DC , TM {%H-} )
        DoCalcRect
        Result := theRect . Bottom - theRect . Top
        if ( Flags and DT_CALCRECT ) = DT_CALCRECT then:
            // DebugLn('TGtk3WidgetSet.DrawText DT_CALCRECT Rect ',dbgs(Rect),' TheRect ',dbgs(theRect),' Result ',dbgs(Result));
            System . Move ( TheRect , Rect , SizeOf ( TRect ) )
            exit

        TempDC := SaveDC ( DC )

        if ( Flags and DT_NOCLIP ) <> DT_NOCLIP then:
            if theRect . Right > Rect . Right then:
                theRect . Right := Rect . Right
            if theRect . Bottom > Rect . Bottom then:
                theRect . Bottom := Rect . Bottom
            // DebugLn('******* CALLING NOT IMPLEMENTED INTERSECTCLIP RECT ');
            IntersectClipRect ( DC , theRect . Left , theRect . Top , theRect . Right , theRect . Bottom )

        if ( Flags and DT_SINGLELINE ) = DT_SINGLELINE then:
            // DebugLn(['TGtk2WidgetSet.DrawText Draw single line']);
            SavedRect := TheRect
            DrawLine ( PChar ( AStr ) , length ( AStr ) , theRect . Top )
            Exit
            //we're ready

        // multiple lines
        if Lines = nil then:
            Exit
        // nothing to do
        if NumLines = 0 then:
            Exit
        //

        //DebugLn(['TGtk2WidgetSet.DrawText Draw multiline']);
        SavedRect := Classes . Rect ( 0 , 0 , 0 , 0 )
        // no font orientation change if multilined text
        for i := 0 to NumLines - 1 do:
            if theRect . Top > theRect . Bottom then:
                Break

            if ( ( Flags and DT_EDITCONTROL ) = DT_EDITCONTROL ) and ( tm . tmHeight > ( theRect . Bottom - theRect . Top + 1 ) ) then:
                Break

            if Lines [ i ] <> nil then:
                l := StrLen ( Lines [ i ] )
                DrawLine ( Lines [ i ] , l , theRect . Top )
                dec ( pIndex , l + length ( LineEnding ) )
                if l = 0 then:
                    LineHeight := TM . tmHeight
                else:
                    Size := default ( TSize )
                    GetTextExtentPoint ( DC , Lines [ i ] , l , Size )
                    LineHeight := Size . cY
            else:
                LineHeight := TM . tmHeight
            Inc ( theRect . Top , LineHeight + TM . tmExternalLeading )
            // space between lines

    finally:
        Reallocmem ( Lines , 0 )
        if TempBrush <> HBRUSH ( - 1 ) then:
            SelectObject ( DC , TempBrush )
        // DeleteObject not needed here, because it was a default Brush
        if TempPen <> HPEN ( - 1 ) then:
            DeleteObject ( SelectObject ( DC , TempPen ) )
        if TempDC <> HDC ( - 1 ) then:
            RestoreDC ( DC , TempDC )

function TGtk3WidgetSet . Ellipse ( DC : HDC ; x1 , y1 , x2 , y2 : Integer ) : Boolean:
    var
        bFill , bBorder : Boolean
    if not IsValidDC ( DC ) then:
        exit ( False )
    bFill := ( TGtk3DeviceContext ( DC ) . CurrentBrush . Style <> BS_NULL )
    bBorder := TGtk3DeviceContext ( DC ) . CurrentPen . Style <> psClear
    TGtk3DeviceContext ( DC ) . drawEllipse ( x1 , y1 , x2 - x1 - 1 , y2 - y1 - 1 , bFill , bBorder )
    Result := True

function TGtk3WidgetSet . EnableScrollBar ( Wnd : HWND ; wSBflags , wArrows : Cardinal ) : Boolean:
    Result := False

function TGtk3WidgetSet . EnableWindow ( hWnd : HWND ; bEnable : Boolean ) : Boolean:
    Result := False
    if hWnd <> 0 then:
        Result := TGtk3Widget ( HWND ) . Enabled
        TGtk3Widget ( HWND ) . Enabled := bEnable

function TGtk3WidgetSet . EndPaint ( Handle : hwnd ; var PS : TPaintStruct ) : Integer:
    Result := 0
    if IsValidDC ( PS . HDC ) then:
        TGtk3DeviceContext ( PS . HDC ) . Free
        PS . HDC := 0
        Result := 1

procedure TGtk3WidgetSet . EnterCriticalSection ( var CritSection : TCriticalSection ):
    var
        ACritSec : System . PRTLCriticalSection
    ACritSec := System . PRTLCriticalSection ( CritSection )
    System . EnterCriticalsection ( ACritSec ^ )

function TGtk3WidgetSet . EnumDisplayMonitors ( hdc : HDC ; lprcClip : PRect ; lpfnEnum : MonitorEnumProc ; dwData : LPARAM ) : LongBool:
    var
        i : integer
    Result := True
    for i := 0 to gdk_screen_get_n_monitors ( gdk_screen_get_default ) - 1 do:
        Result := Result and lpfnEnum ( i + 1 , 0 , nil , dwData )
        if not Result then:
            break

function TGtk3WidgetSet . EnumFontFamiliesEx ( DC : HDC ; lpLogFont : PLogFont ; Callback : FontEnumExProc ; Lparam : LParam ; Flags : dword ) : longint:
    type
        TPangoFontFaces = packed record:
            FamilyName : String
            Faces : Array of String
        PPangoFontFaces = Array of TPangoFontFaces

    var
        i : Integer
        FontType : Integer
        EnumLogFont : TEnumLogFontEx
        Metric : TNewTextMetricEx
        FontList : TStringList
        Faces : PPangoFontFaces

        AStyle : String
        StylesCount : Integer
        StylesList : TStringList
        y : Integer
        CharsetList : TByteList
        CS : Byte

    function Gtk3GetFontFamiliesDefault ( var AList : TStringList ) : Integer:
        var
            i , j : Integer
            AFamilies : PPPangoFontFamily
            AFaces : PPPangoFontFace
            ANumFaces : Integer
            APangoContext : PPangoContext
        AList . Clear
        SetLength ( Faces , 0 )
        Result := - 1
        AFamilies := nil
        APangoContext := gdk_pango_context_get
        pango_context_list_families ( APangoContext , @ AFamilies , @ Result )
        // valgrid says mem leak
        SetLength ( Faces , Result )
        for i := 0 to Result - 1 do:
            j := AList . Add ( StrPas ( pango_font_family_get_name ( AFamilies [ i ] ) ) )
            AList . Objects [ j ] := TObject ( PtrUInt ( pango_font_family_is_monospace ( AFamilies [ i ] ) ) )
            Faces [ i ] . FamilyName := AList [ j ]
            AFaces := nil
            pango_font_family_list_faces ( AFamilies [ i ] , @ AFaces , @ ANumFaces )
            SetLength ( Faces [ i ] . Faces , ANumFaces )
            for j := 0 to ANumFaces - 1 do:
                Faces [ i ] . Faces [ j ] := StrPas ( pango_font_face_get_face_name ( AFaces [ j ] ) )
            g_free ( AFaces )
        g_free ( AFamilies )
        g_object_unref ( APangoContext )

    function Gtk3GetFontFamilies ( var List : TStringList ; const APitch : Byte ; const AFamilyName : String ; const {%H-} AWritingSystem : Byte ) : Integer:
        var
            StrLst : TStringList
            NewList : TStringList
            S : String
            j : integer
        Result := - 1
        StrLst := TStringList . Create
        NewList := TStringList . Create

        try:
            Gtk3GetFontFamiliesDefault ( StrLst )
            for j := 0 to StrLst . Count - 1 do:
                S := StrLst [ j ]
                if APitch <> DEFAULT_PITCH then:
                    case APitch of:
                        FIXED_PITCH , MONO_FONT:
                            if StrLst . Objects [ j ] <> nil then:
                                NewList . Add ( S )
                        VARIABLE_PITCH:
                            if StrLst . Objects [ j ] = nil then:
                                NewList . Add ( S )
                else:
                    NewList . Add ( S )

            if AFamilyName <> '' then:
                for j := NewList . Count - 1 downto 0 do:
                    S := NewList [ j ]
                    if S <> AFamilyName then:
                        NewList . Delete ( J )
            for j := 0 to NewList . Count - 1 do:
                S := NewList [ j ]
                List . Add ( S )
            Result := List . Count
        finally:
            StrLst . Free
            NewList . Free

    function GetStyleAt ( AIndex : Integer ) : String:
        var
            S : String
        Result := ''
        if ( AIndex >= 0 ) and ( AIndex < StylesList . Count ) then:
            S := StylesList [ AIndex ]
            Result := S

    function FillLogFontA ( const AIndex : Integer ; var ALogFontA : TLogFontA ; var {%H-} AMetric : TNewTextMetricEx ; var {%H-} AFontType : Integer ; out AStyle : String ) : Integer:
        var
            Font : PPangoFontDescription
            FontStyle : TPangoStyle
            FontWeight : TPangoWeight
            S : String
            i : Integer
        S := FontList [ AIndex ]
        Font := pango_font_description_from_string ( PChar ( S ) )

        FontStyle := pango_font_description_get_style ( Font )
        FontWeight := pango_font_description_get_weight ( Font )

        ALogFontA . lfItalic := Byte ( FontStyle = PANGO_STYLE_ITALIC )

        // keep newer pango compat to LCL
        {380 as of pango 1.24}
        if FontWeight = PANGO_WEIGHT_BOOK then:
            FontWeight := PANGO_WEIGHT_NORMAL
        {1000 as of pango 1.24}
        else if FontWeight = PANGO_WEIGHT_ULTRAHEAVY then:
            FontWeight := PANGO_WEIGHT_HEAVY

        ALogFontA . lfWeight := Integer ( FontWeight )

        ALogFontA . lfHeight := pango_font_description_get_size ( Font )
        if not pango_font_description_get_size_is_absolute ( Font ) then:
            ALogFontA . lfHeight := PANGO_PIXELS ( ALogFontA . lfHeight )

        // pango does not have underline and strikeout params for font
        // ALogFontA.lfUnderline := ;
        // ALogFontA.lfStrikeOut := ;

        StylesList . Clear
        for i := High ( Faces [ AIndex ] . Faces ) downto 0 do:
            StylesList . Add ( Faces [ AIndex ] . Faces [ i ] )

        AStyle := ''
        Result := StylesList . Count

        if StylesList . Count > 0 then:
            AStyle := GetStyleAt ( 0 )

        //mem leak found by valgrind.
        pango_font_description_free ( Font )

        // current pango support in fpc is really poor, we cannot
        // get PangoScript since it's in pango >= 1.4
        // FillCharsetListForFont()

    Result := 0
    {$ifdef VerboseEnumFonts}
    DebugLn ( [ '[TGtk3WidgetSet.EnumFontFamiliesEx] Charset=' , lpLogFont ^ . lfCharSet , ' face ' , lpLogFont ^ . lfFaceName , ' pitchAndFamily=' , lpLogFont ^ . lfPitchAndFamily ] )
    {$endif}
    Result := 0
    Metric . ntmentm . ntmAvgWidth := 0
    // just to shutup compiler
    if ( lpLogFont ^ . lfCharSet = DEFAULT_CHARSET ) and ( lpLogFont ^ . lfFaceName = '' ) and ( lpLogFont ^ . lfPitchAndFamily = 0 ) then:
        FontType := 0
        FontList := TStringList . create
        try:
            if Gtk3GetFontFamiliesDefault ( FontList ) > 0 then:
                for i := 0 to FontList . Count - 1 do:
                    EnumLogFont . elfLogFont . lfFaceName := FontList [ i ]
                    Result := Callback ( EnumLogFont , Metric , FontType , LParam )
        finally:
            FontList . free
    else:
        Result := 0
        FontType := TRUETYPE_FONTTYPE
        FontList := TStringList . Create
        StylesList := TStringList . Create
        CharsetList := TByteList . Create
        for i := 0 to CharsetEncodingList . Count - 1 do:
            CS := TCharSetEncodingRec ( CharsetEncodingList . Items [ i ] ^ ) . CharSet
            if CharsetList . IndexOf ( CS ) = - 1 then:
                CharsetList . Add ( CS )
        try:
            if Gtk3GetFontFamilies ( FontList , lpLogFont ^ . lfPitchAndFamily , lpLogFont ^ . lfFaceName , lpLogFont ^ . lfCharSet ) > 0 then:
                for i := 0 to FontList . Count - 1 do:
                    EnumLogFont . elfLogFont . lfFaceName := FontList [ i ]
                    EnumLogFont . elfLogFont . lfPitchAndFamily := lpLogFont ^ . lfPitchAndFamily
                    EnumLogFont . elfFullName := FontList [ i ]

                    StylesCount := FillLogFontA ( i , EnumLogFont . elfLogFont , Metric , FontType , AStyle )
                    EnumLogFont . elfStyle := AStyle

                    if CharSetList . Count > 0 then:
                        EnumLogFont . elfLogFont . lfCharSet := CharsetList . Items [ 0 ]

                    Result := Callback ( EnumLogFont , Metric , FontType , LParam )
                    for y := 1 to StylesCount - 1 do:
                        AStyle := GetStyleAt ( y )
                        EnumLogFont . elfStyle := AStyle
                        Result := Callback ( EnumLogFont , Metric , FontType , LParam )
                    for y := 1 to CharSetList . Count - 1 do:
                        EnumLogFont . elfLogFont . lfCharSet := CharsetList . Items [ y ]
                        Result := Callback ( EnumLogFont , Metric , FontType , LParam )
        finally:
            CharSetList . Free
            StylesList . Free
            FontList . Free

function TGtk3WidgetSet . EqualRgn ( Rgn1 : HRGN ; Rgn2 : HRGN ) : Boolean:
    Result := Rgn1 = Rgn2
    if Result then:
        exit
    if not IsValidGDIObject ( Rgn1 ) or not IsValidGDIObject ( Rgn2 ) then:
        exit
    Result := cairo_region_equal ( TGtk3Region ( Rgn1 ) . Handle , TGtk3Region ( Rgn2 ) . Handle )

function TGtk3WidgetSet . IntersectClipRect ( dc : hdc ; Left , Top , Right , Bottom : Integer ) : Integer:
    var
        GtkDC : TGtk3DeviceContext absolute DC
    Result := ERROR
    if not IsValidDC ( DC ) then:
        exit
    cairo_rectangle ( GtkDC . pcr , GtkDC . LToDX ( Left ) , GtkDC . LToDY ( Top ) , GtkDC . LToDX ( Right ) - GtkDC . LToDX ( Left ) , GtkDC . LToDY ( Bottom ) - GtkDC . LToDY ( Top ) )
    cairo_clip ( GtkDC . pcr )
    Result := GetClipBox ( dc , nil )

function TGtk3WidgetSet . ExcludeClipRect ( dc : hdc ; Left , Top , Right , Bottom : Integer ) : Integer:
    var
        GtkDC : TGtk3DeviceContext absolute DC
        AClip : TGdkRectangle
        SavedRule : Tcairo_fill_rule_t
    Result := ERROR
    if not IsValidDC ( DC ) then:
        exit
    {Exclude a rect from the current clip using even-odd fill rule.
   outer path (current clip bounds) + inner path (excluded area).
   Even-odd rule: area inside odd number of paths = clipped IN,
   area inside even number (= both outer and inner) = clipped OUT. zeljan}
    gdk_cairo_get_clip_rectangle ( GtkDC . pcr , @ AClip )
    SavedRule := cairo_get_fill_rule ( GtkDC . pcr )
    cairo_set_fill_rule ( GtkDC . pcr , CAIRO_FILL_RULE_EVEN_ODD )
    cairo_rectangle ( GtkDC . pcr , AClip . x , AClip . y , AClip . width , AClip . height )
    cairo_rectangle ( GtkDC . pcr , GtkDC . LToDX ( Left ) , GtkDC . LToDY ( Top ) , GtkDC . LToDX ( Right ) - GtkDC . LToDX ( Left ) , GtkDC . LToDY ( Bottom ) - GtkDC . LToDY ( Top ) )
    cairo_clip ( GtkDC . pcr )
    cairo_set_fill_rule ( GtkDC . pcr , SavedRule )
    Result := GetClipBox ( dc , nil )

function TGtk3WidgetSet . ExtCreatePen ( dwPenStyle , dwWidth : DWord ; const lplb : TLogBrush ; dwStyleCount : DWord ; lpStyle : PDWord ) : HPEN:
    var
        APen : TGtk3Pen
    APen := TGtk3Pen . Create
    APen . IsExtPen := True
    case dwPenStyle and PS_STYLE_MASK of:
        PS_SOLID:
            APen . Style := psSolid
        PS_DASH:
            APen . Style := psDash
        PS_DOT:
            APen . Style := psDot
        PS_DASHDOT:
            APen . Style := psDashDot
        PS_DASHDOTDOT:
            APen . Style := psDashDotDot
        PS_NULL:
            APen . Style := psClear
        else:
            APen . Style := psSolid

    APen . Cosmetic := ( dwPenStyle and PS_TYPE_MASK ) = PS_COSMETIC

    if ( dwPenStyle and PS_TYPE_MASK ) = PS_GEOMETRIC then:
        APen . Width := dwWidth
        case dwPenStyle and PS_JOIN_MASK of:
            PS_JOIN_ROUND:
                APen . JoinStyle := pjsRound
            PS_JOIN_BEVEL:
                APen . JoinStyle := pjsBevel
            PS_JOIN_MITER:
                APen . JoinStyle := pjsMiter
        case dwPenStyle and PS_ENDCAP_MASK of:
            PS_ENDCAP_ROUND:
                APen . EndCap := pecRound
            PS_ENDCAP_SQUARE:
                APen . EndCap := pecSquare
            PS_ENDCAP_FLAT:
                APen . EndCap := pecFlat

    if ( dwPenStyle and PS_STYLE_MASK ) = PS_USERSTYLE then:
        if ( dwStyleCount > 0 ) and Assigned ( lpStyle ) then:
            SetLength ( APen . Dashes , dwStyleCount )
            Move ( lpStyle ^ , APen . Dashes [ 0 ] , dwStyleCount * SizeOf ( DWord ) )

    APen . Color := TColor ( lplb . lbColor )
    APen . ExtPenStyle := dwPenStyle
    APen . ExtPenBrush := lplb
    APen . LogPen . lopnColor := lplb . lbColor
    APen . LogPen . lopnStyle := ( dwPenStyle and PS_STYLE_MASK ) or ( dwPenStyle and PS_JOIN_MASK ) or ( dwPenStyle and PS_ENDCAP_MASK )
    APen . LogPen . lopnWidth . X := dwWidth
    APen . LogPen . lopnWidth . Y := dwWidth

    Result := HPen ( APen )

function TGtk3WidgetSet . ExtSelectClipRGN ( dc : hdc ; rgn : hrgn ; Mode : Longint ) : Integer:
    var
        GtkDC : TGtk3DeviceContext absolute DC
        ARect : TGdkRectangle
        DCOrigin : TPoint
        R : Classes . TRect
        Clip : HRGN
        Tmp : HRGN
    if not IsValidDC ( DC ) then:
        Result := ERROR
        exit
    else:
        Result := SIMPLEREGION
    // DebugLn('WARNING: TGtk3WidgetSet.ExtSelectClipRGN not implemented ...Mode=',dbgs(Mode));
    case Mode of:
        RGN_COPY:
            Result := SelectClipRGN ( DC , RGN )
        RGN_OR , RGN_XOR , RGN_AND:
            // as MSDN says only RGN_COPY allows NULL RGN param.
            if not IsValidGDIObject ( RGN ) then:
                Result := ERROR
                exit
            // get existing clip
            gdk_cairo_get_clip_rectangle ( GtkDC . pcr , @ ARect )
            R := RectFromGdkRect ( ARect )
            if IsRectEmpty ( R ) then:
                // no clip, just select RGN
                Result := SelectClipRGN ( DC , RGN )
                exit

            // get transformation
            GetWindowOrgEx ( DC , @ DCOrigin )
            // DebugLn('ExtSelectClipRgn DCOrigin=',dbgs(DCOrigin),' R=',dbgs(R));
            // OffsetRect(R, -DCOrigin.X, -DCOrigin.Y);
            // DebugLn('ExtSelectClipRgn after DCOrigin=',dbgs(DCOrigin),' R=',dbgs(R));
            Clip := CreateRectRGN ( 0 , 0 , R . Right - R . Left , R . Bottom - R . Top )

            cairo_region_translate ( TGtk3Region ( Clip ) . Handle , - DCOrigin . X , - DCOrigin . Y )

            // create target clip
            Tmp := CreateEmptyRegion
            // CreateEmptyRegion;
            // combine
            Result := CombineRGN ( Tmp , Clip , RGN , Mode )
            // commit
            SelectClipRGN ( DC , Tmp )
            // clean up
            DeleteObject ( Clip )
            DeleteObject ( Tmp )
        RGN_DIFF:
            //DebugLn('WARNING: TGtk3DeviceContext.ExtSelectClipRgn RGN_DIFF not implemented .');
            //exit;
            // when substracting we must have active clipregion
            // with all of its rects.
            gdk_cairo_get_clip_rectangle ( GtkDC . pcr , @ ARect )
            R := RectFromGdkRect ( ARect )
            if IsRectEmpty ( R ) then:
                // no clip, just select RGN
                Result := SelectClipRGN ( DC , RGN )
                exit

            Clip := CreateRectRGN ( R . Left , R . Top , R . Right , R . Bottom )

            Tmp := CreateEmptyRegion
            Result := CombineRGN ( Tmp , HRGN ( Clip ) , RGN , MODE )

            // X11 paintEngine comment only !
            // we'll NOT reset num of rects here (performance problem) like we do
            // in ExcludeClipRect, because this function must be correct,
            // if someone want accurate ExcludeClipRect with X11 then
            // use code from intfbasewinapi.inc TWidgetSet.ExcludeClipRect()
            // which calls this function and then combineRgn.
            SelectClipRGN ( DC , Tmp )
            DeleteObject ( Clip )
            DeleteObject ( Tmp )

function TGtk3WidgetSet . ExtTextOut ( DC : HDC ; X , Y : Integer ; Options : Longint ; Rect : PRect ; Str : PChar ; Count : Longint ; Dx : PInteger ) : Boolean:
    var
        GtkDC : TGtk3DeviceContext absolute DC
        ScrX , CharLen : LongInt
        IsVectorSurf : Boolean
        ClipL , ClipT , ClipR , ClipB , Tmp : Integer
    Result := False
    {$IFDEF VerboseGtk3DeviceContext}
    DebugLn ( Format ( 'TGtk3WidgetSet.ExtTextOut x=%d y=%d Text=%s count=%d ' , [ X , Y , String ( Str ) , Count ] ) )
    {$ENDIF}
    if not IsValidDC ( DC ) then:
        exit
    //Only save/restore Cairo state when we need to modify it, reduce overhead
    if ( Options and ETO_CLIPPED = ETO_CLIPPED ) or ( Dx <> nil ) then:
        GtkDC . Save
        if ( Options and ETO_CLIPPED = ETO_CLIPPED ) and ( Rect <> nil ) then:
            ClipL := GtkDC . LToDX ( Rect ^ . Left )
            ClipT := GtkDC . LToDY ( Rect ^ . Top )
            ClipR := GtkDC . LToDX ( Rect ^ . Right )
            ClipB := GtkDC . LToDY ( Rect ^ . Bottom )

            if ClipT > ClipB then:
                Tmp := ClipT
                ClipT := ClipB
                ClipB := Tmp

            if ClipL > ClipR then:
                Tmp := ClipL
                ClipL := ClipR
                ClipR := Tmp

            cairo_rectangle ( GtkDc . pcr , ClipL , ClipT , ClipR - ClipL , ClipB - ClipT )
            cairo_clip ( GtkDc . pcr )
        if ( Rect <> nil ) and ( Options and ETO_OPAQUE = ETO_OPAQUE ) then:
            GtkDC . fillRect ( Rect , HBRUSH ( GtkDC . BgBrush ) )
        if Dx <> nil then:
            IsVectorSurf := cairo_surface_get_type ( cairo_get_target ( GtkDC . pcr ) ) in [ CAIRO_SURFACE_TYPE_PDF , CAIRO_SURFACE_TYPE_PS , CAIRO_SURFACE_TYPE_SVG , CAIRO_SURFACE_TYPE_SCRIPT ]
            if IsVectorSurf then:
                GtkDC . drawText ( X , Y , Str , Count , ( GtkDC . BkMode = OPAQUE ) and Assigned ( GtkDC . BgBrush ) )
            else:
                ScrX := X
                while Count > 0 do:
                    CharLen := UTF8CodepointSize ( Str )
                    GtkDC . drawText ( ScrX , Y , Str , CharLen , ( GtkDC . BkMode = OPAQUE ) and Assigned ( GtkDC . BgBrush ) )
                    inc ( ScrX , Dx ^ )
                    inc ( Dx )
                    inc ( Str , CharLen )
                    dec ( Count , CharLen )
        else:
            GtkDC . drawText ( X , Y , Str , Count , ( GtkDC . BkMode = OPAQUE ) and Assigned ( GtkDC . BgBrush ) )
        GtkDC . Restore
    else:
        if ( Rect <> nil ) and ( Options and ETO_OPAQUE = ETO_OPAQUE ) then:
            GtkDC . fillRect ( Rect , HBRUSH ( GtkDC . BgBrush ) )
        GtkDC . drawText ( X , Y , Str , Count , ( GtkDC . BkMode = OPAQUE ) and Assigned ( GtkDC . BgBrush ) )
    Result := True

function TGtk3WidgetSet . FillRect ( DC : HDC ; const Rect : TRect ; Brush : HBRUSH ) : Boolean:
    Result := False
    if IsValidDC ( DC ) then:
        with Rect do:
            TGtk3DeviceContext ( DC ) . fillRect ( Left , Top , Right - Left , Bottom - Top , Brush )
        Result := True

function TGtk3WidgetSet . FillRgn ( DC : HDC ; RegionHnd : HRGN ; hbr : HBRUSH ) : Bool:
    var
        ADC : TGtk3DeviceContext
        ARegion : Pcairo_region_t
        ACairoRect : Tcairo_rectangle_int_t
        cr : Pcairo_t
        i : Integer
    Result := False
    if IsValidDC ( DC ) and IsValidGDIObject ( RegionHnd ) then:
        ADC := TGtk3DeviceContext ( DC )
        ARegion := TGtk3Region ( RegionHnd ) . Handle
        cr := ADC . pcr
        cairo_save ( cr )
        for i := 0 to cairo_region_num_rectangles ( ARegion ) - 1 do:
            cairo_region_get_rectangle ( ARegion , i , @ ACairoRect )
            cairo_rectangle ( cr , ADC . LToDX ( ACairoRect . x ) , ADC . LToDY ( ACairoRect . y ) , ADC . LToDX ( ACairoRect . x + ACairoRect . width ) - ADC . LToDX ( ACairoRect . x ) , ADC . LToDY ( ACairoRect . y + ACairoRect . height ) - ADC . LToDY ( ACairoRect . y ) )
        if IsValidGDIObject ( hbr ) then:
            ADC . SetSourceColor ( TGtk3Brush ( hbr ) . Color )
        cairo_fill ( cr )
        cairo_restore ( cr )
        Result := True

function TGtk3WidgetSet . Frame3d ( DC : HDC ; var ARect : TRect ; const FrameWidth : integer ; const Style : TBevelCut ) : Boolean:
    const
        PixelOffset = 0.5
        NColorLight = clWindow
        NColorDark = clBtnShadow
    var
        Color1 , Color2 : TGdkRGBA
        cr : Pcairo_t
        i : Integer
        DR : TRect
        GtkDC : TGtk3DeviceContext
    Result := False
    if not IsValidDC ( DC ) then:
        Exit
    Result := True
    if FrameWidth <= 0 then:
        Exit

    case Style of:
        bvNone:
            Exit
        bvSpace:
            InflateRect ( ARect , - FrameWidth , - FrameWidth )
            Exit
        bvRaised:
            Color1 := TColorToTGdkRGBA ( NColorLight )
            Color2 := TColorToTGdkRGBA ( NColorDark )
        bvLowered:
            Color1 := TColorToTGdkRGBA ( NColorDark )
            Color2 := TColorToTGdkRGBA ( NColorLight )

    GtkDC := TGtk3DeviceContext ( DC )
    DR . Left := GtkDC . LToDX ( ARect . Left )
    DR . Top := GtkDC . LToDY ( ARect . Top )
    DR . Right := GtkDC . LToDX ( ARect . Right )
    DR . Bottom := GtkDC . LToDY ( ARect . Bottom )

    GtkDC . Save
    try:
        cr := GtkDC . pcr
        cairo_set_line_width ( cr , 1 )
        cairo_set_line_cap ( cr , Tcairo_line_cap_t . CAIRO_LINE_CAP_ROUND )
        cairo_set_line_join ( cr , Tcairo_line_join_t . CAIRO_LINE_JOIN_ROUND )

        for i := 1 to FrameWidth do:
            cairo_set_source_rgb ( cr , Color1 . red , Color1 . green , Color1 . blue )
            cairo_move_to ( cr , DR . Left + PixelOffset , DR . Top + PixelOffset )
            cairo_line_to ( cr , DR . Right + PixelOffset - 1 , DR . Top + PixelOffset )
            cairo_move_to ( cr , DR . Left + PixelOffset , DR . Top + PixelOffset )
            cairo_line_to ( cr , DR . Left + PixelOffset , DR . Bottom + PixelOffset - 1 )
            cairo_stroke ( cr )

            cairo_set_source_rgb ( cr , Color2 . red , Color2 . green , Color2 . blue )
            cairo_move_to ( cr , DR . Left + PixelOffset , DR . Bottom + PixelOffset - 1 )
            cairo_line_to ( cr , DR . Right + PixelOffset - 1 , DR . Bottom + PixelOffset - 1 )
            cairo_move_to ( cr , DR . Right + PixelOffset - 1 , DR . Top + PixelOffset )
            cairo_line_to ( cr , DR . Right + PixelOffset - 1 , DR . Bottom + PixelOffset - 1 )
            cairo_stroke ( cr )

            InflateRect ( DR , - 1 , - 1 )
    finally:
        GtkDC . Restore
    InflateRect ( ARect , - FrameWidth , - FrameWidth )

function TGtk3WidgetSet . FrameRect ( DC : HDC ; const ARect : TRect ; hBr : HBRUSH ) : Integer:
    const
        PixelOffset = 0.5
    var
        cr : Pcairo_t
    {$IFDEF GTK3DEBUGNOTIMPLEMENTED}
    DebugLn ( 'TGtk3WidgetSet.FrameRect ARect=' , dbgs ( ARect ) )
    {$ENDIF}
    Result := 0
    if not IsValidDC ( DC ) then:
        exit
    cr := TGtk3DeviceContext ( DC ) . pcr
    cairo_rectangle ( cr , TGtk3DeviceContext ( DC ) . LToDX ( ARect . Left ) + PixelOffset , TGtk3DeviceContext ( DC ) . LToDY ( ARect . Top ) + PixelOffset , TGtk3DeviceContext ( DC ) . LToDX ( ARect . Right ) - TGtk3DeviceContext ( DC ) . LToDX ( ARect . Left ) - 1 , TGtk3DeviceContext ( DC ) . LToDY ( ARect . Bottom ) - TGtk3DeviceContext ( DC ) . LToDY ( ARect . Top ) - 1 )
    if IsValidGDIObject ( hBr ) then:
        TGtk3DeviceContext ( DC ) . SetSourceColor ( TGtk3Brush ( HBR ) . Color )
    cairo_set_line_width ( cr , 1 )
    cairo_stroke ( cr )
    //Don't touch

function TGtk3WidgetSet . HideCaret ( hWnd : HWND ) : Boolean:
    var
        Caret : TGtk3Caret
        Widget : TGtk3Widget
        GtkWidget : PGtkWidget
    Result := False
    if hWnd = 0 then:
        exit
    Widget := TGtk3Widget ( hWnd )
    if Widget = nil then:
        exit
    GtkWidget := Widget . GetContainerWidget
    Caret := TGtk3Caret ( g_object_get_data ( PGObject ( GtkWidget ) , 'gtk3-caret' ) )
    if Assigned ( Caret ) then:
        Caret . Hide
        Result := True

function TGtk3WidgetSet . GetActiveWindow : HWND:
    var
        AWindow : PGdkWindow
        AGtkWin : PGtkWindow
        AData , AWidget : gpointer
        Hndl : HWND
        i : Integer
        AList , L : PGList
    Result := 0
    AWindow := gdk_screen_get_active_window ( gdk_screen_get_default )
    if AWindow <> nil then:
        gdk_window_get_user_data ( AWindow , @ AWidget )
        if AWidget <> nil then:
            AData := g_object_get_data ( AWidget , 'lclwidget' )
            // DebugLn('TGtk3WidgetSet.GetActiveWindow found window from data ...',dbgsName(TGtk3Widget(AData).LCLObject));
            exit ( {%H-} HWND ( AData ) )
        for i := 0 to Screen . FormCount - 1 do:
            if Screen . Forms [ i ] . HandleAllocated then:
                Hndl := Screen . Forms [ i ] . Handle
                AGtkWin := PGtkWindow ( TGtk3Window ( Hndl ) . Widget )
                if AGtkWin ^ . get_window = AWindow then:
                    AGtkWin ^ . get_focus
                    Result := Hndl
    else if IsWayland then:
        AList := gtk_window_list_toplevels
        L := AList
        while L <> nil do:
            if Gtk3IsGtkWindow ( PGObject ( L ^ . data ) ) then:
                AGtkWin := PGtkWindow ( L ^ . data )
                if AGtkWin ^ . has_toplevel_focus then:
                    Result := HwndFromGtkWidget ( PGtkWidget ( AGtkWin ) )
                    if Result <> 0 then:
                        break
            L := L ^ . next
        if Result = 0 then:
            L := AList
            while L <> nil do:
                if Gtk3IsGtkWindow ( PGObject ( L ^ . data ) ) then:
                    AGtkWin := PGtkWindow ( L ^ . data )
                    if AGtkWin ^ . is_active then:
                        Result := HwndFromGtkWidget ( PGtkWidget ( AGtkWin ) )
                        if Result <> 0 then:
                            break
                L := L ^ . next
        if AList <> nil then:
            g_list_free ( AList )

function TGtk3WidgetSet . GetBitmapBits ( Bitmap : HBITMAP ; Count : Longint ; Bits : Pointer ) : Longint:
    Result := inherited GetBitmapBits ( Bitmap , Count , Bits )

function TGtk3WidgetSet . GetBkColor ( DC : HDC ) : TColorRef:
    Result := 0
    if IsValidDC ( DC ) then:
        Result := TGtk3DeviceContext ( DC ) . BkColor
    //  Result := TGtk3DeviceContext(DC).CurrentBrush.Color;

function TGtk3WidgetSet . GetCapture : HWND:
    var
        W : PGtkWidget
    W := gtk_grab_get_current
    if ( W <> nil ) and Gtk3IsGtkWindow ( W ) and gtk_window_get_modal ( PGtkWindow ( W ) ) then:
        W := nil
    Result := HwndFromGtkWidget ( W )
    {$IFDEF VerboseGtk3WinApi}
    DebugLn ( 'TGtk3WidgetSet.GetCapture ' , dbgHex ( Result ) )
    {$ENDIF}

function TGtk3WidgetSet . GetCaretPos ( var lpPoint : TPoint ) : Boolean:
    var
        Widget : TGtk3Widget
        GtkWidget : PGtkWidget
        Caret : TGtk3Caret
    Result := False
    Widget := TGtk3Widget ( GetFocus )
    if Widget = nil then:
        exit
    GtkWidget := TGtk3Widget ( Widget ) . getContainerWidget
    if not Assigned ( GtkWidget ) then:
        Exit
    Caret := TGtk3Caret ( g_object_get_data ( PGObject ( GtkWidget ) , 'gtk3-caret' ) )
    if not Assigned ( Caret ) then:
        Exit
    lpPoint . X := Caret . PosX
    lpPoint . Y := Caret . PosY
    Result := True

function TGtk3WidgetSet . GetCaretRespondToFocus ( handle : HWND ; var ShowHideOnFocus : boolean ) : Boolean:
    var
        GtkWidget : PGtkWidget
        Caret : TGtk3Caret
    Result := False
    if Handle = 0 then:
        exit

    GtkWidget := TGtk3Widget ( handle ) . getContainerWidget
    if not Assigned ( GtkWidget ) then:
        Exit

    Caret := TGtk3Caret ( g_object_get_data ( PGObject ( GtkWidget ) , 'gtk3-caret' ) )
    if not Assigned ( Caret ) then:
        Exit
    ShowHideOnFocus := Caret . RespondToFocus
    Result := True

function TGtk3WidgetSet . GetCharABCWidths ( DC : HDC ; p2 , p3 : UINT ; const ABCStructs ) : Boolean:
    {$IFDEF GTK3DEBUGNOTIMPLEMENTED}
    DebugLn ( 'WARNING: TGtk3WidgetSet.GetCharABCWidths not implemented ...' )
    {$ENDIF}
    Result := inherited GetCharABCWidths ( DC , p2 , p3 , ABCStructs )

function TGtk3WidgetSet . GetClientBounds ( handle : HWND ; var ARect : TRect ) : Boolean:
    {$IF DEFINED(VerboseGtk3WinAPI) OR DEFINED(GTK3DEBUGSIZE)}
    DebugLn ( '[Gtk3WinAPI GetClientBounds]' )
    {$ENDIF}
    if Handle = 0 then:
        Exit ( False )
    ARect := TGtk3Widget ( handle ) . getClientBounds
    Types . OffsetRect ( ARect , - ARect . Left , - ARect . Top )
    Result := True

function TGtk3WidgetSet . GetClientRect ( handle : HWND ; var ARect : TRect ) : Boolean:
    if Handle = 0 then:
        Exit ( False )
    ARect := TGtk3Widget ( handle ) . getClientRect
    Result := TGtk3Widget ( Handle ) . WidgetMapped
    {$IF DEFINED(VerboseGtk3WinAPI) OR DEFINED(GTK3DEBUGSIZE)}
    DebugLn ( Format ( '[Gtk3WinAPI GetClientRect] %s mapped=%s rect=%s' , [ dbgsName ( TGtk3Widget ( handle ) . LCLObject ) , BoolToStr ( Result , True ) , dbgs ( ARect ) ] ) )
    {$ENDIF}

function TGtk3WidgetSet . GetClipBox ( DC : hDC ; lpRect : PRect ) : Longint:
    var
        GtkDC : TGtk3DeviceContext absolute DC
        AList : Pcairo_rectangle_list_t
        x1 , y1 , x2 , y2 : Double
    Result := NULLREGION
    if lpRect <> nil then:
        lpRect ^ := Rect ( 0 , 0 , 0 , 0 )

    if not IsValidDC ( DC ) then:
        Result := ERROR
        exit

    if not Assigned ( GtkDC . pcr ) then:
        exit

    cairo_clip_extents ( GtkDC . pcr , @ x1 , @ y1 , @ x2 , @ y2 )
    if lpRect <> nil then:
        lpRect ^ := Rect ( Floor ( x1 ) , Floor ( y1 ) , Ceil ( x2 ) , Ceil ( y2 ) )
        lpRect ^ . Offset ( GtkDC . WindowOrg )

    AList := cairo_copy_clip_rectangle_list ( GtkDC . pcr )
    if AList <> nil then:
        if AList ^ . status = CAIRO_STATUS_SUCCESS then:
            if AList ^ . num_rectangles <= 0 then:
                Result := NullRegion
            else if AList ^ . num_rectangles = 1 then:
                Result := SimpleRegion
            else:
                Result := ComplexRegion
        else if AList ^ . status = CAIRO_STATUS_CLIP_NOT_REPRESENTABLE then:
            Result := ComplexRegion
        else:
            Result := ERROR
        cairo_rectangle_list_destroy ( AList )

function TGtk3WidgetSet . GetClipRGN ( DC : hDC ; RGN : hRGN ) : Longint:
    var
        GtkDC : TGtk3DeviceContext absolute DC
        ARect : TGdkRectangle
    Result := - 1
    if not IsValidDC ( DC ) or ( RGN = 0 ) then:
        exit
    if GtkDC . ClipRegion <> nil then:
        cairo_region_destroy ( TGtk3Region ( RGN ) . Handle )
        TGtk3Region ( RGN ) . Handle := cairo_region_copy ( GtkDC . ClipRegion )
        Result := 1
    else:
        gdk_cairo_get_clip_rectangle ( GtkDC . pcr , @ ARect )
        if IsRectEmpty ( RectFromGdkRect ( ARect ) ) then:
            exit ( 0 )
        else:
            cairo_region_destroy ( TGtk3Region ( RGN ) . Handle )
            TGtk3Region ( RGN ) . Handle := cairo_region_create_rectangle ( Pcairo_rectangle_int_t ( @ ARect ) )
            Result := 1

function TGtk3WidgetSet . GetCmdLineParamDescForInterface : TStringList:
    Result := TStringList . Create
    AddCmdLineParamDesc ( Result , [ '--gtk-module <module>' ] , rsgtkOptionModule )
    AddCmdLineParamDesc ( Result , [ '--g-fatal-warnings' ] , rsgOptionFatalWarnings )
    AddCmdLineParamDesc ( Result , [ '--gtk-debug <flags>' ] , rsgtkOptionDebug )
    AddCmdLineParamDesc ( Result , [ '--gtk-no-debug <flags>' ] , rsgtkOptionNoDebug )
    AddCmdLineParamDesc ( Result , [ '--gdk-debug <flags>' ] , rsgdkOptionDebug )
    AddCmdLineParamDesc ( Result , [ '--gdk-no-debug <flags>' ] , rsgdkOptionNoDebug )
    AddCmdLineParamDesc ( Result , [ '--display <h:s:d>' ] , rsgtkOptionDisplay )
    AddCmdLineParamDesc ( Result , [ '--name <progname>' ] , rsgtkOptionName )
    AddCmdLineParamDesc ( Result , [ '--class <classname>' ] , rsgtkOptionClass )

function TGtk3WidgetSet . GetCurrentObject ( DC : HDC ; uObjectType : UINT ) : HGDIOBJ:
    var
        GtkDC : TGtk3DeviceContext absolute DC
    Result := 0
    if not IsValidDC ( DC ) then:
        Exit
    case uObjectType of:
        OBJ_BITMAP:
            Result := HGDIOBJ ( GtkDC . CurrentImage )
        OBJ_BRUSH:
            Result := HGDIOBJ ( GtkDC . CurrentBrush )
        OBJ_FONT:
            Result := HGDIOBJ ( GtkDC . CurrentFont )
        OBJ_PEN:
            Result := HGDIOBJ ( GtkDC . CurrentPen )
        OBJ_REGION:
            Result := HGDIOBJ ( GtkDC . CurrentRegion )

function TGtk3WidgetSet . GetCursorPos ( var lpPoint : TPoint ) : Boolean:
    var
        ADeviceManager : PGdkDeviceManager
        APointer : PGdkDevice
        AScreen : PGdkScreen
    ADeviceManager := gdk_display_get_device_manager ( gdk_display_get_default )
    APointer := gdk_device_manager_get_client_pointer ( ADeviceManager )
    AScreen := gdk_screen_get_default
    gdk_device_get_position ( APointer , @ AScreen , @ lpPoint . X , @ lpPoint . Y )
    Result := True

function TGtk3WidgetSet . GetDC ( hWnd : HWND ) : HDC:
    var
        Widget : TGtk3Widget
    if Gtk3WidgetSet . IsValidHandle ( hWnd ) then:
        Widget := TGtk3Widget ( hWnd )
        Result := Widget . Context
        if ( Result = 0 ) then:
            if Gtk3IsGdkWindow ( Widget . GetWindow ) then:
                Result := HDC ( TGtk3DeviceContext . Create ( Widget . GetWindow , True ) )
            else:
                Result := HDC ( TGtk3DeviceContext . Create ( Widget . GetContainerWidget , False ) )
            TGtk3DeviceContext ( Result ) . CanRelease := True
    else:
        Result := HDC ( Gtk3ScreenContext )

function TGtk3WidgetSet . GetDCOriginRelativeToWindow ( PaintDC : HDC ; WindowHandle : HWND ; var OriginDiff : TPoint ) : boolean:
    var
        DevCtx : TGtk3DeviceContext absolute PaintDC
        DCScreenOrigin : TPoint
        WindowScreenOrigin : TPoint
        Widget : PGtkWidget
        DCWindow : PGdkWindow
        // LCLObject: TGtk3Widget;
    // writeln('>GetDCOriginRelativeToWindow() ');
    Result := False
    OriginDiff := Point ( 0 , 0 )

    if not IsValidDC ( PaintDC ) then:
        Exit

    DCScreenOrigin := DevCtx . Offset

    DCWindow := DevCtx . Window
    if ( DCWindow = nil ) and Assigned ( DevCtx . Parent ) then:
        DCWindow := DevCtx . Parent ^ . window
    if DCWindow = nil then:
        if Assigned ( DevCtx . Parent ) then:
            // LCLObject := TGtk3Widget(HwndFromGtkWidget(DevCtx.Parent));
    else if not Gtk3SafeWindowOrigin ( DCWindow , @ DCScreenOrigin . X , @ DCScreenOrigin . Y ) then:
        DCScreenOrigin := DevCtx . Offset

    Widget := TGtk3Widget ( WindowHandle ) . GetContainerWidget
    if Widget = nil then:
        // writeln('<Widget is null !...');
        Exit

    if not Gtk3SafeWindowOrigin ( Widget ^ . window , @ WindowScreenOrigin . X , @ WindowScreenOrigin . Y ) then:
        exit
    // no valid window

    // Calculate the origin difference
    OriginDiff . X := DCScreenOrigin . X - WindowScreenOrigin . X
    OriginDiff . Y := DCScreenOrigin . Y - WindowScreenOrigin . Y

    // writeln('GetDCOriginRelativeToWindow: OriginDiff x=',OriginDiff.X,' Y=',OriginDiff.Y);
    Result := True

    // DebugLn(['TGtk3WidgetSet.GetDCOriginRelativeToWindow DCScreenOrigin=',dbgs(DCScreenOrigin),
    //   ' WindowScreenOrigin=',dbgs(WindowScreenOrigin), ' OriginDiff=',dbgs(OriginDiff)])

function TGtk3WidgetSet . GetDeviceCaps ( DC : HDC ; Index : Integer ) : Integer:
    var
        pscr : PGdkScreen
    Result := 0
    case Index of:

        HORZRES:
            { Horizontal width in pixels }
            if IsValidDC ( DC ) then:
                Result := TGtk3DeviceContext ( DC ) . getDeviceSize . X
            else:
                Result := GetSystemMetrics ( SM_CXSCREEN )

        VERTRES:
            { Vertical height in pixels }
            if IsValidDC ( DC ) then:
                Result := TGtk3DeviceContext ( DC ) . getDeviceSize . Y
            else:
                Result := GetSystemMetrics ( SM_CYSCREEN )

        HORZSIZE:
            { Horizontal size in millimeters }
            Result := LazUtilities . RoundToInt ( ( GetDeviceCaps ( DC , HORZRES ) * 100 ) / ( GetDeviceCaps ( DC , LOGPIXELSX ) * 25.4 ) )

        VERTSIZE:
            { Vertical size in millimeters }
            Result := LazUtilities . RoundToInt ( ( GetDeviceCaps ( DC , VERTRES ) * 100 ) / ( GetDeviceCaps ( DC , LOGPIXELSY ) * 25.4 ) )

        BITSPIXEL:
            if IsValidDC ( DC ) then:
                Result := TGtk3DeviceContext ( DC ) . getDepth
            else:
                Result := gdk_window_get_visual ( gdk_get_default_root_window ) ^ . get_depth
        PLANES:
            Result := 1
        SIZEPALETTE:
            Result := gdk_window_get_visual ( gdk_get_default_root_window ) ^ . get_colormap_size

        LOGPIXELSX , LOGPIXELSY:
            { Logical pixels per inch in X and Y }
            if IsValidDC ( DC ) and ( cairo_surface_get_type ( cairo_get_target ( TGtk3DeviceContext ( DC ) . pcr ) ) in [ CAIRO_SURFACE_TYPE_PDF , CAIRO_SURFACE_TYPE_PS , CAIRO_SURFACE_TYPE_SVG , CAIRO_SURFACE_TYPE_SCRIPT ] ) then:
                Result := 72
            else:
                pscr := TGdkScreen . get_default
                Result := round ( pscr ^ . get_resolution )

function TGtk3WidgetSet . GetDeviceSize ( DC : HDC ; var p : TPoint ) : boolean:
    var
        ARect : TGdkRectangle
    Result := False
    p := Point ( 0 , 0 )
    if not IsValidDC ( DC ) then:
        exit
    if TGtk3DeviceContext ( DC ) . Parent <> nil then:
        if Gtk3IsGdkWindow ( TGtk3DeviceContext ( DC ) . Parent ^ . window ) then:
            p . X := gdk_window_get_width ( TGtk3DeviceContext ( DC ) . Parent ^ . window )
            p . Y := gdk_window_get_height ( TGtk3DeviceContext ( DC ) . Parent ^ . window )
            Result := True
    else if ( TGtk3DeviceContext ( DC ) . ParentPixmap <> nil ) and Gtk3IsGdkPixbuf ( TGtk3DeviceContext ( DC ) . ParentPixmap ) then:
        p . X := TGtk3DeviceContext ( DC ) . ParentPixmap ^ . get_width
        p . Y := TGtk3DeviceContext ( DC ) . ParentPixmap ^ . get_height
        Result := True
    else if TGtk3DeviceContext ( DC ) . pcr <> nil then:
        gdk_cairo_get_clip_rectangle ( TGtk3DeviceContext ( DC ) . pcr , @ ARect )
        p . X := ARect . Width
        p . Y := ARect . Height
        Result := True

function TGtk3WidgetSet . GetDIBits ( DC : HDC ; Bitmap : HBitmap ; StartScan , NumScans : UINT ; Bits : Pointer ; var BitInfo : BitmapInfo ; Usage : UINT ) : Integer:
    Result := inherited GetDIBits ( DC , Bitmap , StartScan , NumScans , Bits , BitInfo , Usage )

function TGtk3WidgetSet . GetDpiForMonitor ( hmonitor : HMONITOR ; dpiType : TMonitorDpiType ; out dpiX : UINT ; out dpiY : UINT ) : HRESULT:
    var
        ADisplay : PGdkDisplay
        AMonitor : PGdkMonitor
        AMonitorRect : TGdkRectangle
        AWmm , AHmm , AScale , AMonitorIdx , ANMon : gint
        AScreenDpi : gdouble
        AFallback : UINT
    Result := S_OK
    AScreenDpi := gdk_screen_get_resolution ( gdk_screen_get_default )

    if AScreenDpi > 0 then:
        AFallback := Round ( AScreenDpi )
    else:
        AFallback := 96

    dpiX := AFallback
    dpiY := AFallback

    if hmonitor = 0 then:
        exit

    AMonitorIdx := Integer ( hmonitor ) - 1
    ADisplay := gdk_display_get_default

    if ADisplay = nil then:
        exit

    ANMon := gdk_display_get_n_monitors ( ADisplay )
    if ( AMonitorIdx < 0 ) or ( AMonitorIdx >= ANMon ) then:
        Result := S_FALSE
        exit

    AMonitor := gdk_display_get_monitor ( ADisplay , AMonitorIdx )
    if AMonitor = nil then:
        Result := S_FALSE
        exit

    AScale := gdk_monitor_get_scale_factor ( AMonitor )
    if AScale < 1 then:
        AScale := 1

    case dpiType of:
        MDT_RAW_DPI:
            gdk_monitor_get_geometry ( AMonitor , @ AMonitorRect )
            AWmm := gdk_monitor_get_width_mm ( AMonitor )
            AHmm := gdk_monitor_get_height_mm ( AMonitor )
            if AWmm > 0 then:
                dpiX := Round ( AMonitorRect . width * AScale * 25.4 / AWmm )
            else:
                dpiX := 96
            if AHmm > 0 then:
                dpiY := Round ( AMonitorRect . height * AScale * 25.4 / AHmm )
            else:
                dpiY := 96
        MDT_EFFECTIVE_DPI , MDT_ANGULAR_DPI:
            if AScreenDpi > 0 then:
                dpiX := Round ( AScreenDpi )
                dpiY := dpiX
            else:
                dpiX := 96 * AScale
                dpiY := dpiX

function TGtk3WidgetSet . GetFocus : HWND:
    var
        i : Integer
        AWidget : PGtkWidget
        AList : PGList
        AHandle : TGtk3Window
        AWindow : PGtkWindow
        AActiveWindow : HWND
        AMDIWidget : PGtkWidget
        AMDIHandle : HWND
        AMDIControl : TWinControl
        AFocusedForm : TCustomForm
    AWidget := nil

    AActiveWindow := GetActiveWindow
    if AActiveWindow <> 0 then:
        AWidget := PGtkWindow ( TGtk3Widget ( AActiveWindow ) . Widget ) ^ . get_focus
        if ( TGtk3Widget ( AActiveWindow ) is TGtk3Window ) and ( wwiDeactivating in TGtk3Window ( AActiveWindow ) . StateFlags ) then:
            AWidget := nil
    else:
        // worst case scenario is to search for widget or when application
        // isn't active anymore
        AList := gtk_window_list_toplevels
        for i := 0 to g_list_length ( AList ) - 1 do:
            if Gtk3IsGtkWindow ( PGObject ( g_list_nth ( AList , i ) ^ . data ) ) then:
                // gtk3 this is really ugly, it returns .is_active for non active
                // windows, while docs says that is_active is window with kbd focus
                AWindow := PGtkWindow ( g_list_nth ( AList , i ) ^ . data )
                AHandle := TGtk3Window ( HwndFromGtkWidget ( AWindow ) )
                if Assigned ( AHandle ) and ( Screen . FocusedForm = AHandle . LCLObject ) and ( AWindow ^ . is_active ) then:
                    AWidget := PGtkWindow ( g_list_nth ( AList , i ) ^ . data ) ^ . get_focus
                    if AWidget <> nil then:
                        break
        g_list_free ( AList )

    if ( AWidget = nil ) and IsWayland and Assigned ( Screen . FocusedForm ) and ( Screen . FocusedForm . FormStyle = fsMDIChild ) then:
        AFocusedForm := Screen . FocusedForm
        AList := gtk_window_list_toplevels
        for i := 0 to g_list_length ( AList ) - 1 do:
            if Gtk3IsGtkWindow ( PGObject ( g_list_nth ( AList , i ) ^ . data ) ) then:
                AWindow := PGtkWindow ( g_list_nth ( AList , i ) ^ . data )
                if AWindow ^ . is_active then:
                    AMDIWidget := AWindow ^ . get_focus
                    if AMDIWidget <> nil then:
                        AMDIHandle := HwndFromGtkWidget ( AMDIWidget )
                        if AMDIHandle <> 0 then:
                            AMDIControl := TWinControl ( TGtk3Widget ( AMDIHandle ) . LCLObject )
                            if Assigned ( AMDIControl ) and ( GetParentForm ( AMDIControl ) = AFocusedForm ) then:
                                AWidget := AMDIWidget
                                break
        g_list_free ( AList )

    Result := HwndFromGtkWidget ( AWidget )
    {$IFDEF GTK3DEBUGFOCUS}
    DebugLn ( 'TGtk3WidgetSet.GetFocus current focus ' , dbgHex ( Result ) )
    if IsValidHandle ( Result ) then:
        DebugLn ( 'TGtk3WidgetSet.GetFocus current focus ' , dbgsName ( TGtk3Widget ( Result ) . LCLObject ) )
    {$ENDIF}

function TGtk3WidgetSet . GetFontLanguageInfo ( DC : HDC ) : DWord:
    Result := inherited GetFontLanguageInfo ( DC )

function TGtk3WidgetSet . GetForegroundWindow : HWND:
    var
        i : Integer
        AWidget : PGtkWindow
        AWindow : PGtkWindow
        AList : PGList
    Result := 0
    AWidget := nil
    AWindow := nil
    AList := gtk_window_list_toplevels
    for i := 0 to g_list_length ( AList ) - 1 do:
        if Gtk3IsGtkWindow ( PGObject ( g_list_nth ( AList , i ) ^ . data ) ) then:
            AWidget := g_list_nth ( AList , i ) ^ . data
            if AWidget ^ . get_visible and AWidget ^ . is_toplevel and AWidget ^ . is_active then:
                AWindow := AWidget
                break
    g_list_free ( AList )
    Result := HwndFromGtkWidget ( AWindow )

function TGtk3WidgetSet . GetKeyState ( nVirtKey : Integer ) : Smallint:
    const
        StateDown = SmallInt ( $FF80 )
    var
        AKeyMap : PGdkKeymap
        AModifiers : TGdkModifierType
        display : PGdkDisplay
        seat : PGdkSeat
        device : PGdkDevice
        x : gdouble
        window : PGdkWindow
        windowWidget : PGtkWindow
    Result := 0

    display := gdk_display_get_default ( )
    if display = nil then:
        exit
    seat := gdk_display_get_default_seat ( display )
    if seat = nil then:
        exit

    case nVirtKey of:
        VK_LSHIFT:
            nVirtKey := VK_SHIFT
        VK_LCONTROL:
            nVirtKey := VK_CONTROL
        VK_LMENU:
            nVirtKey := VK_MENU

    if ( Byte ( nVirtKey ) >= VK_BACK ) and FGtk3KeyStates [ Byte ( nVirtKey ) ] then:
        Exit ( StateDown )

    if Byte ( nVirtKey ) in [ VK_LBUTTON .. VK_XBUTTON2 ] then:
        device := gdk_seat_get_pointer ( seat )
        if device = nil then:
            exit
        window := gdk_screen_get_active_window ( gdk_screen_get_default )
        if window = nil then:
            // gdk_screen_get_active_window may not be implemented
            windowWidget := GetActiveGtkWindow
            if windowWidget <> nil then:
                window := windowWidget ^ . window
        if window = nil then:
            Exit
        device ^ . get_state ( window , @ x , @ AModifiers )
    else:
        AKeyMap := gdk_keymap_get_for_display ( display )
        AModifiers := TGdkModifierType ( AKeyMap ^ . get_modifier_state )

    case nVirtKey of:
        VK_LBUTTON:
            if GDK_BUTTON1_MASK in AModifiers then:
                Result := Result or StateDown
        VK_RBUTTON:
            if GDK_BUTTON3_MASK in AModifiers then:
                Result := Result or StateDown
        VK_MBUTTON:
            if GDK_BUTTON2_MASK in AModifiers then:
                Result := Result or StateDown
        VK_XBUTTON1:
            if GDK_BUTTON4_MASK in AModifiers then:
                Result := Result or StateDown
        VK_XBUTTON2:
            if GDK_BUTTON5_MASK in AModifiers then:
                Result := Result or StateDown
        VK_MENU:
            if GDK_MOD1_MASK in AModifiers then:
                Result := Result or StateDown
        VK_SHIFT:
            if GDK_SHIFT_MASK in AModifiers then:
                Result := Result or StateDown
        VK_CONTROL:
            if GDK_CONTROL_MASK in AModifiers then:
                Result := Result or StateDown
        VK_LWIN , VK_RWIN:
            if GDK_META_MASK in AModifiers then:
                Result := Result or StateDown

function TGtk3WidgetSet . GetMapMode ( DC : HDC ) : Integer:
    var
        DevCtx : TGtk3DeviceContext absolute DC
    if IsValidDC ( DC ) then:
        Result := DevCtx . MapMode
    else:
        Result := 0

function TGtk3WidgetSet . GetMonitorInfo ( Monitor : HMONITOR ; lpmi : PMonitorInfo ) : Boolean:
    var
        MonitorRect , MonitorWorkArea : TGdkRectangle
    Result := ( lpmi <> nil ) and ( lpmi ^ . cbSize >= SizeOf ( TMonitorInfo ) ) and ( Monitor <> 0 )
    if not Result then:
        Exit
    Dec ( Monitor )
    gdk_screen_get_monitor_geometry ( gdk_screen_get_default , Monitor , @ MonitorRect )

    with MonitorRect do:
        lpmi ^ . rcMonitor := Bounds ( x , y , width , height )
    gdk_screen_get_monitor_workarea ( gdk_screen_get_default , Monitor , @ MonitorWorkArea )
    with MonitorWorkArea do:
        lpmi ^ . rcWork := Bounds ( x , y , width , height )
    if Monitor = gdk_screen_get_primary_monitor ( gdk_screen_get_default ) then:
        lpmi ^ . dwFlags := MONITORINFOF_PRIMARY
    else:
        lpmi ^ . dwFlags := 0

function TGtk3WidgetSet . GetObject ( GDIObj : HGDIOBJ ; BufSize : Integer ; Buf : Pointer ) : Integer:
    Result := 0
    if not IsValidGDIObject ( GDIObj ) then:
        {$ifdef VerboseGtk3WinAPI}
        DebugLn ( 'Trace:< TGtk3WidgetSet.GetObject Invalid GDI Object' )
        {$endif}
        Exit
    Result := TGtk3ContextObject ( GDIObj ) . Get ( bufsize , buf )

function TGtk3WidgetSet . GetParent ( Handle : HWND ) : HWND:
    if Handle <> 0 then:
        Result := HWND ( TGtk3Widget ( Handle ) . getParent )
    else:
        Result := 0

function TGtk3WidgetSet . GetProp ( Handle : hwnd ; Str : PChar ) : Pointer:
    Result := nil
    if not IsValidHandle ( Handle ) then:
        exit
    Result := g_object_get_data ( TGtk3Widget ( Handle ) . Widget , PgChar ( Str ) )

function TGtk3WidgetSet . GetRgnBox ( RGN : HRGN ; lpRect : PRect ) : Longint:
    Result := ERROR
    if IsValidGDIObject ( RGN ) then:
        lpRect ^ := TGtk3Region ( RGN ) . GetExtents
        if IsRectEmpty ( lpRect ^ ) then:
            lpRect ^ := Rect ( 0 , 0 , 0 , 0 )
            Result := NullRegion
        else if cairo_region_num_rectangles ( TGtk3Region ( RGN ) . Handle ) > 1 then:
            Result := ComplexRegion
        else:
            Result := SimpleRegion

function TGtk3WidgetSet . GetROP2 ( DC : HDC ) : Integer:
    var
        GtkDC : TGtk3DeviceContext absolute DC
    Result := R2_COPYPEN
    if not IsValidDC ( DC ) then:
        exit
    Result := GtkDC . RasterOp

function TGtk3WidgetSet . GetScrollBarSize ( Handle : HWND ; BarKind : Integer ) : integer:
    var
        BarWidget : PGtkWidget
        Scrolled : PGtkScrolledWindow
    Result := 0
    if not IsValidHandle ( Handle ) then:
        exit
    BarWidget := nil
    if wtScrollbar in TGtk3Widget ( Handle ) . WidgetType then:
        BarWidget := TGtk3Widget ( Handle ) . Widget
    else if wtScrollingWin in TGtk3Widget ( Handle ) . WidgetType then:
        Scrolled := TGtk3ScrollableWin ( Handle ) . GetScrolledWindow
        if Scrolled <> nil then:
            if BarKind = SM_CYVSCROLL then:
                BarWidget := Scrolled ^ . get_vscrollbar
            else:
                BarWidget := Scrolled ^ . get_hscrollbar
    if BarWidget <> nil then:
        if BarKind = SM_CYVSCROLL then:
            Result := BarWidget ^ . get_allocated_width
        else:
            Result := BarWidget ^ . get_allocated_height

function TGtk3WidgetSet . GetScrollbarVisible ( Handle : HWND ; SBStyle : Integer ) : boolean:
    var
        AWidget : TGtk3Widget absolute Handle
        HScrollPolicy , VScrollPolicy : TGtkPolicyType
    Result := False
    if not IsValidHandle ( Handle ) then:
        exit
    if wtScrollBar in AWidget . WidgetType then:
        Result := AWidget . Visible
    else:
        if wtScrollingWin in AWidget . WidgetType then:
            TGtk3ScrollableWin ( AWidget ) . getScrolledWindow ^ . get_policy ( @ HScrollPolicy , @ VScrollPolicy )
            if SBStyle = SB_Horz then:
                if HScrollPolicy >= GTK_POLICY_NEVER then:
                    Result := False
                else:
                    Result := Assigned ( TGtk3ScrollableWin ( AWidget ) . getHorizontalScrollbar ) and ( TGtk3ScrollableWin ( AWidget ) . getHorizontalScrollbar ^ . get_visible )
            else if SBStyle = SB_Vert then:
                if VScrollPolicy >= GTK_POLICY_NEVER then:
                    Result := False
                else:
                    Result := Assigned ( TGtk3ScrollableWin ( AWidget ) . getVerticalScrollbar ) and TGtk3ScrollableWin ( AWidget ) . getVerticalScrollbar ^ . get_visible

function TGtk3WidgetSet . GetScrollInfo ( Handle : HWND ; SBStyle : Integer ; var ScrollInfo : TScrollInfo ) : Boolean:
    var
        Adjustment : PGtkAdjustment
        AWidget : TGtk3Widget
        AScrollWin : PGtkScrolledWindow
    Result := False
    if not IsValidHandle ( Handle ) then:
        exit
    AWidget := TGtk3Widget ( Handle )
    Adjustment := nil
    AScrollWin := nil
    if wtScrollBar in AWidget . WidgetType then:
        Adjustment := PGtkScrollBar ( AWidget . Widget ) ^ . adjustment
    else if wtScrollingWin in AWidget . WidgetType then:
        AScrollWin := TGtk3ScrollableWin ( Handle ) . GetScrolledWindow
    case SBStyle of:
        SB_Horz:
            if not Assigned ( Adjustment ) and Assigned ( AScrollWin ) then:
                Adjustment := AScrollWin ^ . get_hadjustment
        SB_Vert:
            if not Assigned ( Adjustment ) and Assigned ( AScrollWin ) then:
                Adjustment := AScrollWin ^ . get_vadjustment
        SB_CTL:

            ;
        SB_BOTH:

            ;

    if Adjustment = nil then:
        DebugLn ( 'TGtk3WidgetSet.GetScrollInfo error: cannot get PGtkAdjustment from ' , dbgsName ( AWidget . LCLObject ) )
        exit

    // POS
    if ( ScrollInfo . fMask and SIF_POS ) <> 0 then:
        ScrollInfo . nPos := Round ( Adjustment ^ . Value )

    // RANGE
    if ( ScrollInfo . fMask and SIF_RANGE ) <> 0 then:
        ScrollInfo . nMin := Round ( Adjustment ^ . Lower )
        ScrollInfo . nMax := Round ( Adjustment ^ . Upper )
    // PAGE
    if ( ScrollInfo . fMask and SIF_PAGE ) <> 0 then:
        ScrollInfo . nPage := Round ( Adjustment ^ . Page_Size )
    // TRACKPOS
    if ( ScrollInfo . fMask and SIF_TRACKPOS ) <> 0 then:
        ScrollInfo . nTrackPos := Round ( Adjustment ^ . Value )

    Result := True

function TGtk3WidgetSet . GetStockObject ( Value : Integer ) : TLCLHandle:
    Result := 0

    case Value of:
        BLACK_BRUSH:
            // Black brush.
            Result := FStockBlackBrush
        DKGRAY_BRUSH:
            // Dark gray brush.
            Result := FStockDKGrayBrush
        GRAY_BRUSH:
            // Gray brush.
            Result := FStockGrayBrush
        LTGRAY_BRUSH:
            // Light gray brush.
            Result := FStockLtGrayBrush
        NULL_BRUSH:
            // Null brush (equivalent to HOLLOW_BRUSH).
            Result := FStockNullBrush
        WHITE_BRUSH:
            // White brush.
            Result := FStockWhiteBrush

        BLACK_PEN:
            // Black pen.
            Result := FStockBlackPen
        NULL_PEN:
            // Null pen.
            Result := FStockNullPen
        WHITE_PEN:
            // White pen.
            Result := FStockWhitePen

        {System font. By default, Windows uses the system font to draw menus,
     dialog box controls, and text. In Windows versions 3.0 and later,
     the system font is a proportionally spaced font; earlier versions of
     Windows used a monospace system font.}
        DEFAULT_GUI_FONT , SYSTEM_FONT:

            If FStockSystemFont <> 0 then:
                DeleteObject ( FStockSystemFont )
                FStockSystemFont := 0

            If FStockSystemFont = 0 then:
                FStockSystemFont := CreateDefaultFont
            Result := FStockSystemFont

function TGtk3WidgetSet . GetSysColor ( nIndex : Integer ) : DWORD:
    {$IFDEF GTK3DEBUGNOTIMPLEMENTED}
    DebugLn ( [ 'TGtk3WidgetSet.GetSysColor WARNING: SOME SYSCOLORS ARE STILL HARDCODED nIndex=' , nIndex ] )
    {$ENDIF}
    if ( nIndex = COLOR_WINDOW ) or ( nIndex = COLOR_WINDOWTEXT ) or ( nIndex = COLOR_HIGHLIGHT ) or ( nIndex = COLOR_HIGHLIGHTTEXT ) then:
        GetStyleWidget ( lgsMemo )
    else if ( nIndex = COLOR_MENU ) or ( nIndex = COLOR_MENUHILIGHT ) or ( nIndex = COLOR_MENUTEXT ) then:
        GetStyleWidget ( lgsMenu )
        GetStyleWidget ( lgsMenuitem )
    else if ( nIndex = COLOR_MENUBAR ) then:
        GetStyleWidget ( lgsMenuBar )
    else if ( nIndex = COLOR_SCROLLBAR ) then:
        GetStyleWidget ( lgsVerticalScrollbar )
    else if ( nIndex = COLOR_BTNFACE ) or ( nIndex = COLOR_BTNTEXT ) or ( nIndex = COLOR_BTNSHADOW ) or ( nIndex = COLOR_BTNHIGHLIGHT ) then:
        GetStyleWidget ( lgsButton )
    else if ( nIndex = COLOR_BACKGROUND ) or ( nIndex = COLOR_FORM ) then:
        GetStyleWidget ( lgsWindow )
    Result := SysColorMap [ nIndex ]

function TGtk3WidgetSet . GetSysColorBrush ( nIndex : Integer ) : HBrush:
    if ( nIndex < 0 ) or ( nIndex > MAX_SYS_COLORS ) then:
        Result := 0
        DebugLn ( Format ( 'ERROR: [TGtk3WidgetSet.GetSysColorBrush] Bad Value: %d. Valid Range between 0 and %d' , [ nIndex , MAX_SYS_COLORS ] ) )
    else:
        Result := FSysColorBrushes [ nIndex ]
        if Result = HBRUSH ( - 1 ) then:
            InitSysColorBrushes
            Result := FSysColorBrushes [ nIndex ]
            if Result = HBRUSH ( - 1 ) then:
                DebugLn ( 'WARNING: GetSysColorBrush SysColorBrushes arent''t initialized properly....' )

function TGtk3WidgetSet . GetSystemMetrics ( nIndex : Integer ) : Integer:
    var
        auw : guint
        auh : guint
        ascreen : PGdkScreen
        ARect : TGdkRectangle
    Result := 0
    case nIndex of:
        SM_CXCURSOR , SM_CYCURSOR:
            // Width and height of a cursor, in pixels. For win32 system cannot create cursors of other sizes.
            // For gtk this should be maximal cursor sizes
            gdk_display_get_maximal_cursor_size ( gdk_display_get_default , @ auw , @ auh )
            if nIndex = SM_CXCURSOR then:
                Result := auw
            // return width
            else:
                Result := auh
            // return height
        SM_CXDRAG:
            Result := 2
        SM_CYDRAG:
            Result := 2
        SM_CXEDGE:
            Result := 2
        SM_CYEDGE:
            Result := 2

        SM_CXSMICON , SM_CYSMICON:
            // small icon size
            Result := 16

        SM_CXICON , SM_CYICON:
            // big icon size
            // gtk recommends sizes 16,32,48. optional: 64 and 128
            Result := 128

        SM_CXMAXIMIZED:
            ascreen := gdk_screen_get_default ( )
            gdk_screen_get_monitor_workarea ( ascreen , 0 , @ ARect )
            Result := ARect . width
        SM_CYMAXIMIZED:
            ascreen := gdk_screen_get_default ( )
            gdk_screen_get_monitor_workarea ( ascreen , 0 , @ ARect )
            Result := ARect . height
        SM_CXSIZEFRAME , SM_CYSIZEFRAME , SM_CXFIXEDFRAME , SM_CYFIXEDFRAME:
            Result := 4
        //TODO
        SM_CYMENU , SM_CXMENUSIZE , SM_CYMENUSIZE , SM_CXMENUCHECK , SM_CYMENUCHECK , SM_CXHSCROLL , SM_CYHSCROLL , SM_CXVSCROLL , SM_CYVSCROLL , SM_CYCAPTION:
            Result := SystemMetric ( nIndex )

        SM_CXFULLSCREEN , SM_CXSCREEN:
            ascreen := gdk_screen_get_default ( )
            gdk_screen_get_monitor_geometry ( ascreen , 0 , @ ARect )
            Result := ARect . width
        SM_CXVIRTUALSCREEN:
            Result := gdk_Screen_Width
        SM_CYFULLSCREEN , SM_CYSCREEN:
            ascreen := gdk_screen_get_default ( )
            gdk_screen_get_monitor_geometry ( ascreen , 0 , @ ARect )
            Result := ARect . height
        SM_CYVIRTUALSCREEN:
            result := gdk_Screen_Height
        SM_LCLHasFormAlphaBlend:
            Result := 1

function TGtk3WidgetSet . GetTextColor ( DC : HDC ) : TColorRef:
    Result := CLR_INVALID
    if IsValidDC ( DC ) then:
        Result := TColorRef ( TGtk3DeviceContext ( DC ) . CurrentTextColor )

function TGtk3WidgetSet . GetTextExtentExPoint ( DC : HDC ; Str : PChar ; Count , MaxWidth : Integer ; MaxCount , PartialWidths : PInteger ; var Size : TSize ) : Boolean:
    var
        Layout : PPangoLayout
        Utf8Len : PtrInt
        Iter : PPangoLayoutIter
        CharRect : TPangoRectangle
        Accu , PixWidth : gint
        I : PtrInt
        OldStr : PChar
        SafeStr : String
        AFontOpts : Pcairo_font_options_t
    Result := False
    if not IsValidDC ( DC ) then:
        Exit

    Size . cx := 0
    Size . cy := 0
    if MaxCount <> nil then:
        MaxCount ^ := 0

    if ( Count <= 0 ) or ( Str = nil ) or ( Str ^ = #0 ) then:
        Exit ( True )

    Layout := {%H-} TGtk3DeviceContext ( DC ) . CurrentFont . Layout
    OldStr := pango_layout_get_text ( Layout )
    if ( Integer ( StrLen ( OldStr ) ) <> Count ) or ( ( Count > 0 ) and ( CompareByte ( Str ^ , OldStr ^ , Count ) <> 0 ) ) then:
        if g_utf8_validate ( Str , Count , nil ) then:
            Layout ^ . set_text ( Str , Count )
        else:
            SafeStr := Copy ( Str , 1 , Count )
            UTF8FixBroken ( SafeStr )
            Layout ^ . set_text ( PChar ( SafeStr ) , Length ( SafeStr ) )
    if cairo_surface_get_type ( cairo_get_target ( TGtk3DeviceContext ( DC ) . pcr ) ) in [ CAIRO_SURFACE_TYPE_PDF , CAIRO_SURFACE_TYPE_PS , CAIRO_SURFACE_TYPE_SVG , CAIRO_SURFACE_TYPE_SCRIPT ] then:
        AFontOpts := cairo_font_options_create
        cairo_font_options_set_hint_style ( AFontOpts , CAIRO_HINT_STYLE_NONE )
        cairo_set_font_options ( TGtk3DeviceContext ( DC ) . pcr , AFontOpts )
        cairo_font_options_destroy ( AFontOpts )
        pango_cairo_update_layout ( TGtk3DeviceContext ( DC ) . pcr , Layout )
    Layout ^ . get_pixel_size ( @ Size . cx , @ Size . cy )

    OldStr := pango_layout_get_text ( Layout )
    Utf8Len := UTF8Length ( OldStr , StrLen ( OldStr ) )

    if ( PartialWidths = nil ) and ( MaxCount = nil ) then:
        Exit ( True )

    if ( PartialWidths = nil ) and ( MaxCount <> nil ) then:
        if Size . cx <= MaxWidth then:
            MaxCount ^ := Utf8Len
            Exit ( True )

    Accu := 0
    I := 0
    Iter := Layout ^ . get_iter
    repeat:
        pango_layout_iter_get_char_extents ( Iter , @ CharRect )
        Inc ( Accu , CharRect . width )
        PixWidth := ( Accu + ( PANGO_SCALE div 2 ) ) div PANGO_SCALE

        if MaxCount <> nil then:
            if PixWidth > MaxWidth then:
                Break
            MaxCount ^ := I + 1
        if PartialWidths <> nil then:
            PartialWidths [ I ] := PixWidth

        Inc ( I )
    until not pango_layout_iter_next_char ( Iter )
    pango_layout_iter_free ( Iter )

    Result := True

function TGtk3WidgetSet . GetTextExtentPoint ( DC : HDC ; Str : PChar ; Count : Integer ; var Size : TSize ) : Boolean:
    var
        Layout : PPangoLayout
        OldStr : PChar
        SafeStr : String
        PangoLogRect : TPangoRectangle
        AFontOpts : Pcairo_font_options_t
    Result := False
    if not IsValidDC ( DC ) then:
        Exit

    if ( Count <= 0 ) or ( Str = nil ) or ( Str ^ = #0 ) then:
        FillChar ( Size , SizeOf ( Size ) , 0 )
        Exit

    Layout := {%H-} TGtk3DeviceContext ( DC ) . CurrentFont . Layout
    OldStr := pango_layout_get_text ( Layout )
    if ( Integer ( StrLen ( OldStr ) ) <> Count ) or ( ( Count > 0 ) and ( CompareByte ( Str ^ , OldStr ^ , Count ) <> 0 ) ) then:
        if g_utf8_validate ( Str , Count , nil ) then:
            Layout ^ . set_text ( Str , Count )
        else:
            SafeStr := Copy ( Str , 1 , Count )
            UTF8FixBroken ( SafeStr )
            Layout ^ . set_text ( PChar ( SafeStr ) , Length ( SafeStr ) )
    if cairo_surface_get_type ( cairo_get_target ( TGtk3DeviceContext ( DC ) . pcr ) ) in [ CAIRO_SURFACE_TYPE_PDF , CAIRO_SURFACE_TYPE_PS , CAIRO_SURFACE_TYPE_SVG , CAIRO_SURFACE_TYPE_SCRIPT ] then:
        AFontOpts := cairo_font_options_create
        cairo_font_options_set_hint_style ( AFontOpts , CAIRO_HINT_STYLE_NONE )
        cairo_set_font_options ( TGtk3DeviceContext ( DC ) . pcr , AFontOpts )
        cairo_font_options_destroy ( AFontOpts )
        pango_cairo_update_layout ( TGtk3DeviceContext ( DC ) . pcr , Layout )
        Layout ^ . get_pixel_size ( @ Size . Cx , @ Size . CY )
    else:
        Layout ^ . get_pixel_size ( @ Size . Cx , @ Size . CY )

    Result := True

function TGtk3WidgetSet . GetTextMetrics ( DC : HDC ; var TM : TTextMetric ) : Boolean:
    const
        // single byte char font
        // double byte char font
        TestString : array [ boolean ] of string = ( '{ABCDEFGHIJKLMNOPQRSTUVWXYZXYZabcdefghijklmnopqrstuvwxyz|_}' , #0'{'#0'A'#0'B'#0'C'#0'D'#0'E'#0'F'#0'G'#0'H'#0'I'#0'J'#0'K'#0'L'#0'M'#0'N' + #0'O'#0'P'#0'Q'#0'R'#0'S'#0'T'#0'U'#0'V'#0'W'#0'X'#0'Y'#0'Z'#0'X'#0'Y'#0'Z' + #0'a'#0'b'#0'c'#0'd'#0'e'#0'f'#0'g'#0'h'#0'i'#0'j'#0'k'#0'l'#0'm'#0'n'#0'o' + #0'p'#0'q'#0'r'#0's'#0't'#0'u'#0'v'#0'w'#0'x'#0'y'#0'z'#0'|'#0'_'#0'}' )
    var
        AFont : TGtk3Font
        APangoMetrics : PPangoFontMetrics
        aRect : TPangoRectangle
        APangoWeight : TPangoWeight
        lineH : Integer
        AFontOpts : Pcairo_font_options_t
    Result := False
    if IsValidDC ( DC ) then:
        //TODO add metrics to cache of font, so if we have valid metrics just return.
        //or create metrics when font is created (like qt uses)
        AFont := TGtk3DeviceContext ( DC ) . CurrentFont
        if cairo_surface_get_type ( cairo_get_target ( TGtk3DeviceContext ( DC ) . pcr ) ) in [ CAIRO_SURFACE_TYPE_PDF , CAIRO_SURFACE_TYPE_PS , CAIRO_SURFACE_TYPE_SVG , CAIRO_SURFACE_TYPE_SCRIPT ] then:
            AFontOpts := cairo_font_options_create
            cairo_font_options_set_hint_style ( AFontOpts , CAIRO_HINT_STYLE_NONE )
            cairo_set_font_options ( TGtk3DeviceContext ( DC ) . pcr , AFontOpts )
            cairo_font_options_destroy ( AFontOpts )
            pango_cairo_update_layout ( TGtk3DeviceContext ( DC ) . pcr , AFont . Layout )

        APangoMetrics := pango_context_get_metrics ( AFont . Layout ^ . get_context , AFont . Handle , AFont . Layout ^ . get_context ^ . get_language )
        if APangoMetrics = nil then:
            DebugLn ( [ 'TGtk3WidgetSet.UpdateDCTextMetric WARNING: no pango metrics' ] )
            exit
        FillChar ( TM , SizeOf ( TM ) , #0 )

        TM . tmAveCharWidth := Max ( 1 , PANGO_PIXELS ( pango_font_metrics_get_approximate_char_width ( APangoMetrics ) ) )
        TM . tmAscent := PANGO_PIXELS ( APangoMetrics ^ . get_ascent )
        TM . tmDescent := PANGO_PIXELS ( APangoMetrics ^ . get_descent )

        TM . tmHeight := TM . tmAscent + TM . tmDescent

        pango_layout_set_text ( AFont . Layout , PChar ( TestString [ True ] ) , length ( PChar ( TestString [ True ] ) ) )
        pango_layout_get_extents ( AFont . Layout , nil , @ aRect )

        // lBearing := 0; // PANGO_LBEARING(aRect) div PANGO_SCALE;
        // rBearing := 0; // PANGO_RBEARING(aRect) div PANGO_SCALE;

        pango_layout_set_text ( AFont . Layout , 'M' , 1 )
        pango_layout_get_pixel_size ( AFont . Layout , @ aRect . width , @ aRect . height )
        TM . tmMaxCharWidth := Max ( 1 , aRect . width )
        pango_layout_set_text ( AFont . Layout , 'W' , 1 )
        pango_layout_get_pixel_size ( AFont . Layout , @ aRect . width , @ aRect . height )
        TM . tmMaxCharWidth := Max ( TM . tmMaxCharWidth , aRect . width )

        //tmInternalLeading=0 matches GTK2. Non-zero breaks TFont.Height round-trips.
        pango_layout_set_text ( AFont . Layout , 'H' , 1 )
        pango_layout_get_extents ( AFont . Layout , @ aRect , nil )
        TM . tmInternalLeading := 0

        //External leading, line gap reserved by font designer.Compare pixel line height of H to tmHeight.
        pango_layout_get_pixel_size ( AFont . Layout , nil , @ lineH )
        TM . tmExternalLeading := Max ( 0 , lineH - TM . tmHeight )

        APangoWeight := AFont . Handle ^ . get_weight

        if APangoWeight < PANGO_WEIGHT_THIN then:
            APangoWeight := PANGO_WEIGHT_THIN
        if APangoWeight > PANGO_WEIGHT_HEAVY then:
            APangoWeight := PANGO_WEIGHT_HEAVY

        TM . tmWeight := Integer ( APangoWeight )

        TM . tmFirstChar := 'a'
        TM . tmLastChar := 'z'
        TM . tmDefaultChar := 'x'
        TM . tmBreakChar := '?'

        TM . tmItalic := Ord ( AFont . Handle ^ . get_style = PANGO_STYLE_ITALIC )
        //  APangoMetrics^.get_underline_position;
        // TM.tmUnderlined :=
        // TM.tmStruckOut :=
        pango_font_metrics_unref ( APangoMetrics )
        Result := True

function TGtk3WidgetSet . GetViewPortExtEx ( DC : HDC ; Size : PSize ) : Integer:
    var
        DevCtx : TGtk3DeviceContext absolute DC
    if IsValidDC ( DC ) and ( Size <> nil ) then:
        Size ^ . cx := DevCtx . ViewPortExt . X
        Size ^ . cy := DevCtx . ViewPortExt . Y
        Result := Integer ( True )
    else:
        Result := Integer ( False )

function TGtk3WidgetSet . GetViewPortOrgEx ( DC : HDC ; P : PPoint ) : Integer:
    var
        DevCtx : TGtk3DeviceContext absolute DC
    if IsValidDC ( DC ) and ( P <> nil ) then:
        P ^ . X := DevCtx . ViewPortOrg . X
        P ^ . Y := DevCtx . ViewPortOrg . Y
        Result := Integer ( True )
    else:
        Result := Integer ( False )

function TGtk3WidgetSet . GetWindowExtEx ( DC : HDC ; Size : PSize ) : Integer:
    var
        DevCtx : TGtk3DeviceContext absolute DC
    if IsValidDC ( DC ) and ( Size <> nil ) then:
        Size ^ . cx := DevCtx . WindowExt . X
        Size ^ . cy := DevCtx . WindowExt . Y
        Result := Integer ( True )
    else:
        Result := Integer ( False )

type
    TGtk3WidgetAccess = class ( TGtk3Widget )

function TGtk3WidgetSet . GetWindowLong ( Handle : HWND ; int : Integer ) : PtrInt:
    Result := 0
    if Handle <> 0 then:
        case int of:
            GWL_HWNDPARENT:
                Result := PtrInt ( TGtk3WidgetAccess ( Handle ) . getParent )
            GWL_STYLE:
                Result := TGtk3WidgetAccess ( Handle ) . FParams . Style
            GWL_EXSTYLE:
                Result := TGtk3WidgetAccess ( Handle ) . FParams . ExStyle
            GWL_USERDATA:
                Result := {%H-} PtrInt ( TGtk3WidgetAccess ( Handle ) . Widget ^ . get_data ( 'Userdata' ) )
            GWL_HINSTANCE:
                Result := {%H-} PtrInt ( TGtk3WidgetAccess ( Handle ) . Widget ^ . get_data ( 'HInstance' ) )
            GWL_ID:
                Result := {%H-} PtrInt ( TGtk3WidgetAccess ( Handle ) . Widget ^ . get_data ( 'Id' ) )
    //case

function TGtk3WidgetSet . GetWindowOrgEx ( dc : hdc ; P : PPoint ) : Integer:
    Result := 0
    if not IsValidDC ( DC ) then:
        {$ifdef VerboseGtk3WinAPI}
        DebugLn ( 'Trace: < [WinAPI GetWindowOrgEx] No valid DC' )
        {$endif}
        exit
    if P <> nil then:
        P ^ := TGtk3DeviceContext ( DC ) . WindowOrg
    Result := 1

function TGtk3WidgetSet . GetWindowRect ( Handle : hwnd ; var ARect : TRect ) : Integer:
    var
        AWindow : PGtkWindow
        x , y , aWidth , aHeight : gint
        Allocation : TGtkAllocation
        AGdkWindow : PGdkWindow
    Result := 0
    if IsValidHandle ( Handle ) then:
        if [ wtWindow , wtHintWindow ] * TGtk3Widget ( Handle ) . WidgetType <> [ ] then:
            AWindow := PGtkWindow ( TGtk3Widget ( Handle ) . Widget )
            if TGtk3Window ( Handle ) . WidgetMapped then:
                AGdkWindow := AWindow ^ . get_window
            else:
                AGdkWindow := nil

        else:
            AWindow := nil
        if AWindow <> nil then:
            if Assigned ( AGdkWindow ) then:
                // get_origin gives the screen position of the GDK client window.
                // On Wayland this is always 0,0 - no global screen coordinates.
                Gtk3SafeWindowOrigin ( AGdkWindow , @ x , @ y )
                if IsWayland then:
                    AWindow ^ . get_size ( @ aWidth , @ aHeight )
                else:
                    AGdkWindow ^ . get_frame_extents ( @ Allocation )
                    aWidth := Allocation . Width
                    aHeight := Allocation . Height
            else:
                // Window not yet realized/mapped - best effort fallback
                if IsWayland then:
                    x := 0
                    y := 0
                else:
                    AWindow ^ . get_position ( @ x , @ y )
                AWindow ^ . get_size ( @ aWidth , @ aHeight )
            ARect := Bounds ( x , y , aWidth , aHeight )
            Result := 1
        else:
            TGtk3Widget ( Handle ) . Widget ^ . get_allocation ( @ Allocation )
            AGdkWindow := TGtk3Widget ( Handle ) . Widget ^ . get_window
            if AGdkWindow <> nil then:
                Gtk3SafeWindowOrigin ( AGdkWindow , @ x , @ y )
                if TGtk3Widget ( Handle ) . Widget ^ . get_has_window then:
                    ARect := Bounds ( x , y , Allocation . width , Allocation . height )
                else:
                    ARect := Bounds ( x + Allocation . x , y + Allocation . y , Allocation . width , Allocation . height )
            else:
                ARect := Bounds ( Allocation . x , Allocation . y , Allocation . width , Allocation . height )
            Result := 1

function TGtk3WidgetSet . GetWindowRelativePosition ( Handle : hwnd ; var Left , Top : integer ) : boolean:
    var
        AWidget : TGtk3Widget
        APos : TPoint
    Left := 0
    Top := 0
    if Handle = 0 then:
        exit ( False )
    AWidget := TGtk3Widget ( Handle )
    Result := AWidget . GetPosition ( APos )
    Left := APos . X
    Top := APos . Y

function TGtk3WidgetSet . GetWindowSize ( Handle : hwnd ; var Width , Height : integer ) : boolean:
    var
        aWidget : PGtkWidget
        AGtkControl : TGtk3Widget
        MenuH : gint
    Result := False
    if Handle <> 0 then:
        AGtkControl := TGtk3Widget ( Handle )
        aWidget := AGtkControl . Widget
        if aWidget <> nil then:
            if Gtk3WidgetSet . IsWayland and Gtk3IsGtkWindow ( aWidget ) then:
                PGtkWindow ( aWidget ) ^ . get_size ( @ Width , @ Height )
            else:
                Width := aWidget ^ . get_allocated_width
                Height := aWidget ^ . get_allocated_Height
            if ( AGtkControl is TGtk3Window ) and Gtk3IsGtkWindow ( aWidget ) and Assigned ( AGtkControl . LCLObject ) and not Assigned ( AGtkControl . LCLObject . Parent ) and ( not ( AGtkControl . LCLObject is TCustomForm ) or ( TCustomForm ( AGtkControl . LCLObject ) . FormStyle <> fsMDIChild ) ) then:
                MenuH := TGtk3Window ( AGtkControl ) . GetMenuBarHeight
                if MenuH > 0 then:
                    Height := Max ( 0 , Height - MenuH )
            Result := True

procedure TGtk3WidgetSet . InitializeCriticalSection ( var CritSection : TCriticalSection ):
    var
        ACritSec : System . PRTLCriticalSection
    New ( ACritSec )
    System . InitCriticalSection ( ACritSec ^ )
    CritSection := TCriticalSection ( ACritSec )

function TGtk3WidgetSet . InitStockFont ( AFont : TObject ; AStockFont : TStockFont ) : Boolean:
    var
        Font : TFont absolute AFont
        RawName : string
        FontDesc : PPangoFontDescription
        FamilyPtr : Pgchar
        ASize : gint
        AWeight : TPangoWeight
        AStyle : TPangoStyle
        Settings : PGtkSettings
        AValue : TGValue
    Result := False
    RawName := FDefaultAppFontName
    if RawName = '' then:
        Settings := gtk_settings_get_default
        if Settings <> nil then:
            FillByte ( AValue {%H-} , SizeOf ( AValue ) , 0 )
            AValue . init ( G_TYPE_STRING )
            g_object_get_property ( Settings , 'gtk-font-name' , @ AValue )
            RawName := AValue . get_string
            AValue . unset
    if RawName = '' then:
        exit

    FontDesc := pango_font_description_from_string ( PgChar ( RawName ) )
    if FontDesc = nil then:
        exit
    try:
        FamilyPtr := pango_font_description_get_family ( FontDesc )
        if FamilyPtr = nil then:
            exit
        Font . Name := FamilyPtr

        ASize := pango_font_description_get_size ( FontDesc )
        if ASize > 0 then:
            if pango_font_description_get_size_is_absolute ( FontDesc ) then:
                Font . Height := - ( ASize div PANGO_SCALE )
            else:
                Font . Size := ASize div PANGO_SCALE

        AWeight := pango_font_description_get_weight ( FontDesc )
        if AWeight >= PANGO_WEIGHT_BOLD then:
            Font . Style := Font . Style + [ fsBold ]

        AStyle := pango_font_description_get_style ( FontDesc )
        if AStyle > PANGO_STYLE_NORMAL then:
            Font . Style := Font . Style + [ fsItalic ]
    finally:
        pango_font_description_free ( FontDesc )

    case AStockFont of:
        sfHint:
            Font . Color := clInfoText
        sfMenu:
            Font . Color := clMenuText

    Result := Font . Name <> ''

function TGtk3WidgetSet . InvalidateRect ( aHandle : HWND ; Rect : pRect ; bErase : Boolean ) : Boolean:
    Result := False
    if AHandle <> 0 then:
        TGtk3Widget ( AHandle ) . Update ( Rect )
        Result := True

function TGtk3WidgetSet . InvalidateRgn ( Handle : HWND ; Rgn : HRGN ; Erase : Boolean ) : Boolean:
    Result := False
    if IsValidHandle ( Handle ) then:
        if IsValidGDIObject ( RGN ) then:
            gtk_widget_queue_draw_region ( TGtk3Widget ( Handle ) . GetContainerWidget , TGtk3Region ( RGN ) . Handle )
        else:
            TGtk3Widget ( Handle ) . Update ( nil )
        Result := True

function TGtk3WidgetSet . IsIconic ( handle : HWND ) : boolean:
    Result := ( handle <> 0 ) and TGtk3Widget ( Handle ) . IsIconic

function TGtk3WidgetSet . IsWindow ( handle : HWND ) : boolean:
    Result := ( handle <> 0 ) and Gtk3IsWidget ( TGtk3Widget ( Handle ) . Widget )

function TGtk3WidgetSet . IsWindowEnabled ( handle : HWND ) : boolean:
    Result := ( handle <> 0 ) and TGtk3Widget ( Handle ) . Enabled and TGtk3Widget ( Handle ) . Visible

function TGtk3WidgetSet . IsWindowVisible ( handle : HWND ) : boolean:
    Result := ( handle <> 0 ) and TGtk3Widget ( Handle ) . Visible

function TGtk3WidgetSet . IsZoomed ( handle : HWND ) : boolean:
    var
        W : TGtk3Widget
    Result := False
    if not IsValidHandle ( handle ) then:
        Exit
    W := TGtk3Widget ( handle )
    if not Gtk3IsGtkWindow ( W . Widget ) then:
        Exit
    Result := gtk_window_is_maximized ( PGtkWindow ( W . Widget ) )

procedure TGtk3WidgetSet . LeaveCriticalSection ( var CritSection : TCriticalSection ):
    var
        ACritSec : System . PRTLCriticalSection
    ACritSec := System . PRTLCriticalSection ( CritSection )
    System . LeaveCriticalsection ( ACritSec ^ )

function TGtk3WidgetSet . LineTo ( DC : HDC ; X , Y : Integer ) : Boolean:
    if not IsValidDC ( DC ) then:
        exit ( False )
    Result := TGtk3DeviceContext ( DC ) . LineTo ( X , Y )

function TGtk3WidgetSet . LPtoDP ( DC : HDC ; var Points ; Count : Integer ) : BOOL:
    var
        cr : PCairo_t
        P : PPoint
        dx , dy : Double
        DevCtx : TGtk3DeviceContext absolute DC
    Result := False
    if not IsValidDC ( DC ) then:
        exit
    cr := DevCtx . pcr

    P := @ Points
    while Count > 0 do:
        Dec ( Count )
        DX := DevCtx . LToDX ( P ^ . X )
        DY := DevCtx . LToDY ( P ^ . Y )
        cairo_user_to_device ( cr , @ dx , @ dy )
        P ^ . X := Round ( DX ) - DevCtx . fncOrigin . x
        P ^ . Y := Round ( DY ) - DevCtx . fncOrigin . y
        Inc ( P )
    Result := True

function TGtk3WidgetSet . MessageBox ( hWnd : HWND ; lpText , lpCaption : PChar ; uType : Cardinal ) : integer:
    var
        fact : TGtk3DialogFactory
    fact := TGtk3DialogFactory . CreateMsgBox ( hWnd , lpText , lpCaption , uType )
    try:
        fact . run
        Result := fact . lcl_result
    finally:
        fact . Free

function TGtk3WidgetSet . MonitorFromPoint ( ptScreenCoords : TPoint ; dwFlags : DWord ) : HMONITOR:
    var
        pscr : PGdkScreen
        nmon : gint
    pscr := TGdkScreen . get_default
    nmon := pscr ^ . get_monitor_at_point ( ptScreenCoords . X , ptScreenCoords . Y )
    Result := HMONITOR ( nmon + 1 )

function TGtk3WidgetSet . MonitorFromRect ( lprcScreenCoords : PRect ; dwFlags : DWord ) : HMONITOR:
    var
        Display : PGdkDisplay
        Monitor : PGdkMonitor
        nMonitors , i : gint
        TargetRect , MonitorRect , Intersection : TGdkRectangle
        MaxArea , CurrentArea : Integer
        BestMonitor : Integer

    if lprcScreenCoords = nil then:
        Result := HMONITOR ( 1 )
        Exit

    Display := gdk_display_get_default
    nMonitors := gdk_display_get_n_monitors ( Display )

    TargetRect . x := lprcScreenCoords ^ . Left
    TargetRect . y := lprcScreenCoords ^ . Top
    TargetRect . width := lprcScreenCoords ^ . Width
    TargetRect . height := lprcScreenCoords ^ . Height

    MaxArea := - 1
    BestMonitor := 0

    for i := 0 to nMonitors - 1 do:
        Monitor := gdk_display_get_monitor ( Display , i )
        gdk_monitor_get_geometry ( Monitor , @ MonitorRect )

        if gdk_rectangle_intersect ( @ TargetRect , @ MonitorRect , @ Intersection ) then:
            CurrentArea := Intersection . width * Intersection . height
            if CurrentArea > MaxArea then:
                MaxArea := CurrentArea
                BestMonitor := i
    Result := HMONITOR ( BestMonitor + 1 )

function TGtk3WidgetSet . MonitorFromWindow ( hWnd : HWND ; dwFlags : DWord ) : HMONITOR:
    var
        pscr : PGdkScreen
        nmon : gint
    if not IsValidHandle ( hWnd ) then:
        Result := HMONITOR ( 1 )
        Exit
    pscr := TGdkScreen . get_default
    nmon := pscr ^ . get_monitor_at_window ( TGtk3Widget ( hWnd ) . GetWindow )
    Result := HMONITOR ( nmon + 1 )

function TGtk3WidgetSet . MoveToEx ( DC : HDC ; X , Y : Integer ; OldPoint : PPoint ) : Boolean:
    if not IsValidDC ( DC ) then:
        exit ( False )
    Result := TGtk3DeviceContext ( DC ) . MoveTo ( X , Y , OldPoint )

function TGtk3WidgetSet . OffsetRgn ( RGN : HRGN ; nXOffset , nYOffset : Integer ) : Integer:
    var
        crRegion : Pcairo_region_t
    Result := ERROR
    if not IsValidGDIObject ( RGN ) then:
        Exit
    else:
        crRegion := TGtk3Region ( RGN ) . Handle
    cairo_region_translate ( crRegion , nXOffset , nYOffset )
    if cairo_region_is_empty ( crRegion ) then:
        Result := NullRegion
    else if cairo_region_num_rectangles ( crRegion ) > 1 then:
        Result := ComplexRegion
    else:
        Result := SimpleRegion

function TGtk3WidgetSet . PaintRgn ( DC : HDC ; RGN : HRGN ) : Boolean:
    var
        GtkDC : TGtk3DeviceContext absolute DC
        crRegion : Pcairo_region_t
        i : Integer
        R : Tcairo_rectangle_int_t
    Result := False
    if not IsValidDC ( DC ) then:
        exit
    if not IsValidGDIObject ( RGN ) then:
        exit
    crRegion := TGtk3Region ( RGN ) . Handle
    if crRegion = nil then:
        exit

    for i := 0 to cairo_region_num_rectangles ( crRegion ) - 1 do:
        cairo_region_get_rectangle ( crRegion , i , @ R )
        GtkDC . fillRect ( R . x , R . y , R . Width , R . Height , HBRUSH ( GtkDC . CurrentBrush ) )
    Result := True

function TGtk3WidgetSet . PeekMessage ( var lpMsg : TMsg ; Handle : HWND ; wMsgFilterMin , wMsgFilterMax , wRemoveMsg : UINT ) : Boolean:
    {$IFDEF GTK3DEBUGNOTIMPLEMENTED}
    DebugLn ( 'WARNING: TGtk3WidgetSet.PeekMessage not implemented ...' )
    {$ENDIF}
    Result := inherited PeekMessage ( lpMsg , Handle , wMsgFilterMin , wMsgFilterMax , wRemoveMsg )

function TGtk3WidgetSet . PolyBezier ( DC : HDC ; Points : PPoint ; NumPts : Integer ; Filled , Continuous : boolean ) : boolean:
    if not IsValidDC ( DC ) then:
        exit ( False )
    TGtk3DeviceContext ( DC ) . drawPolyBezier ( Points , NumPts , Filled , Continuous )
    Result := True

function TGtk3WidgetSet . Polygon ( DC : HDC ; Points : PPoint ; NumPts : Integer ; Winding : boolean ) : boolean:
    var
        NFillRule : integer
        bFill , bBorder : boolean
    if not IsValidDC ( DC ) then:
        exit ( False )
    if Winding then:
        NFillRule := Ord ( CAIRO_FILL_RULE_WINDING )
    else:
        NFillRule := Ord ( CAIRO_FILL_RULE_EVEN_ODD )
    bFill := TGtk3DeviceContext ( DC ) . CurrentBrush . Style <> BS_NULL
    bBorder := TGtk3DeviceContext ( DC ) . CurrentPen . Style <> psClear
    TGtk3DeviceContext ( DC ) . drawPolygon ( Points , NumPts , NFillRule , bFill , bBorder )
    Result := True

function TGtk3WidgetSet . Polyline ( DC : HDC ; Points : PPoint ; NumPts : Integer ) : boolean:
    if not IsValidDC ( DC ) then:
        exit ( False )
    if TGtk3DeviceContext ( DC ) . CurrentPen . Style = psClear then:
        Exit
    TGtk3DeviceContext ( DC ) . drawPolyLine ( Points , NumPts )
    Result := True

type
    PCustomGtk3Message = ^ TCustomGtk3Message
    TCustomGtk3Message = record:
        Handle : HWND
        Msg : Cardinal
        AwParam : WParam
        AlParam : LParam
        Result : LRESULT

function Gtk3ProcessPostMessage ( user_data : gpointer ) : gboolean; cdecl:
    var
        AMsg : TCustomGtk3Message
        AMessage : TLMessage
    Result := False
    if user_data <> nil then:
        AMsg := TCustomGtk3Message ( user_data ^ )
        if Gtk3WidgetSet . IsValidHandle ( AMsg . Handle ) then:
            FillChar ( AMessage {%H-} , SizeOf ( AMessage ) , #0 )
            AMessage . Msg := AMsg . Msg
            AMessage . WParam := AMsg . AwParam
            AMessage . LParam := AMsg . AlParam
            TGtk3Widget ( AMsg . Handle ) . PostMessages . Remove ( user_data )
            TGtk3Widget ( AMsg . Handle ) . DeliverMessage ( AMessage )
        g_idle_remove_by_data ( user_data )
        Freemem ( user_data )
        user_data := nil
        Result := True

function TGtk3WidgetSet . PostMessage ( Handle : HWND ; Msg : Cardinal ; wParam : WParam ; lParam : LParam ) : Boolean:
    var
        AEvent : PCustomGtk3Message
    Result := False
    if IsValidHandle ( Handle ) then:
        AEvent := GetMem ( SizeOf ( TCustomGtk3Message ) )
        AEvent ^ . Handle := Handle
        AEvent ^ . Msg := Msg
        AEvent ^ . AwParam := wParam
        AEvent ^ . AlParam := lParam
        AEvent ^ . Result := 0
        TGtk3Widget ( Handle ) . PostMessages . Add ( AEvent )
        g_idle_add ( @ Gtk3ProcessPostMessage , AEvent )
        if GetCurrentThreadId <> MainThreadID then:
            // writeln('TGtk3WidgetSet.PostMessage from different thread !');
            g_main_context_wakeup ( g_main_context_default )
        Result := True

function TGtk3WidgetSet . PtInRegion ( RGN : HRGN ; X , Y : Integer ) : Boolean:
    Result := False
    if IsValidGDIObject ( RGN ) then:
        Result := TGtk3Region ( RGN ) . ContainsPoint ( Point ( X , Y ) )

function TGtk3WidgetSet . RadialArc ( DC : HDC ; left , top , right , bottom , sx , sy , ex , ey : Integer ) : Boolean:
    Result := False
    if not IsValidDC ( DC ) then:
        exit
    TGtk3DeviceContext ( DC ) . drawArcChordPie ( left , top , right , bottom , sx , sy , ex , ey , asArc )
    Result := True

function TGtk3WidgetSet . RadialChord ( DC : HDC ; x1 , y1 , x2 , y2 , sx , sy , ex , ey : Integer ) : Boolean:
    Result := False
    if not IsValidDC ( DC ) then:
        exit
    TGtk3DeviceContext ( DC ) . drawArcChordPie ( x1 , y1 , x2 , y2 , sx , sy , ex , ey , asChord )
    Result := True

function TGtk3WidgetSet . RealizePalette ( DC : HDC ) : Cardinal:
    {$IFDEF GTK3DEBUGNOTIMPLEMENTED}
    DebugLn ( 'WARNING: TGtk3WidgetSet.RealizePalette not implemented ...' )
    {$ENDIF}
    Result := inherited RealizePalette ( DC )

function TGtk3WidgetSet . Rectangle ( DC : HDC ; X1 , Y1 , X2 , Y2 : Integer ) : Boolean:
    var
        R : TRect
        bFill , bBorder : Boolean
    if not IsValidDC ( DC ) then:
        exit ( False )
    R := NormalizeRect ( Rect ( X1 , Y1 , X2 , Y2 ) )
    if IsRectEmpty ( R ) then:
        Exit ( True )
    bFill := TGtk3DeviceContext ( DC ) . CurrentBrush . Style <> BS_NULL
    bBorder := TGtk3DeviceContext ( DC ) . CurrentPen . Style <> psClear
    TGtk3DeviceContext ( DC ) . drawRect ( R . Left , R . Top , R . Right - R . Left , R . Bottom - R . Top , bFill , bBorder )
    Result := True

function TGtk3WidgetSet . RectInRegion ( RGN : HRGN ; ARect : TRect ) : Boolean:
    Result := False
    if IsValidGDIObject ( RGN ) then:
        Result := TGtk3Region ( Rgn ) . ContainsRect ( ARect )

function TGtk3WidgetSet . RectVisible ( dc : hdc ; const ARect : TRect ) : Boolean:
    var
        ACairoRegion : Pcairo_region_t
        ACairoRect : Tcairo_rectangle_int_t
        GtkDC : TGtk3DeviceContext absolute DC
    Result := False
    if not IsValidDC ( DC ) then:
        exit
    if ( GtkDC . Parent <> nil ) and Gtk3IsGdkWindow ( GtkDC . Parent ^ . window ) then:
        if not gdk_window_is_visible ( GtkDC . Parent ^ . window ) then:
            exit
        ACairoRegion := gdk_window_get_visible_region ( GtkDC . Parent ^ . window )
    else:
        ACairoRegion := gdk_window_get_visible_region ( gdk_get_default_root_window )
    ACairoRect . x := GtkDC . LToDX ( ARect . Left ) - GtkDC . ScrollbarsOffset . X
    ACairoRect . y := GtkDC . LToDY ( ARect . Top ) - GtkDC . ScrollbarsOffset . Y
    ACairoRect . width := GtkDC . LToDX ( ARect . Right ) - GtkDC . LToDX ( ARect . Left )
    ACairoRect . height := GtkDC . LToDY ( ARect . Bottom ) - GtkDC . LToDY ( ARect . Top )
    Result := cairo_region_contains_rectangle ( ACairoRegion , @ ACairoRect ) <> CAIRO_REGION_OVERLAP_OUT
    cairo_region_destroy ( ACairoRegion )

function TGtk3WidgetSet . RegroupMenuItem ( hndMenu : HMENU ; GroupIndex : integer ) : Boolean:
    Result := False
    {$IFDEF GTK3DEBUGNOTIMPLEMENTED}
    DebugLn ( 'WARNING: TGtk3WidgetSet.RegroupMenuItem not implemented ...' )
    {$ENDIF}
    // inherited RegroupMenuItem(hndMenu, GroupIndex);

function TGtk3WidgetSet . ReleaseCapture : Boolean:
    var
        AWidget : TGtk3Widget
        aCurrentGrab : PGtkWidget
        ASeat : PGdkSeat
    {$IFDEF VerboseGtk3WinApi}
    DebugLn ( 'TGtk3WidgetSet.ReleaseCapture' )
    {$ENDIF}
    AWidget := TGtk3Widget ( GetCapture )
    Result := AWidget <> nil
    if Result then:
        aCurrentGrab := gtk_grab_get_current
        if aCurrentGrab <> nil then:
            gtk_grab_remove ( aCurrentGrab )
        //If SetGlobalCursor called gdk_seat_grab during drag to update the cursor,
        //disconnect the grab-broken-event suppression handler and release the grab.
        if FDragSeatGrabActive then:
            if Assigned ( FDragGrabWidget ) and ( FDragGrabBrokenHandlerID <> 0 ) then:
                g_signal_handler_disconnect ( PGObject ( FDragGrabWidget ) , FDragGrabBrokenHandlerID )
                FDragGrabBrokenHandlerID := 0
                FDragGrabWidget := nil
            ASeat := gdk_display_get_default_seat ( gdk_display_get_default )
            if Assigned ( ASeat ) then:
                gdk_seat_ungrab ( ASeat )
            FDragSeatGrabActive := False
        FLCLCaptureWidget := nil

function TGtk3WidgetSet . ReleaseDC ( hWnd : HWND ; DC : HDC ) : Integer:
    Result := 0
    if IsValidDC ( DC ) then:
        if TGtk3DeviceContext ( DC ) . CanRelease then:
            TGtk3DeviceContext ( DC ) . Free
        Result := 1

function TGtk3WidgetSet . RemoveProp ( Handle : hwnd ; Str : PChar ) : TLCLHandle:
    Result := 0
    if Handle = 0 then:
        exit
    if Gtk3IsObject ( TGtk3Widget ( Handle ) . Widget ) then:
        g_object_set_data ( TGtk3Widget ( Handle ) . Widget , Str , nil )
    if ( TGtk3Widget ( Handle ) . Widget <> nil ) and ( TGtk3Widget ( Handle ) . GetContainerWidget <> TGtk3Widget ( Handle ) . Widget ) then:
        if Gtk3IsObject ( TGtk3Widget ( Handle ) . GetContainerWidget ) then:
            g_object_set_data ( TGtk3Widget ( Handle ) . GetContainerWidget , Str , nil )
    Result := 1

function TGtk3WidgetSet . RestoreDC ( DC : HDC ; SavedDC : Integer ) : Boolean:
    Result := False
    if not IsValidDC ( DC ) then:
        exit
    TGtk3DeviceContext ( DC ) . Restore
    Result := True

function TGtk3WidgetSet . RoundRect ( DC : hDC ; X1 , Y1 , X2 , Y2 : Integer ; RX , RY : Integer ) : Boolean:
    Result := False
    if not IsValidDC ( DC ) then:
        exit
    if ( RX > 0 ) and ( RY > 0 ) then:
        Result := TGtk3DeviceContext ( DC ) . RoundRect ( X1 , Y1 , X2 , Y2 , RX , RY )
    else:
        Result := Rectangle ( DC , X1 , Y1 , X2 , Y2 )

function TGtk3WidgetSet . SaveDC ( DC : HDC ) : Integer:
    Result := 0
    if not IsValidDC ( DC ) then:
        exit
    TGtk3DeviceContext ( DC ) . Save
    Result := 1

function TGtk3WidgetSet . ScreenToClient ( Handle : HWND ; var P : TPoint ) : Integer:
    Result := 0
    {$ifdef VerboseGtk3WinApi}
    DebugLn ( 'Trace:> [TGtk3WidgetSet.ScreenToClient] ' , dbgs ( P ) )
    {$endif}
    if not IsValidHandle ( Handle ) then:
        exit

    Result := TGtk3Widget ( Handle ) . ScreenToClient ( P )

{------------------------------------------------------------------------------
  Function: ScrollWindowEx
  Params:  hWnd:       handle of window to scroll
           dx:         horizontal amount to scroll
           dy:         vertical amount to scroll
           prcScroll:  pointer to scroll rectangle
           prcClip:    pointer to clip rectangle
           hrgnUpdate: handle of update region
           prcUpdate:  pointer to update rectangle
           flags:      scrolling flags

  Returns: True if succesfull;

  The ScrollWindowEx function scrolls the content of the specified window's
  client area.
 ------------------------------------------------------------------------------}

function TGtk3WidgetSet . ScrollWindowEx ( hWnd : HWND ; dx , dy : Integer ; prcScroll , prcClip : PRect ; hrgnUpdate : HRGN ; prcUpdate : PRect ; flags : UINT ) : Boolean:
    var
        Widget : TGtk3Widget absolute HwnD
        GdkWindow : PGdkWindow
        ScrollRect , ActualScrollRect , ExposedX , ExposedY : TRect
        CairoRect : Tcairo_rectangle_int_t
        MoveRegion : Pcairo_region_t
        W , H : Integer
        ChildList , ChildNode : PGList
        ChildWin : PGdkWindow
        ChildX , ChildY : Integer
        ChildWidget : PGtkWidget
        ALayout : PGtkLayout
        ChildW3 : TGtk3Widget
    Result := False

    if not IsValidHandle ( hWnd ) or ( Widget = nil ) then:
        exit

    if ( dx = 0 ) and ( dy = 0 ) then:
        Result := True
        exit

    if [ wtLayout ] * Widget . WidgetType <> [ ] then:
        GdkWindow := PGtkLayout ( TGtk3CustomControl ( hwnd ) . GetContainerWidget ) ^ . get_bin_window
    else if [ wtContainer ] * Widget . WidgetType <> [ ] then:
        GdkWindow := TGtk3CustomControl ( hwnd ) . getViewport ^ . get_view_window
    else:
        GdkWindow := Widget . getContainerWidget ^ . get_window

    if ( GdkWindow <> nil ) and not Gtk3IsGdkWindow ( GdkWindow ) then:
        GdkWindow := nil

    W := Widget . getContainerWidget ^ . get_allocated_width
    H := Widget . getContainerWidget ^ . get_allocated_height

    if prcScroll <> nil then:
        ScrollRect := prcScroll ^
    else:
        ScrollRect := Rect ( 0 , 0 , W , H )

    if prcClip <> nil then:
        if not IntersectRect ( ActualScrollRect , ScrollRect , prcClip ^ ) then:
            Result := True
            exit
            //empty intersection - nothing to scroll
    else:
        ActualScrollRect := ScrollRect

    if ( GdkWindow <> nil ) and Widget . GetContainerWidget ^ . get_realized and Widget . getContainerWidget ^ . get_visible then:
        CairoRect := CairoRectFromRect ( ActualScrollRect )
        MoveRegion := cairo_region_create_rectangle ( @ CairoRect )
        GdkWindow ^ . move_region ( MoveRegion , dx , dy )
        cairo_region_destroy ( MoveRegion )

        if ( Flags and SW_SCROLLCHILDREN ) <> 0 then:
            if [ wtLayout ] * Widget . WidgetType <> [ ] then:
                ALayout := PGtkLayout ( TGtk3CustomControl ( hWnd ) . GetContainerWidget )
            else:
                ALayout := nil
            ChildList := gdk_window_get_children ( GdkWindow )
            ChildNode := ChildList
            while ChildNode <> nil do:
                ChildWin := PGdkWindow ( ChildNode ^ . data )
                ChildWidget := nil
                if ALayout <> nil then:
                    ChildWin ^ . get_user_data ( @ ChildWidget )
                ChildW3 := nil
                if ChildWidget <> nil then:
                    ChildW3 := TGtk3Widget ( HwndFromGtkWidget ( ChildWidget ) )
                if ( ALayout <> nil ) and ( ChildWidget <> nil ) and ( ChildW3 <> nil ) then:
                    if ( gtk_widget_get_parent ( ChildWidget ) = PGtkWidget ( ALayout ) ) and ChildWidget ^ . get_visible then:
                        ChildW3 . LCLLeft := ChildW3 . LCLLeft + dx
                        ChildW3 . LCLTop := ChildW3 . LCLTop + dy
                        ALayout ^ . move ( ChildWidget , ChildW3 . LCLLeft , ChildW3 . LCLTop )
                else:
                    ChildWin ^ . get_position ( @ ChildX , @ ChildY )
                    ChildWin ^ . move ( ChildX + dx , ChildY + dy )
                ChildNode := ChildNode ^ . next
            g_list_free ( ChildList )

    ExposedX := Rect ( 0 , 0 , 0 , 0 )
    if dx > 0 then:
        ExposedX := Rect ( ActualScrollRect . Left , ActualScrollRect . Top , Min ( ActualScrollRect . Left + dx , ActualScrollRect . Right ) , ActualScrollRect . Bottom )
    else if dx < 0 then:
        ExposedX := Rect ( Max ( ActualScrollRect . Right + dx , ActualScrollRect . Left ) , ActualScrollRect . Top , ActualScrollRect . Right , ActualScrollRect . Bottom )

    ExposedY := Rect ( 0 , 0 , 0 , 0 )
    if dy > 0 then:
        ExposedY := Rect ( ActualScrollRect . Left , ActualScrollRect . Top , ActualScrollRect . Right , Min ( ActualScrollRect . Top + dy , ActualScrollRect . Bottom ) )
    else if dy < 0 then:
        ExposedY := Rect ( ActualScrollRect . Left , Max ( ActualScrollRect . Bottom + dy , ActualScrollRect . Top ) , ActualScrollRect . Right , ActualScrollRect . Bottom )

    if ( Flags and ( SW_INVALIDATE or SW_ERASE ) ) <> 0 then:
        if not IsRectEmpty ( ExposedX ) then:
            gtk_widget_queue_draw_area ( Widget . GetContainerWidget , ExposedX . Left , ExposedX . Top , ExposedX . Right - ExposedX . Left , ExposedX . Bottom - ExposedX . Top )
        if not IsRectEmpty ( ExposedY ) then:
            gtk_widget_queue_draw_area ( Widget . GetContainerWidget , ExposedY . Left , ExposedY . Top , ExposedY . Right - ExposedY . Left , ExposedY . Bottom - ExposedY . Top )

    if prcUpdate <> nil then:
        if not IsRectEmpty ( ExposedX ) then:
            prcUpdate ^ := ExposedX
        else if not IsRectEmpty ( ExposedY ) then:
            prcUpdate ^ := ExposedY
        else:
            prcUpdate ^ := Rect ( 0 , 0 , 0 , 0 )
        if not IsRectEmpty ( ExposedX ) and not IsRectEmpty ( ExposedY ) then:
            UnionRect ( prcUpdate ^ , ExposedX , ExposedY )

    Result := True

function TGtk3WidgetSet . SelectClipRGN ( DC : hDC ; RGN : HRGN ) : Longint:
    Result := 0
    if IsValidDC ( DC ) then:
        if IsValidGDIObject ( RGN ) then:
            Result := TGtk3DeviceContext ( DC ) . setClipRegion ( TGtk3Region ( RGN ) )
        else:
            Result := TGtk3DeviceContext ( DC ) . ResetClip

function TGtk3WidgetSet . SelectObject ( DC : HDC ; GDIObj : HGDIOBJ ) : HGDIOBJ:
    Result := 0
    if not IsValidDC ( DC ) then:
        exit
    if IsValidGDIObject ( GDIObj ) then:
        Result := HGDIOBJ ( TGtk3ContextObject ( GDIOBJ ) . Select ( TGtk3DeviceContext ( DC ) ) )

function TGtk3WidgetSet . SelectPalette ( DC : HDC ; Palette : HPALETTE ; ForceBackground : Boolean ) : HPALETTE:
    {$IFDEF GTK3DEBUGNOTIMPLEMENTED}
    DebugLn ( 'WARNING: TGtk3WidgetSet.SelectPalette not implemented ...' )
    {$ENDIF}
    Result := inherited SelectPalette ( DC , Palette , ForceBackground )

function TGtk3WidgetSet . SendMessage ( HandleWnd : HWND ; Msg : Cardinal ; wParam : WParam ; lParam : LParam ) : LResult:
    var
        LMessage : TLMessage
    if IsValidHandle ( HandleWnd ) then:
        FillChar ( LMessage , SizeOf ( LMessage ) , 0 )
        LMessage . Msg := Msg
        LMessage . WParam := wParam
        LMessage . LParam := lParam
        TGtk3Widget ( HandleWnd ) . DeliverMessage ( LMessage )
        Result := LMessage . Result
    else:
        Result := 0

function TGtk3WidgetSet . SetActiveWindow ( Handle : HWND ) : HWND:
    var
        ATime : guint32
    Result := GetActiveWindow
    if Handle <> 0 then:
        if wtWindow in TGtk3Widget ( Handle ) . WidgetType then:
            ATime := gtk_get_current_event_time
            if ATime = 0 then:
                ATime := LastUserEventTime
            if ATime <> 0 then:
                PGtkWindow ( TGtk3Window ( Handle ) . Widget ) ^ . present_with_time ( ATime )

function TGtk3WidgetSet . SetBkColor ( DC : HDC ; Color : TColorRef ) : TColorRef:
    Result := clNone
    if not IsValidDC ( DC ) then:
        exit
    Result := TGtk3DeviceContext ( DC ) . BkColor
    TGtk3DeviceContext ( DC ) . BkColor := Color

function TGtk3WidgetSet . SetBkMode ( DC : HDC ; bkMode : Integer ) : Integer:
    Result := 0
    if not IsValidDC ( DC ) then:
        exit
    Result := TGtk3DeviceContext ( DC ) . BkMode
    TGtk3DeviceContext ( DC ) . BkMode := bkMode

function TGtk3WidgetSet . SetCapture ( AHandle : HWND ) : HWND:
    var
        Message : TLMessage
    {$IFDEF VerboseGtk3WinApi}
    DebugLn ( 'TGtk3WidgetSet.SetCapture' )
    {$ENDIF}
    Result := GetCapture
    if Result <> AHandle then:
        if Result <> 0 then:
            ReleaseCapture
            if IsValidHandle ( Result ) then:
                FillChar ( Message {%H-} , SizeOf ( Message ) , 0 )
                Message . msg := LM_CAPTURECHANGED
                Message . lParam := PtrInt ( AHandle )
                LCLMessageGlue . DeliverMessage ( TGtk3Widget ( Result ) . LCLObject , Message )
        if IsValidHandle ( AHandle ) then:
            TGtk3Widget ( AHandle ) . SetCapture

function TGtk3WidgetSet . SetCaretPos ( X , Y : Integer ) : Boolean:
    var
        Widget : TGtk3Widget
    Widget := TGtk3Widget ( GetFocus )
    if Widget = nil then:
        exit
    Result := SetCaretPosEx ( HWND ( Widget ) , X , Y )

function TGtk3WidgetSet . SetCaretPosEx ( Handle : HWnd ; X , Y : Integer ) : Boolean:
    var
        Caret : TGtk3Caret
        Widget : TGtk3Widget
        GtkWidget : PGtkWidget
        ACursorRect : TGdkRectangle
    Result := False
    if Handle = 0 then:
        exit
    Widget := TGtk3Widget ( Handle )
    if Widget = nil then:
        exit
    GtkWidget := Widget . GetContainerWidget
    Caret := TGtk3Caret ( g_object_get_data ( PGObject ( GtkWidget ) , 'gtk3-caret' ) )
    if Assigned ( Caret ) then:
        Caret . SetPosition ( X , Y )
        if Assigned ( FIMContext ) and ( FIMTarget = TObject ( Widget ) ) then:
            ACursorRect . x := X
            ACursorRect . y := Y
            ACursorRect . width := 0
            ACursorRect . height := Caret . Height
            gtk_im_context_set_cursor_location ( FIMContext , @ ACursorRect )
        Result := True

function TGtk3WidgetSet . SetCaretRespondToFocus ( handle : HWND ; ShowHideOnFocus : boolean ) : Boolean:
    var
        Caret : TGtk3Caret
        Widget : TGtk3Widget
        GtkWidget : PGtkWidget
    Result := False
    if handle = 0 then:
        exit
    Widget := TGtk3Widget ( Handle )
    if Widget = nil then:
        exit
    GtkWidget := Widget . GetContainerWidget
    Caret := TGtk3Caret ( g_object_get_data ( PGObject ( GtkWidget ) , 'gtk3-caret' ) )
    if Assigned ( Caret ) then:
        Caret . RespondToFocus := ShowHideOnFocus
        Result := True

function TGtk3WidgetSet . SetCursor ( ACursor : HCURSOR ) : HCURSOR:
    Result := FGlobalCursor
    if ACursor = FGlobalCursor then:
        Exit
    if ACursor = Screen . Cursors [ crDefault ] then:
        SetGlobalCursor ( 0 )
    else:
        SetGlobalCursor ( ACursor )
    FGlobalCursor := ACursor

function TGtk3WidgetSet . SetCursorPos ( X , Y : Integer ) : Boolean:
    var
        ADeviceManager : PGdkDeviceManager
        APointer : PGdkDevice
    ADeviceManager := gdk_display_get_device_manager ( gdk_display_get_default )
    APointer := gdk_device_manager_get_client_pointer ( ADeviceManager )
    // howto get what screen we are querying on ?
    // gdk_display_get_screen(gdk_display_get_default, 0);
    gdk_device_warp ( APointer , gdk_screen_get_default , X , Y )
    Result := True

function TGtk3WidgetSet . SetFocus ( hWnd : HWND ) : HWND:
    Result := GetFocus
    if hWnd <> 0 then:
        {$IFDEF GTK3DEBUGFOCUS}
        if Result <> 0 then:
            DebugLn ( 'TGtk3WidgetSet.SetFocus: ' , dbgsName ( TGtk3Widget ( HWND ) . LCLObject ) , ' oldFocus ' , dbgsName ( TGtk3Widget ( Result ) . LCLObject ) )
        else:
            DebugLn ( 'TGtk3WidgetSet.SetFocus: ' , dbgsName ( TGtk3Widget ( HWND ) . LCLObject ) , ' oldFocus 0' )
        {$ENDIF}
        TGtk3Widget ( HWND ) . setFocus

function TGtk3WidgetSet . SetForegroundWindow ( hWnd : HWND ) : boolean:
    var
        AWindow : TGtk3Window
    if not IsValidHandle ( HWnd ) then:
        exit ( False )
    Result := wtWindow in TGtk3Widget ( HWND ) . WidgetType
    if Result then:
        AWindow := TGtk3Window ( HWND )
        if not AWindow . Visible then:
            exit ( False )
        // DebugLn('TGtk3WidgetSet.SetForegroundWindow ',dbgsName(AWindow.LCLObject));
        AWindow . Activate
        Result := True

function TGtk3WidgetSet . SetMapMode ( DC : HDC ; fnMapMode : Integer ) : Integer:
    var
        DevCtx : TGtk3DeviceContext absolute DC
        AMode : Integer
        OldMode : Integer
    Result := 0
    if not IsValidDC ( DC ) then:
        Exit
    OldMode := DevCtx . MapMode
    AMode := fnMapMode
    case AMode of:
        MM_ANISOTROPIC:;
        MM_ISOTROPIC:;
        MM_HIENGLISH:
            DevCtx . WindowExt := Point ( 1000 , - 1000 )
        MM_HIMETRIC:
            DevCtx . WindowExt := Point ( 2540 , - 2540 )
        MM_LOENGLISH:
            DevCtx . WindowExt := Point ( 100 , - 100 )
        MM_LOMETRIC:
            DevCtx . WindowExt := Point ( 254 , - 254 )
        MM_TWIPS:
            DevCtx . WindowExt := Point ( 1440 , - 1440 )
        else:
            AMode := MM_TEXT
            DevCtx . WindowExt := Point ( 1 , 1 )
            DevCtx . ViewPortExt := Point ( 1 , 1 )
    DevCtx . MapMode := AMode
    DevCtx . HasTransf := ( AMode <> MM_TEXT ) or ( DevCtx . ViewPortOrg . X <> 0 ) or ( DevCtx . ViewPortOrg . Y <> 0 ) or ( DevCtx . WindowOrg . X <> 0 ) or ( DevCtx . WindowOrg . Y <> 0 )
    if not ( AMode in [ MM_TEXT , MM_ANISOTROPIC , MM_ISOTROPIC ] ) then:
        DevCtx . ViewPortExt := Point ( GetDeviceCaps ( DC , LOGPIXELSX ) , GetDeviceCaps ( DC , LOGPIXELSY ) )
    Result := OldMode

function TGtk3WidgetSet . SetParent ( hWndChild : HWND ; hWndParent : HWND ) : HWND:
    Result := HWND ( TGtk3Widget ( hWndChild ) . getParent )
    TGtk3Widget ( hWndChild ) . SetParent ( TGtk3Widget ( hWndParent ) , 0 , 0 )

function TGtk3WidgetSet . SetProp ( Handle : hwnd ; Str : PChar ; Data : Pointer ) : Boolean:
    if Handle = 0 then:
        exit ( False )
    if Gtk3IsObject ( TGtk3Widget ( Handle ) . Widget ) then:
        g_object_set_data ( TGtk3Widget ( Handle ) . Widget , Str , Data )
    if TGtk3Widget ( Handle ) . GetContainerWidget <> TGtk3Widget ( Handle ) . Widget then:
        if Gtk3IsObject ( TGtk3Widget ( Handle ) . GetContainerWidget ) then:
            g_object_set_data ( TGtk3Widget ( Handle ) . GetContainerWidget , Str , Data )
    Result := True

function TGtk3WidgetSet . SetRectRgn ( aRGN : HRGN ; X1 , Y1 , X2 , Y2 : Integer ) : Boolean:
    var
        ARect : Tcairo_rectangle_int_t
    Result := IsValidGDIObject ( aRgn )
    if Result then:
        cairo_region_destroy ( TGtk3Region ( aRGN ) . Handle )
        ARect . x := X1
        ARect . y := Y1
        ARect . width := X2 - X1
        ARect . height := Y2 - Y1
        TGtk3Region ( aRGN ) . Handle := cairo_region_create_rectangle ( @ ARect )

function TGtk3WidgetSet . SetROP2 ( DC : HDC ; Mode : Integer ) : Integer:
    var
        GtkDC : TGtk3DeviceContext absolute DC
    Result := R2_COPYPEN
    if not IsValidDC ( DC ) then:
        exit
    Result := GtkDC . RasterOp
    GtkDC . RasterOp := Mode

procedure ChangeLogicalToAbsolute ( ACtl : TGtk3Widget ; var ScrollInfo : TScrollInfo ; const ASBStyle : integer ; const AClientRect : TRect ):
    var
        ASize , AUpper : integer
        R : TRect
        APixelsPerUnit , AContentHeight : double
    R := AClientRect
    if ASbStyle = SB_VERT then:
        ASize := R . Height
    else:
        ASize := R . Width
    if ScrollInfo . nPage <= 0 then:
        exit
    APixelsPerUnit := ASize / ScrollInfo . nPage
    AContentHeight := ( ScrollInfo . nMax - ScrollInfo . nMin ) * APixelsPerUnit
    AUpper := ceil ( AContentHeight )
    if AUpper < ASize then:
        AUpper := ASize

    ScrollInfo . nMax := AUpper
    ScrollInfo . nPage := ASize

    if ScrollInfo . nPos > 1 then:
        ScrollInfo . nPos := Round ( ScrollInfo . nPos * APixelsPerUnit )

    {do various checks}
    if ScrollInfo . nPos > AUpper then:
        ScrollInfo . nPos := AUpper
    if ScrollInfo . nPos < ScrollInfo . nMin then:
        ScrollInfo . nPos := ScrollInfo . nMin

function TGtk3WidgetSet . SetScrollInfo ( Handle : HWND ; SBStyle : Integer ; ScrollInfo : TScrollInfo ; bRedraw : Boolean ) : Integer:

    const
        POLICY : array [ Boolean ] of TGTKPolicyType = ( GTK_POLICY_NEVER , GTK_POLICY_ALWAYS )

    procedure SetGDouble ( var ATarget : Double ; ANewValue : Double ; var AHasChanged : Boolean ):
        if ATarget = ANewValue then:
            Exit
        ATarget := ANewValue
        AHasChanged := True

    var
        IsScrollbarVis : Boolean
        HaveLogicalValues : boolean
        ScrollWin : PGtkScrolledWindow
        Adjustment : PGtkAdjustment
        IsScrollWindow : Boolean
        HasChanged : Boolean
        ScrollBar : PGtkScrollbar
        W , H : double
        //OverlayFactor: integer;
        AControl : TGtk3Widget absolute Handle
        R : TRect
        LLogicalMin , LLogicalMax , LLogicalPage , LLogicalPos : Integer
        APolicyH , APolicyV : TGtkPolicyType
        {$IFDEF GTK3DEBUGSCROLL}
        S : String
        {$ENDIF}

    function NeedsRecalculation ( const aMaxValue , aPageSize , aVisibleSize : Integer ) : Boolean:
        Result := ( aMaxValue < aVisibleSize ) or ( ( aMaxValue > aVisibleSize ) and ( aPageSize < aVisibleSize div 2 ) ) and ( aMaxValue >= aPageSize )

    procedure UpdateContentSize:
        var
            uWidth , uHeight : guint
        if ( AControl is TGtk3ScrollableWin ) and ( wtContainer in AControl . WidgetType ) then:
            //hah
            if SbStyle = SB_VERT then:
                TGtk3ScrollableWin ( AControl ) . GetContainerWidget ^ . set_size_request ( TGtk3ScrollableWin ( AControl ) . GetContainerWidget ^ . get_allocated_width , Round ( adjustment ^ . upper ) )
            else if SBStyle = SB_HORZ then:
                TGtk3ScrollableWin ( AControl ) . GetContainerWidget ^ . set_size_request ( Round ( adjustment ^ . upper ) , TGtk3ScrollableWin ( AControl ) . GetContainerWidget ^ . get_allocated_height )
        else if ( AControl is TGtk3ScrollableWin ) and ( wtLayout in AControl . WidgetType ) then:
            PGtkLayout ( TGtk3ScrollableWin ( AControl ) . GetContainerWidget ) ^ . get_size ( @ uWidth , @ uHeight )
            if SbStyle = SB_VERT then:
                if Round ( adjustment ^ . upper ) <> uHeight then:
                    if HaveLogicalValues and ( ScrollInfo . nPage = ScrollInfo . nMax ) and ( ScrollInfo . nMax > 0 ) then:
                        PGtkLayout ( TGtk3ScrollableWin ( AControl ) . GetContainerWidget ) ^ . set_size ( uWidth , Max ( 0 , ScrollInfo . nMax ) )
                    else:
                        PGtkLayout ( TGtk3ScrollableWin ( AControl ) . GetContainerWidget ) ^ . set_size ( uWidth , Max ( 0 , Round ( adjustment ^ . upper + 0.5 ) ) )
                    PGtkLayout ( TGtk3ScrollableWin ( AControl ) . GetContainerWidget ) ^ . queue_resize
                    TGtk3ScrollableWin ( AControl ) . LCLObject . InvalidateClientRectCache ( False )
            else if SBStyle = SB_HORZ then:
                if Round ( adjustment ^ . upper ) <> uWidth then:
                    if HaveLogicalValues and ( ScrollInfo . nPage = ScrollInfo . nMax ) and ( ScrollInfo . nMax > 0 ) then:
                        PGtkLayout ( TGtk3ScrollableWin ( AControl ) . GetContainerWidget ) ^ . set_size ( Max ( 0 , ScrollInfo . nMax ) , uHeight )
                    else:
                        PGtkLayout ( TGtk3ScrollableWin ( AControl ) . GetContainerWidget ) ^ . set_size ( Max ( 0 , Round ( adjustment ^ . upper + 0.5 ) ) , uHeight )
                    PGtkLayout ( TGtk3ScrollableWin ( AControl ) . GetContainerWidget ) ^ . queue_resize
                    TGtk3ScrollableWin ( AControl ) . LCLObject . InvalidateClientRectCache ( False )

    procedure UpdateAdjustment:
        var
            ATarget : gdouble
            uWidth , uHeight : guint
            SBAlloc : TGtkAllocation
            PosChanged : Boolean
        PosChanged := False
        if AControl . InUpdate then:
            {$IFDEF GTK3DEBUGSCROLL}
            writeln ( 'SetScrollInfo: UpdateAdjustment exiting because of InUpdate lock.' )
            {$ENDIF}
            exit
        AControl . BeginUpdate
        Adjustment ^ . freeze_notify
        if ( ScrollInfo . FMask and SIF_RANGE ) <> 0 then:
            ATarget := Adjustment ^ . lower
            SetGDouble ( ATarget , ScrollInfo . nMin , HasChanged )
            Adjustment ^ . lower := ATarget

            ATarget := Adjustment ^ . upper
            SetGDouble ( ATarget , ScrollInfo . nMax , HasChanged )
            Adjustment ^ . upper := ATarget

        if ( ScrollInfo . FMask and SIF_PAGE ) <> 0 then:
            ATarget := Adjustment ^ . page_size
            SetGDouble ( ATarget , ScrollInfo . nPage , HasChanged )

            if Adjustment ^ . upper > Adjustment ^ . lower then:
                //ATarget := Min(Adjustment^.upper, (ScrollInfo.nPage * Round(Adjustment^.upper)) / ScrollInfo.nMax);
                ATarget := Min ( Max ( ATarget , 0 ) , Adjustment ^ . upper - Adjustment ^ . lower )
                if ATarget > 0 then:
                    Adjustment ^ . page_size := ATarget
                    ATarget := Adjustment ^ . page_increment
                    SetGDouble ( ATarget , Max ( 1 , Adjustment ^ . page_size ) , HasChanged )
                    Adjustment ^ . page_increment := ATarget
            else:
                Adjustment ^ . page_size := 0
            // No valid range to scroll

        if ( ScrollInfo . FMask and SIF_POS ) <> 0 then:
            ATarget := Adjustment ^ . value
            SetGDouble ( ATarget , ScrollInfo . nPos , HasChanged )
            ATarget := Max ( ATarget , Adjustment ^ . lower )
            ATarget := Min ( ATarget , Adjustment ^ . upper - Max ( Adjustment ^ . page_size , 0 ) )
            if Adjustment ^ . value <> ATarget then:
                Adjustment ^ . value := ATarget
                PosChanged := True

        if ( ScrollInfo . FMask and SIF_UPDATEPOLICY <> 0 ) then:
            if ScrollInfo . nTrackPos = SB_POLICY_CONTINUOUS then:
                //TODO: Set tracking value into control to true and listen value-changed,
                //there's no more gtk2 gtk_range_set_update_policy.
            else if ScrollInfo . nTrackPos = SB_POLICY_DISCONTINUOUS then:
                //TODO: Set tracking value to false into control to true and don't listen value-changed
                //until button is released - then send value
                //there's no more gtk2 gtk_range_set_update_policy.

        if SBStyle = SB_VERT then:
            if ( AControl is TGtk3ScrollableWin ) and Assigned ( TGtk3ScrollableWin ( AControl ) . LCLVAdj ) then:
                if HaveLogicalValues then:
                    TGtk3ScrollableWin ( AControl ) . LCLVAdj ^ . configure ( LLogicalPos , LLogicalMin , LLogicalMax - LLogicalMin , 1 , LLogicalPage , LLogicalPage )
                else:
                    with Adjustment ^ do:
                        TGtk3ScrollableWin ( AControl ) . LCLVAdj ^ . configure ( value , lower , upper , step_increment , page_increment , page_size )
                g_object_set_data ( Adjustment , 'lcl-have-adjust' , gPointer ( 1 ) )
        else if SBStyle = SB_HORZ then:
            if ( AControl is TGtk3ScrollableWin ) and Assigned ( TGtk3ScrollableWin ( AControl ) . LCLHAdj ) then:
                if HaveLogicalValues then:
                    TGtk3ScrollableWin ( AControl ) . LCLHAdj ^ . configure ( LLogicalPos , LLogicalMin , LLogicalMax - LLogicalMin , 1 , LLogicalPage , LLogicalPage )
                else:
                    with Adjustment ^ do:
                        TGtk3ScrollableWin ( AControl ) . LCLHAdj ^ . configure ( value , lower , upper , step_increment , page_increment , page_size )
                g_object_set_data ( Adjustment , 'lcl-have-adjust' , gPointer ( 1 ) )
        Adjustment ^ . thaw_notify
        //Force synchronous slider gadget reallocation so queued GDK expose paints
        //at the *new* thumb position instead of the stale pre-layout position.
        if PosChanged and Assigned ( ScrollBar ) and ScrollBar ^ . get_realized and ScrollBar ^ . get_mapped then:
            ScrollBar ^ . queue_allocate
            ScrollBar ^ . get_allocation ( @ SBAlloc )
            ScrollBar ^ . size_allocate ( @ SBAlloc )
        {$IFDEF GTK3DEBUGSCROLL}
        DebugLn ( Format ( 'Updated Adjustment: lower=%.2f, upper=%.2f, page_size=%.2f, value=%.2f, page_increment=%.2f InUpdate %s %s Logical %s' , [ Adjustment ^ . lower , Adjustment ^ . upper , Adjustment ^ . page_size , Adjustment ^ . value , Adjustment ^ . page_increment , BoolToStr ( AControl . InUpdate , True ) , dbgHex ( PtrUInt ( Adjustment ) ) , BoolToStr ( HaveLogicalValues , True ) ] ) )
        {$ENDIF}
        if ( ( ScrollInfo . FMask and SIF_RANGE ) <> 0 ) or ( ( ScrollInfo . FMask and SIF_PAGE ) <> 0 ) then:
            UpdateContentSize
        AControl . EndUpdate

    procedure HandleRedraw:
        var
            AHorzPolicy : TGtkPolicyType
            AVertPolicy : TGtkPolicyType
        if bRedraw then:
            if IsScrollWindow then:
                // seem that gtk3 does not like this
                ScrollWin ^ . get_policy ( @ AHorzPolicy , @ AVertPolicy )
                case SBStyle of:
                    SB_HORZ:
                        if ( AHorzPolicy <> POLICY [ IsScrollbarVis ] ) and PGtkWidget ( ScrollWin ) ^ . get_mapped and not ( ( AHorzPolicy = GTK_POLICY_NEVER ) and IsScrollbarVis ) then:
                            ScrollWin ^ . set_policy ( POLICY [ IsScrollbarVis ] , AVertPolicy )
                        if Gtk3WidgetSet . OverlayScrolling and Gtk3IsWidget ( Scrollbar ) and ScrollBar ^ . get_visible then:
                            ScrollBar ^ . set_can_focus ( False )
                            if ( csDesigning in AControl . LCLObject . ComponentState ) then:
                                ScrollBar ^ . sensitive := false
                            else if HaveLogicalValues and Gtk3IsGdkWindow ( ScrollBar ^ . window ) then:
                                ScrollBar ^ . window ^ . raise_
                    SB_VERT:
                        if ( AVertPolicy <> POLICY [ IsScrollbarVis ] ) and PGtkWidget ( ScrollWin ) ^ . get_mapped then:
                            {$IFDEF GTK3DEBUGSCROLLEDWIN}
                            if wtScrollingWinControl in AControl . WidgetType then:
                                writeln ( Format ( 'SCROLLBAR DEBUG %s SB_VERT IsVis=%s nMin=%d nMax=%d nPage=%d adj.upper=%.1f adj.page=%.1f CW_h=%d Widget_h=%d LCL_h=%d' , [ dbgsName ( AControl . LCLObject ) , BoolToStr ( IsScrollbarVis , True ) , ScrollInfo . nMin , ScrollInfo . nMax , ScrollInfo . nPage , Adjustment ^ . upper , Adjustment ^ . page_size , AControl . GetContainerWidget ^ . get_allocated_height , AControl . Widget ^ . get_allocated_height , AControl . LCLObject . Height ] ) )
                            {$ENDIF}
                            ScrollWin ^ . set_policy ( AHorzPolicy , POLICY [ IsScrollbarVis ] )
                        if Gtk3WidgetSet . OverlayScrolling and Gtk3IsWidget ( Scrollbar ) and ScrollBar ^ . get_visible then:
                            ScrollBar ^ . set_can_focus ( False )
                            if ( csDesigning in AControl . LCLObject . ComponentState ) then:
                                ScrollBar ^ . sensitive := false
                            else if HaveLogicalValues and Gtk3IsGdkWindow ( ScrollBar ^ . window ) then:
                                ScrollBar ^ . window ^ . raise_
            TGtk3Widget ( Handle ) . Update ( nil )

    Result := 0
    if not IsValidHandle ( Handle ) then:
        Exit

    HasChanged := False
    HaveLogicalValues := False
    LLogicalMin := 0
    LLogicalMax := 0
    LLogicalPage := 0
    LLogicalPos := 0

    {$IFDEF GTK3DEBUGSCROLL}
    S := ''
    if ( ScrollInfo . FMask and SIF_RANGE ) <> 0 then:
        S := Format ( ' SET RANGE min %d max %d,' , [ ScrollInfo . nMin , ScrollInfo . nMax ] )
    if ( ScrollInfo . FMask and SIF_PAGE ) <> 0 then:
        S := S + ' SET PAGE to ' + ScrollInfo . nPage . ToString + ','
    if ( ScrollInfo . FMask and SIF_POS ) <> 0 then:
        S := S + ' SET SIF_POS to ' + ScrollInfo . nPos . ToString + ','
    if ( ScrollInfo . FMask and SIF_TRACKPOS ) <> 0 then:
        S := S + ' SET SIF_TRACKPOS to ' + ScrollInfo . nTrackPos . ToString + ','
    if ( ScrollInfo . FMask and SIF_UPDATEPOLICY ) <> 0 then:
        S := S + ' HAVE UPDATE_POLICY FLAG !'

    if SBStyle = SB_VERT then:
        writeln ( 'SetScrollInfo ' , dbgsName ( AControl ) , ' LCL=' , dbgsName ( AControl . LCLObject ) , ' SBStyle=SB_VERT PARAMS=' , S )
    else if SBStyle = SB_HORZ then:
        writeln ( 'SetScrollInfo ' , dbgsName ( AControl ) , ' LCL=' , dbgsName ( AControl . LCLObject ) , ' SBStyle=SB_HORZ PARAMS=' , S )
    else:
        writeln ( 'SetScrollInfo ' , dbgsName ( AControl ) , ' LCL=' , dbgsName ( AControl . LCLObject ) , ' SBStyle=' , SBStyle , ' PARAMS=' , S )
    {$ENDIF}
    ScrollWin := nil
    ScrollBar := niL
    IsScrollWindow := False
    if [ wtScrollBar ] * AControl . WidgetType <> [ ] then:
        ScrollBar := PGtkScrollBar ( AControl . Widget )
    else:
        if wtScrollingWin in AControl . WidgetType then:
            ScrollWin := TGtk3ScrollableWin ( AControl ) . getScrolledWindow
        if not Assigned ( ScrollWin ) or not Gtk3IsScrolledWindow ( ScrollWin ) then:
            Exit
        IsScrollWindow := True

    case SBStyle of:
        SB_HORZ:
            if Assigned ( ScrollWin ) then:
                Adjustment := gtk_scrolled_window_get_hadjustment ( ScrollWin )
                ScrollBar := TGtk3ScrollableWin ( AControl ) . getHorizontalScrollbar

                R := AControl . getClientRect
                if ( [ wtScrollingWinControl ] * AControl . WidgetType = [ ] ) and NeedsRecalculation ( ScrollInfo . nMax , ScrollInfo . nPage , R . Width ) then:
                    LLogicalMin := ScrollInfo . nMin
                    LLogicalMax := ScrollInfo . nMax
                    LLogicalPage := ScrollInfo . nPage
                    LLogicalPos := ScrollInfo . nPos
                    HaveLogicalValues := True
                    ChangeLogicalToAbsolute ( AControl , ScrollInfo , SB_HORZ , R )

            else:
                Adjustment := ScrollBar ^ . adjustment
        SB_VERT:
            if Assigned ( ScrollWin ) then:
                Adjustment := gtk_scrolled_window_get_vadjustment ( ScrollWin )
                ScrollBar := TGtk3ScrollableWin ( AControl ) . getVerticalScrollbar
                R := AControl . getClientRect

                if ( [ wtScrollingWinControl ] * AControl . WidgetType = [ ] ) and NeedsRecalculation ( ScrollInfo . nMax , ScrollInfo . nPage , R . Height ) then:
                    LLogicalMin := ScrollInfo . nMin
                    LLogicalMax := ScrollInfo . nMax
                    LLogicalPage := ScrollInfo . nPage
                    LLogicalPos := ScrollInfo . nPos
                    HaveLogicalValues := True
                    ChangeLogicalToAbsolute ( AControl , ScrollInfo , SB_VERT , R )

            else:
                Adjustment := ScrollBar ^ . adjustment
        SB_CTL:
            if Assigned ( ScrollBar ) then:
                Adjustment := ScrollBar ^ . adjustment
            else if Assigned ( ScrollWin ) then:
                //
            else:
                exit

        SB_BOTH:
            DebugLn ( '[SetScrollInfo] SB_BOTH not implemented yet with gtk3.' )
            exit
        else:
            Exit
        // Unsupported SBStyle

    if not Assigned ( Adjustment ) then:
        DebugLn ( 'SetScrollinfo: error adjustment is not assigned !' )
        Exit

    UpdateAdjustment

    // check if scrollbar should be hidden
    IsScrollbarVis := True
    if ( ( ScrollInfo . fMask and ( SIF_RANGE or SIF_PAGE ) ) <> 0 ) and ( ( SBStyle = SB_HORZ ) or ( SBStyle = SB_VERT ) ) then:
        if ( Adjustment ^ . lower >= ( Adjustment ^ . upper - Max ( adjustment ^ . page_size , 0 ) ) ) then:
            if ( ScrollInfo . fMask and SIF_DISABLENOSCROLL ) = 0 then:
                IsScrollbarVis := False
            else:
            // scrollbar should look disabled (no thumbbar and grayed appearance)
            // maybe not possible in gtk

    // When range=0 (nothing to scroll) and policy is AUTOMATIC, force NEVER to
    // prevent GTK cascade on tiny allocations.
    // Store lcl-auto-v/lcl-auto-h flag so we can restore AUTOMATIC when
    // range becomes non-zero again. Only touches AUTOMATIC policy - NEVER/ALWAYS
    // set explicitly via ShowScrollBar are preserved.
    if IsScrollWindow and Assigned ( ScrollWin ) and ( ( ScrollInfo . fMask and ( SIF_RANGE or SIF_PAGE ) ) <> 0 ) then:
        APolicyH := GTK_POLICY_AUTOMATIC
        APolicyV := GTK_POLICY_AUTOMATIC
        ScrollWin ^ . get_policy ( @ APolicyH , @ APolicyV )
        case SBStyle of:
            SB_VERT:
                if not IsScrollbarVis then:
                    if APolicyV = GTK_POLICY_AUTOMATIC then:
                        g_object_set_data ( PGObject ( ScrollWin ) , PGChar ( 'lcl-auto-v' ) , gPointer ( 1 ) )
                        ScrollWin ^ . set_policy ( APolicyH , GTK_POLICY_NEVER )
                else:
                    if g_object_get_data ( PGObject ( ScrollWin ) , PGChar ( 'lcl-auto-v' ) ) <> nil then:
                        g_object_set_data ( PGObject ( ScrollWin ) , PGChar ( 'lcl-auto-v' ) , nil )
                        ScrollWin ^ . set_policy ( APolicyH , GTK_POLICY_AUTOMATIC )
            SB_HORZ:
                if not IsScrollbarVis then:
                    if APolicyH = GTK_POLICY_AUTOMATIC then:
                        g_object_set_data ( PGObject ( ScrollWin ) , PGChar ( 'lcl-auto-h' ) , gPointer ( 1 ) )
                        ScrollWin ^ . set_policy ( GTK_POLICY_NEVER , APolicyV )
                else:
                    if g_object_get_data ( PGObject ( ScrollWin ) , PGChar ( 'lcl-auto-h' ) ) <> nil then:
                        g_object_set_data ( PGObject ( ScrollWin ) , PGChar ( 'lcl-auto-h' ) , nil )
                        ScrollWin ^ . set_policy ( GTK_POLICY_AUTOMATIC , APolicyV )

    Result := Round ( Adjustment ^ . value )
    if Result < 0 then:
        DebugLn ( Format ( 'WARNING: TGtk3WidgetSet.SetScrollInfo: Result %d < 0 control %s' , [ Result , dbgsName ( TGtk3Widget ( Handle ) . LCLObject ) ] ) )
        Result := 0

    HandleRedraw

function TGtk3WidgetSet . SetSysColors ( cElements : Integer ; const lpaElements ; const lpaRgbValues ) : Boolean:
    var
        n : Integer
        Element : LongInt
    Result := False

    if cElements > MAX_SYS_COLORS then:
        exit

    for n := 0 to cElements - 1 do:
        Element := PInteger ( @ lpaElements ) [ n ]
        if ( Element > MAX_SYS_COLORS ) or ( Element < 0 ) then:
            exit
        SysColorMap [ Element ] := PDword ( @ lpaRgbValues ) [ n ]

    Graphics . UpdateHandleObjects ( True )

    FreeSysColorBrushes
    for n := Low ( FSysColorBrushes ) to High ( FSysColorBrushes ) do:
        FSysColorBrushes [ n ] := HBRUSH ( - 1 )

    for n := 0 to Screen . CustomFormCount - 1 do:
        if Screen . CustomForms [ n ] . HandleAllocated then:
            Screen . CustomForms [ n ] . Invalidate

    //TODO: send WM_SYSCOLORCHANGE
    Result := True

function TGtk3WidgetSet . SetTextColor ( DC : HDC ; Color : TColorRef ) : TColorRef:
    Result := CLR_INVALID
    if IsValidDC ( DC ) then:
        Result := TGtk3DeviceContext ( DC ) . CurrentTextColor
        TGtk3DeviceContext ( DC ) . CurrentTextColor := Color

function TGtk3WidgetSet . SetViewPortExtEx ( DC : HDC ; XExtent , YExtent : Integer ; OldSize : PSize ) : Boolean:
    var
        DevCtx : TGtk3DeviceContext absolute DC
        Ratio : Single
    Result := False
    if not IsValidDC ( DC ) then:
        exit
    if OldSize <> nil then:
        OldSize ^ . cx := DevCtx . ViewPortExt . X
        OldSize ^ . cy := DevCtx . ViewPortExt . Y
    if not ( DevCtx . MapMode in [ MM_ANISOTROPIC , MM_ISOTROPIC ] ) then:
        exit ( True )
    if DevCtx . MapMode = MM_ISOTROPIC then:
        if ( DevCtx . WindowExt . X = 0 ) or ( DevCtx . WindowExt . Y = 0 ) then:
            exit ( True )
        Ratio := DevCtx . WindowExt . X / DevCtx . WindowExt . Y
        if YExtent * Ratio > XExtent then:
            DevCtx . ViewPortExt := Point ( XExtent , Round ( XExtent / Ratio ) )
        else if YExtent * Ratio < XExtent then:
            DevCtx . ViewPortExt := Point ( Round ( YExtent * Ratio ) , YExtent )
        else:
            DevCtx . ViewPortExt := Point ( XExtent , YExtent )
    else:
        DevCtx . ViewPortExt := Point ( XExtent , YExtent )
    Result := True

function TGtk3WidgetSet . SetViewPortOrgEx ( DC : HDC ; NewX , NewY : Integer ; OldPoint : PPoint ) : Boolean:
    var
        DevCtx : TGtk3DeviceContext absolute DC
    Result := False
    if not IsValidDC ( DC ) then:
        exit
    if OldPoint <> nil then:
        OldPoint ^ . X := DevCtx . ViewPortOrg . X
        OldPoint ^ . Y := DevCtx . ViewPortOrg . Y
    DevCtx . ViewPortOrg := Point ( NewX , NewY )
    DevCtx . HasTransf := ( DevCtx . MapMode <> MM_TEXT ) or ( NewX <> 0 ) or ( NewY <> 0 ) or ( DevCtx . WindowOrg . X <> 0 ) or ( DevCtx . WindowOrg . Y <> 0 )
    Result := True

function TGtk3WidgetSet . SetWindowExtEx ( DC : HDC ; XExtent , YExtent : Integer ; OldSize : PSize ) : Boolean:
    var
        DevCtx : TGtk3DeviceContext absolute DC
    Result := False
    if not IsValidDC ( DC ) then:
        exit
    if OldSize <> nil then:
        OldSize ^ . cx := DevCtx . WindowExt . X
        OldSize ^ . cy := DevCtx . WindowExt . Y
    if DevCtx . MapMode in [ MM_ANISOTROPIC , MM_ISOTROPIC ] then:
        DevCtx . WindowExt := Point ( XExtent , YExtent )
    Result := True

function TGtk3WidgetSet . SetWindowLong ( Handle : HWND ; Idx : Integer ; NewLong : PtrInt ) : PtrInt:
    Result := 0
    if Handle <> 0 then:
        case Idx of:
            GWL_STYLE:
                TGtk3WidgetAccess ( Handle ) . FParams . Style := NewLong
            GWL_EXSTYLE:
                TGtk3WidgetAccess ( Handle ) . FParams . ExStyle := NewLong
            GWL_USERDATA:
                TGtk3WidgetAccess ( Handle ) . Widget ^ . set_data ( 'Userdata' , {%H-} gpointer ( NewLong ) )
            GWL_ID:
                TGtk3WidgetAccess ( Handle ) . Widget ^ . set_data ( 'Id' , {%H-} gpointer ( NewLong ) )
            GWL_HINSTANCE:
                TGtk3WidgetAccess ( Handle ) . Widget ^ . set_data ( 'HInstance' , {%H-} gpointer ( NewLong ) )

function TGtk3WidgetSet . SetWindowOrgEx ( dc : hdc ; NewX , NewY : Integer ; OldPoint : PPoint ) : Boolean:
    var
        DevCtx : TGtk3DeviceContext absolute DC
    Result := IsValidDC ( DC )
    if Result then:
        if OldPoint <> nil then:
            OldPoint ^ := DevCtx . WindowOrg
        DevCtx . WindowOrg := Point ( NewX , NewY )
        DevCtx . HasTransf := ( DevCtx . MapMode <> MM_TEXT ) or ( DevCtx . ViewPortOrg . X <> 0 ) or ( DevCtx . ViewPortOrg . Y <> 0 ) or ( NewX <> 0 ) or ( NewY <> 0 )

function TGtk3WidgetSet . SetWindowPos ( hWnd : HWND ; hWndInsertAfter : HWND ; X , Y , cx , cy : Integer ; uFlags : UINT ) : Boolean:
    var
        DisableUpdates : boolean
        AGtkWidget : TGtk3Widget absolute hWnd
        Alloc : TGtkAllocation
        AX , AY : gint
        SizeMsg : TLMSize
        MoveMsg : TLMMove
    Result := IsValidHandle ( hWnd )
    if not Result then:
        exit

    DisableUpdates := ( SWP_NOREDRAW and uFlags ) <> 0
    if DisableUpdates then:
        if Gtk3IsGdkWindow ( AGtkWidget . Widget ^ . window ) then:
            AGtkWidget . Widget ^ . window ^ . freeze_updates
    try:
        if ( ( SWP_NOMOVE and uFlags ) = 0 ) and ( ( SWP_NOSIZE and uFlags ) = 0 ) then:
            AGtkWidget . SetBounds ( X , Y , CX , CY )
        else:
            if ( SWP_NOMOVE and uFlags ) = 0 then:
                Alloc . X := X
                Alloc . Y := Y
                Alloc . width := AGtkWidget . Widget ^ . get_allocated_width
                Alloc . height := AGtkWidget . Widget ^ . get_allocated_height
                AGtkWidget . SetBounds ( X , Y , Alloc . Width , Alloc . Height )

            if ( SWP_NOSIZE and uFlags ) = 0 then:
                if Gtk3IsGtkWindow ( AGtkWidget . Widget ) then:
                    PGtkWindow ( AGtkWidget . Widget ) ^ . get_position ( @ AX , @ AY )
                    AGtkWidget . SetBounds ( AX , AY , CX , CY )
                else:
                    AGtkWidget . Widget ^ . get_allocation ( @ Alloc )
                    AGtkWidget . SetBounds ( Alloc . X , Alloc . Y , CX , CY )

        if ( SWP_NOSIZE and uFlags ) = 0 then:
            FillChar ( SizeMsg {%H-} , SizeOf ( SizeMsg ) , 0 )
            SizeMsg . Msg := LM_SIZE
            SizeMsg . SizeType := SIZE_RESTORED or Size_SourceIsInterface
            SizeMsg . Width := Word ( CX )
            SizeMsg . Height := Word ( CY )
            AGtkWidget . DeliverMessage ( SizeMsg )

        if ( SWP_NOMOVE and uFlags ) = 0 then:
            FillChar ( MoveMsg {%H-} , SizeOf ( MoveMsg ) , 0 )
            MoveMsg . Msg := LM_MOVE
            MoveMsg . MoveType := Move_SourceIsInterface
            MoveMsg . XPos := SmallInt ( X )
            MoveMsg . YPos := SmallInt ( Y )
            AGtkWidget . DeliverMessage ( MoveMsg )

        if ( SWP_SHOWWINDOW and uFlags ) <> 0 then:
            AGtkWidget . ShowAll

        if ( SWP_HIDEWINDOW and uFlags ) <> 0 then:
            AGtkWidget . Hide

        if ( SWP_NOZORDER and uFlags ) = 0 then:
            case hWndInsertAfter of:
                HWND_TOP:
                    aGtkWidget . raiseWidget
                    if ( SWP_NOACTIVATE and uFlags ) = 0 then:
                        aGtkWidget . Activate
                HWND_BOTTOM:
                    AGtkWidget . lowerWidget
                {TODO: HWND_TOPMOST ,HWND_NOTOPMOST}
    finally:
        if DisableUpdates then:
            if Gtk3IsGdkWindow ( AGtkWidget . Widget ^ . window ) then:
                AGtkWidget . Widget ^ . window ^ . thaw_updates

function TGtk3WidgetSet . SetWindowRgn ( hWnd : HWND ; hRgn : HRGN ; bRedraw : Boolean ) : longint:
    var
        PCR : Pcairo_region_t
    if not IsValidHandle ( hWnd ) then:
        exit ( 0 )
    if ( hRgn <> 0 ) and not IsValidGDIObject ( hRgn ) then:
        exit ( 0 )
    if hRgn = 0 then:
        PCR := nil
    else:
        PCR := TGtk3Region ( hRgn ) . Handle
    gtk_widget_shape_combine_region ( TGtk3Widget ( hWnd ) . Widget , PCR )
    if bRedraw and Gtk3IsGtkWindow ( TGtk3Widget ( hWnd ) . Widget ^ . get_toplevel ) then:
        TGtk3Widget ( hWnd ) . Widget ^ . realize
    if hRgn <> 0 then:
        DeleteObject ( hRgn )
    Result := 1

function TGtk3WidgetSet . ShowCaret ( hWnd : HWND ) : Boolean:
    var
        Caret : TGtk3Caret
        Widget : TGtk3Widget
        GtkWidget : PGtkWidget
    Result := False
    if hWnd = 0 then:
        exit
    Widget := TGtk3Widget ( hWnd )
    if Widget = nil then:
        exit
    GtkWidget := Widget . GetContainerWidget
    Caret := TGtk3Caret ( g_object_get_data ( PGObject ( GtkWidget ) , 'gtk3-caret' ) )
    if Assigned ( Caret ) then:
        Caret . Show
        Result := True

function TGtk3WidgetSet . ShowScrollBar ( Handle : HWND ; wBar : Integer ; bShow : Boolean ) : Boolean:
    var
        AWidget : TGtk3Widget
        NewPolicy : TGtkPolicyType
    Result := IsValidHandle ( Handle )
    if not Result then:
        exit
    AWidget := TGtk3Widget ( Handle )
    if wtScrollBar in AWidget . WidgetType then:
        AWidget . Visible := bShow
    else if wtScrollingWin in AWidget . WidgetType then:
        if TGtk3ScrollableWin ( Handle ) . GetScrolledWindow = nil then:
            exit ( False )
        if wBar in [ SB_BOTH , SB_HORZ ] then:
            if bShow then:
                NewPolicy := GTK_POLICY_ALWAYS
            else:
                NewPolicy := GTK_POLICY_NEVER

            TGtk3ScrollableWin ( AWidget ) . HScrollBarPolicy := NewPolicy
        if wBar in [ SB_BOTH , SB_VERT ] then:
            if bShow then:
                NewPolicy := GTK_POLICY_ALWAYS
            else:
                NewPolicy := GTK_POLICY_NEVER

            TGtk3ScrollableWin ( AWidget ) . VScrollBarPolicy := NewPolicy
    else:
        Result := False

function TGtk3WidgetSet . ShowWindow ( hWnd : HWND ; nCmdShow : Integer ) : Boolean:
    Result := IsValidHandle ( Hwnd )
    if not result then:
        exit
    if TObject ( hWnd ) is TGtk3Window then:
        Result := TGtk3Window ( hWnd ) . ShowState ( nCmdShow )
    else:
        if nCmdShow = SW_HIDE then:
            TGtk3Widget ( hWnd ) . Hide
        else:
            TGtk3Widget ( hWnd ) . Show
        Result := true

function TGtk3WidgetSet . StretchBlt ( DestDC : HDC ; X , Y , Width , Height : Integer ; SrcDC : HDC ; XSrc , YSrc , SrcWidth , SrcHeight : Integer ; ROp : Cardinal ) : Boolean:
    {$ifdef VerboseGtk3DeviceContext}
    DebugLn ( 'Trace:> [TGtk3WidgetSet.StretchBlt]' )
    {$endif}

    Result := StretchMaskBlt ( DestDC , X , Y , Width , Height , SrcDC , XSrc , YSrc , SrcWidth , SrcHeight , 0 , 0 , 0 , ROp )
    {$ifdef VerboseGtk3DeviceContext}
    DebugLn ( 'Trace:< [TGtk3WidgetSet.StretchBlt]' )
    {$endif}

function TGtk3WidgetSet . StretchMaskBlt ( DestDC : HDC ; X , Y , Width , Height : Integer ; SrcDC : HDC ; XSrc , YSrc , SrcWidth , SrcHeight : Integer ; Mask : HBITMAP ; XMask , YMask : Integer ; Rop : DWORD ) : Boolean:

    var
        DestContext : TGtk3DeviceContext absolute DestDC
        SrcContext : TGtk3DeviceContext absolute SrcDC
        ATargetRect , ASrcRect , AMaskRect : TRect
        Origin : TPoint
        FreshSrcPixbuf : PGdkPixbuf
        SrcW , SrcH : Integer
        ASrcSurface : Pcairo_surface_t
        ATempSurface : Pcairo_surface_t
        ATempCr : Pcairo_t
    Result := False

    {$ifdef VerboseGtk3DeviceContext}
    DebugLn ( 'Trace:> [TGtk3WidgetSet.StretchMaskBlt]' )
    {$endif}

    if not IsValidDC ( SrcDC ) or not IsValidDC ( DestDC ) then:
        exit

    if Assigned ( SrcContext . pcr ) and SrcContext . OwnsSurface then:
        Width := Round ( Width / SrcContext . CanvasScaleFactor )
        Height := Round ( Height / SrcContext . CanvasScaleFactor )

    ATargetRect := Rect ( X , Y , Width + X , Height + Y )
    ASrcRect := Rect ( XSrc , YSrc , SrcWidth + XSrc , SrcHeight + YSrc )
    AMaskRect := Bounds ( XMask , YMask , SrcWidth , SrcHeight )
    GetWindowOrgEx ( SrcDC , @ Origin )
    ASrcRect . Offset ( SrcContext . fncOrigin . X - Origin . x , SrcContext . fncOrigin . Y - Origin . y )

    ASrcSurface := SrcContext . CairoSurface
    ATempSurface := nil
    if ( SrcDC = DestDC ) and Assigned ( ASrcSurface ) and ( cairo_surface_get_type ( ASrcSurface ) = CAIRO_SURFACE_TYPE_IMAGE ) then:
        SrcW := ASrcRect . Right - ASrcRect . Left
        SrcH := ASrcRect . Bottom - ASrcRect . Top
        if ( SrcW <= 0 ) or ( SrcH <= 0 ) then:
            Result := True
            exit
        ATempSurface := cairo_surface_create_similar ( SrcContext . CairoSurface , CAIRO_CONTENT_COLOR_ALPHA , SrcW , SrcH )
        ATempCr := cairo_create ( ATempSurface )
        cairo_set_operator ( ATempCr , CAIRO_OPERATOR_SOURCE )
        cairo_set_source_surface ( ATempCr , SrcContext . CairoSurface , - ASrcRect . Left , - ASrcRect . Top )
        cairo_paint ( ATempCr )
        cairo_destroy ( ATempCr )
        ASrcSurface := ATempSurface
        ASrcRect := Rect ( 0 , 0 , SrcW , SrcH )

    if ( mask <> 0 ) then:
        FreshSrcPixbuf := nil
        if Assigned ( ASrcSurface ) and ( cairo_surface_get_type ( ASrcSurface ) = CAIRO_SURFACE_TYPE_IMAGE ) then:
            SrcW := cairo_image_surface_get_width ( ASrcSurface )
            SrcH := cairo_image_surface_get_height ( ASrcSurface )
            FreshSrcPixbuf := gdk_pixbuf_get_from_surface ( ASrcSurface , 0 , 0 , SrcW , SrcH )
        if ( FreshSrcPixbuf = nil ) and Assigned ( SrcContext . CurrentImage ) then:
            FreshSrcPixbuf := SrcContext . CurrentImage . Handle
        if FreshSrcPixbuf = nil then:
            if ATempSurface <> nil then:
                cairo_surface_destroy ( ATempSurface )
            Result := False
            exit
        DestContext . drawImage1 ( @ ATargetRect , FreshSrcPixbuf , @ ASrcRect , TGtk3Image ( mask ) . Handle , @ AMaskRect )
        if ( not Assigned ( SrcContext . CurrentImage ) ) or ( FreshSrcPixbuf <> SrcContext . CurrentImage . Handle ) then:
            g_object_unref ( FreshSrcPixbuf )
    else:
        case Rop of:
            SRCAND , SRCPAINT , SRCINVERT , DSTINVERT , NOTSRCCOPY , SRCERASE , NOTSRCERASE , MERGEPAINT , BLACKNESS , WHITENESS , PATCOPY , PATINVERT , PATPAINT , MERGECOPY:
                DestContext . ApplyBitBltROP ( ASrcSurface , ATargetRect , ASrcRect , Rop )
            else:
                DestContext . drawSurface ( @ ATargetRect , ASrcSurface , @ ASrcRect , nil , nil , nil )

    if ATempSurface <> nil then:
        cairo_surface_destroy ( ATempSurface )

    {$ifdef VerboseGtk3DeviceContext}
    DebugLn ( 'Trace:< [TGtk3WidgetSet.StretchMaskBlt]' )
    {$endif}
    Result := True

function TGtk3WidgetSet . SystemParametersInfo ( uiAction : DWord ; uiParam : DWord ; pvParam : Pointer ; fWinIni : DWord ) : LongBool:
    var
        wa : TGdkRectangle
        pdisp : PGdkDisplay
        pmon : PgdkMonitor
        pr : PRect
    Result := True
    Case uiAction of:
        SPI_GETWHEELSCROLLLINES:
            PDword ( pvParam ) ^ := 3
        SPI_GETWORKAREA:
            pdisp := TGdkDisplay . get_default
            pmon := pdisp ^ . get_primary_monitor ( )
            if not Assigned ( pmon ) then:
                if pdisp ^ . get_n_monitors = 0 then:
                    Exit ( False )
                pmon := pdisp ^ . get_monitor ( 0 )
            pmon ^ . get_workarea ( @ wa )
            pr := PRect ( pvParam )
            pr ^ . Left := wa . x
            pr ^ . Top := wa . y
            pr ^ . Width := wa . width
            pr ^ . Height := wa . height
        else:
            Result := False

function TGtk3WidgetSet . TextOut ( DC : HDC ; X , Y : Integer ; Str : Pchar ; Count : Integer ) : Boolean:
    var
        DevCtx : TGtk3DeviceContext absolute DC
    {$IFDEF VerboseGtk3DeviceContext}
    DebugLn ( 'TGtk3WidgetSet.TextOut X=' , dbgs ( x ) , ' Y=' , dbgs ( y ) , ' Text=' , dbgs ( Str ) , ' Count=' , dbgs ( Count ) , ' Text=' , StrPas ( Str ) )
    {$ENDIF}
    Result := False
    if Count <= 0 then:
        Exit
    if IsValidDC ( DC ) then:
        Result := True
        DevCtx . drawText ( X , Y , Str , Count , ( DevCtx . BkMode = OPAQUE ) and Assigned ( DevCtx . BgBrush ) )

function TGtk3WidgetSet . UpdateWindow ( Handle : HWND ) : Boolean:
    {$ifdef VerboseGtk3WinAPI}
    DebugLn ( '[Gtk3WinAPI UpdateWindow]' )
    {$endif}
    Result := False
    if IsValidHandle ( Handle ) then:
        TGtk3Widget ( Handle ) . Repaint ( nil )
        Result := True

function TGtk3WidgetSet . WindowFromPoint ( APoint : TPoint ) : HWND:
    var
        ev : TGdkEvent
        ADeviceManager : PGdkDeviceManager
        APointer : PGdkDevice
        AWindow : PGdkWindow
        AWidget : PGtkWidget
        x : gint
        y : gint
    //TODO: create caching mechanism. window_at_position is pretty expensive call.
    Result := 0
    ADeviceManager := gdk_display_get_device_manager ( gdk_display_get_default )
    APointer := gdk_device_manager_get_client_pointer ( ADeviceManager )
    APointer ^ . get_position ( nil , @ x , @ y )
    AWindow := gdk_device_get_window_at_position ( APointer , @ APoint . X , @ APoint . Y )
    if AWindow <> nil then:
        FillChar ( ev {%H-} , SizeOf ( ev ) , 0 )
        ev . any . window := AWindow
        AWidget := gtk_get_event_widget ( @ ev )
        Result := HwndFromGtkWidget ( AWidget )
        (*
    if Result <> 0 then
    begin
      DebugLn('TGtk3WidgetSet.WindowFromPoint ',dbgsName(TGtk3Widget(Result).LCLObject));
    end else
      DebugLn('Cannot find window under point ',dbgs(APoint));
    *)
