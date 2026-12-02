{
 *****************************************************************************
 *                              QtWSCalendar.pp                              * 
 *                              ---------------                              * 
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit QtWSCalendar

{$mode objfpc}
{$H+}

interface

{$I qtdefines.inc}

// Bindings
// LCL
// Widgetset
uses qt5 , qtwidgets , SysUtils , Types , DateUtils , Controls , Calendar , LCLType , LCLIntf , LCLProc , WSProc , WSCalendar , WSLCLClasses

type

    { TQtWSCustomCalendar }

    TQtWSCustomCalendar = class ( TWSCustomCalendar ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class function GetDateTime ( const ACalendar : TCustomCalendar ) : TDateTime; override;
        class function HitTest ( const ACalendar : TCustomCalendar ; const APoint : TPoint ) : TCalendarPart; override;
        class procedure SetDateTime ( const ACalendar : TCustomCalendar ; const ADateTime : TDateTime ); override;
        class procedure SetDisplaySettings ( const ACalendar : TCustomCalendar ; const ADisplaySettings : TDisplaySettings ); override;
        class procedure SetFirstDayOfWeek ( const ACalendar : TCustomCalendar ; const ADayOfWeek : TCalDayOfWeek ); override;
        class procedure SetMinMaxDate ( const ACalendar : TCustomCalendar ; AMinDate , AMaxDate : TDateTime ); override;
        class procedure RemoveMinMaxDates ( const ACalendar : TCustomCalendar ); override;

implementation

{ TQtWSCustomCalendar }

class function TQtWSCustomCalendar . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        QtCalendar : TQtCalendar
    QtCalendar := TQtCalendar . Create ( AWinControl , AParams )

    QtCalendar . AttachEvents

    Result := TLCLHandle ( QtCalendar )

class function TQtWSCustomCalendar . GetDateTime ( const ACalendar : TCustomCalendar ) : TDateTime:
    var
        QtCalendar : TQtCalendar
    QtCalendar := TQtCalendar ( ACalendar . Handle )
    Result := QtCalendar . DateTime

class function TQtWSCustomCalendar . HitTest ( const ACalendar : TCustomCalendar ; const APoint : TPoint ) : TCalendarPart:
    var
        QtCalendar : TQtCalendar
    Result := cpNoWhere
    if not WSCheckHandleAllocated ( ACalendar , 'HitTest' ) then:
        Exit
    QtCalendar := TQtCalendar ( ACalendar . Handle )
    Result := TCalendarPart ( QtCalendar . HitTest ( APoint ) )

class procedure TQtWSCustomCalendar . SetDateTime ( const ACalendar : TCustomCalendar ; const ADateTime : TDateTime ):
    var
        QtCalendar : TQtCalendar
    QtCalendar := TQtCalendar ( ACalendar . Handle )
    QtCalendar . BeginUpdate
    QtCalendar . DateTime := ADateTime
    QtCalendar . EndUpdate

class procedure TQtWSCustomCalendar . SetDisplaySettings ( const ACalendar : TCustomCalendar ; const ADisplaySettings : TDisplaySettings ):
    var
        QtCalendar : TQtCalendar
        HHdrFmt : QCalendarWidgetHorizontalHeaderFormat
        VHdrFmt : QCalendarWidgetVerticalHeaderFormat
        SelMode : QCalendarWidgetSelectionMode
    QtCalendar := TQtCalendar ( ACalendar . Handle )

    SelMode := QCalendarWidgetSingleSelection

    if dsShowDayNames in ADisplaySettings then:
        HHdrFmt := QCalendarWidgetShortDayNames
    else:
        HHdrFmt := QCalendarWidgetNoHorizontalHeader

    if dsShowWeekNumbers in ADisplaySettings then:
        VHdrFmt := QCalendarWidgetISOWeekNumbers
    else:
        VHdrFmt := QCalendarWidgetNoVerticalHeader

    QtCalendar . BeginUpdate
    QtCalendar . SetDisplaySettings ( HHdrFmt , VHdrFmt , SelMode , dsShowHeadings in ADisplaySettings , dsShowWeekNumbers in ADisplaySettings )
    QtCalendar . EndUpdate

class procedure TQtWSCustomCalendar . SetFirstDayOfWeek ( const ACalendar : TCustomCalendar ; const ADayOfWeek : TCalDayOfWeek ):
    var
        QtCalendar : TQtCalendar
        H : QLocaleH
        dow : QtDayOfWeek
    QtCalendar := TQtCalendar ( ACalendar . Handle )

    if ADayOfWeek = dowDefault then:
        H := QLocale_Create ( )
        try:
            dow := QLocale_firstDayOfWeek ( H )
        finally:
            QLocale_Destroy ( H )
    else:
        dow := QtDayOfWeek ( ord ( ADayOfWeek ) + 1 )

    QtCalendar . BeginUpdate
    QtCalendar . SetFirstDayOfWeek ( dow )
    QtCalendar . EndUpdate

class procedure TQtWSCustomCalendar . SetMinMaxDate ( const ACalendar : TCustomCalendar ; AMinDate , AMaxDate : TDateTime ):
    var
        QtCalendar : TQtCalendar
    QtCalendar := TQtCalendar ( ACalendar . Handle )
    QtCalendar . BeginUpdate
    QtCalendar . MinDate := AMinDate
    QtCalendar . MaxDate := AMaxDate
    QtCalendar . EndUpdate

class procedure TQtWSCustomCalendar . RemoveMinMaxDates ( const ACalendar : TCustomCalendar ):
    var
        QtCalendar : TQtCalendar
    QtCalendar := TQtCalendar ( ACalendar . Handle )
    QtCalendar . BeginUpdate
    QtCalendar . MinDate := MinDateTime
    QtCalendar . MaxDate := MaxDateTime
    QtCalendar . EndUpdate

end.
