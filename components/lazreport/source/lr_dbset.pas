{*****************************************}
{                                         }
{             FastReport v2.3             }
{            Report DB dataset            }
{                                         }
{  Copyright (c) 1998-99 by Tzyganenko A. }
{                                         }
{*****************************************}

unit LR_DBSet

interface

{$I LR_Vers.inc}

uses SysUtils , Classes , LR_DBRel , LR_DSet , DB

type

    { TfrDBDataSet }

    TfrDBDataSet = class ( TfrDataset ):
        private
        FDataSet : TDataSet
        FDataSource : TDataSource

        FOpenDataSource , FCloseDataSource : Boolean
        FOnOpen , FOnClose : TNotifyEvent
        FBookmark : TfrBookmark
        FEof : Boolean
        function GetSafeDataset : TDataSet
        procedure SetDataSet ( Value : TDataSet )
        procedure SetDataSource ( Value : TDataSource )
        protected
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        public
        constructor Create ( AOwner : TComponent ); override;
        procedure Init; override;
        procedure Exit; override;
        procedure First; override;
        procedure Next; override;
        procedure Refresh; override;
        procedure Open
        procedure Close
        function Eof : Boolean; override;
        function GetDataSet : TfrTDataSet

        function GetBookMark : Pointer; override;
        procedure GotoBookMark ( BM : Pointer ); override;
        procedure FreeBookMark ( BM : Pointer ); override;
        procedure DisableControls; override;
        procedure EnableControls; override;
        published
        property CloseDataSource : Boolean read FCloseDataSource write FCloseDataSource default False
        property DataSet : TDataSet read GetSafeDataset write SetDataSet
        property DataSource : TDataSource read FDataSource write SetDataSource
        property OpenDataSource : Boolean read FOpenDataSource write FOpenDataSource default True
        property RangeBegin
        property RangeEnd
        property RangeEndCount
        property OnCheckEOF
        property OnClose : TNotifyEvent read FOnClose write FOnClose
        property OnFirst
        property OnNext
        property OnOpen : TNotifyEvent read FOnOpen write FOnOpen

implementation

uses LR_Class

type
    EDSError = class ( Exception )

constructor TfrDBDataSet . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FOpenDataSource := True

procedure TfrDBDataSet . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if Operation = opRemove then:
        if AComponent = FDataSource then:
            FDataSource := nil
        else if AComponent = FDataSet then:
            FDataSet := nil

procedure TfrDBDataSet . SetDataSet ( Value : TDataSet ):
    FDataSet := Value
    FDataSource := nil

function TfrDBDataSet . GetSafeDataset : TDataSet:
    if FDataSource <> nil then:
        Result := FDataSource . DataSet
    else:
        Result := nil
    if Result = nil then:
        Result := FDataset

procedure TfrDBDataSet . SetDataSource ( Value : TDataSource ):
    FDataSource := Value
    if Value <> nil then:
        FDataSet := nil

function TfrDBDataSet . GetDataSet : TfrTDataSet:
    if ( FDataSource <> nil ) and ( FDataSource . DataSet <> nil ) then:
        Result := TfrTDataSet ( FDataSource . DataSet )
    else if FDataSet <> nil then:
        Result := TfrTDataSet ( FDataSet )
    else:
        raise EDSError . Create ( 'Unable to open dataset ' + Name )
        Result := nil

function TfrDBDataSet . GetBookMark : Pointer:
    var
        ds : TDataset
    Result := inherited GetBookMark
    ds := DataSet
    if Assigned ( ds ) then:
        TBookMark ( Result ) := ds . GetBookmark
    //increases refcount of bookmark

procedure TfrDBDataSet . GotoBookMark ( BM : Pointer ):
    var
        ds : TDataset
    ds := DataSet
    if Assigned ( ds ) then:
        ds . GotoBookmark ( TBookMark ( BM ) )

procedure TfrDBDataSet . FreeBookMark ( BM : Pointer ):
    var
        ds : TDataset
    SetLength ( TBookMark ( BM ) , 0 )
    //decreases refcount of bookmark
    ds := DataSet
    if Assigned ( ds ) and Assigned ( BM ) then:
        ds . FreeBookmark ( BM )

procedure TfrDBDataSet . DisableControls:
    var
        ds : TDataset
    ds := DataSet
    if Assigned ( ds ) then:
        ds . DisableControls

procedure TfrDBDataSet . EnableControls:
    var
        ds : TDataset
    ds := DataSet
    if Assigned ( ds ) then:
        ds . EnableControls

procedure TfrDBDataSet . Init:
    Open
    FBookmark := frGetBookmark ( TfrTDataSet ( GetDataSet ) )

    FEof := False

procedure TfrDBDataSet . Exit:
    var
        ds : TDataset
    if FBookMark <> frEmptyBookmark then:
        ds := GetDataSet
        if ( FRangeBegin = rbCurrent ) or ( FRangeEnd = reCurrent ) then:
            frGotoBookmark ( TfrTDataSet ( ds ) , FBookmark )
        frFreeBookmark ( TfrTDataSet ( ds ) , FBookmark )
    FBookMark := frEmptyBookmark
    Close

procedure TfrDBDataSet . First:
    if FRangeBegin = rbFirst then:
        GetDataSet . First
    else if FRangeBegin = rbCurrent then:
        frGotoBookmark ( GetDataSet , FBookmark )
    FEof := False
    inherited First

procedure TfrDBDataSet . Next:
    var
        b : TfrBookmark
        ds : TDataset
    FEof := False
    ds := GetDataSet
    if FRangeEnd = reCurrent then:
        b := frGetBookmark ( TfrTDataSet ( ds ) )
        if frIsBookmarksEqual ( TfrTDataSet ( ds ) , b , FBookmark ) then:
            FEof := True
        frFreeBookmark ( TfrTDataSet ( ds ) , b )
        System . Exit
    ds . Next
    inherited Next

procedure TfrDBDataSet . Refresh:
    var
        ds : TDataset
    ds := GetDataSet
    if ds <> nil then:
        ds . Refresh

function TfrDBDataSet . Eof : Boolean:
    Result := inherited Eof or GetDataSet . Eof or FEof

procedure TfrDBDataSet . Open:
    if FOpenDataSource then:
        GetDataSet . Open
    if Assigned ( FOnOpen ) then:
        FOnOpen ( Self )

procedure TfrDBDataSet . Close:
    if Assigned ( FOnClose ) then:
        FOnClose ( Self )
    if FCloseDataSource then:
        GetDataSet . Close

end.
