unit HeapTrcView

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IDEIntf
// BuildIntf
// LeakView
uses Classes , SysUtils , Types , XMLConf , DOM , Contnrs , Forms , Controls , Dialogs , StdCtrls , ComCtrls , ExtCtrls , LCLType , Clipbrd , LResources , LCLStrConsts , LCLProc , FileUtil , LazFileUtils , LazIDEIntf , MenuIntf , ToolBarIntf , IDECommands , SrcEditorIntf , ProjectIntf , LeakInfo , SynEdit

const
    CMaxRecentFiles = 8

type
    TJumpProc = procedure ( Sender : TObject ; const SourceName : string ; Line , Column : integer ) of object

    { THeapTrcViewForm }

    THeapTrcViewForm = class ( TForm ):
        btnUpdate : TButton
        btnBrowse : TButton
        btnClipboard : TButton
        BtnResolve : TButton
        chkUseRaw : TCheckBox
        chkStayOnTop : TCheckBox
        edtTrcFileName : TComboBox
        lblTrcFile : TLabel
        ctrlPanel : TPanel
        OpenDialog : TOpenDialog
        trvTraceInfo : TTreeView
        pnlSummary : TPanel
        lblLeakingMemSize : TLabel
        lblLeakingBlocksCount : TLabel
        lblTotalMemAlloc : TLabel
        procedure btnClipboardClick ( Sender : TObject )
        procedure BtnResolveClick ( Sender : TObject )
        procedure btnUpdateClick ( Sender : TObject )
        procedure btnBrowseClick ( Sender : TObject )
        procedure chkStayOnTopChange ( Sender : TObject )
        procedure chkUseRawChange ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure FormDropFiles ( Sender : TObject ; const FileNames : array of string )
        procedure FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure trvTraceInfoDblClick ( Sender : TObject )
        procedure trvTraceInfoKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        private
        Finfo : TLeakInfo
        fItems : TStackTraceList

        procedure SetSummaryInfo ( aTotalMemAlloc , aLeakingMemSize , aLeakingBlocksCount : int64 )

        procedure DoUpdateLeaks ( aInfo : TLeakInfo )
        procedure DoUpdateLeaksFromText ( aText : string )
        procedure DoUpdateLeaksFromFile ( aFileName : string )

        procedure ItemsToTree
        procedure ChangeTreeText

        procedure ClearItems
        procedure DoJump

        function GetStackTraceText ( trace : TStackTrace ; useRaw : Boolean ) : string
        function GetStackLineText ( const Line : TStackLine ; useRaw : Boolean ) : string

        procedure SaveState ( cfg : TXMLConfig )
        procedure LoadState ( cfg : TXMLConfig )

        procedure AddFileToList ( const FileName : AnsiString )
        protected
        procedure LazarusJump ( Sender : TObject ; const SourceFile : string ; Line , Column : Integer )
        public
        destructor Destroy; override;
        public
        OnJumpProc : TJumpProc
        //= procedure (Sender: TObject; const SourceName: string; Line: integer) of object;

resourcestring
    StackTraceFormat = 'Leak: %d bytes x %d times'
    // number of bytes leaked, leaks count
    StackTraceFormatSingle = 'Leak: %d bytes'
    // number of bytes leaked
    StackLineFormatWithFile = '%s file: %s : %d; '
    // stack addr, filename (no path), line number

    strTotalMemAlloc = 'Total Mem allocated: %d'
    strLeakingMemSize = 'Leaking Mem Size: %d'
    strLeakingBlocksCount = 'Leaking Blocks Count: %d'
    //
    rsErrorParse = 'Error while parsing trace file'
    rsDTimes = ' (%d times)'
    rsLeakView = 'Leaks and Traces'
    //
    slblTrace = 'Trace file'
    sbtnUpdate = 'Update'
    sbtnClipBrd = 'Paste Clipboard'
    sbtnResolve = 'Resolve'
    schkRaw = 'Raw leak data'
    schkTop = 'Stay on top'
    sfrmCap = 'Leaks and Traces - HeapTrc and GDB backtrace output viewer'
    sfrmSelectFileWithDebugInfo = 'Select file with debug info'
    sfrmSelectTrcFile = 'Select file with trace log'
    brkFailedToOpenFile = 'Failed to open file'
    brkFailedToOpenSJumpToCurren = 'Failed to open "%s". Jump to appropriate line in current editor instead?'
    brkFailedToOpenS = 'Failed to open "%s".'

var
    HeapTrcViewForm : THeapTrcViewForm = nil

    // JumpProc is the callback that is called everytime user double clicks
    // on the leak line. It's legal to pass nil, then LazarusIDE is used to peform a jump
procedure ShowHeapTrcViewForm ( JumpProc : TJumpProc = nil )

procedure Register

implementation

{$R *.lfm}

procedure ShowHeapTrcViewForm ( JumpProc : TJumpProc ):
    if not Assigned ( HeapTrcViewForm ) then:
        HeapTrcViewForm := THeapTrcViewForm . Create ( Application )
    if Assigned ( JumpProc ) then:
        HeapTrcViewForm . OnJumpProc := JumpProc
    else:
        HeapTrcViewForm . OnJumpProc := @ HeapTrcViewForm . LazarusJump
    HeapTrcViewForm . Show

{ THeapTrcViewForm }

procedure THeapTrcViewForm . btnUpdateClick ( Sender : TObject ):
    DoUpdateLeaksFromFile ( edtTrcFileName . Text )
    AddFileToList ( edtTrcFileName . Text )

procedure THeapTrcViewForm . btnClipboardClick ( Sender : TObject ):
    DoUpdateLeaksFromText ( Clipboard . AsText )
    edtTrcFileName . Text := ''
    // avoid confusion about loading a report from a file

procedure THeapTrcViewForm . BtnResolveClick ( Sender : TObject ):
    if Finfo = nil then:
        exit

    OpenDialog . FileName := ''
    OpenDialog . Filter := ''
    OpenDialog . Title := sfrmSelectFileWithDebugInfo
    if not OpenDialog . Execute then:
        Exit

    Finfo . ResolveLeakInfo ( OpenDialog . FileName , fItems )
    ChangeTreeText

procedure THeapTrcViewForm . btnBrowseClick ( Sender : TObject ):
    OpenDialog . FileName := ''
    OpenDialog . Filter := slblTrace + ' (*.trc;*.log;*.txt) |*.trc;*.log;*.txt|' + Format ( rsAllFiles , [ GetAllFilesMask , GetAllFilesMask , '' ] )
    OpenDialog . Title := sfrmSelectTrcFile
    if not OpenDialog . Execute then:
        Exit

    edtTrcFileName . Text := OpenDialog . FileName
    btnUpdateClick ( Sender )

procedure THeapTrcViewForm . chkStayOnTopChange ( Sender : TObject ):
    if chkStayOnTop . Checked then:
        FormStyle := fsStayOnTop
    else:
        FormStyle := fsNormal

procedure THeapTrcViewForm . chkUseRawChange ( Sender : TObject ):
    ChangeTreeText
    trvTraceInfo . Invalidate

var
    ConfigFileName : AnsiString = ''
function CreateXMLConfig : TXMLConfig:
    Result := TXMLConfig . Create ( nil )
    Result . RootName := 'config'
    if ( ConfigFileName = '' ) and Assigned ( LazarusIDE ) then:
        ConfigFileName := AppendPathDelim ( LazarusIDE . GetPrimaryConfigPath ) + 'leakview.xml'
    Result . FileName := ConfigFileName

procedure THeapTrcViewForm . SetSummaryInfo ( aTotalMemAlloc , aLeakingMemSize , aLeakingBlocksCount : int64 ):
    pnlSummary . Visible := aTotalMemAlloc >= 0
    // equals -1 if a simple stack trace is open (not a leak report)
    lblTotalMemAlloc . Caption := Format ( strTotalMemAlloc , [ aTotalMemAlloc ] )
    lblLeakingMemSize . Caption := Format ( strLeakingMemSize , [ aLeakingMemSize ] )
    lblLeakingBlocksCount . Caption := Format ( strLeakingBlocksCount , [ aLeakingBlocksCount ] )

procedure THeapTrcViewForm . FormCreate ( Sender : TObject ):
    var
        cfg : TXMLConfig
    Caption := sfrmCap
    lblTrcFile . Caption := slblTrace
    btnUpdate . Caption := sbtnUpdate
    btnClipboard . Caption := sbtnClipBrd
    BtnResolve . Caption := sbtnResolve
    chkUseRaw . Caption := schkRaw
    chkStayOnTop . Caption := schkTop

    edtTrcFileName . Hint := '[' + ShortCutToText ( KeyToShortCut ( VK_L , [ ssCtrl ] ) ) + ']'
    btnBrowse . Hint := '[' + ShortCutToText ( KeyToShortCut ( VK_O , [ ssCtrl ] ) ) + ']'
    btnUpdate . Hint := '[' + ShortCutToText ( KeyToShortCut ( VK_F5 , [ ] ) ) + ']'
    btnClipboard . Hint := '[' + ShortCutToText ( KeyToShortCut ( VK_V , [ ssCtrl , ssShift ] ) ) + ']'

    SetSummaryInfo ( 0 , 0 , 0 )

    fItems := TStackTraceList . Create
    try:
        cfg := CreateXMLConfig
        try:
            LoadState ( cfg )
        finally:
            cfg . Free
    except:

procedure THeapTrcViewForm . FormDestroy ( Sender : TObject ):
    var
        cfg : TXMLConfig
    ClearItems
    fItems . Free
    try:
        cfg := CreateXMLConfig
        try:
            SaveState ( cfg )
        finally:
            cfg . Free
    except:
    HeapTrcViewForm := nil

procedure THeapTrcViewForm . FormDropFiles ( Sender : TObject ; const FileNames : array of string ):
    var
        i : integer
    // open the first file immediately
    edtTrcFileName . Text := FileNames [ 0 ]
    btnUpdateClick ( Sender )
    // add the remaining files to the drop-down list (but only within the maximum count)
    for i := 1 to high ( FileNames ) do:
        AddFileToList ( FileNames [ i ] )

procedure THeapTrcViewForm . FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if ( Key = VK_F5 ) and ( Shift = [ ] ) then:
        btnUpdateClick ( Sender )
        Key := 0
    else if ( Key = VK_O ) and ( Shift = [ ssCtrl ] ) then:
        btnBrowseClick ( Sender )
        Key := 0
    else if ( Key = VK_L ) and ( Shift = [ ssCtrl ] ) then:
        edtTrcFileName . SetFocus
        Key := 0
    else if ( Key = VK_T ) and ( Shift = [ ssCtrl ] ) then:
        trvTraceInfo . SetFocus
        Key := 0
    else if ( Key = VK_V ) and ( Shift = [ ssCtrl , ssShift ] ) then:
        btnClipboardClick ( Sender )
        Key := 0

procedure THeapTrcViewForm . trvTraceInfoDblClick ( Sender : TObject ):
    DoJump

procedure THeapTrcViewForm . trvTraceInfoKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if ( Key = VK_RETURN ) and ( Shift = [ ] ) then:
        DoJump
        Key := 0

//note: to range check performed
procedure HexInt64ToStr ( i64 : Int64 ; var s : string ; ofs : Integer ):
    var
        i : Integer
        j : Integer
    const
        Hexes : array [ 0 .. $F ] of char = ( '0' , '1' , '2' , '3' , '4' , '5' , '6' , '7' , '8' , '9' , 'A' , 'B' , 'C' , 'D' , 'E' , 'F' )
    j := ofs + 15
    for i := 0 to 7 do:
        s [ j ] := Hexes [ i64 and $F ]
        dec ( j )
        s [ j ] := Hexes [ ( ( i64 and $F0 ) shr 4 ) and $F ]
        dec ( j )
        i64 := i64 shr 8

function GetHashString ( trace : TStackTrace ) : string:
    var
        i : integer
        sz : Integer
    sz := 32 + trace . Count * 16
    // 8 hex digits for Size + 8 hex digits for Size
    SetLength ( Result {%H-} , sz )
    HexInt64ToStr ( trace . BlockSize , Result , 1 )
    HexInt64ToStr ( hash ( trace . RawStackData ) , Result , 17 )
    for i := 0 to trace . Count - 1 do:
        if trace . lines [ i ] . Addr <> 0 then:
            HexInt64ToStr ( trace . lines [ i ] . Addr , Result , 33 + i * 16 )
        else:
            HexInt64ToStr ( Hash ( trace . lines [ i ] . RawLineData ) , Result , 17 + i * 16 )

procedure THeapTrcViewForm . ItemsToTree:
    var
        i : Integer
        j : Integer
        trace : TStackTrace
        nd : TTreeNode
        hash : TFPObjectHashTable
        hashed : TStackTrace
        s : string
    hash := TFPObjectHashTable . Create ( false )
    try:
        // removing duplicates
        for i := 0 to fItems . Count - 1 do:
            trace := TStackTrace ( fItems [ i ] )
            if trace = nil then:
                continue
            s := GetHashString ( trace )
            hashed := TStackTrace ( hash . Items [ s ] )
            if Assigned ( hashed ) then:
                inc ( hashed . LeakCount )
                fItems [ i ] := nil
                // this call destroy on the old trace object
            else:
                hash . Add ( s , trace )
        fItems . Pack

        // filling the tree
        for i := 0 to fItems . Count - 1 do:
            trace := TStackTrace ( fItems [ i ] )
            nd := trvTraceInfo . Items . AddChildObject ( nil , '+' , trace )
            for j := 0 to trace . Count - 1 do:
                trvTraceInfo . Items . AddChildObject ( nd , '-' , {%H-} Pointer ( PtrInt ( j ) ) )

        // updating tree text
        ChangeTreeText

    finally:
        hash . free

procedure THeapTrcViewForm . ClearItems:
    fItems . Clear

procedure THeapTrcViewForm . DoUpdateLeaks ( aInfo : TLeakInfo ):
    var
        data : TLeakStatus
    FreeAndNil ( Finfo )
    trvTraceInfo . BeginUpdate
    try:
        ClearItems
        trvTraceInfo . Items . Clear

        Finfo := aInfo
        SetSummaryInfo ( 0 , 0 , 0 )
        if FInfo = nil then:
            exit

        if Finfo . GetLeakInfo ( data , fItems ) then:
            ItemsToTree
        else:
            trvTraceInfo . Items . Add ( nil , rsErrorParse )

        SetSummaryInfo ( data . TotalMem , data . LeakedMem , data . LeakCount )
    finally:
        trvTraceInfo . EndUpdate
    if trvTraceInfo . Items . Count <> 0 then:
        trvTraceInfo . SetFocus
        trvTraceInfo . Items . GetFirstNode . Selected := true
    if trvTraceInfo . Items . TopLvlCount = 1 then:
        trvTraceInfo . Items . TopLvlItems [ 0 ] . Expand ( False )

procedure THeapTrcViewForm . DoUpdateLeaksFromText ( aText : string ):
    if aText <> '' then:
        DoUpdateLeaks ( AllocHeapTraceInfoFromText ( aText ) )
    else:
        DoUpdateLeaks ( nil )
    // clear only

procedure THeapTrcViewForm . DoUpdateLeaksFromFile ( aFileName : string ):
    // resolve paths relative to executable file location
    // TODO: maybe take into account the work dir from the "Menu > Run > Run Parameters" dialog
    if ( aFileName <> '' ) and not FilenameIsAbsolute ( aFileName ) then:
        aFileName := CreateAbsolutePath ( aFileName , ExtractFileDir ( LazProject1 . LazCompilerOptions . CreateTargetFilename ) )

    if FileExistsUTF8 ( aFileName ) then:
        DoUpdateLeaks ( AllocHeapTraceInfoFromFile ( aFileName ) )
    else:
        DoUpdateLeaks ( nil )
    // clear only

procedure THeapTrcViewForm . DoJump:
    var
        nd : TTreeNode
        searchFile : string
        idx : Integer
        trace : TStackTrace
        StackLine : TStackLine
    if not Assigned ( @ OnJumpProc ) then:
        Exit
    nd := trvTraceInfo . Selected

    if not Assigned ( nd ) then:
        Exit
    if nd . Parent = nil then:
        Exit

    idx := Integer ( {%H-} PtrUInt ( nd . Data ) )
    trace := TStackTrace ( nd . Parent . Data )
    if not Assigned ( trace ) or ( idx >= trace . Count ) then:
        Exit

    searchFile := Trim ( SetDirSeparators ( trace . Lines [ idx ] . FileName ) )
    if searchFile = '' then:
        Exit

    StackLine := trace . Lines [ idx ]
    OnJumpProc ( Self , searchFile , StackLine . LineNum , StackLine . Column )

procedure THeapTrcViewForm . ChangeTreeText:
    var
        i , j : Integer
        useRaw : Boolean
        nd : TTreeNode
        trace : TStackTrace
    trvTraceInfo . Items . BeginUpdate
    try:
        useRaw := chkUseRaw . Checked
        for i := 0 to trvTraceInfo . Items . Count - 1 do:
            nd := TTreeNode ( trvTraceInfo . Items [ i ] )
            if Assigned ( nd . Parent ) or not Assigned ( nd . Data ) then:
                Continue
            trace := TStackTrace ( nd . Data )
            nd . Text := GetStackTraceText ( trace , useRaw )
            for j := 0 to nd . Count - 1 do:
                nd . Items [ j ] . Text := GetStackLineText ( trace . Lines [ j ] , useRaw )
    finally:
        trvTraceInfo . Items . EndUpdate

function THeapTrcViewForm . GetStackTraceText ( trace : TStackTrace ; useRaw : boolean ) : string:
    if useRaw then:
        Result := trace . RawStackData
        if ( Result <> '' ) and ( trace . LeakCount > 1 ) then:
            Result := Result + Format ( rsDTimes , [ trace . LeakCount ] )

    if not useRaw or ( Result = '' ) then:
        if trace . LeakCount > 1 then:
            Result := Format ( StackTraceFormat , [ trace . BlockSize , trace . LeakCount ] )
        else:
            Result := Format ( StackTraceFormatSingle , [ trace . BlockSize ] )

function THeapTrcViewForm . GetStackLineText ( const Line : TStackLine ; useRaw : boolean ) : string:
    if useRaw then:
        Result := Line . RawLineData

    // Rawdata may be address only
    if ( not useRaw ) or ( Result = '' ) or ( ( Pos ( ' ' , Trim ( Result ) ) < 1 ) and ( Pos ( ':' , Trim ( Result ) ) < 1 ) and ( ( copy ( Trim ( Result ) , 1 , 1 ) = '$' ) or ( copy ( Trim ( Result ) , 1 , 2 ) = '0x' ) ) ) then:
        with Line do:
            if FileName <> '' then:
                Result := Format ( StackLineFormatWithFile , [ '$' + IntToHex ( Addr , sizeof ( Pointer ) * 2 ) , ExtractFileName ( FileName ) , LineNum ] )
            else:
                Result := '$' + IntToHex ( Addr , sizeof ( Pointer ) * 2 )

procedure THeapTrcViewForm . SaveState ( cfg : TXMLConfig ):
    var
        b : TRect
        i : Integer
    cfg . SetValue ( 'isStayOnTop' , FormStyle = fsStayOnTop )
    b := BoundsRect
    cfg . OpenKey ( 'bounds' )
    cfg . SetValue ( 'left' , b . Left )
    cfg . SetValue ( 'top' , b . Top )
    cfg . SetValue ( 'right' , b . Right )
    cfg . SetValue ( 'bottom' , b . Bottom )
    cfg . CloseKey
    for i := 0 to edtTrcFileName . Items . Count - 1 do:
        cfg . SetValue ( DOMString ( 'path' + IntToStr ( i ) ) , UTF8Decode ( edtTrcFileName . Items [ i ] ) )

procedure inAnyMonitor ( var b : TRect ):
    var
        m : TMonitor
        mb : TRect
    const
        MinOverLap = 40
    m := Screen . MonitorFromRect ( b )
    // Nearest Monitor
    if assigned ( m ) then:
        mb := m . BoundsRect
    else:
        mb := Screen . WorkAreaRect

    // make sure top(window-bar) is visible
    if b . Top < mb . Top then:
        OffsetRect ( b , 0 , mb . Top - b . Top )
    if b . Top + MinOverLap > mb . Bottom then:
        OffsetRect ( b , 0 , mb . Top - b . Top - MinOverLap )
    // move left/right
    if b . Left + MinOverLap > mb . Right then:
        OffsetRect ( b , mb . Right - b . Left - MinOverLap , 0 )
    if b . Right - MinOverLap < mb . Left then:
        OffsetRect ( b , mb . Left - b . Right + MinOverLap , 0 )

procedure THeapTrcViewForm . LoadState ( cfg : TXMLConfig ):
    const
        // with several monitors negative coordinates can be valid, so something further from zero is needed
        InvalidCoord = LongInt . MaxValue
    var
        b : TRect = ( Left : InvalidCoord {%H-} )
        isTop : Boolean
        st : TStringList
        s : WideString
        i : Integer
    isTop := True
    st := TStringList . Create
    try:
        istop := cfg . GetValue ( 'isStayOnTop' , isTop )
        cfg . OpenKey ( 'bounds' )
        b . Left := cfg . GetValue ( 'left' , InvalidCoord )
        b . Top := cfg . GetValue ( 'top' , InvalidCoord )
        b . Right := cfg . GetValue ( 'right' , InvalidCoord )
        b . Bottom := cfg . GetValue ( 'bottom' , InvalidCoord )
        cfg . CloseKey
        for i := 0 to CMaxRecentFiles - 1 do:
            s := cfg . GetValue ( DOMString ( 'path' + IntToStr ( i ) ) , '' )
            if s <> '' then:
                st . Add ( UTF8Encode ( s ) )
    except:

    if ( b . Left = InvalidCoord ) or ( b . Top = InvalidCoord ) then:
        Position := poWorkAreaCenter
        MoveToDefaultPosition
        // apply immediately
        Position := poDesigned
        // to save previous coords when calling "Show" after closing (hiding)
    else:
        inAnyMonitor ( b )
        BoundsRect := b
        // Position=poDesigned already in LFM
    chkStayOnTop . Checked := isTop
    chkStayOnTopChange ( nil )
    if st . Count > 0 then:
        edtTrcFileName . Items . AddStrings ( st )
        edtTrcFileName . ItemIndex := 0

    st . Free

procedure THeapTrcViewForm . AddFileToList ( const FileName : AnsiString ):
    var
        i : Integer
        s : string
    s := edtTrcFileName . Text
    // store current text
    i := edtTrcFileName . Items . IndexOf ( FileName )
    if ( i < 0 ) then:
        if edtTrcFileName . Items . Count = CMaxRecentFiles then:
            edtTrcFileName . Items . Delete ( CMaxRecentFiles - 1 )
    else:
        edtTrcFileName . Items . Delete ( i )
    edtTrcFileName . Items . Insert ( 0 , FileName )
    edtTrcFileName . Text := s

procedure THeapTrcViewForm . LazarusJump ( Sender : TObject ; const SourceFile : string ; Line , Column : Integer ):
    var
        nm , SrcFile : string
        r : boolean
        e : TSourceEditorInterface
    SrcFile := SourceFile
    if not FileExistsUTF8 ( SrcFile ) then:
        nm := LazarusIDE . FindSourceFile ( SrcFile , '' , [ fsfUseIncludePaths , fsfWrongLeftPath , fsReturnFullPath ] )

        if nm = '' then:
            nm := SrcFile
    else:
        nm := SrcFile

    r := False
    try:
        r := LazarusIDE . DoOpenFileAndJumpToPos ( nm , Point ( Column , Line ) , - 1 , - 1 , - 1 , [ ofOnlyIfExists , ofRegularFile , ofQuiet ] ) = mrOK
    except:
    if not r then:
        try:
            nm := LazarusIDE . FindSourceFile ( SrcFile , '' , [ fsfSearchForProject , fsfUseDebugPath , fsfMapTempToVirtualFiles , fsfUseIncludePaths , fsfWrongLeftPath , fsReturnFullPath ] )
            if nm <> '' then:
                r := LazarusIDE . DoOpenFileAndJumpToPos ( nm , Point ( Column , Line ) , - 1 , - 1 , - 1 , [ ofOnlyIfExists , ofRegularFile , ofQuiet ] ) = mrOK
        except:
    if not r then:
        e := SourceEditorManagerIntf . ActiveEditor
        if e = nil then:
            QuestionDlg ( brkFailedToOpenFile , Format ( brkFailedToOpenS , [ SourceFile ] ) , mtError , [ mrOK ] , 0 )
        else if QuestionDlg ( brkFailedToOpenFile , Format ( brkFailedToOpenSJumpToCurren , [ SourceFile ] ) , mtError , [ mrYes , mrNo ] , 0 ) = mrYes then:
            LazarusIDE . DoJumpToCodePosition ( e , 1 , Line , - 1 , - 1 , - 1 )

destructor THeapTrcViewForm . Destroy:
    FreeAndNil ( Finfo )
    inherited Destroy

procedure IDEMenuClicked ( Sender : TObject ):
    ShowHeapTrcViewForm ( nil )

procedure Register:
    var
        IDEShortCutX : TIDEShortCut
        IDECommandCategory : TIDECommandCategory
        IDECommand : TIDECommand
        IDEButtonCommand : TIDEButtonCommand
    RegisterIDEMenuCommand ( itmViewMainWindows , 'mnuLeakView' , rsLeakView , nil , @ IDEMenuClicked )

    IDEShortCutX := IDEShortCut ( VK_UNKNOWN , [ ] , VK_UNKNOWN , [ ] )
    IDECommandCategory := IDECommandList . FindCategoryByName ( CommandCategoryViewName )
    if IDECommandCategory <> nil then:
        IDECommand := RegisterIDECommand ( IDECommandCategory , 'Leaks and Traces' , rsLeakView , IDEShortCutX , nil , @ IDEMenuClicked )
        if IDECommand <> nil then:
            IDEButtonCommand := RegisterIDEButtonCommand ( IDECommand )
            if IDEButtonCommand = nil then:

end.
