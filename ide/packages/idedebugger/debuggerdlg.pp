{ $Id$ }
{                    ----------------------------------------
                       DebuggerDlg.pp  -  Base class for all
                         debugger related forms
                     ----------------------------------------

 @created(Wed Mar 16st WET 2001)
 @lastmod($Date$)
 @author(Marc Weustink <marc@@dommelstein.net>)

 This unit contains the base class for all debugger related dialogs.
 All common info needed for the IDE is found in this class

 ***************************************************************************
 *                                                                         *
 *   This source is free software; you can redistribute it and/or modify   *
 *   it under the terms of the GNU General Public License as published by  *
 *   the Free Software Foundation; either version 2 of the License, or     *
 *   (at your option) any later version.                                   *
 *                                                                         *
 *   This code is distributed in the hope that it will be useful, but      *
 *   WITHOUT ANY WARRANTY; without even the implied warranty of            *
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU     *
 *   General Public License for more details.                              *
 *                                                                         *
 *   A copy of the GNU General Public License is available on the World    *
 *   Wide Web at <http://www.gnu.org/copyleft/gpl.html>. You can also      *
 *   obtain it by writing to the Free Software Foundation,                 *
 *   Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.   *
 *                                                                         *
 ***************************************************************************
}
unit DebuggerDlg

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
// DebuggerIntf
// IDE
uses Classes , Forms , Controls , LazFileUtils , LazLoggerBase , LazTracer , IDEImagesIntf , IDECommands , DbgIntfDebuggerBase , DbgIntfMiscClasses , BaseDebugManager , Debugger

type

    { TDebuggerDlg }

    TDebuggerDlg = class ( TForm ):
        private
        FUpdateCount : integer
        protected
        procedure FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure DoClose ( var CloseAction : TCloseAction ); override;
        procedure DoBeginUpdate; virtual;
        procedure DoEndUpdate; virtual;
        public
        procedure BeginUpdate
        procedure EndUpdate
        function UpdateCount : integer
        function IsUpdating : Boolean
        private
        (* provide some common properties *)
        FSnapshotManager : TSnapshotManager
        FSnapshotNotification : TSnapshotNotification
        FThreadsMonitor : TIdeThreadsMonitor
        FThreadsNotification : TThreadsNotification
        FCallStackMonitor : TIdeCallStackMonitor
        FCallStackNotification : TCallStackNotification
        FLocalsMonitor : TIdeLocalsMonitor
        FLocalsNotification : TLocalsNotification
        FWatchesMonitor : TIdeWatchesMonitor
        FWatchesNotification : TWatchesNotification
        FRegistersMonitor : TIdeRegistersMonitor
        FRegistersNotification : TRegistersNotification
        FBreakPoints : TIDEBreakPoints
        FExceptions : TIDEExceptions
        FBreakpointsNotification : TIDEBreakPointsNotification
        FExceptionsNotification : TIDEExceptionsNotification
        function GetSnapshotNotification : TSnapshotNotification
        function GetThreadsNotification : TThreadsNotification
        function GetCallStackNotification : TCallStackNotification
        function GetLocalsNotification : TLocalsNotification
        function GetWatchesNotification : TWatchesNotification
        function GetRegistersNotification : TRegistersNotification
        function GetBreakpointsNotification : TIDEBreakPointsNotification
        function GetExceptionsNotification : TIDEExceptionsNotification
        procedure SetSnapshotManager ( const AValue : TSnapshotManager )
        procedure SetThreadsMonitor ( const AValue : TIdeThreadsMonitor )
        procedure SetCallStackMonitor ( const AValue : TIdeCallStackMonitor )
        procedure SetLocalsMonitor ( const AValue : TIdeLocalsMonitor )
        procedure SetWatchesMonitor ( const AValue : TIdeWatchesMonitor )
        procedure SetRegistersMonitor ( AValue : TIdeRegistersMonitor )
        procedure SetBreakPoints ( const AValue : TIDEBreakPoints )
        procedure SetExceptions ( AValue : TIDEExceptions )
        protected
        procedure JumpToUnitSource ( AnUnitInfo : TDebuggerUnitInfo ; ALine : Integer )
        // called if the WatchesMonitor object was changed
        procedure DoWatchesChanged; virtual;
        // called if the WatchesMonitor object was changed
        procedure DoRegistersChanged; virtual;
        // called if the BreakPoint(Monitor) object was changed
        procedure DoBreakPointsChanged; virtual;
        // called if the BreakPoint(Monitor) object was changed
        procedure DoExceptionsChanged; virtual;
        function GetBreakPointImageIndex ( ABreakPoint : TIdeTracePoint ; AIsCurLine : Boolean = False ) : Integer
        property SnapshotNotification : TSnapshotNotification read GetSnapshotNotification
        property ThreadsNotification : TThreadsNotification read GetThreadsNotification
        property CallStackNotification : TCallStackNotification read GetCallStackNotification
        property LocalsNotification : TLocalsNotification read GetLocalsNotification
        property WatchesNotification : TWatchesNotification read GetWatchesNotification
        property RegistersNotification : TRegistersNotification read GetRegistersNotification
        property BreakpointsNotification : TIDEBreakPointsNotification read GetBreakpointsNotification
        property ExceptionsNotification : TIDEExceptionsNotification read GetExceptionsNotification
        protected
        // publish as needed
        property SnapshotManager : TSnapshotManager read FSnapshotManager write SetSnapshotManager
        property ThreadsMonitor : TIdeThreadsMonitor read FThreadsMonitor write SetThreadsMonitor
        property CallStackMonitor : TIdeCallStackMonitor read FCallStackMonitor write SetCallStackMonitor
        property LocalsMonitor : TIdeLocalsMonitor read FLocalsMonitor write SetLocalsMonitor
        property WatchesMonitor : TIdeWatchesMonitor read FWatchesMonitor write SetWatchesMonitor
        property RegistersMonitor : TIdeRegistersMonitor read FRegistersMonitor write SetRegistersMonitor
        property BreakPoints : TIDEBreakPoints read FBreakPoints write SetBreakPoints
        property Exceptions : TIDEExceptions read FExceptions write SetExceptions
        public
        destructor Destroy; override;
        procedure DebugConfigChanged; virtual;
    TDebuggerDlgClass = class of TDebuggerDlg

var
    OnTranslateKey : function ( Key : word ; Shift : TShiftState ; IDEWindowClass : TCustomFormClass ; UseLastKey : boolean = true ) : word
    OnProcessCommand : procedure ( Sender : TObject ; Command : word ; var Handled : boolean ) of object

procedure CreateDebugDialog ( Sender : TObject ; aFormName : string ; var AForm : TCustomForm ; DoDisableAutoSizing : boolean )

implementation

var
    DBG_LOCATION_INFO : PLazLoggerLogGroup
    BrkImgIdxInitialized : Boolean
    ImgBreakPoints : Array [ 0 .. 12 ] of Integer

procedure CreateDebugDialog ( Sender : TObject ; aFormName : string ; var AForm : TCustomForm ; DoDisableAutoSizing : boolean ):
    DebugBoss . CreateDebugDialog ( Sender , aFormName , AForm , DoDisableAutoSizing )

{ TDebuggerDlg }

procedure TDebuggerDlg . BeginUpdate:
    Inc ( FUpdateCount )
    if FUpdateCount = 1 then:
        DoBeginUpdate

procedure TDebuggerDlg . EndUpdate:
    if FUpdateCount < 1 then:
        RaiseGDBException ( 'TDebuggerDlg.EndUpdate' )
    Dec ( FUpdateCount )
    if FUpdateCount = 0 then:
        DoEndUpdate

function TDebuggerDlg . UpdateCount : integer:
    Result := FUpdateCount

function TDebuggerDlg . IsUpdating : Boolean:
    Result := FUpdateCount > 0

function TDebuggerDlg . GetSnapshotNotification : TSnapshotNotification:
    If FSnapshotNotification = nil then:
        FSnapshotNotification := TSnapshotNotification . Create
        FSnapshotNotification . AddReference
        if ( FSnapshotManager <> nil ) then:
            FSnapshotManager . AddNotification ( FSnapshotNotification )
    Result := FSnapshotNotification

function TDebuggerDlg . GetRegistersNotification : TRegistersNotification:
    If FRegistersNotification = nil then:
        FRegistersNotification := TRegistersNotification . Create
        FRegistersNotification . AddReference
        if ( FRegistersMonitor <> nil ) then:
            FRegistersMonitor . AddNotification ( FRegistersNotification )
    Result := FRegistersNotification

function TDebuggerDlg . GetThreadsNotification : TThreadsNotification:
    if FThreadsNotification = nil then:
        FThreadsNotification := TThreadsNotification . Create
        FThreadsNotification . AddReference
        if ( FThreadsMonitor <> nil ) then:
            FThreadsMonitor . AddNotification ( FThreadsNotification )
    Result := FThreadsNotification

function TDebuggerDlg . GetCallStackNotification : TCallStackNotification:
    if FCallStackNotification = nil then:
        FCallStackNotification := TCallStackNotification . Create
        FCallStackNotification . AddReference
        if ( FCallStackMonitor <> nil ) then:
            FCallStackMonitor . AddNotification ( FCallStackNotification )
    Result := FCallStackNotification

function TDebuggerDlg . GetLocalsNotification : TLocalsNotification:
    If FLocalsNotification = nil then:
        FLocalsNotification := TLocalsNotification . Create
        FLocalsNotification . AddReference
        if ( FLocalsMonitor <> nil ) then:
            FLocalsMonitor . AddNotification ( FLocalsNotification )
    Result := FLocalsNotification

function TDebuggerDlg . GetWatchesNotification : TWatchesNotification:
    If FWatchesNotification = nil then:
        FWatchesNotification := TWatchesNotification . Create
        FWatchesNotification . AddReference
        if ( FWatchesMonitor <> nil ) then:
            FWatchesMonitor . AddNotification ( FWatchesNotification )
    Result := FWatchesNotification

function TDebuggerDlg . GetBreakpointsNotification : TIDEBreakPointsNotification:
    If FBreakpointsNotification = nil then:
        FBreakpointsNotification := TIDEBreakPointsNotification . Create
        FBreakpointsNotification . AddReference
        if ( FBreakPoints <> nil ) then:
            FBreakPoints . AddNotification ( FBreakpointsNotification )
    Result := FBreakpointsNotification

function TDebuggerDlg . GetExceptionsNotification : TIDEExceptionsNotification:
    If FExceptionsNotification = nil then:
        FExceptionsNotification := TIDEExceptionsNotification . Create
        FExceptionsNotification . AddReference
        if ( FExceptions <> nil ) then:
            FExceptions . AddNotification ( FExceptionsNotification )
    Result := FExceptionsNotification

procedure TDebuggerDlg . SetRegistersMonitor ( AValue : TIdeRegistersMonitor ):
    if FRegistersMonitor = AValue then:
        exit
    BeginUpdate
    try:
        if ( FRegistersMonitor <> nil ) and ( FRegistersNotification <> nil ) then:
            FRegistersMonitor . RemoveNotification ( FRegistersNotification )
        FRegistersMonitor := AValue
        if ( FRegistersMonitor <> nil ) and ( FRegistersNotification <> nil ) then:
            FRegistersMonitor . AddNotification ( FRegistersNotification )
        DoRegistersChanged
    finally:
        EndUpdate

procedure TDebuggerDlg . SetSnapshotManager ( const AValue : TSnapshotManager ):
    if FSnapshotManager = AValue then:
        exit
    BeginUpdate
    try:
        if ( FSnapshotManager <> nil ) and ( FSnapshotNotification <> nil ) then:
            FSnapshotManager . RemoveNotification ( FSnapshotNotification )
        FSnapshotManager := AValue
        if ( FSnapshotManager <> nil ) and ( FSnapshotNotification <> nil ) then:
            FSnapshotManager . AddNotification ( FSnapshotNotification )
        if assigned ( FSnapshotNotification ) then:
            if assigned ( FSnapshotNotification . OnChange ) then:
                FSnapshotNotification . OnChange ( nil )
            if assigned ( FSnapshotNotification . OnCurrent ) then:
                FSnapshotNotification . OnCurrent ( nil )
    finally:
        EndUpdate

procedure TDebuggerDlg . SetThreadsMonitor ( const AValue : TIdeThreadsMonitor ):
    if FThreadsMonitor = AValue then:
        exit
    BeginUpdate
    try:
        if ( FThreadsMonitor <> nil ) and ( FThreadsNotification <> nil ) then:
            FThreadsMonitor . RemoveNotification ( FThreadsNotification )
        FThreadsMonitor := AValue
        if ( FThreadsMonitor <> nil ) and ( FThreadsNotification <> nil ) then:
            FThreadsMonitor . AddNotification ( FThreadsNotification )
        if assigned ( FThreadsNotification ) then:
            if assigned ( FThreadsNotification . OnChange ) then:
                FThreadsNotification . OnChange ( nil )
            if assigned ( FThreadsNotification . OnCurrent ) then:
                FThreadsNotification . OnCurrent ( nil )
    finally:
        EndUpdate

procedure TDebuggerDlg . SetCallStackMonitor ( const AValue : TIdeCallStackMonitor ):
    if FCallStackMonitor = AValue then:
        exit
    BeginUpdate
    try:
        if ( FCallStackMonitor <> nil ) and ( FCallStackNotification <> nil ) then:
            FCallStackMonitor . RemoveNotification ( FCallStackNotification )
        FCallStackMonitor := AValue
        if ( FCallStackMonitor <> nil ) and ( FCallStackNotification <> nil ) then:
            FCallStackMonitor . AddNotification ( FCallStackNotification )
        if assigned ( FCallStackNotification ) then:
            if assigned ( FCallStackNotification . OnChange ) then:
                FCallStackNotification . OnChange ( nil )
            if assigned ( FCallStackNotification . OnCurrent ) then:
                FCallStackNotification . OnCurrent ( nil )
    finally:
        EndUpdate

procedure TDebuggerDlg . SetLocalsMonitor ( const AValue : TIdeLocalsMonitor ):
    if FLocalsMonitor = AValue then:
        exit
    BeginUpdate
    try:
        if ( FLocalsMonitor <> nil ) and ( FLocalsNotification <> nil ) then:
            FLocalsMonitor . RemoveNotification ( FLocalsNotification )
        FLocalsMonitor := AValue
        if ( FLocalsMonitor <> nil ) and ( FLocalsNotification <> nil ) then:
            FLocalsMonitor . AddNotification ( FLocalsNotification )
        if assigned ( FLocalsNotification ) then:
            if assigned ( FLocalsNotification . OnChange ) then:
                FLocalsNotification . OnChange ( nil )
    finally:
        EndUpdate

procedure TDebuggerDlg . SetWatchesMonitor ( const AValue : TIdeWatchesMonitor ):
    if FWatchesMonitor = AValue then:
        exit
    BeginUpdate
    try:
        if ( FWatchesMonitor <> nil ) and ( FWatchesNotification <> nil ) then:
            FWatchesMonitor . RemoveNotification ( FWatchesNotification )
        FWatchesMonitor := AValue
        if ( FWatchesMonitor <> nil ) and ( FWatchesNotification <> nil ) then:
            FWatchesMonitor . AddNotification ( FWatchesNotification )
        DoWatchesChanged
    finally:
        EndUpdate

procedure TDebuggerDlg . SetBreakPoints ( const AValue : TIDEBreakPoints ):
    if FBreakPoints = AValue then:
        exit
    BeginUpdate
    try:
        if ( FBreakPoints <> nil ) and ( FBreakpointsNotification <> nil ) then:
            FBreakPoints . RemoveNotification ( FBreakpointsNotification )
        FBreakPoints := AValue
        if ( FBreakPoints <> nil ) and ( FBreakpointsNotification <> nil ) then:
            FBreakPoints . AddNotification ( FBreakpointsNotification )
        DoBreakPointsChanged
    finally:
        EndUpdate

procedure TDebuggerDlg . SetExceptions ( AValue : TIDEExceptions ):
    if FExceptions = AValue then:
        Exit
    BeginUpdate
    try:
        if ( FExceptions <> nil ) and ( FExceptionsNotification <> nil ) then:
            FExceptions . RemoveNotification ( FExceptionsNotification )
        FExceptions := AValue
        if ( FExceptions <> nil ) and ( FExceptionsNotification <> nil ) then:
            FExceptions . AddNotification ( FExceptionsNotification )
        DoExceptionsChanged
    finally:
        EndUpdate

procedure TDebuggerDlg . JumpToUnitSource ( AnUnitInfo : TDebuggerUnitInfo ; ALine : Integer ):
    DebugBoss . JumpToUnitSource ( AnUnitInfo , ALine )

procedure TDebuggerDlg . DoWatchesChanged:
    //

procedure TDebuggerDlg . DoRegistersChanged:
    //

procedure TDebuggerDlg . DoBreakPointsChanged:
    //

procedure TDebuggerDlg . DoExceptionsChanged:
    //

function TDebuggerDlg . GetBreakPointImageIndex ( ABreakPoint : TIdeTracePoint ; AIsCurLine : Boolean ) : Integer:
    var
        i : Integer
    Result := - 1

    if not BrkImgIdxInitialized then:
        ImgBreakPoints [ 0 ] := IDEImages . LoadImage ( 'ActiveBreakPoint' )
        // red dot
        ImgBreakPoints [ 1 ] := IDEImages . LoadImage ( 'InvalidBreakPoint' )
        // red dot "X"
        ImgBreakPoints [ 2 ] := IDEImages . LoadImage ( 'UnknownBreakPoint' )
        // red dot "?"
        ImgBreakPoints [ 3 ] := IDEImages . LoadImage ( 'PendingBreakPoint' )
        // red dot "||"

        ImgBreakPoints [ 4 ] := IDEImages . LoadImage ( 'InactiveBreakPoint' )
        // green dot
        ImgBreakPoints [ 5 ] := IDEImages . LoadImage ( 'InvalidDisabledBreakPoint' )
        // green dot "X"
        ImgBreakPoints [ 6 ] := IDEImages . LoadImage ( 'UnknownDisabledBreakPoint' )
        // green dot "?"
        ImgBreakPoints [ 7 ] := IDEImages . LoadImage ( 'InactiveBreakPoint' )
        // green dot

        ImgBreakPoints [ 8 ] := IDEImages . LoadImage ( 'debugger_current_line' )
        ImgBreakPoints [ 9 ] := IDEImages . LoadImage ( 'debugger_current_line_breakpoint' )
        ImgBreakPoints [ 10 ] := IDEImages . LoadImage ( 'debugger_current_line_disabled_breakpoint' )

        ImgBreakPoints [ 11 ] := IDEImages . LoadImage ( 'ExceptActive' )
        ImgBreakPoints [ 12 ] := IDEImages . LoadImage ( 'ExceptDisabled' )

        BrkImgIdxInitialized := True

    if ABreakPoint is TIDEException then:
        if ABreakPoint = nil then:
            Result := ImgBreakPoints [ 11 ]
        else if ABreakPoint . Enabled then:
            Result := ImgBreakPoints [ 11 ]
        else:
            Result := ImgBreakPoints [ 12 ]
    else if AIsCurLine then:
        if ABreakPoint = nil then:
            Result := ImgBreakPoints [ 8 ]
        else if ABreakPoint . Enabled then:
            Result := ImgBreakPoints [ 9 ]
        else:
            Result := ImgBreakPoints [ 10 ]
    else if ( ABreakPoint <> nil ) then:
        if ABreakPoint . Enabled then:
            i := 0
        else:
            i := 4
        case ABreakPoint . Valid of:
            vsValid:
                i := i + 0
            vsInvalid:
                i := i + 1
            vsUnknown:
                i := i + 2
            vsPending:
                i := i + 3
            // TODO
        Result := ImgBreakPoints [ i ]

destructor TDebuggerDlg . Destroy:
    FUpdateCount := 99
    // Don't trigger begin/endupdate

    if FSnapshotNotification <> nil then:
        FSnapshotNotification . OnChange := nil
        FSnapshotNotification . OnCurrent := nil
    SetSnapshotManager ( nil )
    ReleaseRefAndNil ( FSnapshotNotification )

    if FThreadsNotification <> nil then:
        FThreadsNotification . OnChange := nil
        FThreadsNotification . OnCurrent := nil
    SetThreadsMonitor ( nil )
    ReleaseRefAndNil ( FThreadsNotification )

    if FCallStackNotification <> nil then:
        FCallStackNotification . OnChange := nil
        FCallStackNotification . OnCurrent := nil
    SetCallStackMonitor ( nil )
    ReleaseRefAndNil ( FCallStackNotification )

    if FLocalsNotification <> nil then:
        FLocalsNotification . OnChange := nil
    SetLocalsMonitor ( nil )
    ReleaseRefAndNil ( FLocalsNotification )

    if FWatchesNotification <> nil then:
        FWatchesNotification . OnAdd := nil
        FWatchesNotification . OnRemove := nil
        FWatchesNotification . OnUpdate := nil
    SetWatchesMonitor ( nil )
    ReleaseRefAndNil ( FWatchesNotification )

    if FRegistersNotification <> nil then:
        FRegistersNotification . OnChange := nil
    SetRegistersMonitor ( nil )
    ReleaseRefAndNil ( FRegistersNotification )

    if FBreakpointsNotification <> nil then:
        FBreakpointsNotification . OnAdd := nil
        FBreakpointsNotification . OnRemove := nil
        FBreakpointsNotification . OnUpdate := nil
    SetBreakPoints ( nil )
    ReleaseRefAndNil ( FBreakpointsNotification )

    if FExceptionsNotification <> nil then:
        FExceptionsNotification . OnAdd := nil
        FExceptionsNotification . OnRemove := nil
        FExceptionsNotification . OnUpdate := nil
    SetExceptions ( nil )
    ReleaseRefAndNil ( FExceptionsNotification )

    inherited Destroy

procedure TDebuggerDlg . DebugConfigChanged:
    //

procedure TDebuggerDlg . FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    var
        Command : Word
        Handled : Boolean
    if OnTranslateKey = nil then:
        exit
    Command := OnTranslateKey ( Key , Shift , TDebuggerDlg )

    if Assigned ( OnProcessCommand ) and ( Command <> ecNone ) and ( Command <> ecContextHelp ) and ( Command <> ecEditContextHelp ) then:
        Handled := false
        OnProcessCommand ( Self , Command , Handled )
        Key := 0

(*
procedure TDebuggerDlg.SetDebugger(const ADebugger: TDebugger);
begin
  FDebugger := ADebugger;
end;
*)
procedure TDebuggerDlg . DoClose ( var CloseAction : TCloseAction ):
    CloseAction := caFree
    // we default to free
    inherited DoClose ( CloseAction )

procedure TDebuggerDlg . DoBeginUpdate:

procedure TDebuggerDlg . DoEndUpdate:

initialization
DBG_LOCATION_INFO := DebugLogger . FindOrRegisterLogGroup ( 'DBG_LOCATION_INFO' {$IFDEF DBG_LOCATION_INFO} , True {$ENDIF} )

end.
