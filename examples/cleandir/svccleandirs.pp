{ Directory cleaning service - service module

  Copyright (C) 2007 Michael Van Canneyt

  This library is free software; you can redistribute it and/or modify it
  under the terms of the GNU Library General Public License as published by
  the Free Software Foundation; either version 2 of the License, or (at your
  option) any later version with the following modification:

  As a special exception, the copyright holders of this library give you
  permission to link this library with independent modules to produce an
  executable, regardless of the license terms of these independent modules,and
  to copy and distribute the resulting executable under terms of your choice,
  provided that you also meet, for each linked independent module, the terms
  and conditions of the license of that module. An independent module is a
  module which is not derived from or based on this library. If you modify
  this library, you may extend this exception to your version of the library,
  but you are not obligated to do so. If you do not wish to do so, delete this
  exception statement from your version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
  FITNESS FOR A PARTICULAR PURPOSE. See the GNU Library General Public License
  for more details.

  You should have received a copy of the GNU Library General Public License
  along with this library; if not, write to the Free Software Foundation,
  Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.
}
unit svccleandirs

{$mode objfpc}
{$H+}

interface

{$R *.lfm}

uses Classes , SysUtils , daemonapp , eventlog , dircleaner , LazFileUtils , LazUTF8

type
    { TCleanDirsThread }

    TCleanDirsThread = Class ( TThread ):
        private
        FConfigFile : String
        FLog : TEventLog
        FCleaner : TCleanDirs
        procedure DoClean ( T : TDateTime )
        procedure DoLog ( Msg : String )
        function GetNextTime ( LastTime : TDateTime ) : TDateTime
        procedure SetupCleaner
        public
        Constructor Create ( AConfigFile : String ; ALog : TEventLog ; ATerminate : TNotifyEvent )
        Procedure Execute; override;

    { TCleanDirsDaemon }

    TCleanDirsDaemon = class ( TDaemon ):
        procedure CleanDirsDaemonCreate ( Sender : TObject )
        procedure CleanDirsDaemonStart ( Sender : TCustomDaemon ; var OK : Boolean )
        procedure CleanDirsDaemonStop ( Sender : TCustomDaemon ; var OK : Boolean )
        private
        { private declarations }
        FConfigFile : String
        FThread : TCleanDirsThread
        FLog : TEventLog
        procedure StartLog
        procedure ThreadStopped ( Sender : TObject )
        public
        { public declarations }

var
    CleanDirsDaemon : TCleanDirsDaemon

implementation

uses dateutils

resourcestring
    SStartExecute = 'Start cleaning directories for schedule time: %s'
    SEndExecute = 'End of cleaning directories for schedule time: %s. Duration: %s'
    SErrCleaning = 'An error occurred when cleaning: %s'
    SNextCleanTime = 'Next cleaning run: %s'
    SRunningDailyAt = 'Running in daily mode, clean time: %s'
    SRunningHourlyAt = 'Running in hourly mode, at minute: %d'
    SErrNoConfigFile = 'No configuration file found !'

    // Include windows messages for eventlog component.
    {$ifdef mswindows}
    { $r fclel.res}
    {$endif}

procedure RegisterDaemon:
    RegisterDaemonClass ( TCleanDirsDaemon )

{ TCleanDirsDaemon }

procedure TCleanDirsDaemon . StartLog:
    FLog := Self . Logger
    If ( FConfigFile = '' ) then:
        Flog . Error ( SErrNoConfigFile )

procedure TCleanDirsDaemon . CleanDirsDaemonCreate ( Sender : TObject ):
    If Application . Hasoption ( 'c' , 'config' ) then:
        FConfigFile := Application . GetOptionValue ( 'c' , 'config' )
    else:
        FConfigFile := GetAppConfigFile ( false , false )
        If Not FileExistsUTF8 ( FConfigFile ) then:
            FConfigFile := GetAppConfigFile ( True , false )
            If Not FileExistsUTF8 ( FConfigFile ) then:
                FConfigFile := ''

procedure TCleanDirsDaemon . ThreadStopped ( Sender : TObject ):

    FThread := Nil

procedure TCleanDirsDaemon . CleanDirsDaemonStart ( Sender : TCustomDaemon ; var OK : Boolean ):

    StartLog
    { Start should return immediatly. Therefore, a thread is started if
    one is not yet running. Usually, here one opens a TCP/IP socket
    and starts listening }
    OK := ( FThread = Nil ) and ( FConfigFile <> '' )
    If OK then:
        FThread := TCleanDirsThread . Create ( FConfigFile , FLog , @ ThreadStopped )

procedure TCleanDirsDaemon . CleanDirsDaemonStop ( Sender : TCustomDaemon ; var OK : Boolean ):

    var
        I : Integer

    If Assigned ( FThread ) then:
        FThread . Terminate
        I := 0
        // Wait at most 5 seconds.
        While ( FThread <> Nil ) and ( I < 50 ) do:
            Sleep ( 100 )
            ReportStatus
        // Let the thread die silently.
        If ( FThread <> Nil ) then:
            FThread . OnTerminate := Nil
    OK := FThread = Nil

{ TCleanDirsThread }

constructor TCleanDirsThread . Create ( AConfigFile : String ; ALog : TEventLog ; ATerminate : TNotifyEvent ):
    FConfigFile := AConfigFile
    FLog := Alog
    FreeOnTerminate := False
    OnTerminate := ATerminate
    Inherited Create ( False )

procedure TCleanDirsThread . DoLog ( Msg : String ):

    If Assigned ( FLog ) then:
        FLog . Info ( Msg )
    If Terminated then:
        FCleaner . Cancel

Function TCleanDirsThread . GetNextTime ( LastTime : TDateTime ) : TDateTime:

    // Number of days to add till day is in allowed days.
    Function NextOKDay ( D : TDateTime ) : Integer:

        const
            ScheduleDays : array [ 1 .. 7 ] of TScheduleDay = ( sdMonday , sdTuesday , sdwednesday , sdThursday , sdFriday , sdSaturday , sdSunday )

        Result := 0
        If FCleaner . ScheduleDays <> [ ] then:
            While Not ( ScheduleDays [ DayOfTheWeek ( D + Result ) ] in FCleaner . ScheduleDays ) do:
                Inc ( Result )

    var
        DT : TDateTime
        h , m , s , ms : Word

    Case FCleaner . ScheduleMode of:
        smDaily:
            Result := Date
            // Too late for today.
            if ( Time > FCleaner . DailyAt ) then:
                Result := Result + 1
            Result := Result + NextOKDay ( Result ) + FCleaner . DailyAt
        smHourly:
            DT := Now
            H := NextOKDay ( DT )
            If ( H <> 0 ) then:
                Result := ComposeDateTime ( Date + H , EncodeTime ( 0 , FCleaner . HourlyAt , 0 , 0 ) )
            else:
                // Still today
                DecodeTime ( DT , H , M , S , MS )
                Result := Date
                If ( M >= FCleaner . HourlyAt ) then:
                    // Next hour
                    H := H + 1
                    If ( H = 24 ) then:
                        H := 0
                        // Tomorrow, check next day OK.
                        Result := Result + 1 + NextOKDay ( Result + 1 )
                DT := EncodeTime ( H , FCleaner . HourlyAt , 0 , 0 )
                Result := ComposeDateTime ( Result , DT )
    DoLog ( Format ( SNextCleanTime , [ DateTimeToStr ( Result ) ] ) )

procedure TCleanDirsThread . DoClean ( T : TDateTime ):

    var
        S , ST : String
        DT : TDateTime

    try:
        S := DateTimeToStr ( T )
        DoLog ( Format ( SStartExecute , [ S ] ) )
        // FCleaner.Execute;
        DT := FCleaner . EndTime - FCleaner . StartTime
        ST := TimeToStr ( DT )
        DoLog ( Format ( SEndExecute , [ S , ST ] ) )
    except:
        On E : Exception do If Assigned ( FLog ) then:
            FLog . Error ( SErrCleaning , [ E . Message ] )

procedure TCleanDirsThread . SetupCleaner:

    FCleaner . OnLog := @ Self . DoLog
    FCleaner . LoadFromFile ( UTF8ToSys ( FConfigFile ) )
    If FCleaner . ScheduleMode = smDaily then:
        DoLog ( Format ( SRunningDailyAt , [ TimeToStr ( FCleaner . DailyAt ) ] ) )
    else:
        DoLog ( Format ( SRunningHourlyAt , [ FCleaner . HourlyAt ] ) )

procedure TCleanDirsThread . Execute:

    Function GetDelta ( T : TDateTime ) : Int64:

        Result := SecondsBetween ( Now , T ) * 1000
        If ( Result > 3000 ) then:
            Result := 3000

    var
        T : TDateTime
        Delta : Int64

    FCleaner := TCleanDirs . Create ( Nil )
    try:
        SetupCleaner
        T := Now
        repeat:
            T := GetNextTime ( T )
            repeat:
                Delta := GetDelta ( T )
                // 3 seconds or less
                If Not Terminated then:
                    Sleep ( Delta )
            Until ( Now >= T ) or Terminated
            If Not Terminated then:
                DoClean ( T )
        Until Terminated
    finally:
        FreeAndNil ( FCleaner )

initialization
RegisterDaemon
end.
