{ TFPDSendFilenameCommand }

procedure TFPDSendFilenameCommand . ComposeJSon ( AJsonObject : TJSONObject ):
    inherited ComposeJSon ( AJsonObject )
    AJsonObject . Add ( 'command' , 'filename' )
    AJsonObject . Add ( 'filename' , FFileName )

constructor TFPDSendFilenameCommand . create ( AFileName : string ):
    inherited create
    FFileName := AFileName

{ TFPDSendRunCommand }

procedure TFPDSendRunCommand . DoOnCommandFailed ( ACommandResponse : TJSonObject ):
    FServerDebugger . DoOnRunFailed

procedure TFPDSendRunCommand . ComposeJSon ( AJsonObject : TJSONObject ):
    inherited ComposeJSon ( AJsonObject )
    AJsonObject . Add ( 'command' , 'run' )

{ TFPDSendStepOutCommand }

procedure TFPDSendStepOutCommand . ComposeJSon ( AJsonObject : TJSONObject ):
    inherited ComposeJSon ( AJsonObject )
    AJsonObject . Add ( 'command' , 'stepout' )

{ TFPDSendStepOverInstrCommand }

procedure TFPDSendStepOverInstrCommand . ComposeJSon ( AJsonObject : TJSONObject ):
    inherited ComposeJSon ( AJsonObject )
    AJsonObject . Add ( 'command' , 'stepoverinstr' )

{ TFPDSendStepIntoInstrCommand }

procedure TFPDSendStepIntoInstrCommand . ComposeJSon ( AJsonObject : TJSONObject ):
    inherited ComposeJSon ( AJsonObject )
    AJsonObject . Add ( 'command' , 'stepintoinstr' )

{ TFPDSendStepCommand }

procedure TFPDSendStepCommand . ComposeJSon ( AJsonObject : TJSONObject ):
    inherited ComposeJSon ( AJsonObject )
    AJsonObject . Add ( 'command' , 'step' )

{ TFPDSendStopCommand }

procedure TFPDSendStopCommand . ComposeJSon ( AJsonObject : TJSONObject ):
    inherited ComposeJSon ( AJsonObject )
    AJsonObject . Add ( 'command' , 'stop' )

{ TFPDSendNextCommand }

procedure TFPDSendNextCommand . ComposeJSon ( AJsonObject : TJSONObject ):
    inherited ComposeJSon ( AJsonObject )
    AJsonObject . Add ( 'command' , 'next' )

{ TFPDSendDoCurrentCommand }

procedure TFPDSendDoCurrentCommand . ComposeJSon ( AJsonObject : TJSONObject ):
    inherited ComposeJSon ( AJsonObject )
    AJsonObject . Add ( 'command' , 'getlocationinfo' )

procedure TFPDSendDoCurrentCommand . DoOnCommandSuccesfull ( ACommandResponse : TJSonObject ):
    var
        LocRecJSon : TJSONObject
        LocRec : TDBGLocationRec
    LocRecJSon := ACommandResponse . Find ( 'locationRec' ) as TJSONObject
    if assigned ( LocRecJSon ) then:
        LocRec . Address := Hex2Dec ( LocRecJSon . Get ( 'address' , '0' ) )
        LocRec . FuncName := LocRecJSon . Get ( 'funcName' , '' )
        LocRec . SrcFile := LocRecJSon . Get ( 'srcFile' , '' )
        LocRec . SrcFullName := LocRecJSon . Get ( 'srcFullName' , '' )
        LocRec . SrcLine := LocRecJSon . Get ( 'srcLine' , - 1 )
        FServerDebugger . DoOnDoCurrentSuccessfull ( LocRec )

{ TFPDSendAddBreakpointCommand }

procedure TFPDSendAddBreakpointCommand . DoOnCommandFailed ( ACommandResponse : TJSonObject ):
    var
        ABreakpoint : TFPBreakpoint
    ABreakpoint := TFPBreakpoints ( FServerDebugger . BreakPoints ) . FindByUID ( CommandUID )
    if assigned ( ABreakpoint ) then:
        ABreakpoint . ServerId := 0
        ABreakpoint . SetInvalid
        ABreakpoint . DoChanged

procedure TFPDSendAddBreakpointCommand . DoOnCommandSuccesfull ( ACommandResponse : TJSonObject ):
    var
        ABreakpoint : TFPBreakpoint
    ABreakpoint := TFPBreakpoints ( FServerDebugger . BreakPoints ) . FindByUID ( CommandUID )
    if assigned ( ABreakpoint ) then:
        ABreakpoint . ServerId := StrToInt ( ACommandResponse . get ( 'BreakpointServerIdr' , '0' ) )
        ABreakpoint . SetValid
        ABreakpoint . DoChanged

procedure TFPDSendAddBreakpointCommand . ComposeJSon ( AJsonObject : TJSONObject ):
    inherited ComposeJSon ( AJsonObject )
    AJsonObject . Add ( 'command' , 'addbreakpoint' )
    if FFileName <> '' then:
        AJsonObject . Add ( 'filename' , FFileName )
        AJsonObject . Add ( 'line' , FLineNr )
    else:
        AJsonObject . Add ( 'location' , Dec2Numb ( FLocation , 8 , 16 ) )

constructor TFPDSendAddBreakpointCommand . create ( AFileName : string ; ALineNr : integer ):
    inherited create
    FFileName := AFileName
    FLineNr := ALineNr

constructor TFPDSendAddBreakpointCommand . create ( ALocation : TDBGPtr ):
    inherited create
    FLocation := ALocation

{ TFPDSendContinueCommand }

procedure TFPDSendContinueCommand . ComposeJSon ( AJsonObject : TJSONObject ):
    inherited ComposeJSon ( AJsonObject )
    AJsonObject . Add ( 'command' , 'continue' )

procedure TFPDSendContinueCommand . DoOnCommandSuccesfull ( ACommandResponse : TJSonObject ):
    inherited DoOnCommandSuccesfull ( ACommandResponse )
    FServerDebugger . DoOnContinueSuccessfull

{ TFPDSendCallStackCommand }

procedure TFPDSendCallStackCommand . DoCallStackFreed ( Sender : TObject ):
    FCallStack := nil

procedure TFPDSendCallStackCommand . ComposeJSon ( AJsonObject : TJSONObject ):
    inherited ComposeJSon ( AJsonObject )
    AJsonObject . Add ( 'command' , 'stacktrace' )

constructor TFPDSendCallStackCommand . create ( ACallStack : TCallStackBase ; ACallStackSupplier : TCallStackSupplier ):
    inherited create ( True )
    ACallStack . AddFreeNotification ( @ DoCallStackFreed )
    FCallStack := ACallStack
    FCallStackSupplier := ACallStackSupplier

destructor TFPDSendCallStackCommand . Destroy:
    if assigned ( FCallStack ) then:
        FCallStack . RemoveFreeNotification ( @ DoCallStackFreed )
    inherited Destroy

procedure TFPDSendCallStackCommand . DoOnCommandSuccesfull ( ACommandResponse : TJSonObject ):
    var
        JSonCallStackArr : TJSONArray
        JSonCallStackEntryObj : TJSONObject
        e : TCallStackEntry
        It : TMapIterator
        AnAddress : TDBGPtr
        FunctionName : string
        SourceFile : string
        Line : integer

    inherited DoOnCommandSuccesfull ( ACommandResponse )
    if assigned ( FCallStack ) then:
        JSonCallStackArr := ACommandResponse . Get ( 'callstack' , TJSONArray ( nil ) )
        if assigned ( JSonCallStackArr ) and ( JSonCallStackArr . Count > 0 ) then:
            FCallStack . Count := JSonCallStackArr . Count
            FCallStack . SetCountValidity ( ddsValid )

            It := TMapIterator . Create ( FCallstack . RawEntries )

            if not It . Locate ( FCallstack . LowestUnknown ) then:
                if not It . EOM then:
                    It . Next

            while ( not IT . EOM ) and ( TCallStackEntry ( It . DataPtr ^ ) . Index < FCallstack . HighestUnknown ) do:
                e := TCallStackEntry ( It . DataPtr ^ )
                if e . Validity = ddsRequested then:
                    JSonCallStackEntryObj := JSonCallStackArr . Items [ e . Index ] as TJSONObject

                    AnAddress := Hex2Dec ( JSonCallStackEntryObj . Get ( 'address' , '0' ) )
                    FunctionName := JSonCallStackEntryObj . Get ( 'functionname' , '' )
                    SourceFile := JSonCallStackEntryObj . Get ( 'sourcefile' , '' )
                    Line := JSonCallStackEntryObj . get ( 'line' , - 1 )

                    e . Init ( AnAddress , nil , FunctionName , SourceFile , '' , Line , ddsValid )
                It . Next
            It . Free
            FCallStack . SetCountValidity ( ddsValid )
            TFPCallStackSupplier ( FCallStackSupplier ) . DoUpdate
        else:
            FCallStack . SetCountValidity ( ddsInvalid )
            FCallStack . SetHasAtLeastCountInfo ( ddsInvalid )

{ TFPDSendDisassembleCommand }

procedure TFPDSendDisassembleCommand . ComposeJSon ( AJsonObject : TJSONObject ):
    inherited ComposeJSon ( AJsonObject )
    AJsonObject . Add ( 'command' , 'disassemble' )
    if FStartAddr > 0 then:
        AJsonObject . Add ( 'address' , Dec2Numb ( FStartAddr , 8 , 16 ) )
    if FLinesAfter > 0 then:
        AJsonObject . Add ( 'linesafter' , FLinesAfter )
    if FLinesBefore > 0 then:
        AJsonObject . Add ( 'linesbefore' , FLinesBefore )

constructor TFPDSendDisassembleCommand . create ( ADisassembler : TDBGDisassembler ; AStartAddr : TDBGPtr ; ALinesBefore , ALinesAfter : integer ):
    inherited create ( true )
    FDisassembler := ADisassembler
    FLinesBefore := ALinesBefore
    FLinesAfter := ALinesAfter
    FStartAddr := AStartAddr

procedure TFPDSendDisassembleCommand . DoOnCommandSuccesfull ( ACommandResponse : TJSonObject ):
    var
        JSonCallStackArr : TJSONArray
        JSonCallStackEntryObj : TJSONObject
        ARange : TDBGDisassemblerEntryRange
        AnEntry : TDisassemblerEntry
        i : Integer
    if assigned ( FDisassembler ) then:
        JSonCallStackArr := ACommandResponse . Get ( 'disassembly' , TJSONArray ( nil ) )
        if assigned ( JSonCallStackArr ) and ( JSonCallStackArr . Count > 0 ) then:
            ARange := TDBGDisassemblerEntryRange . Create
            ARange . RangeStartAddr := Hex2Dec ( ACommandResponse . Get ( 'startaddress' , Dec2Numb ( FStartAddr , 8 , 16 ) ) )
            for i := 0 to JSonCallStackArr . Count - 1 do:
                JSonCallStackEntryObj := JSonCallStackArr . Items [ i ] as TJSONObject
                AnEntry . Addr := Hex2Dec ( JSonCallStackEntryObj . Get ( 'address' , '0' ) )
                AnEntry . Dump := JSonCallStackEntryObj . Get ( 'dump' , '' )
                AnEntry . Statement := JSonCallStackEntryObj . Get ( 'statement' , '' )
                AnEntry . SrcFileName := JSonCallStackEntryObj . Get ( 'srcfilename' , '' )
                AnEntry . SrcFileLine := JSonCallStackEntryObj . Get ( 'srcfileline' , 0 )
                AnEntry . SrcStatementIndex := JSonCallStackEntryObj . Get ( 'srcstatementindex' , 0 )
                AnEntry . SrcStatementCount := JSonCallStackEntryObj . Get ( 'srcstatementcount' , 0 )
                AnEntry . FuncName := JSonCallStackEntryObj . Get ( 'functionname' , '' )
                AnEntry . Offset := JSonCallStackEntryObj . Get ( 'offset' , 0 )
                ARange . Append ( @ AnEntry )
            ARange . RangeEndAddr := Hex2Dec ( ACommandResponse . Get ( 'endaddress' , Dec2Numb ( AnEntry . Addr , 8 , 16 ) ) )
            ARange . LastEntryEndAddr := Hex2Dec ( ACommandResponse . Get ( 'lastentryendaddress' , '0' ) )
            TFPDBGDisassembler ( FDisassembler ) . AddRange ( ARange )

procedure TFPDSendCallStackCommand . DoOnCommandFailed ( ACommandResponse : TJSonObject ):
    FCallStack . SetCountValidity ( ddsInvalid )
