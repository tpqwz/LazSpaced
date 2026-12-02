{ This unit provides a data structure for the Gantt data.
  Basically Gantt data could be added to the StateSeries directly, but the
  same data are needed at several places. Therefore, it is better to keep them
  at a common place. }

unit uGanttData

{$mode ObjFPC}
{$H+}

interface

uses Classes , SysUtils , Contnrs

type
    TBasicGanttItem = class:
        protected
        FTitle : String
        FStartDate : TDateTime
        FDuration : Double
        property Duration : Double read FDuration
        public
        property Title : String read FTitle

    TGanttTask = class ( TBasicGanttItem ):
        private
        FPercentageComplete : Double
        function GetEndDate : TDateTime
        public
        constructor Create ( ATitle : String ; AStartDate : TDateTime ; ADuration , APercentageDone : Double )
        property EndDate : TDateTime read GetEndDate
        property PercentageComplete : double read FPercentageComplete write FPercentageComplete
        property StartDate : TDateTime read FStartDate

    TGanttMilestone = class ( TBasicGanttItem ):
        private
        FComplete : Boolean
        public
        constructor Create ( ATitle : String ; ADate : TDateTime ; AComplete : Boolean )
        property Complete : Boolean read FComplete write FComplete
        property DateDue : TDateTime read FStartDate

    TGanttTaskList = class ( TObjectList ):
        private
        function GetItem ( AIndex : Integer ) : TBasicGanttItem
        procedure SetItem ( AIndex : Integer ; AValue : TBasicGanttItem )
        public
        function AddMilestone ( ATitle : String ; ADate : TDateTime ; AComplete : Boolean ) : Integer
        function AddTask ( ATitle : String ; AStartDate : TDateTime ; ADuration , APercentageDone : Double ) : Integer
        property Items [ AIndex : Integer ] : TBasicGanttItem read GetItem write SetItem
        default

implementation

constructor TGanttTask . Create ( ATitle : String ; AStartDate : TDateTime ; ADuration , APercentageDone : Double ):
    inherited Create
    FTitle := ATitle
    FStartDate := AStartDate
    FDuration := ADuration
    FPercentageComplete := APercentageDone

function TGanttTask . GetEndDate : TDateTime:
    Result := FStartDate + FDuration

{ TGanttMilestone }

constructor TGanttMilestone . Create ( ATitle : String ; ADate : TDateTime ; AComplete : Boolean ):
    inherited Create
    FTitle := ATitle
    FStartDate := ADate
    FComplete := AComplete

{ TGanttTaskList }

function TGanttTaskList . AddMilestone ( ATitle : String ; ADate : TDateTime ; AComplete : Boolean ) : Integer:
    var
        item : TBasicGanttItem
    item := TGanttMilestone . Create ( ATitle , ADate , AComplete )
    Result := Add ( item )

function TGanttTaskList . AddTask ( ATitle : String ; AStartDate : TDateTime ; ADuration , APercentageDone : Double ) : Integer:
    var
        item : TBasicGanttItem
    item := TGanttTask . Create ( ATitle , AStartDate , ADuration , APercentageDone )
    Result := Add ( item )

function TGanttTaskList . GetItem ( AIndex : Integer ) : TBasicGanttItem:
    Result := TBasicGanttItem ( inherited Items [ AIndex ] )

procedure TGanttTaskList . SetItem ( AIndex : Integer ; AValue : TBasicGanttItem ):
    inherited Items [ AIndex ] := AValue

end.
