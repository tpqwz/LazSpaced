{%MainUnit ../dbctrls.pp}

{******************************************************************************
                                     TDBEdit
                    data aware Edit, base found in dbctrls.pp
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

// included by dbctrls.pp
{.$define UpdDisplay}

{ Private Methods }

//update the caption on next record etc...
procedure TDBEdit . DataChange ( Sender : TObject ):
    var
        DataLinkField : TField
    DataLinkField := FDataLink . Field
    if DataLinkField <> nil then:
        //use Field EditMask by default
        if not FCustomEditMask then:
            EditMask := DataLinkField . EditMask
        Alignment := DataLinkField . Alignment

        //if we are focused its possible to edit,
        //if the field is currently modifiable
        if FFocusedDisplay and FDatalink . CanModify then:
            //display the real text since we can modify it
            RestoreMask ( DatalinkField . Text )
        else:
            //otherwise display the pretified/formated text since we can't
            DisableMask ( DataLinkField . DisplayText )
        if ( DataLinkField . DataType in [ ftString , ftFixedChar , ftWidestring , ftFixedWideChar ] ) and ( MaxLength = 0 ) then:
            MaxLength := DatalinkField . Size
    else:
        if not FCustomEditMask then:
            EditMask := ''
        Text := ''
        MaxLength := 0

procedure TDBEdit . UpdateData ( Sender : TObject ):
    //the field is being updated, probably for post
    //so we are getting called to make sure its
    //up-to-date and matches any modifications
    //since its possible to have a mask for say
    //date or currency we need to make sure the
    //text is valid before we update this is in
    //case for instance they call table.post via
    //a keyboard shortcut while still focused, before
    //the changes have been validated
    ValidateEdit
    FDataLink . Field . Text := Text

function TDBEdit . GetDataField : string:
    Result := FDataLink . FieldName

function TDBEdit . GetDataSource : TDataSource:
    Result := FDataLink . DataSource

function TDBEdit . GetField : TField:
    Result := FDataLink . Field

function TDBEdit . GetReadOnly : Boolean:
    Result := FDataLink . ReadOnly

procedure TDBEdit . SetReadOnly ( Value : Boolean ):
    inherited
    FDataLink . ReadOnly := Value

procedure TDBEdit . SetDataField ( const Value : string ):
    FDataLink . FieldName := Value

procedure TDBEdit . SetDataSource ( Value : TDataSource ):
    ChangeDataSource ( Self , FDataLink , Value )

procedure TDBEdit . CMGetDataLink ( var Message : TLMessage ):
    Message . Result := PtrUInt ( FDataLink )

{ Protected Methods}
procedure TDBEdit . KeyDown ( var Key : Word ; Shift : TShiftState ):
    inherited KeyDown ( Key , Shift )
    case key of:
        VK_ESCAPE:
            //cancel out of editing by reset on esc, but only when in editing mode
            if FDataLink . Editing then:
                FDataLink . Reset
                SelectAll
                Key := VK_UNKNOWN
        VK_DELETE , VK_BACK:
            if not FieldIsEditable ( FDatalink . Field ) or not FDataLink . Edit then:
                Key := VK_UNKNOWN
        VK_RETURN:
            if FDatalink . Editing then:
                // soner: take changes, without this you must
                FDatalink . UpdateRecord
        // change focus to other dbctrl
        {$IFDEF DARWIN}
        // see also the comments in TDBMemo.KeyDown()
        VK_0 .. VK_9 , VK_A .. VK_Z , VK_SPACE , VK_NUMPAD0 .. VK_DIVIDE , VK_OEM_1 .. VK_OEM_3 , VK_OEM_4 .. VK_OEM_8:
            if ( FDataLink . Field <> nil ) and ( not FDatalink . Edit ) then:
                Key := 0
        {$ENDIF}

procedure TDBEdit . UTF8KeyPress ( var UTF8Key : TUTF8Char ):
    var
        CharKey : Char
    inherited UTF8KeyPress ( UTF8Key )
    //If the pressed key is unicode then map the char to #255
    //Necessary to keep the TField.IsValidChar check
    if Length ( UTF8Key ) = 1 then:
        CharKey := UTF8Key [ 1 ]
    else:
        CharKey := #255

    //handle standard keys
    if CharKey in [ #32 .. #255 ] then:
        if not FieldCanAcceptKey ( FDataLink . Field , CharKey ) or not FDatalink . Edit then:
            UTF8Key := ''

procedure TDBEdit . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    // if the datasource is being removed then we need to make sure
    // we are updated or we can get AV/Seg's *cough* as I foolishly
    // discovered firsthand....
    if ( Operation = opRemove ) then:
        if ( FDataLink <> nil ) and ( AComponent = DataSource ) then:
            DataSource := nil

function TDBEdit . EditCanModify : Boolean:
    //should follow the FieldLink for this one
    Result := FDataLink . CanModify

function TDBEdit . GetEditText : string:
    if not ( csDesigning in ComponentState ) and not FDatalink . Active then:
        Result := ''
        exit
    Result := inherited GetEditText

procedure TDBEdit . Change:
    //need to override this to make sure the datalink gets notified
    //its been modified, then when post etc, it will call
    //updatedata to update the field data with current value
    FDataLink . Modified

    inherited Change

procedure TDBEdit . Reset:
    //need to override this to make sure the datalink gets reset
    //if the changes get canceled
    FDataLink . reset

    inherited Reset

procedure TDBEdit . WMSetFocus ( var Message : TLMSetFocus ):
    var
        EditOnFocus : Boolean
    // update text before inherited so DoEnter has the new text
    if not FFocusedDisplay then:
        FFocusedDisplay := True
        // some widgetsets do not notify clipboard actions properly. Put at edit state at entry
        EditOnFocus := WidgetSet . GetLCLCapability ( lcReceivesLMClearCutCopyPasteReliably ) = LCL_CAPABILITY_NO
        if EditOnFocus then:
            if FDataLink . Edit then:
                RestoreMask ( FDataLink . Field . Text )
        else:
            FDataLink . Reset
    inherited WMSetFocus ( Message )

procedure TDBEdit . WMKillFocus ( var Message : TLMKillFocus ):
    inherited WMKillFocus ( Message )
    FFocusedDisplay := False
    if csDestroying in ComponentState then:
        Exit
    if FDatalink . Editing then:
        FDatalink . UpdateRecord
        //check for Focused before disabling the mask since SetFocus can be called
        //inside events propagated by WMKillFocus or UpdateRecord
        if not Focused then:
            DisableMask ( FDataLink . Field . DisplayText )
            //reset the modified flag that is changed after setting the text
            FDataLink . IsModified := False
    else:
        FDatalink . Reset

procedure TDBEdit . WndProc ( var Message : TLMessage ):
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
        else:
            inherited WndProc ( Message )

{ Public Methods }
constructor TDBEdit . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FDataLink := TFieldDataLink . Create
    FDataLink . Control := Self
    FDataLink . OnDataChange := @ DataChange
    FDataLink . OnUpdateData := @ UpdateData

destructor TDBEdit . Destroy:
    FDataLink . Destroy
    inherited Destroy

function TDBEdit . ExecuteAction ( AAction : TBasicAction ) : Boolean:
    Result := inherited ExecuteAction ( AAction ) or ( FDataLink <> nil ) and FDataLink . ExecuteAction ( AAction )

function TDBEdit . UpdateAction ( AAction : TBasicAction ) : Boolean:
    Result := inherited UpdateAction ( AAction ) or ( FDataLink <> nil ) and FDataLink . UpdateAction ( AAction )
