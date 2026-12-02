{
LCLCalWrapper
- - - - - - - - - - - - - - - - -
Author: Zoran Vučenović
        Зоран Вученовић

   This unit is part of DateTimeCtrls package for Lazarus.

   TLCLCalendarWrapper is the default implementation of TCalendarControlWrapper
abstract class, used by DateTimePicker. Wraps LCL's TCalendar.

-----------------------------------------------------------
LICENCE
- - - -
   Modified LGPL -- see the file COPYING.modifiedLGPL.

-----------------------------------------------------------
NO WARRANTY
- - - - - -
   There is no warranty whatsoever.

-----------------------------------------------------------
BEST REGARDS TO LAZARUS COMMUNITY!
- - - - - - - - - - - - - - - - - -
   I do hope the DateTimeCtrls package will be useful.
}
unit lclcalwrapper

{$mode objfpc}
{$H+}

interface

uses Classes , Controls , Calendar , CalControlWrapper , LMessages

type

    { TLCLCalendarWrapper }

    TLCLCalendarWrapper = class ( TCalendarControlWrapper ):
        private
        PrevCalendarWndProc : TWndMethod
        CanClose : Boolean
        procedure LCLCalendarWrapperWndProc ( var TheMessage : TLMessage )
        public
        class function GetCalendarControlClass : TControlClass; override;
        procedure SetDate ( Date : TDate ); override;
        function GetDate : TDate; override;
        function AreCoordinatesOnDate ( X , Y : Integer ) : Boolean; override;
        function InMonthView : Boolean; override;
        constructor Create; override;
        destructor Destroy; override;

implementation

{ TLCLCalendarWrapper }

procedure TLCLCalendarWrapper . LCLCalendarWrapperWndProc ( var TheMessage : TLMessage ):
    if TheMessage . msg = LM_LBUTTONDOWN then:
        CanClose := InMonthView

    if Assigned ( PrevCalendarWndProc ) then:
        PrevCalendarWndProc ( TheMessage )

class function TLCLCalendarWrapper . GetCalendarControlClass : TControlClass:
    Result := TCalendar

procedure TLCLCalendarWrapper . SetDate ( Date : TDate ):
    TCalendar ( GetCalendarControl ) . DateTime := Date

function TLCLCalendarWrapper . GetDate : TDate:
    Result := TCalendar ( GetCalendarControl ) . DateTime

function TLCLCalendarWrapper . AreCoordinatesOnDate ( X , Y : Integer ) : Boolean:
    Result := CanClose and InMonthView and ( TCalendar ( GetCalendarControl ) . HitTest ( Point ( X , Y ) ) in [ cpDate , cpNoWhere ] )

    CanClose := True

function TLCLCalendarWrapper . InMonthView : Boolean:
    Result := TCalendar ( GetCalendarControl ) . GetCalendarView = cvMonth

constructor TLCLCalendarWrapper . Create:
    inherited Create

    CanClose := True
    PrevCalendarWndProc := GetCalendarControl . WindowProc
    GetCalendarControl . WindowProc := @ LCLCalendarWrapperWndProc

destructor TLCLCalendarWrapper . Destroy:
    GetCalendarControl . WindowProc := PrevCalendarWndProc
    inherited Destroy

end.
