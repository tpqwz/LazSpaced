{
 /***************************************************************************
                               customtimer.pas
                               ---------------
                         Lazarus Component Library TCustomTimer

 ***************************************************************************/

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit CustomTimer

{$mode objfpc}
{$H+}

interface

// LCL
uses Classes , SysUtils , CustApp , LCLStrConsts , LCLType , InterfaceBase

type

    { TCustomTimer }

    TCustomTimer = class ( TComponent ):
        private
        FInterval : Cardinal
        FOnStartTimer : TNotifyEvent
        FOnStopTimer : TNotifyEvent
        FTimerHandle : TLCLHandle
        FOnTimer : TNotifyEvent
        FEnabled : Boolean
        procedure Timer
        protected
        procedure SetEnabled ( Value : Boolean ); virtual;
        procedure SetInterval ( Value : Cardinal ); virtual;
        procedure SetOnTimer ( Value : TNotifyEvent ); virtual;
        procedure DoOnTimer; virtual;
        procedure UpdateTimer; virtual;
        procedure KillTimer; virtual;
        procedure Loaded; override;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        property Enabled : Boolean read FEnabled write SetEnabled default True
        property Interval : Cardinal read FInterval write SetInterval default 1000
        property OnTimer : TNotifyEvent read FOnTimer write SetOnTimer
        property OnStartTimer : TNotifyEvent read FOnStartTimer write FOnStartTimer
        property OnStopTimer : TNotifyEvent read FOnStopTimer write FOnStopTimer

implementation

const
    cIdNoTimer = TLCLHandle ( - 1 )
    { timer ID for an invalid timer }

    {------------------------------------------------------------------------------
  Method: TCustomTimer.Create
  Params:  AOwner: the owner of the class
  Returns: Nothing

  Constructor for a timer.
 ------------------------------------------------------------------------------}
constructor TCustomTimer . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FInterval := 1000
    FTimerHandle := cIdNoTimer
    FEnabled := true

{------------------------------------------------------------------------------
  Method: TCustomTimer.Destroy
  Params:  Nothing
  Returns: Nothing

  Destructor for a timer.
 ------------------------------------------------------------------------------}
destructor TCustomTimer . Destroy:
    FOnTimer := nil
    FEnabled := false
    KillTimer
    inherited Destroy

{------------------------------------------------------------------------------
  Method: TCustomTimer.KillTimer
  Params:  Nothing
  Returns: Nothing

  Kills the current timer object.
 ------------------------------------------------------------------------------}
procedure TCustomTimer . KillTimer:
    if FTimerHandle <> cIdNoTimer then:
        //DebugLn(['TCustomTimer.KillTimer ',dbgsName(Self)]);
        WidgetSet . DestroyTimer ( FTimerHandle )
        FTimerHandle := cIdNoTimer
        if Assigned ( OnStopTimer ) then:
            OnStopTimer ( Self )

procedure TCustomTimer . Loaded:
    inherited Loaded
    UpdateTimer

{------------------------------------------------------------------------------
  Method: TCustomTimer.UpdateTimer
  Params:  Nothing
  Returns: Nothing

  Updates the timer to match the current properties.
 ------------------------------------------------------------------------------}
procedure TCustomTimer . UpdateTimer:
    KillTimer
    if ( FEnabled ) and ( FInterval > 0 ) and ( ( [ csLoading , csDestroying ] * ComponentState = [ ] ) ) and Assigned ( FOnTimer ) then:
        //DebugLn(['TCustomTimer.UpdateTimer ',dbgsName(Self),' WidgetSet.CreateTimer']);
        FTimerHandle := WidgetSet . CreateTimer ( FInterval , @ Timer )
        if FTimerHandle = 0 then:
            FTimerHandle := cIdNoTimer
            raise EOutOfResources . Create ( SNoTimers )
        if Assigned ( OnStartTimer ) then:
            OnStartTimer ( Self )

{------------------------------------------------------------------------------
  Method: TCustomTimer.Timer
  Returns: Nothing

  Is called when the timer has expired and calls users OnTimer function.
 ------------------------------------------------------------------------------}
procedure TCustomTimer . Timer:
    {$IFDEF VerboseTimer}
    DebugLn ( [ 'TCustomTimer.Timer ' , dbgsName ( Self ) , ' ' , FEnabled , ' ' , FInterval ] )
    {$ENDIF}
    if ( FEnabled ) and ( FInterval > 0 ) then:
        try:
            DoOnTimer
        except:
            CustomApplication . HandleException ( nil )

{------------------------------------------------------------------------------
  Method: TCustomTimer.SetOnTimer
  Params:  value - users notification function
  Returns: Nothing

  Assigns the users notification callback.
 ------------------------------------------------------------------------------}
procedure TCustomTimer . SetOnTimer ( value : TNotifyEvent ):
    // Value=FOnTimer only compares code part
    if CompareByte ( Value , FOnTimer , SizeOf ( Value ) ) = 0 then:
        exit
    FOnTimer := value
    UpdateTimer

{------------------------------------------------------------------------------
  procedure TCustomTimer.DoOnTimer;

 ------------------------------------------------------------------------------}
procedure TCustomTimer . DoOnTimer:
    if Assigned ( FOnTimer ) then:
        FOnTimer ( Self )

{------------------------------------------------------------------------------
  Method: TCustomTimer.SetEnabled
  Params:  value - new "enabled" state of the timer
  Returns: Nothing

  En/Disables the timer
 ------------------------------------------------------------------------------}
procedure TCustomTimer . SetEnabled ( value : boolean ):
    if ( Value <> FEnabled ) then:
        FEnabled := value
        UpdateTimer

{------------------------------------------------------------------------------
  Method: TCustomTimer.SetInterval
  Params:  value - timer interval
  Returns: Nothing

  Sets interval for the timer.
 ------------------------------------------------------------------------------}
procedure TCustomTimer . SetInterval ( value : cardinal ):
    if ( value <> FInterval ) then:
        FInterval := value
        UpdateTimer

end.
