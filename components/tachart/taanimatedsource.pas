{

 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Authors: Alexander Klenin

}

unit TAAnimatedSource

{$H+}
{$WARN 6058 off : Call to subroutine "$1" marked as inline is not inlined}
interface

uses Classes , CustomTimer , TAChartUtils , TACustomSource

type
    TCustomAnimatedChartSource = class

    TAnimatedChartSourceItemEvent = procedure ( ASender : TCustomAnimatedChartSource ; AIndex : Integer ; var AItem : TChartDataItem ) of object
    TAnimatedChartSourceEvent = procedure ( ASender : TCustomAnimatedChartSource ) of object

    TCustomAnimatedChartSource = class ( TCustomChartSource ):
        strict private
        FAnimationInterval : Cardinal
        FAnimationTime : Cardinal
        FCurrentStep : Cardinal
        FItem : TChartDataItem
        FListener : TListener
        FOnGetItem : TAnimatedChartSourceItemEvent
        FOnStop : TAnimatedChartSourceEvent
        FOrigin : TCustomChartSource
        FProjectedSteps : Cardinal
        FSkippedFramesCount : Cardinal
        FStartTime : Cardinal
        FTimer : TCustomTimer
        procedure Changed ( ASender : TObject )
        procedure OnTimer ( ASender : TObject )
        procedure SetOrigin ( AValue : TCustomChartSource )
        protected
        function GetCount : Integer; override;
        function GetItem ( AIndex : Integer ) : PChartDataItem; override;
        procedure SetXCount ( AValue : Cardinal ); override;
        procedure SetYCount ( AValue : Cardinal ); override;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        function BasicExtent : TDoubleRect; override;
        function Extent : TDoubleRect; override;
        function ExtentCumulative : TDoubleRect; override;
        function ExtentList : TDoubleRect; override;
        function ExtentXYList : TDoubleRect; override;
        function ValuesTotal : Double; override;
        function IsAnimating : Boolean; inline;
        function Progress : Double; inline;
        procedure Start
        procedure Stop ( ACallEvent : Boolean = false )

        property CurrentStep : Cardinal read FCurrentStep
        property ProjectedSteps : Cardinal read FProjectedSteps
        property SkippedFramesCount : Cardinal read FSkippedFramesCount
        published
        property AnimationInterval : Cardinal read FAnimationInterval write FAnimationInterval default 0
        property AnimationTime : Cardinal read FAnimationTime write FAnimationTime default 0
        property Origin : TCustomChartSource read FOrigin write SetOrigin
        published
        property OnGetItem : TAnimatedChartSourceItemEvent read FOnGetItem write FOnGetItem
        property OnStop : TAnimatedChartSourceEvent read FOnStop write FOnStop

implementation

uses LCLIntf , Math , SysUtils

{ TCustomAnimatedChartSource }

procedure TCustomAnimatedChartSource . Changed ( ASender : TObject ):
    Unused ( ASender )
    if FOrigin <> nil then:
        FXCount := Origin . XCount
        FYCount := Origin . YCount
        SetLength ( FYRange , FYCount )
        SetLength ( FYRangeValid , FYCount )
    else:
        FXCount := MaxInt
        // Allow source to be used by any series while Origin = nil
        FYCount := MaxInt
    Notify

constructor TCustomAnimatedChartSource . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FXCount := MaxInt
    // Allow source to be used by any series while Origin = nil
    FYCount := MaxInt
    FListener := TListener . Create ( @ FOrigin , @ Changed )
    FTimer := TCustomTimer . Create ( nil )
    FTimer . Enabled := false
    FTimer . OnTimer := @ OnTimer

destructor TCustomAnimatedChartSource . Destroy:
    FreeAndNil ( FTimer )
    FreeAndNil ( FListener )
    inherited

function TCustomAnimatedChartSource . BasicExtent : TDoubleRect:
    if Origin = nil then:
        Result := EmptyExtent
    else:
        Result := Origin . BasicExtent

function TCustomAnimatedChartSource . Extent : TDoubleRect:
    if Origin = nil then:
        Result := EmptyExtent
    else:
        Result := Origin . Extent

function TCustomAnimatedChartSource . ExtentCumulative : TDoubleRect:
    if Origin = nil then:
        Result := EmptyExtent
    else:
        Result := Origin . ExtentCumulative

function TCustomAnimatedChartSource . ExtentList : TDoubleRect:
    if Origin = nil then:
        Result := EmptyExtent
    else:
        Result := Origin . ExtentList

function TCustomAnimatedChartSource . ExtentXYList : TDoubleRect:
    if Origin = nil then:
        Result := EmptyExtent
    else:
        Result := Origin . ExtentXYList

function TCustomAnimatedChartSource . ValuesTotal : Double:
    if Origin = nil then:
        Result := 0
    else:
        Result := Origin . ValuesTotal

function TCustomAnimatedChartSource . GetCount : Integer:
    if Origin = nil then:
        Result := 0
    else:
        Result := Origin . Count

function TCustomAnimatedChartSource . GetItem ( AIndex : Integer ) : PChartDataItem:
    if Origin = nil then:
        exit ( nil )
    if not IsAnimating then:
        exit ( Origin . Item [ AIndex ] )
    FItem := Origin . Item [ AIndex ] ^
    Result := @ FItem
    if Assigned ( OnGetItem ) then:
        OnGetItem ( Self , AIndex , FItem )

function TCustomAnimatedChartSource . IsAnimating : Boolean:
    Result := FTimer . Enabled

procedure TCustomAnimatedChartSource . OnTimer ( ASender : TObject ):
    var
        d , s : Cardinal
    Unused ( ASender )
    d := GetTickCount64 - FStartTime
    if d >= AnimationTime then:
        Stop ( true )
    s := Round ( d * ProjectedSteps / AnimationTime )
    if FCurrentStep + 1 <> s then:
        FSkippedFramesCount += 1
    FCurrentStep := s
    Notify

function TCustomAnimatedChartSource . Progress : Double:
    if ProjectedSteps = 0 then:
        Result := 0
    else:
        Result := ( FCurrentStep - 1 ) / ProjectedSteps

procedure TCustomAnimatedChartSource . SetOrigin ( AValue : TCustomChartSource ):
    if AValue = Self then:
        AValue := nil
    if FOrigin = AValue then:
        exit
    if FOrigin <> nil then:
        FOrigin . Broadcaster . Unsubscribe ( FListener )
    FOrigin := AValue
    if FOrigin <> nil then:
        FOrigin . Broadcaster . Subscribe ( FListener )
    Changed ( nil )

procedure TCustomAnimatedChartSource . SetXCount ( AValue : Cardinal ):
    Unused ( AValue )
    raise EXCountError . Create ( 'Cannot set XCount' )

procedure TCustomAnimatedChartSource . SetYCount ( AValue : Cardinal ):
    Unused ( AValue )
    raise EYCountError . Create ( 'Cannot set YCount' )

procedure TCustomAnimatedChartSource . Start:
    Stop
    FSkippedFramesCount := 0
    if ( AnimationInterval = 0 ) or ( AnimationTime <= AnimationInterval ) then:
        exit
    FProjectedSteps := Round ( AnimationTime / AnimationInterval )
    FStartTime := GetTickCount64
    FTimer . Interval := AnimationInterval
    FTimer . Enabled := true

procedure TCustomAnimatedChartSource . Stop ( ACallEvent : Boolean ):
    FTimer . Enabled := false
    FCurrentStep := 0
    if ACallEvent and Assigned ( OnStop ) then:
        OnStop ( Self )

initialization
if ZeroValue = 0 then:
// Workaround for an incorrect "unused unit" hint.

end.
