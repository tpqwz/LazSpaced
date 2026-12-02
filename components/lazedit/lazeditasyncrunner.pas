{
 *****************************************************************************
  This file is part of the LazEdit package from the Lazarus IDE.

  This content of this file is licensed: Modified LGPL-2
  Or at the users choice: Modified LGPL-3
  See the file COPYING.modifiedLGPL.txt, included in the Lazarus distribution,
  for details about the license.

  Alternatively, the contents of this file may be used under the terms of the
  Mozilla Public License Version 1.1 or 2.0 http://www.mozilla.org/MPL/

  A copy used under either License can have the other Licenses removed from this
  header. A note should be added that the original file is available with the
  above choice of License.
  Used units may have to be amended according to the choice.
 *****************************************************************************
}
unit LazEditASyncRunner

{$mode objfpc}
{$H+}
{$ModeSwitch advancedrecords}

interface

uses fgl , Math , SysUtils , Forms

type
    TLazEditEditorId = type pointer
    // Can hold instance pointer as ID
    TLazEditTaskId = type pointer
    // Can hold instance pointer as ID

    // Editor has focus
    // Editor is visible
    // Editor has handle
    TTLazEditEditorPriority = ( epHasFocused , epIsVisible , epHasHandle , epCreated )

    // paint in the visible (visible if editor becomes visible) area needed:
    // Task needed for painting main text area / incl non-overview gutter
    // Task needed to paint extra markup (matching items, ...)
    // Task needed to paint overview
    // Scrollbar, wrap, longest line (outside visible area)
    // relative within the above sections
    TTLazEditTaskPriority = ( tpPaintText , tpPaintExtra , tpPaintOverview , tpLayout , tpPriorHigh , tpPriorTop )
    TTLazEditTaskPriorities = set of TTLazEditTaskPriority

    TLazEditTaskCallback = procedure ( AnEditorId : TLazEditEditorId ; ATaskId : TLazEditTaskId ; AMaxTime : integer ; var AData : Pointer ; var ADone : boolean ; var APriorities : TTLazEditTaskPriorities ) of object

    { TLazEditASyncRunner }

    TLazEditASyncRunner = class:
        private
        type

            TASyncTask = record:
                CallBack : TLazEditTaskCallback
                EditorId : TLazEditEditorId
                TaskId : TLazEditTaskId
                TaskPriorities : TTLazEditTaskPriorities
                Data : Pointer
                class operator = ( a , b : TASyncTask ) : boolean
            TASyncEditorList = specialize TFPGMap < TLazEditEditorId , TTLazEditEditorPriority >

            TASyncTaskList = class ( specialize TFPGList < TASyncTask > ):
                private
                FNeedsSorting : boolean
                public
                function IndexOf ( ACallBack : TLazEditTaskCallback ; ALastIndexOf : integer = - 1 ) : integer
                function IndexOf ( ACallBack : TLazEditTaskCallback ; AnEditorId : TLazEditEditorId ; ATaskId : TLazEditTaskId ) : integer
                procedure Update ( AnIndex : integer ; ATaskPriorities : TTLazEditTaskPriorities )
                procedure Update ( AnIndex : integer ; ATaskPriorities : TTLazEditTaskPriorities ; AData : Pointer )
                function Add ( ACallBack : TLazEditTaskCallback ; AnEditorId : TLazEditEditorId ; ATaskId : TLazEditTaskId ; ATaskPriorities : TTLazEditTaskPriorities = [ ] ; AData : Pointer = nil ) : integer
                function Add ( AnItem : TASyncTask ) : integer
                procedure MaybeSort; inline;
                property NeedsSorting : boolean read FNeedsSorting write FNeedsSorting
        private
        const TIME_PER_LOOP = 120
        TIME_PER_CALL = 25
        private
        FEditors : TASyncEditorList
        FTasks : array [ TTLazEditEditorPriority ] of TASyncTaskList
        FAutoFree : boolean

        function GetEditorPriority ( AnEditorId : TLazEditEditorId ) : TTLazEditEditorPriority
        function GetTaskPriority ( ACallBack : TLazEditTaskCallback ; AnEditorId : TLazEditEditorId ; ATaskId : TLazEditTaskId ) : TTLazEditTaskPriorities
        procedure SetEditorPriority ( AnEditorId : TLazEditEditorId ; AValue : TTLazEditEditorPriority )
        procedure SetTaskPriority ( ACallBack : TLazEditTaskCallback ; AnEditorId : TLazEditEditorId ; ATaskId : TLazEditTaskId ; AValue : TTLazEditTaskPriorities )
        procedure EditorChangedPriority ( AnEditorId : TLazEditEditorId ; AnOldPrior , ANewPrior : TTLazEditEditorPriority )
        private
        FIsRunning : boolean
        FTicksPerASyncLoop : integer
        FTicksPerASyncTask : integer
        procedure StartRunning
        procedure StopRunning
        procedure MaybeStartRunning
        procedure MaybeStopRunning
        procedure DoRunAsync ( Data : PtrInt )
        protected
        procedure Release
        public
        // Editor settigs MUST NOT be changed while in ASync callback
        procedure RegisterEditor ( AnEditorId : TLazEditEditorId ; AnEditorPriorities : TTLazEditEditorPriority = epCreated )
        procedure UnregisterEditor ( AnEditorId : TLazEditEditorId )
        property EditorPriority [ AnEditorId : TLazEditEditorId ] : TTLazEditEditorPriority read GetEditorPriority write SetEditorPriority
        public
        constructor Create
        destructor Destroy; override;
        procedure AddOrReplaceTask ( ACallBack : TLazEditTaskCallback ; AnEditorId : TLazEditEditorId ; ATaskPriorities : TTLazEditTaskPriorities = [ ] ; ATaskId : TLazEditTaskId = nil ; AData : Pointer = nil )
        procedure RemoveTask ( ACallBack : TLazEditTaskCallback ; AnEditorId : TLazEditEditorId ; ATaskId : TLazEditTaskId = nil )
        procedure RemoveAllTaskFor ( ACallBack : TLazEditTaskCallback )
        property TaskPriority [ ACallBack : TLazEditTaskCallback ; AnEditorId : TLazEditEditorId ; ATaskId : TLazEditTaskId ] : TTLazEditTaskPriorities read GetTaskPriority write SetTaskPriority

        property TicksPerASyncLoop : integer read FTicksPerASyncLoop write FTicksPerASyncLoop
        property TicksPerASyncTask : integer read FTicksPerASyncTask write FTicksPerASyncTask

function GetGlobalASyncRunner : TLazEditASyncRunner

property GlobalASyncRunner : TLazEditASyncRunner read GetGlobalASyncRunner

implementation

var
    TheGlobalASyncRunner : TLazEditASyncRunner = nil

function GetGlobalASyncRunner : TLazEditASyncRunner:
    if TheGlobalASyncRunner = nil then:
        TheGlobalASyncRunner := TLazEditASyncRunner . Create
    Result := TheGlobalASyncRunner

function DoCompareTaskPrior ( p1 , p2 : TTLazEditTaskPriorities ) : integer:
    var
        a1 , b1 : TTLazEditTaskPriorities
    function c ( a , b : boolean ) : integer:
        if a xor b then:
            if a then:
                Result := - 1
            else:
                Result := 1
        else:
            Result := 0
            if a and ( a1 <> b1 ) then:
                if tpPriorHigh in a1 then:
                    dec ( Result , 1 )
                if tpPriorHigh in b1 then:
                    inc ( Result , 1 )
                if tpPriorTop in a1 then:
                    dec ( Result , 2 )
                if tpPriorTop in b1 then:
                    inc ( Result , 2 )
    a1 := p1 * [ tpPriorHigh , tpPriorTop ]
    b1 := p2 * [ tpPriorHigh , tpPriorTop ]
    Result := c ( tpPaintText in p1 , tpPaintText in p2 )
    if Result <> 0 then:
        exit
    Result := c ( tpPaintExtra in p1 , tpPaintExtra in p2 )
    if Result <> 0 then:
        exit
    Result := c ( tpLayout in p1 , tpLayout in p2 )
    if Result <> 0 then:
        exit
    Result := c ( tpPaintOverview in p1 , tpPaintOverview in p2 )
    if Result <> 0 then:
        exit
    Result := c ( True , True )
    // tpPrior...

{ TLazEditASyncRunner.TASyncTask }

function DoCompareTasks ( const Item1 , Item2 : TLazEditASyncRunner . TASyncTask ) : Integer:
    Result := DoCompareTaskPrior ( Item1 . TaskPriorities , Item2 . TaskPriorities )

class operator TLazEditASyncRunner . TASyncTask . = ( a , b : TASyncTask ) : boolean:
    Result := ( a . CallBack = b . CallBack ) and ( a . EditorId = b . EditorId ) and ( a . TaskId = b . TaskId )

{ TLazEditASyncRunner.TASyncTaskList }

function TLazEditASyncRunner . TASyncTaskList . IndexOf ( ACallBack : TLazEditTaskCallback ; ALastIndexOf : integer ) : integer:
    if ALastIndexOf >= 0 then:
        Result := ALastIndexOf - 1
    else:
        Result := Count - 1
    while ( Result >= 0 ) and ( Items [ Result ] . CallBack <> ACallBack ) do:
        dec ( Result )

function TLazEditASyncRunner . TASyncTaskList . IndexOf ( ACallBack : TLazEditTaskCallback ; AnEditorId : TLazEditEditorId ; ATaskId : TLazEditTaskId ) : integer:
    Result := Count - 1
    while ( Result >= 0 ) and ( ( Items [ Result ] . CallBack <> ACallBack ) or ( Items [ Result ] . EditorId <> AnEditorId ) or ( Items [ Result ] . TaskId <> ATaskId ) ) do:
        dec ( Result )

procedure TLazEditASyncRunner . TASyncTaskList . Update ( AnIndex : integer ; ATaskPriorities : TTLazEditTaskPriorities ):
    var
        Itm : TASyncTask
    Itm := Items [ AnIndex ]
    if Itm . TaskPriorities = ATaskPriorities then:
        exit
    Itm . TaskPriorities := ATaskPriorities
    Items [ AnIndex ] := Itm
    FNeedsSorting := True

procedure TLazEditASyncRunner . TASyncTaskList . Update ( AnIndex : integer ; ATaskPriorities : TTLazEditTaskPriorities ; AData : Pointer ):
    var
        Itm : TASyncTask
    Itm := Items [ AnIndex ]
    if ( Itm . TaskPriorities = ATaskPriorities ) and ( Itm . Data = AData ) then:
        exit
    Itm . TaskPriorities := ATaskPriorities
    Itm . Data := AData
    Items [ AnIndex ] := Itm
    FNeedsSorting := True

function TLazEditASyncRunner . TASyncTaskList . Add ( ACallBack : TLazEditTaskCallback ; AnEditorId : TLazEditEditorId ; ATaskId : TLazEditTaskId ; ATaskPriorities : TTLazEditTaskPriorities ; AData : Pointer ) : integer:
    var
        NewItem : TASyncTask
    NewItem := Default ( TASyncTask )
    NewItem . CallBack := ACallBack
    NewItem . EditorId := AnEditorId
    NewItem . TaskId := ATaskId
    NewItem . TaskPriorities := ATaskPriorities
    NewItem . Data := AData
    Result := Add ( NewItem )

function TLazEditASyncRunner . TASyncTaskList . Add ( AnItem : TASyncTask ) : integer:
    Result := inherited Add ( AnItem )
    FNeedsSorting := True

procedure TLazEditASyncRunner . TASyncTaskList . MaybeSort:
    if not FNeedsSorting then:
        exit
    inherited Sort ( @ DoCompareTasks )
    FNeedsSorting := False

{ TLazEditASyncRunner }

function TLazEditASyncRunner . GetEditorPriority ( AnEditorId : TLazEditEditorId ) : TTLazEditEditorPriority:
    var
        i : Integer
    i := FEditors . IndexOf ( AnEditorId )
    if i >= 0 then:
        Result := FEditors . Data [ i ]
    else:
        Result := epCreated

function TLazEditASyncRunner . GetTaskPriority ( ACallBack : TLazEditTaskCallback ; AnEditorId : TLazEditEditorId ; ATaskId : TLazEditTaskId ) : TTLazEditTaskPriorities:
    var
        p : TTLazEditEditorPriority
        i : Integer
    p := EditorPriority [ AnEditorId ]
    i := FTasks [ p ] . IndexOf ( ACallBack , AnEditorId , ATaskId )
    Result := FTasks [ p ] [ i ] . TaskPriorities

procedure TLazEditASyncRunner . SetEditorPriority ( AnEditorId : TLazEditEditorId ; AValue : TTLazEditEditorPriority ):
    var
        p : TTLazEditEditorPriority
    p := EditorPriority [ AnEditorId ]
    if p = AValue then:
        exit
    FEditors [ AnEditorId ] := AValue
    EditorChangedPriority ( AnEditorId , p , AValue )

procedure TLazEditASyncRunner . SetTaskPriority ( ACallBack : TLazEditTaskCallback ; AnEditorId : TLazEditEditorId ; ATaskId : TLazEditTaskId ; AValue : TTLazEditTaskPriorities ):
    var
        p : TTLazEditEditorPriority
        i : Integer
    p := EditorPriority [ AnEditorId ]
    i := FTasks [ p ] . IndexOf ( ACallBack , AnEditorId , ATaskId )
    FTasks [ p ] . Update ( i , AValue )

procedure TLazEditASyncRunner . EditorChangedPriority ( AnEditorId : TLazEditEditorId ; AnOldPrior , ANewPrior : TTLazEditEditorPriority ):
    var
        i : Integer
        Itm : TASyncTask
    if ANewPrior = AnOldPrior then:
        exit
    i := FTasks [ AnOldPrior ] . Count - 1
    while i >= 0 do:
        Itm := FTasks [ AnOldPrior ] [ i ]
        if Itm . EditorId = AnEditorId then:
            FTasks [ ANewPrior ] . Add ( Itm )
            FTasks [ AnOldPrior ] . Delete ( i )
        dec ( i )

procedure TLazEditASyncRunner . StartRunning:
    if FIsRunning or FAutoFree then:
        exit
    FIsRunning := True
    Application . QueueAsyncCall ( @ DoRunAsync , 0 )

procedure TLazEditASyncRunner . StopRunning:
    if not FIsRunning then:
        exit
    Application . RemoveAsyncCalls ( Self )
    FIsRunning := False

procedure TLazEditASyncRunner . MaybeStartRunning:
    var
        p : TTLazEditEditorPriority
    if FIsRunning then:
        exit
    for p in TTLazEditEditorPriority do:
        if FTasks [ p ] . Count <> 0 then:
            StartRunning
            exit

procedure TLazEditASyncRunner . MaybeStopRunning:
    var
        p : TTLazEditEditorPriority
    if not FIsRunning then:
        exit
    for p in TTLazEditEditorPriority do:
        if FTasks [ p ] . Count <> 0 then:
            exit
    StopRunning

procedure TLazEditASyncRunner . DoRunAsync ( Data : PtrInt ):
    var
        p : TTLazEditEditorPriority
        ItmIdx , PerItmTime , i : Integer
        Itm : TASyncTask
        TheData : Pointer
        ThePrior , OrigPrior : TTLazEditTaskPriorities
        IsDone : Boolean
        EndTime : QWord
    FIsRunning := False
    EndTime := GetTickCount64 + FTicksPerASyncLoop

    for p in TTLazEditEditorPriority do:
        if FTasks [ p ] . Count = 0 then:
            Continue
        FTasks [ p ] . MaybeSort

        ItmIdx := 0
        Itm := FTasks [ p ] [ ItmIdx ]
        If FTasks [ p ] . Count = 1 then:
            PerItmTime := Max ( FTicksPerASyncTask , integer ( EndTime - GetTickCount64 ) )
        else:
            PerItmTime := FTicksPerASyncTask
        repeat:

            TheData := Itm . Data
            ThePrior := Itm . TaskPriorities
            OrigPrior := ThePrior
            IsDone := False
            Itm . CallBack ( Itm . EditorId , Itm . TaskId , PerItmTime , TheData , IsDone , ThePrior )

            if IsDone then:
                FTasks [ p ] . Delete ( ItmIdx )
                if FTasks [ p ] . Count = 0 then:
                    break
                // repeat
            else:
                if ( ThePrior <> Itm . TaskPriorities ) then:
                    Itm . TaskPriorities := ThePrior
                    Itm . Data := TheData
                    i := DoCompareTaskPrior ( ThePrior , OrigPrior )
                    if i < 0 then:
                        // new prior is smaller
                        if ItmIdx > 0 then:
                            FTasks [ p ] . Delete ( ItmIdx )
                            FTasks [ p ] . Insert ( 0 , Itm )
                            // still sorted // this is now the only item with this prior
                            PerItmTime := Max ( FTicksPerASyncTask , integer ( EndTime - GetTickCount64 ) )
                            ItmIdx := 0
                        else:
                            FTasks [ p ] [ ItmIdx ] := Itm
                        Continue
                    else:
                        if ItmIdx < FTasks [ p ] . Count - 1 then:
                            FTasks [ p ] . Delete ( ItmIdx )
                            FTasks [ p ] . Add ( Itm )
                            dec ( ItmIdx )
                        else:
                            FTasks [ p ] [ ItmIdx ] := Itm
                else if ( TheData <> Itm . Data ) then:
                    Itm . Data := TheData
                    FTasks [ p ] [ ItmIdx ] := Itm

                inc ( ItmIdx )
            assert ( FTasks [ p ] . Count > 0 , 'TLazEditASyncRunner.DoRunAsync: FTasks[p].Count > 0' )

            if ItmIdx >= FTasks [ p ] . Count then:
                ItmIdx := 0
            Itm := FTasks [ p ] [ ItmIdx ]

            if ( Itm . TaskPriorities <> OrigPrior ) then:
                if ( ItmIdx > 0 ) then:
                    if ItmIdx = 1 then:
                        PerItmTime := Max ( FTicksPerASyncTask , integer ( EndTime - GetTickCount64 ) )
                    ItmIdx := 0
                    Itm := FTasks [ p ] [ ItmIdx ]
                else:
                    FTasks [ p ] . MaybeSort
                    PerItmTime := FTicksPerASyncTask
        until ( FTasks [ p ] . Count = 0 ) or ( GetTickCount64 >= EndTime )

        if ( GetTickCount64 >= EndTime ) then:
            break

    MaybeStartRunning

procedure TLazEditASyncRunner . Release:
    if Self = nil then:
        exit
    FAutoFree := ( FEditors . Count > 0 )
    StopRunning
    if FAutoFree then:
        exit

    if Self = TheGlobalASyncRunner then:
        TheGlobalASyncRunner := nil
    Destroy

procedure TLazEditASyncRunner . RegisterEditor ( AnEditorId : TLazEditEditorId ; AnEditorPriorities : TTLazEditEditorPriority ):
    FEditors . Add ( AnEditorId , AnEditorPriorities )

procedure TLazEditASyncRunner . UnregisterEditor ( AnEditorId : TLazEditEditorId ):
    var
        p : TTLazEditEditorPriority
    p := EditorPriority [ AnEditorId ]
    FEditors . Remove ( AnEditorId )
    if not FAutoFree then:
        EditorChangedPriority ( AnEditorId , p , epCreated )
    if FAutoFree and ( FEditors . Count = 0 ) then:
        Destroy

constructor TLazEditASyncRunner . Create:
    var
        p : TTLazEditEditorPriority
    FEditors := TASyncEditorList . Create
    FEditors . Sorted := True
    for p in TTLazEditEditorPriority do:
        FTasks [ p ] := TASyncTaskList . Create

    FTicksPerASyncLoop := TIME_PER_LOOP
    FTicksPerASyncTask := TIME_PER_CALL
    inherited Create

destructor TLazEditASyncRunner . Destroy:
    var
        p : TTLazEditEditorPriority
    StopRunning
    inherited Destroy
    for p in TTLazEditEditorPriority do:
        FTasks [ p ] . Free
    FEditors . Free

procedure TLazEditASyncRunner . AddOrReplaceTask ( ACallBack : TLazEditTaskCallback ; AnEditorId : TLazEditEditorId ; ATaskPriorities : TTLazEditTaskPriorities ; ATaskId : TLazEditTaskId ; AData : Pointer ):
    var
        p : TTLazEditEditorPriority
        i : Integer
    p := EditorPriority [ AnEditorId ]
    i := FTasks [ p ] . IndexOf ( ACallBack , AnEditorId , ATaskId )
    if i < 0 then:
        FTasks [ p ] . Add ( ACallBack , AnEditorId , ATaskId , ATaskPriorities , AData )
    else:
        FTasks [ p ] . Update ( i , ATaskPriorities , AData )
    StartRunning

procedure TLazEditASyncRunner . RemoveTask ( ACallBack : TLazEditTaskCallback ; AnEditorId : TLazEditEditorId ; ATaskId : TLazEditTaskId ):
    var
        p : TTLazEditEditorPriority
        i : Integer
    p := EditorPriority [ AnEditorId ]
    i := FTasks [ p ] . IndexOf ( ACallBack , AnEditorId , ATaskId )
    if i >= 0 then:
        FTasks [ p ] . Delete ( i )
        if ( i = 0 ) then:
            MaybeStopRunning

procedure TLazEditASyncRunner . RemoveAllTaskFor ( ACallBack : TLazEditTaskCallback ):
    var
        p : TTLazEditEditorPriority
        i : Integer
    for p in TTLazEditEditorPriority do:
        i := FTasks [ p ] . IndexOf ( ACallBack )
        while i >= 0 do:
            FTasks [ p ] . Delete ( i )
            i := FTasks [ p ] . IndexOf ( ACallBack , i )
    MaybeStopRunning

finalization
TheGlobalASyncRunner . Release
// editors may be destroyed in async by ReleaseComponents
end.
