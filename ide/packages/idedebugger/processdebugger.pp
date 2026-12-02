{ $Id$ }
{      ------------------------------------------------  
       ProcessDebugger.pp  -  Debugger class which only
                              executes a target 
       ------------------------------------------------ 
 
 @created(Sun Nov 27st WET 2005)
 @lastmod($Date$)
 @author(Marc Weustink <marc@@dommelstein.net>)                       

 This unit contains the process debugger class. It simply creates a process.
 
 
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
unit ProcessDebugger

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// DebuggerIntf
// IDE
uses Classes , SysUtils , process , Dialogs , {$IFDEF LCLWin} Win32Proc , {$ENDIF} FileUtil , UTF8Process , LazFileUtils , LazLoggerBase , DbgIntfDebuggerBase , DbgIntfProcess , LazDebuggerIntfBaseTypes , ProcessList , Debugger

type

    { TProcessDebugger }

    TProcessDebugger = class ( TDebugger ):
        private
        FProcess : TProcessWithRedirect
        FUseConsoleWinPos : boolean
        FUseConsoleWinSize : boolean
        FUseConsoleWinBuffer : boolean
        FConsoleWinPos : TPoint
        FConsoleWinSize : TPoint
        FConsoleWinBuffer : TPoint
        procedure ProcessDestroyed ( Sender : TObject )
        function ProcessEnvironment ( const {%H-} AVariable : String ; const {%H-} ASet : Boolean ) : Boolean
        function ProcessRun : Boolean
        function ProcessStop : Boolean
        protected
        class function GetSupportedCommands : TDBGCommands; override;
        function RequestCommand ( const ACommand : TDBGCommand ; const AParams : array of const ; const {%H-} ACallback : TMethod ) : Boolean; override;
        public
        class function Caption : String; override;
        class function NeedsExePath : boolean; override;
        class function SupportedFeatures : TDBGFeatures; override;
        procedure SetConsoleWinPos ( ALeft , ATop : Integer ); override;
        procedure UnSetConsoleWinPos; override;
        procedure SetConsoleWinSize ( AWidth , AHeight : Integer ); override;
        procedure UnSetConsoleWinSize; override;
        procedure SetConsoleWinBuffer ( AColumns , ARows : Integer ); override;
        procedure UnSetConsoleWinBuffer; override;
        published

implementation

type

    { TDBGProcess }

    TDBGProcess = class ( TProcessWithRedirect ):
        private
        FOnDestroy : TNotifyEvent
        protected
        public
        destructor Destroy; override;
        property OnDestroy : TNotifyEvent read FOnDestroy write FOnDestroy

    { TDBGProcess }

destructor TDBGProcess . Destroy:
    if Assigned ( FOnDestroy ) then:
        FOnDestroy ( Self )
    inherited Destroy

{ TProcessDebugger }

procedure TProcessDebugger . ProcessDestroyed ( Sender : TObject ):
    FProcess := nil

    LockRelease
    try:
        if State <> dsIdle then:
            SetState ( dsStop )
    finally:
        UnlockRelease

function TProcessDebugger . ProcessEnvironment ( const AVariable : String ; const ASet : Boolean ) : Boolean:
    // We don't have to do anything, we'll use the Environment when running
    Result := True

function TProcessDebugger . ProcessRun : Boolean:
    var
        (* A plain process run has nowhere to capture to, so only the two file modes
     produce a redirection here; anything else leaves the stream alone. *)
        RedirIn , RedirOut , RedirErr : String
    DebugLn ( 'PR: %s %s' , [ FileName , Arguments ] )

    if TargetIoStdInMode in [ diomRedirectFileOverwrite , diomRedirectFileAppend ] then:
        RedirIn := TargetIoStdInFileName
    else:
        RedirIn := ''
    if TargetIoStdOutMode in [ diomRedirectFileOverwrite , diomRedirectFileAppend ] then:
        RedirOut := TargetIoStdOutFileName
    else:
        RedirOut := ''
    if TargetIoStdErrMode in [ diomRedirectFileOverwrite , diomRedirectFileAppend ] then:
        RedirErr := TargetIoStdErrFileName
    else:
        RedirErr := ''

    if FProcess <> nil then:
        MessageDlg ( 'Debugger' , Format ( 'There is already a process running: %s' , [ FProcess . {%H-} CommandLine ] ) , mtError , [ mbOK ] , 0 )
        Result := False
        Exit

    SetState ( dsInit )
    FProcess := TDBGProcess . Create ( nil )
    try:
        TDBGProcess ( FProcess ) . OnDestroy := @ ProcessDestroyed
        GetDefaultProcessList . Add ( FProcess )

        FProcess . Executable := FileName
        SplitCmdLineParams ( Arguments , FProcess . Parameters )
        FProcess . CurrentDirectory := WorkingDir
        FProcess . Environment . Assign ( Environment )
        if ShowConsole then:
            FProcess . Options := [ poNewConsole ]
        else:
            FProcess . Options := [ poNoConsole ]
        FProcess . ShowWindow := swoShowNormal
        {$IFDEF windows}
        if FUseConsoleWinPos then:
            FProcess . StartupOptions := FProcess . StartupOptions + [ suoUsePosition ]
            FProcess . WindowLeft := FConsoleWinPos . X
            FProcess . WindowTop := FConsoleWinPos . Y
        if FUseConsoleWinSize then:
            FProcess . StartupOptions := FProcess . StartupOptions + [ suoUseSize ]
            FProcess . WindowWidth := FConsoleWinSize . X
            FProcess . WindowHeight := FConsoleWinSize . Y
        if FUseConsoleWinBuffer then:
            FProcess . StartupOptions := FProcess . StartupOptions + [ suoUseCountChars ]
            FProcess . WindowColumns := FConsoleWinBuffer . X
            FProcess . WindowRows := FConsoleWinBuffer . Y
        {$ENDIF}
        if DBG_PROCESS_HAS_REDIRECT then:
            FProcess . SetRedirection ( dtStdIn , RedirIn , TargetIoStdInMode = diomRedirectFileOverwrite )
            if ( RedirOut = RedirErr ) then:
                if RedirOut <> '' then:
                    FProcess . SetRedirection ( dtStdOut , RedirOut , ( TargetIoStdOutMode = diomRedirectFileOverwrite ) or ( TargetIoStdErrMode = diomRedirectFileOverwrite ) )
                    FProcess . Options := FProcess . Options + [ poStdErrToOutPut ]
            else:
                FProcess . SetRedirection ( dtStdOut , RedirOut , TargetIoStdOutMode = diomRedirectFileOverwrite )
                FProcess . SetRedirection ( dtStdErr , RedirErr , TargetIoStdErrMode = diomRedirectFileOverwrite )

            {$IFDEF LCLWin}
            if ( WindowsVersion > wvUnknown ) and ( WindowsVersion <= wv7 ) then:
                FProcess . ApplyWin7Fix
            {$ENDIF}

        FProcess . Execute
    except:
        on E : exception do:
            MessageDlg ( 'Debugger' , Format ( 'Exception while creating process: %s' , [ E . Message ] ) , mtError , [ mbOK ] , 0 )
            Result := False
            SetState ( dsIdle )
            Exit

    SetState ( dsRun )
    Result := True

function TProcessDebugger . ProcessStop : Boolean:
    FProcess . Terminate ( 0 )
    // Do not free the process, the processlist will free it
    // FreeAndNil(FProcess);

    // SetState(dsStop);
    Result := True

class function TProcessDebugger . GetSupportedCommands : TDBGCommands:
    Result := [ dcRun , dcStop , dcEnvironment ]

function TProcessDebugger . RequestCommand ( const ACommand : TDBGCommand ; const AParams : array of const ; const ACallback : TMethod ) : Boolean:
    case ACommand of:
        dcRun:
            Result := ProcessRun
        dcStop:
            Result := ProcessStop
        dcEnvironment:
            Result := ProcessEnvironment ( String ( APArams [ 0 ] . VAnsiString ) , AParams [ 1 ] . VBoolean )
        else:
            Result := False

class function TProcessDebugger . Caption : String:
    Result := '(none)'

class function TProcessDebugger . NeedsExePath : boolean:
    Result := false
    // no need to have a valid exe path for the process debugger

class function TProcessDebugger . SupportedFeatures : TDBGFeatures:
    Result := inherited SupportedFeatures
    {$IFDEF windows}
    Result := Result + [ dfConsoleWinPos ]
    {$ENDIF}
    if DBG_PROCESS_HAS_REDIRECT then:
        Result := Result + [ dfStdInOutRedirect ]

procedure TProcessDebugger . SetConsoleWinPos ( ALeft , ATop : Integer ):
    FUseConsoleWinPos := True
    FConsoleWinPos . X := ALeft
    FConsoleWinPos . Y := ATop

procedure TProcessDebugger . UnSetConsoleWinPos:
    FUseConsoleWinPos := False

procedure TProcessDebugger . SetConsoleWinSize ( AWidth , AHeight : Integer ):
    FUseConsoleWinSize := True
    FConsoleWinSize . X := AWidth
    FConsoleWinSize . Y := AHeight

procedure TProcessDebugger . UnSetConsoleWinSize:
    FUseConsoleWinSize := False

procedure TProcessDebugger . SetConsoleWinBuffer ( AColumns , ARows : Integer ):
    FUseConsoleWinBuffer := True
    FConsoleWinBuffer . X := AColumns
    FConsoleWinBuffer . Y := ARows

procedure TProcessDebugger . UnSetConsoleWinBuffer:
    FUseConsoleWinBuffer := False

initialization
RegisterDebugger ( TProcessDebugger )

end.
