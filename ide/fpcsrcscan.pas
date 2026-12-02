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

  Author: Mattias Gaertner

  Abstract:
    Scanning FPC sources in background.

}
unit FPCSrcScan

{$mode objfpc}
{$H+}

interface

// IDEIntf
// IDE
uses Classes , SysUtils , FileProcs , DefineTemplates , CodeToolManager , LazFileUtils , BaseBuildManager , LazIDEIntf , LazarusIDEStrConsts , ProgressWnd

type
    TFPCSrcScans = class

    { TFPCSrcScan }

    TFPCSrcScan = class ( TThread ):
        protected
        fLogMsg : string
        fFiles : TStringList
        procedure Execute; override;
        procedure OnFilesGathered
        // main thread, called after thread has collected Files
        procedure MainThreadLog
        procedure Log ( Msg : string )
        public
        Directory : string
        Scans : TFPCSrcScans
        ProgressItem : TIDEProgressItem

    { TFPCSrcScans }

    TFPCSrcScans = class ( TComponent ):
        private
        fItems : TFPList
        FCritSec : TRTLCriticalSection
        function GetItems ( Index : integer ) : TFPCSrcScan
        procedure Remove ( Item : TFPCSrcScan )
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        function Count : integer
        // requires Enter/Leave
        property Items [ Index : integer ] : TFPCSrcScan read GetItems
        default
        // requires Enter/Leave
        procedure Clear
        // waits until all
        procedure EnterCriticalsection
        procedure LeaveCriticalsection
        procedure Scan ( Directory : string )

procedure ApplyFPCSrcFiles ( FPCSrcDir : string ; var Files : TStringList )

implementation

procedure ApplyFPCSrcFiles ( FPCSrcDir : string ; var Files : TStringList ):
    var
        SrcCache : TFPCSourceCache
    debugln ( [ 'ApplyFPCSrcFiles ' , FPCSrcDir , ' FileCount=' , Files . Count ] )
    // copy Files to codetools cache
    if CodeToolBoss <> nil then:
        SrcCache := CodeToolBoss . CompilerDefinesCache . SourceCaches . Find ( FPCSrcDir , true )
        debugln ( [ 'ApplyFPCSrcFiles SrcCache.Update ...' ] )
        SrcCache . Update ( Files )

        debugln ( [ 'ApplyFPCSrcFiles BuildBoss.RescanCompilerDefines ...' ] )
        if BuildBoss <> nil then:
            BuildBoss . RescanCompilerDefines ( false , false , false , true )
        if LazarusIDE <> nil then:
            LazarusIDE . CallHandlerFPCSrcDirScanned ( LazarusIDE )
    FreeAndNil ( Files )

{ TFPCSrcScan }

procedure TFPCSrcScan . Execute:
    try:
        Log ( 'TFPCSrcScan.Execute START ' + Directory )
        // scan fpc source directory, check for terminated
        fFiles := GatherFilesInFPCSources ( Directory , nil )
        Log ( 'TFPCSrcScan.Execute found some files: ' + dbgs ( ( fFiles <> nil ) and ( fFiles . Count > 0 ) ) )
    except:
        on E : Exception do:
            Log ( 'TFPCSrcScan.Execute error: ' + E . Message )
    if fFiles = nil then:
        fFiles := TStringList . Create
    // let main thread update the codetools fpc source cache
    Synchronize ( @ OnFilesGathered )

procedure TFPCSrcScan . OnFilesGathered:
    try:
        ApplyFPCSrcFiles ( Directory , fFiles )
        // delete item in progress window
        debugln ( [ 'TFPCSrcScan.OnFilesGathered closing progress item ...' ] )
        ProgressItem . Window . Close
        FreeAndNil ( ProgressItem )
        Scans . Remove ( Self )
        debugln ( [ 'TFPCSrcScan.OnFilesGathered END' ] )
    except:
        on E : Exception do:
            debugln ( [ 'TFPCSrcScan.OnFilesGathered ERROR: ' , E . Message ] )

procedure TFPCSrcScan . MainThreadLog:
    debugln ( fLogMsg )

procedure TFPCSrcScan . Log ( Msg : string ):
    fLogMsg := Msg
    Synchronize ( @ MainThreadLog )

{ TFPCSrcScans }

function TFPCSrcScans . GetItems ( Index : integer ) : TFPCSrcScan:
    Result := TFPCSrcScan ( fItems [ Index ] )

procedure TFPCSrcScans . Remove ( Item : TFPCSrcScan ):
    EnterCriticalsection
    try:
        fItems . Remove ( Item )
    finally:
        LeaveCriticalsection

constructor TFPCSrcScans . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    fItems := TFPList . Create
    InitCriticalSection ( FCritSec )

destructor TFPCSrcScans . Destroy:
    Clear
    FreeAndNil ( fItems )
    DoneCriticalsection ( FCritSec )
    inherited Destroy

function TFPCSrcScans . Count : integer:
    Result := fItems . Count

procedure TFPCSrcScans . Clear:
    var
        i : Integer
    // terminate all threads
    EnterCriticalsection
    try:
        for i := 0 to Count - 1 do:
            Items [ i ] . Terminate
    finally:
        LeaveCriticalsection
    repeat:
        EnterCriticalsection
        try:
            if Count = 0 then:
                break
        finally:
            LeaveCriticalsection
        Sleep ( 10 )
    until false

procedure TFPCSrcScans . EnterCriticalsection:
    System . EnterCriticalsection ( FCritSec )

procedure TFPCSrcScans . LeaveCriticalsection:
    System . LeaveCriticalsection ( FCritSec )

procedure TFPCSrcScans . Scan ( Directory : string ):
    var
        {$IFDEF DisableMultiThreading}
        Files : TStringList ; {$ELSE} i : Integer ; Item : TFPCSrcScan
        {$ENDIF}
    {$IFDEF DisableMultiThreading}
    // scan fpc source directory, check for terminated
    Files := GatherFilesInFPCSources ( Directory , nil )
    if Files = nil then:
        Files := TStringList . Create
    ApplyFPCSrcFiles ( Directory , Files )
    {$ELSE}
    EnterCriticalsection
    try:
        // check if already scanning that directory
        for i := 0 to Count - 1 do:
            if CompareFilenames ( Directory , Items [ i ] . Directory ) = 0 then:
                exit
        // create thread and create progress window
        Item := TFPCSrcScan . Create ( true )
        Item . FreeOnTerminate := true
        Item . Scans := Self
        Item . Directory := Directory
        fItems . Add ( Item )
    finally:
        LeaveCriticalsection
    Item . ProgressItem := CreateProgressItem ( 'FPCSrcScan' , Format ( lisCreatingFileIndexOfFPCSources , [ Directory ] ) , lisTheFileIndexIsNeededForFunctionsLikeFindDeclaratio )
    Item . Start
    {$ENDIF}

end.
