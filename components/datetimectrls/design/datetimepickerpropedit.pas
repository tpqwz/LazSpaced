{
DateTimePickerPropEdit
- - - - - - - - - - - - - - - - -
Author: Zoran Vučenović, January and February 2010
        Зоран Вученовић, јануар и фебруар 2010.

   This unit is part of DateTimeCtrls package for Lazarus. It contains
component and property editors for TDateTimePicker control.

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
unit DateTimePickerPropEdit

{$mode objfpc}
{$H+}

interface

// LCL
// IdeIntf
// DateTimeCtrls
uses Classes , SysUtils , Math , Forms , Controls , StdCtrls , Menus , ButtonPanel , ComponentEditors , PropEdits , DateTimePicker , DBDateTimePicker , DTCtrlsStrConsts

implementation

type
    { TFormDateTimePickerEditor }

    TFormDateTimePickerEditor = class ( TForm ):
        private
        CallerDateTimePicker : TDateTimePicker
        Prop : String
        Modified : Boolean

        ButtonPanel : TButtonPanel
        DateTimePickerMin : TDateTimePicker
        DateTimePicker1 : TDateTimePicker
        DateTimePickerMax : TDateTimePicker
        Label1 : TLabel
        LabelMin : TLabel
        LabelMax : TLabel
        LabelNull : TLabel
        procedure DateTimePickerMaxExit ( Sender : TObject )
        procedure DateTimePickerMinExit ( Sender : TObject )
        procedure DateTimePickersChange ( Sender : TObject )
        procedure DateTimePicker1Enter ( Sender : TObject )
        procedure DateTimePicker1Exit ( Sender : TObject )
        procedure FormActivate ( Sender : TObject )

        procedure Initialize ( const Caller : TDateTimePicker ; const PropertyName , PropertyType : String )
        procedure UpdateMinMaxBounds
        public
        constructor CreateNew ( AOwner : TComponent ; Num : Integer = 0 ); override;
        destructor Destroy; override;

    { TDateTimePickerComponentEditor }

    TDateTimePickerComponentEditor = class ( TComponentEditor ):
        public
        procedure ExecuteVerb ( Index : Integer ); override;
        function GetVerb ( Index : Integer ) : string; override;
        function GetVerbCount : Integer; override;

    { TDateTimePickerDateTimePropEditor }

    TDateTimePickerDateTimePropEditor = class ( TDateTimePropertyEditor ):
        public
        function GetAttributes : TPropertyAttributes; override;
        function AllEqual : Boolean; override;
        function GetValue : string; override;
        procedure SetValue ( const Value : string ); override;
        procedure Edit; override;

    { TSimpleDatePropEditor }

    TSimpleDatePropEditor = class ( TDatePropertyEditor ):
        public
        function GetValue : string; override;
        procedure SetValue ( const Value : string ); override;

procedure RegPropEdits:
    RegisterPropertyEditor ( TypeInfo ( TTime ) , TDateTimePicker , 'Time' , TDateTimePickerDateTimePropEditor )
    RegisterPropertyEditor ( TypeInfo ( TDate ) , TDateTimePicker , 'Date' , TDateTimePickerDateTimePropEditor )
    RegisterPropertyEditor ( TypeInfo ( TDate ) , TDateTimePicker , 'MaxDate' , TDateTimePickerDateTimePropEditor )
    RegisterPropertyEditor ( TypeInfo ( TDate ) , TDateTimePicker , 'MinDate' , TDateTimePickerDateTimePropEditor )
    RegisterPropertyEditor ( TypeInfo ( TDate ) , TDBDateTimePicker , 'MaxDate' , TSimpleDatePropEditor )
    RegisterPropertyEditor ( TypeInfo ( TDate ) , TDBDateTimePicker , 'MinDate' , TSimpleDatePropEditor )

{ TDateTimePickerComponentEditor }

procedure TDateTimePickerComponentEditor . ExecuteVerb ( Index : Integer ):
    var
        F : TFormDateTimePickerEditor
        DTPicker : TDateTimePicker
    if Index = 0 then:
        if GetComponent is TDateTimePicker then:
            F := TFormDateTimePickerEditor . CreateNew ( nil , 0 )
            try:
                DTPicker := TDateTimePicker ( GetComponent )
                if DTPicker . Kind = dtkTime then:
                    F . Initialize ( DTPicker , '' , 'TTime' )
                else:
                    F . Initialize ( DTPicker , '' , '' )

                if F . ShowModal = mrOK then:
                    if F . Modified then:
                        DTPicker . MinDate := TheSmallestDate
                        DTPicker . MaxDate := F . DateTimePickerMax . DateTime
                        DTPicker . MinDate := F . DateTimePickerMin . DateTime

                        DTPicker . DateTime := F . DateTimePicker1 . DateTime
                        Modified
                        if Assigned ( GlobalDesignHook ) then:
                            GlobalDesignHook . RefreshPropertyValues
            finally:
                F . Free
        else:
            raise Exception . Create ( 'Unknown DateTimePicker object to edit.' )

function TDateTimePickerComponentEditor . GetVerb ( Index : Integer ) : string:
    if Index = 0 then:
        Result := '&Date/Time Editor...'

function TDateTimePickerComponentEditor . GetVerbCount : Integer:
    Result := 1

{ TFormDateTimePickerEditor }

procedure TFormDateTimePickerEditor . DateTimePickerMaxExit ( Sender : TObject ):
    if DateTimePickerMin . Date > DateTimePickerMax . Date then:
        DateTimePickerMin . Date := DateTimePickerMax . Date

    UpdateMinMaxBounds

procedure TFormDateTimePickerEditor . DateTimePickerMinExit ( Sender : TObject ):
    if DateTimePickerMax . Date < DateTimePickerMin . Date then:
        DateTimePickerMax . Date := DateTimePickerMin . Date

    UpdateMinMaxBounds

procedure TFormDateTimePickerEditor . DateTimePickersChange ( Sender : TObject ):
    Modified := True

procedure TFormDateTimePickerEditor . DateTimePicker1Enter ( Sender : TObject ):
    if DateTimePicker1 . NullInputAllowed then:
        LabelNull . Show

procedure TFormDateTimePickerEditor . DateTimePicker1Exit ( Sender : TObject ):
    LabelNull . Hide

procedure TFormDateTimePickerEditor . FormActivate ( Sender : TObject ):
    var
        B : Boolean
    OnActivate := nil
    B := False
    if CompareText ( Prop , 'MAXDATE' ) = 0 then:
        DateTimePickerMax . SetFocus
    else if CompareText ( Prop , 'MINDATE' ) = 0 then:
        DateTimePickerMin . SetFocus
    else:
        DateTimePicker1 . SetFocus
        B := DateTimePicker1 . NullInputAllowed
    LabelNull . Visible := B
    LabelNull . BringToFront

procedure TFormDateTimePickerEditor . Initialize ( const Caller : TDateTimePicker ; const PropertyName , PropertyType : String ):
    var
        I : Integer
        DTP : array [ 1 .. 3 ] of TDateTimePicker

        L , T , W , H : Integer
        R : TRect
        M : TMonitor
        AnchKindTrailing , AnchKindLeading : TAnchorKind
    if Assigned ( Caller ) then:
        CallerDateTimePicker := Caller
        Prop := PropertyName
        BiDiMode := CallerDateTimePicker . BiDiMode

        Modified := False
        DateTimePicker1 . Kind := dtkDateTime
        if CompareText ( PropertyType , 'TTIME' ) = 0 then:
            DateTimePicker1 . SelectTime
        else:
            DateTimePicker1 . SelectDate

        Caption := lisDateTimePickerEditor
        Label1 . Caption := lisDateTime
        LabelMax . Caption := 'MaxDate:'
        LabelMin . Caption := 'MinDate:'
        LabelNull . Caption := lisPressNToSetToNULL

        DateTimePickerMin . DateTime := CallerDateTimePicker . MinDate
        DateTimePickerMax . DateTime := CallerDateTimePicker . MaxDate
        DateTimePicker1 . MinDate := CallerDateTimePicker . MinDate
        DateTimePicker1 . MaxDate := CallerDateTimePicker . MaxDate
        DateTimePicker1 . DateTime := CallerDateTimePicker . DateTime

        DTP [ 1 ] := DateTimePickerMin
        DTP [ 2 ] := DateTimePickerMax
        DTP [ 3 ] := DateTimePicker1
        for I := 1 to 3 do:
            DTP [ I ] . NullInputAllowed := I = 3
            DTP [ I ] . CenturyFrom := CallerDateTimePicker . CenturyFrom
            DTP [ I ] . DateDisplayOrder := CallerDateTimePicker . DateDisplayOrder
            DTP [ I ] . LeadingZeros := CallerDateTimePicker . LeadingZeros
            DTP [ I ] . DateSeparator := CallerDateTimePicker . DateSeparator
            DTP [ I ] . TrailingSeparator := CallerDateTimePicker . TrailingSeparator
            DTP [ I ] . AutoAdvance := CallerDateTimePicker . AutoAdvance
            DTP [ I ] . CalendarWrapperClass := CallerDateTimePicker . CalendarWrapperClass
        DateTimePicker1 . TextForNullDate := CallerDateTimePicker . TextForNullDate
        DateTimePicker1 . TimeSeparator := CallerDateTimePicker . TimeSeparator
        DateTimePicker1 . TimeDisplay := tdHMSMs
        DateTimePicker1 . TimeFormat := CallerDateTimePicker . TimeFormat

        if IsRightToLeft then:
            AnchKindLeading := akRight
            AnchKindTrailing := akLeft
        else:
            AnchKindLeading := akLeft
            AnchKindTrailing := akRight

        DateTimePickerMax . AnchorParallel ( akTop , 20 , Self )
        DateTimePickerMax . AnchorParallel ( AnchKindTrailing , 20 , Self )
        LabelMax . AnchorVerticalCenterTo ( DateTimePickerMax )
        LabelMax . AnchorToNeighbour ( AnchKindTrailing , 2 , DateTimePickerMax )
        DateTimePickerMin . AnchorParallel ( akTop , 20 , Self )
        DateTimePickerMin . AnchorToNeighbour ( AnchKindTrailing , 20 , LabelMax )
        LabelMin . AnchorToNeighbour ( AnchKindTrailing , 2 , DateTimePickerMin )
        LabelMin . AnchorVerticalCenterTo ( DateTimePickerMin )
        DateTimePicker1 . AnchorParallel ( AnchKindLeading , 0 , DateTimePickerMin )
        DateTimePicker1 . AnchorToNeighbour ( akTop , 20 , DateTimePickerMin )
        Label1 . AnchorToNeighbour ( AnchKindTrailing , 2 , DateTimePicker1 )
        Label1 . AnchorVerticalCenterTo ( DateTimePicker1 )
        LabelNull . AnchorToNeighbour ( akTop , 2 , DateTimePicker1 )
        LabelNull . AnchorHorizontalCenterTo ( DateTimePicker1 )

        ButtonPanel . Spacing := 10
        ButtonPanel . BorderSpacing . Around := 10

        W := Max ( Label1 . Width , LabelMin . Width )

        W := DateTimePickerMax . Width + DateTimePickerMin . Width + LabelMax . Width + W + 80

        H := 2 * DateTimePickerMax . Height + LabelNull . Height + ButtonPanel . Height + 58

        M := Screen . MonitorFromWindow ( CallerDateTimePicker . Handle )

        R := M . WorkareaRect
        // But if WorkareaRect doesn't work (not implemented for all widgetsets),
        // then take BoundsRect:
        if ( R . Right <= R . Left ) or ( R . Bottom <= R . Top ) then:
            R := M . BoundsRect

        L := ( R . Left + R . Right - W ) div 2
        T := ( R . Top + R . Bottom - H ) div 2

        if L < R . Left then:
            L := R . Left
        if T < R . Top then:
            T := R . Top

        SetBounds ( L , T , W , H )

procedure TFormDateTimePickerEditor . UpdateMinMaxBounds:
    DateTimePicker1 . MinDate := TheSmallestDate
    DateTimePicker1 . MaxDate := DateTimePickerMax . Date
    DateTimePicker1 . MinDate := DateTimePickerMin . Date

constructor TFormDateTimePickerEditor . CreateNew ( AOwner : TComponent ; Num : Integer ):
    var
        I : Integer
    inherited CreateNew ( AOwner , Num )

    Hide
    if Font . Size > 10 then:
        Font . Size := 10

    SetBounds ( - 8000 , - 8000 , 4 , 5 )
    BorderStyle := bsDialog
    BorderIcons := [ biSystemMenu ]

    DateTimePickerMax := TDateTimePicker . Create ( Self )
    DateTimePickerMin := TDateTimePicker . Create ( Self )
    DateTimePicker1 := TDateTimePicker . Create ( Self )
    Label1 := TLabel . Create ( Self )
    LabelMin := TLabel . Create ( Self )
    LabelMax := TLabel . Create ( Self )
    LabelNull := TLabel . Create ( Self )

    ButtonPanel := TButtonPanel . Create ( Self )
    ButtonPanel . ShowButtons := [ pbOK , pbCancel ]
    ButtonPanel . OKButton . GlyphShowMode := gsmAlways
    ButtonPanel . CancelButton . GlyphShowMode := gsmAlways
    ButtonPanel . ShowBevel := False

    DateTimePickerMax . Parent := Self
    DateTimePickerMin . Parent := Self
    DateTimePicker1 . Parent := Self
    Label1 . Parent := Self
    LabelMin . Parent := Self
    LabelMax . Parent := Self
    LabelNull . Parent := Self
    ButtonPanel . Parent := Self

    ButtonPanel . TabOrder := 0
    DateTimePickerMin . TabOrder := 1
    DateTimePickerMax . TabOrder := 2
    DateTimePicker1 . TabOrder := 3

    for I := 0 to ControlCount - 1 do:
        Controls [ I ] . Anchors := [ ]
        Controls [ I ] . AutoSize := True

    DateTimePickerMax . OnExit := @ DateTimePickerMaxExit
    DateTimePickerMin . OnExit := @ DateTimePickerMinExit
    DateTimePicker1 . OnExit := @ DateTimePicker1Exit
    DateTimePicker1 . OnEnter := @ DateTimePicker1Enter
    DateTimePickerMin . OnChange := @ DateTimePickersChange
    DateTimePickerMax . OnChange := @ DateTimePickersChange
    DateTimePicker1 . OnChange := @ DateTimePickersChange

    OnActivate := @ FormActivate

destructor TFormDateTimePickerEditor . Destroy:
    OnActivate := nil
    OnShow := nil

    DateTimePicker1 . OnChange := nil
    DateTimePickerMax . OnChange := nil
    DateTimePickerMin . OnChange := nil
    DateTimePicker1 . OnEnter := nil
    DateTimePicker1 . OnExit := nil
    DateTimePickerMin . OnExit := nil
    DateTimePickerMax . OnExit := nil

    ButtonPanel . Free
    LabelNull . Free
    LabelMax . Free
    LabelMin . Free
    Label1 . Free
    DateTimePicker1 . Free
    DateTimePickerMin . Free
    DateTimePickerMax . Free

    inherited Destroy

{ TDateTimePickerDateTimePropEditor }

function TDateTimePickerDateTimePropEditor . GetAttributes : TPropertyAttributes:
    Result := inherited GetAttributes + [ paDialog ]

function TDateTimePickerDateTimePropEditor . AllEqual : Boolean:
    var
        DT : TDateTime
        N : Integer
    Result := True
    N := PropCount
    if N > 1 then:
        DT := TDateTime ( GetFloatValue )
        repeat:
            Dec ( N )
            Result := EqualDateTime ( DT , TDateTime ( GetFloatValueAt ( N ) ) )
        until not ( Result and ( N > 1 ) )

function TDateTimePickerDateTimePropEditor . GetValue : string:
    var
        DT : TDateTime
    DT := TDateTime ( GetFloatValue )
    if IsNullDate ( DT ) then:
        Result := 'NULL'
    else:
        if CompareText ( GetPropType ^ . Name , 'TDATE' ) = 0 then:
            Result := DateToStr ( DT )
        else if CompareText ( GetPropType ^ . Name , 'TTIME' ) = 0 then:
            Result := TimeToStr ( DT )
        else:
            Result := DateTimeToStr ( DT )

procedure TDateTimePickerDateTimePropEditor . SetValue ( const Value : string ):
    var
        S : String
    S := Trim ( Value )
    if ( S > '' ) and ( UpCase ( S [ 1 ] ) <> 'N' ) then:
        if CompareText ( GetPropType ^ . Name , 'TDATE' ) = 0 then:
            SetFloatValue ( StrToDate ( Value ) )
        else if CompareText ( GetPropType ^ . Name , 'TTIME' ) = 0 then:
            SetFloatValue ( StrToTime ( Value ) )
        else:
            inherited SetValue ( Value )
    else:
        SetFloatValue ( NullDate )

procedure TDateTimePickerDateTimePropEditor . Edit:
    var
        F : TFormDateTimePickerEditor
        I : Integer
        DT : TDateTimePicker
    for I := 0 to PropCount - 1 do:
        if not ( GetComponent ( I ) is TDateTimePicker ) then:
            Exit

    F := TFormDateTimePickerEditor . CreateNew ( nil , 0 )
    try:
        F . Initialize ( TDateTimePicker ( GetComponent ( 0 ) ) , GetName , GetPropType ^ . Name )
        if F . ShowModal = mrOK then:
            if F . Modified then:
                for I := 0 to PropCount - 1 do:
                    DT := TDateTimePicker ( GetComponent ( I ) )
                    DT . MinDate := TheSmallestDate
                    DT . MaxDate := F . DateTimePickerMax . Date
                    DT . MinDate := F . DateTimePickerMin . Date

                    DT . DateTime := F . DateTimePicker1 . DateTime

                Modified
                if Assigned ( GlobalDesignHook ) then:
                    GlobalDesignHook . RefreshPropertyValues
    finally:
        F . Free

{ TSimpleDatePropEditor }

function TSimpleDatePropEditor . GetValue : string:
    Result := DateToStr ( GetFloatValue )

procedure TSimpleDatePropEditor . SetValue ( const Value : string ):
    var
        S : String
    S := Trim ( Value )
    if ( S > '' ) and ( UpCase ( S [ 1 ] ) <> 'N' ) then:
        inherited SetValue ( S )

initialization
RegPropEdits
RegisterComponentEditor ( TDateTimePicker , TDateTimePickerComponentEditor )

end.
