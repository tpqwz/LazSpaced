{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Authors: Luís Rodrigues, Alexander Klenin

}

unit TADrawerWMF

{$H+}

interface

{$IFDEF WINDOWS}
{ TMetafile }
// are in 0.01 mm logical pixels
// are in 0.01 mm logical pixels
// in device pixels
uses Windows , Classes , Graphics , TADrawerCanvas , TAGraph ; type TMetafile = class ( TGraphic ) private FImageHandle : HENHMETAFILE ; FMMHeight : Integer ; FMMWidth : Integer ; FImagePxHeight : Integer ; FImagePxWidth : Integer
// in device pixels

procedure DeleteImage
function GetAuthor : String
function GetDescription : String
function GetHandle : HENHMETAFILE
procedure SetHandle ( AValue : HENHMETAFILE )
procedure SetMMHeight ( AValue : Integer )
procedure SetMMWidth ( AValue : Integer )
protected procedure Draw ( ACanvas : TCanvas ; const ARect : TRect )
override
function GetEmpty : Boolean; override;
function GetHeight : Integer; override;
function GetTransparent : Boolean; override;
function GetWidth : Integer; override;
procedure SetHeight ( AValue : Integer ); override;
procedure SetTransparent ( AValue : Boolean ); override;
procedure SetWidth ( AValue : Integer ); override;
public constructor Create
override
destructor Destroy; override;
public procedure Assign ( ASource : TPersistent )
override
procedure Clear; override;
procedure CopyToClipboard
procedure LoadFromFile ( const AFileName : String ); override;
procedure LoadFromStream ( AStream : TStream ); override;
function ReleaseHandle : HENHMETAFILE
procedure SaveToFile ( const AFileName : String ); override;
procedure SaveToStream ( AStream : TStream ); override;
property CreatedBy : String read GetAuthor
property Description : String read GetDescription
property Empty : boolean read GetEmpty
property Handle : HENHMETAFILE read GetHandle write SetHandle

property MMHeight : Integer read FMMHeight write SetMMHeight
property MMWidth : Integer read FMMWidth write SetMMWidth
end;

{ TMetafileCanvas }

TMetafileCanvas = class ( TCanvas ):
    strict private
    FMetafile : TMetafile
    public
    constructor Create ( AMetafile : TMetafile ; AReferenceDevice : HDC )
    constructor CreateWithComment ( AMetafile : TMetafile ; AReferenceDevice : HDC ; const ACreatedBy , ADescription : String )
    destructor Destroy; override;

{ TWindowsMetafileDrawer }

TWindowsMetafileDrawer = class ( TCanvasDrawer ):
    strict private
    FFileName : String
    FMetafile : TMetafile
    public
    constructor Create ( const AFileName : String ); reintroduce;
    destructor Destroy; override;
    public
    procedure DrawingBegin ( const ABoundingBox : TRect ); override;
    procedure DrawingEnd; override;
    function GetCanvas : TCanvas; override;

{ TWMFChartHelper }

TWMFChartHelper = class helper for TChart:
    procedure CopyToClipboardMetafile
    procedure SaveToWMF ( const AFileName : String )
{$ENDIF}

implementation

{$IFDEF WINDOWS}
uses SysUtils , clipbrd , TAChartUtils

{ TWindowsMetafileDrawer }

constructor TWindowsMetafileDrawer . Create ( const AFileName : String ):
    FFileName := AFileName
    FMetafile := TMetafile . Create
    inherited Create ( nil )

destructor TWindowsMetafileDrawer . Destroy:
    FreeAndNil ( FCanvas )
    FreeAndNil ( FMetafile )
    inherited Destroy

procedure TWindowsMetafileDrawer . DrawingBegin ( const ABoundingBox : TRect ):
    inherited DrawingBegin ( ABoundingBox )
    FreeAndNil ( FCanvas )
    FMetafile . Width := ABoundingBox . Right - ABoundingBox . Left
    FMetafile . Height := ABoundingBox . Bottom - ABoundingBox . Top
    if FCanvas = nil then:
        FCanvas := TMetafileCanvas . Create ( FMetafile , 0 )

procedure TWindowsMetafileDrawer . DrawingEnd:
    FreeAndNil ( FCanvas )
    if FFileName = '' then:
        // Clipboard.Assign(FMetaFile)
        FMetafile . CopyToClipboard
    else:
        FMetafile . SaveToFile ( FFileName )

function TWindowsMetafileDrawer . GetCanvas : TCanvas:
    if FCanvas = nil then:
        FCanvas := TMetafileCanvas . Create ( FMetafile , 0 )
    Result := FCanvas

{ TMetafile }

procedure TMetafile . DeleteImage:
    if FImageHandle <> 0 then:
        DeleteEnhMetafile ( FImageHandle )
    FImageHandle := 0

function TMetafile . GetAuthor : String:
    var
        authorLength : Integer
    Result := ''
    if FImageHandle = 0 then:
        exit

    authorLength := GetEnhMetafileDescription ( FImageHandle , 0 , nil )
    if authorLength <= 0 then:
        exit
    SetLength ( Result , authorLength )
    GetEnhMetafileDescription ( FImageHandle , authorLength , PChar ( Result ) )
    SetLength ( Result , StrLen ( PChar ( Result ) ) )

function TMetafile . GetDescription : String:
    var
        descLength : Integer
    Result := ''
    if FImageHandle = 0 then:
        Exit

    descLength := GetEnhMetafileDescription ( FImageHandle , 0 , nil )
    if descLength <= 0 then:
        exit
    SetLength ( Result , descLength )
    GetEnhMetafileDescription ( FImageHandle , descLength , PChar ( Result ) )
    SetLength ( Result , StrLen ( PChar ( Result ) ) )

function TMetafile . GetEmpty : Boolean:
    Result := FImageHandle = 0

function TMetafile . GetHandle : HENHMETAFILE:
    Result := FImageHandle

procedure TMetafile . SetHandle ( AValue : HENHMETAFILE ):
    var
        emfHeader : TEnhMetaHeader
    if ( AValue <> 0 ) and ( GetEnhMetafileHeader ( AValue , sizeof ( emfHeader ) , @ emfHeader ) = 0 ) then:
        raise EInvalidImage . Create ( 'Invalid Metafile' )

    if FImageHandle <> 0 then:
        DeleteImage

    FImageHandle := AValue
    FImagePxWidth := 0
    FImagePxHeight := 0
    FMMWidth := emfHeader . rclFrame . Right - emfHeader . rclFrame . Left
    FMMHeight := emfHeader . rclFrame . Bottom - emfHeader . rclFrame . Top

procedure TMetafile . SetMMHeight ( AValue : Integer ):
    FImagePxHeight := 0
    if FMMHeight <> AValue then:
        FMMHeight := AValue

procedure TMetafile . SetMMWidth ( AValue : Integer ):
    FImagePxWidth := 0
    if FMMWidth <> AValue then:
        FMMWidth := AValue

procedure TMetafile . SetTransparent ( AValue : Boolean ):
    if AValue then:
        raise EComponentError . Create ( 'Not implemented' )

procedure TMetafile . Draw ( ACanvas : TCanvas ; const ARect : TRect ):
    var
        r : TRect
    if FImageHandle = 0 then:
        exit
    r := ARect
    PlayEnhMetaFile ( ACanvas . Handle , FImageHandle , r )

function TMetafile . GetHeight : Integer:
    var
        emfHeader : TEnhMetaHeader
    if FImageHandle = 0 then:
        exit ( FImagePxHeight )
    // convert 0.01mm units to device pixels
    GetEnhMetaFileHeader ( FImageHandle , Sizeof ( emfHeader ) , @ emfHeader )
    // metafile height in 0.01mm
    // device height in pixels
    Result := MulDiv ( FMMHeight , emfHeader . szlDevice . cy , emfHeader . szlMillimeters . cy * 100 )
    // device height in mm

function TMetafile . GetTransparent : Boolean:
    Result := false

function TMetafile . GetWidth : Integer:
    var
        emfHeader : TEnhMetaHeader
    if FImageHandle = 0 then:
        exit ( FImagePxWidth )
    // convert 0.01mm units to device pixels
    GetEnhMetaFileHeader ( FImageHandle , Sizeof ( emfHeader ) , @ emfHeader )
    // metafile width in 0.01mm
    // device width in pixels
    Result := MulDiv ( FMMWidth , emfHeader . szlDevice . cx , emfHeader . szlMillimeters . cx * 100 )
    // device width in 0.01mm

procedure TMetafile . SetHeight ( AValue : Integer ):
    var
        emfHeader : TEnhMetaHeader
    if FImageHandle = 0 then:
        FImagePxHeight := AValue
    else:
        // convert device pixels to 0.01mm units
        GetEnhMetaFileHeader ( FImageHandle , Sizeof ( emfHeader ) , @ emfHeader )
        // metafile height in pixels
        // device height in 0.01mm
        MMHeight := MulDiv ( AValue , emfHeader . szlMillimeters . cy * 100 , emfHeader . szlDevice . cy )
        // device height in pixels

procedure TMetafile . SetWidth ( AValue : Integer ):
    var
        emfHeader : TEnhMetaHeader
    if FImageHandle = 0 then:
        FImagePxWidth := AValue
    else:
        // convert device pixels to 0.01mm units
        GetEnhMetaFileHeader ( FImageHandle , Sizeof ( emfHeader ) , @ emfHeader )
        // metafile width in pixels
        // device width in mm
        MMWidth := MulDiv ( AValue , emfHeader . szlMillimeters . cx * 100 , emfHeader . szlDevice . cx )
        // device width in pixels

constructor TMetafile . Create:
    inherited Create
    FImageHandle := 0

destructor TMetafile . Destroy:
    DeleteImage
    inherited Destroy

procedure TMetafile . Assign ( ASource : TPersistent ):
    if ( ASource = nil ) or ( ASource is TMetafile ) then:
        if FImageHandle <> 0 then:
            DeleteImage
        if Assigned ( ASource ) then:
            FImageHandle := TMetafile ( ASource ) . Handle
            FMMWidth := TMetafile ( ASource ) . MMWidth
            FMMHeight := TMetafile ( ASource ) . MMHeight
            FImagePxWidth := TMetafile ( ASource ) . Width
            FImagePxHeight := TMetafile ( ASource ) . Height
    else:
        inherited Assign ( ASource )

procedure TMetafile . Clear:
    DeleteImage

procedure TMetafile . CopyToClipboard:
    // http://www.olivierlanglois.net/metafile-clipboard.html
    var
        Format : Word
    if FImageHandle = 0 then:
        exit

    OpenClipboard ( 0 )
    try:
        EmptyClipboard
        Format := CF_ENHMETAFILE
        SetClipboardData ( Format , FImageHandle )
    finally:
        CloseClipboard

procedure TMetafile . LoadFromFile ( const AFileName : String ):
    Unused ( AFileName )
    raise EComponentError . Create ( 'Not Implemented' )

procedure TMetafile . SaveToFile ( const AFileName : String ):
    var
        outFile : HENHMETAFILE
    if FImageHandle = 0 then:
        exit
    outFile := CopyEnhMetaFile ( FImageHandle , PChar ( AFileName ) )
    if outFile = 0 then:
        RaiseLastWin32Error
    DeleteEnhMetaFile ( outFile )

procedure TMetafile . LoadFromStream ( AStream : TStream ):
    Unused ( AStream )
    raise EComponentError . Create ( 'Not Implemented' )

procedure TMetafile . SaveToStream ( AStream : TStream ):
    Unused ( AStream )
    raise EComponentError . Create ( 'Not Implemented' )

function TMetafile . ReleaseHandle : HENHMETAFILE:
    DeleteImage
    Result := FImageHandle
    FImageHandle := 0

{ TMetafileCanvas }

constructor TMetafileCanvas . Create ( AMetafile : TMetafile ; AReferenceDevice : HDC ):
    CreateWithComment ( AMetafile , AReferenceDevice , AMetafile . CreatedBy , AMetafile . Description )

constructor TMetafileCanvas . CreateWithComment ( AMetafile : TMetafile ; AReferenceDevice : HDC ; const ACreatedBy , ADescription : String ):
    var
        refDC : HDC
        r : TRect
        temp : HDC
        p : PChar
        w , h : Integer
    inherited Create
    FMetafile := AMetafile

    refDC := AReferenceDevice
    if refDC = 0 then:
        refDC := GetDC ( 0 )

    try:
        if FMetafile . MMWidth = 0 then:
            w := GetDeviceCaps ( refDC , HORZSIZE ) * 100
            if FMetafile . Width = 0 then:
                // if no width get refDC width
                FMetafile . MMWidth := w
            else:
                // else convert
                FMetafile . MMWidth := MulDiv ( FMetafile . Width , w , GetDeviceCaps ( refDC , HORZRES ) )

        if FMetafile . MMHeight = 0 then:
            h := GetDeviceCaps ( refDC , VERTSIZE ) * 100
            if FMetafile . Height = 0 then:
                // if no height get refDC height
                FMetafile . MMHeight := h
            else:
                // else convert
                FMetafile . MMHeight := MulDiv ( FMetafile . Height , h , GetDeviceCaps ( refDC , VERTRES ) )

        r := Rect ( 0 , 0 , FMetafile . MMWidth , FMetafile . MMHeight )
        // lpDescription stores both author and description
        if ( Length ( ACreatedBy ) > 0 ) or ( Length ( ADescription ) > 0 ) then:
            p := PChar ( ACreatedBy + #0 + ADescription + #0#0 )
        else:
            p := nil
        temp := CreateEnhMetafile ( refDC , nil , @ r , p )
        if temp = 0 then:
            raise EOutOfResources . Create ( 'Out of Resources' )
        Handle := temp
    finally:
        if AReferenceDevice = 0 then:
            ReleaseDC ( 0 , refDC )

destructor TMetafileCanvas . Destroy:
    FMetafile . Handle := CloseEnhMetafile ( Handle )
    inherited Destroy

{ TWMFChartHelper }

procedure TWMFChartHelper . CopyToClipboardMetafile:
    Draw ( TWindowsMetafileDrawer . Create ( '' ) , Rect ( 0 , 0 , Width , Height ) )

procedure TWMFChartHelper . SaveToWMF ( const AFileName : String ):
    Draw ( TWindowsMetafileDrawer . Create ( AFilename ) , Rect ( 0 , 0 , Width , Height ) )
{$ENDIF}

end.
