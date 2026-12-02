unit AssemblerDlg

{$mode objfpc}
{$H+}
{$ModeSwitch advancedrecords}

interface

// LCL
// LazUtils
// Codetools
// LazEdit
// SynEdit
// IdeIntf
// DebuggerIntf
// LazDebuggerIntf
// IDEDebugger
uses Classes , SysUtils , Math , types , fgl , Forms , Controls , Graphics , ComCtrls , StdCtrls , ExtCtrls , Menus , ActnList , Clipbrd , LclType , LCLIntf , LazLoggerBase , CodeToolManager , CodeCache , LazEditTextAttributes , LazEditHighlighter , SynEdit , SynEditMiscClasses , IDEWindowIntf , IDECommands , IDEImagesIntf , SrcEditorIntf , EditorOptionsIntf , IdeIntfStrConsts , EditorSyntaxHighlighterDef , DbgIntfDebuggerBase , LazDebuggerIntfBaseTypes , DebuggerDlg , Debugger , BaseDebugManager , IdeDebuggerStringConstants

type

    { TAssemblerDlg }

    // debugger couldn't disassemble this address
    // display line as assembler
    // display line as source
    // Name of function
    TAsmDlgLineMapState = ( lmsUnknown , lmsInvalid , lmsStatement , lmsSource , lmsFuncName )

    TAsmDlgLineEntry = record:
        State : TAsmDlgLineMapState
        Addr : TDbgPtr
        Offset : Integer
        Dump : String
        Statement : String
        PasCode : String
        FileName , FullFileName : String
        SourceLine : Integer
        ImageIndex : Integer
        TargetAddr : TDbgPtr
        // Absolute Addr for relative jump/call
        IsJump : Boolean
    TAsmDlgLineEntries = Array of TAsmDlgLineEntry

    { THistoryEntry }

    THistoryEntry = record:
        Addr , DispAddr : TDBGPtr
        class operator = ( a , b : THistoryEntry ) : boolean
    TDBGPtrList = specialize TFPGList < THistoryEntry >

const
    MAX_ASM_HIST = 32

type

    TAssemblerDlg = class ( TDebuggerDlg ):
        actCurrentInstr : TAction
        actGotoAddr : TAction
        actCopy : TAction
        actStepOverInstr : TAction
        actStepIntoInstr : TAction
        ActionList1 : TActionList
        CopyToClipboard : TMenuItem
        EditGotoAddr : TEdit
        ImageList1 : TImageList
        popCopyAddr : TMenuItem
        pnlToolAddr : TPanel
        pbAsm : TPaintBox
        PopupMenu1 : TPopupMenu
        sbHorizontal : TScrollBar
        sbVertical : TScrollBar
        Timer1 : TTimer
        ToolBar1 : TToolBar
        ToolButton1 : TToolButton
        tbJumpBack : TToolButton
        tbJumpForward : TToolButton
        ToolButtonCopy : TToolButton
        ToolButtonGoto : TToolButton
        ToolButtonGotoCurrent : TToolButton
        ToolButtonStepOverInstr : TToolButton
        ToolButtonStepIntoInstr : TToolButton
        ToolButton4 : TToolButton
        ToolButtonPower : TToolButton
        ToolButton2 : TToolButton
        procedure actCurrentInstrExecute ( Sender : TObject )
        procedure actGotoAddrExecute ( Sender : TObject )
        procedure actStepIntoInstrExecute ( Sender : TObject )
        procedure actStepOverInstrExecute ( Sender : TObject )
        procedure CopyToClipboardClick ( Sender : TObject )
        procedure EditGotoAddrChange ( Sender : TObject )
        procedure EditGotoAddrKeyPress ( Sender : TObject ; var Key : char )
        procedure FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure FormResize ( Sender : TObject )
        procedure pbAsmClick ( Sender : TObject )
        procedure pbAsmMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; {%H-} X , Y : Integer )
        procedure pbAsmMouseMove ( Sender : TObject ; {%H-} Shift : TShiftState ; {%H-} X , Y : Integer )
        procedure pbAsmMouseUp ( Sender : TObject ; {%H-} Button : TMouseButton ; {%H-} Shift : TShiftState ; {%H-} X , {%H-} Y : Integer )
        procedure pbAsmMouseWheel ( Sender : TObject ; Shift : TShiftState ; WheelDelta : Integer ; {%H-} MousePos : TPoint ; var Handled : Boolean )
        procedure GetColors ( ASrc : TLazEditTextAttribute ; AMod : array of TLazEditTextAttributeModifier ; out AText , ABack , AFrame : TColor ; out AStyle : TFontStyles )
        procedure pbAsmPaint ( Sender : TObject )
        procedure popCopyAddrClick ( Sender : TObject )
        procedure sbHorizontalChange ( Sender : TObject )
        procedure sbVerticalChange ( Sender : TObject )
        procedure sbVerticalScroll ( Sender : TObject ; ScrollCode : TScrollCode ; var ScrollPos : Integer )
        procedure tbJumpBackClick ( Sender : TObject )
        procedure tbJumpForwardClick ( Sender : TObject )
        procedure Timer1Timer ( Sender : TObject )
        procedure ToolButtonPowerClick ( Sender : TObject )
        private
        FWheelAccu : Integer
        FDebugger : TDebuggerIntf
        FDebugManager : TBaseDebugManager
        FDisassembler : TIDEDisassembler
        FDisassemblerNotification : TIDEDisassemblerNotification
        FCurrentLocation : TDBGPtr
        // current view location (lines are relative to this location)
        FLocation : TDBGPtr
        // the actual PC, green "=>" execution mark
        FMouseIsDown : Boolean
        FMouseDownX , FMouseDownY : Integer
        FLinkLine , FTargetLine : integer
        FIsVScrollTrack : Boolean
        FVScrollCounter , FVScrollPos : Integer
        FHistory : TDBGPtrList
        FHistoryIdx : Integer
        FHistoryLock : boolean
        FInternalUpdateLock : integer

        FTopLine : Integer
        FLastTopLine : Integer
        FLastTopLineIdx : Integer
        FLastTopLineIsSrc : Boolean
        // The Source In Fron of Idx
        FLastTopLineValid : Boolean

        FSelectLine : Integer
        FSelectionEndLine : Integer
        FLineCount : Integer
        FLineMap : TAsmDlgLineEntries

        FLineHeight : Integer
        FCharWidth : Integer
        FGutterWidth : Integer
        FUpdating : Boolean
        FUpdateNeeded , FVisibleChanged : Boolean

        FPowerImgIdx , FPowerImgIdxGrey : Integer
        FCurLineImgIdx : Integer
        FImgSourceLine : Integer
        FImgNoSourceLine : Integer
        FImageTarget : Integer

        FHighLigther : TLazEditCustomHighlighter
        FDefAttrib , FSrcCodeAttrib , FSrcFuncAttrib : TLazEditHighlighterAttributes
        FSelAttrib , FCurLineAttrib , FJmpLinkAttrib , FJmpTargetAttrib : TLazEditHighlighterAttributesModifier
        FMergeCol : TLazEditTextAttributeMergeResult

        function LineForAddr ( AnAddr : TDBGPtr ) : Integer
        procedure BreakPointChanged ( const {%H-} ASender : TIDEBreakPoints ; const {%H-} ABreakpoint : TIDEBreakPoint )
        function GetBreakpointFor ( AnAsmDlgLineEntry : TAsmDlgLineEntry ) : TIDEBreakPoint
        procedure CheckImageIndexFor ( var AnAsmDlgLineEntry : TAsmDlgLineEntry )
        procedure DoDebuggerDestroyed ( Sender : TObject )
        procedure ClearLineMap ( AState : TAsmDlgLineMapState = lmsUnknown )
        procedure ClearImageIdx
        procedure DisassemblerChanged ( Sender : TObject )
        procedure SetDisassembler ( const AValue : TIDEDisassembler )
        procedure SetDebugger ( const AValue : TDebuggerIntf )
        function FormatLine ( ALine : TAsmDlgLineEntry ; W : Integer ) : String
        procedure UpdateView
        procedure UpdateActionEnabled
        procedure UpdateLineData
        procedure UpdateLineDataEx ( ALineMap : TAsmDlgLineEntries ; AFirstLine , ALineCount : Integer ; var ACachedLine , ACachedIdx : Integer ; var ACachedIsSrc , ACachedValid : Boolean ; ACachedUpdate : Boolean ; ANoExtraHeader : Boolean = False )
        procedure SetSelection ( ALine : Integer ; AMakeVisible : Boolean ; AKeepSelEnd : Boolean = False )
        procedure SetLineCount ( ALineCount : Integer )
        procedure SetTopLine ( ALine : Integer )
        function IndexOfAddr ( const AnAddr : TDBGPtr ) : Integer
        procedure UpdateLocation ( const AAddr : TDBGPtr )
        procedure DoEditorOptsChanged ( Sender : TObject )
        protected
        function GetSourceCodeLine ( SrcFileName : string ; SrcLineNumber : Integer ) : string
        procedure DoBeginUpdate; override;
        procedure DoEndUpdate; override;
        procedure UpdateShowing; override;
        function GetLinMapEntryForLine ( ALine : Integer ; out AnEntry : TAsmDlgLineEntry ) : Boolean
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure SetLocation ( ADebugger : TDebuggerIntf ; const AAddr : TDBGPtr ; const ADispAddr : TDBGPtr = 0 )
        property Disassembler : TIDEDisassembler read FDisassembler write SetDisassembler
        property DebugManager : TBaseDebugManager read FDebugManager write FDebugManager
        property BreakPoints

procedure Register

var
    IdeAsmWinHlId : integer

implementation

{$R *.lfm}

var
    AsmWindowCreator : TIDEWindowCreator

type
    { TIDEAsmWinHighlighter }

    TIDEAsmWinHighlighter = class ( TNonSrcIDEHighlighter ):
        public
        constructor Create ( AOwner : TComponent ); override;
        class function GetLanguageName : string; override;

    { TIDEAsmWinHighlighter }

constructor TIDEAsmWinHighlighter . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FreeHighlighterAttributes
    AddAttribute ( TLazEditHighlighterAttributes . Create ( @ dlgAddHiAttrDefault , 'ahaDefault' ) )
    AddAttribute ( TLazEditHighlighterAttributes . Create ( @ dbgAsmWindowSourceLine , 'ahaAsmSourceLine' ) )
    AddAttribute ( TLazEditHighlighterAttributes . Create ( @ dbgAsmWindowSourceFunc , 'ahaAsmSourceFunc' ) )
    AddAttribute ( TLazEditHighlighterAttributesModifier . Create ( @ dlgAddHiAttrTextBlock , 'ahaTextBlock' ) )
    AddAttribute ( TLazEditHighlighterAttributesModifier . Create ( @ dlgAddHiAttrLineHighlight , 'ahaLineHighlight' ) )
    AddAttribute ( TLazEditHighlighterAttributesModifier . Create ( @ dlgAddHiAttrMouseLink , 'ahaMouseLink' ) )
    AddAttribute ( TLazEditHighlighterAttributesModifier . Create ( @ dbgAsmWindowLinkTarget , 'ahaAsmLinkTarget' ) )

class function TIDEAsmWinHighlighter . GetLanguageName : string:
    Result := 'Disassembler Window'

procedure Register:
    var
        Info : TIdeHighlighterInfo
    // create info for asm Window
    Info . Init
    with Info do:
        SampleSource := '0000000100001537 4889C3 mov rbx,rax' + #13#10 + '000000010000153A 4889D9 mov rcx,rbx' + #13#10 + '000000010000153D E8EE6D0000 call +$00006DEE # $0000000100008330 fpc_writeln_end text.inc:694' + #13#10 + '000000010000153A 4889D9 mov rcx,rbx' + #13#10 + '000000010000153D E8EE6D0000 call +$00006DEE # $0000000100008330 fpc_writeln_end text.inc:694' + #13#10 + '0000000100001537 4889C3 mov rbx,rax' + #13#10 + '000000010000153A 4889D9 mov rcx,rbx' + #13#10 + '000000010000153D E8EE6D0000 call +$00006DEE # $0000000100008330 fpc_writeln_end text.inc:694' + #13#10 + '000000010000153A 4889D9 mov rcx,rbx' + #13#10 + '000000010000153D E8EE6D0000 call +$00006DEE # $0000000100008330 fpc_writeln_end text.inc:694' + #13#10
        //AddAttrSampleLines[ahaTextBlock] := 5;
        MappedAttributes := TStringList . Create
        MappedAttributes . Add ( 'ahaAsmSourceLine=Reserved word' )
        MappedAttributes . Add ( 'ahaAsmSourceFunc=Reserved word' )
        CaretXY := Point ( 40 , 4 )

    IdeAsmWinHlId := IdeColorSchemeList . AddHighlighter ( TIDEAsmWinHighlighter . Create ( nil ) , Info )

{ THistoryEntry }

class operator THistoryEntry . = ( a , b : THistoryEntry ) : boolean:
    Result := ( a . Addr = b . Addr ) and ( a . DispAddr = b . DispAddr )

{ TAssemblerDlg }

procedure TAssemblerDlg . ClearLineMap ( AState : TAsmDlgLineMapState = lmsUnknown ):
    var
        n : Integer
    FLastTopLineValid := False
    for n := Low ( FLineMap ) to High ( FLineMap ) do:
        FLineMap [ n ] . State := AState
        FLineMap [ n ] . Dump := ''
        FLineMap [ n ] . Statement := ''
        FLineMap [ n ] . ImageIndex := - 1
        FLineMap [ n ] . Offset := 0
        if AState = lmsUnknown then:
            FLineMap [ n ] . Addr := 0

procedure TAssemblerDlg . ClearImageIdx:
    var
        n : Integer
    FLastTopLineValid := False
    for n := Low ( FLineMap ) to High ( FLineMap ) do:
        FLineMap [ n ] . ImageIndex := - 1

procedure TAssemblerDlg . SetDisassembler ( const AValue : TIDEDisassembler ):
    if FDisassembler = AValue then:
        exit
    BeginUpdate
    try:
        if FDisassembler <> nil then:
            FDisassembler . RemoveNotification ( FDisassemblerNotification )

        FDisassembler := AValue

        if FDisassembler <> nil then:
            FDisassembler . AddNotification ( FDisassemblerNotification )

        DisassemblerChanged ( FDisassembler )
    finally:
        EndUpdate
    UpdateActionEnabled

procedure TAssemblerDlg . SetDebugger ( const AValue : TDebuggerIntf ):
    if FDebugger = AValue then:
        exit

    if FDebugger <> nil then:
        FDebugger . RemoveNotifyEvent ( dnrDestroy , @ DoDebuggerDestroyed )
    FDebugger := AValue
    if FDebugger <> nil then:
        FDebugger . AddNotifyEvent ( dnrDestroy , @ DoDebuggerDestroyed )
    UpdateActionEnabled

constructor TAssemblerDlg . Create ( AOwner : TComponent ):
    FCurrentLocation := 0
    FLocation := 0
    FLineCount := 0
    FLineHeight := 10
    SetLength ( FLineMap , FLineCount + 1 )
    FGutterWidth := 32
    FDisassemblerNotification := TIDEDisassemblerNotification . Create
    FDisassemblerNotification . AddReference
    FDisassemblerNotification . OnChange := @ DisassemblerChanged
    BreakpointsNotification . OnAdd := @ BreakPointChanged
    BreakpointsNotification . OnUpdate := @ BreakPointChanged
    BreakpointsNotification . OnRemove := @ BreakPointChanged
    FIsVScrollTrack := False
    FVScrollCounter := 0
    FHistory := TDBGPtrList . Create
    FLinkLine := - 1

    FDefAttrib := TLazEditHighlighterAttributes . Create
    FSrcCodeAttrib := TLazEditHighlighterAttributes . Create
    FSrcFuncAttrib := TLazEditHighlighterAttributes . Create
    FSelAttrib := TLazEditHighlighterAttributesModifier . Create
    FCurLineAttrib := TLazEditHighlighterAttributesModifier . Create
    FJmpLinkAttrib := TLazEditHighlighterAttributesModifier . Create
    FJmpTargetAttrib := TLazEditHighlighterAttributesModifier . Create
    FMergeCol := TLazEditTextAttributeMergeResult . Create

    inherited Create ( AOwner )
    //  DoubleBuffered := True;

    Caption := lisDisAssAssembler

    SourceEditorManagerIntf . RegisterChangeEvent ( semEditorOptsChanged , @ DoEditorOptsChanged )
    Caption := lisMenuViewAssembler
    CopyToClipboard . Caption := lisDbgAsmCopyToClipboard
    popCopyAddr . Caption := lisDbgAsmCopyAddressToClipboard

    ToolBar1 . Images := IDEImages . Images_16
    PopupMenu1 . Images := IDEImages . Images_16

    actStepOverInstr . Caption := lisMenuStepOverInstr
    actStepOverInstr . Hint := lisMenuStepOverInstrHint
    actStepOverInstr . ImageIndex := IDEImages . LoadImage ( 'menu_stepover_instr' )

    actStepIntoInstr . Caption := lisMenuStepIntoInstr
    actStepIntoInstr . Hint := lisMenuStepIntoInstrHint
    actStepIntoInstr . ImageIndex := IDEImages . LoadImage ( 'menu_stepinto_instr' )

    actCurrentInstr . Caption := lisDisAssGotoCurrentAddress
    actCurrentInstr . Hint := lisDisAssGotoCurrentAddressHint
    actCurrentInstr . ImageIndex := IDEImages . LoadImage ( 'debugger_current_line' )

    actGotoAddr . Caption := lisDisAssGotoAddress
    actGotoAddr . Hint := lisDisAssGotoAddressHint
    actGotoAddr . ImageIndex := IDEImages . LoadImage ( 'callstack_show' )
    EditGotoAddr . TextHint := lisDisAssGotoAddrEditTextHint

    actCopy . Caption := lisCopy
    actCopy . Hint := lisCopy
    actCopy . ImageIndex := IDEImages . LoadImage ( 'laz_copy' )

    FPowerImgIdx := IDEImages . LoadImage ( 'debugger_power' )
    FPowerImgIdxGrey := IDEImages . LoadImage ( 'debugger_power_grey' )
    ToolButtonPower . ImageIndex := FPowerImgIdx

    tbJumpBack . Enabled := False
    tbJumpBack . Caption := ''
    tbJumpBack . ImageIndex := IDEImages . LoadImage ( 'menu_search_jumpback' )

    tbJumpForward . Enabled := False
    tbJumpForward . Caption := ''
    tbJumpForward . ImageIndex := IDEImages . LoadImage ( 'menu_search_jumpforward' )

    FCurLineImgIdx := IDEImages . LoadImage ( 'debugger_current_line' )
    //

    FImgSourceLine := IDEImages . LoadImage ( 'debugger_source_line' )
    FImgNoSourceLine := IDEImages . LoadImage ( 'debugger_nosource_line' )
    FImageTarget := IDEImages . LoadImage ( 'menu_run' )

destructor TAssemblerDlg . Destroy:
    if SourceEditorManagerIntf <> nil then:
        SourceEditorManagerIntf . UnRegisterChangeEvent ( semEditorOptsChanged , @ DoEditorOptsChanged )
    SetDisassembler ( nil )
    SetDebugger ( nil )
    FDisassemblerNotification . OnChange := nil
    FDisassemblerNotification . ReleaseReference
    FHistory . Free
    FreeAndNil ( FMergeCol )
    FreeAndNil ( FDefAttrib )
    FreeAndNil ( FSrcCodeAttrib )
    FreeAndNil ( FSrcFuncAttrib )
    FreeAndNil ( FSelAttrib )
    FreeAndNil ( FCurLineAttrib )
    FreeAndNil ( FJmpLinkAttrib )
    FreeAndNil ( FJmpTargetAttrib )

    inherited Destroy

procedure TAssemblerDlg . FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    var
        i : LongInt
    if ( Shift - [ ssShift ] <> [ ] ) then:
        inherited
        Exit
    pbAsm . Invalidate
    case Key of:
        VK_UP:
            ToolButtonPower . Down := True
            ToolButtonPowerClick ( nil )
            SetSelection ( FSelectLine - 1 , True , ssShift in Shift )
            Key := 0
        VK_DOWN:
            ToolButtonPower . Down := True
            ToolButtonPowerClick ( nil )
            SetSelection ( FSelectLine + 1 , True , ssShift in Shift )
            Key := 0
        VK_PRIOR:
            ToolButtonPower . Down := True
            ToolButtonPowerClick ( nil )
            i := FTopLine
            SetSelection ( FSelectLine - FLineCount , False , ssShift in Shift )
            SetTopline ( i - FLineCount )
            Key := 0
        VK_NEXT:
            ToolButtonPower . Down := True
            ToolButtonPowerClick ( nil )
            i := FTopLine
            SetSelection ( FSelectLine + FLineCount , False , ssShift in Shift )
            SetTopline ( i + FLineCount )
            Key := 0
        VK_LEFT:
            if not EditGotoAddr . Focused then:
                sbHorizontal . Position := sbHorizontal . Position - sbHorizontal . SmallChange
                Key := 0
        VK_RIGHT:
            if not EditGotoAddr . Focused then:
                sbHorizontal . Position := sbHorizontal . Position + sbHorizontal . SmallChange
                Key := 0
        VK_HOME:
            if not EditGotoAddr . Focused then:
                sbHorizontal . Position := 0
                Key := 0
        else:
            inherited

procedure TAssemblerDlg . CopyToClipboardClick ( Sender : TObject ):
    var
        ALineMap : TAsmDlgLineEntries
        i , w : Integer
        s : String
    SetLength ( ALineMap {%H-} , abs ( FSelectionEndLine - FSelectLine ) + 1 )
    UpdateLineDataEx ( ALineMap , Min ( FSelectionEndLine , FSelectLine ) , abs ( FSelectionEndLine - FSelectLine ) + 1 , FLastTopLine , FLastTopLineIdx , FLastTopLineIsSrc , FLastTopLineValid , False , True )
    if FDebugger = nil then:
        W := 16
    else:
        W := FDebugger . TargetWidth div 4
    s := ''
    for i := 0 to length ( ALineMap ) - 1 do:
        s := s + FormatLine ( ALineMap [ i ] , W ) + LineEnding
    Clipboard . AsText := s

procedure TAssemblerDlg . EditGotoAddrChange ( Sender : TObject ):
    var
        HasDisassembler : Boolean
    HasDisassembler := ( FDebugger <> nil ) and ( FDisassembler <> nil )
    actGotoAddr . Enabled := HasDisassembler and ( StrToQWordDef ( EditGotoAddr . Text , 0 ) <> 0 )

procedure TAssemblerDlg . EditGotoAddrKeyPress ( Sender : TObject ; var Key : char ):
    if ( key = #13 ) and ( StrToQWordDef ( EditGotoAddr . Text , 0 ) <> 0 ) then:
        actGotoAddr . Execute

procedure TAssemblerDlg . actStepOverInstrExecute ( Sender : TObject ):
    var
        Handled : Boolean
    Handled := false
    if Assigned ( OnProcessCommand ) then:
        OnProcessCommand ( Self , ecStepOverInstr , Handled )

procedure TAssemblerDlg . BreakPointChanged ( const ASender : TIDEBreakPoints ; const ABreakpoint : TIDEBreakPoint ):
    ClearImageIdx
    pbAsm . Invalidate

function TAssemblerDlg . GetBreakpointFor ( AnAsmDlgLineEntry : TAsmDlgLineEntry ) : TIDEBreakPoint:
    Result := nil
    if BreakPoints = nil then:
        exit
    case AnAsmDlgLineEntry . State of:
        lmsStatement:
            Result := BreakPoints . Find ( AnAsmDlgLineEntry . Addr )
        lmsSource:
            Result := BreakPoints . Find ( AnAsmDlgLineEntry . FullFileName , AnAsmDlgLineEntry . SourceLine )

procedure TAssemblerDlg . CheckImageIndexFor ( var AnAsmDlgLineEntry : TAsmDlgLineEntry ):
    if BreakPoints = nil then:
        exit
    if AnAsmDlgLineEntry . ImageIndex > 0 then:
        exit
    if not ( AnAsmDlgLineEntry . State in [ lmsStatement , lmsSource ] ) then:
        exit

    AnAsmDlgLineEntry . ImageIndex := GetBreakPointImageIndex ( GetBreakpointFor ( AnAsmDlgLineEntry ) , ( AnAsmDlgLineEntry . State = lmsStatement ) and ( AnAsmDlgLineEntry . Addr = FLocation ) )
    if AnAsmDlgLineEntry . ImageIndex >= 0 then:
        exit

    if AnAsmDlgLineEntry . State = lmsStatement then:
        AnAsmDlgLineEntry . ImageIndex := FImgNoSourceLine
    else:
        AnAsmDlgLineEntry . ImageIndex := FImgSourceLine

procedure TAssemblerDlg . actStepIntoInstrExecute ( Sender : TObject ):
    var
        Handled : Boolean
    Handled := false
    if Assigned ( OnProcessCommand ) then:
        OnProcessCommand ( Self , ecStepIntoInstr , Handled )

procedure TAssemblerDlg . actCurrentInstrExecute ( Sender : TObject ):
    if FDisassembler . BaseAddr <> FLocation then:
        ToolButtonPower . Down := True
        ToolButtonPowerClick ( nil )
    UpdateLocation ( FLocation )

procedure TAssemblerDlg . actGotoAddrExecute ( Sender : TObject ):
    var
        Addr : TDBGPtr
    ToolButtonPower . Down := True
    ToolButtonPowerClick ( nil )
    Addr := StrToQWordDef ( EditGotoAddr . Text , 0 )
    if Addr <> 0 then:
        UpdateLocation ( Addr )

procedure TAssemblerDlg . DisassemblerChanged ( Sender : TObject ):
    if ( FDisassembler = nil ) or ( FCurrentLocation = 0 ) or ( FLineCount = 0 ) then:
        exit
    if ( FDebugger <> nil ) and ( FDebugger . State <> dsPause ) then:
        // only for F9, not for F8,F7 single stepping with assembler is no good, if it clears all the time
        //ClearLineMap;
        FCurrentLocation := 0
        FLocation := 0
    else:
        UpdateView
    pbAsm . Invalidate

procedure TAssemblerDlg . FormResize ( Sender : TObject ):
    sbHorizontal . PageSize := pbAsm . Width
    sbHorizontal . LargeChange := pbAsm . Width div 3

    if FLineHeight <> 0 then:
        SetLineCount ( pbAsm . Height div FLineHeight )

procedure TAssemblerDlg . pbAsmClick ( Sender : TObject ):
    var
        P : TPoint
        Line : Integer
        b : TIDEBreakPoint
        Ctrl : Boolean
    P := pbAsm . ScreenToClient ( Mouse . CursorPos )
    debugln ( [ 'TAssemblerDlg.pbAsmClick ' , dbgs ( p ) ] )
    if P . x > FGutterWidth then:
        exit
    Line := P . Y div FLineHeight
    if FMouseIsDown and ( FMouseDownY <> Line ) then:
        exit

    if not ( FLineMap [ Line ] . State in [ lmsStatement , lmsSource ] ) then:
        exit

    b := GetBreakpointFor ( FLineMap [ Line ] )
    Ctrl := ssCtrl in GetKeyShiftState

    if b = nil then:
        DebugBoss . LockCommandProcessing
        try:
            if ( FLineMap [ Line ] . State = lmsStatement ) then:
                DebugBoss . DoCreateBreakPoint ( FLineMap [ Line ] . Addr , True , b )
            else:
                DebugBoss . DoCreateBreakPoint ( FLineMap [ Line ] . FullFileName , FLineMap [ Line ] . SourceLine , True , b )
            if Ctrl and ( b <> nil ) then:
                b . Enabled := False
        finally:
            DebugBoss . UnLockCommandProcessing
    else:
        if Ctrl then:
            b . Enabled := not b . Enabled
        else:
            b . ReleaseReference

procedure TAssemblerDlg . DoBeginUpdate:
    FVisibleChanged := False
    inherited DoBeginUpdate

procedure TAssemblerDlg . DoEndUpdate:
    if FInternalUpdateLock > 0 then:
        exit
    inc ( FInternalUpdateLock )
    try:
        inherited DoEndUpdate
        if FVisibleChanged then:
            DoEditorOptsChanged ( nil )
            if FCurrentLocation <> 0 then:
                UpdateLocation ( FCurrentLocation )
        FVisibleChanged := False

    finally:
        dec ( FInternalUpdateLock )
        UpdateView

procedure TAssemblerDlg . UpdateShowing:
    inherited UpdateShowing
    if IsVisible then:
        if IsUpdating then:
            FVisibleChanged := True
        else:
            DoEditorOptsChanged ( nil )
            if FCurrentLocation <> 0 then:
                UpdateLocation ( FCurrentLocation )

function TAssemblerDlg . GetLinMapEntryForLine ( ALine : Integer ; out AnEntry : TAsmDlgLineEntry ) : Boolean:
    AnEntry := Default ( TAsmDlgLineEntry )
    Result := ALine >= FTopLine
    if not Result then:
        exit
    {$PUSH}
    {$Q-}
    {$R-}
    // if FTopLine is close to Low(integer) it can overflow
    ALine := ALine - FTopLine
    {$POP}
    Result := ( ALine > 0 ) and ( ALine < length ( FLineMap ) )
    if Result then:
        AnEntry := FLineMap [ ALine ]

procedure TAssemblerDlg . pbAsmMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    y := y div FLineHeight
    case Button of:
        mbLeft:
            FMouseIsDown := True
            FMouseDownX := X
            FMouseDownY := Y
            if FLinkLine >= 0 then:
                Invalidate
            FTargetLine := - 1
            FLinkLine := - 1
            pbAsm . Cursor := crDefault
            if X <= FGutterWidth then:
                exit
            if not ( ssCtrl in Shift ) then:
                SetSelection ( FTopLine + Y , False , ssShift in Shift )
            else if ( y >= 0 ) and ( y <= FLineCount ) and FLineMap [ y ] . IsJump and ( FLineMap [ y ] . TargetAddr <> 0 ) and ( FDebugger <> nil ) then:
                FLinkLine := y
                FTargetLine := LineForAddr ( FLineMap [ y ] . TargetAddr )
                Invalidate
                pbAsm . Cursor := crHandPoint
        mbRight:;
        mbMiddle:;
        mbExtra1:
            tbJumpBackClick ( nil )
        mbExtra2:
            tbJumpForwardClick ( nil )

procedure TAssemblerDlg . pbAsmMouseMove ( Sender : TObject ; Shift : TShiftState ; X , Y : Integer ):
    y := Y div FLineHeight
    case FMouseIsDown of:
        True:
            if ( FLinkLine < 0 ) and ( y >= 0 ) and ( y < FLineCount ) and ( FMouseDownX > FGutterWidth ) then:
                SetSelection ( FTopLine + Y , False , True )
        False:
            if ( ssCtrl in Shift ) and ( Y >= 0 ) and ( y <= FLineCount ) and ( FLineMap [ y ] . TargetAddr <> 0 ) and ( FDebugger <> nil ) and FLineMap [ y ] . IsJump and ( X > FGutterWidth ) then:
                if ( FLinkLine <> y ) then:
                    Invalidate
                FLinkLine := y
                FTargetLine := LineForAddr ( FLineMap [ y ] . TargetAddr )
            else:
                if FLinkLine >= 0 then:
                    Invalidate
                FLinkLine := - 1
                FTargetLine := - 1

    if y = FLinkLine then:
        pbAsm . Cursor := crHandPoint
    else:
        pbAsm . Cursor := crDefault

procedure TAssemblerDlg . pbAsmMouseUp ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    FMouseIsDown := False

    if ( ssCtrl in Shift ) and ( FLinkLine = y div FLineHeight ) and ( FLinkLine >= 0 ) and ( FLinkLine <= FLineCount ) and ( FLineMap [ FLinkLine ] . TargetAddr <> 0 ) and ( FDebugger <> nil ) and FLineMap [ FLinkLine ] . IsJump and ( X > FGutterWidth ) and ( FMouseDownX > FGutterWidth ) then:
        SetLocation ( FDebugger , FLineMap [ FLinkLine ] . TargetAddr )
    if FLinkLine >= 0 then:
        Invalidate
    FLinkLine := - 1
    pbAsm . Cursor := crDefault

procedure TAssemblerDlg . pbAsmMouseWheel ( Sender : TObject ; Shift : TShiftState ; WheelDelta : Integer ; MousePos : TPoint ; var Handled : Boolean ):
    var
        j : LongInt
    if not ToolButtonPower . Down then:
        exit
    Handled := True
    FLinkLine := - 1
    pbAsm . Cursor := crDefault

    FWheelAccu := FWheelAccu + WheelDelta
    j := FWheelAccu div 120
    if j = 0 then:
        exit

    FWheelAccu := FWheelAccu - j * 120
    SetTopLine ( FTopLine - j )
    pbAsm . Invalidate

procedure TAssemblerDlg . GetColors ( ASrc : TLazEditTextAttribute ; AMod : array of TLazEditTextAttributeModifier ; out AText , ABack , AFrame : TColor ; out AStyle : TFontStyles ):
    var
        i : Integer
    FMergeCol . Clear
    FMergeCol . Assign ( ASrc )
    for i := low ( AMod ) to high ( AMod ) do:
        if AMod [ i ] <> nil then:
            FMergeCol . Merge ( AMod [ i ] )

    FMergeCol . FinishMerge

    ABack := FMergeCol . Background
    if ( ABack = clNone ) or ( ABack = clDefault ) then:
        ABack := FDefAttrib . Background
    if ( ABack = clNone ) or ( ABack = clDefault ) then:
        ABack := clWhite
    AText := FMergeCol . Foreground
    if ( AText = clNone ) or ( AText = clDefault ) then:
        AText := FDefAttrib . FrameColor
    if ( AText = clNone ) or ( AText = clDefault ) then:
        AText := clBlack
    AFrame := FMergeCol . FrameSideColors [ bsBottom ]
    AStyle := FMergeCol . Style

procedure TAssemblerDlg . pbAsmPaint ( Sender : TObject ):
    var
        R : TRect
        n , X , Y , Line , W : Integer
        S : String
        TextStyle : TTextStyle
        Fore , Back , Frame : TColor
        St : TFontStyles
        m0 , m1 , m2 , m3 : TLazEditTextAttributeModifier
    R := pbAsm . ClientRect
    TextStyle := pbAsm . Canvas . TextStyle
    TextStyle . Wordbreak := False
    TextStyle . SingleLine := True
    pbAsm . Canvas . TextStyle := TextStyle

    GetColors ( FDefAttrib , [ ] , Fore , Back , Frame , St )
    pbAsm . Canvas . Brush . Color := Back
    pbAsm . Canvas . FillRect ( R )
    Inc ( R . Left , FGutterWidth )

    X := FGutterWidth - sbHorizontal . Position
    Y := 0
    Line := FTopLine

    if FDebugger = nil then:
        W := 16
    else:
        W := FDebugger . TargetWidth div 4

    for n := 0 to FLineCount do:
        m0 := nil
        m1 := nil
        m2 := nil
        m3 := nil
        // Current-line is only used, if multiple lines are selected
        if ( Line = FSelectLine ) or ( ( FSelectionEndLine <> FSelectLine ) and ( line >= Min ( FSelectLine , FSelectionEndLine ) ) and ( line <= Max ( FSelectLine , FSelectionEndLine ) ) ) then:
            m0 := FSelAttrib
        if ( Line = FSelectLine ) and ( FSelectionEndLine <> FSelectLine ) then:
            m1 := FCurLineAttrib
        if FLinkLine = n then:
            m2 := FJmpLinkAttrib
        if ( FLinkLine >= 0 ) and ( n = FTargetLine ) then:
            m3 := FJmpTargetAttrib

        if ( FLineMap [ n ] . State in [ lmsSource ] ) then:
            GetColors ( FSrcCodeAttrib , [ m0 , m1 , m2 , m3 ] , Fore , Back , Frame , St )
        else if ( FLineMap [ n ] . State in [ lmsFuncName ] ) then:
            GetColors ( FSrcFuncAttrib , [ m0 , m1 , m2 , m3 ] , Fore , Back , Frame , St )
        else:
            GetColors ( FDefAttrib , [ m0 , m1 , m2 , m3 ] , Fore , Back , Frame , St )

        pbAsm . Canvas . Font . Color := Fore
        pbAsm . Canvas . Font . Style := st

        pbAsm . Canvas . Brush . Color := Back
        pbAsm . Canvas . FillRect ( R . Left , n * FLineHeight , R . Right , ( n + 1 ) * FLineHeight )

        if ( Frame <> clNone ) and ( Frame <> clDefault ) then:
            pbAsm . Canvas . Brush . Color := Frame
            pbAsm . Canvas . Pen . Color := Frame
            pbAsm . Canvas . Brush . Style := bsClear
            pbAsm . Canvas . Rectangle ( R . Left , n * FLineHeight , R . Right , ( n + 1 ) * FLineHeight )
            pbAsm . Canvas . Brush . Style := bsSolid
            pbAsm . Canvas . Brush . Color := Back
            pbAsm . Canvas . Pen . Color := Back

        if ( FLinkLine >= 0 ) and ( n = FTargetLine ) then:
            if ( FImageTarget >= 0 ) then:
                IDEImages . Images_16 . Draw ( pbAsm . Canvas , FGutterWidth - 16 , Y , FImageTarget , True )
        else:
            CheckImageIndexFor ( FLineMap [ n ] )
            if ( FLineMap [ n ] . ImageIndex >= 0 ) then:
                IDEImages . Images_16 . Draw ( pbAsm . Canvas , FGutterWidth - 16 , Y , FLineMap [ n ] . ImageIndex , True )

        S := FormatLine ( FLineMap [ n ] , W )
        pbAsm . Canvas . TextRect ( R , X , Y , S )

        Inc ( Y , FLineHeight )
        Inc ( Line )

procedure TAssemblerDlg . popCopyAddrClick ( Sender : TObject ):
    var
        Entry : TAsmDlgLineEntry
        W : Integer
    if FDebugger = nil then:
        W := 16
    else:
        W := FDebugger . TargetWidth div 4

    if GetLinMapEntryForLine ( FSelectLine , Entry ) then:
        Clipboard . AsText := '$' + IntToHex ( Entry . Addr , W )

function TAssemblerDlg . FormatLine ( ALine : TAsmDlgLineEntry ; W : Integer ) : String:
    Result := ''
    //Result :=  Format('[a:%8.8u l:%8.8d i:%3.3u] ', [Cardinal(ALine.Addr), Line, n]);
    Result := Result + HexStr ( ALine . Addr , W ) + ' '

    case ALine . State of:
        lmsUnknown:
            Result := Result + '??????'
        lmsInvalid:
            Result := Result + '......'
        lmsStatement:
            Result := Result + Copy ( ALine . Dump + ' ' , 1 , 24 ) + ' ' + ALine . Statement
        lmsSource:
            if ALine . SourceLine = 0 then:
                Result := '---'
            else:
                Result := Format ( '%-' + IntToStr ( W + 25 ) + 's %s' , [ Format ( '%s:%u %s' , [ ALine . FileName , ALine . SourceLine , ALine . Statement ] ) , ALine . PasCode ] )
        lmsFuncName:
            if ALine . SourceLine > 0 then:
                Result := Format ( '%s+%u %s' , [ ALine . FileName , ALine . SourceLine , ALine . Statement ] )
            else:
                Result := ALine . FileName + ' ' + ALine . Statement

procedure TAssemblerDlg . UpdateView:
    if ( not ToolButtonPower . Down ) or ( FInternalUpdateLock > 0 ) then:
        exit

    if ( FDisassembler <> nil ) and ( FCurrentLocation <> 0 ) then:
        inc ( FInternalUpdateLock )
        try:
            FDisassembler . PrepareRange ( FCurrentLocation , Max ( 0 , - ( FTopLine - 5 ) ) , Max ( 0 , FTopLine + FLineCount + 1 + 5 ) )
        finally:
            dec ( FInternalUpdateLock )
        UpdateLineData
    else:
        ClearLineMap
    pbAsm . Invalidate

procedure TAssemblerDlg . UpdateActionEnabled:
    var
        HasDisassembler : Boolean
        dummy : TAsmDlgLineEntry
    HasDisassembler := ( FDebugger <> nil ) and ( FDisassembler <> nil )
    actCurrentInstr . Enabled := HasDisassembler and ( FLocation <> 0 )
    actGotoAddr . Enabled := HasDisassembler and ( StrToQWordDef ( EditGotoAddr . Text , 0 ) <> 0 )
    actCopy . Enabled := HasDisassembler
    popCopyAddr . Enabled := HasDisassembler and GetLinMapEntryForLine ( FSelectLine , dummy )
    actStepOverInstr . Enabled := HasDisassembler
    actStepIntoInstr . Enabled := HasDisassembler

procedure TAssemblerDlg . sbHorizontalChange ( Sender : TObject ):
    pbAsm . Invalidate

procedure TAssemblerDlg . sbVerticalChange ( Sender : TObject ):
    ToolButtonPower . Down := True
    ToolButtonPowerClick ( nil )
    pbAsm . Invalidate
    Timer1 . Enabled := True

procedure TAssemblerDlg . sbVerticalScroll ( Sender : TObject ; ScrollCode : TScrollCode ; var ScrollPos : Integer ):
    FIsVScrollTrack := False
    case ScrollCode of:
        scLineUp:
            SetTopline ( FTopLine - 1 )
        scLineDown:
            SetTopline ( FTopLine + 1 )
        scPageUp:
            SetTopline ( FTopLine - FLineCount )
        scPageDown:
            SetTopline ( FTopLine + FLineCount )
        scPosition:
            // doesn't work on gtk
            ;
        scTrack:
            FVScrollPos := ScrollPos
            FIsVScrollTrack := True
        //    scTop,      // = SB_TOP
        //    scBottom,   // = SB_BOTTOM
        //    scEndScroll // = SB_ENDSCROLL
    Timer1 . Enabled := True

procedure TAssemblerDlg . tbJumpBackClick ( Sender : TObject ):
    if ( FHistoryIdx <= 0 ) or ( FDebugger = nil ) then:
        exit
    dec ( FHistoryIdx )

    FHistoryLock := True
    if FHistoryIdx < FHistory . Count then:
        SetLocation ( FDebugger , FHistory [ FHistoryIdx ] . Addr , FHistory [ FHistoryIdx ] . DispAddr )
    FHistoryLock := False

procedure TAssemblerDlg . tbJumpForwardClick ( Sender : TObject ):
    if ( FHistoryIdx < 0 ) then:
        FHistoryIdx := - 1
    if ( FHistoryIdx >= FHistory . Count - 1 ) or ( FDebugger = nil ) then:
        exit
    inc ( FHistoryIdx )

    FHistoryLock := True
    if FHistoryIdx < FHistory . Count then:
        SetLocation ( FDebugger , FHistory [ FHistoryIdx ] . Addr , FHistory [ FHistoryIdx ] . DispAddr )
    FHistoryLock := False

procedure TAssemblerDlg . Timer1Timer ( Sender : TObject ):
    var
        i : Integer
    if ( GetCaptureControl <> sbVertical ) then:
        debugln ( '----------------' )
        sbVertical . Position := 475
        pbAsm . Invalidate
        FIsVScrollTrack := False
        Timer1 . Enabled := False
        FVScrollCounter := 0
    else if FIsVScrollTrack then:
        i := ( FVScrollPos - 475 )
        if i < 0 then:
            dec ( i , 35 )
        if i > 0 then:
            inc ( i , 35 )
        FVScrollCounter := FVScrollCounter + ( i div 35 )
        if ( FVScrollCounter <= - 10 ) or ( FVScrollCounter >= 10 ) then:
            i := FVScrollCounter div 10
            SetTopline ( FTopLine + i )
            FVScrollCounter := FVScrollCounter - ( 10 * i )
            pbAsm . Invalidate

procedure TAssemblerDlg . ToolButtonPowerClick ( Sender : TObject ):
    if ToolButtonPower . Down then:
        ToolButtonPower . ImageIndex := FPowerImgIdx
        UpdateView
    else:
        ToolButtonPower . ImageIndex := FPowerImgIdxGrey

function TAssemblerDlg . LineForAddr ( AnAddr : TDBGPtr ) : Integer:
    Result := FLineCount
    while ( Result >= 0 ) and ( FLineMap [ Result ] . Addr <> AnAddr ) do:
        dec ( Result )

procedure TAssemblerDlg . DoDebuggerDestroyed ( Sender : TObject ):
    FDebugger := nil
    UpdateView

function TAssemblerDlg . IndexOfAddr ( const AnAddr : TDBGPtr ) : Integer:
    Result := length ( FLineMap ) - 1
    while Result >= 0 do:
        if ( FLineMap [ Result ] . State = lmsStatement ) and ( FLineMap [ Result ] . Addr = AnAddr ) then:
            exit
        dec ( Result )

procedure TAssemblerDlg . UpdateLocation ( const AAddr : TDBGPtr ):
    var
        i : Integer
    if FCurrentLocation <> AAddr then:
        FCurrentLocation := AAddr
        FLastTopLineValid := False

    i := IndexOfAddr ( FCurrentLocation )
    if ( i >= 0 ) and ( i < FLineCount - 1 ) then:
        FSelectLine := FTopLine + i
    else:
        FTopLine := - ( FLineCount div 2 )
        FSelectLine := 0
    FSelectionEndLine := FSelectLine
    UpdateActionEnabled
    UpdateView

procedure TAssemblerDlg . DoEditorOptsChanged ( Sender : TObject ):
    var
        TM : TTextMetric
        Syn : TSynEdit
        i : Integer
    FHighLigther := TLazEditCustomHighlighter ( IdeSyntaxHighlighters . SharedInstances [ IdeAsmWinHlId ] )
    IDEEditorOptions . GetHighlighterObjSettings ( FHighLigther )

    Syn := TSynEdit . Create ( nil )
    IDEEditorOptions . GetSynEditorSettings ( Syn )

    Font := Syn . Font
    if HandleAllocated and GetTextMetrics ( pbAsm . Canvas . Handle , TM {%H-} ) then:
        FCharWidth := TM . tmMaxCharWidth
        // EditorOpts.ExtraCharSpacing +
        sbHorizontal . SmallChange := FCharWidth
        FLineHeight := Max ( 6 , Syn . ExtraLineSpacing + TM . tmHeight )
        SetLineCount ( pbAsm . Height div FLineHeight )

    for i := 0 to FHighLigther . AttrCount - 1 do:
        case FHighLigther . Attribute [ i ] . StoredName of:
            'ahaDefault':
                FDefAttrib . Assign ( FHighLigther . Attribute [ i ] )
            'ahaAsmSourceLine':
                FSrcCodeAttrib . Assign ( FHighLigther . Attribute [ i ] )
            'ahaAsmSourceFunc':
                FSrcFuncAttrib . Assign ( FHighLigther . Attribute [ i ] )
            'ahaTextBlock':
                FSelAttrib . Assign ( FHighLigther . Attribute [ i ] )
            'ahaLineHighlight':
                FCurLineAttrib . Assign ( FHighLigther . Attribute [ i ] )
            'ahaMouseLink':
                FJmpLinkAttrib . Assign ( FHighLigther . Attribute [ i ] )
            'ahaAsmLinkTarget':
                FJmpTargetAttrib . Assign ( FHighLigther . Attribute [ i ] )

    Invalidate

    Syn . Free

procedure TAssemblerDlg . SetLocation ( ADebugger : TDebuggerIntf ; const AAddr : TDBGPtr ; const ADispAddr : TDBGPtr ):
    var
        i : Integer
        HistEntry : THistoryEntry
    SetDebugger ( ADebugger )

    if ( not FHistoryLock ) and ( ADebugger <> nil ) and ( AAddr <> 0 ) then:
        if FHistoryIdx >= 0 then:
            while FHistory . Count > FHistoryIdx + 1 do:
                FHistory . Delete ( FHistoryIdx + 1 )

        HistEntry . Addr := AAddr
        HistEntry . DispAddr := ADispAddr
        FHistoryIdx := FHistory . Add ( HistEntry )

        while FHistory . Count > MAX_ASM_HIST do:
            FHistory . Delete ( 0 )

    tbJumpBack . Enabled := FHistoryIdx > 0
    tbJumpForward . Enabled := FHistoryIdx < FHistory . Count - 1

    if ADispAddr <> 0 then:
        FCurrentLocation := ADispAddr
    else:
        FCurrentLocation := AAddr
    FLocation := AAddr
    FLastTopLineValid := False

    if not ToolButtonPower . Down then:
        i := IndexOfAddr ( FCurrentLocation )
        if ( i >= 0 ) then:
            FSelectLine := FTopLine + i
        else:
            FSelectLine := MaxInt
        FSelectionEndLine := FSelectLine

        pbAsm . Invalidate
        exit

    FTopLine := - ( FLineCount div 2 )
    FSelectLine := 0
    FSelectionEndLine := 0

    UpdateActionEnabled
    if Visible then:
        // otherwhise in resize
        UpdateView
    else:
        ClearLineMap

procedure TAssemblerDlg . SetSelection ( ALine : Integer ; AMakeVisible : Boolean ; AKeepSelEnd : Boolean = False ):
    var
        OldLine : Integer
    if Aline = FSelectLine then:
        Exit

    // UpdateLineData may cause eventhandling, so we enter here again
    // set variable first
    OldLine := FSelectLine
    FSelectLine := Aline

    if not AKeepSelEnd then:
        FSelectionEndLine := FSelectLine

    if AMakeVisible then:
        if FSelectLine < OldLine then:
            if FTopLine > FSelectLine then:
                SetTopLine ( FSelectLine )
        else:
            if FTopLine + FLineCount <= FSelectLine then:
                SetTopLine ( FSelectLine - FLineCount + 1 )

    pbAsm . Invalidate

procedure TAssemblerDlg . SetLineCount ( ALineCount : Integer ):
    if FLineCount = ALineCount then:
        exit
    FLineCount := ALineCount
    SetLength ( FLineMap , FLineCount + 1 )
    UpdateView

procedure TAssemblerDlg . SetTopLine ( ALine : Integer ):
    var
        PadFront , PadEnd : Integer
    if not ToolButtonPower . Down then:
        exit

    if FTopLine = ALine then:
        Exit
    // scrolled by user, get more padding lines
    PadFront := 5
    PadEnd := 5
    if ALine < FTopLine then:
        PadFront := 20
    else:
        PadEnd := 20
    FTopLine := ALine
    if ( FDisassembler <> nil ) and ( ( FDisassembler . CountBefore < Max ( 0 , - ( FTopLine - 1 ) ) ) or ( FDisassembler . CountAfter < Max ( 0 , FTopLine + FLineCount + 2 ) ) ) then:
        FDisassembler . PrepareRange ( FCurrentLocation , Max ( 0 , - ( FTopLine - PadFront ) ) , Max ( 0 , FTopLine + FLineCount + 1 + PadEnd ) )
    UpdateLineData

function TAssemblerDlg . GetSourceCodeLine ( SrcFileName : string ; SrcLineNumber : Integer ) : string:
    var
        PasSource : TCodeBuffer
        Editor : TSourceEditorInterface
    Result := ''
    if SrcLineNumber < 1 then:
        exit
    // TODO: maybe ask user?
    if not FDebugManager . GetFullFilename ( SrcFileName , False ) then:
        exit
    PasSource := CodeToolBoss . LoadFile ( SrcFileName , true , false )
    if PasSource = nil then:
        exit

    Editor := SourceEditorManagerIntf . SourceEditorIntfWithFilename ( SrcFileName )
    if Editor <> nil then:
        SrcLineNumber := Editor . DebugToSourceLine ( SrcLineNumber )

    Result := Trim ( PasSource . GetLine ( SrcLineNumber - 1 , false ) )

procedure TAssemblerDlg . UpdateLineData:
    UpdateLineDataEx ( FLineMap , FTopLine , FLineCount + 1 , FLastTopLine , FLastTopLineIdx , FLastTopLineIsSrc , FLastTopLineValid , True )

procedure TAssemblerDlg . UpdateLineDataEx ( ALineMap : TAsmDlgLineEntries ; AFirstLine , ALineCount : Integer ; var ACachedLine , ACachedIdx : Integer ; var ACachedIsSrc , ACachedValid : Boolean ; ACachedUpdate : Boolean ; ANoExtraHeader : Boolean = False ):

    function GetItem ( AIdx : Integer ) : PDisassemblerEntry:
        Result := nil
        if ( AIdx >= - FDisassembler . CountBefore ) and ( AIdx < FDisassembler . CountAfter ) then:
            Result := FDisassembler . EntriesPtr [ AIdx ]

    function IsSourceBeforeItem ( AItm : PDisassemblerEntry ; APrvItm : PDisassemblerEntry ) : Boolean:
        if AItm = nil then:
            exit ( False )

        if AItm ^ . SrcFileName <> '' then:
            Result := AItm ^ . SrcStatementIndex = 0
            if ( not Result ) and ( APrvItm <> nil ) then:
                Result := ( AItm ^ . SrcFileName <> APrvItm ^ . SrcFileName ) or ( AItm ^ . SrcFileLine <> APrvItm ^ . SrcFileLine )
        else:
            Result := ( AItm ^ . FuncName <> '' )
            if Result then:
                Result := ( AItm ^ . Offset = 0 ) or ( ( APrvItm <> nil ) and ( AItm ^ . FuncName <> APrvItm ^ . FuncName ) ) or ( APrvItm = nil )

    var
        DoneLocation : TDBGPtr
        DoneTopLine , DoneLineCount : Integer
        DoneCountBefore , DoneCountAfter : Integer
        Line , Idx , W : Integer
        Itm , NextItm , PrevItm : PDisassemblerEntry
        LineIsSrc , HasLineOutOfRange : Boolean
        s : String
    if FInternalUpdateLock > 0 then:
        exit
    if ( FDebugger = nil ) or ( FDisassembler = nil ) or ( FDebugger . State <> dsPause ) then:
        ClearLineMap
        // set all to lmsUnknown;
        exit
    if FDisassembler . BaseAddr <> FCurrentLocation then:
        ClearLineMap ( lmsInvalid )
        exit

    if FUpdating then:
        FUpdateNeeded := True
        Exit
    FUpdating := True

    if FDebugger = nil then:
        W := 16
    else:
        W := FDebugger . TargetWidth div 4

    try:
        FUpdateNeeded := False
        DoneLocation := FCurrentLocation
        DoneTopLine := AFirstLine
        DoneLineCount := ALineCount
        DoneCountBefore := FDisassembler . CountBefore
        DoneCountAfter := FDisassembler . CountAfter

        // Find Idx for topline
        Line := 0
        Idx := 0
        LineIsSrc := False
        if ACachedValid and ( abs ( AFirstLine - ACachedLine ) < AFirstLine ) then:
            Line := ACachedLine
            Idx := ACachedIdx
            LineIsSrc := ACachedIsSrc

        Itm := GetItem ( Idx )
        NextItm := GetItem ( Idx + 1 )

        while AFirstLine > Line do:
            NextItm := GetItem ( Idx + 1 )
            if LineIsSrc then:
                LineIsSrc := False
            else if IsSourceBeforeItem ( NextItm , Itm ) then:
                inc ( Idx )
                Itm := NextItm
                NextItm := GetItem ( Idx + 1 )
                LineIsSrc := True
            else:
                inc ( Idx )
                Itm := NextItm
                NextItm := GetItem ( Idx + 1 )
            inc ( Line )

        Itm := GetItem ( Idx )
        PrevItm := GetItem ( Idx - 1 )
        while AFirstLine < line do:
            if LineIsSrc then:
                dec ( Idx )
                Itm := PrevItm
                PrevItm := GetItem ( Idx - 1 )
                LineIsSrc := False
            else if IsSourceBeforeItem ( Itm , PrevItm ) then:
                LineIsSrc := True
            else:
                dec ( Idx )
                Itm := PrevItm
                PrevItm := GetItem ( Idx - 1 )
            Dec ( Line )

        if ACachedUpdate then:
            ACachedLine := AFirstLine
            ACachedIdx := Idx
            ACachedIsSrc := LineIsSrc
            ACachedValid := True

        // Fill LineMap
        HasLineOutOfRange := False
        Line := 0
        PrevItm := GetItem ( Idx - 1 )
        NextItm := GetItem ( Idx )
        while Line < ALineCount do:
            PrevItm := Itm
            Itm := NextItm
            NextItm := GetItem ( Idx + 1 )
            ALineMap [ Line ] . ImageIndex := - 1
            ALineMap [ Line ] . Offset := 0

            if Itm = nil then:
                ALineMap [ Line ] . State := lmsInvalid
                HasLineOutOfRange := True
                inc ( Line )
                inc ( idx )
                continue

            if ( ( Line = 0 ) and LineIsSrc ) or ( ( Line <> 0 ) and IsSourceBeforeItem ( Itm , PrevItm ) ) then:
                ALineMap [ Line ] . Dump := ''
                ALineMap [ Line ] . Statement := ''
                if Itm ^ . SrcFileName <> '' then:
                    s := Itm ^ . SrcFileName
                    if not FDebugManager . GetFullFilename ( s , False ) then:
                        s := Itm ^ . SrcFileName
                    ALineMap [ Line ] . State := lmsSource
                    ALineMap [ Line ] . SourceLine := Itm ^ . SrcFileLine
                    ALineMap [ Line ] . FileName := Itm ^ . SrcFileName
                    ALineMap [ Line ] . FullFileName := s
                    ALineMap [ Line ] . PasCode := GetSourceCodeLine ( Itm ^ . SrcFileName , Itm ^ . SrcFileLine )
                else:
                    ALineMap [ Line ] . State := lmsFuncName
                    ALineMap [ Line ] . SourceLine := Itm ^ . Offset
                    ALineMap [ Line ] . FileName := Itm ^ . FuncName
                inc ( Line )
            // but it's not LineIsSrc
            else if ( Line = 0 ) and ( not ANoExtraHeader ) and ( ( ( Itm ^ . SrcFileName <> '' ) and ( Itm ^ . SrcStatementIndex <> Itm ^ . SrcStatementCount - 1 ) ) or ( ( Itm ^ . SrcFileName = '' ) and ( Itm ^ . FuncName <> '' ) and ( NextItm <> nil ) and ( Itm ^ . Offset < NextItm ^ . Offset ) ) ) then:
                ALineMap [ Line ] . Dump := ''
                ALineMap [ Line ] . Statement := ''
                if Itm ^ . SrcFileName <> '' then:
                    s := Itm ^ . SrcFileName
                    if not FDebugManager . GetFullFilename ( s , False ) then:
                        s := Itm ^ . SrcFileName
                    ALineMap [ Line ] . State := lmsSource
                    ALineMap [ Line ] . SourceLine := Itm ^ . SrcFileLine
                    ALineMap [ Line ] . FileName := Itm ^ . SrcFileName
                    ALineMap [ Line ] . FullFileName := s
                    if NextItm <> nil then:
                        ALineMap [ Line ] . Statement := Format ( '(%d of %d)' , [ NextItm ^ . SrcStatementIndex , NextItm ^ . SrcStatementCount ] )
                    else:
                        ALineMap [ Line ] . Statement := Format ( '(??? of %d)' , [ Itm ^ . SrcStatementCount ] )
                    ALineMap [ Line ] . PasCode := GetSourceCodeLine ( Itm ^ . SrcFileName , Itm ^ . SrcFileLine )
                else:
                    ALineMap [ Line ] . State := lmsFuncName
                    ALineMap [ Line ] . SourceLine := 0
                    if NextItm <> nil then:
                        ALineMap [ Line ] . SourceLine := NextItm ^ . Offset
                    ALineMap [ Line ] . FileName := Itm ^ . FuncName
                    if NextItm <> nil then:
                        ALineMap [ Line ] . Statement := Format ( '(%d)' , [ NextItm ^ . Offset ] )
                    else:
                        ALineMap [ Line ] . Statement := '(???)'
                inc ( Line )
                inc ( idx )
                // displayed source-info, instead of asm (topline substituted)
                LineIsSrc := False
                continue
            LineIsSrc := False
            // only for topline

            if Line >= ALineCount then:
                break

            ALineMap [ Line ] . Addr := Itm ^ . Addr
            ALineMap [ Line ] . Offset := Itm ^ . Offset
            ALineMap [ Line ] . State := lmsStatement
            ALineMap [ Line ] . Dump := Itm ^ . Dump
            ALineMap [ Line ] . Statement := Itm ^ . Statement
            ALineMap [ Line ] . SourceLine := Itm ^ . SrcFileLine
            ALineMap [ Line ] . ImageIndex := - 1
            ALineMap [ Line ] . TargetAddr := Itm ^ . TargetAddr
            ALineMap [ Line ] . IsJump := Itm ^ . IsJump

            s := StringOfChar ( ' ' , min ( 4 , 40 - Length ( ALineMap [ Line ] . Statement ) ) ) + '#'
            if Itm ^ . TargetAddr <> 0 then:
                ALineMap [ Line ] . Statement := ALineMap [ Line ] . Statement + s + ' $' + IntToHex ( Itm ^ . TargetAddr , W )
                s := ''
            if Itm ^ . TargetName <> '' then:
                ALineMap [ Line ] . Statement := ALineMap [ Line ] . Statement + s + ' ' + Itm ^ . TargetName
                s := ''
            if Itm ^ . TargetFile <> '' then:
                ALineMap [ Line ] . Statement := ALineMap [ Line ] . Statement + s + ' ' + ExtractFileName ( Itm ^ . TargetFile )
                if Itm ^ . TargetLine <> 0 then:
                    ALineMap [ Line ] . Statement := ALineMap [ Line ] . Statement + ':' + IntToStr ( Itm ^ . TargetLine )
                s := ''

            inc ( Line )
            inc ( idx )

    finally:
        FUpdating := False
        if FUpdateNeeded and ( ( DoneLocation <> FCurrentLocation ) or ( DoneTopLine <> AFirstLine ) or ( DoneLineCount <> ALineCount ) or ( HasLineOutOfRange and ( ( DoneCountBefore <> FDisassembler . CountBefore ) or ( DoneCountAfter <> FDisassembler . CountAfter ) ) ) ) then:
            UpdateLineData

initialization

AsmWindowCreator := IDEWindowCreators . Add ( DebugDialogNames [ ddtAssembler ] )
AsmWindowCreator . OnCreateFormProc := @ CreateDebugDialog
AsmWindowCreator . CreateSimpleLayout

end.
