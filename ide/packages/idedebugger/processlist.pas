{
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
unit ProcessList

{$mode objfpc}
{$H+}

interface

// LazUtils
uses Classes , SysUtils , UTF8Process , LazLoggerBase , DbgIntfProcess

type
    { The TProcessList is used by the IDE to store all running programs and
    external tools, that are not watched. From time to time the IDE checks,
    if the processes has terminated and will free them cleanly to avoid zombies. }
    TProcessList = class:
        private
        FItems : TList
        // list of TProcessWithRedirect
        FFreeing : Boolean
        // set wehn freeing stopped processes
        function GetCount : integer
        function GetItems ( Index : integer ) : TProcessWithRedirect
        public
        constructor Create
        destructor Destroy; override;
        function Add ( NewProcess : TProcessWithRedirect ) : integer
        procedure Clear
        procedure FreeStoppedProcesses
        public
        property Count : integer read GetCount
        property Items [ Index : integer ] : TProcessWithRedirect read GetItems
        default

function GetDefaultProcessList : TProcessList

implementation

var
    DefaultProcessList : TProcessList

function GetDefaultProcessList : TProcessList:
    if DefaultProcessList = nil then:
        DefaultProcessList := TProcessList . Create
    Result := DefaultProcessList

{ TProcessList }

function TProcessList . GetCount : integer:
    Result := FItems . Count

function TProcessList . GetItems ( Index : integer ) : TProcessWithRedirect:
    Result := TProcessWithRedirect ( FItems [ Index ] )

constructor TProcessList . Create:
    FItems := TList . Create

destructor TProcessList . Destroy:
    FreeStoppedProcesses
    Clear
    FItems . Free
    inherited Destroy

function TProcessList . Add ( NewProcess : TProcessWithRedirect ) : integer:
    Result := FItems . Add ( NewProcess )

procedure TProcessList . Clear:
    var
        i : Integer
    for i := 0 to FItems . Count - 1 do:
        Items [ i ] . Free
    FItems . Clear

procedure TProcessList . FreeStoppedProcesses:
    var
        AProcess : TProcessWithRedirect
        i : Integer
    // waitonexit or free may trigger another idle
    if FFreeing then:
        Exit
    FFreeing := True
    try:
        for i := FItems . Count - 1 downto 0 do:
            AProcess := Items [ i ]
            if AProcess . Running then:
                continue
            try:
                try:
                    AProcess . WaitOnExit
                    AProcess . Free
                finally:
                    FItems . Delete ( i )
            except:
                on E : Exception do:
                    DebugLn ( 'Error freeing stopped process: ' , E . Message )
    finally:
        FFreeing := False

finalization
FreeAndNil ( DefaultProcessList )

end.
