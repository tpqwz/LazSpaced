unit uPSR_graphics
{$I PascalScript.inc}
interface
uses uPSRuntime , uPSUtils

procedure RIRegisterTGRAPHICSOBJECT ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTFont ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTPEN ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTBRUSH ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTCanvas ( cl : TPSRuntimeClassImporter )
procedure RIRegisterTGraphic ( CL : TPSRuntimeClassImporter )
procedure RIRegisterTBitmap ( CL : TPSRuntimeClassImporter ; Streams : Boolean )
procedure RIRegisterTPicture ( CL : TPSRuntimeClassImporter )

procedure RIRegister_Graphics ( Cl : TPSRuntimeClassImporter ; Streams : Boolean )

implementation
{$IFNDEF FPC}
uses Classes {$IFDEF CLX} , QGraphics {$ELSE} , Windows , Graphics {$ENDIF} {$IFDEF DELPHI_TOKYO_UP} , UITypes {$ENDIF}
{$ELSE}
uses Classes , Graphics , LCLType
{$ENDIF}

{$IFNDEF CLX}
procedure TFontHandleR ( Self : TFont ; var T : Longint ):
    T := Self . Handle
procedure TFontHandleW ( Self : TFont ; T : Longint ):
    Self . Handle := T
{$ENDIF}
procedure TFontPixelsPerInchR ( Self : TFont ; var T : Longint ):
    T := Self . PixelsPerInch
procedure TFontPixelsPerInchW ( Self : TFont ; T : Longint ):
    {$IFNDEF FPC}
    Self . PixelsPerInch := T
    {$ENDIF}
procedure TFontStyleR ( Self : TFont ; var T : TFontStyles ):
    T := Self . Style
procedure TFontStyleW ( Self : TFont ; T : TFontStyles ):
    Self . Style := T

procedure RIRegisterTFont ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TFont ) do:
        RegisterConstructor ( @ TFont . Create , 'Create' )
        {$IFNDEF CLX}
        RegisterPropertyHelper ( @ TFontHandleR , @ TFontHandleW , 'Handle' )
        {$ENDIF}
        RegisterPropertyHelper ( @ TFontPixelsPerInchR , @ TFontPixelsPerInchW , 'PixelsPerInch' )
        RegisterPropertyHelper ( @ TFontStyleR , @ TFontStyleW , 'Style' )
{$IFNDEF CLX}
procedure TCanvasHandleR ( Self : TCanvas ; var T : Longint ):
    T := Self . Handle
procedure TCanvasHandleW ( Self : TCanvas ; T : Longint ):
    Self . Handle := T
{$ENDIF}

procedure TCanvasPixelsR ( Self : TCanvas ; var T : Longint ; X , Y : Longint ):
    T := Self . Pixels [ X , Y ]
procedure TCanvasPixelsW ( Self : TCanvas ; T , X , Y : Longint ):
    Self . Pixels [ X , Y ] := T
{$IFDEF FPC}
procedure TCanvasArc ( Self : TCanvas ; X1 , Y1 , X2 , Y2 , X3 , Y3 , X4 , Y4 : Integer ):
    Self . Arc ( X1 , Y1 , X2 , Y2 , X3 , Y3 , X4 , Y4 )
procedure TCanvasChord ( Self : TCanvas ; X1 , Y1 , X2 , Y2 , X3 , Y3 , X4 , Y4 : Integer ):
    self . Chord ( X1 , Y1 , X2 , Y2 , X3 , Y3 , X4 , Y4 )
procedure TCanvasRectangle ( Self : TCanvas ; X1 , Y1 , X2 , Y2 : integer ):
    self . Rectangle ( x1 , y1 , x2 , y2 )
procedure TCanvasRoundRect ( Self : TCanvas ; X1 , Y1 , X2 , Y2 , X3 , Y3 : integer ):
    self . RoundRect ( X1 , Y1 , X2 , Y2 , X3 , Y3 )
procedure TCanvasEllipse ( Self : TCanvas ; X1 , Y1 , X2 , Y2 : Integer ):
    self . Ellipse ( X1 , Y1 , X2 , Y2 )
procedure TCanvasFillRect ( Self : TCanvas ; const Rect : TRect ):
    self . FillRect ( rect )
procedure TCanvasFloodFill ( Self : TCanvas ; X , Y : Integer ; Color : TColor ; FillStyle : TFillStyle ):
    self . FloodFill ( x , y , color , fillstyle )
{$ENDIF}

procedure RIRegisterTCanvas ( cl : TPSRuntimeClassImporter ):
    // requires TPersistent
    with Cl . Add ( TCanvas ) do:
        {$IFDEF FPC}
        RegisterMethod ( @ TCanvasArc , 'Arc' )
        RegisterMethod ( @ TCanvasChord , 'Chord' )
        RegisterMethod ( @ TCanvasRectangle , 'Rectangle' )
        RegisterMethod ( @ TCanvasRoundRect , 'RoundRect' )
        RegisterMethod ( @ TCanvasEllipse , 'Ellipse' )
        RegisterMethod ( @ TCanvasFillRect , 'FillRect' )
        RegisterMethod ( @ TCanvasFloodFill , 'FloodFill' )
        {$ELSE}
        RegisterMethod ( @ TCanvas {$IFNDEF FPC} . {$ENDIF} Arc , 'Arc' )
        RegisterMethod ( @ TCanvas {$IFNDEF FPC} . {$ENDIF} Chord , 'Chord' )
        RegisterMethod ( @ TCanvas {$IFNDEF FPC} . {$ENDIF} Rectangle , 'Rectangle' )
        RegisterMethod ( @ TCanvas {$IFNDEF FPC} . {$ENDIF} RoundRect , 'RoundRect' )
        RegisterMethod ( @ TCanvas {$IFNDEF FPC} . {$ENDIF} Ellipse , 'Ellipse' )
        RegisterMethod ( @ TCanvas {$IFNDEF FPC} . {$ENDIF} FillRect , 'FillRect' )
        {$IFNDEF CLX}
        RegisterMethod ( @ TCanvas {$IFNDEF FPC} . {$ENDIF} FloodFill , 'FloodFill' )
        {$ENDIF}
        {$ENDIF}
        RegisterMethod ( @ TCanvas . Draw , 'Draw' )

        RegisterMethod ( @ TCanvas . Lineto , 'LineTo' )
        RegisterMethod ( @ TCanvas . Moveto , 'MoveTo' )
        RegisterMethod ( @ TCanvas . Pie , 'Pie' )
        RegisterMethod ( @ TCanvas . Refresh , 'Refresh' )
        RegisterMethod ( @ TCanvas . TextHeight , 'TextHeight' )
        RegisterMethod ( @ TCanvas . TextOut , 'TextOut' )
        RegisterMethod ( @ TCanvas . TextWidth , 'TextWidth' )
        {$IFNDEF CLX}
        RegisterPropertyHelper ( @ TCanvasHandleR , @ TCanvasHandleW , 'Handle' )
        {$ENDIF}
        RegisterPropertyHelper ( @ TCanvasPixelsR , @ TCanvasPixelsW , 'Pixels' )

procedure TGRAPHICSOBJECTONCHANGE_W ( Self : TGraphicsObject ; T : TNotifyEvent ):
    Self . OnChange := t
procedure TGRAPHICSOBJECTONCHANGE_R ( Self : TGraphicsObject ; var T : TNotifyEvent ):
    T := Self . OnChange

procedure RIRegisterTGRAPHICSOBJECT ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TGRAPHICSOBJECT ) do:
        RegisterPropertyHelper ( @ TGRAPHICSOBJECTONCHANGE_R , @ TGRAPHICSOBJECTONCHANGE_W , 'OnChange' )

procedure RIRegisterTPEN ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TPEN ) do:
        RegisterConstructor ( @ TPEN . CREATE , 'Create' )

procedure RIRegisterTBRUSH ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TBRUSH ) do:
        RegisterConstructor ( @ TBRUSH . CREATE , 'Create' )

procedure TGraphicOnChange_W ( Self : TGraphic ; const T : TNotifyEvent ):
    Self . OnChange := T
procedure TGraphicOnChange_R ( Self : TGraphic ; var T : TNotifyEvent ):
    T := Self . OnChange
procedure TGraphicWidth_W ( Self : TGraphic ; const T : Integer ):
    Self . Width := T
procedure TGraphicWidth_R ( Self : TGraphic ; var T : Integer ):
    T := Self . Width
procedure TGraphicModified_W ( Self : TGraphic ; const T : Boolean ):
    Self . Modified := T
procedure TGraphicModified_R ( Self : TGraphic ; var T : Boolean ):
    T := Self . Modified
procedure TGraphicHeight_W ( Self : TGraphic ; const T : Integer ):
    Self . Height := T
procedure TGraphicHeight_R ( Self : TGraphic ; var T : Integer ):
    T := Self . Height
procedure TGraphicEmpty_R ( Self : TGraphic ; var T : Boolean ):
    T := Self . Empty

procedure RIRegisterTGraphic ( CL : TPSRuntimeClassImporter ):
    with CL . Add ( TGraphic ) do:
        RegisterVirtualConstructor ( @ TGraphic . Create , 'Create' )
        RegisterVirtualMethod ( @ TGraphic . LoadFromFile , 'LoadFromFile' )
        RegisterVirtualMethod ( @ TGraphic . SaveToFile , 'SaveToFile' )
        RegisterPropertyHelper ( @ TGraphicEmpty_R , nil , 'Empty' )
        RegisterPropertyHelper ( @ TGraphicHeight_R , @ TGraphicHeight_W , 'Height' )
        RegisterPropertyHelper ( @ TGraphicWidth_R , @ TGraphicWidth_W , 'Width' )
        RegisterPropertyHelper ( @ TGraphicOnChange_R , @ TGraphicOnChange_W , 'OnChange' )

        {$IFNDEF PS_MINIVCL}
        RegisterPropertyHelper ( @ TGraphicModified_R , @ TGraphicModified_W , 'Modified' )
        {$ENDIF}

procedure TBitmapTransparentColor_R ( Self : TBitmap ; var T : TColor ):
    T := Self . TransparentColor
{$IFNDEF CLX}
{$IFNDEF FPC}
procedure TBitmapIgnorePalette_W ( Self : TBitmap ; const T : Boolean ):
    Self . IgnorePalette := T
procedure TBitmapIgnorePalette_R ( Self : TBitmap ; var T : Boolean ):
    T := Self . IgnorePalette
{$ENDIF}
procedure TBitmapPalette_W ( Self : TBitmap ; const T : HPALETTE ):
    Self . Palette := T
procedure TBitmapPalette_R ( Self : TBitmap ; var T : HPALETTE ):
    T := Self . Palette
{$ENDIF}
procedure TBitmapMonochrome_W ( Self : TBitmap ; const T : Boolean ):
    Self . Monochrome := T
procedure TBitmapMonochrome_R ( Self : TBitmap ; var T : Boolean ):
    T := Self . Monochrome
{$IFNDEF CLX}
procedure TBitmapHandle_W ( Self : TBitmap ; const T : HBITMAP ):
    Self . Handle := T
procedure TBitmapHandle_R ( Self : TBitmap ; var T : HBITMAP ):
    T := Self . Handle
{$ENDIF}
procedure TBitmapCanvas_R ( Self : TBitmap ; var T : TCanvas ):
    T := Self . Canvas

procedure RIRegisterTBitmap ( CL : TPSRuntimeClassImporter ; Streams : Boolean ):
    with CL . Add ( TBitmap ) do:
        if Streams then:
            RegisterMethod ( @ TBitmap . LoadFromStream , 'LoadFromStream' )
            RegisterMethod ( @ TBitmap . SaveToStream , 'SaveToStream' )
        RegisterPropertyHelper ( @ TBitmapCanvas_R , nil , 'Canvas' )
        {$IFNDEF CLX}
        RegisterPropertyHelper ( @ TBitmapHandle_R , @ TBitmapHandle_W , 'Handle' )
        {$ENDIF}

        {$IFNDEF PS_MINIVCL}
        {$IFNDEF FPC}
        RegisterMethod ( @ TBitmap . Dormant , 'Dormant' )
        {$ENDIF}
        RegisterMethod ( @ TBitmap . FreeImage , 'FreeImage' )
        {$IFNDEF CLX}
        RegisterMethod ( @ TBitmap . LoadFromClipboardFormat , 'LoadFromClipboardFormat' )
        {$ENDIF}
        RegisterMethod ( @ TBitmap . LoadFromResourceName , 'LoadFromResourceName' )
        RegisterMethod ( @ TBitmap . LoadFromResourceID , 'LoadFromResourceID' )
        {$IFNDEF CLX}
        RegisterMethod ( @ TBitmap . ReleaseHandle , 'ReleaseHandle' )
        RegisterMethod ( @ TBitmap . ReleasePalette , 'ReleasePalette' )
        RegisterMethod ( @ TBitmap . SaveToClipboardFormat , 'SaveToClipboardFormat' )
        RegisterPropertyHelper ( @ TBitmapMonochrome_R , @ TBitmapMonochrome_W , 'Monochrome' )
        RegisterPropertyHelper ( @ TBitmapPalette_R , @ TBitmapPalette_W , 'Palette' )
        {$IFNDEF FPC}
        RegisterPropertyHelper ( @ TBitmapIgnorePalette_R , @ TBitmapIgnorePalette_W , 'IgnorePalette' )
        {$ENDIF}
        {$ENDIF}
        RegisterPropertyHelper ( @ TBitmapTransparentColor_R , nil , 'TransparentColor' )
        {$ENDIF}

procedure TPictureBitmap_W ( Self : TPicture ; const T : TBitmap ):
    Self . Bitmap := T
procedure TPictureBitmap_R ( Self : TPicture ; var T : TBitmap ):
    T := Self . Bitmap
procedure RIRegisterTPicture ( CL : TPSRuntimeClassImporter ):
    with CL . Add ( TPicture ) do:
        registerPropertyHelper ( @ TPictureBitmap_R , @ TPictureBitmap_W , 'Bitmap' )

procedure RIRegister_Graphics ( Cl : TPSRuntimeClassImporter ; Streams : Boolean ):
    RIRegisterTGRAPHICSOBJECT ( cl )
    RIRegisterTFont ( Cl )
    RIRegisterTCanvas ( cl )
    RIRegisterTPEN ( cl )
    RIRegisterTBRUSH ( cl )
    RIRegisterTGraphic ( CL )
    RIRegisterTBitmap ( CL , Streams )
    RIRegisterTPicture ( CL )

// PS_MINIVCL changes by Martijn Laan (mlaan at wintax _dot_ nl)

end.
