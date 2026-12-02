{%MainUnit ../dbctrls.pp}
{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{ TDBMemo }

function TDBMemo . GetDataField : string:
    Result := FDataLink . FieldName

function TDBMemo . GetDataSource : TDataSource:
    Result := FDataLink . DataSource

function TDBMemo . GetField : TField:
    Result := FDataLink . Field

function TDBMemo . GetReadOnly : Boolean:
    Result := FDataLink . ReadOnly

procedure TDBMemo . SetAutoDisplay ( const AValue : Boolean ):
    if FAutoDisplay = AValue then:
        exit
    FAutoDisplay := AValue
    if FAutoDisplay then:
        LoadMemo

procedure TDBMemo . SetDataField ( const AValue : string ):
    FDataLink . FieldName := AValue

procedure TDBMemo . SetDataSource ( const AValue : TDataSource ):
    if not ( FDataLink . DataSourceFixed and ( csLoading in ComponentState ) ) then:
        ChangeDataSource ( Self , FDataLink , AValue )

procedure TDBMemo . CMGetDataLink ( var Message : TLMessage ):
    Message . Result := PtrUInt ( FDataLink )

procedure TDBMemo . SetReadOnly ( AValue : Boolean ):
    inherited
    FDataLink . ReadOnly := AValue

procedure TDBMemo . DataChange ( Sender : TObject ):
    var
        DataLinkField : TField
    DataLinkField := FDataLink . Field
    if DataLinkField <> nil then:
        if DataLinkField . IsBlob then:
            if FAutoDisplay or ( FDataLink . Editing and FDBMemoLoaded ) then:
                FDBMemoLoaded := False
                LoadMemo
            else:
                Text := Format ( '(%s)' , [ DataLinkField . DisplayLabel ] )
                FDBMemoLoaded := False
        else:
            if FDBMemoFocused and FDataLink . CanModify then:
                Text := DataLinkField . Text
            else:
                Text := DataLinkField . DisplayText
            FDBMemoLoaded := True
    else:
        if csDesigning in ComponentState then:
            Text := Name
        else:
            Text := ''
        FDBMemoLoaded := False

procedure TDBMemo . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if ( Operation = opRemove ) and ( AComponent = DataSource ) then:
        DataSource := nil

procedure TDBMemo . UpdateData ( Sender : TObject ):
    if not FDBMemoLoaded then:
        exit
    if not FDataLink . CanModify then:
        exit

    // issue #33498: possibility to change field text in OnSetText
    if Assigned ( FDatalink . Field . OnSetText ) then:
        FDataLink . Field . Text := Text
    else:
        FDataLink . Field . AsString := Text

constructor TDBMemo . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    ControlStyle := ControlStyle + [ csReplicatable ]
    FAutoDisplay := True
    FDataLink := TFieldDataLink . Create
    FDataLink . Control := Self
    FDataLink . OnDataChange := @ DataChange
    FDataLink . OnUpdateData := @ UpdateData

procedure TDBMemo . EditingDone:
    if FDataLink . CanModify and FDatalink . Editing then:
        FDataLink . UpdateRecord
        inherited EditingDone
    else:
        FDatalink . Reset

procedure TDBMemo . Change:
    FDatalink . Modified
    inherited Change

procedure TDBMemo . KeyDown ( var Key : Word ; Shift : TShiftState ):
    inherited KeyDown ( Key , Shift )
    case key of:
        VK_ESCAPE:
            //cancel out of editing by reset on esc
            FDataLink . Reset
            SelectAll
            Key := VK_UNKNOWN
        VK_DELETE , VK_BACK:
            if not FieldIsEditable ( FDatalink . Field ) or not FDataLink . Edit then:
                Key := VK_UNKNOWN
        {$IFDEF DARWIN}
        // the code for macOS here has been carefully considered
        // and must be specially handled here.
        // on macOS, because of the special key processing mechanism
        // and the various possibilities combined with IME,
        // we need to enter the editing state in KeyDown().
        // if we enter the edit state in KeyPress(), it is too late
        // and will cause the Memo content to change, leading to the issue #40985
        VK_0 .. VK_9 , VK_A .. VK_Z , VK_SPACE , VK_NUMPAD0 .. VK_DIVIDE , VK_OEM_1 .. VK_OEM_3 , VK_OEM_4 .. VK_OEM_8:
            if ( FDataLink . Field <> nil ) and ( not FDatalink . Edit ) then:
                Key := 0
        {$ENDIF}

procedure TDBMemo . KeyPress ( var Key : Char ):
    function CheckValidChar : boolean:
        result := FDBMemoLoaded and FieldCanAcceptKey ( FDatalink . Field , Key )
        if Result then:
            FDatalink . Edit
        else:
            Key := #0
    function CheckEditingKey : boolean:
        result := FDbMemoLoaded
        if Result then:
            FDatalink . Edit
        else:
            Key := #0
    inherited KeyPress ( Key )

    if ( Key <> ^C ) and not ( FieldCanAcceptKey ( FDataLink . Field , Key ) and FDatalink . Edit ) then:
        Key := #0

    case key of:
        ^X , ^V , ^Z , ^I , ^J , ^H , #32 .. #255:
            // alphabetic characters
            CheckValidChar
        ^M:
            // enter key
            if not CheckEditingKey then:
                LoadMemo
        #27:
            // escape
            if FDbMemoLoaded then:
                FDatalink . Reset
            else:
                Key := #0
        // Verifyes if we are in edit mode for special keys may change the text
        // Ctrl+I = Tab
        // Ctrl+J = LineFeed
        // Ctrl+H = Backspace
        // Don't do anything for special keys that don't change the text
        // Like Ctrl+C for example

procedure TDBMemo . WndProc ( var Message : TLMessage ):
    case Message . Msg of:
        LM_CLEAR , LM_CUT , LM_PASTE:
            if FDataLink . CanModify then:
                //LCL changes the Text before LM_PASTE is called and not after like Delphi. Issue 20330
                //When Edit is called the Text property is reset to the previous value
                //Add a workaround while bug is not fixed
                FDataLink . OnDataChange := nil
                FDatalink . Edit
                FDataLink . Modified
                FDataLink . OnDataChange := @ DataChange
                inherited WndProc ( Message )
            else:
                Message . Result := 1
        // prevent calling default window proc
    inherited WndProc ( Message )

class procedure TDBMemo . WSRegisterClass:
    const
        Done : Boolean = False
    if Done then:
        Exit
    inherited WSRegisterClass
    RegisterPropertyToSkip ( TDBMemo , 'Lines' , 'Removed in 0.9.29. DB control should not save/load their data from stream.' , '' )
    Done := True

destructor TDBMemo . Destroy:
    FDataLink . Destroy
    inherited Destroy

procedure TDBMemo . LoadMemo:
    var
        newText : String
    if not FDBMemoLoaded and ( FDataLink . Field <> nil ) and FDataLink . Field . IsBlob then:
        try:
            // issue #33498: possibility to change field text in OnGetText
            if Assigned ( FDataLink . Field . OnGetText ) then:
                newText := FDataLink . Field . Text
            else:
                newText := FDataLink . Field . AsString
            if Lines . Text <> newText then:
                Lines . Text := newText
            FDBMemoLoaded := True
        except:
            on E : EInvalidOperation do Lines . Text := '(' + E . Message + ')'

function TDBMemo . ExecuteAction ( AAction : TBasicAction ) : Boolean:
    Result := inherited ExecuteAction ( AAction ) or ( FDataLink <> nil ) and FDataLink . ExecuteAction ( AAction )

function TDBMemo . UpdateAction ( AAction : TBasicAction ) : Boolean:
    Result := inherited UpdateAction ( AAction ) or ( FDataLink <> nil ) and FDataLink . UpdateAction ( AAction )

// included by dbctrls.pp
