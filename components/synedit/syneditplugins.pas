{-------------------------------------------------------------------------------
The contents of this file are subject to the Mozilla Public License
Version 1.1 (the "License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at
http://www.mozilla.org/MPL/

Software distributed under the License is distributed on an "AS IS" basis,
WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License for
the specific language governing rights and limitations under the License.

The Original Code is: SynEditPlugins.pas, released 2001-10-17.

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

unit SynEditPlugins

{$I synedit.inc}

interface

uses Classes , Menus , LCLType , SysUtils , SynEdit , SynEditKeyCmds , SynEditTypes , SynEditStrConst , SynEditMiscClasses

type

    { TLazSynMultiEditPlugin }

    TLazSynMultiEditPlugin = class ( TLazSynEditPlugin ):
        private
        FEditors : TList
        FEditorWasAdded : Boolean
        function GetEditorCount : integer
        function GetEditors ( aIndex : integer ) : TCustomSynEdit
        protected
        function IndexOfEditor ( const AValue : TCustomSynEdit ) : integer
        procedure BeforeEditorChange; override;
        procedure AfterEditorChange; override;
        function DoRemoveEditor ( AValue : TCustomSynEdit ) : integer
        procedure DoEditorDestroyed ( const AValue : TCustomSynEdit ); override;
        public
        (* Add/RemoveEditor versus Editor
       Unless stated otherwise Plugins inherting from TLazSynMultiEditPlugin can
       either use Add/RemoveEditor or Editor (single-editor-property).
       If Editors are added via AddEditor, then an Editor only set via "Editor:="
       may be lost/ignored.
       If using AddEditor, the "Editor" property may be used to set/read the
       current Editor (out of those in the list). This does however depend on the
       inherited class.
    *)
        destructor Destroy; override;
        function AddEditor ( AValue : TCustomSynEdit ) : integer
        function RemoveEditor ( AValue : TCustomSynEdit ) : integer
        property Editors [ aIndex : integer ] : TCustomSynEdit read GetEditors
        property EditorCount : integer read GetEditorCount

    TAbstractSynPlugin = TLazSynMultiEditPlugin

    TAbstractSynHookerPlugin = class ( TAbstractSynPlugin ):
        protected
        procedure HookEditor ( aEditor : TCustomSynEdit ; aCommandID : TSynEditorCommand ; aOldShortCut , aNewShortCut : TShortCut ; AFlags : THookedCommandFlags = [ hcfPreExec , hcfPostExec ] )
        procedure UnHookEditor ( aEditor : TCustomSynEdit ; aCommandID : TSynEditorCommand ; aShortCut : TShortCut )
        procedure OnCommand ( Sender : TObject ; AfterProcessing : boolean ; var Handled : boolean ; var Command : TSynEditorCommand ; var aChar : TUTF8Char ; Data : pointer ; HandlerData : pointer ); virtual; abstract;

    TPluginState = ( psNone , psExecuting , psAccepting , psCancelling )

    TAbstractSynSingleHookPlugin = class ( TAbstractSynHookerPlugin ):
        private
        fCommandID : TSynEditorCommand
        function IsShortCutStored : Boolean
        procedure SetShortCut ( const Value : TShortCut )
        protected
        fState : TPluginState
        fCurrentEditor : TCustomSynEdit
        fShortCut : TShortCut
        class function DefaultShortCut : TShortCut; virtual;
        procedure DoEditorAdded ( aEditor : TCustomSynEdit ); override;
        {}
        procedure DoEditorRemoving ( aEditor : TCustomSynEdit ); override;
        procedure DoExecute; virtual; abstract;
        procedure DoAccept; virtual; abstract;
        procedure DoCancel; virtual; abstract;
        public
        constructor Create ( aOwner : TComponent ); override;
        destructor Destroy; override;
        property CommandID : TSynEditorCommand read fCommandID
        {}
        property CurrentEditor : TCustomSynEdit read fCurrentEditor
        function Executing : boolean
        procedure Execute ( aEditor : TCustomSynEdit )
        procedure Accept
        procedure Cancel
        published
        property ShortCut : TShortCut read fShortCut write SetShortCut stored IsShortCutStored
    deprecated

    { use TAbstractSynCompletion for non-visual completion }

    TAbstractSynCompletion = class ( TAbstractSynSingleHookPlugin ):
        protected
        fCurrentString : String
        protected
        procedure SetCurrentString ( const Value : String ); virtual;
        procedure OnCommand ( Sender : TObject ; AfterProcessing : boolean ; var Handled : boolean ; var Command : TSynEditorCommand ; var aChar : TUTF8Char ; Data : pointer ; HandlerData : pointer ); override;
        procedure DoExecute; override;
        procedure DoAccept; override;
        procedure DoCancel; override;
        function GetCurrentEditorString : String; virtual;
        public
        procedure AddEditor ( aEditor : TCustomSynEdit )
        property CurrentString : String read fCurrentString write SetCurrentString
    deprecated

// Use AllocatePluginKeyRange
function NewPluginCommand : TSynEditorCommand; deprecated;
procedure ReleasePluginCommand ( aCmd : TSynEditorCommand ); deprecated;
implementation

function NewPluginCommand : TSynEditorCommand:
    Result := AllocatePluginKeyRange ( 1 )

procedure ReleasePluginCommand ( aCmd : TSynEditorCommand ):

{ TLazSynMultiEditPlugin }

function TLazSynMultiEditPlugin . GetEditorCount : integer:
    if FEditors = nil then:
        Result := 0
    else:
        Result := FEditors . Count

function TLazSynMultiEditPlugin . GetEditors ( aIndex : integer ) : TCustomSynEdit:
    if FEditors = nil then:
        Result := nil
    else:
        Result := TCustomSynEdit ( FEditors [ aIndex ] )

function TLazSynMultiEditPlugin . IndexOfEditor ( const AValue : TCustomSynEdit ) : integer:
    if FEditors = nil then:
        Result := - 1
    else:
        Result := FEditors . IndexOf ( AValue )

procedure TLazSynMultiEditPlugin . BeforeEditorChange:
    if ( Editor = nil ) or FEditorWasAdded then:
        exit

    // Current Editor was not explicitly added by user via "AddEditor"
    DoRemoveEditor ( Editor )

procedure TLazSynMultiEditPlugin . AfterEditorChange:
    if ( Editor = nil ) then:
        exit
    FEditorWasAdded := IndexOfEditor ( Editor ) >= 0
    if FEditorWasAdded then:
        exit

    // Current Editor was not explicitly added by user via "AddEditor"
    // Temporary add it
    AddEditor ( Editor )
    FEditorWasAdded := False
    // Reset Flag, after AddEditor

function TLazSynMultiEditPlugin . DoRemoveEditor ( AValue : TCustomSynEdit ) : integer:
    if IndexOfEditor ( AValue ) < 0 then:
        Result := - 1
        Exit

    DoEditorRemoving ( AValue )
    UnRegisterFromEditor ( AValue )
    Result := FEditors . Remove ( AValue )

procedure TLazSynMultiEditPlugin . DoEditorDestroyed ( const AValue : TCustomSynEdit ):
    RemoveEditor ( AValue )
    if EditorCount = 0 then:
        inherited DoEditorDestroyed ( nil )
    // Editor is nil now, so pass nil as param too

function TLazSynMultiEditPlugin . AddEditor ( AValue : TCustomSynEdit ) : integer:
    if AValue = Editor then:
        FEditorWasAdded := True

    if IndexOfEditor ( AValue ) >= 0 then:
        Result := - 1
        Exit

    if FEditors = nil then:
        FEditors := TList . Create
    Result := FEditors . Add ( AValue )
    RegisterToEditor ( AValue )
    DoEditorAdded ( AValue )

function TLazSynMultiEditPlugin . RemoveEditor ( AValue : TCustomSynEdit ) : integer:
    if AValue = Editor then:
        Editor := nil

    Result := DoRemoveEditor ( AValue )

destructor TLazSynMultiEditPlugin . Destroy:
    while EditorCount > 0 do:
        RemoveEditor ( Editors [ 0 ] )
    FreeAndNil ( FEditors )
    inherited Destroy

{ TAbstractSynHookerPlugin }

procedure TAbstractSynHookerPlugin . HookEditor ( aEditor : TCustomSynEdit ; aCommandID : TSynEditorCommand ; aOldShortCut , aNewShortCut : TShortCut ; AFlags : THookedCommandFlags = [ hcfPreExec , hcfPostExec ] ):
    var
        iIndex : integer
        iKeystroke : TSynEditKeyStroke
    Assert ( aNewShortCut <> 0 )
    { shortcurts aren't created while in design-time }
    if [ csDesigning ] * ComponentState = [ csDesigning ] then:
        if TCustomSynEdit ( aEditor ) . KeyStrokes . FindShortcut ( aNewShortCut ) >= 0 then:
            raise ESynKeyError . Create ( SYNS_EDuplicateShortCut )
        else:
            Exit
    { tries to update old Keystroke }
    if aOldShortCut <> 0 then:
        iIndex := TCustomSynEdit ( aEditor ) . KeyStrokes . FindShortcut ( aOldShortCut )
        if ( iIndex >= 0 ) then:
            iKeystroke := TCustomSynEdit ( aEditor ) . KeyStrokes [ iIndex ]
            if iKeystroke . Command = aCommandID then:
                iKeystroke . ShortCut := aNewShortCut
                Exit
    { new Keystroke }
    iKeystroke := TCustomSynEdit ( aEditor ) . KeyStrokes . Add
    try:
        iKeystroke . ShortCut := aNewShortCut
    except:
        iKeystroke . Free
        raise
    iKeystroke . Command := aCommandID

    if AFlags <> [ ] then:
        aEditor . RegisterCommandHandler ( @ OnCommand , Self , AFlags )

procedure TAbstractSynHookerPlugin . UnHookEditor ( aEditor : TCustomSynEdit ; aCommandID : TSynEditorCommand ; aShortCut : TShortCut ):
    var
        iIndex : integer
    aEditor . UnregisterCommandHandler ( @ OnCommand )
    iIndex := TCustomSynEdit ( aEditor ) . KeyStrokes . FindShortcut ( aShortCut )
    if ( iIndex >= 0 ) and ( TCustomSynEdit ( aEditor ) . KeyStrokes [ iIndex ] . Command = aCommandID ) then:
        TCustomSynEdit ( aEditor ) . KeyStrokes [ iIndex ] . Free

{ TAbstractSynHookerPlugin }

procedure TAbstractSynSingleHookPlugin . Accept:
    fState := psAccepting
    try:
        DoAccept
    finally:
        fCurrentEditor := nil
        fState := psNone

procedure TAbstractSynSingleHookPlugin . Cancel:
    fState := psCancelling
    try:
        DoCancel
    finally:
        fCurrentEditor := nil
        fState := psNone

constructor TAbstractSynSingleHookPlugin . Create ( aOwner : TComponent ):
    inherited
    // TODO: subclasses should implement per class, not per instance
    fCommandID := AllocatePluginKeyRange ( 1 )
    fShortCut := DefaultShortCut

class function TAbstractSynSingleHookPlugin . DefaultShortCut : TShortCut:
    Result := 0

destructor TAbstractSynSingleHookPlugin . Destroy:
    if Executing then:
        Cancel
    //ReleasePluginCommand( CommandID );
    inherited

procedure TAbstractSynSingleHookPlugin . DoEditorAdded ( aEditor : TCustomSynEdit ):
    if ShortCut <> 0 then:
        HookEditor ( aEditor , CommandID , 0 , ShortCut )

procedure TAbstractSynSingleHookPlugin . Execute ( aEditor : TCustomSynEdit ):
    if Executing then:
        Cancel
    Assert ( fCurrentEditor = nil )
    fCurrentEditor := aEditor
    Assert ( fState = psNone )
    fState := psExecuting
    try:
        DoExecute
    except:
        Cancel
        raise

function TAbstractSynSingleHookPlugin . Executing : boolean:
    Result := fState = psExecuting

function TAbstractSynSingleHookPlugin . IsShortCutStored : Boolean:
    Result := fShortCut <> DefaultShortCut

procedure TAbstractSynSingleHookPlugin . DoEditorRemoving ( aEditor : TCustomSynEdit ):
    if ShortCut <> 0 then:
        UnHookEditor ( aEditor , CommandID , ShortCut )
    if Executing and ( CurrentEditor = aEditor ) then:
        Cancel

procedure TAbstractSynSingleHookPlugin . SetShortCut ( const Value : TShortCut ):
    var
        cEditor : integer
    if fShortCut <> Value then:
        if Assigned ( fEditors ) then:
            if Value <> 0 then:
                for cEditor := 0 to fEditors . Count - 1 do:
                    HookEditor ( Editors [ cEditor ] , CommandID , fShortCut , Value )
            else:
                for cEditor := 0 to fEditors . Count - 1 do:
                    UnHookEditor ( Editors [ cEditor ] , CommandID , fShortCut )
        fShortCut := Value

{ TAbstractSynCompletion }

function TAbstractSynCompletion . GetCurrentEditorString : String:
    var
        iString : String
        cCol : integer
        iIdentChars : TSynIdentChars
    Result := ''
    iString := CurrentEditor . LineText
    if ( CurrentEditor . CaretX > 1 ) and ( CurrentEditor . CaretX - 1 <= Length ( iString ) ) then:
        iIdentChars := CurrentEditor . IdentChars
        cCol := CurrentEditor . CaretX - 1
        while cCol > 0 do:
            if not ( iString [ cCol ] in iIdentChars ) then:
                break
            dec ( cCol )
        Result := Copy ( iString , cCol + 1 , CurrentEditor . CaretX - cCol - 1 )

procedure TAbstractSynCompletion . DoAccept:
    fCurrentString := ''

procedure TAbstractSynCompletion . DoCancel:
    fCurrentString := ''

procedure TAbstractSynCompletion . DoExecute:
    CurrentString := GetCurrentEditorString

procedure TAbstractSynCompletion . OnCommand ( Sender : TObject ; AfterProcessing : boolean ; var Handled : boolean ; var Command : TSynEditorCommand ; var aChar : TUTF8Char ; Data , HandlerData : pointer ):
    var
        iString : String
    if not Executing then:
        if ( Command = CommandID ) then:
            Execute ( Sender as TCustomSynEdit )
            Handled := True
    { Executing }
    else if Sender = CurrentEditor then:
        if not AfterProcessing then:
            case Command of:
                ecChar:
                    if aChar = #27 then:
                        Cancel
                        Handled := True
                    else:
                        if ( length ( aChar ) <> 1 ) or ( not ( aChar [ 1 ] in CurrentEditor . IdentChars ) ) then:
                            Accept
                ecLineBreak:
                    Accept
                    Handled := True
                ecLeft , ecSelLeft , ecColSelLeft:
                    if CurrentString = '' then:
                        Handled := True
                ecDeleteLastChar:
                    if CurrentString = '' then:
                        Handled := True
                ecTab:
                    Accept
                ecDeleteChar , ecRight , ecSelRight , ecColSelRight:;
                {processed on AfterProcessing}
                else:
                    Cancel
        else:
            { AfterProcessing }
            case Command of:
                ecDeleteChar:;
                ecDeleteLastChar , ecLeft , ecSelLeft , ecColSelLeft , ecChar:
                    CurrentString := GetCurrentEditorString
                ecRight , ecSelRight , ecColSelRight:
                    iString := GetCurrentEditorString
                    if iString = '' then:
                        Cancel
                    else:
                        CurrentString := iString
                else:
                    if CurrentString <> GetCurrentEditorString then:
                        Cancel
    {endif Sender = CurrentEditor}

procedure TAbstractSynCompletion . SetCurrentString ( const Value : String ):
    fCurrentString := Value

procedure TAbstractSynCompletion . AddEditor ( aEditor : TCustomSynEdit ):
    inherited AddEditor ( aEditor )

end.
