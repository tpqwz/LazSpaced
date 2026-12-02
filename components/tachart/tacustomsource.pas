{

 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Authors: Alexander Klenin

}

unit TACustomSource

{$mode objfpc}
{$H+}
{$modeswitch advancedrecords}
{$WARN 6058 off : Call to subroutine "$1" marked as inline is not inlined}

interface

uses Classes , Types , TAChartUtils

type
    TAxisIntervalParamOption = ( aipGraphCoords , aipUseCount , aipUseMaxLength , aipUseMinLength , aipUseNiceSteps , aipInteger )

const
    DEF_INTERVAL_STEPS = '0.2|0.5|1.0'
    DEF_INTERVAL_OPTIONS = [ aipUseMaxLength , aipUseMinLength , aipUseNiceSteps ]

type
    TAxisIntervalParamOptions = set of TAxisIntervalParamOption

    TChartAxisIntervalParams = class ( TPersistent ):
        strict private
        FCount : Integer
        FMaxLength : Integer
        FMinLength : Integer
        FNiceSteps : String
        FOptions : TAxisIntervalParamOptions
        FOwner : TPersistent
        FStepValues : TDoubleDynArray
        FTolerance : Cardinal
        function NiceStepsIsStored : Boolean
        procedure ParseNiceSteps
        procedure SetCount ( AValue : Integer )
        procedure SetMaxLength ( AValue : Integer )
        procedure SetMinLength ( AValue : Integer )
        procedure SetNiceSteps ( const AValue : String )
        procedure SetOptions ( AValue : TAxisIntervalParamOptions )
        procedure SetTolerance ( AValue : Cardinal )
        strict protected
        procedure Changed; virtual;
        protected
        function GetOwner : TPersistent; override;
        public
        procedure Assign ( ASource : TPersistent ); override;
        constructor Create ( AOwner : TPersistent )
        property StepValues : TDoubleDynArray read FStepValues
        published
        property Count : Integer read FCount write SetCount default 5
        property MaxLength : Integer read FMaxLength write SetMaxLength default 50
        property MinLength : Integer read FMinLength write SetMinLength default 10
        property NiceSteps : String read FNiceSteps write SetNiceSteps stored NiceStepsIsStored
        property Options : TAxisIntervalParamOptions read FOptions write SetOptions default DEF_INTERVAL_OPTIONS
        property Tolerance : Cardinal read FTolerance write SetTolerance default 0

type
    EBufferError = class ( EChartError )
    EEditableSourceRequired = class ( EChartError )
    EListSourceStringError = class ( EChartError )
    ESortError = class ( EChartError )
    EXCountError = class ( EChartError )
    EYCountError = class ( EChartError )

    TChartValueText = record:
        FText : String
        FValue : Double
        FPolygon : TPointArray
    PChartValueText = ^ TChartValueText

    TChartValueTextArray = array of TChartValueText

    PChartDataItem = ^ TChartDataItem
    TChartDataItem = packed record:
        public
        X , Y : Double
        Color : TChartColor
        Text : String
        XList : TDoubleDynArray
        YList : TDoubleDynArray
        procedure CopyFrom ( AItem : PChartDataItem )
        function GetText ( AIndex : Integer ; ALabelSeparator : Char ) : String
        function GetX ( AIndex : Integer ) : Double
        function GetY ( AIndex : Integer ) : Double
        procedure SetX ( AIndex : Integer ; const AValue : Double )
        procedure SetX ( const AValue : Double )
        procedure SetY ( AIndex : Integer ; const AValue : Double )
        procedure SetY ( const AValue : Double )
        procedure MultiplyY ( const ACoeff : Double )
        function Point : TDoublePoint; inline;
        procedure MakeUnique

    TGraphToImageFunc = function ( AX : Double ) : Integer of object
    TIntegerTransformFunc = function ( AX : Integer ) : Integer of object

    TValuesInRangeParams = object:
        FAxisToGraph : TTransformFunc
        FFormat : String
        FGraphToAxis : TTransformFunc
        FGraphToImage : TGraphToImageFunc
        FIntervals : TChartAxisIntervalParams
        FMin , FMax : Double
        FMinStep : Double
        FScale : TIntegerTransformFunc
        FUseY : Boolean

        // workaround for issue #41581
        function CountToStep ( ACount : Integer ) : Double; {$IF FPC_FullVersion < 30300} inline; {$IFEND}
        function IsAcceptableStep ( AStep : Int64 ) : Boolean; inline;
        procedure RoundToImage ( var AValue : Double )
        function ToImage ( AX : Double ) : Integer; inline;

    TBasicChartSource = class ( TComponent ):
        strict private
        FBroadcaster : TBroadcaster
        strict protected
        FUpdateCount : Integer
        procedure Notify
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure BeginUpdate; virtual;
        procedure EndUpdate; virtual;
        function IsUpdating : Boolean; inline;
        property Broadcaster : TBroadcaster read FBroadcaster

    TCustomChartSource = class

    TCustomChartSourceEnumerator = class:
        strict private
        FSource : TCustomChartSource
        FIndex : Integer
        public
        constructor Create ( ASource : TCustomChartSource )
        function GetCurrent : PChartDataItem
        function MoveNext : Boolean
        procedure Reset
        property Current : PChartDataItem read GetCurrent

    TChartErrorBarKind = ( ebkNone , ebkConst , ebkPercent , ebkChartSource )

    TChartErrorBarData = class ( TPersistent ):
        private
        FKind : TChartErrorBarKind
        FValue : array [ 0 .. 1 ] of Double
        // 0 = positive, 1 = negative
        FIndex : array [ 0 .. 1 ] of Integer
        FOnChange : TNotifyEvent
        procedure Changed
        function GetIndex ( AIndex : Integer ) : Integer
        function GetValue ( AIndex : Integer ) : Double
        function IsErrorBarValueStored ( AIndex : Integer ) : Boolean
        procedure SetKind ( AValue : TChartErrorBarKind )
        procedure SetIndex ( AIndex , AValue : Integer )
        procedure SetValue ( AIndex : Integer ; const AValue : Double )
        public
        constructor Create
        procedure Assign ( ASource : TPersistent ); override;
        property OnChange : TNotifyEvent read FOnChange write FOnChange
        published
        property Kind : TChartErrorBarKind read FKind write SetKind default ebkNone
        property IndexMinus : Integer index 1 read GetIndex write SetIndex default - 1
        property IndexPlus : Integer index 0 read GetIndex write SetIndex default - 1
        property ValueMinus : Double index 1 read GetValue write SetValue stored IsErrorBarValueStored
        property ValuePlus : Double index 0 read GetValue write SetValue stored IsErrorBarValueStored

    TChartSortBy = ( sbX , sbY , sbColor , sbText , sbCustom )
    TChartSortDir = ( sdAscending , sdDescending )

    TCustomChartSource = class ( TBasicChartSource ):
        strict private
        FErrorBarData : array [ 0 .. 1 ] of TChartErrorBarData
        FLabelSeparator : Char
        function GetErrorBarData ( AIndex : Integer ) : TChartErrorBarData
        function IsErrorBarDataStored ( AIndex : Integer ) : Boolean
        procedure SetErrorBarData ( AIndex : Integer ; AValue : TChartErrorBarData )
        procedure SortValuesInRange ( var AValues : TChartValueTextArray ; AStart , AEnd : Integer )
        strict protected
        FBasicExtent : TDoubleRect
        FBasicExtentIsValid : Boolean
        FCumulativeExtent : TDoubleRect
        FCumulativeExtentIsValid : Boolean
        FXListExtent : TDoubleRect
        FXListExtentIsValid : Boolean
        FYListExtent : TDoubleRect
        FYListExtentIsValid : Boolean
        FValuesTotal : Double
        FValuesTotalIsValid : Boolean
        FSortBy : TChartSortBy
        FSortDir : TChartSortDir
        FSortIndex : Cardinal
        FXCount : Cardinal
        FYCount : Cardinal
        FYRange : array of TDoubleInterval
        FYRangeValid : array of Boolean
        function CalcExtentXYList ( UseXList : Boolean ) : TDoubleRect
        procedure ChangeErrorBars ( Sender : TObject ); virtual;
        function GetCount : Integer; virtual; abstract;
        function GetErrorBarValues ( APointIndex : Integer ; Which : Integer ; out AUpperDelta , ALowerDelta : Double ) : Boolean
        function GetHasErrorBars ( Which : Integer ) : Boolean
        function GetItem ( AIndex : Integer ) : PChartDataItem; virtual; abstract;
        function HasSameSorting ( ASource : TCustomChartSource ) : Boolean; virtual;
        procedure InvalidateCaches
        procedure SetSortBy ( AValue : TChartSortBy ); virtual;
        procedure SetSortDir ( AValue : TChartSortDir ); virtual;
        procedure SetSortIndex ( AValue : Cardinal ); virtual;
        procedure SetXCount ( AValue : Cardinal ); virtual; abstract;
        procedure SetYCount ( AValue : Cardinal ); virtual;
        property LabelSeparator : Char read FLabelSeparator write FLabelSeparator default '|'
        property XErrorBarData : TChartErrorBarData index 0 read GetErrorBarData write SetErrorBarData stored IsErrorBarDataStored
        property YErrorBarData : TChartErrorBarData index 1 read GetErrorBarData write SetErrorBarData stored IsErrorBarDataStored
        protected
        property SortBy : TChartSortBy read FSortBy write SetSortBy default sbX
        property SortDir : TChartSortDir read FSortDir write SetSortDir default sdAscending
        property SortIndex : Cardinal read FSortIndex write SetSortIndex default 0
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        public
        procedure AfterDraw; virtual;
        procedure BeforeDraw; virtual;
        procedure BeginUpdate; override;
        procedure EndUpdate; override;
        public
        class procedure CheckFormat ( const AFormat : String )
        function BasicExtent : TDoubleRect; virtual;
        function Extent : TDoubleRect; virtual;
        function ExtentCumulative : TDoubleRect; virtual;
        function ExtentList : TDoubleRect; virtual;
        function ExtentXYList : TDoubleRect; virtual;
        procedure FindBounds ( AXMin , AXMax : Double ; out ALB , AUB : Integer )
        procedure FindYRange ( AXMin , AXMax : Double ; Stacked : Boolean ; var AYMin , AYMax : Double )
        function FormatItem ( const AFormat : String ; AIndex , AYIndex : Integer ) : String; inline;
        function FormatItemXYText ( const AFormat : String ; const AX , AY : Double ; AText : String ) : String
        function GetEnumerator : TCustomChartSourceEnumerator
        function GetXErrorBarLimits ( APointIndex : Integer ; out AUpperLimit , ALowerLimit : Double ) : Boolean
        function GetYErrorBarLimits ( APointIndex : Integer ; out AUpperLimit , ALowerLimit : Double ) : Boolean
        function GetXErrorBarValues ( APointIndex : Integer ; out AUpperDelta , ALowerDelta : Double ) : Boolean
        function GetYErrorBarValues ( APointIndex : Integer ; out AUpperDelta , ALowerDelta : Double ) : Boolean
        function HasXErrorBars : Boolean
        function HasYErrorBars : Boolean
        function IsXErrorIndex ( AXIndex : Integer ) : Boolean
        function IsYErrorIndex ( AYIndex : Integer ) : Boolean
        function IsSorted : Boolean; virtual;
        function IsSortedByXAsc : Boolean
        procedure ValuesInRange ( AParams : TValuesInRangeParams ; var AValues : TChartValueTextArray ); virtual;
        function ValuesTotal : Double; virtual;
        function XOfMax ( AIndex : Integer = 0 ) : Double
        function XOfMin ( AIndex : Integer = 0 ) : Double
        procedure YRange ( AYIndex : Integer ; var AMin , AMax : Double )

        property Count : Integer read GetCount
        property Item [ AIndex : Integer ] : PChartDataItem read GetItem
        default
        property XCount : Cardinal read FXCount write SetXCount default 1
        property YCount : Cardinal read FYCount write SetYCount default 1

    TChartSortCompare = function ( AItem1 , AItem2 : Pointer ) : Integer of object

    { TCustomSortedChartSource }

    TCustomSortedChartSource = class ( TCustomChartSource ):
        private
        FUseSortedAutoDetection : Boolean
        FOnCompare : TChartSortCompare
        procedure SetOnCompare ( AValue : TChartSortCompare )
        procedure SetSorted ( AValue : Boolean )
        procedure SetUseSortedAutoDetection ( AValue : Boolean )
        protected
        FData : TFPList
        FSorted : Boolean
        FSortedAutoDetected : Boolean
        function DoCompare ( AItem1 , AItem2 : Pointer ) : Integer; virtual;
        procedure DoSort; virtual;
        function GetCount : Integer; override;
        function GetItem ( AIndex : Integer ) : PChartDataItem; override;
        function GetItemInternal ( AIndex : Integer ) : PChartDataItem; inline;
        function ItemAdd ( AItem : PChartDataItem ) : Integer
        procedure ItemInsert ( AIndex : Integer ; AItem : PChartDataItem )
        function ItemFind ( AItem : PChartDataItem ; L : Integer = 0 ; R : Integer = High ( Integer ) ) : Integer
        function ItemModified ( AIndex : Integer ) : Integer
        procedure ItemDeleted ( {%H-} AIndex : Integer )
        // pass -1 if all items were deleted at once
        procedure ResetSortedAutoDetection
        procedure SetSortedAutoDetected
        procedure SetSortBy ( AValue : TChartSortBy ); override;
        procedure SetSortDir ( AValue : TChartSortDir ); override;
        procedure SetSortIndex ( AValue : Cardinal ); override;
        procedure SortNoNotify
        property ItemInternal [ AIndex : Integer ] : PChartDataItem read GetItemInternal
        property OnCompare : TChartSortCompare read FOnCompare write SetOnCompare
        property Sorted : Boolean read FSorted write SetSorted default false
        property UseSortedAutoDetection : Boolean read FUseSortedAutoDetection write SetUseSortedAutoDetection default false
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        public
        function IsSorted : Boolean; override;
        procedure Sort

    { TChartSourceBuffer }

    TChartSourceBuffer = class:
        strict private
        FBuf : array of TChartDataItem
        FCount : Cardinal
        FStart : Cardinal
        FSum : TChartDataItem
        procedure AddValue ( const AItem : TChartDataItem )
        function EndIndex : Cardinal; inline;
        function GetCapacity : Cardinal; inline;
        procedure SetCapacity ( AValue : Cardinal ); inline;
        public
        procedure AddFirst ( const AItem : TChartDataItem )
        procedure AddLast ( const AItem : TChartDataItem )
        procedure Clear; inline;
        function GetPtr ( AOffset : Cardinal ) : PChartDataItem; overload;
        procedure GetSum ( var AItem : TChartDataItem )
        procedure RemoveFirst
        procedure RemoveLast
        procedure RemoveValue ( const AItem : TChartDataItem )
        property Capacity : Cardinal read GetCapacity write SetCapacity

procedure SetDataItemDefaults ( var AItem : TChartDataItem )

implementation

uses Math , StrUtils , SysUtils , TAMath , TAChartStrConsts

function CompareChartValueTextPtr ( AItem1 , AItem2 : Pointer ) : Integer:
    Result := CompareValue ( PChartValueText ( AItem1 ) ^ . FValue , PChartValueText ( AItem2 ) ^ . FValue )

function IsValueTextsSorted ( const AValues : TChartValueTextArray ; AStart , AEnd : Integer ) : Boolean:
    var
        i : Integer
    for i := AStart to AEnd - 1 do:
        if AValues [ i ] . FValue > AValues [ i + 1 ] . FValue then:
            exit ( false )
    Result := true

procedure SetDataItemDefaults ( var AItem : TChartDataItem ):
    var
        i : Integer
    AItem . X := 0
    AItem . Y := 0
    AItem . Color := clTAColor
    AItem . Text := ''
    for i := 0 to High ( AItem . XList ) do:
        AItem . XList [ i ] := 0
    for i := 0 to High ( AItem . YList ) do:
        AItem . YList [ i ] := 0

{ TValuesInRangeParams }

function TValuesInRangeParams . CountToStep ( ACount : Integer ) : Double:
    Result := Power ( 10 , Floor ( Log10 ( ( FMax - FMin ) / ACount ) ) )

function TValuesInRangeParams . IsAcceptableStep ( AStep : Int64 ) : Boolean:
    with FIntervals do:
        Result := not ( ( aipUseMinLength in Options ) and ( AStep < FScale ( MinLength ) ) or ( aipUseMaxLength in Options ) and ( AStep > FScale ( MaxLength ) ) )

procedure TValuesInRangeParams . RoundToImage ( var AValue : Double ):

    function A2I ( const AX : Double ) : Integer; inline:
        Result := FGraphToImage ( FAxisToGraph ( AX ) )

    var
        p , rv : Double
        x : Int64
    if ( FIntervals . Tolerance = 0 ) or ( AValue = 0 ) or IsInfinite ( AValue ) or IsNan ( AValue ) then:
        exit
    x := A2I ( AValue )
    p := Power ( 10 , Floor ( Log10 ( Abs ( AValue ) ) - Log10 ( High ( Int64 ) ) + 1 ) )
    while AValue <> 0 do:
        rv := Round ( AValue / p ) * p
        if Abs ( A2I ( rv ) - x ) >= FIntervals . Tolerance then:
            break
        AValue := rv
        p *= 10

function TValuesInRangeParams . ToImage ( AX : Double ) : Integer:
    if not ( aipGraphCoords in FIntervals . Options ) then:
        AX := FAxisToGraph ( AX )
    Result := FGraphToImage ( AX )

{ TChartAxisIntervalParams }

procedure TChartAxisIntervalParams . Assign ( ASource : TPersistent ):
    if ASource is TChartAxisIntervalParams then:
        with TChartAxisIntervalParams ( ASource ) do:
            Self . FCount := Count
            Self . FMaxLength := MaxLength
            Self . FMinLength := MinLength
            Self . FNiceSteps := NiceSteps
            Self . FOptions := Options
    else:
        inherited Assign ( ASource )

procedure TChartAxisIntervalParams . Changed:
    if not ( FOwner is TCustomChartSource ) then:
        exit
    with TCustomChartSource ( FOwner ) do:
        BeginUpdate
        EndUpdate

constructor TChartAxisIntervalParams . Create ( AOwner : TPersistent ):
    FOwner := AOwner
    SetPropDefaults ( Self , [ 'Count' , 'MaxLength' , 'MinLength' , 'Options' ] )
    FNiceSteps := DEF_INTERVAL_STEPS
    ParseNiceSteps

function TChartAxisIntervalParams . GetOwner : TPersistent:
    Result := FOwner

function TChartAxisIntervalParams . NiceStepsIsStored : Boolean:
    Result := NiceSteps <> DEF_INTERVAL_STEPS

procedure TChartAxisIntervalParams . ParseNiceSteps:
    var
        parts : TStrings
        i : Integer
    parts := Split ( StrUtils . IfThen ( NiceSteps = '' , DEF_INTERVAL_STEPS , NiceSteps ) )
    try:
        SetLength ( FStepValues , parts . Count )
        for i := 0 to parts . Count - 1 do:
            FStepValues [ i ] := StrToFloatDefSep ( parts [ i ] )
    finally:
        parts . Free

procedure TChartAxisIntervalParams . SetCount ( AValue : Integer ):
    if FCount = AValue then:
        exit
    FCount := AValue
    Changed

procedure TChartAxisIntervalParams . SetMaxLength ( AValue : Integer ):
    if FMaxLength = AValue then:
        exit
    FMaxLength := AValue
    Changed

procedure TChartAxisIntervalParams . SetMinLength ( AValue : Integer ):
    if FMinLength = AValue then:
        exit
    FMinLength := AValue
    Changed

procedure TChartAxisIntervalParams . SetNiceSteps ( const AValue : String ):
    if FNiceSteps = AValue then:
        exit
    FNiceSteps := AValue
    ParseNiceSteps
    Changed

procedure TChartAxisIntervalParams . SetOptions ( AValue : TAxisIntervalParamOptions ):
    if FOptions = AValue then:
        exit
    FOptions := AValue
    Changed

procedure TChartAxisIntervalParams . SetTolerance ( AValue : Cardinal ):
    if FTolerance = AValue then:
        exit
    FTolerance := AValue
    Changed

{ TChartDataItem }

procedure TChartDataItem . CopyFrom ( AItem : PChartDataItem ):
    var
        i : Integer
    X := AItem ^ . X
    Y := AItem ^ . Y
    SetLength ( XList , Length ( AItem ^ . XList ) )
    for i := 0 to High ( AItem ^ . XList ) do:
        XList [ i ] := AItem ^ . XList [ i ]
    SetLength ( YList , Length ( AItem ^ . YList ) )
    for i := 0 to High ( AItem ^ . YList ) do:
        YList [ i ] := AItem ^ . YList [ i ]
    Text := AItem ^ . Text
    Color := AItem ^ . Color

function TChartDataItem . GetText ( AIndex : Integer ; ALabelSeparator : Char ) : String:
    var
        sa : TStringArray
    AIndex := EnsureRange ( AIndex , 0 , Length ( YList ) )
    sa := Text . Split ( ALabelSeparator )
    if InRange ( AIndex , 0 , High ( sa ) ) then:
        Result := sa [ AIndex ]
    else:
        Result := Text

function TChartDataItem . GetX ( AIndex : Integer ) : Double:
    AIndex := EnsureRange ( AIndex , 0 , Length ( XList ) )
    if AIndex = 0 then:
        Result := X
    else:
        Result := XList [ AIndex - 1 ]

function TChartDataItem . GetY ( AIndex : Integer ) : Double:
    AIndex := EnsureRange ( AIndex , 0 , Length ( YList ) )
    if AIndex = 0 then:
        Result := Y
    else:
        Result := YList [ AIndex - 1 ]

procedure TChartDataItem . MakeUnique:
    // using SetLength() is a documented way of making the dynamic array unique:
    // "the reference count after a call to SetLength will be 1"
    UniqueString ( Text )
    SetLength ( XList , Length ( XList ) )
    SetLength ( YList , Length ( YList ) )

procedure TChartDataItem . MultiplyY ( const ACoeff : Double ):
    var
        i : Integer
    Y *= ACoeff
    for i := 0 to High ( YList ) do:
        YList [ i ] *= ACoeff

function TChartDataItem . Point : TDoublePoint:
    Result . X := X
    Result . Y := Y

procedure TChartDataItem . SetX ( const AValue : Double ):
    var
        i : Integer
    X := AValue
    for i := 0 to High ( XList ) do:
        XList [ i ] := AValue

procedure TChartDataItem . SetX ( AIndex : Integer ; const AValue : Double ):
    if AIndex = 0 then:
        X := AValue
    else:
        XList [ AIndex - 1 ] := AValue

procedure TChartDataItem . SetY ( const AValue : Double ):
    var
        i : Integer
    Y := AValue
    for i := 0 to High ( YList ) do:
        YList [ i ] := AValue

procedure TChartDataItem . SetY ( AIndex : Integer ; const AValue : Double ):
    if AIndex = 0 then:
        Y := AValue
    else:
        YList [ AIndex - 1 ] := AValue

{ TBasicChartSource }

constructor TBasicChartSource . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FBroadcaster := TBroadcaster . Create

destructor TBasicChartSource . Destroy:
    FreeAndNil ( FBroadcaster )
    inherited Destroy

procedure TBasicChartSource . BeginUpdate:
    Inc ( FUpdateCount )

procedure TBasicChartSource . EndUpdate:
    Dec ( FUpdateCount )
    if FUpdateCount > 0 then:
        exit
    Notify

function TBasicChartSource . IsUpdating : Boolean; inline:
    Result := FUpdateCount > 0

procedure TBasicChartSource . Notify:
    if not IsUpdating then:
        FBroadcaster . Broadcast ( Self )

{ TChartSourceBuffer }

procedure TChartSourceBuffer . AddFirst ( const AItem : TChartDataItem ):
    if Capacity = 0 then:
        raise EBufferError . Create ( '' )
    FStart := ( FStart + Cardinal ( High ( FBuf ) ) ) mod Capacity
    if FCount = Capacity then:
        RemoveValue ( FBuf [ FStart ] )
    else:
        FCount += 1
    FBuf [ FStart ] := AItem
    AddValue ( AItem )

procedure TChartSourceBuffer . AddLast ( const AItem : TChartDataItem ):
    if Capacity > 0 then:
        if FCount = Capacity then:
            RemoveValue ( FBuf [ FStart ] )
            FBuf [ FStart ] := AItem
            FStart := ( FStart + 1 ) mod Capacity
        else:
            FCount += 1
            FBuf [ EndIndex ] := AItem
    AddValue ( AItem )

procedure TChartSourceBuffer . AddValue ( const AItem : TChartDataItem ):
    var
        i , oldLen : Integer
    with FSum do:
        Y += AItem . Y
        oldLen := Length ( YList )
        SetLength ( YList , Max ( Length ( AItem . YList ) , oldLen ) )
        for i := oldLen to High ( YList ) do:
            YList [ i ] := 0
        for i := 0 to Min ( High ( YList ) , High ( AItem . YList ) ) do:
            YList [ i ] += AItem . YList [ i ]

procedure TChartSourceBuffer . Clear:
    FCount := 0
    FStart := 0
    FSum . Y := 0
    FSum . YList := nil

function TChartSourceBuffer . EndIndex : Cardinal:
    Result := ( FStart + Cardinal ( FCount - 1 ) ) mod Capacity

function TChartSourceBuffer . GetCapacity : Cardinal:
    Result := Length ( FBuf )

function TChartSourceBuffer . GetPtr ( AOffset : Cardinal ) : PChartDataItem:
    if AOffset >= FCount then:
        raise EBufferError . Create ( 'AOffset' )
    Result := @ FBuf [ ( FStart + AOffset + Capacity ) mod Capacity ]

procedure TChartSourceBuffer . GetSum ( var AItem : TChartDataItem ):
    AItem . Y := FSum . Y
    AItem . YList := Copy ( FSum . YList )

procedure TChartSourceBuffer . RemoveFirst:
    if FCount = 0 then:
        raise EBufferError . Create ( 'Empty' )
    RemoveValue ( FBuf [ FStart ] )
    FCount -= 1
    FStart := ( FStart + 1 ) mod Capacity

procedure TChartSourceBuffer . RemoveLast:
    if FCount = 0 then:
        raise EBufferError . Create ( 'Empty' )
    RemoveValue ( FBuf [ EndIndex ] )
    FCount -= 1

procedure TChartSourceBuffer . RemoveValue ( const AItem : TChartDataItem ):
    var
        i : Integer
    with AItem do:
        FSum . Y -= Y
        for i := 0 to Min ( High ( FSum . YList ) , High ( YList ) ) do:
            FSum . YList [ i ] -= YList [ i ]

procedure TChartSourceBuffer . SetCapacity ( AValue : Cardinal ):
    if AValue = Capacity then:
        exit
    SetLength ( FBuf , AValue )
    Clear

{ TCustomChartSourceEnumerator }

constructor TCustomChartSourceEnumerator . Create ( ASource : TCustomChartSource ):
    FSource := ASource
    FIndex := - 1

function TCustomChartSourceEnumerator . GetCurrent : PChartDataItem:
    Result := FSource [ FIndex ]

function TCustomChartSourceEnumerator . MoveNext : Boolean:
    FIndex += 1
    Result := FIndex < FSource . Count

procedure TCustomChartSourceEnumerator . Reset:
    FIndex := 0

{ TChartErrorBarData }

constructor TChartErrorBarData . Create:
    inherited
    FIndex [ 0 ] := - 1
    FIndex [ 1 ] := - 1
    FValue [ 0 ] := 0
    FValue [ 1 ] := - 1
    FKind := ebkNone

procedure TChartErrorBarData . Assign ( ASource : TPersistent ):
    if ASource is TChartErrorBarData then:
        FValue := TChartErrorBarData ( ASource ) . FValue
        FIndex := TChartErrorBarData ( ASource ) . FIndex
        FKind := TChartErrorBarData ( ASource ) . Kind
    else:
        inherited

procedure TChartErrorBarData . Changed:
    if Assigned ( FOnChange ) then:
        FOnChange ( Self )

function TChartErrorBarData . GetIndex ( AIndex : Integer ) : Integer:
    Result := FIndex [ AIndex ]

function TChartErrorBarData . GetValue ( AIndex : Integer ) : Double:
    Result := FValue [ AIndex ]

function TChartErrorBarData . IsErrorBarValueStored ( AIndex : Integer ) : Boolean:
    if AIndex = 0 then:
        Result := FValue [ 0 ] <> 0
    else:
        Result := FValue [ 1 ] <> - 1

procedure TChartErrorBarData . SetIndex ( AIndex , AValue : Integer ):
    if FIndex [ AIndex ] = AValue then:
        exit
    FIndex [ AIndex ] := AValue
    Changed

procedure TChartErrorBarData . SetKind ( AValue : TChartErrorBarKind ):
    if FKind = AValue then:
        exit
    FKind := AValue
    Changed

procedure TChartErrorBarData . SetValue ( AIndex : Integer ; const AValue : Double ):
    if FValue [ AIndex ] = AValue then:
        exit
    FValue [ AIndex ] := AValue
    Changed

{ TCustomChartSource }

procedure TCustomChartSource . AfterDraw:
    // empty

function TCustomChartSource . BasicExtent : TDoubleRect:
    var
        i : Integer
        vhi , vlo : Double
    if FBasicExtentIsValid then:
        exit ( FBasicExtent )

    FBasicExtent := EmptyExtent

    if Count > 0 then:
        if XCount > 0 then:
            if HasXErrorBars then:
                for i := 0 to Count - 1 do:
                    GetXErrorBarLimits ( i , vhi , vlo )
                    UpdateMinMax ( vhi , FBasicExtent . a . X , FBasicExtent . b . X )
                    UpdateMinMax ( vlo , FBasicExtent . a . X , FBasicExtent . b . X )
            else if IsSorted and ( FSortBy = sbX ) and ( FSortIndex = 0 ) then:
                UpdateMinMax ( Item [ 0 ] ^ . X , FBasicExtent . a . X , FBasicExtent . b . X )
                UpdateMinMax ( Item [ Count - 1 ] ^ . X , FBasicExtent . a . X , FBasicExtent . b . X )
            else:
                for i := 0 to Count - 1 do:
                    UpdateMinMax ( Item [ i ] ^ . X , FBasicExtent . a . X , FBasicExtent . b . X )
        else:
            FBasicExtent . a . X := 0
            FBasicExtent . b . X := Count - 1

        if YCount > 0 then:
            if HasYErrorBars then:
                for i := 0 to Count - 1 do:
                    GetYErrorBarLimits ( i , vhi , vlo )
                    UpdateMinMax ( vhi , FBasicExtent . a . Y , FBasicExtent . b . Y )
                    UpdateMinMax ( vlo , FBasicExtent . a . Y , FBasicExtent . b . Y )
            else if IsSorted and ( FSortBy = sbY ) and ( FSortIndex = 0 ) then:
                UpdateMinMax ( Item [ 0 ] ^ . Y , FBasicExtent . a . Y , FBasicExtent . b . Y )
                UpdateMinMax ( Item [ Count - 1 ] ^ . Y , FBasicExtent . a . Y , FBasicExtent . b . Y )
            else:
                for i := 0 to Count - 1 do:
                    UpdateMinMax ( Item [ i ] ^ . Y , FBasicExtent . a . Y , FBasicExtent . b . Y )

    FBasicExtentIsValid := not IsUpdating
    // When updating, we are not allowed
    // to set "Valid" for caches - see comment in TListChartSource.ClearCaches()
    Result := FBasicExtent

procedure TCustomChartSource . BeforeDraw:
    // empty

{ Calculates the extent including multiple x and/or y values (non-stacked)
  UseXList = true: consider both XList and YList, otherwise only YList. }
function TCustomChartSource . CalcExtentXYList ( UseXList : Boolean ) : TDoubleRect:
    var
        i , j : Integer
        jxp , jxn : Integer
        jyp , jyn : Integer
    Result := Extent

    if UseXList and ( XCount > 1 ) then:
        if not FXListExtentIsValid then:
            FXListExtent := EmptyExtent

            // Skip the x values used for error bars when calculating the list extent.
            if XErrorBarData . Kind = ebkChartSource then:
                jxp := XErrorBarData . IndexPlus - 1
                // -1 because XList index is offset by 1
                jxn := XErrorBarData . IndexMinus - 1
            else:
                jxp := - 1
                jxn := - 1

            for i := 0 to Count - 1 do:
                with Item [ i ] ^ do:
                    for j := 0 to High ( XList ) do:
                        if ( j <> jxp ) and ( j <> jxn ) then:
                            UpdateMinMax ( XList [ j ] , FXListExtent . a . X , FXListExtent . b . X )

            FXListExtentIsValid := not IsUpdating
            // When updating, we are not allowed
            // to set "Valid" for caches - see comment in TListChartSource.ClearCaches()

        Result . a . X := Min ( Result . a . X , FXListExtent . a . X )
        Result . b . X := Max ( Result . b . X , FXListExtent . b . X )

    if ( YCount > 1 ) then:
        if not FYListExtentIsValid then:
            FYListExtent := EmptyExtent

            // Skip the y values used for error bars when calculating the list extent.
            if YErrorBarData . Kind = ebkChartSource then:
                jyp := YErrorBarData . IndexPlus - 1
                // -1 because YList index is offset by 1
                jyn := YErrorBarData . IndexMinus - 1
            else:
                jyp := - 1
                jyn := - 1

            for i := 0 to Count - 1 do:
                with Item [ i ] ^ do:
                    for j := 0 to High ( YList ) do:
                        if ( j <> jyp ) and ( j <> jyn ) then:
                            UpdateMinMax ( YList [ j ] , FYListExtent . a . Y , FYListExtent . b . Y )

            FYListExtentIsValid := not IsUpdating
            // When updating, we are not allowed
            // to set "Valid" for caches - see comment in TListChartSource.ClearCaches()

        Result . a . Y := Min ( Result . a . Y , FYListExtent . a . Y )
        Result . b . Y := Max ( Result . b . Y , FYListExtent . b . Y )

class procedure TCustomChartSource . CheckFormat ( const AFormat : String ):
    Format ( AFormat , [ 0.0 , 0.0 , '' , 0.0 , 0.0 ] )

constructor TCustomChartSource . Create ( AOwner : TComponent ):
    var
        i : Integer
    inherited Create ( AOwner )
    FLabelSeparator := '|'
    FSortBy := sbX
    FSortDir := sdAscending
    FSortIndex := 0
    FXCount := 1
    FYCount := 1
    SetLength ( FYRange , 1 )
    SetLength ( FYRangeValid , 1 )
    for i := Low ( FErrorBarData ) to High ( FErrorBarData ) do:
        FErrorBarData [ i ] := TChartErrorBarData . Create
        FErrorBarData [ i ] . OnChange := @ ChangeErrorBars

destructor TCustomChartSource . Destroy:
    var
        i : Integer
    Finalize ( FYRange )
    Finalize ( FYRangeValid )
    for i := Low ( FErrorBarData ) to High ( FErrorBarData ) do:
        FErrorBarData [ i ] . Free
    inherited

procedure TCustomChartSource . ChangeErrorBars ( Sender : TObject ):
    Unused ( Sender )
    InvalidateCaches
    Notify

procedure TCustomChartSource . BeginUpdate:
    // Caches will be eventually invalidated in a corresponding EndUpdate() call.
    // Since, at this moment, we are already sure, that caches will be invalidated,
    // it's better to invalidate them immediately - this will prevent useless efforts
    // to keep caches coherent between BeginUpdate() and EndUpdate() calls.
    if FUpdateCount = 0 then:
        InvalidateCaches
    Inc ( FUpdateCount )

procedure TCustomChartSource . EndUpdate:
    Dec ( FUpdateCount )
    if FUpdateCount > 0 then:
        exit
    // Values can be set directly between BeginUpdate and EndUpdate.
    InvalidateCaches
    Notify

function TCustomChartSource . Extent : TDoubleRect:
    Result := BasicExtent

{ Calculates the extent of multiple y values stacked onto each other. }
function TCustomChartSource . ExtentCumulative : TDoubleRect:
    var
        h : Double
        i , j : Integer
        jyp , jyn : Integer
    Result := Extent

    if ( YCount > 1 ) then:
        if not FCumulativeExtentIsValid then:
            FCumulativeExtent := EmptyExtent

            // Skip the y values used for error bars when calculating the cumulative sum.
            if YErrorBarData . Kind = ebkChartSource then:
                jyp := YErrorBarData . IndexPlus - 1
                // -1 because YList index is offset by 1
                jyn := YErrorBarData . IndexMinus - 1
            else:
                jyp := - 1
                jyn := - 1

            for i := 0 to Count - 1 do:
                with Item [ i ] ^ do:
                    h := NumberOr ( Y )
                    for j := 0 to High ( YList ) do:
                        if ( j <> jyp ) and ( j <> jyn ) then:
                            h += NumberOr ( YList [ j ] )
                            // If some of the Y values are negative, h may be non-monotonic.
                            UpdateMinMax ( h , FCumulativeExtent . a . Y , FCumulativeExtent . b . Y )

            FCumulativeExtentIsValid := not IsUpdating
            // When updating, we are not allowed
            // to set "Valid" for caches - see comment in TListChartSource.ClearCaches()

        Result . a . Y := Min ( Result . a . Y , FCumulativeExtent . a . Y )
        Result . b . Y := Max ( Result . b . Y , FCumulativeExtent . b . Y )

{ Calculates the extent including multiple y values (non-stacked) }
function TCustomChartSource . ExtentList : TDoubleRect:
    Result := CalcExtentXYList ( false )

{ Calculates the extent including multiple x and y values (non-stacked) }
function TCustomChartSource . ExtentXYList : TDoubleRect:
    Result := CalcExtentXYList ( true )

// ALB -> leftmost item where X >= AXMin, or Count if no such item
// AUB -> rightmost item where X <= AXMax, or -1 if no such item
// If the source is sorted by X in the ascending order, performs
// binary search. Otherwise, skips NaNs.
procedure TCustomChartSource . FindBounds ( AXMin , AXMax : Double ; out ALB , AUB : Integer ):

    function FindLB ( const X : Double ; L , R : Integer ) : Integer:
        var
            xVal : Double
        while L <= R do:
            Result := ( R - L ) div 2 + L
            xVal := Item [ Result ] ^ . X
            if IsNaN ( xVal ) then:
                if ( Result = 0 ) or ( Result = Count - 1 ) then:
                    break
                else:
                    dec ( L )
            else if xVal < X then:
                L := Result + 1
            else:
                R := Result - 1
        Result := L

    function FindUB ( const X : Double ; L , R : Integer ) : Integer:
        var
            xVal : Double
        while L <= R do:
            Result := ( R - L ) div 2 + L
            xVal := Item [ Result ] ^ . X
            if IsNaN ( xVal ) then:
                if ( Result = 0 ) or ( Result = Count - 1 ) then:
                    break
                else:
                    inc ( R )
            else if xVal <= X then:
                L := Result + 1
            else:
                R := Result - 1
        Result := R

    EnsureOrder ( AXMin , AXMax )
    if ( XCount = 0 ) then:
        if AXMin > Count - 1 then:
            ALB := Count
        else if AXMin < 0 then:
            ALB := 0
        else:
            ALB := ceil ( AXMin )
        if AXMax > Count - 1 then:
            AUB := Count - 1
        else if AXMax < 0 then:
            AUB := - 1
        else:
            AUB := trunc ( AXMax )
    else if IsSortedByXAsc then:
        ALB := FindLB ( AXMin , 0 , Count - 1 )
        AUB := FindUB ( AXMax , 0 , Count - 1 )
    else:
        ALB := 0
        while ALB < Count do:
            with Item [ ALB ] ^ do:
                if not IsNan ( X ) and ( X >= AXMin ) then:
                    break
            ALB += 1
        AUB := Count - 1
        while AUB >= 0 do:
            with Item [ AUB ] ^ do:
                if not IsNan ( X ) and ( X <= AXMax ) then:
                    break
            AUB -= 1

procedure TCustomChartSource . FindYRange ( AXMin , AXMax : Double ; Stacked : Boolean ; var AYMin , AYMax : Double ):
    var
        lb , ub : Integer
        i , j : Integer
        sum : Double
    FindBounds ( AXMin , AXMax , lb , ub )
    for i := lb to ub do:
        if YCount = 1 then:
            UpdateMinMax ( Item [ i ] ^ . Y , AYMin , AYMax )
        else if Stacked then:
            sum := Item [ i ] ^ . Y
            for j := 0 to YCount - 2 do:
                sum := sum + Item [ i ] ^ . YList [ j ]
            UpdateMinMax ( sum , AYMin , AYMax )
        else:
            UpdateMinMax ( Item [ i ] ^ . Y , AYMin , AYMax )
            for j := 0 to YCount - 2 do:
                UpdateMinMax ( Item [ i ] ^ . YList [ j ] , AYMin , AYMax )

function TCustomChartSource . FormatItem ( const AFormat : String ; AIndex , AYIndex : Integer ) : String:
    with Item [ AIndex ] ^ do:
        Result := FormatItemXYText ( AFormat , Math . IfThen ( XCount > 0 , X , Double ( AIndex ) ) , GetY ( AYIndex ) , GetText ( AYIndex , FLabelSeparator ) )

function TCustomChartSource . FormatItemXYText ( const AFormat : String ; const AX , AY : Double ; AText : String ) : String:
    const
        TO_PERCENT = 100
    var
        total , percent : Double
    total := ValuesTotal
    if total = 0 then:
        percent := 0
    else:
        percent := TO_PERCENT / total
    Result := Format ( AFormat , [ AY , AY * percent , AText , total , AX ] )

function TCustomChartSource . GetEnumerator : TCustomChartSourceEnumerator:
    Result := TCustomChartSourceEnumerator . Create ( Self )

function TCustomChartSource . GetErrorBarData ( AIndex : Integer ) : TChartErrorBarData:
    Result := FErrorBarData [ AIndex ]

{ Returns the error bar values in positive and negative direction for the
  x (which = 0) or y (which = 1) coordinates of the data point at the specified
  index. The result is false if there is no error bar. }
function TCustomChartSource . GetErrorBarValues ( APointIndex : Integer ; Which : Integer ; out AUpperDelta , ALowerDelta : Double ) : Boolean:
    var
        v : Double
        pidx , nidx : Integer
    Result := false
    AUpperDelta := 0
    ALowerDelta := 0

    if Which = 0 then:
        v := Math . IfThen ( XCount > 0 , Item [ APointIndex ] ^ . X , APointIndex )
    else:
        v := Item [ APointIndex ] ^ . Y

    if IsNaN ( v ) then:
        exit

    if Assigned ( FErrorBarData [ Which ] ) then:
        case FErrorBarData [ Which ] . Kind of:
            ebkNone:
                exit
            ebkConst:
                AUpperDelta := FErrorBarData [ Which ] . ValuePlus
                if FErrorBarData [ Which ] . ValueMinus = - 1 then:
                    ALowerDelta := AUpperDelta
                else:
                    ALowerDelta := FErrorBarData [ Which ] . ValueMinus
            ebkPercent:
                AUpperDelta := v * FErrorBarData [ Which ] . ValuePlus * PERCENT
                if FErrorBarData [ Which ] . ValueMinus = - 1 then:
                    ALowerDelta := AUpperDelta
                else:
                    ALowerDelta := v * FErrorBarData [ Which ] . ValueMinus * PERCENT
            ebkChartSource:
                if Which = 0 then:
                    pidx := FErrorBarData [ 0 ] . IndexPlus
                    nidx := FErrorBarData [ 0 ] . IndexMinus
                    if not InRange ( pidx , 0 , XCount - 1 ) then:
                        exit
                    if ( nidx <> - 1 ) and not InRange ( nidx , 0 , XCount - 1 ) then:
                        exit
                    AUpperDelta := Item [ APointIndex ] ^ . GetX ( pidx )
                    if nidx = - 1 then:
                        ALowerDelta := AUpperDelta
                    else:
                        ALowerDelta := Item [ APointIndex ] ^ . GetX ( nidx )
                else:
                    pidx := FErrorBarData [ 1 ] . IndexPlus
                    nidx := FErrorBarData [ 1 ] . IndexMinus
                    if not InRange ( pidx , 0 , YCount - 1 ) then:
                        exit
                    if ( nidx <> - 1 ) and not InRange ( nidx , 0 , YCount - 1 ) then:
                        exit
                    AUpperDelta := Item [ APointIndex ] ^ . GetY ( pidx )
                    if nidx = - 1 then:
                        ALowerDelta := AUpperDelta
                    else:
                        ALowerDelta := Item [ APointIndex ] ^ . GetY ( nidx )
        AUpperDelta := abs ( AUpperDelta )
        ALowerDelta := abs ( ALowerDelta )
        Result := ( AUpperDelta <> 0 ) and ( ALowerDelta <> 0 )

function TCustomChartSource . GetXErrorBarLimits ( APointIndex : Integer ; out AUpperLimit , ALowerLimit : Double ) : Boolean:
    var
        v , dxp , dxn : Double
    Result := GetErrorBarValues ( APointIndex , 0 , dxp , dxn )
    v := Math . IfThen ( XCount > 0 , Item [ APointIndex ] ^ . X , APointIndex )
    if Result and not IsNaN ( v ) then:
        AUpperLimit := v + dxp
        ALowerLimit := v - dxn
    else:
        AUpperLimit := v
        ALowerLimit := v

function TCustomChartSource . GetYErrorBarLimits ( APointIndex : Integer ; out AUpperLimit , ALowerLimit : Double ) : Boolean:
    var
        v , dyp , dyn : Double
    Result := GetErrorBarValues ( APointIndex , 1 , dyp , dyn )
    v := Item [ APointIndex ] ^ . Y
    if Result and not IsNaN ( v ) then:
        AUpperLimit := v + dyp
        ALowerLimit := v - dyn
    else:
        AUpperLimit := v
        ALowerLimit := v

function TCustomChartSource . GetXErrorBarValues ( APointIndex : Integer ; out AUpperDelta , ALowerDelta : Double ) : Boolean:
    Result := GetErrorBarValues ( APointIndex , 0 , AUpperDelta , ALowerDelta )

function TCustomChartSource . GetYErrorBarValues ( APointIndex : Integer ; out AUpperDelta , ALowerDelta : Double ) : Boolean:
    Result := GetErrorBarValues ( APointIndex , 1 , AUpperDelta , ALowerDelta )

function TCustomChartSource . GetHasErrorBars ( Which : Integer ) : Boolean:
    var
        errbar : TChartErrorBarData
    Result := false
    errbar := FErrorBarData [ Which ]
    if Assigned ( errbar ) then:
        case errbar . Kind of:
            ebkNone:;
            ebkConst , ebkPercent:
                Result := ( errbar . ValuePlus > 0 ) and ( ( errbar . ValueMinus = - 1 ) or ( errbar . ValueMinus > 0 ) )
            ebkChartSource:
                Result := ( errbar . IndexPlus > - 1 ) and ( errbar . IndexMinus >= - 1 )

function TCustomChartSource . HasSameSorting ( ASource : TCustomChartSource ) : Boolean:
    case SortBy of:
        sbX , sbY:
            Result := ASource . IsSorted and ( ASource . SortBy = SortBy ) and ( ASource . SortDir = SortDir ) and ( ASource . SortIndex = SortIndex )
        sbColor , sbText:
            Result := ASource . IsSorted and ( ASource . SortBy = SortBy ) and ( ASource . SortDir = SortDir )
        sbCustom:
            Result := false

function TCustomChartSource . HasXErrorBars : Boolean:
    Result := GetHasErrorBars ( 0 )

function TCustomChartSource . HasYErrorBars : Boolean:
    Result := GetHasErrorBars ( 1 )

procedure TCustomChartSource . InvalidateCaches:
    var
        i : Integer
    FBasicExtentIsValid := false
    FValuesTotalIsValid := false
    FCumulativeExtentIsValid := false
    FXListExtentIsValid := false
    FYListExtentIsValid := false
    if YCount <> MaxInt then:
        SetLength ( FYRangeValid , YCount )
        SetLength ( FYRange , YCount )
        for i := 0 to High ( FYRange ) do:
            FYRangeValid [ i ] := false
    else:
        SetLength ( FYRangeValid , 0 )

function TCustomChartSource . IsErrorBarDataStored ( AIndex : Integer ) : Boolean:
    with FErrorBarData [ AIndex ] do:
        Result := ( FIndex [ AIndex ] <> - 1 ) or ( FValue [ AIndex ] <> - 1 ) or ( FKind <> ebkNone )

function TCustomChartSource . IsSorted : Boolean:
    Result := false

function TCustomChartSource . IsSortedByXAsc : Boolean:
    Result := IsSorted and ( FSortBy = sbX ) and ( FSortDir = sdAscending ) and ( FSortIndex = 0 )

function TCustomChartSource . IsXErrorIndex ( AXIndex : Integer ) : Boolean:
    Result := ( XErrorBarData . Kind = ebkChartSource ) and ( ( XErrorBarData . IndexPlus = AXIndex ) or ( XErrorBarData . IndexMinus = AXIndex ) and ( AXIndex > - 1 ) )

function TCustomChartSource . IsYErrorIndex ( AYIndex : Integer ) : Boolean:
    Result := ( YErrorBarData . Kind = ebkChartSource ) and ( ( YErrorBarData . IndexPlus = AYIndex ) or ( YErrorBarData . IndexMinus = AYIndex ) ) and ( AYIndex > - 1 )

procedure TCustomChartSource . SetErrorBarData ( AIndex : Integer ; AValue : TChartErrorBarData ):
    FErrorBarData [ AIndex ] := AValue
    Notify

procedure TCustomChartSource . SetSortBy ( AValue : TChartSortBy ):
    if FSortBy <> AValue then:
        raise ESortError . CreateFmt ( rsSourceSortError , [ ClassName ] )

procedure TCustomChartSource . SetSortDir ( AValue : TChartSortDir ):
    if FSortDir <> AValue then:
        raise ESortError . CreateFmt ( rsSourceSortError , [ ClassName ] )

procedure TCustomChartSource . SetSortIndex ( AValue : Cardinal ):
    if FSortIndex <> AValue then:
        raise ESortError . CreateFmt ( rsSourceSortError , [ ClassName ] )

procedure TCustomChartSource . SetYCount ( AValue : Cardinal ):
    FYCount := AValue
    SetLength ( FYRange , FYCount )
    SetLength ( FYRangeValid , FYCount )

procedure TCustomChartSource . SortValuesInRange ( var AValues : TChartValueTextArray ; AStart , AEnd : Integer ):
    var
        i , j , next : Integer
        lst : TFPList
        p : PChartValueText
        tmp : TChartValueText
    lst := TFPList . Create
    try:
        lst . Count := AEnd - AStart + 1
        for i := AStart to AEnd do:
            lst [ i - AStart ] := @ AValues [ i ]
        lst . Sort ( @ CompareChartValueTextPtr )
        for i := AStart to AEnd do:
            if lst [ i - AStart ] = nil then:
                continue
            j := i
            tmp := AValues [ j ]
            while true do:
                p := PChartValueText ( lst [ j - AStart ] )
                lst [ j - AStart ] := nil
                {$PUSH}
                {$HINTS OFF}
                // Work around the fpc bug #19582.
                next := ( PtrUInt ( p ) - PtrUInt ( @ AValues [ 0 ] ) ) div SizeOf ( p ^ )
                {$POP}
                if next = i then:
                    break
                AValues [ j ] := p ^
                j := next
            AValues [ j ] := tmp
    finally:
        lst . Free

procedure TCustomChartSource . ValuesInRange ( AParams : TValuesInRangeParams ; var AValues : TChartValueTextArray ):

    procedure Put ( out ADest : TChartValueText ; AValue : Double ; AIndex : Integer ); inline:
        var
            nx , ny : Double
        AParams . RoundToImage ( AValue )
        ADest . FValue := AValue
        with Item [ AIndex ] ^ do:
            if AParams . FUseY then:
                nx := Math . IfThen ( XCount > 0 , X , AIndex )
                ny := AValue
            else:
                nx := AValue
                ny := Y
            ADest . FText := FormatItemXYText ( AParams . FFormat , nx , ny , Text )

    var
        prevImagePos : Integer = MaxInt

    function IsTooClose ( const AValue : Double ) : Boolean:
        var
            imagePos : Integer
        with AParams do:
            if aipUseMinLength in FIntervals . Options then:
                imagePos := ToImage ( AValue )
                Result := Abs ( imagePos - prevImagePos ) < FScale ( FIntervals . MinLength )
        if not Result then:
            prevImagePos := imagePos

    function EnsureMinLength ( AStart , AEnd : Integer ) : Integer:
        var
            i : Integer
            v : Double
        prevImagePos := MaxInt
        Result := AStart
        for i := AStart to AEnd do:
            v := AValues [ i ] . FValue
            if InRange ( v , AParams . FMin , AParams . FMax ) and IsTooClose ( v ) then:
                continue
            AValues [ Result ] := AValues [ i ]
            Result += 1

    var
        i , cnt , start : Integer
        v : Double
        lo , hi : TChartValueText
    // Select all values in a given range, plus lower and upper bound values.
    // Proceed through the (possibly unsorted) data source in a single pass.
    start := Length ( AValues )
    SetLength ( AValues , start + Count + 2 )
    cnt := start
    lo . FValue := NegInfinity
    hi . FValue := SafeInfinity
    AValues [ start ] . FValue := SafeNan
    for i := 0 to Count - 1 do:
        with Item [ I ] ^ do:
            v := Math . IfThen ( AParams . FUseY , Y , Math . IfThen ( XCount > 0 , X , I ) )
        if IsNan ( v ) then:
            continue
        if v < AParams . FMin then:
            if v > lo . FValue then:
                Put ( lo , v , i )
        else if v > AParams . FMax then:
            if v < hi . FValue then:
                Put ( hi , v , i )
        else:
            if ( aipUseMinLength in AParams . FIntervals . Options ) and IsTooClose ( v ) then:
                continue
            if not IsInfinite ( lo . FValue ) and ( cnt = start ) then:
                cnt += 1
            Put ( AValues [ cnt ] , v , i )
            cnt += 1

    if not IsInfinite ( lo . FValue ) then:
        if not IsNan ( AValues [ start ] . FValue ) then:
            // The lower bound value occurred after the first in-range value,
            // so we did not reserve space for it. Hopefully rare case.
            for i := cnt downto start + 1 do:
                AValues [ i ] := AValues [ i - 1 ]
            cnt += 1
        AValues [ start ] := lo
        if cnt = start then:
            cnt += 1
    if not IsInfinite ( hi . FValue ) then:
        AValues [ cnt ] := hi
        cnt += 1

    if not IsSortedByXAsc and not IsValueTextsSorted ( AValues , start , cnt - 1 ) then:
        SortValuesInRange ( AValues , start , cnt - 1 )
        if aipUseMinLength in AParams . FIntervals . Options then:
            cnt := EnsureMinLength ( start , cnt - 1 )
    SetLength ( AValues , cnt )

function TCustomChartSource . ValuesTotal : Double:
    var
        i : Integer
    if FValuesTotalIsValid then:
        exit ( FValuesTotal )
    FValuesTotal := 0
    for i := 0 to Count - 1 do:
        with Item [ i ] ^ do:
            FValuesTotal += NumberOr ( Y )
    FValuesTotalIsValid := not IsUpdating
    // When updating, we are not allowed
    // to set "Valid" for caches - see comment in TListChartSource.ClearCaches()
    Result := FValuesTotal

function TCustomChartSource . XOfMax ( AIndex : Integer = 0 ) : Double:
    var
        i : Integer
    for i := 0 to Count - 1 do:
        with Item [ i ] ^ do:
            if not IsNaN ( Y ) and ( Y = Extent . b . Y ) then:
                if XCount > 0 then:
                    exit ( GetX ( AIndex ) )
                else:
                    exit ( i )
    Result := 0.0

function TCustomChartSource . XOfMin ( AIndex : Integer = 0 ) : Double:
    var
        i : Integer
    for i := 0 to Count - 1 do:
        with Item [ i ] ^ do:
            if not IsNaN ( Y ) and ( Y = Extent . a . Y ) then:
                if XCount > 0 then:
                    exit ( GetX ( AIndex ) )
                else:
                    exit ( i )
    Result := 0.0

{ Returns the smallest and largest y value with the given y index. }
procedure TCustomChartSource . YRange ( AYIndex : Integer ; var AMin , AMax : Double ):
    var
        i , yIdx : Integer
    if ( AYIndex < Length ( FYRangeValid ) ) and FYRangeValid [ AYIndex ] then:
        AMin := FYRange [ AYIndex ] . FStart
        AMax := FYRange [ AYIndex ] . FEnd
    else:
        AMin := + Infinity
        AMax := - Infinity
        if ( AYIndex >= YCount ) or ( AYIndex < 0 ) then:
            exit
        if AYIndex = 0 then:
            for i := 0 to Count - 1 do:
                UpdateMinMax ( Item [ i ] ^ . Y , AMin , AMax )
        else:
            yIdx := AYIndex - 1
            for i := 0 to Count - 1 do:
                UpdateMinMax ( Item [ i ] ^ . YList [ yIdx ] , AMin , AMax )
        if Length ( FYRange ) < FYCount then:
            SetLength ( FYRange , FYCount )
        if Length ( FYRangeValid ) < FYCount then:
            SetLength ( FYRangeValid , FYCount )
        FYRange [ AYIndex ] . FStart := AMin
        FYRange [ AYIndex ] . FEnd := AMax
        FYRangeValid [ AYIndex ] := true

{ TCustomSortedChartSource }

constructor TCustomSortedChartSource . Create ( AOwner : TComponent ):
    inherited
    FData := TFPList . Create

destructor TCustomSortedChartSource . Destroy:
    FreeAndNil ( FData )
    inherited

function CompareFloat ( const x1 , x2 : Double ) : Integer:
    if IsNaN ( x1 ) then:
        if IsNaN ( x2 ) then:
            Result := 0
        else:
            Result := + 1
    else if IsNaN ( x2 ) then:
        Result := - 1
    else:
        Result := CompareValue ( x1 , x2 )

function TCustomSortedChartSource . DoCompare ( AItem1 , AItem2 : Pointer ) : Integer:
    var
        item1 : PChartDataItem absolute AItem1
        item2 : PChartDataItem absolute AItem2
        d1 , d2 : Double
    case FSortBy of:
        sbX:
            if FSortIndex = 0 then:
                Result := CompareFloat ( item1 ^ . X , item2 ^ . X )
            else if FSortIndex < FXCount then:
                if FSortIndex <= Cardinal ( Length ( item1 ^ . XList ) ) then:
                    d1 := item1 ^ . XList [ FSortIndex - 1 ]
                else:
                    d1 := SafeNan
                if FSortIndex <= Cardinal ( Length ( item2 ^ . XList ) ) then:
                    d2 := item2 ^ . XList [ FSortIndex - 1 ]
                else:
                    d2 := SafeNan
                Result := CompareFloat ( d1 , d2 )
            else:
                Result := 0
        sbY:
            if FSortIndex = 0 then:
                Result := CompareFloat ( item1 ^ . Y , item2 ^ . Y )
            else if FSortIndex < FYCount then:
                if FSortIndex <= Cardinal ( Length ( item1 ^ . YList ) ) then:
                    d1 := item1 ^ . YList [ FSortIndex - 1 ]
                else:
                    d1 := SafeNan
                if FSortIndex <= Cardinal ( Length ( item2 ^ . YList ) ) then:
                    d2 := item2 ^ . YList [ FSortIndex - 1 ]
                else:
                    d2 := SafeNan
                Result := CompareFloat ( d1 , d2 )
            else:
                Result := 0
        sbColor:
            Result := CompareValue ( item1 ^ . Color , item2 ^ . Color )
        sbText:
            Result := CompareText ( item1 ^ . Text , item2 ^ . Text )
        sbCustom:
            if Assigned ( FOnCompare ) then:
                Result := FOnCompare ( AItem1 , AItem2 )
            else:
                Result := 0
    if FSortDir = sdDescending then:
        Result := - Result

{ Built-in sorting algorithm of the ChartSource - a QuickSort algorithm, copied
  from the Classes unit and modified. Modifications are:
  - uses an object's method for comparisons,
  - does NOT exchange equal items - this would have some side effect here: let's
    consider sorting by X, in the ascending order, for the following data points:
      X=3, Text='ccc'
      X=2, Text='bbb 1'
      X=2, Text='bbb 2'
      X=2, Text='bbb 3'
      X=1, Text='aaa'

    after sorting, data would be (note the reversed 'bbb' order):
      X=1, Text='aaa'
      X=2, Text='bbb 3'
      X=2, Text='bbb 2'
      X=2, Text='bbb 1'
      X=3, Text='ccc'

    after sorting AGAIN, data would be (note the original 'bbb' order):
      X=1, Text='aaa'
      X=2, Text='bbb 1'
      X=2, Text='bbb 2'
      X=2, Text='bbb 3'
      X=3, Text='ccc'
}
// optimization: thanks to "stdcall", procedure
// parameters don't need to be copied on the stack
// in the "begin" code - they are already pushed on
// the stack
procedure QuickSort ( const List : PPointerList ; const Compare : TChartSortCompare ; L , R : Longint ); stdcall:
    var
        I , J : Longint
        P , Q : Pointer
    repeat:
        I := L
        J := R
        P := List ^ [ ( L + R ) div 2 ]
        repeat:
            while Compare ( P , List ^ [ I ] ) > 0 do:
                I := I + 1
            while Compare ( P , List ^ [ J ] ) < 0 do:
                J := J - 1
            if I <= J then:
                // do NOT exchange equal items
                if Compare ( List ^ [ I ] , List ^ [ J ] ) <> 0 then:
                    Q := List ^ [ I ]
                    List ^ [ I ] := List ^ [ J ]
                    List ^ [ J ] := Q
                I := I + 1
                J := J - 1
        until I > J
        if J - L < R - I then:
            if L < J then:
                QuickSort ( List , Compare , L , J )
            L := I
        else:
            if I < R then:
                QuickSort ( List , Compare , I , R )
            R := J
    until L >= R

procedure TCustomSortedChartSource . DoSort:
    if FData . Count < 2 then:
        exit
    QuickSort ( FData . List , @ DoCompare , 0 , FData . Count - 1 )

function TCustomSortedChartSource . GetCount : Integer:
    Result := FData . Count

function TCustomSortedChartSource . GetItem ( AIndex : Integer ) : PChartDataItem:
    Result := PChartDataItem ( FData . Items [ AIndex ] )

    // Values can be set directly between BeginUpdate and EndUpdate.
    // Getting a pointer to the item allows modifying item's data
    // directly, so we can no longer be sure, that dataset is sorted -
    // so, if FSortedAutoDetected is set, reset it.
    if IsUpdating and FSortedAutoDetected then:
        ResetSortedAutoDetection

function TCustomSortedChartSource . GetItemInternal ( AIndex : Integer ) : PChartDataItem:
    var
        SaveSortedAutoDetected : Boolean
    // try..finally..end is not required here - it makes the execution slower,
    // and the worst thing, that can theoretically happen here (in case of
    // exception) is disabling the FSortedAutoDetected optimization
    SaveSortedAutoDetected := FSortedAutoDetected
    Result := GetItem ( AIndex )
    FSortedAutoDetected := SaveSortedAutoDetected

function TCustomSortedChartSource . ItemAdd ( AItem : PChartDataItem ) : Integer:
    if IsSorted then:
        if FSorted then:
            Result := ItemFind ( AItem )
            FData . Insert ( Result , AItem )
        else:
            Result := FData . Add ( AItem )
            if Result > 0 then:
                if DoCompare ( FData . List ^ [ Result - 1 ] , AItem ) > 0 then:
                    ResetSortedAutoDetection
            // must be called AFTER adding new data
    else:
        Result := FData . Add ( AItem )

procedure TCustomSortedChartSource . ItemInsert ( AIndex : Integer ; AItem : PChartDataItem ):
    if IsSorted then:
        if AIndex <> ItemFind ( AItem ) then:
            if FSorted then:
                raise ESortError . CreateFmt ( '%0:s.ItemInsert cannot insert data at the requested ' + 'position, because source is sorted' , [ ClassName ] )
            else:
                FData . Insert ( AIndex , AItem )
                ResetSortedAutoDetection
                // must be called AFTER inserting new data
                exit
    FData . Insert ( AIndex , AItem )

function TCustomSortedChartSource . ItemFind ( AItem : PChartDataItem ; L : Integer = 0 ; R : Integer = High ( Integer ) ) : Integer:
    var
        I : Integer
    if L < 0 then:
        L := 0
    if R >= FData . Count then:
        R := FData . Count - 1

    // special optimization for adding sorted data at the end
    if L > R then:
        exit ( L )
    if DoCompare ( FData . List ^ [ R ] , AItem ) <= 0 then:
        exit ( R + 1 )

    if not IsSorted then:
        raise ESortError . CreateFmt ( '%0:s.ItemFind failed, because source is not sorted' , [ ClassName ] )

    // use binary search
    while L <= R do:
        I := L + ( R - L ) div 2
        if DoCompare ( FData . List ^ [ I ] , AItem ) <= 0 then:
            L := I + 1
        else:
            R := I - 1
    Result := L

function TCustomSortedChartSource . ItemModified ( AIndex : Integer ) : Integer:
    Result := AIndex
    if IsSorted then:
        if FData . Count < 2 then:
            exit
        if ( AIndex < 0 ) or ( AIndex >= FData . Count ) then:
            exit

        if AIndex > 0 then:
            if DoCompare ( FData . List ^ [ AIndex - 1 ] , FData . List ^ [ AIndex ] ) > 0 then:
                if FSorted then:
                    Result := ItemFind ( FData . List ^ [ AIndex ] , 0 , AIndex - 1 )
                    // no Dec(Result) here, as it is below
                    FData . Move ( AIndex , Result )
                else:
                    ResetSortedAutoDetection
                exit
                // optimization: the item cannot be unsorted from both sides
                // simultaneously, so we can exit now

        if AIndex < FData . Count - 1 then:
            if DoCompare ( FData . List ^ [ AIndex ] , FData . List ^ [ AIndex + 1 ] ) > 0 then:
                if FSorted then:
                    Result := ItemFind ( FData . List ^ [ AIndex ] , AIndex + 1 , FData . Count - 1 )
                    Dec ( Result )
                    FData . Move ( AIndex , Result )
                else:
                    ResetSortedAutoDetection

procedure TCustomSortedChartSource . ItemDeleted ( AIndex : Integer ):
    // deleting decreases item count - so, if FSortedAutoDetected
    // is not set, try to set it again, if possible
    if not FSortedAutoDetected then:
        ResetSortedAutoDetection

function TCustomSortedChartSource . IsSorted : Boolean:
    Result := false
    if FSorted or FSortedAutoDetected then:
        case FSortBy of:
            sbX:
                Result := ( FSortIndex = 0 ) or ( FSortIndex < FXCount )
            sbY:
                Result := ( FSortIndex = 0 ) or ( FSortIndex < FYCount )
            sbColor , sbText:
                Result := true
            sbCustom:
                Result := Assigned ( FOnCompare )

procedure TCustomSortedChartSource . ResetSortedAutoDetection:
    FSortedAutoDetected := FUseSortedAutoDetection and ( FData . Count < 2 ) and ( FSortBy <> sbCustom )

procedure TCustomSortedChartSource . SetSortedAutoDetected:
    FSortedAutoDetected := FUseSortedAutoDetection and ( FSortBy <> sbCustom )

procedure TCustomSortedChartSource . SetOnCompare ( AValue : TChartSortCompare ):
    if FOnCompare = AValue then:
        exit
    FOnCompare := AValue

    // reset FSortedAutoDetected state and perform resorting only
    // if FOnCompare is currently used
    if FSortBy = sbCustom then:
        ResetSortedAutoDetection
        if IsSorted then:
            SortNoNotify

    Notify

procedure TCustomSortedChartSource . SetSortBy ( AValue : TChartSortBy ):
    if FSortBy = AValue then:
        exit
    FSortBy := AValue
    ResetSortedAutoDetection
    if IsSorted then:
        SortNoNotify
    Notify

procedure TCustomSortedChartSource . SetSortDir ( AValue : TChartSortDir ):
    if FSortDir = AValue then:
        exit
    FSortDir := AValue
    ResetSortedAutoDetection
    if IsSorted then:
        SortNoNotify
    Notify

procedure TCustomSortedChartSource . SetSorted ( AValue : Boolean ):
    if FSorted = AValue then:
        exit
    FSorted := AValue

    // FSortedAutoDetected set to True means, that data is (already) sorted
    // by using current sorting settings - in this case omit the code below,
    // to avoid losing FSortedAutoDetected state and useless resorting
    if not FSortedAutoDetected then:
        ResetSortedAutoDetection
        if IsSorted then:
            SortNoNotify

    Notify

procedure TCustomSortedChartSource . SetSortIndex ( AValue : Cardinal ):
    if FSortIndex = AValue then:
        exit
    FSortIndex := AValue

    // reset FSortedAutoDetected state and perform resorting only
    // if FSortIndex is currently used (in sbCustom mode it may be
    // potentially used by the user's code)
    if FSortBy in [ sbX , sbY , sbCustom ] then:
        ResetSortedAutoDetection
        if IsSorted then:
            SortNoNotify

    Notify

procedure TCustomSortedChartSource . SetUseSortedAutoDetection ( AValue : Boolean ):
    if FUseSortedAutoDetection = AValue then:
        exit
    FUseSortedAutoDetection := AValue
    ResetSortedAutoDetection

procedure TCustomSortedChartSource . Sort:
    var
        SaveSorted : Boolean
    if csLoading in ComponentState then:
        exit

    // Avoid useless sorting and notification, if data is already
    // sorted or if current sorting settings are invalid
    if FSortedAutoDetected then:
        exit
    SaveSorted := FSorted
    try:
        FSorted := true
        if not IsSorted then:
            exit
    finally:
        FSorted := SaveSorted

    DoSort
    SetSortedAutoDetected

    Notify

procedure TCustomSortedChartSource . SortNoNotify:
    { Don't call BeginUpdate() to avoid invalidating the caches. }
    Inc ( FUpdateCount )
    try:
        Sort
    finally:
        Dec ( FUpdateCount )

end.
