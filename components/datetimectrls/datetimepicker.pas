{
TDateTimePicker control for Lazarus
- - - - - - - - - - - - - - - - - - -
Author: Zoran Vučenović, January and February 2010
        Зоран Вученовић, јануар и фебруар 2010.

   This unit is part of DateTimeCtrls package for Lazarus.

   Delphi's Visual Component Library (VCL) has a control named TDateTimePicker,
which I find very useful for editing dates. Lazarus Component Library (LCL),
however, does not have this control, because VCL wraps native Windows control
and it seems that such control does not exist on other platforms. Given that
LCL is designed to be platform independent, it could not use native Win control.
   Instead, for editing dates LCL has a control named TDateEdit, but I prefer
the VCL's TDateTimePicker.
   Therefore, I tried to create a custom control which would resemble VCL's
TDateTimePicker as much as possible, but not to rely on native Windows control.

   This TDateTimePicker control does not use native Win control. It has been
tested on Windows with win32/64 and qt widgetsets, as well as on Linux with
qt and gtk2 widgetsets.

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
   I do hope this control will be useful.
}
unit DateTimePicker

{$mode objfpc}
{$H+}

interface

// needed to initialize default locale settings on Linux.
// LCL
// LazUtils
// DateTimeCtrls
uses {$if defined(UNIX) and not defined(OPENBSD)} clocale , {$endif} Types , Classes , SysUtils , Math , DateUtils , LCLType , LCLIntf , LMessages , Controls , Graphics , Buttons , ExtCtrls , Forms , ComCtrls , Themes , LazUTF8 , LazMethodList , LCLCalWrapper , CalControlWrapper

const
    { We will deal with the NullDate value the special way. It will be especially
    useful for dealing with null values from a database. }
    NullDate = TDateTime ( 1.7e+308 )

    { The biggest date a user can enter. }
    TheBiggestDate = TDateTime ( 2958465.0 )
    // 31. dec. 9999.

    { The smallest date a user can enter.
    Note:
      TCalendar does not accept smaller dates then 14. sep. 1752 on Windows OS
      (see the implementation of TCustomCalendar.SetDateTime).
      In Delphi help it is documented that Windows controls act weird with dates
      older than 24. sep. 1752. Actually, TCalendar control has problems to show
      dates before 1. okt. 1752. (try putting one calendar on the form, run the
      application and see what september 1752. looks like).
      Let's behave uniformly as much as
      possible -- we won't allow dates before 1. okt. 1752. on any OS (who cares
      about those).
      So, this will be the lower limit:  }
    TheSmallestDate = TDateTime ( - 53780.0 )
    // 1. okt. 1752.

var
    DefaultCalendarWrapperClass : TCalendarControlWrapperClass = nil

type
    TYMD = record:
        Year , Month , Day : Word

    THMSMs = record:
        Hour , Minute , Second , MiliSec : Word

    { Used by DateDisplayOrder property to determine the order to display date
    parts -- d-m-y, m-d-y or y-m-d.
    When ddoTryDefault is set, the actual order is determined from
    ShortDateFormat global variable -- see comments above
    AdjustEffectiveDateDisplayOrder procedure }
    TDateDisplayOrder = ( ddoDMY , ddoMDY , ddoYMD , ddoTryDefault )

    TMonthDisplay = ( mdShort , mdLong , mdCustom )

    // hour and minute
    // hour, minute and second
    // hour, minute, second and millisecond
    TTimeDisplay = ( tdHM , tdHMS , tdHMSMs )

    // 12 hours format, with am/pm string
    // 24 hours format
    TTimeFormat = ( tf12 , tf24 )

    { TDateTimeKind determines if we should display date, time or both: }
    TDateTimeKind = ( dtkDate , dtkTime , dtkDateTime )

    TTextPart = 1 .. 8
    TDateTimePart = ( dtpDay , dtpMonth , dtpYear , dtpHour , dtpMinute , dtpSecond , dtpMiliSec , dtpAMPM )
    TDateTimeHidePart = dtpDay .. dtpMiliSec
    // without AMPM,
    // because this set type is used for HideDateTimeParts property,
    // where hiding of AMPM part is tied to hiding of hour (and, of
    // course, it makes a difference only when TimeFormat is set to tf12)
    TDateTimeParts = set of TDateTimeHidePart
    TEffectiveDateTimeParts = set of TDateTimePart

    TArrowShape = ( asClassicSmaller , asClassicLarger , asModernSmaller , asModernLarger , asYetAnotherShape , asTheme )

    TDTDateMode = ( dmComboBox , dmUpDown , dmNone )

    { calendar alignment - left or right,
    dtaDefault means it is determined by BiDiMode }
    TDTCalAlignment = ( dtaLeft , dtaRight , dtaDefault )

    // The OnChange handler will be called also when date/time is programatically changed.
    // Enable the date time picker if the checkbox is unchecked.
    // Auto-check an unchecked checkbox when DateTime is changed
    // (makes sense only if dtpoEnabledIfUnchecked is set).
    // Use flat button for calender picker.
    // When the control receives focus, the selection is always
    // in the first part (the control does not remember which part was previously selected).
    TDateTimePickerOption = ( dtpoDoChangeOnSetDateTime , dtpoEnabledIfUnchecked , dtpoAutoCheck , dtpoFlatButton , dtpoResetSelection )

    TDateTimePickerOptions = set of TDateTimePickerOption
    TDateTimeSpacing = ( dtsWide , dtsNarrow )

    { TCustomDateTimePicker }

    TCustomDateTimePicker = class ( TCustomControl ):
        private
        const cDefOptions = [ ]
        cCheckBoxBorder = 3
        private
        FAlignment : TAlignment
        FAutoAdvance : Boolean
        FAutoButtonSize : Boolean
        FCalAlignment : TDTCalAlignment
        FCalendarWrapperClass : TCalendarControlWrapperClass
        FCascade : Boolean
        FCenturyFrom , FEffectiveCenturyFrom : Word
        FChecked : Boolean
        FDateDisplayOrder : TDateDisplayOrder
        FDateTimeSpacing : TDateTimeSpacing
        FDateTimeDistance : Integer
        FHideDateTimeParts : TDateTimeParts
        FEffectiveHideDateTimeParts : TEffectiveDateTimeParts
        FKind : TDateTimeKind
        FLeadingZeros : Boolean
        FMonthDisplay : TMonthDisplay
        FMonthNames : String
        FInitiallyLoadedMonthNames : String
        //remove if MonthNames property is removed
        FMonthNamesArray : TMonthNameArray
        FCustomMonthNames : TStrings
        FNullInputAllowed : Boolean
        FDateTime : TDateTime
        FDateSeparator : String
        FReadOnly : Boolean
        FMaxDate , FMinDate : TDate
        FShowMonthNames : Boolean
        FTextForNullDate : TCaption
        FTimeSeparator : String
        FDecimalSeparator : String
        FTimeDisplay : TTimeDisplay
        FTimeFormat : TTimeFormat
        FTrailingSeparator : Boolean
        FUseDefaultSeparators : Boolean
        FUserChangedText : Boolean
        FYearPos , FDayPos , FMonthPos : 1 .. 3
        FTextPart : array [ 1 .. 3 ] of String
        FTimeText : array [ dtpHour .. dtpAMPM ] of String
        FUserChanging : Integer
        FDigitWidth : Integer
        FTextHeight : Integer
        FSeparatorWidth : Integer
        FSepNoSpaceWidth : Integer
        FShowCheckBox : Boolean
        FMouseInCheckBox : Boolean
        FTimeSeparatorWidth : Integer
        FDecimalSeparatorWidth : Integer
        FMonthWidth : Integer
        FNullMonthText : String
        FSelectedTextPart : TTextPart
        FRecalculatingTextSizesNeeded : Boolean
        FJumpMinMax : Boolean
        FAMPMWidth : Integer
        FDateWidth : Integer
        FTimeWidth : Integer
        FTextWidth : Integer
        FArrowShape : TArrowShape
        FDateMode : TDTDateMode
        FTextEnabled : Boolean
        FUpDown : TCustomUpDown
        FOnChange : TNotifyEvent
        FOnCheckBoxChange : TNotifyEvent
        FOnChangeHandlers : TMethodList
        FOnCheckBoxChangeHandlers : TMethodList
        FOnDropDown : TNotifyEvent
        FOnCloseUp : TNotifyEvent
        FEffectiveDateDisplayOrder : TDateDisplayOrder

        FArrowButton : TCustomSpeedButton
        FCalendarForm : TCustomForm
        FDoNotArrangeControls : Boolean
        FConfirmedDateTime : TDateTime
        FNoEditingDone : Integer
        FAllowDroppingCalendar : Boolean
        FCorrectedDTP : TDateTimePart
        FCorrectedValue : Word
        FSkipChangeInUpdateDate : Integer
        FOptions : TDateTimePickerOptions

        function AreSeparatorsStored : Boolean
        function GetChecked : Boolean
        function GetDate : TDate
        function GetDateTime : TDateTime
        function GetDroppedDown : Boolean
        function GetTime : TTime
        procedure CustomMonthNamesChange ( Sender : TObject )
        procedure SetAlignment ( AValue : TAlignment )
        procedure SetArrowShape ( const AValue : TArrowShape )
        procedure SetAutoButtonSize ( AValue : Boolean )
        procedure SetCalAlignment ( AValue : TDTCalAlignment )
        procedure SetCalendarWrapperClass ( AValue : TCalendarControlWrapperClass )
        procedure SetCenturyFrom ( const AValue : Word )
        procedure SetChecked ( const AValue : Boolean )
        procedure CheckTextEnabled
        procedure SetCustomMonthNames ( AValue : TStrings )
        procedure SetDateDisplayOrder ( const AValue : TDateDisplayOrder )
        procedure SetDateMode ( const AValue : TDTDateMode )
        procedure SetDateTimeSpacing ( AValue : TDateTimeSpacing )
        procedure SetDecimalSeparator ( AValue : String )
        procedure SetHideDateTimeParts ( AValue : TDateTimeParts )
        procedure SetKind ( const AValue : TDateTimeKind )
        procedure SetLeadingZeros ( const AValue : Boolean )
        procedure SetMonthDisplay ( AValue : TMonthDisplay )
        procedure SetMonthNames ( AValue : String )
        procedure SetNullInputAllowed ( const AValue : Boolean )
        procedure SetDate ( const AValue : TDate )
        procedure SetDateTime ( const AValue : TDateTime )
        procedure SetDateSeparator ( const AValue : String )
        procedure SetMaxDate ( const AValue : TDate )
        procedure SetMinDate ( const AValue : TDate )
        procedure SetReadOnly ( const AValue : Boolean )
        procedure SetShowCheckBox ( const AValue : Boolean )
        procedure SetShowMonthNames ( AValue : Boolean )
        procedure SetTextForNullDate ( const AValue : TCaption )
        procedure SetTime ( const AValue : TTime )
        procedure SetTimeSeparator ( const AValue : String )
        procedure SetTimeDisplay ( const AValue : TTimeDisplay )
        procedure SetTimeFormat ( const AValue : TTimeFormat )
        procedure SetTrailingSeparator ( const AValue : Boolean )
        procedure SetUseDefaultSeparators ( const AValue : Boolean )

        procedure RecalculateTextSizesIfNeeded
        function GetHMSMs ( const NowIfNull : Boolean = False ) : THMSMs
        function GetYYYYMMDD ( const TodayIfNull : Boolean = False ; const WithCorrection : Boolean = False ) : TYMD
        procedure SetHour ( const AValue : Word )
        procedure SetMiliSec ( const AValue : Word )
        procedure SetMinute ( const AValue : Word )
        procedure SetSecond ( const AValue : Word )
        procedure SetSeparators ( const DateSep , TimeSep , DecSep : String )
        procedure SetDay ( const AValue : Word )
        procedure SetMonth ( const AValue : Word )
        procedure SetYear ( const AValue : Word )
        procedure SetYYYYMMDD ( const AValue : TYMD )
        procedure SetHMSMs ( const AValue : THMSMs )
        procedure UpdateIfUserChangedText
        function GetSelectedText : String
        procedure AdjustSelection
        procedure AdjustEffectiveCenturyFrom
        procedure AdjustEffectiveDateDisplayOrder
        procedure AdjustEffectiveHideDateTimeParts
        procedure SelectDateTimePart ( const DateTimePart : TDateTimePart )
        procedure MoveSelectionLR ( const ToLeft : Boolean )
        procedure DestroyCalendarForm
        procedure UpdateShowArrowButton
        procedure DestroyUpDown
        procedure DestroyArrowBtn
        procedure ArrowMouseDown ( Sender : TObject ; {%H-} Button : TMouseButton ; {%H-} Shift : TShiftState ; {%H-} X , {%H-} Y : Integer )
        procedure UpDownClick ( Sender : TObject ; Button : TUDBtnType )
        procedure SetFocusIfPossible
        procedure AutoResizeButton
        procedure CheckAndApplyKey ( const Key : Char )
        procedure CheckAndApplyKeyCode ( var Key : Word ; const ShState : TShiftState )
        procedure SetOptions ( const aOptions : TDateTimePickerOptions )

        protected
        procedure WMKillFocus ( var Message : TLMKillFocus ); message LM_KILLFOCUS;
        procedure WMSize ( var Message : TLMSize ); message LM_SIZE;
        class function GetControlClassDefaultSize : TSize; override;
        procedure ConfirmChanges; virtual;
        procedure UndoChanges; virtual;
        procedure DropDownCalendarForm; virtual;
        procedure ShowCalendarForm ( aWrapper : TCalendarControlWrapper ); virtual;
        function GetCheckBoxRect ( IgnoreRightToLeft : Boolean = False ) : TRect
        function GetDateTimePartFromTextPart ( TextPart : TTextPart ) : TDateTimePart
        function GetSelectedDateTimePart : TDateTimePart
        procedure FontChanged ( Sender : TObject ); override;
        function GetTextOrigin ( IgnoreRightToLeft : Boolean = False ) : TPoint
        procedure KeyDown ( var Key : Word ; Shift : TShiftState ); override;
        procedure KeyPress ( var Key : char ); override;
        procedure SelectTextPartUnderMouse ( XMouse : Integer )
        procedure MouseLeave; override;
        procedure MouseMove ( Shift : TShiftState ; X , Y : Integer ); override;
        procedure MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ); override;
        function DoMouseWheel ( {%H-} Shift : TShiftState ; WheelDelta : Integer ; MousePos : TPoint ) : Boolean; override;
        procedure UpdateDate ( const CallChangeFromSetDateTime : Boolean = False ); virtual;
        procedure DoEnter; override;
        procedure DoExit; override;
        procedure Click; override;
        procedure DblClick; override;
        procedure MouseUp ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ); override;
        procedure KeyUp ( var Key : Word ; Shift : TShiftState ); override;
        procedure UTF8KeyPress ( var UTF8Key : TUTF8Char ); override;
        procedure CalculatePreferredSize ( var PreferredWidth , PreferredHeight : integer ; {%H-} WithThemeSpace : Boolean ); override;
        procedure SetBiDiMode ( AValue : TBiDiMode ); override;
        procedure Loaded; override;
        procedure IncreaseCurrentTextPart
        procedure DecreaseCurrentTextPart
        procedure IncreaseMonth
        procedure IncreaseYear
        procedure IncreaseDay
        procedure DecreaseMonth
        procedure DecreaseYear
        procedure DecreaseDay
        procedure IncreaseHour
        procedure IncreaseMinute
        procedure IncreaseSecond
        procedure IncreaseMiliSec
        procedure DecreaseHour
        procedure DecreaseMinute
        procedure DecreaseSecond
        procedure DecreaseMiliSec
        procedure ChangeAMPM

        procedure SelectDay
        procedure SelectMonth
        procedure SelectYear
        procedure SelectHour
        procedure SelectMinute
        procedure SelectSecond
        procedure SelectMiliSec
        procedure SelectAMPM

        procedure SetEnabled ( Value : Boolean ); override;
        procedure SetAutoSize ( Value : Boolean ); override;
        procedure CreateWnd; override;
        procedure SetDateTimeJumpMinMax ( const AValue : TDateTime )
        procedure ArrangeCtrls; virtual;
        procedure Change; virtual;
        procedure CheckBoxChange; virtual;
        procedure DoDropDown; virtual;
        procedure DoCloseUp; virtual;
        procedure DoAutoCheck; virtual;
        procedure DoAutoAdjustLayout ( const AMode : TLayoutAdjustmentPolicy ; const AXProportion , AYProportion : Double ); override;
        procedure AddHandlerOnChange ( const AOnChange : TNotifyEvent ; AsFirst : Boolean = False ); virtual;
        procedure AddHandlerOnCheckBoxChange ( const AOnCheckBoxChange : TNotifyEvent ; AsFirst : Boolean = False ); virtual;
        procedure RemoveHandlerOnChange ( AOnChange : TNotifyEvent ); virtual;
        procedure RemoveHandlerOnCheckBoxChange ( AOnCheckBoxChange : TNotifyEvent ); virtual;
        property EffectiveHideDateTimeParts : TEffectiveDateTimeParts read FEffectiveHideDateTimeParts
        property EffectiveDateDisplayOrder : TDateDisplayOrder read FEffectiveDateDisplayOrder

        property BorderStyle default bsSingle
        property AutoSize default True
        property TabStop default True
        property ParentColor default False
        property CenturyFrom : Word read FCenturyFrom write SetCenturyFrom
        property DateDisplayOrder : TDateDisplayOrder read FDateDisplayOrder write SetDateDisplayOrder default ddoTryDefault
        property DateTimeSpacing : TDateTimeSpacing read FDateTimeSpacing write SetDateTimeSpacing default dtsWide
        property MaxDate : TDate read FMaxDate write SetMaxDate
        property MinDate : TDate read FMinDate write SetMinDate
        property DateTime : TDateTime read GetDateTime write SetDateTime
        property TrailingSeparator : Boolean read FTrailingSeparator write SetTrailingSeparator
        property ReadOnly : Boolean read FReadOnly write SetReadOnly default False
        property LeadingZeros : Boolean read FLeadingZeros write SetLeadingZeros
        property TextForNullDate : TCaption read FTextForNullDate write SetTextForNullDate nodefault
        property NullInputAllowed : Boolean read FNullInputAllowed write SetNullInputAllowed default True
        property OnChange : TNotifyEvent read FOnChange write FOnChange
        property OnCheckBoxChange : TNotifyEvent read FOnCheckBoxChange write FOnCheckBoxChange
        property OnDropDown : TNotifyEvent read FOnDropDown write FOnDropDown
        property OnCloseUp : TNotifyEvent read FOnCloseUp write FOnCloseUp
        property ShowCheckBox : Boolean read FShowCheckBox write SetShowCheckBox default False
        property Checked : Boolean read GetChecked write SetChecked default True
        property ArrowShape : TArrowShape read FArrowShape write SetArrowShape default asTheme
        property Kind : TDateTimeKind read FKind write SetKind
        property DateSeparator : String read FDateSeparator write SetDateSeparator stored AreSeparatorsStored
        property TimeSeparator : String read FTimeSeparator write SetTimeSeparator stored AreSeparatorsStored
        property DecimalSeparator : String read FDecimalSeparator write SetDecimalSeparator stored AreSeparatorsStored
        property UseDefaultSeparators : Boolean read FUseDefaultSeparators write SetUseDefaultSeparators
        property TimeFormat : TTimeFormat read FTimeFormat write SetTimeFormat
        property TimeDisplay : TTimeDisplay read FTimeDisplay write SetTimeDisplay
        property Time : TTime read GetTime write SetTime
        property Date : TDate read GetDate write SetDate
        property DateMode : TDTDateMode read FDateMode write SetDateMode
        property Cascade : Boolean read FCascade write FCascade default False
        property AutoButtonSize : Boolean read FAutoButtonSize write SetAutoButtonSize default False
        property AutoAdvance : Boolean read FAutoAdvance write FAutoAdvance default True
        property HideDateTimeParts : TDateTimeParts read FHideDateTimeParts write SetHideDateTimeParts
        property CalendarWrapperClass : TCalendarControlWrapperClass read FCalendarWrapperClass write SetCalendarWrapperClass
        property MonthDisplay : TMonthDisplay read FMonthDisplay write SetMonthDisplay default mdLong
        property MonthNames : String read FMonthNames write SetMonthNames
        property CustomMonthNames : TStrings read FCustomMonthNames write SetCustomMonthNames
        property ShowMonthNames : Boolean read FShowMonthNames write SetShowMonthNames default False
        property DroppedDown : Boolean read GetDroppedDown
        property CalAlignment : TDTCalAlignment read FCalAlignment write SetCalAlignment default dtaDefault
        property Alignment : TAlignment read FAlignment write SetAlignment default taLeftJustify
        property Options : TDateTimePickerOptions read FOptions write SetOptions default cDefOptions
        property CalendarForm : TCustomForm read FCalendarForm
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        function DateIsNull : Boolean
        procedure SelectDate
        procedure SelectTime
        procedure SendExternalKey ( const aKey : Char )
        procedure SendExternalKeyCode ( const Key : Word )
        procedure RemoveAllHandlersOfObject ( AnObject : TObject ); override;
        procedure Paint; override;
        procedure EditingDone; override;
        published
        //

    {TDateTimePicker}

    TDateTimePicker = class ( TCustomDateTimePicker ):
        public
        procedure AddHandlerOnChange ( const AOnChange : TNotifyEvent ; AsFirst : Boolean = False ); override;
        procedure AddHandlerOnCheckBoxChange ( const AOnCheckBoxChange : TNotifyEvent ; AsFirst : Boolean = False ); override;
        procedure RemoveHandlerOnChange ( AOnChange : TNotifyEvent ); override;
        procedure RemoveHandlerOnCheckBoxChange ( AOnCheckBoxChange : TNotifyEvent ); override;
        public
        property DateTime
        property CalendarWrapperClass
        property DroppedDown
        published
        property ArrowShape
        property ShowCheckBox
        property Checked
        property CenturyFrom
        property DateDisplayOrder
        property DateTimeSpacing
        property MaxDate
        property MinDate
        property ReadOnly
        property AutoSize
        property Font
        property ParentFont
        property TabOrder
        property TabStop
        property BorderStyle
        property BorderSpacing
        property Enabled
        property Color
        property ParentColor
        property DateSeparator
        property TrailingSeparator
        property TextForNullDate
        property LeadingZeros
        property ShowHint
        property ParentShowHint
        property Align
        property Anchors
        property Constraints
        property Cursor
        property PopupMenu
        property Visible
        property NullInputAllowed
        property Kind
        property TimeSeparator
        property DecimalSeparator
        property TimeFormat
        property TimeDisplay
        property DateMode
        property Date
        property Time
        property UseDefaultSeparators
        property Cascade
        property AutoButtonSize
        property AutoAdvance
        property HideDateTimeParts
        property BiDiMode
        property ParentBiDiMode
        property MonthNames
        deprecated 'Use MonthDisplay in conjunction with CustomMonthNames property'
        property MonthDisplay
        property CustomMonthNames
        property ShowMonthNames
        property CalAlignment
        property Alignment
        property Options
        // events:
        property OnChange
        property OnCheckBoxChange
        property OnDropDown
        property OnCloseUp
        property OnChangeBounds
        property OnClick
        property OnContextPopup
        property OnDblClick
        property OnEditingDone
        property OnEnter
        property OnExit
        property OnKeyDown
        property OnKeyPress
        property OnKeyUp
        property OnMouseDown
        property OnMouseEnter
        property OnMouseLeave
        property OnMouseMove
        property OnMouseUp
        property OnMouseWheel
        property OnMouseWheelDown
        property OnMouseWheelUp
        property OnResize
        property OnShowHint
        property OnUTF8KeyPress

function EqualDateTime ( const A , B : TDateTime ) : Boolean
function IsNullDate ( DT : TDateTime ) : Boolean

function dbgs ( const Parts : TDateTimeParts ) : string; overload;
implementation

const
    DefaultUpDownWidth = 15
    DefaultArrowButtonWidth = DefaultUpDownWidth + 2

function NumberOfDaysInMonth ( const Month , Year : Word ) : Word:
    Result := 0
    if Month in [ 1 .. 12 ] then:
        Result := MonthDays [ IsLeapYear ( Year ) , Month ]

{ EqualDateTime
  --------------
  Returns True when two dates are equal or both are null }
function EqualDateTime ( const A , B : TDateTime ) : Boolean:
    if IsNullDate ( A ) then:
        Result := IsNullDate ( B )
    else:
        Result := ( not IsNullDate ( B ) ) and ( A = B )

function IsNullDate ( DT : TDateTime ) : Boolean:
    Result := IsNan ( DT ) or IsInfinite ( DT ) or ( DT > SysUtils . MaxDateTime ) or ( DT < SysUtils . MinDateTime )

function dbgs ( const Parts : TDateTimeParts ) : string:
    var
        s : string
        Part : TDateTimePart
    Result := ''
    for Part := low ( TDateTimeParts ) to high ( TDateTimeParts ) do:
        if Part in Parts then:
            if Result <> '' then:
                Result := Result + ','
            str ( Part , s )
            Result := Result + s
    Result := '[' + Result + ']'

type

    { TDTUpDown }

    { The two buttons contained by UpDown control are never disabled in original
  UpDown class. This class is defined here to override this behaviour. }
    TDTUpDown = class ( TCustomUpDown ):
        private
        DTPicker : TCustomDateTimePicker
        protected
        procedure SetEnabled ( Value : Boolean ); override;
        procedure CalculatePreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); override;
        procedure WndProc ( var Message : TLMessage ); override;

    { TDTSpeedButton }

    TDTSpeedButton = class ( TCustomSpeedButton ):
        private
        DTPicker : TCustomDateTimePicker
        protected
        procedure CalculatePreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); override;
        procedure MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ); override;
        public
        procedure Paint; override;

    { TDTCalendarForm }

    TDTCalendarForm = class ( TForm ):
        private
        DTPicker : TCustomDateTimePicker
        Cal : TCalendarControlWrapper
        Shape : TShape
        RememberedCalendarFormOrigin : TPoint
        FClosing : Boolean
        DTPickersParentForm : TCustomForm

        procedure SetClosingCalendarForm
        procedure AdjustCalendarFormSize
        procedure AdjustCalendarFormScreenPosition
        procedure CloseCalendarForm ( const AndSetTheDate : Boolean = False )

        procedure CalendarResize ( Sender : TObject )
        procedure CalendarClick ( Sender : TObject )
        procedure VisibleOfParentChanged ( Sender : TObject )

        protected
        procedure Deactivate; override;
        procedure DoShow; override;
        procedure DoClose ( var CloseAction : TCloseAction ); override;
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        procedure KeyDown ( var Key : Word ; Shift : TShiftState ); override;
        procedure WMActivate ( var Message : TLMActivate ); message LM_ACTIVATE;
        public
        constructor CreateNewDTCalendarForm ( AOwner : TComponent ; ADTPicker : TCustomDateTimePicker )
        destructor Destroy; override;

    { TDateTimePicker }

procedure TDateTimePicker . AddHandlerOnChange ( const AOnChange : TNotifyEvent ; AsFirst : Boolean ):
    inherited AddHandlerOnChange ( AOnChange , AsFirst )

procedure TDateTimePicker . AddHandlerOnCheckBoxChange ( const AOnCheckBoxChange : TNotifyEvent ; AsFirst : Boolean ):
    inherited AddHandlerOnCheckBoxChange ( AOnCheckBoxChange , AsFirst )

procedure TDateTimePicker . RemoveHandlerOnChange ( AOnChange : TNotifyEvent ):
    inherited RemoveHandlerOnChange ( AOnChange )

procedure TDateTimePicker . RemoveHandlerOnCheckBoxChange ( AOnCheckBoxChange : TNotifyEvent ):
    inherited RemoveHandlerOnCheckBoxChange ( AOnCheckBoxChange )

procedure TDTCalendarForm . SetClosingCalendarForm:
    if not FClosing then:
        FClosing := True

        if Assigned ( DTPicker ) and ( DTPicker . FCalendarForm = Self ) then:
            DTPicker . FCalendarForm := nil

procedure TDTCalendarForm . AdjustCalendarFormSize:
    if not FClosing then:
        ClientWidth := Cal . GetCalendarControl . Width + 2
        ClientHeight := Cal . GetCalendarControl . Height + 2

        Shape . SetBounds ( 0 , 0 , ClientWidth , ClientHeight )

        AdjustCalendarFormScreenPosition

procedure TDTCalendarForm . AdjustCalendarFormScreenPosition:
    var
        M : TMonitor
        R : TRect
        P : TPoint
        H , W : Integer
    H := Height
    W := Width

    if ( DTPicker . CalAlignment = dtaRight ) or ( ( DTPicker . CalAlignment = dtaDefault ) and IsRightToLeft ) then:
        P := DTPicker . ControlToScreen ( Point ( DTPicker . Width - W , DTPicker . Height ) )
    else:
        P := DTPicker . ControlToScreen ( Point ( 0 , DTPicker . Height ) )

    M := Screen . MonitorFromWindow ( DTPicker . Handle )

    R := M . WorkareaRect
    // WorkareaRect sometimes is not implemented (gtk2?). Depends on widgetset
    // and window manager or something like that. Then it returns (0,0,0,0) and
    // the best we can do is use BoundsRect instead:
    if ( R . Right <= R . Left ) or ( R . Bottom <= R . Top ) then:
        R := M . BoundsRect

    if P . y > R . Bottom - H then:
        P . y := P . y - H - DTPicker . Height

    if P . y < R . Top then:
        P . y := R . Top

    if P . x > R . Right - W then:
        P . x := R . Right - W

    if P . x < R . Left then:
        P . x := R . Left

    if ( P . x <> RememberedCalendarFormOrigin . x ) or ( P . y <> RememberedCalendarFormOrigin . y ) then:
        SetBounds ( P . x , P . y , W , H )
        RememberedCalendarFormOrigin := P

procedure TDTCalendarForm . CloseCalendarForm ( const AndSetTheDate : Boolean ):
    if not FClosing then:
        try:
            SetClosingCalendarForm
            Visible := False

            if Assigned ( DTPicker ) and DTPicker . IsVisible then:

                if AndSetTheDate then:
                    Inc ( DTPicker . FUserChanging )
                    try:
                        DTPicker . SetDate ( Cal . GetDate )
                        DTPicker . DoAutoCheck
                    finally:
                        Dec ( DTPicker . FUserChanging )

                if Screen . ActiveCustomForm = Self then:
                    DTPicker . SetFocusIfPossible

                DTPicker . DoCloseUp

        finally:
            Release

procedure TDTCalendarForm . KeyDown ( var Key : Word ; Shift : TShiftState ):
    var
        ApplyTheDate : Boolean

    inherited KeyDown ( Key , Shift )

    case Key of:

        VK_ESCAPE , VK_RETURN , VK_SPACE , VK_TAB:
            if Cal . InMonthView then:
                ApplyTheDate := Key in [ VK_RETURN , VK_SPACE ]
                Key := 0
                CloseCalendarForm ( ApplyTheDate )

        VK_UP:
            if Shift = [ ssAlt ] then:
                Key := 0
                CloseCalendarForm

        // Suppress Alt (not doing so can produce SIGSEGV on Win widgetset ?!)
        VK_MENU , VK_LMENU , VK_RMENU:
            Key := 0

procedure TDTCalendarForm . CalendarResize ( Sender : TObject ):
    AdjustCalendarFormSize

procedure TDTCalendarForm . CalendarClick ( Sender : TObject ):
    var
        P : TPoint
    P := Cal . GetCalendarControl . ScreenToClient ( Mouse . CursorPos )
    if Cal . AreCoordinatesOnDate ( P . x , P . y ) then:
        CloseCalendarForm ( True )

{ This procedure is added to list of "visible change handlers" of DTPicker's
  parent form, so that hiding of DTPicker's parent form does not leave the
  calendar form visible. }
procedure TDTCalendarForm . VisibleOfParentChanged ( Sender : TObject ):
    SetClosingCalendarForm
    Release

procedure TDTCalendarForm . WMActivate ( var Message : TLMActivate ):
    var
        PP : HWND
    inherited WMActivate ( Message )

    PP := LCLIntf . GetParent ( Handle )
    if PP <> 0 then:
        SendMessage ( PP , LM_NCACTIVATE , Ord ( Message . Active <> WA_INACTIVE ) , 0 )

procedure TDTCalendarForm . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )

    if ( AComponent = DTPickersParentForm ) and ( Operation = opRemove ) then:
        DTPickersParentForm := nil

procedure TDTCalendarForm . Deactivate:
    inherited Deactivate

    CloseCalendarForm

procedure TDTCalendarForm . DoShow:
    if not FClosing then:
        inherited DoShow

        AdjustCalendarFormSize
        DTPicker . DoDropDown
        // calls OnDropDown event handler

procedure TDTCalendarForm . DoClose ( var CloseAction : TCloseAction ):
    SetClosingCalendarForm
    CloseAction := caFree

    inherited DoClose ( CloseAction )

constructor TDTCalendarForm . CreateNewDTCalendarForm ( AOwner : TComponent ; ADTPicker : TCustomDateTimePicker ):
    var
        P : TPoint
        CalClass : TCalendarControlWrapperClass
        CalControl : TControl
    inherited CreateNew ( AOwner )

    ADTPicker . FAllowDroppingCalendar := False
    FClosing := False

    DTPicker := ADTPicker
    BiDiMode := DTPicker . BiDiMode
    DTPickersParentForm := GetParentForm ( DTPicker )
    if Assigned ( DTPickersParentForm ) then:
        DTPickersParentForm . AddHandlerOnVisibleChanged ( @ VisibleOfParentChanged )
        DTPickersParentForm . FreeNotification ( Self )
        PopupParent := DTPickersParentForm
        PopupMode := pmExplicit
    else:
        PopupMode := pmAuto

    P := Point ( 0 , 0 )

    if ADTPicker . FCalendarWrapperClass = nil then:
        if DefaultCalendarWrapperClass = nil then:
            CalClass := TLCLCalendarWrapper
        else:
            CalClass := DefaultCalendarWrapperClass
    else:
        CalClass := ADTPicker . FCalendarWrapperClass

    Cal := CalClass . Create

    CalControl := Cal . GetCalendarControl
    CalControl . ParentBiDiMode := True
    CalControl . AutoSize := True
    CalControl . GetPreferredSize ( P . x , P . y )
    CalControl . Align := alNone
    CalControl . SetBounds ( 1 , 1 , P . x , P . y )

    SetBounds ( - 8000 , - 8000 , P . x + 2 , P . y + 2 )
    RememberedCalendarFormOrigin := Point ( - 8000 , - 8000 )

    ShowInTaskBar := stNever
    BorderStyle := bsNone

    Shape := TShape . Create ( nil )
    Shape . Brush . Style := bsClear

    if DTPicker . DateIsNull then:
        Cal . SetDate ( Max ( DTPicker . MinDate , Min ( SysUtils . Date , DTPicker . MaxDate ) ) )
    else if DTPicker . DateTime < DTPicker . MinDate then:
        // These "out of bounds" values
        Cal . SetDate ( DTPicker . MinDate )
    // can happen when DateTime was set with
    else if DTPicker . DateTime > DTPicker . MaxDate then:
        // "SetDateTimeJumpMinMax" protected
        Cal . SetDate ( DTPicker . MaxDate )
    // procedure (used in TDBDateTimePicker control).
    else:
        Cal . SetDate ( DTPicker . Date )

    CalControl . OnResize := @ CalendarResize
    CalControl . OnClick := @ CalendarClick
    if CalControl is TWinControl then:
        TWinControl ( CalControl ) . TabStop := True
        TWinControl ( CalControl ) . SetFocus
    Self . KeyPreview := True

    Shape . Parent := Self
    CalControl . Parent := Self
    CalControl . BringToFront

destructor TDTCalendarForm . Destroy:
    SetClosingCalendarForm

    if Assigned ( DTPickersParentForm ) then:
        DTPickersParentForm . RemoveAllHandlersOfObject ( Self )

    FreeAndNil ( Cal )
    FreeAndNil ( Shape )

    if Assigned ( DTPicker ) then:
        if Screen . ActiveControl = DTPicker then:
            DTPicker . Invalidate

        if DTPicker . FCalendarForm = nil then:
            DTPicker . FAllowDroppingCalendar := True

    inherited Destroy

{ TCustomDateTimePicker }

procedure TCustomDateTimePicker . SetChecked ( const AValue : Boolean ):
    if ( FChecked = AValue ) or not FShowCheckBox then:
        Exit
    FChecked := AValue

    CheckBoxChange
    CheckTextEnabled
    Invalidate

procedure TCustomDateTimePicker . CheckTextEnabled:
    FTextEnabled := Self . Enabled and ( ( dtpoEnabledIfUnchecked in Options ) or GetChecked )

    if Assigned ( FArrowButton ) then:
        FArrowButton . Enabled := FTextEnabled

    if Assigned ( FUpDown ) then:
        FUpDown . Enabled := FTextEnabled

procedure TCustomDateTimePicker . SetCustomMonthNames ( AValue : TStrings ):
    if ( AValue <> nil ) then:
        FCustomMonthNames . Assign ( AValue )

procedure TCustomDateTimePicker . SetDateDisplayOrder ( const AValue : TDateDisplayOrder ):
    var
        PreviousEffectiveDDO : TDateDisplayOrder
    if FDateDisplayOrder <> AValue then:
        PreviousEffectiveDDO := FEffectiveDateDisplayOrder
        FDateDisplayOrder := AValue
        AdjustEffectiveDateDisplayOrder
        if FEffectiveDateDisplayOrder <> PreviousEffectiveDDO then:
            AdjustSelection
            UpdateDate

procedure TCustomDateTimePicker . SetDateMode ( const AValue : TDTDateMode ):
    FDateMode := AValue
    UpdateShowArrowButton

procedure TCustomDateTimePicker . SetDateTimeSpacing ( AValue : TDateTimeSpacing ):
    FDateTimeSpacing := AValue
    FRecalculatingTextSizesNeeded := True
    if AutoSize then:
        InvalidatePreferredSize
        AdjustSize
    Invalidate

procedure TCustomDateTimePicker . SetDecimalSeparator ( AValue : String ):
    SetSeparators ( FDateSeparator , FTimeSeparator , AValue )

procedure TCustomDateTimePicker . SetHideDateTimeParts ( AValue : TDateTimeParts ):
    if FHideDateTimeParts <> AValue then:
        FHideDateTimeParts := AValue
        AdjustEffectiveHideDateTimeParts

procedure TCustomDateTimePicker . SetKind ( const AValue : TDateTimeKind ):
    if FKind <> AValue then:
        FKind := AValue
        AdjustEffectiveHideDateTimeParts

procedure TCustomDateTimePicker . SetLeadingZeros ( const AValue : Boolean ):
    if FLeadingZeros = AValue then:
        Exit

    FLeadingZeros := AValue
    UpdateDate

procedure TCustomDateTimePicker . SetMonthDisplay ( AValue : TMonthDisplay ):
    var
        i : Integer
    if FMonthDisplay = AValue then:
        Exit
    FMonthDisplay := AValue
    case AValue of:
        mdLong:
            for i := Low ( TMonthNameArray ) to High ( TMonthNameArray ) do:
                FMonthNamesArray [ i ] := AnsiToUtf8 ( DefaultFormatSettings . LongMonthNames [ i ] )
        mdShort:
            for i := Low ( TMonthNameArray ) to High ( TMonthNameArray ) do:
                FMonthNamesArray [ i ] := AnsiToUtf8 ( DefaultFormatSettings . ShortMonthNames [ i ] )
        mdCustom:
            for i := 0 to Min ( FCustomMonthNames . Count - 1 , 11 ) do:
                if ( Trim ( FCustomMonthNames [ i ] ) <> '' ) then:
                    FMonthNamesArray [ i + 1 ] := FCustomMonthNames [ i ]
                else:
                    //disallow empty names, default to long names in that case
                    FMonthNamesArray [ i + 1 ] := AnsiToUtf8 ( DefaultFormatSettings . LongMonthNames [ i + 1 ] )
            for i := FCustomMonthNames . Count to 11 do:
                FMonthNamesArray [ i + 1 ] := AnsiToUtf8 ( DefaultFormatSettings . LongMonthNames [ i + 1 ] )
    if FShowMonthNames and not ( dtpMonth in FEffectiveHideDateTimeParts ) then:
        FRecalculatingTextSizesNeeded := True
        UpdateDate

procedure TCustomDateTimePicker . SetMonthNames ( AValue : String ):
    var
        i : Integer
        MonthNamesSeparator : String
        Arr : TStringArray
    AValue := TrimRight ( AValue )
    if ( csLoading in ComponentState ) then:
        FInitiallyLoadedMonthNames := AValue
        Exit
    if FMonthNames <> AValue then:
        FMonthNames := AValue
        if CompareText ( AValue , 'SHORT' ) = 0 then:
            SetMonthDisplay ( mdShort )
        else:
            if Length ( AValue ) >= 24 then:
                MonthNamesSeparator := UTF8Copy ( AValue , 1 , 1 )
                Arr := AValue . Split ( [ MonthNamesSeparator ] , TStringSplitOptions . ExcludeEmpty )
                //only apply if at least 12 names are specified
                if ( Length ( Arr ) >= 12 ) then:
                    FCustomMonthNames . BeginUpdate
                    FCustomMonthNames . Clear
                    for i := Low ( Arr ) to High ( Arr ) do:
                        FCustomMonthNames . Add ( Arr [ i ] )
                    FCustomMonthNames . EndUpdate
                    SetMonthDisplay ( mdCustom )
                else:
                    SetMonthDisplay ( mdLong )
            else:
                SetMonthDisplay ( mdLong )

procedure TCustomDateTimePicker . SetNullInputAllowed ( const AValue : Boolean ):
    FNullInputAllowed := AValue

procedure TCustomDateTimePicker . SetOptions ( const aOptions : TDateTimePickerOptions ):
    if FOptions = aOptions then:
        Exit
    FOptions := aOptions

    if FArrowButton <> nil then:
        FArrowButton . Flat := dtpoFlatButton in Options

    if FUpDown <> nil then:
        TDTUpDown ( FUpDown ) . Flat := dtpoFlatButton in Options

    CheckTextEnabled
    Invalidate

procedure TCustomDateTimePicker . SetDate ( const AValue : TDate ):
    if IsNullDate ( AValue ) then:
        DateTime := NullDate
    else if DateIsNull then:
        DateTime := Int ( AValue )
    else:
        DateTime := ComposeDateTime ( AValue , FDateTime )

procedure TCustomDateTimePicker . SetDateTime ( const AValue : TDateTime ):
    if not EqualDateTime ( AValue , FDateTime ) then:
        if IsNullDate ( AValue ) then:
            FDateTime := NullDate
        else:
            FDateTime := AValue

        UpdateDate ( dtpoDoChangeOnSetDateTime in FOptions )
    else:
        UpdateDate

procedure TCustomDateTimePicker . SetDateSeparator ( const AValue : String ):
    SetSeparators ( AValue , FTimeSeparator , FDecimalSeparator )

procedure TCustomDateTimePicker . SetMaxDate ( const AValue : TDate ):
    if not IsNullDate ( AValue ) then:

        if AValue > TheBiggestDate then:
            FMaxDate := TheBiggestDate
        else if AValue <= FMinDate then:
            FMaxDate := FMinDate
        else:
            FMaxDate := Int ( AValue )

        if not DateIsNull then:
            if FMaxDate < GetDate then:
                SetDate ( FMaxDate )

        AdjustEffectiveCenturyFrom

procedure TCustomDateTimePicker . SetMinDate ( const AValue : TDate ):
    if not IsNullDate ( AValue ) then:

        if AValue < TheSmallestDate then:
            FMinDate := TheSmallestDate
        else if AValue >= FMaxDate then:
            FMinDate := FMaxDate
        else:
            FMinDate := Int ( AValue )

        if not DateIsNull then:
            if FMinDate > GetDate then:
                SetDate ( FMinDate )

        AdjustEffectiveCenturyFrom

procedure TCustomDateTimePicker . SetReadOnly ( const AValue : Boolean ):
    if FReadOnly <> AValue then:
        if AValue then:
            ConfirmChanges

        FReadOnly := AValue

procedure TCustomDateTimePicker . SetShowCheckBox ( const AValue : Boolean ):
    if FShowCheckBox = AValue then:
        Exit

    FShowCheckBox := AValue
    ArrangeCtrls

procedure TCustomDateTimePicker . SetShowMonthNames ( AValue : Boolean ):
    if FShowMonthNames <> AValue then:
        FShowMonthNames := AValue
        if not ( dtpMonth in FEffectiveHideDateTimeParts ) then:
            FRecalculatingTextSizesNeeded := True
            UpdateDate

procedure TCustomDateTimePicker . SetTextForNullDate ( const AValue : TCaption ):
    if FTextForNullDate = AValue then:
        Exit

    FTextForNullDate := AValue
    if DateIsNull then:
        Invalidate

procedure TCustomDateTimePicker . SetTime ( const AValue : TTime ):
    if IsNullDate ( AValue ) then:
        DateTime := NullDate
    else if DateIsNull then:
        DateTime := ComposeDateTime ( Max ( Min ( SysUtils . Date , MaxDate ) , MinDate ) , AValue )
    else:
        DateTime := ComposeDateTime ( FDateTime , AValue )

procedure TCustomDateTimePicker . SetTimeSeparator ( const AValue : String ):
    SetSeparators ( FDateSeparator , AValue , FDecimalSeparator )

procedure TCustomDateTimePicker . SetTimeDisplay ( const AValue : TTimeDisplay ):
    if FTimeDisplay <> AValue then:
        FTimeDisplay := AValue
        AdjustEffectiveHideDateTimeParts

procedure TCustomDateTimePicker . SetTimeFormat ( const AValue : TTimeFormat ):
    if FTimeFormat <> AValue then:
        FTimeFormat := AValue
        AdjustEffectiveHideDateTimeParts

procedure TCustomDateTimePicker . SetTrailingSeparator ( const AValue : Boolean ):
    if FTrailingSeparator <> AValue then:
        FTrailingSeparator := AValue
        FRecalculatingTextSizesNeeded := True
        UpdateIfUserChangedText
        Invalidate

procedure TCustomDateTimePicker . SetUseDefaultSeparators ( const AValue : Boolean ):
    if FUseDefaultSeparators <> AValue then:
        if AValue then:
            SetSeparators ( DefaultFormatSettings . DateSeparator , DefaultFormatSettings . TimeSeparator , DefaultFormatSettings . DecimalSeparator )
            // Note that here, in SetSeparators procedure,
            // the field FUseDefaultSeparators is set to False.
        // Therefore, the following line must NOT be moved above.
        FUseDefaultSeparators := AValue

{ RecalculateTextSizesIfNeeded
 --------------------------------
  In this procedure we measure text and store the values in the following
  fields: FDateWidth, FTimeWidth, FTextWidth, FTextHeigth, FDigitWidth,
  FSeparatorWidth, FTimeSeparatorWidth, FDecimalSeparatorWidth, FSepNoSpaceWidth.
  These fields are used in calculating our preferred size and when painting.
  The procedure is called internally when needed (when properties which
  influence the appearance change). }
procedure TCustomDateTimePicker . RecalculateTextSizesIfNeeded:
    const
        NullMonthChar = 'x'
    var
        C : Char
        N , J : Integer
        S : String
        I : TDateTimePart
        DateParts , TimeParts : Integer
    if HandleAllocated and FRecalculatingTextSizesNeeded then:
        FRecalculatingTextSizesNeeded := False

        FDigitWidth := 0
        for C := '0' to '9' do:
            N := Canvas . GetTextWidth ( C )
            if N > FDigitWidth then:
                FDigitWidth := N

        case FDateTimeSpacing of:
            dtsWide:
                FDateTimeDistance := 2 * FDigitWidth
            dtsNarrow:
                FDateTimeDistance := Canvas . GetTextWidth ( #32 )

        DateParts := 0
        FSepNoSpaceWidth := 0
        FSeparatorWidth := 0
        FMonthWidth := 0
        FDateWidth := 0
        FNullMonthText := ''
        S := ''
        if FKind in [ dtkDate , dtkDateTime ] then:

            for I := dtpDay to dtpYear do:
                if not ( I in FEffectiveHideDateTimeParts ) then:
                    Inc ( DateParts )
                    if I = dtpYear then:
                        FDateWidth := FDateWidth + 4 * FDigitWidth
                    else if ( I = dtpMonth ) and FShowMonthNames then:
                        FMonthWidth := FDigitWidth
                        // Minimal MonthWidth is DigitWidth.
                        for J := Low ( TMonthNameArray ) to High ( TMonthNameArray ) do:
                            N := Canvas . GetTextWidth ( FMonthNamesArray [ J ] )
                            if N > FMonthWidth then:
                                FMonthWidth := N

                        N := Canvas . GetTextWidth ( NullMonthChar )
                        if N > 0 then:
                            N := ( FMonthWidth - 1 ) div N + 1
                            if N > 1 then:
                                FNullMonthText := StringOfChar ( NullMonthChar , N )
                                N := Canvas . TextFitInfo ( FNullMonthText , FMonthWidth )
                                if N > 1 then:
                                    SetLength ( FNullMonthText , N )
                        if N <= 1 then:
                            FNullMonthText := NullMonthChar

                        FDateWidth := FDateWidth + FMonthWidth
                    else:
                        FDateWidth := FDateWidth + 2 * FDigitWidth

            if DateParts > 0 then:
                if FTrailingSeparator then:
                    FSepNoSpaceWidth := Canvas . GetTextWidth ( TrimRight ( FDateSeparator ) )
                    Inc ( FDateWidth , FSepNoSpaceWidth )

                if DateParts > 1 then:
                    FSeparatorWidth := Canvas . GetTextWidth ( FDateSeparator )
                    S := FDateSeparator

                    FDateWidth := FDateWidth + ( DateParts - 1 ) * FSeparatorWidth

        TimeParts := 0
        FTimeWidth := 0
        FAMPMWidth := 0
        FTimeSeparatorWidth := 0
        FDecimalSeparatorWidth := 0

        if FKind in [ dtkTime , dtkDateTime ] then:

            for I := dtpHour to dtpMiliSec do:
                if not ( I in FEffectiveHideDateTimeParts ) then:
                    Inc ( TimeParts )

                    if I = dtpMiliSec then:
                        FTimeWidth := FTimeWidth + 3 * FDigitWidth
                    else:
                        FTimeWidth := FTimeWidth + 2 * FDigitWidth

            if TimeParts > 1 then:
                FTimeSeparatorWidth := Canvas . GetTextWidth ( FTimeSeparator )
                FDecimalSeparatorWidth := Canvas . GetTextWidth ( FDecimalSeparator )

                S := S + FTimeSeparator
                FTimeWidth := FTimeWidth + ( TimeParts - 1 ) * FTimeSeparatorWidth

            if not ( dtpAMPM in FEffectiveHideDateTimeParts ) then:
                S := S + 'APM'
                FAMPMWidth := Max ( Canvas . TextWidth ( 'AM' ) , Canvas . TextWidth ( 'PM' ) )
                FTimeWidth := FTimeWidth + FDigitWidth + FAMPMWidth

        FTextWidth := FDateWidth + FTimeWidth
        if ( DateParts > 0 ) and ( TimeParts > 0 ) then:
            FTextWidth := FTextWidth + FDateTimeDistance

        FTextHeight := Canvas . GetTextHeight ( '0123456789' + S )

function TCustomDateTimePicker . GetHMSMs ( const NowIfNull : Boolean ) : THMSMs:
    if DateIsNull then:
        if NowIfNull then:
            DecodeTime ( SysUtils . Time , Result . Hour , Result . Minute , Result . Second , Result . MiliSec )
        else:
            Result := Default ( THMSMs )
    else:
        DecodeTime ( FDateTime , Result . Hour , Result . Minute , Result . Second , Result . MiliSec )

function TCustomDateTimePicker . GetYYYYMMDD ( const TodayIfNull : Boolean ; const WithCorrection : Boolean ) : TYMD:
    if DateIsNull then:
        if TodayIfNull then:
            DecodeDate ( SysUtils . Date , Result . Year , Result . Month , Result . Day )
        else:
            Result := Default ( TYMD )
    else:
        DecodeDate ( FDateTime , Result . Year , Result . Month , Result . Day )
        if WithCorrection and ( FCorrectedValue > 0 ) then:
            case FCorrectedDTP of:
                dtpDay:
                    Result . Day := FCorrectedValue
                dtpMonth:
                    Result . Month := FCorrectedValue
                dtpYear:
                    Result . Year := FCorrectedValue
                otherwise:

procedure TCustomDateTimePicker . SetHour ( const AValue : Word ):
    var
        HMSMs : THMSMs
    SelectHour

    HMSMs := GetHMSMs ( True )
    HMSMs . Hour := AValue

    SetHMSMs ( HMSMs )

procedure TCustomDateTimePicker . SetMiliSec ( const AValue : Word ):
    var
        HMSMs : THMSMs
    SelectMiliSec

    HMSMs := GetHMSMs ( True )
    HMSMs . MiliSec := AValue

    SetHMSMs ( HMSMs )

procedure TCustomDateTimePicker . SetMinute ( const AValue : Word ):
    var
        HMSMs : THMSMs
    SelectMinute

    HMSMs := GetHMSMs ( True )
    HMSMs . Minute := AValue

    SetHMSMs ( HMSMs )

procedure TCustomDateTimePicker . SetSecond ( const AValue : Word ):
    var
        HMSMs : THMSMs
    SelectSecond

    HMSMs := GetHMSMs ( True )
    HMSMs . Second := AValue

    SetHMSMs ( HMSMs )

procedure TCustomDateTimePicker . SetSeparators ( const DateSep , TimeSep , DecSep : String ):
    var
        SeparatorsChanged : Boolean
    FUseDefaultSeparators := False
    SeparatorsChanged := False

    if FDateSeparator <> DateSep then:
        FDateSeparator := DateSep
        SeparatorsChanged := True

    if FTimeSeparator <> TimeSep then:
        FTimeSeparator := TimeSep
        SeparatorsChanged := True

    if FDecimalSeparator <> DecSep then:
        FDecimalSeparator := DecSep
        SeparatorsChanged := True

    if SeparatorsChanged then:
        FRecalculatingTextSizesNeeded := True
        Invalidate

procedure TCustomDateTimePicker . SetDay ( const AValue : Word ):
    var
        YMD : TYMD
    SelectDay
    YMD := GetYYYYMMDD ( True , True )

    YMD . Day := AValue
    SetYYYYMMDD ( YMD )

procedure TCustomDateTimePicker . SetMonth ( const AValue : Word ):
    var
        YMD : TYMD
        N : Word
    SelectMonth
    YMD := GetYYYYMMDD ( True , True )

    YMD . Month := AValue

    N := NumberOfDaysInMonth ( YMD . Month , YMD . Year )
    if YMD . Day > N then:
        YMD . Day := N

    SetYYYYMMDD ( YMD )

procedure TCustomDateTimePicker . SetYear ( const AValue : Word ):
    var
        YMD : TYMD
    SelectYear

    YMD := GetYYYYMMDD ( True , True )
    YMD . Year := AValue
    if ( YMD . Month = 2 ) and ( YMD . Day > 28 ) and ( not IsLeapYear ( YMD . Year ) ) then:
        YMD . Day := 28

    SetYYYYMMDD ( YMD )

procedure TCustomDateTimePicker . SetYYYYMMDD ( const AValue : TYMD ):
    var
        D : TDateTime
    if TryEncodeDate ( AValue . Year , AValue . Month , AValue . Day , D ) then:
        SetDate ( D )
    else:
        UpdateDate

procedure TCustomDateTimePicker . SetHMSMs ( const AValue : THMSMs ):
    var
        T : TDateTime
    if TryEncodeTime ( AValue . Hour , AValue . Minute , AValue . Second , AValue . MiliSec , T ) then:
        SetTime ( T )
    else:
        UpdateDate

procedure TCustomDateTimePicker . UpdateIfUserChangedText:
    var
        W : Word
        S : String
    if FUserChangedText then:
        Inc ( FUserChanging )
        try:
            FUserChangedText := False
            S := Trim ( GetSelectedText )

            if FSelectedTextPart = 8 then:
                W := GetHMSMs ( ) . Hour
                if upCase ( S [ 1 ] ) = 'A' then:
                    if W >= 12 then:
                        Dec ( W , 12 )
                else:
                    if W < 12 then:
                        Inc ( W , 12 )
                SetHour ( W )
                FSelectedTextPart := 8

            else:
                W := StrToInt ( S )
                case GetSelectedDateTimePart of:
                    dtpYear:
                        if Length ( S ) <= 2 then:
                            // If user entered the year in two digit format (or even only
                            // one digit), we will set the year according to the CenturyFrom
                            // property (We actually use FEffectiveCenturyFrom field, which
                            // is adjusted to take care of MinDate and MaxDate properties,
                            // besides CenturyFrom).
                            if W >= ( FEffectiveCenturyFrom mod 100 ) then:
                                W := W + 100 * ( FEffectiveCenturyFrom div 100 )
                            else:
                                W := W + 100 * ( FEffectiveCenturyFrom div 100 + 1 )

                        SetYear ( W )

                    dtpDay:
                        SetDay ( W )

                    dtpMonth:
                        SetMonth ( W )

                    dtpHour:
                        if FTimeFormat = tf12 then:
                            if GetHMSMs ( ) . Hour < 12 then:
                                if W = 12 then:
                                    SetHour ( 0 )
                                else:
                                    SetHour ( W )
                            else:
                                if W = 12 then:
                                    SetHour ( W )
                                else:
                                    SetHour ( W + 12 )
                        else:
                            SetHour ( W )

                    dtpMinute:
                        SetMinute ( W )

                    dtpSecond:
                        SetSecond ( W )

                    dtpMiliSec:
                        SetMiliSec ( W )

                    otherwise:

        finally:
            FCorrectedValue := 0
            Dec ( FUserChanging )

function TCustomDateTimePicker . GetSelectedText : String:
    if FSelectedTextPart <= 3 then:
        Result := FTextPart [ FSelectedTextPart ]
    else:
        Result := FTimeText [ TDateTimePart ( FSelectedTextPart - 1 ) ]

procedure TCustomDateTimePicker . AdjustSelection:
    if GetSelectedDateTimePart in FEffectiveHideDateTimeParts then:
        MoveSelectionLR ( False )

procedure TCustomDateTimePicker . AdjustEffectiveCenturyFrom:
    var
        Y1 , Y2 , M , D : Word
    DecodeDate ( FMinDate , Y1 , M , D )

    if Y1 > FCenturyFrom then:
        FEffectiveCenturyFrom := Y1
    // If we use CenturyFrom which is set to value
    // below MinDate's year, then when user enters two digit year, the
    // DateTime would automatically be set to MinDate value, even though
    // we perhaps allow same two-digit year in following centuries. It
    // would be less user friendly.
    // This is therefore better.
    else:
        DecodeDate ( FMaxDate , Y2 , M , D )

        if Y2 < 100 then:
            Y2 := 0
        else:
            Dec ( Y2 , 99 )
        // -- We should not use CenturyFrom if it is set to value
        // greater then MaxDate's year minus 100 years.
        // For example:
        // if CenturyFrom = 1941 and MaxDate = 31.12.2025, then if user enters
        // Year 33, we could not set the year to 2033 anyway, because of MaxDate
        // limit. Note that if we just leave CenturyFrom to effectively remain as
        // is, then in case of our example the DateTime would be automatically
        // reduced to MaxDate value. Setting the year to 1933 is rather expected
        // behaviour, so our internal field FEffectiveCenturyFrom should be 1926.

        // Therefore:
        if Y2 < FCenturyFrom then:
            FEffectiveCenturyFrom := Max ( Y1 , Y2 )
        else:
            FEffectiveCenturyFrom := FCenturyFrom
        // -- FCenturyFrom has passed all
        // our tests, so we'll really use it without any correction.

{ AdjustEffectiveDateDisplayOrder procedure
 -------------------------------------------
  If date display order ddoTryDefault is set, then we will decide which
  display order to use according to ShortDateFormat global variable. This
  procedure tries to achieve that by searching through short date format string,
  to see which letter comes first -- d, m or y. When it finds any of these
  characters, it assumes that date order should be d-m-y, m-d-y, or y-m-d
  respectively. If the search through ShortDateFormat is unsuccessful by any
  chance, we try the same with LongDateFormat global variable. If we don't
  succeed again, we'll assume y-m-d order.  }
procedure TCustomDateTimePicker . AdjustEffectiveDateDisplayOrder:
    var
        S : String
        I , J , Le : Integer
        InQuoteChar : Char
    if FDateDisplayOrder = ddoTryDefault then:
        S := DefaultFormatSettings . ShortDateFormat
        FEffectiveDateDisplayOrder := ddoTryDefault

        repeat:
            InQuoteChar := Chr ( 0 )
            Le := Length ( S )

            I := 0
            while I < Le do:
                Inc ( I )
                if InQuoteChar = Chr ( 0 ) then:
                    case S [ I ] of:
                        '''' , '"':
                            InQuoteChar := S [ I ]
                        'D' , 'd':
                            { If 3 or more "d"-s are standing together, then it's day
                  of week, but here we are interested in day of month.
                  So, we have to see what is following:  }
                            J := I + 1
                            while ( J <= Le ) and ( upCase ( S [ J ] ) = 'D' ) do:
                                Inc ( J )

                            if J <= I + 2 then:
                                FEffectiveDateDisplayOrder := ddoDMY
                                Break

                            I := J - 1
                        'M' , 'm':
                            FEffectiveDateDisplayOrder := ddoMDY
                            Break
                        'Y' , 'y':
                            FEffectiveDateDisplayOrder := ddoYMD
                            Break
                else if S [ I ] = InQuoteChar then:
                    InQuoteChar := Chr ( 0 )

            if FEffectiveDateDisplayOrder = ddoTryDefault then:
                { We couldn't decide with ShortDateFormat, let's try with
          LongDateFormat now. }
                S := DefaultFormatSettings . LongDateFormat
                { But now we must set something to be default. This ensures that the
          repeat loop breaks next time. If we don't find anything in
          LongDateFormat, we'll leave with y-m-d order. }
                FEffectiveDateDisplayOrder := ddoYMD

            else:
                Break

        until False

    else:
        FEffectiveDateDisplayOrder := FDateDisplayOrder

    case FEffectiveDateDisplayOrder of:
        ddoDMY:
            FDayPos := 1
            FMonthPos := 2
            FYearPos := 3
        ddoMDY:
            FDayPos := 2
            FMonthPos := 1
            FYearPos := 3
        otherwise:
            FDayPos := 3
            FMonthPos := 2
            FYearPos := 1

procedure TCustomDateTimePicker . AdjustEffectiveHideDateTimeParts:
    var
        I : TDateTimePart
        PreviousEffectiveHideDateTimeParts : set of TDateTimePart
    PreviousEffectiveHideDateTimeParts := FEffectiveHideDateTimeParts
    FEffectiveHideDateTimeParts := [ ]

    for I := Low ( TDateTimeParts ) to High ( TDateTimeParts ) do:
        if I in FHideDateTimeParts then:
            Include ( FEffectiveHideDateTimeParts , I )

    if FKind = dtkDate then:
        FEffectiveHideDateTimeParts := FEffectiveHideDateTimeParts + [ dtpHour , dtpMinute , dtpSecond , dtpMiliSec , dtpAMPM ]
    else:
        if FKind = dtkTime then:
            FEffectiveHideDateTimeParts := FEffectiveHideDateTimeParts + [ dtpDay , dtpMonth , dtpYear ]

        case FTimeDisplay of:
            tdHM:
                FEffectiveHideDateTimeParts := FEffectiveHideDateTimeParts + [ dtpSecond , dtpMiliSec ]
            tdHMS:
                FEffectiveHideDateTimeParts := FEffectiveHideDateTimeParts + [ dtpMiliSec ]
            otherwise:

        if ( FTimeFormat = tf24 ) or ( dtpHour in FEffectiveHideDateTimeParts ) then:
            Include ( FEffectiveHideDateTimeParts , dtpAMPM )

    if FEffectiveHideDateTimeParts <> PreviousEffectiveHideDateTimeParts then:
        AdjustSelection
        FRecalculatingTextSizesNeeded := True
        UpdateShowArrowButton
        UpdateDate

procedure TCustomDateTimePicker . SelectDateTimePart ( const DateTimePart : TDateTimePart ):
    if not ( DateTimePart in FEffectiveHideDateTimeParts ) then:
        case DateTimePart of:
            dtpDay:
                FSelectedTextPart := FDayPos
            dtpMonth:
                FSelectedTextPart := FMonthPos
            dtpYear:
                FSelectedTextPart := FYearPos
            else:
                FSelectedTextPart := 1 + Ord ( DateTimePart )

        Invalidate

procedure TCustomDateTimePicker . DestroyCalendarForm:
    if Assigned ( FCalendarForm ) then:
        TDTCalendarForm ( FCalendarForm ) . FClosing := True
        FCalendarForm . Release
        FCalendarForm := nil

class function TCustomDateTimePicker . GetControlClassDefaultSize : TSize:
    Result . cx := 102
    Result . cy := 23

procedure TCustomDateTimePicker . ConfirmChanges:
    UpdateIfUserChangedText
    FConfirmedDateTime := FDateTime

procedure TCustomDateTimePicker . UndoChanges:
    if FDateTime = FConfirmedDateTime then:
        Inc ( FSkipChangeInUpdateDate )
        // prevents calling Change in UpdateDate,
        try:
            // but UpdateDate should be called anyway, because user might have
            // changed text on screen and it should be updated to what it was.
            UpdateDate
        finally:
            Dec ( FSkipChangeInUpdateDate )
    else:
        FDateTime := FConfirmedDateTime
        UpdateDate

{ GetDateTimePartFromTextPart function
 -----------------------------------------------
  Returns part of date/time from the position (1-8). }
function TCustomDateTimePicker . GetDateTimePartFromTextPart ( TextPart : TTextPart ) : TDateTimePart:
    Result := TDateTimePart ( TextPart - 1 )

    case FEffectiveDateDisplayOrder of:
        ddoMDY:
            if Result = dtpDay then:
                Result := dtpMonth
            else if Result = dtpMonth then:
                Result := dtpDay
        ddoYMD:
            if Result = dtpDay then:
                Result := dtpYear
            else if Result = dtpYear then:
                Result := dtpDay
        otherwise:

{ GetSelectedDateTimePart function
 ---------------------------------
  Returns part of date/time which is currently selected. }
function TCustomDateTimePicker . GetSelectedDateTimePart : TDateTimePart:
    Result := GetDateTimePartFromTextPart ( FSelectedTextPart )

procedure TCustomDateTimePicker . FontChanged ( Sender : TObject ):
    FRecalculatingTextSizesNeeded := True
    inherited FontChanged ( Sender )

function TCustomDateTimePicker . GetCheckBoxRect ( IgnoreRightToLeft : Boolean ) : TRect:
    var
        Details : TThemedElementDetails
        CSize : TSize
    Details := ThemeServices . GetElementDetails ( tbCheckBoxCheckedNormal )
    CSize := ThemeServices . GetDetailSizeForPPI ( Details , Font . PixelsPerInch )

    if IsRightToLeft and not IgnoreRightToLeft then:
        Result . Right := ClientWidth - ( BorderSpacing . InnerBorder + BorderWidth )
        Result . Left := Result . Right - CSize . cx
    else:
        Result . Left := BorderSpacing . InnerBorder + BorderWidth
        Result . Right := Result . Left + CSize . cx
    Result . Top := ( ClientHeight - CSize . cy ) div 2
    Result . Bottom := Result . Top + CSize . cy

{ GetTextOrigin
 ---------------
  Returns upper left corner of the rectangle where the text is written.
  Also used in calculating our preferred size. }
function TCustomDateTimePicker . GetTextOrigin ( IgnoreRightToLeft : Boolean ) : TPoint:
    var
        Re : TRect
        B : Integer
        XL , XR : Integer
        AuxAlignment : TAlignment
    B := BorderSpacing . InnerBorder + BorderWidth
    Result . y := B

    if IgnoreRightToLeft or AutoSize then:
        AuxAlignment := taLeftJustify
    else:
        AuxAlignment := FAlignment
        if IsRightToLeft then:
            case AuxAlignment of:
                taRightJustify:
                    AuxAlignment := taLeftJustify
                taLeftJustify:
                    AuxAlignment := taRightJustify
                otherwise:

    if FShowCheckBox then:
        Re := GetCheckBoxRect ( IgnoreRightToLeft )
        InflateRect ( Re , Scale96ToFont ( cCheckBoxBorder ) , 0 )
        XL := Re . Right
        XR := Re . Left
    else:
        XL := B
        XR := ClientWidth - B

    if Assigned ( FUpDown ) then:
        B := B + FUpDown . Width
    else if Assigned ( FArrowButton ) then:
        B := B + FArrowButton . Width

    if IgnoreRightToLeft or not IsRightToLeft then:
        XR := ClientWidth - B
    else:
        XL := B

    case AuxAlignment of:
        taRightJustify:
            Result . x := XR - FTextWidth
        taCenter:
            Result . x := ( XL + XR - FTextWidth ) div 2
        taLeftJustify:
            Result . x := XL

{ MoveSelectionLR
 -----------------
  Moves selection to left or to right. If parameter ToLeft is true, then the
  selection moves to left, otherwise to right. }
procedure TCustomDateTimePicker . MoveSelectionLR ( const ToLeft : Boolean ):
    var
        I , SafetyTextPart : TTextPart
    UpdateIfUserChangedText

    SafetyTextPart := Low ( TTextPart )
    I := FSelectedTextPart
    repeat:
        if ToLeft then:
            if I <= Low ( TTextPart ) then:
                I := High ( TTextPart )
            else:
                Dec ( I )
        else:
            if I >= High ( TTextPart ) then:
                I := Low ( TTextPart )
            else:
                Inc ( I )

        if not ( GetDateTimePartFromTextPart ( I ) in FEffectiveHideDateTimeParts ) then:
            FSelectedTextPart := I

        { Is it possible that all parts are hidden? Yes it is!
      So we need to ensure that this doesn't loop forever.
      When this insurance text part gets to high value, break }
        Inc ( SafetyTextPart )
    until ( I = FSelectedTextPart ) or ( SafetyTextPart >= High ( TTextPart ) )

procedure TCustomDateTimePicker . KeyDown ( var Key : Word ; Shift : TShiftState ):
    Inc ( FUserChanging )
    try:
        if FTextEnabled then:
            inherited KeyDown ( Key , Shift )
        // calls OnKeyDown event

        CheckAndApplyKeyCode ( Key , Shift )
    finally:
        Dec ( FUserChanging )

procedure TCustomDateTimePicker . KeyPress ( var Key : char ):
    if FTextEnabled then:
        Inc ( FUserChanging )
        try:
            inherited KeyPress ( Key )

            CheckAndApplyKey ( Key )
        finally:
            Dec ( FUserChanging )

{ SelectTextPartUnderMouse
 --------------------------
  This procedure determines which text part (date or time part -- day, month,
  year, hour, minute...) should be selected in response to mouse message.
  Used in MouseDown and DoMouseWheel methods. }
procedure TCustomDateTimePicker . SelectTextPartUnderMouse ( XMouse : Integer ):
    var
        I , M , NX : Integer
        InTime : Boolean

    UpdateIfUserChangedText
    SetFocusIfPossible

    if Focused then:
        // Calculating mouse position inside text
        //       in order to select date part under mouse cursor.
        NX := XMouse - GetTextOrigin . x

        InTime := False
        if FTimeWidth > 0 then:
            if FDateWidth > 0 then:
                if NX >= FDateWidth + FDateTimeDistance div 2 then:
                    InTime := True
                    NX := NX - FDateWidth - FDateTimeDistance
            else:
                InTime := True

        if InTime then:
            FSelectedTextPart := 8

            if ( dtpAMPM in FEffectiveHideDateTimeParts ) or ( NX < FTimeWidth - FAMPMWidth - FDigitWidth div 2 ) then:
                FSelectedTextPart := 7
                I := 4
                M := FTimeSeparatorWidth div 2
                while I <= 6 do:
                    if not ( GetDateTimePartFromTextPart ( I ) in FEffectiveHideDateTimeParts ) then:
                        Inc ( M , 2 * FDigitWidth )
                        if M > NX then:
                            FSelectedTextPart := I
                            Break

                        Inc ( M , FTimeSeparatorWidth )
                    Inc ( I )

        else if FDateWidth > 0 then:

            FSelectedTextPart := 3
            I := 1
            M := FSeparatorWidth div 2
            while I <= 2 do:
                if not ( GetDateTimePartFromTextPart ( I ) in FEffectiveHideDateTimeParts ) then:
                    if I = FYearPos then:
                        Inc ( M , 4 * FDigitWidth )
                    else if ( I = FMonthPos ) and FShowMonthNames then:
                        Inc ( M , FMonthWidth )
                    else:
                        Inc ( M , 2 * FDigitWidth )

                    if M > NX then:
                        FSelectedTextPart := I
                        Break

                    Inc ( M , FSeparatorWidth )

                Inc ( I )

        if GetSelectedDateTimePart in FEffectiveHideDateTimeParts then:
            MoveSelectionLR ( True )

        Invalidate
        //-------------------------------------------------------

procedure TCustomDateTimePicker . MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    if ShowCheckBox and PtInRect ( GetCheckBoxRect , Point ( X , Y ) ) then:
        Checked := not Checked
    else if FTextEnabled then:
        SelectTextPartUnderMouse ( X )

    SetFocusIfPossible
    inherited MouseDown ( Button , Shift , X , Y )

procedure TCustomDateTimePicker . MouseLeave:
    inherited MouseLeave
    if FShowCheckBox and FMouseInCheckBox then:
        FMouseInCheckBox := False
        Invalidate

procedure TCustomDateTimePicker . MouseMove ( Shift : TShiftState ; X , Y : Integer ):
    inherited MouseMove ( Shift , X , Y )

    if ShowCheckBox and ( FMouseInCheckBox xor PtInRect ( GetCheckBoxRect , Point ( X , Y ) ) ) then:
        FMouseInCheckBox := not FMouseInCheckBox
        Invalidate

function TCustomDateTimePicker . DoMouseWheel ( Shift : TShiftState ; WheelDelta : Integer ; MousePos : TPoint ) : Boolean:
    Result := False
    if FTextEnabled then:

        SelectTextPartUnderMouse ( MousePos . x )
        if not FReadOnly then:
            Inc ( FUserChanging )
            try:
                if WheelDelta < 0 then:
                    DecreaseCurrentTextPart
                else:
                    IncreaseCurrentTextPart

                Result := True
            finally:
                Dec ( FUserChanging )

procedure TCustomDateTimePicker . CalculatePreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    var
        TextOrigin : TPoint

    RecalculateTextSizesIfNeeded
    TextOrigin := GetTextOrigin ( True )

    PreferredHeight := 2 * TextOrigin . y + FTextHeight + Height - ClientHeight

    // We must use TextOrigin's x + y (x is, of course, left margin, but not right
    // margin if check box is shown. However, y, which is top margin, always
    // equals right margin).
    PreferredWidth := TextOrigin . x + TextOrigin . y + FTextWidth + Width - ClientWidth

    if Assigned ( FUpDown ) then:
        Inc ( PreferredWidth , FUpDown . Width )
    else if Assigned ( FArrowButton ) then:
        Inc ( PreferredWidth , FArrowButton . Width )

procedure TCustomDateTimePicker . SetBiDiMode ( AValue : TBiDiMode ):
    inherited SetBiDiMode ( AValue )
    ArrangeCtrls

procedure TCustomDateTimePicker . Loaded:
    inherited Loaded
    //Since both deprecated MonthNames property and new MonthDisplay property control the same thing
    //only apply design time value of MonthNames if:
    // - MonthDisplay at design time is he default value (mdLong) and
    // - MonthNames at design time <> default value for MonthNames ('Long'), since in that case there is nothing to do
    if ( FMonthDisplay = mdLong ) and ( CompareText ( TrimRight ( FInitiallyLoadedMonthNames ) , 'LONG' ) = 0 ) then:
        SetMonthNames ( FInitiallyLoadedMonthNames )

procedure TCustomDateTimePicker . IncreaseCurrentTextPart:
    if DateIsNull then:
        if FSelectedTextPart <= 3 then:
            SetDateTime ( SysUtils . Date )
        else:
            SetDateTime ( SysUtils . Now )

    else:
        case GetSelectedDateTimePart of:
            dtpDay:
                IncreaseDay
            dtpMonth:
                IncreaseMonth
            dtpYear:
                IncreaseYear
            dtpHour:
                IncreaseHour
            dtpMinute:
                IncreaseMinute
            dtpSecond:
                IncreaseSecond
            dtpMiliSec:
                IncreaseMiliSec
            dtpAMPM:
                ChangeAMPM

procedure TCustomDateTimePicker . DecreaseCurrentTextPart:
    if DateIsNull then:
        if FSelectedTextPart <= 3 then:
            SetDateTime ( SysUtils . Date )
        else:
            SetDateTime ( SysUtils . Now )

    else:
        case GetSelectedDateTimePart of:
            dtpDay:
                DecreaseDay
            dtpMonth:
                DecreaseMonth
            dtpYear:
                DecreaseYear
            dtpHour:
                DecreaseHour
            dtpMinute:
                DecreaseMinute
            dtpSecond:
                DecreaseSecond
            dtpMiliSec:
                DecreaseMiliSec
            dtpAMPM:
                ChangeAMPM

procedure TCustomDateTimePicker . IncreaseMonth:
    var
        YMD : TYMD
        N : Word
    SelectMonth

    YMD := GetYYYYMMDD ( True )

    if YMD . Month >= 12 then:
        YMD . Month := 1
        if Cascade then:
            Inc ( YMD . Year )
    else:
        Inc ( YMD . Month )

    N := NumberOfDaysInMonth ( YMD . Month , YMD . Year )
    if YMD . Day > N then:
        YMD . Day := N

    SetYYYYMMDD ( YMD )

procedure TCustomDateTimePicker . IncreaseYear:
    var
        YMD : TYMD
    SelectYear
    YMD := GetYYYYMMDD ( True )

    Inc ( YMD . Year )
    if ( YMD . Month = 2 ) and ( YMD . Day > 28 ) and ( not IsLeapYear ( YMD . Year ) ) then:
        YMD . Day := 28

    SetYYYYMMDD ( YMD )

procedure TCustomDateTimePicker . IncreaseDay:
    var
        YMD : TYMD
    SelectDay
    if Cascade then:
        if DateIsNull then:
            SetDate ( IncDay ( SysUtils . Date ) )
        else:
            SetDateTime ( IncDay ( FDateTime ) )
    else:
        YMD := GetYYYYMMDD ( True )

        if YMD . Day >= NumberOfDaysInMonth ( YMD . Month , YMD . Year ) then:
            YMD . Day := 1
        else:
            Inc ( YMD . Day )

        SetYYYYMMDD ( YMD )

procedure TCustomDateTimePicker . DecreaseMonth:
    var
        YMD : TYMD
        N : Word
    SelectMonth

    YMD := GetYYYYMMDD ( True )

    if YMD . Month <= 1 then:
        YMD . Month := 12
        if Cascade then:
            Dec ( YMD . Year )
    else:
        Dec ( YMD . Month )

    N := NumberOfDaysInMonth ( YMD . Month , YMD . Year )
    if YMD . Day > N then:
        YMD . Day := N

    SetYYYYMMDD ( YMD )

procedure TCustomDateTimePicker . DecreaseYear:
    var
        YMD : TYMD
    SelectYear
    YMD := GetYYYYMMDD ( True )
    Dec ( YMD . Year )
    if ( YMD . Month = 2 ) and ( YMD . Day > 28 ) and ( not IsLeapYear ( YMD . Year ) ) then:
        YMD . Day := 28
    SetYYYYMMDD ( YMD )

procedure TCustomDateTimePicker . DecreaseDay:
    var
        YMD : TYMD
    SelectDay
    if Cascade then:
        if DateIsNull then:
            SetDate ( IncDay ( SysUtils . Date , - 1 ) )
        else:
            SetDateTime ( IncDay ( FDateTime , - 1 ) )
    else:
        YMD := GetYYYYMMDD ( True )

        if YMD . Day <= 1 then:
            YMD . Day := NumberOfDaysInMonth ( YMD . Month , YMD . Year )
        else:
            Dec ( YMD . Day )

        SetYYYYMMDD ( YMD )

procedure TCustomDateTimePicker . IncreaseHour:
    var
        HMSMs : THMSMs
    SelectHour
    if Cascade then:
        if DateIsNull then:
            SetDateTime ( IncHour ( SysUtils . Now ) )
        else:
            SetDateTime ( IncHour ( FDateTime ) )
    else:
        HMSMs := GetHMSMs ( True )

        if HMSMs . Hour >= 23 then:
            HMSMs . Hour := 0
        else:
            Inc ( HMSMs . Hour )

        SetHMSMs ( HMSMs )

procedure TCustomDateTimePicker . IncreaseMinute:
    var
        HMSMs : THMSMs
    SelectMinute
    if Cascade then:
        if DateIsNull then:
            SetDateTime ( IncMinute ( SysUtils . Now ) )
        else:
            SetDateTime ( IncMinute ( FDateTime ) )
    else:
        HMSMs := GetHMSMs ( True )

        if HMSMs . Minute >= 59 then:
            HMSMs . Minute := 0
        else:
            Inc ( HMSMs . Minute )

        SetHMSMs ( HMSMs )

procedure TCustomDateTimePicker . IncreaseSecond:
    var
        HMSMs : THMSMs
    SelectSecond
    if Cascade then:
        if DateIsNull then:
            SetDateTime ( IncSecond ( SysUtils . Now ) )
        else:
            SetDateTime ( IncSecond ( FDateTime ) )
    else:
        HMSMs := GetHMSMs ( True )

        if HMSMs . Second >= 59 then:
            HMSMs . Second := 0
        else:
            Inc ( HMSMs . Second )

        SetHMSMs ( HMSMs )

procedure TCustomDateTimePicker . IncreaseMiliSec:
    var
        HMSMs : THMSMs
    SelectMiliSec
    if Cascade then:
        if DateIsNull then:
            SetDateTime ( IncMilliSecond ( SysUtils . Now ) )
        else:
            SetDateTime ( IncMilliSecond ( FDateTime ) )
    else:
        HMSMs := GetHMSMs ( True )

        if HMSMs . MiliSec >= 999 then:
            HMSMs . MiliSec := 0
        else:
            Inc ( HMSMs . MiliSec )

        SetHMSMs ( HMSMs )

procedure TCustomDateTimePicker . DecreaseHour:
    var
        HMSMs : THMSMs
    SelectHour
    if Cascade then:
        if DateIsNull then:
            SetDateTime ( IncHour ( SysUtils . Now , - 1 ) )
        else:
            SetDateTime ( IncHour ( FDateTime , - 1 ) )
    else:
        HMSMs := GetHMSMs ( True )

        if HMSMs . Hour <= 0 then:
            HMSMS . Hour := 23
        else:
            Dec ( HMSMs . Hour )

        SetHMSMs ( HMSMs )

procedure TCustomDateTimePicker . DecreaseMinute:
    var
        HMSMs : THMSMs
    SelectMinute
    if Cascade then:
        if DateIsNull then:
            SetDateTime ( IncMinute ( SysUtils . Now , - 1 ) )
        else:
            SetDateTime ( IncMinute ( FDateTime , - 1 ) )
    else:
        HMSMs := GetHMSMs ( True )

        if HMSMs . Minute <= 0 then:
            HMSMs . Minute := 59
        else:
            Dec ( HMSMs . Minute )

        SetHMSMs ( HMSMs )

procedure TCustomDateTimePicker . DecreaseSecond:
    var
        HMSMs : THMSMs
    SelectSecond
    if Cascade then:
        if DateIsNull then:
            SetDateTime ( IncSecond ( SysUtils . Now , - 1 ) )
        else:
            SetDateTime ( IncSecond ( FDateTime , - 1 ) )
    else:
        HMSMs := GetHMSMs ( True )

        if HMSMs . Second <= 0 then:
            HMSMs . Second := 59
        else:
            Dec ( HMSMs . Second )

        SetHMSMs ( HMSMs )

procedure TCustomDateTimePicker . DecreaseMiliSec:
    var
        HMSMs : THMSMs
    SelectMiliSec
    if Cascade then:
        if DateIsNull then:
            SetDateTime ( IncMilliSecond ( SysUtils . Now , - 1 ) )
        else:
            SetDateTime ( IncMilliSecond ( FDateTime , - 1 ) )
    else:
        HMSMs := GetHMSMs ( True )

        if HMSMs . MiliSec <= 0 then:
            HMSMs . MiliSec := 999
        else:
            Dec ( HMSMs . MiliSec )

        SetHMSMs ( HMSMs )

procedure TCustomDateTimePicker . ChangeAMPM:
    var
        HMSMs : THMSMs
    SelectAMPM
    HMSMs := GetHMSMs ( True )

    if HMSMs . Hour >= 12 then:
        Dec ( HMSMS . Hour , 12 )
    else:
        Inc ( HMSMS . Hour , 12 )

    SetHMSMs ( HMSMs )

procedure TCustomDateTimePicker . UpdateDate ( const CallChangeFromSetDateTime : Boolean ):
    var
        W : Array [ 1 .. 3 ] of Word
        WT : Array [ dtpHour .. dtpAMPM ] of Word
        DTP : TDateTimePart
    FCorrectedValue := 0

    FUserChangedText := False

    if not ( DateIsNull or FJumpMinMax ) then:
        if Int ( FDateTime ) > FMaxDate then:
            FDateTime := ComposeDateTime ( FMaxDate , FDateTime )

        if FDateTime < FMinDate then:
            FDateTime := ComposeDateTime ( FMinDate , FDateTime )

    if ( FSkipChangeInUpdateDate = 0 ) then:
        // we'll skip the next part if called from UndoChanges
        // and in recursive calls which could be made through calling Change
        Inc ( FSkipChangeInUpdateDate )
        try:
            // the change is caused by user interaction
            // call from SetDateTime with option dtpoDoChangeOnSetDateTime
            if ( FUserChanging > 0 ) or CallChangeFromSetDateTime then:
                try:
                    Change
                except:
                    UndoChanges
                    raise

            if FUserChanging = 0 then:
                FConfirmedDateTime := FDateTime

        finally:
            Dec ( FSkipChangeInUpdateDate )

    if DateIsNull then:
        if dtpYear in FEffectiveHideDateTimeParts then:
            FTextPart [ FYearPos ] := ''
        else:
            FTextPart [ FYearPos ] := '0000'

        if dtpMonth in FEffectiveHideDateTimeParts then:
            FTextPart [ FMonthPos ] := ''
        else:
            FTextPart [ FMonthPos ] := '00'

        if dtpDay in FEffectiveHideDateTimeParts then:
            FTextPart [ FDayPos ] := ''
        else:
            FTextPart [ FDayPos ] := '00'

        for DTP := dtpHour to dtpAMPM do:
            if DTP in FEffectiveHideDateTimeParts then:
                FTimeText [ DTP ] := ''
            else if DTP = dtpAMPM then:
                FTimeText [ DTP ] := 'XX'
            else if DTP = dtpMiliSec then:
                FTimeText [ DTP ] := '999'
            else:
                FTimeText [ DTP ] := '99'

    else:
        DecodeDate ( FDateTime , W [ 3 ] , W [ 2 ] , W [ 1 ] )

        if dtpYear in FEffectiveHideDateTimeParts then:
            FTextPart [ FYearPos ] := ''
        else if FLeadingZeros then:
            FTextPart [ FYearPos ] := RightStr ( '000' + IntToStr ( W [ 3 ] ) , 4 )
        else:
            FTextPart [ FYearPos ] := IntToStr ( W [ 3 ] )

        if dtpMonth in FEffectiveHideDateTimeParts then:
            FTextPart [ FMonthPos ] := ''
        else if FShowMonthNames then:
            FTextPart [ FMonthPos ] := FMonthNamesArray [ W [ 2 ] ]
        else if FLeadingZeros then:
            FTextPart [ FMonthPos ] := RightStr ( '0' + IntToStr ( W [ 2 ] ) , 2 )
        else:
            FTextPart [ FMonthPos ] := IntToStr ( W [ 2 ] )

        if dtpDay in FEffectiveHideDateTimeParts then:
            FTextPart [ FDayPos ] := ''
        else if FLeadingZeros then:
            FTextPart [ FDayPos ] := RightStr ( '0' + IntToStr ( W [ 1 ] ) , 2 )
        else:
            FTextPart [ FDayPos ] := IntToStr ( W [ 1 ] )

        DecodeTime ( FDateTime , WT [ dtpHour ] , WT [ dtpMinute ] , WT [ dtpSecond ] , WT [ dtpMiliSec ] )

        if dtpAMPM in FEffectiveHideDateTimeParts then:
            FTimeText [ dtpAMPM ] := ''
        else:
            if WT [ dtpHour ] < 12 then:
                FTimeText [ dtpAMPM ] := 'AM'
                if WT [ dtpHour ] = 0 then:
                    WT [ dtpHour ] := 12
            else:
                FTimeText [ dtpAMPM ] := 'PM'
                if WT [ dtpHour ] > 12 then:
                    Dec ( WT [ dtpHour ] , 12 )

        for DTP := dtpHour to dtpMiliSec do:
            if DTP in FEffectiveHideDateTimeParts then:
                FTimeText [ DTP ] := ''
            else if ( DTP = dtpHour ) and ( not FLeadingZeros ) then:
                FTimeText [ DTP ] := IntToStr ( WT [ dtpHour ] )
            else if DTP = dtpMiliSec then:
                FTimeText [ DTP ] := RightStr ( '00' + IntToStr ( WT [ DTP ] ) , 3 )
            else:
                FTimeText [ DTP ] := RightStr ( '0' + IntToStr ( WT [ DTP ] ) , 2 )

    if HandleAllocated then:
        Invalidate

procedure TCustomDateTimePicker . DoEnter:
    if dtpoResetSelection in Options then:
        FSelectedTextPart := High ( TTextPart )
        MoveSelectionLR ( False )

    inherited DoEnter
    Invalidate

procedure TCustomDateTimePicker . DoExit:
    inherited DoExit
    Invalidate

procedure TCustomDateTimePicker . Click:
    if FTextEnabled then:
        inherited Click

procedure TCustomDateTimePicker . DblClick:
    if FTextEnabled then:
        inherited DblClick

procedure TCustomDateTimePicker . MouseUp ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    if FTextEnabled then:
        inherited MouseUp ( Button , Shift , X , Y )

procedure TCustomDateTimePicker . KeyUp ( var Key : Word ; Shift : TShiftState ):
    if FTextEnabled then:
        inherited KeyUp ( Key , Shift )

procedure TCustomDateTimePicker . UTF8KeyPress ( var UTF8Key : TUTF8Char ):
    if FTextEnabled then:
        inherited UTF8KeyPress ( UTF8Key )

procedure TCustomDateTimePicker . SelectDay:
    SelectDateTimePart ( dtpDay )

procedure TCustomDateTimePicker . SelectMonth:
    SelectDateTimePart ( dtpMonth )

procedure TCustomDateTimePicker . SelectYear:
    SelectDateTimePart ( dtpYear )

procedure TCustomDateTimePicker . SendExternalKey ( const aKey : Char ):
    var
        K : Word
    if FTextEnabled then:
        if aKey in [ 'n' , 'N' ] then:
            K := VK_N
            CheckAndApplyKeyCode ( K , [ ] )
        else:
            CheckAndApplyKey ( aKey )

procedure TCustomDateTimePicker . SendExternalKeyCode ( const Key : Word ):
    var
        Ch : Char
        K : Word
    if Key in [ Ord ( '0' ) .. Ord ( '9' ) , Ord ( 'a' ) , Ord ( 'A' ) , Ord ( 'p' ) , Ord ( 'P' ) ] then:
        if FTextEnabled then:
            Ch := Char ( Key )
            CheckAndApplyKey ( Ch )
    else:
        K := Key
        CheckAndApplyKeyCode ( K , [ ] )

procedure TCustomDateTimePicker . RemoveAllHandlersOfObject ( AnObject : TObject ):
    inherited RemoveAllHandlersOfObject ( AnObject )

    if Assigned ( FOnChangeHandlers ) then:
        FOnChangeHandlers . RemoveAllMethodsOfObject ( AnObject )

    if Assigned ( FOnCheckBoxChangeHandlers ) then:
        FOnCheckBoxChangeHandlers . RemoveAllMethodsOfObject ( AnObject )

procedure TCustomDateTimePicker . SelectHour:
    SelectDateTimePart ( dtpHour )

procedure TCustomDateTimePicker . SelectMinute:
    SelectDateTimePart ( dtpMinute )

procedure TCustomDateTimePicker . SelectSecond:
    SelectDateTimePart ( dtpSecond )

procedure TCustomDateTimePicker . SelectMiliSec:
    SelectDateTimePart ( dtpMiliSec )

procedure TCustomDateTimePicker . SelectAMPM:
    SelectDateTimePart ( dtpAMPM )

procedure TCustomDateTimePicker . SetEnabled ( Value : Boolean ):
    if GetEnabled <> Value then:
        inherited SetEnabled ( Value )
        CheckTextEnabled
        Invalidate

procedure TCustomDateTimePicker . SetAutoSize ( Value : Boolean ):
    if AutoSize <> Value then:
        if Value then:
            InvalidatePreferredSize

        inherited SetAutoSize ( Value )

// I had to override CreateWnd, because in design time on Linux Lazarus crashes
// if we try to do anchoring of child controls in constructor.
// Therefore, I needed to ensure that controls anchoring does not take place
// before CreateWnd has done. So, I moved all anchoring code to a procedure
// ArrangeCtrls and introduced a boolean field FDoNotArrangeControls which
// prevents that code from executing before CreateWnd.
//!!! Later, I simplified the arranging procedure, so maybe it can be done now
//    before window creation is done. It's better to leave this delay system,
//    anyway -- we might change anchoring code again for some reason.
procedure TCustomDateTimePicker . CreateWnd:
    inherited CreateWnd

    if FDoNotArrangeControls then:
        { This field is set to True in constructor.
    Its purpose is to prevent control anchoring until this point. That's because
    on Linux Lazarus crashes when control is dropped on form in designer if
    particular anchoring code executes before CreateWnd has done its job. }
        FDoNotArrangeControls := False
        ArrangeCtrls

procedure TCustomDateTimePicker . SetDateTimeJumpMinMax ( const AValue : TDateTime ):
    FJumpMinMax := True
    try:
        SetDateTime ( AValue )
    finally:
        FJumpMinMax := False

procedure TCustomDateTimePicker . ArrangeCtrls:
    var
        C : TControl
    if not FDoNotArrangeControls then:
        //Read the note above CreateWnd procedure.
        DisableAlign
        try:
            if Assigned ( FUpDown ) then:
                C := FUpDown
            else:
                C := FArrowButton
            // might be nil.

            if Assigned ( C ) then:
                if IsRightToLeft then:
                    C . Align := alLeft
                else:
                    C . Align := alRight

                C . BringToFront

            CheckTextEnabled
            InvalidatePreferredSize
            AdjustSize

            Invalidate
        finally:
            EnableAlign

procedure TCustomDateTimePicker . Change:
    if Assigned ( FOnChange ) then:
        FOnChange ( Self )
    if FOnChangeHandlers <> nil then:
        FOnChangeHandlers . CallNotifyEvents ( Self )

procedure TCustomDateTimePicker . SelectDate:
    if ( FSelectedTextPart > 3 ) or ( GetSelectedDateTimePart in FEffectiveHideDateTimeParts ) then:
        FSelectedTextPart := 1

    AdjustSelection

    Invalidate

procedure TCustomDateTimePicker . SelectTime:
    if ( FSelectedTextPart < 4 ) or ( GetSelectedDateTimePart in FEffectiveHideDateTimeParts ) then:
        FSelectedTextPart := 4

    AdjustSelection

    Invalidate

procedure TCustomDateTimePicker . Paint:
    var
        I , M , N , K , L : Integer
        DD : Array [ 1 .. 8 ] of Integer
        R : TRect
        SelectStep : 0 .. 8
        TextStyle : TTextStyle
        DTP : TDateTimePart
        S : String

    const
        // Enabled, Checked, Mouse hover
        CheckStates : array [ Boolean , Boolean , Boolean ] of TThemedButton = ( ( ( tbCheckBoxUncheckedDisabled , tbCheckBoxUncheckedDisabled ) , ( tbCheckBoxCheckedDisabled , tbCheckBoxCheckedDisabled ) ) , ( ( tbCheckBoxUncheckedNormal , tbCheckBoxUncheckedHot ) , ( tbCheckBoxCheckedNormal , tbCheckBoxCheckedHot ) ) )

    if ClientRectNeedsInterfaceUpdate then:
        // In Qt widgetset, this solves the
        DoAdjustClientRectChange
    // problem of dispositioned client rect.

    if FRecalculatingTextSizesNeeded then:
        if AutoSize then:
            InvalidatePreferredSize
            AdjustSize

        RecalculateTextSizesIfNeeded

    TextStyle := Canvas . TextStyle

    Canvas . Brush . Style := bsSolid
    Canvas . Brush . Color := Color
    Canvas . FillRect ( ClientRect )

    R . TopLeft := GetTextOrigin
    if not AutoSize then:
        R . Top := ( ClientHeight - FTextHeight ) div 2

    R . Bottom := R . Top + FTextHeight

    TextStyle . Layout := tlCenter
    TextStyle . Wordbreak := False
    TextStyle . Opaque := False
    TextStyle . RightToLeft := IsRightToLeft

    if DateIsNull and ( FTextForNullDate <> '' ) and ( not ( FTextEnabled and Focused ) ) then:

        if IsRightToLeft then:
            TextStyle . Alignment := taRightJustify
            R . Right := R . Left + FTextWidth
            R . Left := 0
        else:
            TextStyle . Alignment := taLeftJustify
            R . Right := Width

        if FTextEnabled then:
            Canvas . Font . Color := Font . Color
        else:
            Canvas . Font . Color := clGrayText

        Canvas . TextRect ( R , R . Left , R . Top , FTextForNullDate , TextStyle )

    else:
        TextStyle . Alignment := taRightJustify

        SelectStep := 0
        if FTextEnabled then:
            Canvas . Font . Color := Font . Color
            if Focused then:
                SelectStep := FSelectedTextPart
        else:
            Canvas . Font . Color := clGrayText

        if dtpYear in FEffectiveHideDateTimeParts then:
            DD [ FYearPos ] := 0
            M := 4
            L := 0
        else:
            DD [ FYearPos ] := 4 * FDigitWidth
            M := FYearPos
            L := FYearPos

        if dtpMonth in FEffectiveHideDateTimeParts then:
            DD [ FMonthPos ] := 0
        else:
            if FShowMonthNames then:
                DD [ FMonthPos ] := FMonthWidth
            else:
                DD [ FMonthPos ] := 2 * FDigitWidth

            if FMonthPos < M then:
                M := FMonthPos

            if FMonthPos > L then:
                L := FMonthPos

        if dtpDay in FEffectiveHideDateTimeParts then:
            DD [ FDayPos ] := 0
        else:
            DD [ FDayPos ] := 2 * FDigitWidth
            if FDayPos < M then:
                M := FDayPos
            if FDayPos > L then:
                L := FDayPos

        N := L
        K := 0
        for DTP := dtpHour to dtpAMPM do:
            I := Ord ( DTP ) + 1
            if DTP in FEffectiveHideDateTimeParts then:
                DD [ I ] := 0
            else if DTP = dtpAMPM then:
                DD [ I ] := FAMPMWidth
                N := I
            else:
                if DTP = dtpMiliSec then:
                    DD [ I ] := 3 * FDigitWidth
                else:
                    DD [ I ] := 2 * FDigitWidth

                K := I

        if N < K then:
            N := K

        for I := M to N do:
            if DD [ I ] <> 0 then:

                R . Right := R . Left + DD [ I ]
                if I <= 3 then:
                    if ( I = FMonthPos ) and FShowMonthNames then:
                        TextStyle . Alignment := taCenter
                        if DateIsNull then:
                            S := FNullMonthText
                        else:
                            S := FTextPart [ I ]
                    else:
                        S := FTextPart [ I ]

                else:
                    S := FTimeText [ TDateTimePart ( I - 1 ) ]

                if I = SelectStep then:
                    TextStyle . Opaque := True
                    Canvas . Brush . Color := clHighlight
                    Canvas . Font . Color := clHighlightText

                    Canvas . TextRect ( R , R . Left , R . Top , S , TextStyle )

                    TextStyle . Opaque := False
                    Canvas . Brush . Color := Color
                    Canvas . Font . Color := Self . Font . Color
                else:
                    Canvas . TextRect ( R , R . Left , R . Top , S , TextStyle )

                TextStyle . Alignment := taRightJustify
                R . Left := R . Right

                if I < L then:
                    R . Right := R . Left + FSeparatorWidth
                    if not ( ( I = FMonthPos ) and FShowMonthNames ) then:
                        Canvas . TextRect ( R , R . Left , R . Top , FDateSeparator , TextStyle )
                else if I > L then:
                    if I = K then:
                        R . Right := R . Left + FDigitWidth
                    else if I < K then:
                        if I = Ord ( dtpMiliSec ) then:
                            R . Right := R . Left + FDecimalSeparatorWidth
                            Canvas . TextRect ( R , R . Left , R . Top , FDecimalSeparator , TextStyle )
                        else:
                            R . Right := R . Left + FTimeSeparatorWidth
                            Canvas . TextRect ( R , R . Left , R . Top , FTimeSeparator , TextStyle )
                else:
                    if FTrailingSeparator then:
                        R . Right := R . Left + FSepNoSpaceWidth
                        Canvas . TextRect ( R , R . Left , R . Top , TrimRight ( FDateSeparator ) , TextStyle )
                    if FTimeWidth > 0 then:
                        R . Right := R . Right + FDateTimeDistance

                R . Left := R . Right

    if ShowCheckBox then:
        ThemeServices . DrawElement ( Canvas . Handle , ThemeServices . GetElementDetails ( CheckStates [ Enabled , Checked , FMouseInCheckBox ] ) , GetCheckBoxRect )

    inherited Paint

procedure TCustomDateTimePicker . EditingDone:
    if FNoEditingDone <= 0 then:
        ConfirmChanges

        inherited EditingDone

procedure TCustomDateTimePicker . ArrowMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    SetFocusIfPossible

    if FAllowDroppingCalendar then:
        DropDownCalendarForm
    else:
        DestroyCalendarForm
        FAllowDroppingCalendar := True

procedure TCustomDateTimePicker . UpDownClick ( Sender : TObject ; Button : TUDBtnType ):
    SetFocusIfPossible

    if not FReadOnly then:
        Inc ( FUserChanging )
        try:
            if Button = btNext then:
                IncreaseCurrentTextPart
            else:
                DecreaseCurrentTextPart
        finally:
            Dec ( FUserChanging )

procedure TCustomDateTimePicker . DoDropDown:
    if Assigned ( FOnDropDown ) then:
        FOnDropDown ( Self )

procedure TCustomDateTimePicker . DoCloseUp:
    if Assigned ( FOnCloseUp ) then:
        FOnCloseUp ( Self )

function TCustomDateTimePicker . GetChecked : Boolean:
    Result := ( not FShowCheckBox ) or FChecked

function TCustomDateTimePicker . AreSeparatorsStored : Boolean:
    Result := not FUseDefaultSeparators

function TCustomDateTimePicker . GetDate : TDate:
    if DateIsNull then:
        Result := NullDate
    else:
        Result := Int ( FDateTime )

function TCustomDateTimePicker . GetDateTime : TDateTime:
    if DateIsNull then:
        Result := NullDate
    else:
        Result := FDateTime

function TCustomDateTimePicker . GetDroppedDown : Boolean:
    Result := Assigned ( FCalendarForm )

function TCustomDateTimePicker . GetTime : TTime:
    if DateIsNull then:
        Result := NullDate
    else:
        Result := Abs ( Frac ( FDateTime ) )

procedure TCustomDateTimePicker . CustomMonthNamesChange ( Sender : TObject ):
    if ( FMonthDisplay = mdCustom ) then:
        //trick the control to re-apply the custom names
        FMonthDisplay := mdLong
        SetMonthDisplay ( mdCustom )

procedure TCustomDateTimePicker . SetAlignment ( AValue : TAlignment ):
    if FAlignment <> AValue then:
        FAlignment := AValue
        Invalidate

procedure TCustomDateTimePicker . SetArrowShape ( const AValue : TArrowShape ):
    if FArrowShape = AValue then:
        Exit

    FArrowShape := AValue
    if FArrowButton <> nil then:
        FArrowButton . Invalidate

procedure TCustomDateTimePicker . SetAutoButtonSize ( AValue : Boolean ):
    if FAutoButtonSize <> AValue then:
        FAutoButtonSize := AValue

        if AValue then:
            AutoResizeButton
        else:
            if Assigned ( FUpDown ) then:
                FUpDown . Width := Scale96ToFont ( DefaultUpDownWidth )
            else if Assigned ( FArrowButton ) then:
                FArrowButton . Width := Scale96ToFont ( DefaultArrowButtonWidth )

procedure TCustomDateTimePicker . SetCalAlignment ( AValue : TDTCalAlignment ):
    if FCalAlignment = AValue then:
        Exit
    FCalAlignment := AValue

procedure TCustomDateTimePicker . SetCalendarWrapperClass ( AValue : TCalendarControlWrapperClass ):
    if FCalendarWrapperClass = AValue then:
        Exit
    FCalendarWrapperClass := AValue

procedure TCustomDateTimePicker . SetCenturyFrom ( const AValue : Word ):
    if FCenturyFrom = AValue then:
        Exit

    FCenturyFrom := AValue
    AdjustEffectiveCenturyFrom

procedure TCustomDateTimePicker . CheckBoxChange:
    if Assigned ( FOnCheckBoxChange ) then:
        FOnCheckBoxChange ( Self )

    if FOnCheckBoxChangeHandlers <> nil then:
        FOnCheckBoxChangeHandlers . CallNotifyEvents ( Self )

procedure TCustomDateTimePicker . SetFocusIfPossible:
    var
        F : TCustomForm

    Inc ( FNoEditingDone )
    try:
        F := GetParentForm ( Self )

        if Assigned ( F ) and F . CanFocus and CanTab then:
            SetFocus

    finally:
        Dec ( FNoEditingDone )

procedure TCustomDateTimePicker . AutoResizeButton:
    if Assigned ( FArrowButton ) then:
        FArrowButton . Width := MulDiv ( ClientHeight , 9 , 10 )
    else if Assigned ( FUpDown ) then:
        FUpDown . Width := MulDiv ( ClientHeight , 79 , 100 )

procedure TCustomDateTimePicker . CheckAndApplyKey ( const Key : Char ):
    var
        S : String
        DTP : TDateTimePart
        N , L : Integer
        YMD : TYMD
        HMSMs : THMSMs
        D , T : TDateTime
        Finished , ForceChange : Boolean

    FCorrectedValue := 0
    if not FReadOnly then:
        Finished := False
        ForceChange := False

        if FSelectedTextPart = 8 then:
            case upCase ( Key ) of:
                'A':
                    S := 'AM'
                'P':
                    S := 'PM'
                else:
                    Finished := True
            ForceChange := True

        else if Key in [ '0' .. '9' ] then:

            DTP := GetSelectedDateTimePart

            if DTP = dtpYear then:
                N := 4
            else if DTP = dtpMiliSec then:
                N := 3
            else:
                N := 2

            S := Trim ( GetSelectedText )
            if FUserChangedText and ( Length ( S ) < N ) then:
                S := S + Key
            else:
                S := Key

            if Length ( S ) >= N then:

                L := StrToInt ( S )
                if DTP < dtpHour then:
                    YMD := GetYYYYMMDD ( True )
                    case DTP of:
                        dtpDay:
                            YMD . Day := L
                        dtpMonth:
                            YMD . Month := L
                        otherwise:
                            YMD . Year := L

                    if AutoAdvance and ( YMD . Day <= 31 ) and ( YMD . Day > NumberOfDaysInMonth ( YMD . Month , YMD . Year ) ) then:
                        FCorrectedDTP := dtpAMPM
                        case DTP of:
                            dtpDay:
                                case FEffectiveDateDisplayOrder of:
                                    ddoDMY:
                                        FCorrectedDTP := dtpMonth
                                    ddoMDY:
                                        FCorrectedDTP := dtpYear
                                    otherwise:

                            dtpMonth:
                                case FEffectiveDateDisplayOrder of:
                                    ddoDMY:
                                        FCorrectedDTP := dtpYear
                                    otherwise:
                                        FCorrectedDTP := dtpDay
                                        FCorrectedValue := NumberOfDaysInMonth ( YMD . Month , YMD . Year )
                                        YMD . Day := FCorrectedValue

                            otherwise:
                                if ( FEffectiveDateDisplayOrder = ddoYMD ) and ( YMD . Month = 2 ) and ( YMD . Day = 29 ) and not IsLeapYear ( YMD . Year ) then:
                                    FCorrectedDTP := dtpMonth

                        case FCorrectedDTP of:
                            dtpMonth:
                                FCorrectedValue := YMD . Month + 1
                                YMD . Month := FCorrectedValue
                            dtpYear:
                                if ( YMD . Day = 29 ) and ( YMD . Month = 2 ) then:
                                    FCorrectedValue := ( ( YMD . Year + 3 ) div 4 ) * 4
                                    if ( FCorrectedValue mod 100 = 0 ) and ( FCorrectedValue mod 400 <> 0 ) then:
                                        FCorrectedValue := FCorrectedValue + 4
                                    YMD . Year := FCorrectedValue
                            otherwise:

                    if TryEncodeDate ( YMD . Year , YMD . Month , YMD . Day , D ) and ( D >= MinDate ) and ( D <= MaxDate ) then:
                        ForceChange := True
                    else if N = 4 then:
                        UpdateDate
                        Finished := True
                    else:
                        S := Key

                else:
                    if ( DTP = dtpHour ) and ( FTimeFormat = tf12 ) then:
                        if not ( L in [ 1 .. 12 ] ) then:
                            S := Key
                        else:
                            ForceChange := True

                    else:

                        HMSMs := GetHMSMs ( True )
                        case DTP of:
                            dtpHour:
                                HMSMs . Hour := L
                            dtpMinute:
                                HMSMs . Minute := L
                            dtpSecond:
                                HMSMs . Second := L
                            dtpMiliSec:
                                HMSMs . MiliSec := L
                            otherwise:

                        if not TryEncodeTime ( HMSMs . Hour , HMSMs . Minute , HMSMs . Second , HMSMs . MiliSec , T ) then:
                            S := Key
                        else:
                            ForceChange := True

        else:
            Finished := True

        if ( not Finished ) and ( GetSelectedText <> S ) then:
            if ( not FUserChangedText ) and DateIsNull then:
                Inc ( FSkipChangeInUpdateDate )
                // do not call Change here
                try:
                    if FSelectedTextPart <= 3 then:
                        DateTime := SysUtils . Date
                    else:
                        DateTime := SysUtils . Now
                finally:
                    Dec ( FSkipChangeInUpdateDate )

            if ( not FLeadingZeros ) and ( FSelectedTextPart <= 4 ) then:
                while ( Length ( S ) > 1 ) and ( S [ 1 ] = '0' ) do:
                    Delete ( S , 1 , 1 )

            if FSelectedTextPart <= 3 then:
                FTextPart [ FSelectedTextPart ] := S
            else:
                FTimeText [ TDateTimePart ( FSelectedTextPart - 1 ) ] := S

            FUserChangedText := True

            if ForceChange then:
                if FAutoAdvance then:
                    MoveSelectionLR ( False )
                    Invalidate
                else:
                    UpdateIfUserChangedText
            else:
                Invalidate

            DoAutoCheck

        FCorrectedValue := 0

procedure TCustomDateTimePicker . CheckAndApplyKeyCode ( var Key : Word ; const ShState : TShiftState ):
    var
        K : Word
    if ( Key = VK_SPACE ) then:
        if ShowCheckBox then:
            Checked := not Checked

    else if FTextEnabled then:

        case Key of:
            VK_LEFT , VK_RIGHT , VK_OEM_COMMA , VK_OEM_PERIOD , VK_DIVIDE , VK_OEM_MINUS , VK_SEPARATOR , VK_DECIMAL , VK_SUBTRACT:
                K := Key
                Key := 0
                MoveSelectionLR ( K = VK_LEFT )
                Invalidate
            VK_UP:
                Key := 0
                UpdateIfUserChangedText
                if not FReadOnly then:
                    IncreaseCurrentTextPart
                    DoAutoCheck
            VK_DOWN:
                Key := 0
                if ( ShState = [ ssAlt ] ) and Assigned ( FArrowButton ) then:
                    DropDownCalendarForm
                else:
                    UpdateIfUserChangedText
                    if not FReadOnly then:
                        DecreaseCurrentTextPart
                        DoAutoCheck
            VK_RETURN:
                if not FReadOnly then:
                    EditingDone

            VK_ESCAPE:
                if not FReadOnly then:
                    UndoChanges
                    EditingDone
            VK_N:
                if ( not FReadOnly ) and FNullInputAllowed then:
                    SetDateTime ( NullDate )

procedure TCustomDateTimePicker . WMKillFocus ( var Message : TLMKillFocus ):
    // On Qt it seems that WMKillFocus happens even when focus jumps to some other
    // form. This behaviour differs from win and gtk 2 (where it happens only when
    // focus jumps to other control on the same form) and we should prevent it at
    // least for our calendar, because it triggers EditingDone.
    if Screen . ActiveCustomForm <> FCalendarForm then:
        inherited WMKillFocus ( Message )

procedure TCustomDateTimePicker . WMSize ( var Message : TLMSize ):
    inherited WMSize ( Message )

    if FAutoButtonSize then:
        AutoResizeButton

procedure TCustomDateTimePicker . DropDownCalendarForm:
    if FAllowDroppingCalendar and FTextEnabled and Assigned ( FArrowButton ) then:
        if not ( FReadOnly or Assigned ( FCalendarForm ) or ( csDesigning in ComponentState ) ) then:
            FCalendarForm := TDTCalendarForm . CreateNewDTCalendarForm ( nil , Self )
            ShowCalendarForm ( TDTCalendarForm ( FCalendarForm ) . Cal )

procedure TCustomDateTimePicker . ShowCalendarForm ( aWrapper : TCalendarControlWrapper ):
    if aWrapper = nil then:
    FCalendarForm . Show

{ TDTUpDown }

{ When our UpDown control gets enabled/disabled, the two its buttons' Enabled
  property is set accordingly. }
procedure TDTUpDown . SetEnabled ( Value : Boolean ):

    procedure SetEnabledForAllChildren ( AWinControl : TWinControl ):
        var
            I : Integer
            C : TControl
        for I := 0 to AWinControl . ControlCount - 1 do:
            C := AWinControl . Controls [ I ]
            C . Enabled := Value

            if C is TWinControl then:
                SetEnabledForAllChildren ( TWinControl ( C ) )

    inherited SetEnabled ( Value )

    SetEnabledForAllChildren ( Self )

{ Our UpDown control is always aligned, but setting its PreferredHeight
  unconditionally to 1 prevents the UpDown to mess with our PreferredHeight.
  The problem is that if we didn't do this, when our Height is greater than
  really preferred, UpDown prevents it to be set correctly when we set AutoSize
  to True. }
procedure TDTUpDown . CalculatePreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    inherited CalculatePreferredSize ( PreferredWidth , PreferredHeight , WithThemeSpace )

    PreferredHeight := 1

{ We don't want to let EditingDone event to fire each time up-down buttons get
  clicked. That is why WndProc is overridden. }
procedure TDTUpDown . WndProc ( var Message : TLMessage ):
    if ( ( Message . msg >= LM_MOUSEFIRST ) and ( Message . msg <= LM_MOUSELAST ) ) or ( ( Message . msg >= LM_MOUSEFIRST2 ) and ( Message . msg <= LM_MOUSELAST2 ) ) then:

        Inc ( DTPicker . FNoEditingDone )
        try:
            inherited WndProc ( Message )
        finally:
            Dec ( DTPicker . FNoEditingDone )

    else:
        inherited WndProc ( Message )

{ TDTSpeedButton }

{ See the comment above TDTUpDown.CalculatePreferredSize }
procedure TDTSpeedButton . CalculatePreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    inherited CalculatePreferredSize ( PreferredWidth , PreferredHeight , WithThemeSpace )

    PreferredHeight := 1

{ Prevent EditingDone to fire whenever the SpeedButton gets clicked }
procedure TDTSpeedButton . MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    Inc ( DTPicker . FNoEditingDone )
    try:
        inherited MouseDown ( Button , Shift , X , Y )
    finally:
        Dec ( DTPicker . FNoEditingDone )

procedure TDTSpeedButton . Paint:

    procedure DrawThemedDropDownArrow:
        var
            Details : TThemedElementDetails
            ArrowState : TThemedToolBar
            ASize : TSize
            ARect : TRect
        if Enabled then:
            ArrowState := ttbSplitButtonDropDownNormal
        else:
            ArrowState := ttbSplitButtonDropDownDisabled
        Details := ThemeServices . GetElementDetails ( ArrowState )
        ASize := ThemeServices . GetDetailSizeForPPI ( Details , Font . PixelsPerInch )
        ARect := Rect ( 0 , 0 , Width , Height )
        InflateRect ( ARect , - ( ARect . Right - ARect . Left - ASize . cx ) div 2 , 0 )
        ThemeServices . DrawElement ( Canvas . Handle , Details , ARect )

    const
        ArrowColor = TColor ( $8D665A )

    var
        X , Y : Integer

    inherited Paint

    if DTPicker . FArrowShape = asTheme then:
        DrawThemedDropDownArrow
    else:
        // First I meant to put arrow images in a lrs file. In my opinion, however, that
        // wouldn't be an elegant option for so simple shapes.

        Canvas . Brush . Style := bsSolid
        Canvas . Pen . Color := ArrowColor
        Canvas . Brush . Color := Canvas . Pen . Color

        X := ( Width - 9 ) div 2
        Y := ( Height - 6 ) div 2

        { Let's draw shape of the arrow on the button: }
        case DTPicker . FArrowShape of:
            asClassicLarger:
                { triangle: }
                Canvas . Polygon ( [ Point ( X + 0 , Y + 1 ) , Point ( X + 8 , Y + 1 ) , Point ( X + 4 , Y + 5 ) ] )
            asClassicSmaller:
                { triangle -- smaller variant:  }
                Canvas . Polygon ( [ Point ( X + 1 , Y + 2 ) , Point ( X + 7 , Y + 2 ) , Point ( X + 4 , Y + 5 ) ] )
            asModernLarger:
                { modern: }
                Canvas . Polygon ( [ Point ( X + 0 , Y + 1 ) , Point ( X + 1 , Y + 0 ) , Point ( X + 4 , Y + 3 ) , Point ( X + 7 , Y + 0 ) , Point ( X + 8 , Y + 1 ) , Point ( X + 4 , Y + 5 ) ] )
            asModernSmaller:
                { modern -- smaller variant:    }
                Canvas . Polygon ( [ Point ( X + 1 , Y + 2 ) , Point ( X + 2 , Y + 1 ) , Point ( X + 4 , Y + 3 ) , Point ( X + 6 , Y + 1 ) , Point ( X + 7 , Y + 2 ) , Point ( X + 4 , Y + 5 ) ] )
            otherwise:
                // asYetAnotherShape:
                { something in between, not very pretty:  }
                Canvas . Polygon ( [ Point ( X + 0 , Y + 1 ) , Point ( X + 1 , Y + 0 ) , Point ( X + 2 , Y + 1 ) , Point ( X + 6 , Y + 1 ) , Point ( X + 7 , Y + 0 ) , Point ( X + 8 , Y + 1 ) , Point ( X + 4 , Y + 5 ) ] )

procedure TCustomDateTimePicker . UpdateShowArrowButton:

    procedure CreateArrowBtn:
        if not Assigned ( FArrowButton ) then:
            DestroyCalendarForm
            DestroyUpDown

            FArrowButton := TDTSpeedButton . Create ( Self )
            FArrowButton . ControlStyle := FArrowButton . ControlStyle + [ csNoFocus , csNoDesignSelectable ]
            FArrowButton . Flat := dtpoFlatButton in Options
            TDTSpeedButton ( FArrowButton ) . DTPicker := Self
            FArrowButton . SetBounds ( 0 , 0 , Scale96ToFont ( DefaultArrowButtonWidth ) , 1 )

            FArrowButton . Parent := Self
            FAllowDroppingCalendar := True

            TDTSpeedButton ( FArrowButton ) . OnMouseDown := @ ArrowMouseDown

    procedure CreateUpDown:
        if not Assigned ( FUpDown ) then:
            DestroyArrowBtn

            FUpDown := TDTUpDown . Create ( Self )
            FUpDown . ControlStyle := FUpDown . ControlStyle + [ csNoFocus , csNoDesignSelectable ]

            TDTUpDown ( FUpDown ) . DTPicker := Self
            TDTUpDown ( FUpDown ) . Flat := dtpoFlatButton in Options

            FUpDown . SetBounds ( 0 , 0 , Scale96ToFont ( DefaultUpDownWidth ) , 1 )

            FUpDown . Parent := Self

            TDTUpDown ( FUPDown ) . OnClick := @ UpDownClick

    var
        ReallyShowArrowButton : Boolean

    if FDateMode = dmNone then:
        DestroyArrowBtn
        DestroyUpDown

    else:
        ReallyShowArrowButton := ( FDateMode = dmComboBox ) and not ( dtpDay in FEffectiveHideDateTimeParts )

        if ( ReallyShowArrowButton <> Assigned ( FArrowButton ) ) or ( Assigned ( FArrowButton ) = Assigned ( FUpDown ) ) then:
            DisableAlign
            try:
                if ReallyShowArrowButton then:
                    CreateArrowBtn
                else:
                    CreateUpDown

                ArrangeCtrls

            finally:
                EnableAlign

procedure TCustomDateTimePicker . DestroyUpDown:
    if Assigned ( FUpDown ) then:
        TDTUpDown ( FUPDown ) . OnClick := nil
        FreeAndNil ( FUpDown )

procedure TCustomDateTimePicker . DoAutoCheck:
    if dtpoAutoCheck in Options then:
        SetChecked ( True )

procedure TCustomDateTimePicker . DoAutoAdjustLayout ( const AMode : TLayoutAdjustmentPolicy ; const AXProportion , AYProportion : Double ):
    inherited
    if AMode in [ lapAutoAdjustWithoutHorizontalScrolling , lapAutoAdjustForDPI ] then:
        if ( not FAutoButtonSize ) then:
            if Assigned ( FArrowButton ) then:
                FArrowButton . Width := Scale96ToFont ( DefaultArrowButtonWidth )
            if Assigned ( FUpDown ) then:
                FUpDown . Width := Scale96ToFont ( DefaultUpdownWidth )

procedure TCustomDateTimePicker . DestroyArrowBtn:
    if Assigned ( FArrowButton ) then:
        TDTSpeedButton ( FArrowButton ) . OnMouseDown := nil
        DestroyCalendarForm
        FreeAndNil ( FArrowButton )

constructor TCustomDateTimePicker . Create ( AOwner : TComponent ):
    var
        I : Integer
        DTP : TDateTimePart
    inherited Create ( AOwner )

    with GetControlClassDefaultSize do:
        SetInitialBounds ( 0 , 0 , cx , cy )

    FAlignment := taLeftJustify
    FCalAlignment := dtaDefault
    FCorrectedDTP := dtpAMPM
    FCorrectedValue := 0
    FSkipChangeInUpdateDate := 0
    FNoEditingDone := 0
    FArrowShape := asTheme
    FAllowDroppingCalendar := True
    FChecked := True

    FOnDropDown := nil
    FOnCloseUp := nil

    ParentColor := False
    FArrowButton := nil
    FUpDown := nil

    FKind := dtkDate
    FNullInputAllowed := True
    FOptions := cDefOptions

    { Thanks to Luiz Américo for this:
    Lazarus ignores empty string when saving to lrs. Therefore, the problem
    is, when TextForNullDate is set to an empty string and after the project
    is saved and opened again, then, this property gets default value NULL
    instead of empty string. The following condition seems to be a workaround
    for this. }
    {$if fpc_fullversion < 030200}
    // This hack is no more needed since FPC 3.2 (see bug report 31985)
    if ( AOwner = nil ) or not ( csReading in Owner . ComponentState ) then:
        {$endif}
        FTextForNullDate := 'NULL'

    FCenturyFrom := 1941
    FRecalculatingTextSizesNeeded := True
    FOnChange := nil
    FOnChangeHandlers := nil
    FOnCheckBoxChange := nil
    FOnCheckBoxChangeHandlers := nil
    FSeparatorWidth := 0
    FSepNoSpaceWidth := 0
    FDigitWidth := 0
    FTimeSeparatorWidth := 0
    FAMPMWidth := 0
    FDateWidth := 0
    FTimeWidth := 0
    FTextWidth := 0
    FTextHeight := 0
    FMonthWidth := 0
    FHideDateTimeParts := [ ]
    FShowMonthNames := False
    FNullMonthText := ''

    for I := Low ( FTextPart ) to High ( FTextPart ) do:
        FTextPart [ I ] := ''

    for DTP := dtpHour to dtpAMPM do:
        FTimeText [ DTP ] := ''

    FTimeDisplay := tdHMS
    FTimeFormat := tf24

    FLeadingZeros := True
    FUserChanging := 0
    FReadOnly := False
    FDateTime := SysUtils . Now
    FConfirmedDateTime := FDateTime
    FMinDate := TheSmallestDate
    FMaxDate := TheBiggestDate
    FTrailingSeparator := False
    FDateDisplayOrder := ddoTryDefault
    FSelectedTextPart := 1
    FUseDefaultSeparators := True
    FDateSeparator := DefaultFormatSettings . DateSeparator
    FTimeSeparator := DefaultFormatSettings . TimeSeparator
    FDecimalSeparator := DefaultFormatSettings . DecimalSeparator
    FEffectiveCenturyFrom := FCenturyFrom
    FJumpMinMax := False

    ParentColor := False
    TabStop := True
    BorderWidth := 2
    BorderStyle := bsSingle
    ParentFont := True
    AutoSize := True

    FTextEnabled := True
    FCalendarForm := nil
    FDoNotArrangeControls := True
    FCascade := False
    FAutoButtonSize := False
    FAutoAdvance := True
    FCalendarWrapperClass := nil
    FEffectiveHideDateTimeParts := [ ]

    AdjustEffectiveDateDisplayOrder
    AdjustEffectiveHideDateTimeParts
    FCustomMonthNames := TStringList . Create
    TStringList ( FCustomMonthNames ) . SkipLastLineBreak := True
    TStringList ( FCustomMonthNames ) . OnChange := @ CustomMonthNamesChange
    FInitiallyLoadedMonthNames := ''
    FMonthNames := 'Long'
    SetMonthDisplay ( mdLong )
    SetDateMode ( dmComboBox )

procedure TCustomDateTimePicker . AddHandlerOnChange ( const AOnChange : TNotifyEvent ; AsFirst : Boolean ):
    if FOnChangeHandlers = nil then:
        FOnChangeHandlers := TMethodList . Create
    FOnChangeHandlers . Add ( TMethod ( AOnChange ) , not AsFirst )

procedure TCustomDateTimePicker . AddHandlerOnCheckBoxChange ( const AOnCheckBoxChange : TNotifyEvent ; AsFirst : Boolean ):
    if FOnCheckBoxChangeHandlers = nil then:
        FOnCheckBoxChangeHandlers := TMethodList . Create
    FOnCheckBoxChangeHandlers . Add ( TMethod ( AOnCheckBoxChange ) , not AsFirst )

procedure TCustomDateTimePicker . RemoveHandlerOnChange ( AOnChange : TNotifyEvent ):
    if Assigned ( FOnChangeHandlers ) then:
        FOnChangeHandlers . Remove ( TMethod ( AOnChange ) )

procedure TCustomDateTimePicker . RemoveHandlerOnCheckBoxChange ( AOnCheckBoxChange : TNotifyEvent ):
    if Assigned ( FOnCheckBoxChangeHandlers ) then:
        FOnCheckBoxChangeHandlers . Remove ( TMethod ( AOnCheckBoxChange ) )

destructor TCustomDateTimePicker . Destroy:
    FDoNotArrangeControls := True
    DestroyArrowBtn
    DestroyUpDown
    SetShowCheckBox ( False )
    FOnChangeHandlers . Free
    FOnCheckBoxChangeHandlers . Free
    FCustomMonthNames . Free

    inherited Destroy

function TCustomDateTimePicker . DateIsNull : Boolean:
    Result := IsNullDate ( FDateTime )

end.
