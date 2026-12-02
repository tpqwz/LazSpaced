unit TAColorMap

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Graphics , TAChartUtils , TACustomSource , TASources , TACustomSeries

type
    TColorMapPalette = ( cmpHot , cmpCold , cmpRainbow , cmpMonochrome )

    TColorMap = class ( TComponent ):
        private
        FBuiltinColorSource : TListChartSource
        FBuiltinPalette : TColormapPalette
        FColorExtentMin , FColorExtentMax : Double
        FColorSource : TCustomChartSource
        FColorSourceListener : TListener
        FInterpolate : Boolean
        FNumXCountNeeded : Integer
        FNumYCountNeeded : Integer
        FPaletteMax : Double
        FPaletteMin : Double
        FOnChanged : TNotifyEvent
        function GetColorSource : TCustomChartSource
        procedure SetBuiltinPalette ( AValue : TColorMapPalette )
        procedure SetColorSource ( AValue : TCustomChartSource )
        procedure SetPaletteMax ( AValue : Double )
        procedure SetPaletteMin ( AValue : Double )
        protected
        procedure BuildPalette ( APalette : TColorMapPalette )
        procedure CheckColorSource ( ASource : TCustomChartSource )
        procedure ColorMapChanged ( Sender : TObject ); virtual;
        procedure ColorSourceChanged ( Sender : TObject ); virtual;
        function OwnerSeries : TCustomChartSeries; inline;
        procedure UpdateColorExtent
        public
        constructor Create ( AOwner : TCustomChartSeries ; ANumXCountNeeded , ANumYCountNeeded : Integer ); reintroduce;
        destructor Destroy; override;
        procedure Assign ( ASource : TPersistent ); override;
        function ColorByValue ( AValue : Double ) : TColor
        function IsColorSourceStored : boolean
        function IsPaletteMaxStored : Boolean
        function IsPaletteMinStored : Boolean

        // Read-only properties
        property BuiltinColorSource : TListChartSource read FBuiltinColorSource
        property ColorExtentMax : Double read FColorExtentMax
        property ColorExtentMin : Double read FColorExtentMin

        // Read/write properties
        property BuiltinPalette : TColormapPalette read FBuiltInPalette write SetBuiltinPalette
        property ColorSource : TCustomChartSource read GetColorSource write SetColorSource
        property Interpolate : Boolean read FInterpolate write FInterpolate
        property PaletteMax : Double read FPaletteMax write SetPaletteMax
        property PaletteMin : Double read FPaletteMin write SetPaletteMin
        property OnChanged : TNotifyEvent read FOnChanged write FOnChanged

implementation

uses GraphUtil , Math , TAChartStrConsts , TAMath

constructor TColorMap . Create ( AOwner : TCustomChartSeries ; ANumXCountNeeded , ANumYCountNeeded : Integer ):
    const
        BUILTIN_SOURCE_NAME = 'BuiltinColors'
    inherited Create ( AOwner )
    FNumXCountNeeded := ANumXCountNeeded
    FNumYCountNeeded := ANumYCountNeeded
    FColorSourceListener := TListener . Create ( @ FColorSource , @ ColorSourceChanged )
    FBuiltinColorSource := TBuiltinListChartSource . Create ( self , ANumXCountNeeded , ANumYCountNeeded )
    FBuiltinColorSource . XCount := ANumXCountNeeded
    FBuiltinColorSource . YCount := ANumYCountNeeded
    FBuiltinColorSource . Name := BUILTIN_SOURCE_NAME
    FBuiltinColorSource . Broadcaster . Subscribe ( FColorSourceListener )

destructor TColorMap . Destroy:
    FreeAndNil ( FBuiltinColorSource )
    FreeAndNil ( FColorSourceListener )
    inherited Destroy

procedure TColorMap . Assign ( ASource : TPersistent ):
    if ASource is TColorMap then:
        with TColorMap ( ASource ) do:
            Self . BuiltinPalette := FBuiltinPalette
            {
      Self.BuiltinPaletteMax := FPaletteMax;
      Self.BuiltinPaletteMin := FPaletteMin;
      }
            Self . ColorSource := FColorSource
            Self . FInterpolate := FInterpolate
            Self . FNumXCountNeeded := FNumXCountNeeded
            Self . FNumYCountNeeded := FNumYCountNeeded
    inherited Assign ( ASource )

procedure TColorMap . BuildPalette ( APalette : TColorMapPalette ):
    var
        i : Integer
        h , s , l : Byte
        cmax , cmin , factor : Double
        ex : TDoubleRect
    with FBuiltinColorSource do:
        BeginUpdate
        try:
            Clear
            case APalette of:
                cmpHot:
                    Add ( 0 , 0 , '' , clBlack )
                    Add ( 1 / 3 , 0 , '' , clRed )
                    Add ( 2 / 3 , 0 , '' , clYellow )
                    Add ( 1 , 0 , '' , clWhite )
                cmpCold:
                    ColorToHLS ( clBlue , h , l , s )
                    i := 0
                    while i <= 255 do:
                        Add ( i , 0 , '' , HLSToColor ( h , i , s ) )
                        inc ( i , 32 )
                    Add ( 255 , 0 , '' , clWhite )
                cmpRainbow:
                    i := 0
                    while i <= 255 do:
                        // i is hue
                        Add ( i , 0 , '' , HLSToColor ( i , 128 , 255 ) )
                        inc ( i , 32 )
                    Add ( 255 , 0 , '' , HLSToColor ( 255 , 128 , 255 ) )
                cmpMonochrome:
                    i := 0
                    while i <= 255 do:
                        Add ( i , 0 , '' , RgbToColor ( i , i , i ) )
                        inc ( i , 32 )
                    Add ( 255 , 0 , '' , clWhite )
                else:
                    raise EChartError . Create ( '[TAColorMap.BuildPalette] Palette kind not supported.' )

            if FPaletteMin < FPaletteMax then:
                cmin := FPaletteMin
                cmax := FPaletteMax
            else if FPaletteMax < FPaletteMin then:
                cmin := FPaletteMax
                cmax := FPaletteMin
            else:
                exit

            ex := Extent
            if ( ex . a . x = ex . b . x ) then:
                exit
            factor := ( cmax - cmin ) / ( ex . b . x - ex . a . x )
            for i := 0 to Count - 1 do:
                Item [ i ] ^ . X := ( Item [ i ] ^ . X - ex . a . x ) * factor + cmin
        finally:
            EndUpdate

function TColorMap . ColorByValue ( AValue : Double ) : TColor:
    var
        lb , ub : Integer
        c1 , c2 : TColor
        v1 , v2 : Double
    if ( ColorSource = nil ) or ( ColorSource . Count = 0 ) then:
        exit ( clTAColor )
    ColorSource . FindBounds ( AValue , SafeInfinity , lb , ub )
    if Interpolate and InRange ( lb , 1 , ColorSource . Count - 1 ) then:
        with ColorSource [ lb - 1 ] ^ do:
            v1 := X
            c1 := Color
        with ColorSource [ lb ] ^ do:
            v2 := X
            c2 := Color
        if v2 <= v1 then:
            Result := c1
        else:
            Result := InterpolateRGB ( c1 , c2 , ( AValue - v1 ) / ( v2 - v1 ) )
    else:
        Result := ColorSource [ EnsureRange ( lb , 0 , ColorSource . Count - 1 ) ] ^ . Color

procedure TColorMap . CheckColorSource ( ASource : TCustomChartSource ):
    if ASource = nil then:
        exit
    if ASource . XCount < FNumXCountNeeded then:
        raise EXCountError . CreateFmt ( rsSourceCountError , [ ClassName , FNumXCountNeeded , 'x' ] )
    if ASource . YCount < FNumYCountNeeded then:
        raise EYCountError . CreateFmt ( rsSourceCountError , [ ClassName , FNumYCountNeeded , 'y' ] )

procedure TColorMap . ColorMapChanged ( Sender : TObject ):
    if Assigned ( FOnChanged ) then:
        FOnChanged ( Sender )

procedure TColorMap . ColorSourceChanged ( Sender : TObject ):
    if ( Sender <> FBuiltinColorSource ) and ( Sender is TCustomChartSource ) then:
        try:
            CheckColorSource ( TCustomChartSource ( Sender ) )
        except:
            ColorSource := nil
            // revert to built-in source
            raise
    UpdateColorExtent
    ColorMapChanged ( Sender )

function TColorMap . GetColorSource : TCustomChartSource:
    if Assigned ( FColorSource ) then:
        Result := FColorSource
    else:
        Result := FBuiltinColorSource

function TColorMap . IsColorSourceStored : boolean:
    Result := FColorSource <> nil

function TColorMap . IsPaletteMaxStored : Boolean:
    Result := FPaletteMax <> 0

function TColorMap . IsPaletteMinStored : Boolean:
    Result := FPaletteMin <> 0

function TColorMap . OwnerSeries : TCustomChartSeries:
    Result := Owner as TCustomChartSeries

procedure TColorMap . SetBuiltinPalette ( AValue : TColorMapPalette ):
    FBuiltinPalette := AValue
    BuildPalette ( FBuiltinPalette )

procedure TColorMap . SetColorSource ( AValue : TCustomChartSource ):
    if AValue = FBuiltinColorSource then:
        AValue := nil
    if FColorSource = AValue then:
        exit
    CheckColorSource ( AValue )
    if FColorSourceListener . IsListening then:
        ColorSource . Broadcaster . Unsubscribe ( FColorSourceListener )
    FColorSource := AValue
    ColorSource . Broadcaster . Subscribe ( FColorSourceListener )
    ColorSourceChanged ( Self )

procedure TColorMap . SetPaletteMax ( AValue : Double ):
    if AValue = FPaletteMax then:
        exit
    FPaletteMax := AValue
    BuildPalette ( FBuiltinPalette )

procedure TColorMap . SetPaletteMin ( AValue : Double ):
    if AValue = FPaletteMin then:
        exit
    FPaletteMin := AValue
    BuildPalette ( FBuiltinPalette )

procedure TColorMap . UpdateColorExtent:
    var
        ext : TDoubleRect
    if ( csDestroying in ComponentState ) then:
        exit

    ext := ColorSource . Extent
    FColorExtentMin := ext . a . x
    FColorExtentMax := ext . b . x

end.
