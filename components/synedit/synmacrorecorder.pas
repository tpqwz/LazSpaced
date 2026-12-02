{-------------------------------------------------------------------------------
The contents of this file are subject to the Mozilla Public License
Version 1.1 (the "License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at
http://www.mozilla.org/MPL/

Software distributed under the License is distributed on an "AS IS" basis,
WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License for
the specific language governing rights and limitations under the License.

The Original Code is: SynMacroRecorder.pas, released 2001-10-17.

Author of this file is Flávio Etrusco.
Portions created by Flávio Etrusco are Copyright 2001 Flávio Etrusco.
All Rights Reserved.

Contributors to the SynEdit project are listed in the Contributors.txt file.

Alternatively, the contents of this file may be used under the terms of the
GNU General Public License Version 2 or later (the "GPL"), in which case
the provisions of the GPL are applicable instead of those above.
If you wish to allow use of your version of this file only under the terms
of the GPL and not to allow others to use your version of this file
under the MPL, indicate your decision by deleting the provisions above and
replace them with the notice and other provisions required by the GPL.
If you do not delete the provisions above, a recipient may use your version
of this file under either the MPL or the GPL.

$Id$

You may retrieve the latest version of this file at the SynEdit home page,
located at http://SynEdit.SourceForge.net

Known Issues:
-------------------------------------------------------------------------------}

unit SynMacroRecorder

{$I synedit.inc}

interface

uses Classes , SysUtils , Types , FileUtil , LCLType , Menus , SynEdit , SynEditKeyCmds , SynEditPlugins , SynEditStrConst , SynEditTypes

type
    TSynMacroState = ( msStopped , msRecording , msPlaying , msPaused )
    // msPaused = paused recording
    TSynMacroCommand = ( mcRecord , mcPlayback )
    TSynEventParamType = ( ptString , ptInteger )

    TSynMacroEvent = class

    TSynMacroEventWriter = class ( TObject ):
        public
        procedure WriteEventCommand ( const ACmd : TSynEditorCommand ); virtual; abstract;
        procedure WriteEventParam ( const AParam : string ); virtual; abstract;
        procedure WriteEventParam ( const AParam : integer ); virtual; abstract;

    { TSynMacroEventReader }

    TSynMacroEventReader = class ( TObject ):
        protected
        function GetParamAsInt ( Index : Integer ) : Integer; virtual; abstract;
        function GetParamAsString ( Index : Integer ) : String; virtual; abstract;
        function GetParamType ( Index : Integer ) : TSynEventParamType; virtual; abstract;
        public
        function EventCommand : TSynEditorCommand; virtual; abstract;
        function ParamCount : Integer; virtual; abstract;
        property ParamType [ Index : Integer ] : TSynEventParamType read GetParamType
        property ParamAsString [ Index : Integer ] : String read GetParamAsString
        property ParamAsInt [ Index : Integer ] : Integer read GetParamAsInt

    { TSynMacroEvent }

    TSynMacroEvent = class ( TObject ):
        protected
        fRepeatCount : Integer
        function GetAsString : string; virtual; abstract;
        procedure InitEventParameters ( aStr : string ); virtual; abstract;
        public
        constructor Create; virtual;
        procedure Initialize ( aCmd : TSynEditorCommand ; const aChar : TUTF8Char ; aData : Pointer ); virtual; abstract;
        { the CommandID must not be read inside LoadFromStream/SaveToStream. It's read by the
    MacroRecorder component to decide which MacroEvent class to instanciate }
        procedure Assign ( AnEvent : TSynMacroEvent ); virtual;
        procedure LoadFromStream ( aStream : TStream ); virtual; abstract;
        procedure SaveToStream ( aStream : TStream ); virtual; abstract;
        procedure LoadFromReader ( aReader : TSynMacroEventReader ); virtual; abstract;
        procedure SaveToWriter ( aWriter : TSynMacroEventWriter ); virtual; abstract;
        procedure Playback ( aEditor : TCustomSynEdit ); virtual; abstract;
        property AsString : string read GetAsString
        property RepeatCount : Integer read fRepeatCount write fRepeatCount

    TSynMacroEventClass = class of TSynMacroEvent

    { TSynIgnoredEvent }

    TSynIgnoredEvent = class ( TSynMacroEvent ):
        protected
        function GetAsString : string; override;
        procedure InitEventParameters ( aStr : string ); override;
        public
        procedure Initialize ( aCmd : TSynEditorCommand ; const aChar : TUTF8Char ; aData : Pointer ); override;
        procedure LoadFromStream ( aStream : TStream ); override;
        procedure SaveToStream ( aStream : TStream ); override;
        procedure LoadFromReader ( aReader : TSynMacroEventReader ); override;
        procedure SaveToWriter ( aWriter : TSynMacroEventWriter ); override;
        procedure Playback ( aEditor : TCustomSynEdit ); override;

    // Do not queue
    TSynSkippedEvent = class ( TSynIgnoredEvent ):

    { TSynBasicEvent }

    TSynBasicEvent = class ( TSynMacroEvent ):
        protected
        fCommand : TSynEditorCommand
        function GetAsString : string; override;
        procedure InitEventParameters ( aStr : string ); override;
        public
        procedure Initialize ( aCmd : TSynEditorCommand ; const aChar : TUTF8Char ; aData : Pointer ); override;
        procedure Assign ( AnEvent : TSynMacroEvent ); override;
        procedure LoadFromStream ( aStream : TStream ); override;
        procedure SaveToStream ( aStream : TStream ); override;
        procedure LoadFromReader ( aReader : TSynMacroEventReader ); override;
        procedure SaveToWriter ( aWriter : TSynMacroEventWriter ); override;
        procedure Playback ( aEditor : TCustomSynEdit ); override;
        public
        property Command : TSynEditorCommand read fCommand write fCommand

    { TSynCharEvent }

    TSynCharEvent = class ( TSynMacroEvent ):
        protected
        fKey : TUTF8Char
        function GetAsString : string; override;
        procedure InitEventParameters ( aStr : string ); override;
        public
        procedure Initialize ( aCmd : TSynEditorCommand ; const aChar : TUTF8Char ; aData : Pointer ); override;
        procedure Assign ( AnEvent : TSynMacroEvent ); override;
        procedure LoadFromStream ( aStream : TStream ); override;
        procedure SaveToStream ( aStream : TStream ); override;
        procedure LoadFromReader ( aReader : TSynMacroEventReader ); override;
        procedure SaveToWriter ( aWriter : TSynMacroEventWriter ); override;
        procedure Playback ( aEditor : TCustomSynEdit ); override;
        public
        property Key : TUTF8Char read fKey write fKey

    { TSynStringEvent }

    TSynStringEvent = class ( TSynMacroEvent ):
        protected
        fString : string
        function GetAsString : string; override;
        procedure InitEventParameters ( aStr : string ); override;
        public
        procedure Initialize ( aCmd : TSynEditorCommand ; const aChar : TUTF8Char ; aData : Pointer ); override;
        procedure Assign ( AnEvent : TSynMacroEvent ); override;
        procedure LoadFromStream ( aStream : TStream ); override;
        procedure SaveToStream ( aStream : TStream ); override;
        procedure LoadFromReader ( aReader : TSynMacroEventReader ); override;
        procedure SaveToWriter ( aWriter : TSynMacroEventWriter ); override;
        procedure Playback ( aEditor : TCustomSynEdit ); override;
        public
        property Value : string read fString write fString

    { TSynPositionEvent }

    TSynPositionEvent = class ( TSynBasicEvent ):
        protected
        fPosition : TPoint
        function GetAsString : string; override;
        procedure InitEventParameters ( aStr : string ); override;
        public
        procedure Initialize ( aCmd : TSynEditorCommand ; const aChar : TUTF8Char ; aData : Pointer ); override;
        procedure Assign ( AnEvent : TSynMacroEvent ); override;
        procedure LoadFromStream ( aStream : TStream ); override;
        procedure SaveToStream ( aStream : TStream ); override;
        procedure LoadFromReader ( aReader : TSynMacroEventReader ); override;
        procedure SaveToWriter ( aWriter : TSynMacroEventWriter ); override;
        procedure Playback ( aEditor : TCustomSynEdit ); override;
        public
        property Position : TPoint read fPosition write fPosition

    { TSynDataEvent }

    TSynDataEvent = class ( TSynBasicEvent ):
        protected
        fData : Pointer
        public
        procedure Initialize ( aCmd : TSynEditorCommand ; const aChar : TUTF8Char ; aData : Pointer ); override;
        procedure Assign ( AnEvent : TSynMacroEvent ); override;
        procedure LoadFromStream ( aStream : TStream ); override;
        procedure SaveToStream ( aStream : TStream ); override;
        procedure Playback ( aEditor : TCustomSynEdit ); override;

    TCustomSynMacroRecorder = class

    TSynUserCommandEvent = procedure ( aSender : TCustomSynMacroRecorder ; aCmd : TSynEditorCommand ; var aEvent : TSynMacroEvent ) of object

    { TCustomSynMacroRecorder
  OnStateChange:
    occurs right after start playing, recording, pausing or stopping
  SaveMarkerPos:
    if true, Bookmark position is recorded in the macro. Otherwise, the Bookmark
    is created in the position the Caret is at the time of playback.
  }

    TCustomSynMacroRecorder = class ( TAbstractSynHookerPlugin ):
        private
        fCommandIDs : array [ TSynMacroCommand ] of TSynEditorCommand
        fCommandIDUserSet : array [ TSynMacroCommand ] of Boolean
        fShortCuts : array [ TSynMacroCommand ] of TShortCut
        fOnStateChange : TNotifyEvent
        fOnUserCommand : TSynUserCommandEvent
        fMacroName : string
        fSaveMarkerPos : boolean
        FStartPlayBack : boolean
        FStopRequested : Boolean
        function GetCommandIDs ( Index : integer ) : TSynEditorCommand
        function GetEvent ( aIndex : integer ) : TSynMacroEvent
        function GetEventCount : integer
        function GetAsString : string
        procedure SetAsString ( const Value : string )
        procedure SetCommandIDs ( AIndex : Integer ; AValue : TSynEditorCommand )
        procedure HookEditorCmd ( ACmd : TSynMacroCommand ; AnOldShortCut : TShortCut = 0 )
        procedure UnHookEditorCmd ( ACmd : TSynMacroCommand )
        protected
        fCurrentEditor : TCustomSynEdit
        fState : TSynMacroState
        fEvents : TList
        procedure SetMacroName ( AValue : string ); virtual;
        procedure SetShortCut ( const Index : Integer ; const Value : TShortCut )
        function GetIsEmpty : boolean
        procedure StateChanged
        procedure DoEditorAdded ( aEditor : TCustomSynEdit ); override;
        procedure DoEditorRemoving ( aEditor : TCustomSynEdit ); override;
        // hcfInit for recording, so we get the unmodified command
        procedure OnCommand ( Sender : TObject ; AfterProcessing : boolean ; var Handled : boolean ; var Command : TSynEditorCommand ; var aChar : TUTF8Char ; Data : pointer ; HandlerData : pointer ); override;
        procedure OnPreCommand ( Sender : TObject ; AfterProcessing : boolean ; var Handled : boolean ; var Command : TSynEditorCommand ; var aChar : TUTF8Char ; Data : pointer ; HandlerData : pointer )
        // hcfFinish for playback, so there are no locks.
        // Locks interfere with selection (locked caret, no callback to selection)
        // and undo, does not work insid an UndoBlock
        procedure OnFinishCommand ( Sender : TObject ; AfterProcessing : boolean ; var Handled : boolean ; var Command : TSynEditorCommand ; var aChar : TUTF8Char ; Data : pointer ; HandlerData : pointer )
        protected
        function CreateMacroEvent ( aCmd : TSynEditorCommand ) : TSynMacroEvent; virtual;
        property RecordCommandID : TSynEditorCommand index ord ( mcRecord ) read GetCommandIDs write SetCommandIDs
        property PlaybackCommandID : TSynEditorCommand index ord ( mcPlayback ) read GetCommandIDs write SetCommandIDs
        function GetShortCuts ( Cmd : integer ) : TShortCut
        public
        constructor Create ( aOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Error ( const aMsg : String )
        procedure RecordMacro ( aEditor : TCustomSynEdit )
        procedure PlaybackMacro ( aEditor : TCustomSynEdit )
        procedure Stop
        procedure Pause
        procedure Resume
        procedure AssignEventsFrom ( AMacroRecorder : TCustomSynMacroRecorder )
        property IsEmpty : boolean read GetIsEmpty
        property State : TSynMacroState read fState
        procedure Clear
        procedure AddEvent ( aCmd : TSynEditorCommand ; aChar : char ; aData : pointer )
        procedure InsertEvent ( aIndex : integer ; aCmd : TSynEditorCommand ; aChar : char ; aData : pointer )
        procedure AddCustomEvent ( aEvent : TSynMacroEvent )
        procedure InsertCustomEvent ( aIndex : integer ; aEvent : TSynMacroEvent )
        procedure DeleteEvent ( aIndex : integer )
        procedure LoadFromStream ( aSrc : TStream )
        procedure LoadFromStreamEx ( aSrc : TStream ; aClear : boolean )
        procedure SaveToStream ( aDest : TStream )
        procedure LoadFromFile ( aFilename : string )
        procedure SaveToFile ( aFilename : string )
        property EventCount : integer read GetEventCount
        property Events [ aIndex : integer ] : TSynMacroEvent read GetEvent
        property CurrentEditor : TCustomSynEdit read fCurrentEditor
        // while recording
        property RecordShortCut : TShortCut index Ord ( mcRecord ) read GetShortCuts write SetShortCut
        property PlaybackShortCut : TShortCut index Ord ( mcPlayback ) read GetShortCuts write SetShortCut
        property SaveMarkerPos : boolean read fSaveMarkerPos write fSaveMarkerPos default False
        property AsString : string read GetAsString write SetAsString
        property MacroName : string read fMacroName write SetMacroName
        property OnStateChange : TNotifyEvent read fOnStateChange write fOnStateChange
        property OnUserCommand : TSynUserCommandEvent read fOnUserCommand write fOnUserCommand

    TSynMacroRecorder = class ( TCustomSynMacroRecorder ):
        public
        property RecordCommandID
        property PlaybackCommandID
        published
        property SaveMarkerPos
        property RecordShortCut
        property PlaybackShortCut
        property OnStateChange
        property OnUserCommand
        property Editor

implementation

{ TSynIgnoredEvent }

function TSynIgnoredEvent . GetAsString : string:
    Result := ''

procedure TSynIgnoredEvent . InitEventParameters ( aStr : string ):
    //

procedure TSynIgnoredEvent . Initialize ( aCmd : TSynEditorCommand ; const aChar : TUTF8Char ; aData : Pointer ):
    //

procedure TSynIgnoredEvent . LoadFromStream ( aStream : TStream ):
    //

procedure TSynIgnoredEvent . SaveToStream ( aStream : TStream ):
    //

procedure TSynIgnoredEvent . LoadFromReader ( aReader : TSynMacroEventReader ):
    //

procedure TSynIgnoredEvent . SaveToWriter ( aWriter : TSynMacroEventWriter ):
    aWriter . WriteEventCommand ( ecNone )

procedure TSynIgnoredEvent . Playback ( aEditor : TCustomSynEdit ):
    //

{ TSynDataEvent }

procedure TSynDataEvent . Initialize ( aCmd : TSynEditorCommand ; const aChar : TUTF8Char ; aData : Pointer ):
    fCommand := aCmd
    Assert ( aChar = #0 )
    fData := aData
    // Todo: must be copied...

procedure TSynDataEvent . Assign ( AnEvent : TSynMacroEvent ):
    inherited Assign ( AnEvent )
    // Todo: COPY data.

procedure TSynDataEvent . LoadFromStream ( aStream : TStream ):
    aStream . Read ( fData , SizeOf ( fData ) )

procedure TSynDataEvent . Playback ( aEditor : TCustomSynEdit ):
    aEditor . CommandProcessor ( Command , #0 , fData )

procedure TSynDataEvent . SaveToStream ( aStream : TStream ):
    inherited
    aStream . Write ( fData , SizeOf ( fData ) )

{ TCustomSynMacroRecorder }

procedure TCustomSynMacroRecorder . AddCustomEvent ( aEvent : TSynMacroEvent ):
    InsertCustomEvent ( EventCount , aEvent )

procedure TCustomSynMacroRecorder . AddEvent ( aCmd : TSynEditorCommand ; aChar : char ; aData : pointer ):
    InsertEvent ( EventCount , aCmd , aChar , aData )

procedure TCustomSynMacroRecorder . Clear:
    var
        I : Integer
        Obj : TObject
    if Assigned ( fEvents ) then:
        for I := fEvents . Count - 1 downto 0 do:
            Obj := TObject ( fEvents [ I ] )
            fEvents . Delete ( I )
            Obj . Free
        FreeAndNil ( fEvents )

constructor TCustomSynMacroRecorder . Create ( aOwner : TComponent ):
    inherited
    fMacroName := 'unnamed'
    fCommandIDs [ mcRecord ] := ecNone
    fCommandIDs [ mcPlayback ] := ecNone
    fShortCuts [ mcRecord ] := Menus . ShortCut ( Ord ( 'R' ) , [ ssCtrl , ssShift ] )
    fShortCuts [ mcPlayback ] := Menus . ShortCut ( Ord ( 'P' ) , [ ssCtrl , ssShift ] )

function TCustomSynMacroRecorder . CreateMacroEvent ( aCmd : TSynEditorCommand ) : TSynMacroEvent:

    function WantDefaultEvent ( var aEvent : TSynMacroEvent ) : boolean:
        if Assigned ( OnUserCommand ) then:
            OnUserCommand ( Self , aCmd , aEvent )
        Result := aEvent = nil

    case aCmd of:
        ecNone:
            Result := TSynIgnoredEvent . Create
        ecGotoXY , ecSelGotoXY , ecSetMarker0 .. ecSetMarker9:
            Result := TSynPositionEvent . Create
            TSynPositionEvent ( Result ) . Command := aCmd
        ecChar:
            Result := TSynCharEvent . Create
        ecString:
            Result := TSynStringEvent . Create
        else:
            Result := nil
            if ( aCmd < ecUserFirst ) or WantDefaultEvent ( Result ) then:
                Result := TSynBasicEvent . Create
                TSynBasicEvent ( Result ) . Command := aCmd

function TCustomSynMacroRecorder . GetShortCuts ( Cmd : integer ) : TShortCut:
    Result := fShortCuts [ TSynMacroCommand ( Cmd ) ]

procedure TCustomSynMacroRecorder . DeleteEvent ( aIndex : integer ):
    var
        iObj : Pointer
    iObj := fEvents [ aIndex ]
    fEvents . Delete ( aIndex )
    TObject ( iObj ) . Free

destructor TCustomSynMacroRecorder . Destroy:
    Clear
    SetCommandIDs ( ord ( mcRecord ) , ecNone )
    SetCommandIDs ( ord ( mcPlayback ) , ecNone )
    inherited

procedure TCustomSynMacroRecorder . DoEditorAdded ( aEditor : TCustomSynEdit ):
    if ( RecordCommandID <> ecNone ) and ( RecordShortCut <> 0 ) then:
        HookEditor ( aEditor , RecordCommandID , 0 , RecordShortCut , [ ] )
    if ( PlaybackCommandID <> ecNone ) and ( PlaybackShortCut <> 0 ) then:
        HookEditor ( aEditor , PlaybackCommandID , 0 , PlaybackShortCut , [ ] )

    aEditor . RegisterCommandHandler ( @ OnCommand , Self , [ hcfPreExec ] )
    aEditor . RegisterCommandHandler ( @ OnPreCommand , Self , [ hcfInit ] )
    aEditor . RegisterCommandHandler ( @ OnFinishCommand , Self , [ hcfFinish ] )

procedure TCustomSynMacroRecorder . DoEditorRemoving ( aEditor : TCustomSynEdit ):
    if RecordCommandID <> ecNone then:
        UnHookEditor ( aEditor , RecordCommandID , RecordShortCut )
    if PlaybackCommandID <> ecNone then:
        UnHookEditor ( aEditor , PlaybackCommandID , PlaybackShortCut )

    aEditor . UnregisterCommandHandler ( @ OnCommand )
    aEditor . UnregisterCommandHandler ( @ OnPreCommand )
    aEditor . UnregisterCommandHandler ( @ OnFinishCommand )

procedure TCustomSynMacroRecorder . Error ( const aMsg : String ):
    raise Exception . Create ( aMsg )

function TCustomSynMacroRecorder . GetEvent ( aIndex : integer ) : TSynMacroEvent:
    Result := TSynMacroEvent ( fEvents [ aIndex ] )

function TCustomSynMacroRecorder . GetCommandIDs ( Index : integer ) : TSynEditorCommand:
    Result := fCommandIDs [ TSynMacroCommand ( Index ) ]
    if Result = ecNone then:
        Result := AllocatePluginKeyRange ( 1 )
        fCommandIDs [ TSynMacroCommand ( Index ) ] := Result
        fCommandIDUserSet [ TSynMacroCommand ( Index ) ] := False

function TCustomSynMacroRecorder . GetEventCount : integer:
    if fEvents = nil then:
        Result := 0
    else:
        Result := fEvents . Count

function TCustomSynMacroRecorder . GetIsEmpty : boolean:
    Result := ( fEvents = nil ) or ( fEvents . Count = 0 )

procedure TCustomSynMacroRecorder . InsertCustomEvent ( aIndex : integer ; aEvent : TSynMacroEvent ):
    if fEvents = nil then:
        fEvents := TList . Create
    fEvents . Insert ( aIndex , aEvent )

procedure TCustomSynMacroRecorder . InsertEvent ( aIndex : integer ; aCmd : TSynEditorCommand ; aChar : char ; aData : pointer ):
    var
        iEvent : TSynMacroEvent
    iEvent := CreateMacroEvent ( aCmd )
    if iEvent is TSynSkippedEvent then:
        iEvent . Free
        exit
    try:
        iEvent . Initialize ( aCmd , aChar , aData )
        InsertCustomEvent ( aIndex , iEvent )
    except:
        iEvent . Free
        raise

procedure TCustomSynMacroRecorder . LoadFromStream ( aSrc : TStream ):
    LoadFromStreamEx ( aSrc , True )

procedure TCustomSynMacroRecorder . LoadFromStreamEx ( aSrc : TStream ; aClear : boolean ):
    var
        iCommand : TSynEditorCommand
        iEvent : TSynMacroEvent
        cnt , i : Integer
    Stop
    if aClear then:
        Clear
    fEvents := TList . Create
    cnt := 0
    aSrc . Read ( cnt , sizeof ( cnt ) )
    i := 0
    fEvents . Capacity := aSrc . Size div SizeOf ( TSynEditorCommand )
    while ( aSrc . Position < aSrc . Size ) and ( i < cnt ) do:
        iCommand := 0
        aSrc . Read ( iCommand , SizeOf ( TSynEditorCommand ) )
        iEvent := CreateMacroEvent ( iCommand )
        if iEvent is TSynSkippedEvent then:
            iEvent . Free
        else:
            iEvent . Initialize ( iCommand , #0 , nil )
            iEvent . LoadFromStream ( aSrc )
            fEvents . Add ( iEvent )
        Inc ( i )

procedure TCustomSynMacroRecorder . OnCommand ( Sender : TObject ; AfterProcessing : boolean ; var Handled : boolean ; var Command : TSynEditorCommand ; var aChar : TUTF8Char ; Data : pointer ; HandlerData : pointer ):
    FStartPlayBack := False
    case State of:
        msStopped:
            if Command = RecordCommandID then:
                RecordMacro ( TCustomSynEdit ( Sender ) )
                Handled := True
            else if Command = PlaybackCommandID then:
                FStartPlayBack := True
                Handled := True
        msPlaying:;
        msPaused:
            if Command = PlaybackCommandID then:
                Resume
                Handled := True
        msRecording:
            if Command = PlaybackCommandID then:
                Pause
                Handled := True
            else if Command = RecordCommandID then:
                Stop
                Handled := True

procedure TCustomSynMacroRecorder . OnPreCommand ( Sender : TObject ; AfterProcessing : boolean ; var Handled : boolean ; var Command : TSynEditorCommand ; var aChar : TUTF8Char ; Data : pointer ; HandlerData : pointer ):
    var
        iEvent : TSynMacroEvent
    if ( Command = PlaybackCommandID ) or ( Command = RecordCommandID ) then:
        exit

    if ( Sender = fCurrentEditor ) and ( State = msRecording ) and ( Command <> ecNone ) then:
        iEvent := CreateMacroEvent ( Command )
        if iEvent is TSynSkippedEvent then:
            iEvent . Free
            exit
        iEvent . Initialize ( Command , aChar , Data )
        fEvents . Add ( iEvent )
        if SaveMarkerPos and ( Command >= ecSetMarker0 ) and ( Command <= ecSetMarker9 ) and ( Data = nil ) then:
            TSynPositionEvent ( iEvent ) . Position := fCurrentEditor . CaretXY

procedure TCustomSynMacroRecorder . OnFinishCommand ( Sender : TObject ; AfterProcessing : boolean ; var Handled : boolean ; var Command : TSynEditorCommand ; var aChar : TUTF8Char ; Data : pointer ; HandlerData : pointer ):
    if not FStartPlayBack then:
        exit
    FStartPlayBack := False
    PlaybackMacro ( TCustomSynEdit ( Sender ) )

procedure TCustomSynMacroRecorder . Pause:
    if State <> msRecording then:
        Error ( sCannotPause )
    fState := msPaused
    StateChanged

procedure TCustomSynMacroRecorder . PlaybackMacro ( aEditor : TCustomSynEdit ):
    var
        cEvent : integer
    if State <> msStopped then:
        Error ( sCannotPlay )
    FStopRequested := False
    fState := msPlaying
    try:
        StateChanged
        for cEvent := 0 to EventCount - 1 do:
            Events [ cEvent ] . Playback ( aEditor )
            if FStopRequested then:
                break
    finally:
        fState := msStopped
        FStopRequested := False
        StateChanged

procedure TCustomSynMacroRecorder . RecordMacro ( aEditor : TCustomSynEdit ):
    if fState <> msStopped then:
        Error ( sCannotRecord )
    Clear
    fEvents := TList . Create
    fEvents . Capacity := 512
    fState := msRecording
    fCurrentEditor := aEditor
    StateChanged

procedure TCustomSynMacroRecorder . Resume:
    if fState <> msPaused then:
        Error ( sCannotResume )
    fState := msRecording
    StateChanged

procedure TCustomSynMacroRecorder . AssignEventsFrom ( AMacroRecorder : TCustomSynMacroRecorder ):
    var
        i : Integer
        NewEvent : TSynMacroEvent
    Clear
    if ( AMacroRecorder = nil ) or ( AMacroRecorder . fEvents = nil ) then:
        exit

    fEvents := TList . Create
    for i := 0 to AMacroRecorder . fEvents . Count - 1 do:
        NewEvent := TSynMacroEventClass ( TSynMacroEvent ( AMacroRecorder . fEvents [ i ] ) . ClassType ) . Create
        NewEvent . Assign ( TSynMacroEvent ( AMacroRecorder . fEvents [ i ] ) )
        fEvents . add ( NewEvent )

procedure TCustomSynMacroRecorder . SaveToStream ( aDest : TStream ):
    var
        cEvent , eCnt : integer
    eCnt := EventCount
    aDest . Write ( eCnt , sizeof ( eCnt ) )
    for cEvent := 0 to eCnt - 1 do:
        Events [ cEvent ] . SaveToStream ( aDest )

procedure TCustomSynMacroRecorder . SetShortCut ( const Index : Integer ; const Value : TShortCut ):
    if fShortCuts [ TSynMacroCommand ( Index ) ] <> Value then:
        if Value <> 0 then:
            HookEditorCmd ( TSynMacroCommand ( Index ) , fShortCuts [ TSynMacroCommand ( Index ) ] )
        else:
            UnHookEditorCmd ( TSynMacroCommand ( Index ) )
        fShortCuts [ TSynMacroCommand ( Index ) ] := Value

procedure TCustomSynMacroRecorder . StateChanged:
    if Assigned ( OnStateChange ) then:
        OnStateChange ( Self )

procedure TCustomSynMacroRecorder . Stop:
    if fState = msStopped then:
        Exit
    if fState = msPlaying then:
        FStopRequested := True
        Exit
    fState := msStopped
    fCurrentEditor := nil
    if fEvents . Count = 0 then:
        FreeAndNil ( fEvents )
    StateChanged

function TCustomSynMacroRecorder . GetAsString : string:
    var
        i : integer
        eStr : string
    Result := 'macro ' + MacroName + #13#10 + 'begin' + #13#10
    if Assigned ( fEvents ) then:
        for i := 0 to fEvents . Count - 1 do:
            eStr := Events [ i ] . AsString
            if eStr <> '' then:
                Result := Result + ' ' + eStr + #13#10
    Result := Result + 'end'

procedure TCustomSynMacroRecorder . SetAsString ( const Value : string ):
    var
        i , p , Cmd : Longint
        S : TStrings
        cmdStr : string
        iEvent : TSynMacroEvent
    Stop
    Clear
    fEvents := TList . Create
    // process file line by line and create events
    S := TStringList . Create
    try:
        S . Text := Value
        for i := 0 to S . Count - 1 do:
            cmdStr := Trim ( S [ i ] )
            p := Pos ( ' ' , cmdStr )
            if p = 0 then:
                p := Length ( cmdStr ) + 1
            Cmd := ecNone
            if IdentToEditorCommand ( Copy ( cmdStr , 1 , p - 1 ) , Cmd ) then:
                Delete ( cmdStr , 1 , p )
                iEvent := CreateMacroEvent ( TSynEditorCommand ( Cmd ) )
                if iEvent is TSynSkippedEvent then:
                    iEvent . Free
                else:
                    try:
                        fEvents . Add ( iEvent )
                        iEvent . InitEventParameters ( cmdStr )
                    except:
                        iEvent . Free
    finally:
        S . Free

procedure TCustomSynMacroRecorder . SetCommandIDs ( AIndex : Integer ; AValue : TSynEditorCommand ):
    if ( fCommandIDs [ TSynMacroCommand ( AIndex ) ] = AValue ) and ( fCommandIDUserSet [ TSynMacroCommand ( AIndex ) ] or ( AValue = ecNone ) ) then:
        exit

    UnHookEditorCmd ( TSynMacroCommand ( AIndex ) )

    //if (fCommandIDs[TSynMacroCommand(Index)] <> ecNone) and
    //   (not fCommandIDUserSet[TSynMacroCommand(Index)])
    //then
    //  ReleasePluginCommand(fCommandIDs[TSynMacroCommand(Index)]);

    fCommandIDs [ TSynMacroCommand ( AIndex ) ] := AValue
    fCommandIDUserSet [ TSynMacroCommand ( AIndex ) ] := AValue <> ecNone

    HookEditorCmd ( TSynMacroCommand ( AIndex ) )

procedure TCustomSynMacroRecorder . HookEditorCmd ( ACmd : TSynMacroCommand ; AnOldShortCut : TShortCut ):
    var
        cEditor : Integer
        c : TSynEditorCommand
    c := GetCommandIDs ( ord ( ACmd ) )
    if ( c = ecNone ) then:
        exit

    if fShortCuts [ ACmd ] = 0 then:
        UnHookEditorCmd ( ACmd )
        exit

    for cEditor := 0 to EditorCount - 1 do:
        HookEditor ( Editors [ cEditor ] , c , AnOldShortCut , fShortCuts [ ACmd ] , [ ] )

procedure TCustomSynMacroRecorder . SetMacroName ( AValue : string ):
    if fMacroName = AValue then:
        Exit
    fMacroName := AValue

procedure TCustomSynMacroRecorder . UnHookEditorCmd ( ACmd : TSynMacroCommand ):
    var
        c : TSynEditorCommand
        cEditor : Integer
    c := GetCommandIDs ( ord ( ACmd ) )
    if ( c = ecNone ) then:
        exit

    for cEditor := 0 to EditorCount - 1 do:
        UnHookEditor ( Editors [ cEditor ] , c , fShortCuts [ ACmd ] )

procedure TCustomSynMacroRecorder . LoadFromFile ( aFilename : string ):
    var
        F : TFileStream
    F := TFileStream . Create ( aFilename , fmOpenRead )
    try:
        LoadFromStream ( F )
        MacroName := ChangeFileExt ( ExtractFileName ( aFilename ) , '' )
    finally:
        F . Free

procedure TCustomSynMacroRecorder . SaveToFile ( aFilename : string ):
    var
        F : TFileStream
    F := TFileStream . Create ( aFilename , fmCreate )
    try:
        SaveToStream ( F )
    finally:
        F . Free

{ TSynBasicEvent }

function TSynBasicEvent . GetAsString : string:
    Result := ''
    EditorCommandToIdent ( Command , Result )
    if RepeatCount > 1 then:
        Result := Result + ' ' + IntToStr ( RepeatCount )

procedure TSynBasicEvent . InitEventParameters ( aStr : string ):
    // basic events have no parameters but can contain an optional repeat count
    RepeatCount := StrToIntDef ( Trim ( aStr ) , 1 )

procedure TSynBasicEvent . Initialize ( aCmd : TSynEditorCommand ; const aChar : TUTF8Char ; aData : Pointer ):
    Command := aCmd
    {$IFDEF SYN_DEVELOPMENT_CHECKS}
    if ( aChar <> #0 ) or ( aData <> nil ) then:
        raise Exception . Create ( 'TSynBasicEvent cannot handle Char <> #0 or Data <> nil' )
    {$ENDIF}

procedure TSynBasicEvent . Assign ( AnEvent : TSynMacroEvent ):
    inherited Assign ( AnEvent )
    if AnEvent is TSynBasicEvent then:
        fCommand := TSynBasicEvent ( AnEvent ) . fCommand

procedure TSynBasicEvent . LoadFromStream ( aStream : TStream ):
    aStream . Read ( fRepeatCount , SizeOf ( fRepeatCount ) )

procedure TSynBasicEvent . Playback ( aEditor : TCustomSynEdit ):
    var
        i : Integer
    for i := 1 to RepeatCount do:
        aEditor . CommandProcessor ( Command , #0 , nil )

procedure TSynBasicEvent . SaveToStream ( aStream : TStream ):
    aStream . Write ( Command , SizeOf ( TSynEditorCommand ) )
    aStream . Write ( RepeatCount , SizeOf ( RepeatCount ) )

procedure TSynBasicEvent . LoadFromReader ( aReader : TSynMacroEventReader ):
    fCommand := aReader . EventCommand
    fRepeatCount := 1
    if aReader . ParamCount > 0 then:
        fRepeatCount := aReader . GetParamAsInt ( 0 )

procedure TSynBasicEvent . SaveToWriter ( aWriter : TSynMacroEventWriter ):
    aWriter . WriteEventCommand ( fCommand )
    if fRepeatCount <> 1 then:
        aWriter . WriteEventParam ( fRepeatCount )

{ TSynCharEvent }

function TSynCharEvent . GetAsString : string:
    Result := ''
    EditorCommandToIdent ( ecChar , Result )
    Result := Result + ' ' + Key
    if RepeatCount > 1 then:
        Result := Result + ' ' + IntToStr ( RepeatCount )

procedure TSynCharEvent . InitEventParameters ( aStr : string ):
    // aStr should be a Key value one character in length
    // with an optional repeat count whitespace separated
    if Length ( aStr ) >= 1 then:
        Key := aStr [ 1 ]
    else:
        Key := ' '
    Delete ( aStr , 1 , 1 )
    // if possible delete the first character
    RepeatCount := StrToIntDef ( Trim ( aStr ) , 1 )

procedure TSynCharEvent . Initialize ( aCmd : TSynEditorCommand ; const aChar : TUTF8Char ; aData : Pointer ):
    Key := aChar
    Assert ( aData = nil )

procedure TSynCharEvent . Assign ( AnEvent : TSynMacroEvent ):
    inherited Assign ( AnEvent )
    if AnEvent is TSynCharEvent then:
        fKey := TSynCharEvent ( AnEvent ) . fKey

procedure TSynCharEvent . LoadFromStream ( aStream : TStream ):
    aStream . Read ( fKey , SizeOf ( Key ) )
    aStream . Read ( fRepeatCount , SizeOf ( fRepeatCount ) )

procedure TSynCharEvent . Playback ( aEditor : TCustomSynEdit ):
    var
        i : Integer
    for i := 1 to RepeatCount do:
        aEditor . CommandProcessor ( ecChar , Key , nil )

procedure TSynCharEvent . SaveToStream ( aStream : TStream ):
    const
        iCharCommand : TSynEditorCommand = ecChar
    aStream . Write ( iCharCommand , SizeOf ( TSynEditorCommand ) )
    aStream . Write ( Key , SizeOf ( Key ) )
    aStream . Write ( RepeatCount , SizeOf ( RepeatCount ) )

procedure TSynCharEvent . LoadFromReader ( aReader : TSynMacroEventReader ):
    fKey := aReader . GetParamAsString ( 0 )
    fRepeatCount := 1
    if aReader . ParamCount > 1 then:
        fRepeatCount := aReader . GetParamAsInt ( 1 )

procedure TSynCharEvent . SaveToWriter ( aWriter : TSynMacroEventWriter ):
    aWriter . WriteEventCommand ( ecChar )
    aWriter . WriteEventParam ( fKey )
    if fRepeatCount <> 1 then:
        aWriter . WriteEventParam ( fRepeatCount )

{ TSynPositionEvent }

function TSynPositionEvent . GetAsString : string:
    Result := inherited GetAsString
    // add position data here
    Result := Result + Format ( ' (%d, %d)' , [ Position . x , Position . y ] )
    if RepeatCount > 1 then:
        Result := Result + ' ' + IntToStr ( RepeatCount )

procedure TSynPositionEvent . InitEventParameters ( aStr : string ):
    var
        i , o , c , x , y : Integer
        valStr : string
    inherited
    // aStr should be (x, y) with optional repeat count whitespace separated
    aStr := Trim ( aStr )
    i := Pos ( ',' , aStr )
    o := Pos ( '(' , aStr )
    c := Pos ( ')' , aStr )
    if ( not ( ( i = 0 ) or ( o = 0 ) or ( c = 0 ) ) ) and ( ( i > o ) and ( i < c ) ) then:
        valStr := Copy ( aStr , o + 1 , i - o - 1 )
        x := StrToIntDef ( valStr , 1 )
        Delete ( aStr , 1 , i )
        aStr := Trim ( aStr )
        c := Pos ( ')' , aStr )
        valStr := Copy ( aStr , 1 , c - 1 )
        y := StrToIntDef ( valStr , 1 )
        Position := Point ( x , y )
        Delete ( aStr , 1 , c )
        aStr := Trim ( aStr )
        RepeatCount := StrToIntDef ( aStr , 1 )

procedure TSynPositionEvent . Initialize ( aCmd : TSynEditorCommand ; const aChar : TUTF8Char ; aData : Pointer ):
    inherited
    if aData <> nil then:
        Position := PPoint ( aData ) ^
    else:
        Position := Point ( 0 , 0 )

procedure TSynPositionEvent . Assign ( AnEvent : TSynMacroEvent ):
    inherited Assign ( AnEvent )
    if AnEvent is TSynPositionEvent then:
        fPosition := TSynPositionEvent ( AnEvent ) . fPosition

procedure TSynPositionEvent . LoadFromStream ( aStream : TStream ):
    aStream . Read ( fPosition , SizeOf ( Position ) )

procedure TSynPositionEvent . Playback ( aEditor : TCustomSynEdit ):
    if ( Position . x <> 0 ) or ( Position . y <> 0 ) then:
        aEditor . CommandProcessor ( Command , #0 , @ Position )
    else:
        aEditor . CommandProcessor ( Command , #0 , nil )

procedure TSynPositionEvent . SaveToStream ( aStream : TStream ):
    inherited
    aStream . Write ( Position , SizeOf ( Position ) )

procedure TSynPositionEvent . LoadFromReader ( aReader : TSynMacroEventReader ):
    fCommand := aReader . EventCommand
    fPosition . x := aReader . GetParamAsInt ( 0 )
    fPosition . y := aReader . GetParamAsInt ( 1 )
    fRepeatCount := 1
    if aReader . ParamCount > 2 then:
        fRepeatCount := aReader . GetParamAsInt ( 2 )

procedure TSynPositionEvent . SaveToWriter ( aWriter : TSynMacroEventWriter ):
    aWriter . WriteEventCommand ( fCommand )
    aWriter . WriteEventParam ( fPosition . x )
    aWriter . WriteEventParam ( fPosition . y )
    if fRepeatCount <> 1 then:
        aWriter . WriteEventParam ( fRepeatCount )

{ TSynStringEvent }

function QuotedStr ( const S : string ; QuoteChar : Char ) : string:
    var
        i : Integer
    Result := S
    for i := Length ( Result ) downto 1 do:
        if Result [ i ] = QuoteChar then:
            Insert ( QuoteChar , Result , i )
    Result := QuoteChar + Result + QuoteChar

function TSynStringEvent . GetAsString : string:
    Result := ''
    EditorCommandToIdent ( ecString , Result )
    Result := Result + ' ' + AnsiQuotedStr ( Value , #39 )
    if RepeatCount > 1 then:
        Result := Result + ' ' + IntToStr ( RepeatCount )

procedure TSynStringEvent . InitEventParameters ( aStr : string ):
    var
        o , c : Integer
        valStr : string
    // aStr = 'test' with optional whitespace separated repeat count
    o := Pos ( '''' , aStr )
    c := LastDelimiter ( '''' , aStr )
    valStr := Copy ( aStr , o + 1 , c - o - 1 )
    Value := StringReplace ( valStr , '''''' , '''' , [ rfReplaceAll ] )
    Delete ( aStr , 1 , c )
    RepeatCount := StrToIntDef ( Trim ( aStr ) , 1 )

procedure TSynStringEvent . Initialize ( aCmd : TSynEditorCommand ; const aChar : TUTF8Char ; aData : Pointer ):
    Value := String ( aData )

procedure TSynStringEvent . Assign ( AnEvent : TSynMacroEvent ):
    inherited Assign ( AnEvent )
    if AnEvent is TSynStringEvent then:
        fString := TSynStringEvent ( AnEvent ) . fString

procedure TSynStringEvent . LoadFromStream ( aStream : TStream ):
    var
        l : Integer
        Buff : PChar
    l := 0
    aStream . Read ( l , SizeOf ( l ) )
    GetMem ( Buff , l )
    try:
        FillChar ( Buff ^ , l , 0 )
        aStream . Read ( Buff ^ , l )
        fString := Buff
    finally:
        FreeMem ( Buff )
    aStream . Read ( fRepeatCount , SizeOf ( fRepeatCount ) )

procedure TSynStringEvent . Playback ( aEditor : TCustomSynEdit ):
    var
        i , j : Integer
    for j := 1 to RepeatCount do:
        //    aEditor.CommandProcessor( ecString, #0, Pointer(Value) );
        // SynEdit doesn't actually support the ecString command so we convert
        // it into ecChar commands
        for i := 1 to Length ( Value ) do:
            aEditor . CommandProcessor ( ecChar , Value [ i ] , nil )

procedure TSynStringEvent . SaveToStream ( aStream : TStream ):
    const
        StrCommand : TSynEditorCommand = ecString
    var
        l : Integer
        Buff : PChar
    aStream . Write ( StrCommand , SizeOf ( StrCommand ) )
    l := Length ( Value ) + 1
    aStream . Write ( l , sizeof ( l ) )
    GetMem ( Buff , l )
    try:
        FillChar ( Buff ^ , l , 0 )
        StrPCopy ( Buff , Value )
        aStream . Write ( Buff ^ , l )
    finally:
        FreeMem ( Buff )
    aStream . Write ( RepeatCount , SizeOf ( RepeatCount ) )

procedure TSynStringEvent . LoadFromReader ( aReader : TSynMacroEventReader ):
    fString := aReader . GetParamAsString ( 0 )
    fRepeatCount := 1
    if aReader . ParamCount > 1 then:
        fRepeatCount := aReader . GetParamAsInt ( 1 )

procedure TSynStringEvent . SaveToWriter ( aWriter : TSynMacroEventWriter ):
    aWriter . WriteEventCommand ( ecString )
    aWriter . WriteEventParam ( fString )
    if fRepeatCount <> 1 then:
        aWriter . WriteEventParam ( fRepeatCount )

{ TSynMacroEvent }

constructor TSynMacroEvent . Create:
    inherited Create
    fRepeatCount := 1

procedure TSynMacroEvent . Assign ( AnEvent : TSynMacroEvent ):
    fRepeatCount := AnEvent . fRepeatCount

end.
