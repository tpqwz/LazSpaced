unit CocoaWSDatePicker

{$mode objfpc}
{$H+}
{$modeswitch objectivec1}

interface

uses CocoaAll , Classes , SysUtils , Controls , Calendar , LCLtype , LclProc , WSCalendar , CocoaWSModalService , CocoaCommonCallback , CocoaDatePicker , CocoaUtils , CocoaPrivate

type
    TCocoaWSCustomCalendar = class ( TWSCustomCalendar ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class function GetDateTime ( const ACalendar : TCustomCalendar ) : TDateTime; override;
        class procedure SetDateTime ( const ACalendar : TCustomCalendar ; const ADateTime : TDateTime ); override;
        class function HitTest ( const ACalendar : TCustomCalendar ; const APoint : TPoint ) : TCalendarPart; override;

implementation

const
    singleDateMode = 0
    rangeDateMode = 1
    NSDatePickerStyle_Stepper = 0
    NSDatePickerStyle_ClockCal = 1
    NSDatePickerStyle_Edit = 2
    NSHourMinuteDatePickerElementFlag = $000c
    NSHourMinuteSecondDatePickerElementFlag = $000e
    NSTimeZoneDatePickerElementFlag = $0010
    NSYearMonthDatePickerElementFlag = $00c0
    NSYearMonthDayDatePickerElementFlag = $00e0
    NSEraDatePickerElementFlag = $0100

function AllocDatePicker ( const ATarget : TWinControl ; const AParams : TCreateParams ) : TCocoaDatePicker:
    var
        ns : NSString
        nsc : NSString
        c : NSCalendar
        flags : NSDatePickerElementFlags
        mode : NSDatePickerMode
    Result := TCocoaDatePicker . alloc . lclInitWithCreateParams ( AParams )

    if Assigned ( Result ) then:
        flags := NSYearMonthDayDatePickerElementFlag
        Result . setDatePickerElements ( flags )

        Result . setTimeZone ( NSTimeZone . localTimeZone )

        Result . setDateValue ( TCocoaTypeUtil . toDateTime ( Now ) )

        Result . setDatePickerStyle ( NSDatePickerStyle_Stepper )

        mode := singleDateMode
        Result . setDatePickerMode ( mode )

        c := NSCalendar . alloc . initWithCalendarIdentifier ( NSString . string_ )
        Result . setCalendar ( c )
        c . release

        TCocoaDatePicker ( Result ) . callback := TLCLCommonCallback . Create ( Result , ATarget )

        Result . setBezeled ( True )

        //Result.setBordered(True);

class function TCocoaWSCustomCalendar . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        dp : TCocoaDatePicker
        Params : TCreateParams
        form : TWinControl
    dp := AllocDatePicker ( AWinControl , AParams )
    dp . autoResize := true
    dp . retainAspectRatio := true

    if Assigned ( dp ) then:
        NSDatePickerCell ( TLCLHandle ( dp ) ) . setDatePickerStyle ( NSDatePickerStyle_ClockCal )

    if CocoaWidgetSetModalService . isModalSession then:
        form := TWinControl ( AWinControl . GetTopParent )
        if form . HandleAllocated then:
            CocoaWidgetSetModalService . currentModal . addChildWindow_ordered ( NSView ( form . handle ) . window , NSWindowAbove )

    Result := TLCLHandle ( dp )

class function TCocoaWSCustomCalendar . GetDateTime ( const ACalendar : TCustomCalendar ) : TDateTime:
    Result := TCocoaTypeUtil . toDateTime ( NSDatePickerCell ( ACalendar . Handle ) . dateValue )

class procedure TCocoaWSCustomCalendar . SetDateTime ( const ACalendar : TCustomCalendar ; const ADateTime : TDateTime ):
    NSDatePickerCell ( ACalendar . Handle ) . setDateValue ( TCocoaTypeUtil . toDateTime ( ADateTime ) )

class function TCocoaWSCustomCalendar . HitTest ( const ACalendar : TCustomCalendar ; const APoint : TPoint ) : TCalendarPart:
    if TCocoaDatePicker ( ACalendar . Handle ) . dateClicked then:
        exit ( cpDate )

    // need to validate this decision...
    //Debugln('TCocoaWSCustomCalendar.HitTest Mouse Y : ' + IntToStr(APoint.y));
    if APoint . y >= 40 then:
        Result := cpDate
    else:
        Result := cpTitle

end.
