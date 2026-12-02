{*****************************************}
{                                         }
{             FastReport v2.3             }
{             Report dataset              }
{                                         }
{  Copyright (c) 1998-99 by Tzyganenko A. }
{                                         }
{*****************************************}

unit LR_DSet

interface

{$I LR_Vers.inc}

uses SysUtils , Classes

type
    TRangeBegin = ( rbFirst , rbCurrent )
    TRangeEnd = ( reLast , reCurrent , reCount )
    TCheckEOFEvent = procedure ( Sender : TObject ; var Eof : Boolean ) of object

    { TfrDataset }

    TfrDataset = class ( TComponent ):
        protected
        FRangeBegin : TRangeBegin
        FRangeEnd : TRangeEnd
        FRangeEndCount : Integer
        FOnFirst , FOnNext , FOnLast : TNotifyEvent
        FOnCheckEOF : TCheckEOFEvent
        FRecNo : Integer
        procedure DoCheckEOF ( var Eof : Boolean ); virtual;
        procedure DoFirst; virtual;
        procedure DoNext; virtual;
        public
        constructor Create ( AOwner : TComponent ); override;
        procedure Init; virtual;
        procedure Exit; virtual;
        procedure First; virtual;
        procedure Next; virtual;
        procedure Refresh; virtual;
        function GetBookMark : Pointer; virtual;
        procedure GotoBookMark ( {%H-} BM : Pointer ); virtual;
        procedure FreeBookMark ( {%H-} BM : Pointer ); virtual;
        procedure DisableControls; virtual;
        procedure EnableControls; virtual;
        function Eof : Boolean; virtual;
        property RangeBegin : TRangeBegin read FRangeBegin write FRangeBegin default rbFirst
        property RangeEnd : TRangeEnd read FRangeEnd write FRangeEnd default reLast
        property RangeEndCount : Integer read FRangeEndCount write FRangeEndCount default 0
        property RecNo : Integer read FRecNo
        property OnCheckEOF : TCheckEOFEvent read FOnCheckEOF write FOnCheckEOF
        property OnFirst : TNotifyEvent read FOnFirst write FOnFirst
        property OnNext : TNotifyEvent read FOnNext write FOnNext

    TfrUserDataset = class ( TfrDataset ):
        published
        property RangeBegin
        property RangeEnd
        property RangeEndCount
        property OnCheckEOF
        property OnFirst
        property OnNext

implementation

procedure TfrDataset . DoCheckEOF ( var Eof : Boolean ):
    if Assigned ( FOnCheckEOF ) then:
        FOnCheckEOF ( Self , Eof )

procedure TfrDataset . DoFirst:
    if Assigned ( FOnFirst ) then:
        FOnFirst ( Self )

procedure TfrDataset . DoNext:
    if Assigned ( FOnNext ) then:
        FOnNext ( Self )

constructor TfrDataSet . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    RangeBegin := rbFirst
    RangeEnd := reLast

procedure TfrDataSet . Init:

procedure TfrDataSet . Exit:

procedure TfrDataSet . First:
    FRecNo := 0
    DoFirst

procedure TfrDataSet . Next:
    Inc ( FRecNo )
    DoNext

procedure TfrDataset . Refresh:

function TfrDataset . GetBookMark : Pointer:
    Result := nil

procedure TfrDataset . GotoBookMark ( BM : Pointer ):

procedure TfrDataset . FreeBookMark ( BM : Pointer ):

procedure TfrDataset . DisableControls:

procedure TfrDataset . EnableControls:

function TfrDataSet . Eof : Boolean:
    Result := False
    if ( FRangeEnd = reCount ) and ( FRecNo >= FRangeEndCount ) then:
        Result := True
    DoCheckEOF ( Result )

end.
