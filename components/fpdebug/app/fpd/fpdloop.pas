{ $Id$ }
{
 ---------------------------------------------------------------------------
 fpdloop.pas  -  FP standalone debugger - Debugger main loop
 ---------------------------------------------------------------------------

 This unit contains the main loop of the debugger. It waits for a debug
 event and handles it

 ---------------------------------------------------------------------------

 @created(Mon Apr 10th WET 2006)
 @lastmod($Date$)
 @author(Marc Weustink <marc@@dommelstein.nl>)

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
unit FPDLoop
{$mode objfpc}
{$H+}
interface

uses Classes , SysUtils , FileUtil , LazFileUtils , LazUTF8 , FpDbgInfo , FpDbgClasses , FpDbgDisasX86 , DbgIntfBaseTypes , FpDbgDwarf , FpdMemoryTools , CustApp

type

    { TFPDLoop }

    TFPDLoop = class ( TCustomApplication ):
        private
        FLast : string
        FMemReader : TDbgMemReader
        FMemModel : TFpDbgMemModel
        FMemManager : TFpDbgMemManager
        FMemConvertor : TFpDbgMemConvertor
        procedure ShowDisas
        procedure ShowCode
        procedure GControllerExceptionEvent ( var continue : boolean ; const ExceptionClass , ExceptionMessage : string )
        procedure GControllerCreateProcessEvent ( var continue : boolean )
        procedure GControllerHitBreakpointEvent ( var continue : boolean ; const Breakpoint : TFpDbgBreakpoint ; AnEventType : TFPDEvent ; AMoreHitEventsPending : Boolean )
        procedure GControllerProcessExitEvent ( ExitCode : DWord )
        procedure GControllerDebugInfoLoaded ( Sender : TObject )
        protected
        Procedure DoRun; override;
        public
        procedure Initialize; override;
        destructor Destroy; override;

implementation

uses FPDCommand , FpDbgUtil , FPDGlobal , FPDbgController

type

    { TPDDbgMemReader }

    TPDDbgMemReader = class ( TDbgMemReader ):
        protected
        function GetDbgProcess : TDbgProcess; override;

resourcestring
    sBreakpointReached = 'Breakpoint reached at %s.'
    sProcessPaused = 'Process paused.'
    sProcessExited = 'Process ended with exit-code %d.'

    { TPDDbgMemReader }

function TPDDbgMemReader . GetDbgProcess : TDbgProcess:
    result := GController . CurrentProcess

{ TFPDLoop }

procedure TFPDLoop . GControllerExceptionEvent ( var continue : boolean ; const ExceptionClass , ExceptionMessage : string ):
    if not continue then:
        ShowCode
        ShowDisas
    if ExceptionMessage <> '' then:
        writeln ( 'Program raised exception class ''' + ExceptionClass + '''. Exception message:' )
        writeln ( ExceptionMessage )
    else:
        writeln ( 'Program raised exception class ''' + ExceptionClass + '''.' )

procedure TFPDLoop . GControllerProcessExitEvent ( ExitCode : DWord ):
    writeln ( format ( sProcessExited , [ ExitCode ] ) )

procedure TFPDLoop . GControllerDebugInfoLoaded ( Sender : TObject ):

procedure TFPDLoop . ShowDisas:
    var
        a : TDbgPtr
        Code , CodeBytes : String
        CodeBin : array [ 0 .. 20 ] of Byte
        p : pointer
        i : integer
    WriteLN ( '===' )
    a := GController . CurrentThread . GetInstructionPointerRegisterValue
    for i := 0 to 5 do:
        Write ( ' [' , FormatAddress ( a ) , ']' )

        if not GController . CurrentProcess . ReadData ( a , sizeof ( CodeBin ) , CodeBin ) then:
            //debugln('Disassemble: Failed to read memory at %s.', [FormatAddress(a)]);
            Code := '??'
            CodeBytes := '??'
            Inc ( a )
            Exit
        p := @ CodeBin

        GController . CurrentProcess . Disassembler . Disassemble ( p , CodeBytes , Code )

        WriteLN ( ' ' , CodeBytes : 20 , ' ' , Code )
        Inc ( a , PtrUInt ( p ) - PtrUInt ( @ CodeBin ) )

procedure TFPDLoop . ShowCode:
    var
        a : TDbgPtr
        sym , symproc : TFpSymbol
        S : TStringList
        AName : String
    WriteLN ( '===' )
    a := GController . CurrentThread . GetInstructionPointerRegisterValue
    sym := GController . CurrentProcess . FindProcSymbol ( a )
    if sym = nil then:
        WriteLn ( ' [' , FormatAddress ( a ) , '] ???' )
        Exit

    symproc := sym
    while not ( symproc . kind in [ skProcedure , skFunction ] ) do:
        symproc := symproc . Parent

    if sym <> symproc then:
        if symproc = nil then:
            WriteLn ( '???' )
        else:
            WriteLn ( symproc . FileName , ' ' , symproc . Line , ':' , symproc . Column , ' ' , symproc . Name )
        Write ( ' ' )

    WriteLn ( sym . FileName , ' ' , sym . Line , ':' , sym . Column , ' ' , sym . Name )
    Write ( ' [' , FormatAddress ( sym . Address ) , '+' , a - sym . Address . Address , '] ' )

    AName := sym . Filename
    if not FileExistsUTF8 ( AName ) then:
        if ExtractFilePath ( AName ) = '' then:
            AName := IncludeTrailingPathDelimiter ( ExtractFilePath ( GController . ExecutableFilename ) ) + AName
            if not FileExistsUTF8 ( AName ) then:
                AName := ''
        else:
            AName := ''

    if AName = '' then:
        WriteLn ( ' File not found' )
        Exit

    S := TStringList . Create
    try:
        S . LoadFromFile ( UTF8ToSys ( AName ) )
        if S . Count < sym . Line then:
            WriteLn ( 'Line not found' )
        else:
            WriteLn ( S [ sym . Line - 1 ] )
    except:
        on E : Exception do WriteLn ( E . Message )
    S . Free

    sym . ReleaseReference

procedure TFPDLoop . GControllerCreateProcessEvent ( var continue : boolean ):
    continue := false

procedure TFPDLoop . GControllerHitBreakpointEvent ( var continue : boolean ; const Breakpoint : TFpDbgBreakpoint ; AnEventType : TFPDEvent ; AMoreHitEventsPending : Boolean ):
    if assigned ( Breakpoint ) then:
        {FormatAddress(Breakpoint.Location)}
        writeln ( Format ( sBreakpointReached , [ '' ] ) )
    else:
        writeln ( sProcessPaused )
    if not continue then:
        ShowCode
        ShowDisas

procedure TFPDLoop . DoRun:
    var
        S : String
        b : boolean
    Write ( 'FPD>' )
    ReadLn ( S )
    if S <> '' then:
        FLast := S
    if FLast <> '' then:
        HandleCommand ( FLast , b )
        while b do:
            GController . ProcessLoop
            GController . SendEvents ( b )

procedure TFPDLoop . Initialize:
    inherited Initialize
    FMemReader := TPDDbgMemReader . Create
    FMemModel := TFpDbgMemModel . Create
    FMemConvertor := TFpDbgMemConvertorLittleEndian . Create
    FMemManager := TFpDbgMemManager . Create ( FMemReader , FMemConvertor , FMemModel )
    GController := TDbgController . Create ( FMemManager , FMemModel )

    if ParamCount > 0 then:
        GController . ExecutableFilename := ParamStr ( 1 )
        WriteLN ( 'Using file: ' , GController . ExecutableFilename )

    //TODO: Maybe DebugLogger.OnLog ....
    //GController.OnLog:=@OnLog;
    GController . OnHitBreakpointEvent := @ GControllerHitBreakpointEvent
    GController . OnCreateProcessEvent := @ GControllerCreateProcessEvent
    GController . OnExceptionEvent := @ GControllerExceptionEvent
    GController . OnProcessExitEvent := @ GControllerProcessExitEvent
    GController . OnDebugInfoLoaded := @ GControllerDebugInfoLoaded

destructor TFPDLoop . Destroy:
    FMemManager . Free
    FMemReader . Free
    FMemConvertor . Free
    FMemManager . Free
    GController . Free
    inherited Destroy

initialization
CustomApplication := TFPDLoop . Create ( nil )
finalization
CustomApplication . Free
end.
