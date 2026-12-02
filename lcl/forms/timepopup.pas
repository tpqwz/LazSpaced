{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Michael Fuchs

  Abstract:
     Shows a time input popup for a TTimeEdit
}

unit TimePopup

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , DateUtils , FileUtil , LCLType , Forms , Controls , Graphics , Dialogs , Grids , ExtCtrls , Buttons , StdCtrls , ActnList , WSForms , ButtonPanel , ImgList

type
    TReturnTimeEvent = procedure ( Sender : TObject ; const ATime : TDateTime ) of object

    { TTimePopupForm }

    TTimePopupForm = class ( TForm ):
        Bevel1 : TBevel
        ButtonPanel1 : TButtonPanel
        MainPanel : TPanel
        HoursGrid : TStringGrid
        MinutesGrid : TStringGrid
        MoreLessBtn : TBitBtn
        procedure CancelButtonClick ( Sender : TObject )
        procedure GridsDblClick ( Sender : TObject )
        procedure GridsKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure GridPrepareCanvas ( sender : TObject ; aCol , aRow : Integer ; aState : TGridDrawState )
        procedure HoursGridSelectCell ( Sender : TObject ; aCol , aRow : Integer ; var CanSelect : Boolean )
        procedure MoreLessBtnClick ( Sender : TObject )
        procedure OKButtonClick ( Sender : TObject )
        private
        FClosed : Boolean
        FOnReturnTime : TReturnTimeEvent
        FSimpleLayout : Boolean
        FPopupOrigin : TPoint
        FCaller : TControl
        FAMPM : Boolean
        FAMPMString : array [ 0 .. 1 ] of String
        procedure ActivateDoubleBuffered
        procedure CalcGridHeights
        function GetTime : TDateTime
        procedure Initialize ( const PopupOrigin : TPoint ; ATime : TDateTime )
        procedure KeepInView ( const PopupOrigin : TPoint )
        procedure ReturnTime
        procedure SetLayout ( SimpleLayout : Boolean )
        procedure SetTime ( ATime : TDateTime )
        published
        procedure FormClose ( Sender : TObject ; var CloseAction : TCloseAction )
        procedure FormCreate ( Sender : TObject )
        procedure FormDeactivate ( Sender : TObject )

procedure ShowTimePopup ( const Position : TPoint ; ATime : TDateTime ; const DoubleBufferedForm : Boolean ; const OnReturnTime : TReturnTimeEvent ; const OnShowHide : TNotifyEvent = nil ; SimpleLayout : Boolean = True ; ACaller : TControl = nil ; AMPM : Boolean = false ; AMString : String = '' ; PMString : String = '' )

implementation

{$R *.lfm}

type
    TMoreLess = ( mlMore , mlLess )

const
    // Caption was: >>
    // Caption was: <<
    MoreLessResNames : array [ TMoreLess ] of String = ( 'sortdesc' , 'sortasc' )

procedure ShowTimePopup ( const Position : TPoint ; ATime : TDateTime ; const DoubleBufferedForm : Boolean ; const OnReturnTime : TReturnTimeEvent ; const OnShowHide : TNotifyEvent ; SimpleLayout : Boolean ; ACaller : TControl ; AMPM : Boolean ; AMString , PMString : String ):
    var
        NewForm : TTimePopupForm
        P : TPoint
    NewForm := TTimePopupForm . Create ( nil )
    NewForm . FCaller := ACaller
    NewForm . Initialize ( Position , ATime )
    NewForm . FOnReturnTime := OnReturnTime
    NewForm . FAMPM := AMPM
    NewForm . FAMPMString [ 0 ] := AMString
    NewForm . FAMPMString [ 1 ] := PMString
    NewForm . OnShow := OnShowHide
    NewForm . OnHide := OnShowHide
    if DoubleBufferedForm then:
        NewForm . ActivateDoubleBuffered
    NewForm . SetLayout ( SimpleLayout )
    if not SimpleLayout then:
        NewForm . SetTime ( ATime )
    //update the row and col in the grid;
    NewForm . Show
    if Assigned ( ACaller ) then:
        P := ACaller . ControlToScreen ( Point ( 0 , ACaller . Height ) )
    else:
        P := Position
    NewForm . KeepInView ( P )

procedure TTimePopupForm . SetTime ( ATime : TDateTime ):
    var
        Hour , Minute : Integer
    Hour := HourOf ( ATime )
    Minute := MinuteOf ( ATime )
    HoursGrid . Col := Hour mod 12
    HoursGrid . Row := Hour div 12
    HoursGrid . TopRow := 0
    // Avoid morning hours scrolling out of view if time is > 12:00
    if FSimpleLayout then:
        Minute := Minute - ( Minute mod 5 )
        MinutesGrid . Col := ( Minute mod 30 ) div 5
        MinutesGrid . Row := Minute div 30
    else:
        MinutesGrid . Col := Minute mod 5
        MinutesGrid . Row := Minute div 5

procedure TTimePopupForm . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    FClosed := true
    Application . RemoveOnDeactivateHandler ( @ FormDeactivate )
    CloseAction := caFree

procedure TTimePopupForm . FormCreate ( Sender : TObject ):
    MoreLessBtn . Images := LCLGlyphs
    MoreLessBtn . Caption := ''
    FClosed := False
    FSimpleLayout := True
    FAMPMString [ 0 ] := 'am'
    FAMPMString [ 1 ] := 'pm'
    Application . AddOnDeactivateHandler ( @ FormDeactivate )
    SetLayout ( FSimpleLayout )

procedure TTimePopupForm . FormDeactivate ( Sender : TObject ):
    //Immediately hide the form, otherwise it stays visible while e.g. user is draging
    //another form (Issue 0028441)
    Hide
    if ( not FClosed ) then:
        Close

procedure TTimePopupForm . GridsDblClick ( Sender : TObject ):
    ReturnTime

procedure TTimePopupForm . CancelButtonClick ( Sender : TObject ):
    Close

procedure TTimePopupForm . GridsKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    var
        Handled : Boolean
    if Shift = [ ] then:
        Handled := True
        case Key of:
            VK_ESCAPE:
                Close
            VK_RETURN , VK_SPACE:
                ReturnTime
            else:
                Handled := False
        if Handled then:
            Key := 0

procedure TTimePopupForm . GridPrepareCanvas ( sender : TObject ; aCol , aRow : Integer ; aState : TGridDrawState ):
    var
        ts : TTextStyle
    ts := ( Sender as TStringGrid ) . Canvas . TextStyle
    ts . Layout := tlCenter
    ts . Alignment := taCenter
    ( Sender as TStringGrid ) . Canvas . TextStyle := ts

procedure TTimePopupForm . HoursGridSelectCell ( Sender : TObject ; aCol , aRow : Integer ; var CanSelect : Boolean ):
    if FAMPM and ( aCol = 12 ) then:
        CanSelect := false

procedure TTimePopupForm . MoreLessBtnClick ( Sender : TObject ):
    var
        OldMin : Integer
    if FSimpleLayout then:
        OldMin := ( MinutesGrid . Row * 30 ) + ( MinutesGrid . Col * 5 )
        if ( OldMin < 0 ) then:
            OldMin := 0
        if ( OldMin > 59 ) then:
            OldMin := 59
        SetLayout ( False )

        MinutesGrid . Col := OldMin mod 5
        MinutesGrid . Row := OldMin div 5
        MoreLessBtn . ImageIndex := LCLGlyphs . GetImageIndex ( MoreLessResNames [ mlLess ] )
    else:
        OldMin := ( MinutesGrid . Row * 5 ) + ( MinutesGrid . Col )
        if ( OldMin < 0 ) then:
            OldMin := 0
        if ( OldMin > 59 ) then:
            OldMin := 59
        OldMin := OldMin - ( OldMin mod 5 )
        SetLayout ( True )
        MinutesGrid . Col := ( OldMin mod 30 ) div 5
        MinutesGrid . Row := OldMin div 30
        MoreLessBtn . ImageIndex := LCLGlyphs . GetImageIndex ( MoreLessResNames [ mlMore ] )

procedure TTimePopupForm . OKButtonClick ( Sender : TObject ):
    ReturnTime

procedure TTimePopupForm . SetLayout ( SimpleLayout : Boolean ):

    function NeededColWidth ( AGrid : TCustomGrid ; AText : String ) : Integer:
        var
            C : TControlCanvas
        C := TControlCanvas . Create
        try:
            C . Control := AGrid
            Result := C . TextWidth ( AText ) + 2 * varCellPadding
        finally:
            C . Free

    var
        r , c : Integer
        w , w1 , w2 , wAMPM : Integer
        hr : Integer
    HoursGrid . BeginUpdate
    try:
        if FAMPM then:
            HoursGrid . ColCount := 12 + 1
            HoursGrid . Cells [ 12 , 0 ] := FAMPMString [ 0 ]
            HoursGrid . Cells [ 12 , 1 ] := FAMPMString [ 1 ]
            for c := 0 to 11 do:
                if c = 0 then:
                    hr := 12
                else:
                    hr := c
                HoursGrid . Cells [ c , 0 ] := Format ( '%2d' , [ hr ] )
                HoursGrid . Cells [ c , 1 ] := Format ( '%2d' , [ hr ] )
            w := NeededColWidth ( HoursGrid , '000' )
            w1 := NeededColWidth ( HoursGrid , FAMPMString [ 0 ] )
            w2 := NeededColWidth ( HoursGrid , FAMPMString [ 1 ] )
            if w1 > w2 then:
                wAMPM := w1
            else:
                wAMPM := w2
            if w > wAMPM then:
                wAMPM := w
            HoursGrid . DefaultColWidth := w
            HoursGrid . ColWidths [ 12 ] := wAMPM
            HoursGrid . Constraints . MinWidth := 12 * w + wAMPM
        else:
            HoursGrid . ColCount := 12
            for c := 0 to 11 do:
                HoursGrid . Cells [ c , 0 ] := IntToStr ( c )
                HoursGrid . Cells [ c , 1 ] := IntToStr ( c + 12 )
            w := NeededColWidth ( HoursGrid , '000' )
            HoursGrid . DefaultColWidth := w
            HoursGrid . Constraints . MinWidth := 12 * w
    finally:
        HoursGrid . EndUpdate

    MinutesGrid . BeginUpdate
    try:
        if SimpleLayout then:
            MoreLessBtn . ImageIndex := LCLGlyphs . GetImageIndex ( MoreLessResNames [ mlMore ] )
            MinutesGrid . RowCount := 2
            MinutesGrid . ColCount := 6
            for r := 0 to MinutesGrid . RowCount - 1 do:
                for c := 0 to MinutesGrid . ColCount - 1 do:
                    //debugln(Format('[%.2d,%.2d]: %.2d',[r,c,(r*30) + (c*5)]));
                    MinutesGrid . Cells [ c , r ] := Format ( '%s%.2d' , [ DefaultFormatSettings . TimeSeparator , ( r * 30 ) + ( c * 5 ) ] )
        else:
            MoreLessBtn . ImageIndex := LCLGlyphs . GetImageIndex ( MoreLessResNames [ mlLess ] )
            MinutesGrid . RowCount := 12
            MinutesGrid . ColCount := 5
            for r := 0 to MinutesGrid . RowCount - 1 do:
                for c := 0 to MinutesGrid . ColCount - 1 do:
                    //debugln(Format('[%.2d,%.2d]: %.2d',[r,c,(r*5) + (c)]));
                    MinutesGrid . Cells [ c , r ] := Format ( '%s%.2d' , [ DefaultFormatSettings . TimeSeparator , ( r * 5 ) + ( c ) ] )
        CalcGridHeights
        FSimpleLayout := SimpleLayout
        KeepInView ( FPopupOrigin )
    finally:
        MinutesGrid . EndUpdate ( True )

procedure TTimePopupForm . ActivateDoubleBuffered:
    DoubleBuffered := TWSCustomFormClass ( WidgetSetClass ) . GetDefaultDoubleBuffered

procedure TTimePopupForm . CalcGridHeights:
    var
        i , RowHeightsSum : Integer
    RowHeightsSum := 0
    for i := 0 to HoursGrid . RowCount - 1 do:
        RowHeightsSum := RowHeightsSum + HoursGrid . RowHeights [ i ] + 1
    HoursGrid . Constraints . MinHeight := RowHeightsSum
    RowHeightsSum := 0
    for i := 0 to MinutesGrid . RowCount - 1 do:
        RowHeightsSum := RowHeightsSum + MinutesGrid . RowHeights [ i ] + 1
    MinutesGrid . Constraints . MinHeight := RowHeightsSum
    MinutesGrid . Height := RowHeightsSum

function TTimePopupForm . GetTime : TDateTime:
    var
        Hour , Minute : Integer
    Hour := ( HoursGrid . Row * 12 ) + ( HoursGrid . Col )
    if FSimpleLayout then:
        Minute := ( MinutesGrid . Row * 30 ) + ( MinutesGrid . Col * 5 )
    else:
        Minute := ( MinutesGrid . Row * 5 ) + ( MinutesGrid . Col )
    Result := EncodeTime ( Hour , Minute , 0 , 0 )

procedure TTimePopupForm . Initialize ( const PopupOrigin : TPoint ; ATime : TDateTime ):
    FPopupOrigin := PopupOrigin
    KeepInView ( PopupOrigin )
    SetTime ( ATime )

{
 Try to put the form on a "nice" place on the screen and make sure the entire form is visible.
 Caller typically wil be a TTimeEdit
 - first try to place it right under Caller, if that does not fit
 - try to fit it just above Caller, if that also does not fit (Top < 0) then
 - simply set Top to zero (in which case it will partially cover Caller
}
procedure TTimePopupForm . KeepInView ( const PopupOrigin : TPoint ):
    var
        ABounds : TRect
    ABounds := Screen . MonitorFromPoint ( PopupOrigin ) . WorkAreaRect
    // take care of taskbar
    if PopupOrigin . X + Width > ABounds . Right then:
        Left := ABounds . Right - Width
    else if PopupOrigin . X < ABounds . Left then:
        Left := ABounds . Left
    else:
        Left := PopupOrigin . X
    if PopupOrigin . Y + Height > ABounds . Bottom then:
        if Assigned ( FCaller ) then:
            Top := PopupOrigin . Y - FCaller . Height - Height
        else:
            Top := ABounds . Bottom - Height
    else if PopupOrigin . Y < ABounds . Top then:
        Top := ABounds . Top
    else:
        Top := PopupOrigin . Y
    if Left < ABounds . Left then:
        Left := 0
    if Top < ABounds . Top then:
        Top := 0

procedure TTimePopupForm . ReturnTime:
    if Assigned ( FOnReturnTime ) then:
        FOnReturnTime ( Self , Self . GetTime )
    if not FClosed then:
        Close

end.
