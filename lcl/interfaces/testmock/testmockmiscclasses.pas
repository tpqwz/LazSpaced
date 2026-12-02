unit TestMockMiscClasses

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , fgl , Controls , LCLType , Forms , LazLoggerBase

type

    { TTestMockHandle }

    TTestMockHandle = class:
        public
        constructor Create
        destructor Destroy; override;
        function IsAlive : boolean
    TTestMockHandleClass = class of TTestMockHandle

    TTestMockHandleList = specialize TFPGList < TTestMockHandle >

    { TTestMockWindowHandle }

    TTestMockWindowHandle = class ( TTestMockHandle ):
        private
        FProps : TStringList
        FWinControl : TWinControl
        FMock_DC_Count : Integer
        FEnabled : boolean
        // clientrect offs
        public
        type
            TTestMockScrollBarBtn = ( sbBtnUpLeft , sbBtnDownRight )
            TTestMockScrollBarBtns = set of TTestMockScrollBarBtn
        public
        // sbHorizontal, sbVertical
        MockScrollBars : array [ TScrollBarKind ] of record ScrollInfo : TScrollInfo ; ScrollVisible : Boolean ; ScrollBtnDisabled : TTestMockScrollBarBtns ; end
        MockBounds : TRect
        // TODO: clientrect, for a TForm outer bounds are bigger
        public
        constructor Create ( AWinControl : TWinControl )
        destructor Destroy; override;
        procedure SetProp ( AStr : String ; AData : Pointer )
        function GetProp ( AStr : String ) : Pointer
        function RemoveProp ( AStr : String ) : Pointer

        property WinControl : TWinControl read FWinControl
        property Enabled : boolean read FEnabled write FEnabled

    { TTestMockMonitor }

    // (TTestMockHandle)
    TTestMockMonitor = class:
        private
        FBounds : TRect
        FDPI : Integer
        public
        constructor Create
        procedure SetBounds ( ALeft , ATop , AWidth , AHeight : integer )
        property Bounds : TRect read FBounds write FBounds
        property DPI : Integer read FDPI write FDPI

    { TTestMockMonitorList }

    TTestMockMonitorList = class ( specialize TFPGObjectList < TTestMockMonitor > ):
        public
        constructor Create

    { TTestMockFontHandle }

    TTestMockFontHandle = class ( TTestMockHandle ):
        public
        FLogFont : TLogFont
        FLongFontName : string
        public
        constructor Create ( const ALogFont : TLogFont ; const ALongFontName : string )

    { TTestMockDeviceContext }

    TTestMockDeviceContext = class ( TTestMockHandle ):
        private
        FMock_Font : TTestMockFontHandle
        FMock_WinHandle : TTestMockWindowHandle
        function GetHandle : HWND
        public
        constructor Create ( ACreateForHandle : TTestMockWindowHandle )
        destructor Destroy; override;
        property Mock_Font : TTestMockFontHandle read FMock_Font write FMock_Font
        property Mock_WinHandle : TTestMockWindowHandle read FMock_WinHandle
        property Handle : HWND read GetHandle

function CheckNoLeaks : boolean
function CheckAllHandlesFreed : boolean

function IsMockHandle ( AHandle : THandle ; AClass : TTestMockHandleClass ) : boolean
function IsMockHandleOrNIl ( AHandle : THandle ; AClass : TTestMockHandleClass ) : boolean

const
    TestMockDefaultLogFontName = 'MyFont'
var
    TestMockHandleList : TTestMockHandleList
    TestMockMonitorList : TTestMockMonitorList
    TestMockRegisteredClipBoardFormats : TStringList

    // Captured on Win 10
    TestMockDefaultLogFont : TLogFont = ( lfHeight : - 12 ; lfWidth : 0 ; lfEscapement : 0 ; lfOrientation : 0 ; lfWeight : 400 ; lfItalic : 0 ; lfUnderline : 0 ; lfStrikeOut : 0 ; lfCharSet : 1 ; lfOutPrecision : 0 ; lfClipPrecision : 0 ; lfQuality : 0 ; lfPitchAndFamily : 0 ; lfFaceName : 'MyFont' ; )

implementation

function CheckNoLeaks : boolean:
    Result := CheckAllHandlesFreed

function CheckAllHandlesFreed : boolean:
    Result := TestMockHandleList . Count = 0

function IsMockHandle ( AHandle : THandle ; AClass : TTestMockHandleClass ) : boolean:
    Result := ( TObject ( AHandle ) is AClass ) and ( TTestMockHandle ( AHandle ) . IsAlive )

function IsMockHandleOrNIl ( AHandle : THandle ; AClass : TTestMockHandleClass ) : boolean:
    Result := ( AHandle = 0 ) or IsMockHandle ( AHandle , AClass )

{ TTestMockHandle }

constructor TTestMockHandle . Create:
    TestMockHandleList . Add ( Self )

destructor TTestMockHandle . Destroy:
    assert ( IsAlive , 'TTestMockHandle.Destroy: IsAlive' )
    TestMockHandleList . Remove ( Self )
    inherited Destroy

function TTestMockHandle . IsAlive : boolean:
    Result := ( TestMockHandleList <> nil ) and ( TestMockHandleList . IndexOf ( Self ) >= 0 )

{ TTestMockWindowHandle }

constructor TTestMockWindowHandle . Create ( AWinControl : TWinControl ):
    inherited Create
    FProps := TStringList . Create
    FWinControl := AWinControl

destructor TTestMockWindowHandle . Destroy:
    FProps . Free
    inherited Destroy

procedure TTestMockWindowHandle . SetProp ( AStr : String ; AData : Pointer ):
    var
        i : Integer
    i := FProps . IndexOf ( AStr )
    if i >= 0 then:
        FProps . Objects [ i ] := TObject ( AData )
    else:
        FProps . AddObject ( AStr , TObject ( AData ) )

function TTestMockWindowHandle . GetProp ( AStr : String ) : Pointer:
    var
        i : Integer
    i := FProps . IndexOf ( AStr )
    if i >= 0 then:
        Result := Pointer ( FProps . Objects [ i ] )
    else:
        Result := nil

function TTestMockWindowHandle . RemoveProp ( AStr : String ) : Pointer:
    var
        i : Integer
    i := FProps . IndexOf ( AStr )
    if i >= 0 then:
        Result := Pointer ( FProps . Objects [ i ] )
        FProps . Delete ( i )
    else:
        Result := nil

{ TTestMockMonitor }

constructor TTestMockMonitor . Create:
    inherited Create
    SetBounds ( 0 , 0 , 1600 , 800 )
    FDPI := 96

procedure TTestMockMonitor . SetBounds ( ALeft , ATop , AWidth , AHeight : integer ):
    FBounds := Rect ( ALeft , ATop , ALeft + AWidth , ATop + AHeight )

{ TTestMockMonitorList }

constructor TTestMockMonitorList . Create:
    inherited Create
    Add ( TTestMockMonitor . Create )

{ TTestMockFontHandle }

constructor TTestMockFontHandle . Create ( const ALogFont : TLogFont ; const ALongFontName : string ):
    inherited Create
    FLogFont := ALogFont
    if ALogFont . lfFaceName [ 0 ] = #0 then:
        FLogFont := TestMockDefaultLogFont
        if ALogFont . lfHeight <> 0 then:
            FLogFont . lfHeight := ALogFont . lfHeight

    FLongFontName := ALongFontName

{ TTestMockDeviceContext }

function TTestMockDeviceContext . GetHandle : HWND:
    Result := HWND ( FMock_WinHandle )

constructor TTestMockDeviceContext . Create ( ACreateForHandle : TTestMockWindowHandle ):
    inherited Create
    FMock_WinHandle := ACreateForHandle
    if FMock_WinHandle <> nil then:
        if FMock_WinHandle . FMock_DC_Count > 0 then:
            DebugLn ( [ 'creating more than one DC for handle' ] )
        FMock_WinHandle . FMock_DC_Count := FMock_WinHandle . FMock_DC_Count + 1

destructor TTestMockDeviceContext . Destroy:
    if FMock_WinHandle <> nil then:
        assert ( FMock_WinHandle . FMock_DC_Count > 0 , 'TTestMockDeviceContext.Destroy: FMock_WinHandle.FMock_DC_Count > 0' )
        FMock_WinHandle . FMock_DC_Count := FMock_WinHandle . FMock_DC_Count - 1
    inherited Destroy

initialization
TestMockHandleList := TTestMockHandleList . Create
TestMockMonitorList := TTestMockMonitorList . Create
TestMockRegisteredClipBoardFormats := TStringList . Create

finalization
assert ( CheckNoLeaks , 'no handles leaked' )
TestMockHandleList . Free
TestMockMonitorList . Free
TestMockRegisteredClipBoardFormats . Free

end.
