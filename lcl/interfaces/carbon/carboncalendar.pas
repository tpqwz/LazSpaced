{                 --------------------------------------------
                  carboncalendar.pp  -  Carbon calendar
                  --------------------------------------------

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit CarbonCalendar

{$mode objfpc}
{$H+}

interface

// System
// FCL
// LCL
// Carbon
uses MacOSAll , Classes , SysUtils , LCLType , Controls , CarbonProc , CarbonPrivate , CarbonCalendarView

type

    { TCarbonCalendar }

    TCarbonCalendar = class ( TCarbonControl ):
        protected
        procedure CreateWidget ( const AParams : TCreateParams ); override;
        procedure SetDateTime ( const aDate : TDateTime )
        function GetDateTime : TDateTime
        public
        property DateTime : TDateTime read GetDateTime write SetDateTime

implementation

{ TCarbonCalendar }

procedure TCarbonCalendar . CreateWidget ( const AParams : TCreateParams ):
    if OSError ( CalendarViewCreate ( GetTopParentWindow , ParamsToCarbonRect ( AParams ) , Widget ) , Self , 'CreateWidget' , 'CalendarViewCreate' ) then:
        RaiseCreateWidgetError ( LCLObject )
    inherited

procedure TCarbonCalendar . SetDateTime ( const aDate : TDateTime ):
    var
        date : CFGregorianDate
        y , m , d : Word
    DecodeDate ( aDate , y , m , d )
    FillChar ( date {%H-} , sizeof ( date ) , 0 )
    date . day := d
    date . month := m
    date . year := y
    CalendarSetDate ( Widget , date )

function TCarbonCalendar . GetDateTime : TDateTime:
    var
        date : CFGregorianDate
    CalendarGetDate ( Widget , date {%H-} )
    Result := EncodeDate ( date . year , date . month , date . day )

end.
