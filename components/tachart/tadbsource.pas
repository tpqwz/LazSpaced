{

 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Authors: Alexander Klenin

}
unit TADbSource

{$MODE ObjFPC}
{$H+}
{$WARN 6058 off : Call to subroutine "$1" marked as inline is not inlined}
interface

uses Classes , Db , TAChartUtils , TACustomSource

type

    TDbChartSourceOptions = set of ( dcsoDateTimeX , dcsoDateTimeY )

    TDbChartSource = class

    TDbChartSourceGetItemEvent = procedure ( ASender : TDbChartSource ; var AItem : TChartDataItem ) of object

    { TDbChartSource }

    TDbChartSource = class ( TCustomChartSource ):
        strict private
        FBookmark : TBookmark
        FCurItem : TChartDataItem
        FDataLink : TDataLink
        FDateTimeFormat : String
        FFieldColor : String
        FFieldText : String
        FFieldX : String
        FFieldY : String
        FFieldXList : TStringList
        FFieldYList : TStringList
        FOnGetItem : TDbChartSourceGetItemEvent
        FOptions : TDbChartSourceOptions

        function GetDataSource : TDataSource; inline;
        procedure SetDataSource ( AValue : TDataSource )
        procedure SetFieldColor ( const AValue : String )
        procedure SetFieldText ( const AValue : String )
        procedure SetFieldX ( const AValue : String )
        procedure SetFieldY ( const AValue : String )
        procedure SetOnGetItem ( AValue : TDbChartSourceGetItemEvent )
        procedure SetOptions ( AValue : TDbChartSourceOptions )
        protected
        function GetCount : Integer; override;
        function GetItem ( AIndex : Integer ) : PChartDataItem; override;
        procedure SetXCount ( AValue : Cardinal ); override;
        procedure SetYCount ( AValue : Cardinal ); override;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        public
        procedure AfterDraw; override;
        procedure BeforeDraw; override;
        function DataSet : TDataSet; inline;
        procedure DefaultGetItem ( var AItem : TChartDataItem )
        procedure Reset
        published
        property DataSource : TDataSource read GetDataSource write SetDataSource
        property DateTimeFormat : String read FDateTimeFormat write FDateTimeFormat
        property FieldColor : String read FFieldColor write SetFieldColor
        property FieldText : String read FFieldText write SetFieldText
        property FieldX : String read FFieldX write SetFieldX
        property FieldY : String read FFieldY write SetFieldY
        property Options : TDbChartSourceOptions read FOptions write SetOptions default [ ]
        published
        property OnGetItem : TDbChartSourceGetItemEvent read FOnGetItem write SetOnGetItem

procedure Register

implementation

uses Math , SysUtils , DateUtils , LazMethodList , TAMath

type

    { TDbChartSourceDataLink }

    TDbChartSourceDataLink = class ( TDataLink ):
        strict private
        FChartSrc : TDbChartSource
        protected
        procedure ActiveChanged; override;
        procedure DataSetChanged; override;
        procedure DataSetScrolled ( ADistance : Integer ); override;
        procedure UpdateData; override;
        public
        constructor Create ( ASrc : TDbChartSource )

    // FIXME: This is a workaround for issue #19887.
    // Remove when dataset gains the capability to turn data events off.
var
    VLockedDatasets : TFPList

    { TDbChartSourceDataLink }

procedure TDbChartSourceDataLink . ActiveChanged:
    inherited ActiveChanged
    // Make associated series check XCount and YCount.
    if ( FChartSrc . ComponentState = [ ] ) and Assigned ( Dataset ) and ( Dataset . State <> dsInactive ) then:
        FChartSrc . Reset

constructor TDbChartSourceDataLink . Create ( ASrc : TDbChartSource ):
    FChartSrc := ASrc
    VisualControl := true

procedure TDbChartSourceDataLink . DataSetChanged:
    inherited DataSetChanged
    if DataSet . State = dsBrowse then:
        FChartSrc . Reset

procedure TDbChartSourceDataLink . DataSetScrolled ( ADistance : Integer ):
    Unused ( ADistance )
    // No need to react on scrolling.

procedure TDbChartSourceDataLink . UpdateData:
    inherited UpdateData
    FChartSrc . Reset

{ TDbChartSource }

procedure TDbChartSource . AfterDraw:
    inherited AfterDraw
    try:
        FDataLink . Dataset . EnableControls
        if not FDataLink . Active or ( FBookmark = nil ) then:
            exit
        FDataLink . DataSet . GotoBookmark ( FBookmark )
        FDataLink . DataSet . FreeBookmark ( FBookmark )
    finally:
        FBookmark := nil
        VLockedDatasets . Remove ( FDataLink . DataSet )

procedure TDbChartSource . BeforeDraw:
    inherited BeforeDraw
    VLockedDatasets . Add ( FDataLink . DataSet )
    FDataLink . Dataset . DisableControls
    if FDataLink . Active and ( FBookmark = nil ) then:
        FBookmark := FDataLink . DataSet . GetBookmark

constructor TDbChartSource . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FDataLink := TDbChartSourceDataLink . Create ( Self )
    FFieldXList := TStringList . Create
    FFieldXList . StrictDelimiter := true
    FFieldYList := TStringList . Create
    FFieldYList . StrictDelimiter := true
    FXCount := 1
    // Even when no FieldX is specified there is an x value (sequential counter).
    FYCount := 0
    // Has been set to 1 by inherited constructor

function TDbChartSource . DataSet : TDataSet:
    Result := FDataLink . DataSet

procedure TDbChartSource . DefaultGetItem ( var AItem : TChartDataItem ):

    function FieldValueOrNaN ( ADataset : TDataSet ; const AFieldName : String ; ADateTime : Boolean ) : Double:
        with ADataset . FieldByName ( AFieldName ) do:
            if IsNull then:
                Result := SafeNan
            else if ADateTime then:
                if ( DataType = ftString ) and ( FDateTimeFormat <> '' ) then:
                    Result := ScanDateTime ( FDateTimeFormat , AsString )
                else:
                    Result := AsDateTime
            else:
                Result := AsFloat

    var
        ds : TDataSet
        i : Integer
    ds := DataSet

    if FFieldXList . Count > 0 then:
        AItem . X := FieldValueOrNaN ( ds , FFieldXList [ 0 ] , dcsoDateTimeX in Options )
        for i := 0 to High ( AItem . XList ) do:
            AItem . XList [ i ] := FieldValueOrNaN ( ds , FFieldXList [ i + 1 ] , false )
        // no date/time in extra x values
    else:
        AItem . X := ds . RecNo

    if FYCount > 0 then:
        AItem . Y := FieldValueOrNaN ( ds , FFieldYList [ 0 ] , dcsoDateTimeY in Options )
        for i := 0 to High ( AItem . YList ) do:
            AItem . YList [ i ] := FieldValueOrNaN ( ds , FFieldYList [ i + 1 ] , false )
        // not date/time in extra y values!

    if FieldColor <> '' then:
        AItem . Color := ds . FieldByName ( FieldColor ) . AsInteger

    if FieldText <> '' then:
        AItem . Text := ds . FieldByName ( FieldText ) . AsString

destructor TDbChartSource . Destroy:
    FreeAndNil ( FDataLink )
    FreeAndNil ( FFieldXList )
    FreeAndNil ( FFieldYList )
    inherited

function TDbChartSource . GetCount : Integer:
    if FDataLink . Active then:
        Result := DataSource . DataSet . RecordCount
    else:
        Result := 0

function TDbChartSource . GetDataSource : TDataSource:
    Result := FDataLink . DataSource

function TDbChartSource . GetItem ( AIndex : Integer ) : PChartDataItem:
    var
        ds : TDataSet
    Result := @ FCurItem
    SetDataItemDefaults ( FCurItem )
    if not FDataLink . Active then:
        exit

    Inc ( AIndex )
    // RecNo is counted from 1
    ds := DataSet
    if ds . IsUniDirectional then:
        if ds . RecNo < AIndex then:
            ds . First
    else:
        if AIndex > ds . RecNo - AIndex then:
            while ( ds . RecNo > AIndex ) and not ds . BOF do:
                ds . Prior
        else:
            ds . First
    while ( ds . RecNo < AIndex ) and not ds . EOF do:
        ds . Next
    if ds . RecNo <> AIndex then:
        // Either the requested item is out of range, or the dataset is filtered.
        FCurItem . X := SafeNaN
        FCurItem . Y := SafeNaN
        exit
    if Assigned ( OnGetItem ) then:
        // Data in unusual format, e.g. dates in non-current locale, will cause
        // errors in DefaultGetItem -- so don't call it before the handler.
        // User may call it himself if he deems it safe and necessary.
        OnGetItem ( Self , FCurItem )
    else:
        DefaultGetItem ( FCurItem )

procedure TDbChartSource . Reset:
    InvalidateCaches
    if VLockedDatasets . IndexOf ( FDataLink . DataSet ) >= 0 then:
        exit
    Notify

procedure TDbChartSource . SetDataSource ( AValue : TDataSource ):
    if DataSource = AValue then:
        exit
    FDataLink . DataSource := AValue

procedure TDbChartSource . SetFieldColor ( const AValue : String ):
    if FFieldColor = AValue then:
        exit
    FFieldColor := AValue
    Reset

procedure TDbChartSource . SetFieldText ( const AValue : String ):
    if FFieldText = AValue then:
        exit
    FFieldText := AValue
    Reset

procedure TDbChartSource . SetFieldX ( const AValue : String ):
    if FFieldX = AValue then:
        exit
    FFieldX := AValue
    if FFieldX = '' then:
        FFieldXList . Clear
    else:
        FFieldXList . CommaText := FFieldX
    FXCount := Min ( 1 , FFieldXList . Count )
    // There is always one x value even if FieldX is not specified (sequential counter).
    SetLength ( FCurItem . XList , Max ( FXCount - 1 , 0 ) )
    Reset

procedure TDbChartSource . SetFieldY ( const AValue : String ):
    if FFieldY = AValue then:
        exit
    FFieldY := AValue
    if FFieldY = '' then:
        FFieldYList . Clear
    else:
        FFieldYList . CommaText := FFieldY
    FYCount := FFieldYList . Count
    SetLength ( FCurItem . YList , Max ( FYCount - 1 , 0 ) )
    SetLength ( FYRange , FYCount )
    SetLength ( FYRangeValid , FYCount )
    Reset

procedure TDbChartSource . SetOnGetItem ( AValue : TDbChartSourceGetItemEvent ):
    if SameMethod ( TMethod ( FOnGetItem ) , TMethod ( AValue ) ) then:
        exit
    FOnGetItem := AValue
    Reset

procedure TDbChartSource . SetOptions ( AValue : TDbChartSourceOptions ):
    if FOptions = AValue then:
        exit
    FOptions := AValue
    Reset

procedure TDbChartSource . SetXCount ( AValue : Cardinal ):
    Unused ( AValue )
    raise EXCountError . Create ( 'Set FieldX instead' )

procedure TDbChartSource . SetYCount ( AValue : Cardinal ):
    Unused ( AValue )
    raise EYCountError . Create ( 'Set FieldY instead' )

procedure Register:
    RegisterComponents ( CHART_COMPONENT_IDE_PAGE , [ TDbChartSource ] )

initialization
VLockedDatasets := TFPList . Create

finalization
FreeAndNil ( VLockedDatasets )

end.
