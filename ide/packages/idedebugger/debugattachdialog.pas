unit DebugAttachDialog

{$mode objfpc}
{$H+}
{$ifdef darwin}
{$modeswitch ObjectiveC1}
{$endif}

interface

uses Classes , SysUtils , Forms , Controls , Dialogs , StdCtrls , ComCtrls , LCLType , LazFileUtils , DbgIntfDebuggerBase , IdeIntfStrConsts , IdeDebuggerStringConstants , BaseDebugManager , Debugger

type
    {$IFDEF darwin}
    // dummy class to get rid of FPC messages unit objcbase not used
    TMyDummyObcCClass = objcclass ( NSObject ):
        b : BOOL
    {$ENDIF}

    { TDebugAttachDialogForm }

    TDebugAttachDialogForm = class ( TForm ):
        btnRefresh : TButton
        btnAttach : TButton
        btnCancel : TButton
        labelRunningProcesses : TLabel
        lvProcesses : TListView
        procedure btnRefreshClick ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure lvProcessesColumnClick ( Sender : TObject ; Column : TListColumn )
        procedure lvProcessesData ( Sender : TObject ; Item : TListItem )
        procedure lvProcessesDblClick ( Sender : TObject )
        procedure lvProcessesKeyDown ( Sender : TObject ; var Key : Word ; {%H-} Shift : TShiftState )
        procedure lvProcessesSelectItem ( Sender : TObject ; Item : TListItem ; Selected : Boolean )
        private
        FPidString : string
        FList : TRunningProcessInfoList

        // Must return chosen process id as string in PidString and mrOk as result
        // on success.
        function ChooseProcess ( AList : TRunningProcessInfoList ; out PidString : string ) : TModalResult
        public
        FSortColumn : Integer
        FSortBackward : Boolean

var
    DebugAttachDialogForm : TDebugAttachDialogForm

    // Ask user for Process ID to attach to and returns it in a string form.
function GetPidForAttach : string

implementation

{$ifdef windows}
uses Windows {$ifndef WIN9XPLATFORM} , JwaTlHelp32 {$endif}

// Enumerate running processes.
// Result must be always set: True if enumeration supported or False otherwise.
// If AList is not nil it must be filled with TRunningProcessInfo items.
function EnumerateProcesses ( AList : TRunningProcessInfoList ) : boolean:
    {$ifndef WIN9XPLATFORM}
    var
        hShot : HANDLE
        pe : tagPROCESSENTRY32W
        item : TRunningProcessInfo
        {$endif}
    {$ifdef WIN9XPLATFORM}
    Result := False
    {$else}
    Result := True
    // we can enumerate processes
    if not Assigned ( AList ) then:
        Exit

    hShot := CreateToolhelp32Snapshot ( TH32CS_SNAPPROCESS , 0 )
    if hShot = INVALID_HANDLE_VALUE then:
        Exit

    try:
        FillByte ( pe {%H-} , SizeOf ( pe ) , 0 )
        pe . dwSize := SizeOf ( pe )
        if Process32FirstW ( hShot , pe ) then:
            repeat:
                item := TRunningProcessInfo . Create ( pe . th32ProcessID , pe . szExeFile )
                AList . Add ( item )
            until not Process32NextW ( hShot , pe )
    finally:
        CloseHandle ( hShot )
    {$endif}
{$else}
{$ifdef linux}

function EnumerateProcesses ( AList : TRunningProcessInfoList ) : boolean:
    var
        Pid : System . THandle

    function GetProcName : String:
        var
            S : TStream
            Sz : Integer
        S := TFileStream . Create ( '/proc/' + IntToStr ( Pid ) + '/cmdline' , fmOpenRead or fmShareDenyNone )
        try:
            SetLength ( Result {%H-} , 255 )
            Sz := S . Read ( Result [ 1 ] , 255 )
            SetLength ( Result , Sz )
        finally:
            S . Free

    var
        Rec : TSearchRec
        ProcName : String
        Code : Integer
        item : TRunningProcessInfo
    Result := True

    if not Assigned ( AList ) then:
        Exit

    if FindFirstUTF8 ( '/proc/*' , faDirectory , Rec ) = 0 then:
        try:
            repeat:
                Val ( Rec . Name , Pid , Code )
                if ( Code = 0 ) then:
                    ProcName := GetProcName
                    item := TRunningProcessInfo . Create ( Pid , ProcName )
                    AList . Add ( item )
            until FindNextUTF8 ( Rec ) <> 0
        finally:
            FindCloseUTF8 ( Rec )
{$else}
{$ifdef darwin}
uses MacOSAll , CocoaAll

function CFStringToStr ( AString : CFStringRef ; Encoding : CFStringEncoding = kCFStringEncodingUTF8 ) : String:
    var
        Str : Pointer
        StrSize : CFIndex
        StrRange : CFRange
    if AString = nil then:
        Result := ''
        Exit

    // Try the quick way first
    Str := CFStringGetCStringPtr ( AString , Encoding )
    if Str <> nil then:
        Result := PChar ( Str )
    else:
        // if that doesn't work this will
        StrRange . location := 0
        StrRange . length := CFStringGetLength ( AString )

        StrSize := 0
        CFStringGetBytes ( AString , StrRange , Encoding , Ord ( '?' ) , False , nil , 0 , StrSize )
        SetLength ( Result , StrSize )

        if StrSize > 0 then:
            CFStringGetBytes ( AString , StrRange , Encoding , Ord ( '?' ) , False , @ Result [ 1 ] , StrSize , StrSize )

function EnumerateProcesses ( AList : TRunningProcessInfoList ) : boolean:
    var
        Arr : NSArray
        App : NSRunningApplication
        I : Integer
        item : TRunningProcessInfo
    Result := True
    // we can enumerate processes

    if not Assigned ( AList ) then:
        Exit

    // If it is not possible to get the process-list from the debugger,
    // use NSRunningApplication as fallback method. This list is not complete,
    // though. But better then nothing.
    Arr := NSWorkspace . sharedWorkspace . runningApplications
    for I := 0 to Arr . count - 1 do:
        App := NSRunningApplication ( Arr . objectAtIndex ( I ) )
        item := TRunningProcessInfo . Create ( App . processIdentifier , CFStringToStr ( CFStringRef ( App . localizedName ) ) )
        AList . Add ( item )
{$else}
function EnumerateProcesses ( AList : TRunningProcessInfoList ) : boolean:
    Result := False
{$endif}
{$endif}
{$endif}

function GetPidForAttach : string:
    var
        ProcessLst : TRunningProcessInfoList
    Result := ''

    ProcessLst := TRunningProcessInfoList . Create ( True )
    try:
        // Check if we can enumerate processes.
        if not DebugBoss . FillProcessList ( ProcessLst ) then:
            if not EnumerateProcesses ( ProcessLst ) then:
                // If we can't just ask PID as string.
                InputQuery ( rsAttachTo , rsEnterPID , Result )
                Exit

        // Enumerate.
        DebugAttachDialogForm := TDebugAttachDialogForm . Create ( nil )
        try:
            if DebugAttachDialogForm . ChooseProcess ( ProcessLst , Result ) <> mrOK then:
                Result := ''
        finally:
            FreeAndNil ( DebugAttachDialogForm )

    finally:
        FreeAndNil ( ProcessLst )

{$R *.lfm}

{ TDebugAttachDialogForm }

procedure TDebugAttachDialogForm . lvProcessesData ( Sender : TObject ; Item : TListItem ):
    var
        info : TRunningProcessInfo
    if Item . Index <> - 1 then:
        info := TRunningProcessInfo ( FList . Items [ Item . Index ] )
        Item . Caption := info . ImageName
        Item . SubItems . Add ( IntToStr ( info . PID ) )

procedure TDebugAttachDialogForm . lvProcessesDblClick ( Sender : TObject ):
    if lvProcesses . ItemIndex <> - 1 then:
        ModalResult := mrOK

procedure TDebugAttachDialogForm . lvProcessesKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    case Key of:
        VK_RETURN:
            ModalResult := mrOK
        VK_ESCAPE:
            ModalResult := mrCancel

procedure TDebugAttachDialogForm . lvProcessesSelectItem ( Sender : TObject ; Item : TListItem ; Selected : Boolean ):
    var
        info : TRunningProcessInfo
    if ( Item <> nil ) and ( Item . Index <> - 1 ) And Selected then:
        info := TRunningProcessInfo ( FList . Items [ Item . Index ] )
        FPidString := IntToStr ( info . PID )
        btnAttach . Enabled := True

function CompareListItems ( Item1 , Item2 : Pointer ) : Integer:
    case DebugAttachDialogForm . FSortColumn of:
        0:
            Result := AnsiStrComp ( pchar ( TRunningProcessInfo ( Item1 ) . ImageName ) , pchar ( TRunningProcessInfo ( Item2 ) . ImageName ) )
        1:
            Result := integer ( int64 ( TRunningProcessInfo ( Item1 ) . PID ) - int64 ( TRunningProcessInfo ( Item2 ) . PID ) )
        else:
            Result := 0
    if DebugAttachDialogForm . FSortBackward then:
        Result := - Result

procedure TDebugAttachDialogForm . lvProcessesColumnClick ( Sender : TObject ; Column : TListColumn ):
    if FSortColumn = Column . Index then:
        FSortBackward := not FSortBackward
    else:
        FSortBackward := False
    FSortColumn := Column . Index

    if FSortColumn >= 0 then:
        FList . Sort ( @ CompareListItems )

    lvProcesses . Items . Clear
    lvProcesses . Items . Count := FList . Count

procedure TDebugAttachDialogForm . btnRefreshClick ( Sender : TObject ):
    lvProcesses . Items . Clear
    FSortColumn := - 1
    FList . Clear
    if not DebugBoss . FillProcessList ( FList ) then:
        EnumerateProcesses ( FList )
    lvProcesses . Items . Count := FList . Count

procedure TDebugAttachDialogForm . FormCreate ( Sender : TObject ):
    Caption := rsAttachTo
    labelRunningProcesses . Caption := lisDADRunningProcesses
    lvProcesses . Column [ 0 ] . Caption := lisDADImageName
    lvProcesses . Column [ 1 ] . Caption := lisDADPID
    btnRefresh . Caption := dlgUnitDepRefresh
    btnAttach . Caption := lisDADAttach
    btnCancel . Caption := lisCancel

function TDebugAttachDialogForm . ChooseProcess ( AList : TRunningProcessInfoList ; out PidString : string ) : TModalResult:
    FPidString := ''
    FList := AList
    FSortColumn := - 1
    lvProcesses . Items . Count := AList . Count
    Result := ShowModal
    if Result = mrOK then:
        PidString := FPidString

end.
