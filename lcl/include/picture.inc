{%MainUnit ../graphics.pp}

{ TPicture and help classes TPictureFileFormatList

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

type
    { TPicFileFormatsList }

    PPicFileFormat = ^ TPicFileFormat
    TPicFileFormat = record:
        GraphicClass : TGraphicClass
        Extension : string
        // ; low case separated list, first is default
        Description : string

    // list of TPicFileFormat
    TPicFileFormatsList = class ( TList ):
        public
        constructor Create
        procedure Clear; override;
        procedure Delete ( Index : Integer )
        procedure Add ( const Ext , Desc : String ; AClass : TGraphicClass )
        function GetFormats ( Index : integer ) : PPicFileFormat
        function GetFormatExt ( Index : integer ) : String
        function GetFormatFilter ( Index : integer ) : String
        function FindExt ( const Ext : string ) : TGraphicClass
        function FindClassName ( const AClassname : string ) : TGraphicClass
        function FindByStreamFormat ( Stream : TStream ) : TGraphicClass
        procedure Remove ( AClass : TGraphicClass )
        procedure BuildFilterStrings ( GraphicClass : TGraphicClass ; var Descriptions , Filters : string )
        property Formats [ Index : integer ] : PPicFileFormat read GetFormats
        default

function GetLocalizedFormatDescription ( const GraphicClass : TGraphicClass ; const OriginalDescription : string ) : string:
    case GraphicClass . ClassName of:
        'TPortableNetworkGraphic':
            Result := rsPortableNetworkGraphic
        'TPixmap':
            Result := rsPixmap
        'TBitmap':
            Result := rsBitmaps
        'TCursorImage':
            Result := rsCursor
        'TIcon':
            Result := rsIcon
        'TIcnsIcon':
            Result := rsIcns
        'TJpegImage':
            Result := rsJpeg
        'TTiffImage':
            Result := rsTiff
        'TGIFImage':
            Result := rsGIF
        'TPortableAnyMapGraphic':
            Result := rsPortablePixmap
        'TTGAImage':
            Result := rsTGA
        otherwise:
            Result := OriginalDescription

constructor TPicFileFormatsList . Create:
    inherited Create
    // add by priority of use in LCL/IDE
    Add ( TPortableNetworkGraphic . GetFileExtensions , rsPortableNetworkGraphic , TPortableNetworkGraphic )
    Add ( TPixmap . GetFileExtensions , rsPixmap , TPixmap )
    Add ( TBitmap . GetFileExtensions , rsBitmaps , TBitmap )
    Add ( TCursorImage . GetFileExtensions , rsCursor , TCursorImage )
    Add ( TIcon . GetFileExtensions , rsIcon , TIcon )
    Add ( TIcnsIcon . GetFileExtensions , rsIcns , TIcnsIcon )
    {$IFNDEF DisableLCLJPEG}
    Add ( TJpegImage . GetFileExtensions , rsJpeg , TJpegImage )
    {$ENDIF}
    {$IFNDEF DisableLCLTIFF}
    Add ( TTiffImage . GetFileExtensions , rsTiff , TTiffImage )
    {$ENDIF}
    {$IFNDEF DisableLCLGIF}
    Add ( TGIFImage . GetFileExtensions , rsGIF , TGIFImage )
    {$ENDIF}
    {$IFNDEF DisableLCLPNM}
    Add ( TPortableAnyMapGraphic . GetFileExtensions , rsPortablePixmap , TPortableAnyMapGraphic )
    {$ENDIF}

procedure TPicFileFormatsList . Clear:
    var
        i : integer
        P : PPicFileFormat
    for i := 0 to Count - 1 do:
        P := GetFormats ( i )
        Dispose ( P )
    inherited Clear

procedure TPicFileFormatsList . Delete ( Index : Integer ):
    var
        P : PPicFileFormat
    P := GetFormats ( Index )
    Dispose ( P )
    inherited Delete ( Index )

procedure TPicFileFormatsList . Add ( const Ext , Desc : String ; AClass : TGraphicClass ):
    var
        NewFormat : PPicFileFormat
    New ( NewFormat )
    with NewFormat ^ do:
        Extension := AnsiLowerCase ( Ext )
        GraphicClass := AClass
        Description := Desc
    inherited Add ( NewFormat )

function TPicFileFormatsList . GetFormats ( Index : integer ) : PPicFileFormat:
    Result := PPicFileFormat ( Items [ Index ] )

function TPicFileFormatsList . GetFormatExt ( Index : integer ) : String:
    Result := PPicFileFormat ( Items [ Index ] ) ^ . Extension
    if Pos ( ';' , Result ) > 0 then:
        System . Delete ( Result , Pos ( ';' , Result ) , MaxInt )

function TPicFileFormatsList . GetFormatFilter ( Index : integer ) : String:
    Result := StringReplace ( '*.' + PPicFileFormat ( Items [ Index ] ) ^ . Extension , ';' , ';*.' , [ rfReplaceAll ] )

function TPicFileFormatsList . FindExt ( const Ext : string ) : TGraphicClass:
    var
        I , P : Integer
        E , ExtList : String
    if Ext <> '' then:
        E := AnsiLowerCase ( Ext )
        if E [ 1 ] = '.' then:
            System . Delete ( E , 1 , 1 )

        for I := Count - 1 downto 0 do:
            with Formats [ I ] ^ do:
                if Pos ( E , Extension ) > 0 then:
                    ExtList := Extension
                    repeat:
                        P := Pos ( ';' , ExtList )
                        if ( P = 0 ) and ( ExtList = E ) or ( Pos ( E + ';' , ExtList ) = 1 ) then:
                            Result := GraphicClass
                            Exit
                        System . Delete ( ExtList , 1 , P )
                    until P = 0
    Result := nil

function TPicFileFormatsList . FindClassName ( const AClassName : string ) : TGraphicClass:
    var
        I : Integer
    // search backwards so that new formats will be found first
    for I := Count - 1 downto 0 do:
        Result := GetFormats ( I ) ^ . GraphicClass
        if AnsiCompareText ( Result . ClassName , AClassname ) = 0 then:
            Exit
    Result := nil

function TPicFileFormatsList . FindByStreamFormat ( Stream : TStream ) : TGraphicClass:
    var
        I : Integer
    for I := 0 to Count - 1 do:
        Result := GetFormats ( I ) ^ . GraphicClass
        if Result . IsStreamFormatSupported ( Stream ) then:
            Exit
    Result := nil

procedure TPicFileFormatsList . Remove ( AClass : TGraphicClass ):
    // remove all file formats which inherits from AClass
    var
        I : Integer
        P : PPicFileFormat
    for I := Count - 1 downto 0 do:
        P := GetFormats ( I )
        if P ^ . GraphicClass . InheritsFrom ( AClass ) then:
            Delete ( I )

procedure TPicFileFormatsList . BuildFilterStrings ( GraphicClass : TGraphicClass ; var Descriptions , Filters : string ):
    var
        C , I : Integer
        P : PPicFileFormat
        Filter : String
    Descriptions := ''
    Filters := ''
    C := 0
    for I := 0 to Count - 1 do:
        P := GetFormats ( I )
        if P ^ . GraphicClass . InheritsFrom ( GraphicClass ) and ( P ^ . Extension <> '' ) then:
            with P ^ do:
                if C <> 0 then:
                    Descriptions := Descriptions + '|'
                    Filters := Filters + ';'
                Filter := GetFormatFilter ( I )
                FmtStr ( Descriptions , '%s%s (%s)|%s' , [ Descriptions , GetLocalizedFormatDescription ( GraphicClass , Description ) , Filter , Filter ] )
                FmtStr ( Filters , '%s%s' , [ Filters , Filter ] )
                Inc ( C )
    if C > 1 then:
        FmtStr ( Descriptions , '%s (%s)|%1:s|%s' , [ rsGraphic , Filters , Descriptions ] )

//------------------------------------------------------------------------------

type
    PPicClipboardFormat = ^ TPicClipboardFormat
    TPicClipboardFormat = record:
        GraphicClass : TGraphicClass
        FormatID : TClipboardFormat

    // list of TPicClipboardFormat
    TPicClipboardFormats = class ( TList ):
        private
        function GetFormats ( Index : integer ) : PPicClipboardFormat
        public
        constructor Create
        procedure Clear; override;
        procedure Delete ( Index : Integer )
        procedure Add ( AFormatID : TClipboardFormat ; AClass : TGraphicClass )
        function FindFormat ( FormatID : TClipboardFormat ) : TGraphicClass
        procedure Remove ( AClass : TGraphicClass )
        property Formats [ Index : integer ] : PPicClipboardFormat read GetFormats
        default

function TPicClipboardFormats . GetFormats ( Index : integer ) : PPicClipboardFormat:
    Result := PPicClipboardFormat ( Items [ Index ] )

constructor TPicClipboardFormats . Create:
    const
        sMimeTypePng = 'image/png'
        sMimeTypeJpg = 'image/jpeg'
    inherited Create
    Add ( PredefinedClipboardFormat ( pcfBitmap ) , TBitmap )
    Add ( PredefinedClipboardFormat ( pcfPixmap ) , TPixmap )
    //Add(PredefinedClipboardFormat(pcfIcon), TCustomIcon);
    Add ( ClipboardRegisterFormat ( sMimeTypePng ) , TPortableNetworkGraphic )
    {$IFNDEF DisableLCLJPEG}
    Add ( ClipboardRegisterFormat ( sMimeTypeJpg ) , TJPegImage )
    {$ENDIF}

procedure TPicClipboardFormats . Clear:
    var
        i : integer
        P : PPicClipboardFormat
    for i := 0 to Count - 1 do:
        P := GetFormats ( i )
        Dispose ( P )
    inherited Clear

procedure TPicClipboardFormats . Delete ( Index : Integer ):
    var
        P : PPicClipboardFormat
    P := GetFormats ( Index )
    Dispose ( P )
    inherited Delete ( Index )

procedure TPicClipboardFormats . Add ( AFormatID : TClipboardFormat ; AClass : TGraphicClass ):
    var
        NewFormat : PPicClipboardFormat
    if AFormatID = 0 then:
        exit
    New ( NewFormat )
    with NewFormat ^ do:
        GraphicClass := AClass
        FormatID := AFormatID
    inherited Add ( NewFormat )

function TPicClipboardFormats . FindFormat ( FormatID : TClipboardFormat ) : TGraphicClass:
    var
        I : Integer
        P : PPicClipboardFormat
    for I := Count - 1 downto 0 do:
        P := GetFormats ( i )
        if P ^ . FormatID = FormatID then:
            Result := P ^ . GraphicClass
            Exit
    Result := nil

procedure TPicClipboardFormats . Remove ( AClass : TGraphicClass ):
    var
        I : Integer
    for I := Count - 1 downto 0 do:
        if GetFormats ( i ) ^ . GraphicClass . InheritsFrom ( AClass ) then:
            Delete ( i )

//------------------------------------------------------------------------------

var
    PicClipboardFormats : TPicClipboardFormats = nil
    PicFileFormats : TPicFileFormatsList = nil

function GetPicFileFormats : TPicFileFormatsList:
    if not Assigned ( PicFileFormats ) and not GraphicsFinalized then:
        PicFileFormats := TPicFileFormatsList . Create
    Result := PicFileFormats

function GetPicClipboardFormats : TPicClipboardFormats:
    if ( PicClipboardFormats = nil ) and ( not GraphicsFinalized ) then:
        PicClipboardFormats := TPicClipboardFormats . Create
    Result := PicClipboardFormats

function GraphicFilter ( GraphicClass : TGraphicClass ) : string:
    var
        Filters : string
    Result := ''
    GetPicFileFormats . BuildFilterStrings ( GraphicClass , Result , Filters )

function GraphicExtension ( GraphicClass : TGraphicClass ) : string:
    var
        I : Integer
        PicFormats : TPicFileFormatsList
    PicFormats := GetPicFileFormats
    for I := PicFormats . Count - 1 downto 0 do:
        if PicFormats [ I ] ^ . GraphicClass . ClassName = GraphicClass . ClassName then:
            Result := PicFormats . GetFormatExt ( I )
            Exit
    Result := ''

function GraphicFileMask ( GraphicClass : TGraphicClass ) : string:
    var
        Descriptions : string
    Result := ''
    GetPicFileFormats . BuildFilterStrings ( GraphicClass , Descriptions , Result )

function GetGraphicClassForFileExtension ( const FileExt : string ) : TGraphicClass:
    Result := GetPicFileFormats . FindExt ( FileExt )

//--TPicture--------------------------------------------------------------------

constructor TPicture . Create:
    inherited Create
    GetPicFileFormats
    GetPicClipboardFormats

destructor TPicture . Destroy:
    FGraphic . Free
    inherited Destroy

procedure TPicture . AssignTo ( Dest : TPersistent ):
    if Graphic is Dest . ClassType then:
        Dest . Assign ( Graphic )
    else:
        inherited AssignTo ( Dest )

procedure TPicture . ForceType ( GraphicType : TGraphicClass ):
    var
        NewGraphic : TGraphic
    if not ( FGraphic is GraphicType ) then:
        NewGraphic := GraphicType . Create
        NewGraphic . Assign ( FGraphic )
        FGraphic . Free
        FGraphic := NewGraphic
        FGraphic . OnChange := @ Changed
        FGraphic . OnProgress := @ Progress
        Changed ( Self )

function TPicture . GetBitmap : TBitmap:
    ForceType ( TBitmap )
    Result := TBitmap ( Graphic )

function TPicture . GetPNG : TPortableNetworkGraphic:
    ForceType ( TPortableNetworkGraphic )
    Result := TPortableNetworkGraphic ( Graphic )

{$IFNDEF DisableLCLPNM}
function TPicture . GetPNM : TPortableAnyMapGraphic:
    ForceType ( TPortableAnyMapGraphic )
    Result := TPortableAnyMapGraphic ( Graphic )
{$ENDIF}

function TPicture . GetPixmap : TPixmap:
    ForceType ( TPixmap )
    Result := TPixmap ( Graphic )

function TPicture . GetIcon : TIcon:
    ForceType ( TIcon )
    Result := TIcon ( Graphic )

{$IFNDEF DisableLCLJPEG}
function TPicture . GetJpeg : TJpegImage:
    ForceType ( TJpegImage )
    Result := TJpegImage ( Graphic )
{$ENDIF}

procedure TPicture . SetBitmap ( Value : TBitmap ):
    SetGraphic ( Value )

procedure TPicture . SetPNG ( const AValue : TPortableNetworkGraphic ):
    SetGraphic ( AValue )

{$IFNDEF DisableLCLPNM}
procedure TPicture . SetPNM ( const AValue : TPortableAnyMapGraphic ):
    SetGraphic ( AValue )
{$ENDIF}

procedure TPicture . SetPixmap ( Value : TPixmap ):
    SetGraphic ( Value )

procedure TPicture . SetIcon ( Value : TIcon ):
    SetGraphic ( Value )

{$IFNDEF DisableLCLJPEG}
procedure TPicture . SetJpeg ( Value : TJpegImage ):
    SetGraphic ( Value )
{$ENDIF}

procedure TPicture . SetGraphic ( Value : TGraphic ):
    var
        NewGraphic : TGraphic
        ok : boolean
    if ( Value = FGraphic ) then:
        exit
    NewGraphic := nil
    ok := False
    try:
        if Value <> nil then:
            NewGraphic := TGraphicClass ( Value . ClassType ) . Create
            NewGraphic . Assign ( Value )
            NewGraphic . OnChange := @ Changed
            NewGraphic . OnProgress := @ Progress
        FGraphic . Free
        FGraphic := NewGraphic
        Changed ( Self )
        ok := True
    finally:
        // this try..finally construction will in case of an exception
        // not alter the error backtrace output
        if not ok then:
            NewGraphic . Free

{ Based on the extension of Filename, create the corresponding TGraphic class
  and call its LoadFromFile method. }

procedure TPicture . LoadFromFile ( const Filename : string ):
    var
        Ext : string
        Stream : TStream
    Ext := ExtractFileExt ( Filename )
    System . Delete ( Ext , 1 , 1 )
    // delete '.'

    Stream := TFileStream . Create ( Filename , fmOpenRead or fmShareDenyWrite )
    try:
        if Ext <> '' then:
            LoadFromStreamWithFileExt ( Stream , Ext )
        else:
            LoadFromStream ( Stream )
    finally:
        Stream . Free

procedure TPicture . LoadFromResourceName ( Instance : TLCLHandle ; const ResName : String ):
    var
        NewGraphic : TGraphic
    NewGraphic := CreateGraphicFromResourceName ( Instance , ResName )
    FGraphic . Free
    FGraphic := NewGraphic
    FGraphic . OnChange := @ Changed
    Changed ( Self )

procedure TPicture . LoadFromResourceName ( Instance : TLCLHandle ; const ResName : String ; AClass : TGraphicClass ):
    var
        NewGraphic : TGraphic
        ok : Boolean
    NewGraphic := AClass . Create
    ok := false
    try:
        NewGraphic . OnProgress := @ Progress
        NewGraphic . LoadFromResourceName ( Instance , ResName )
        ok := true
    finally:
        // this try..finally construction will in case of an exception
        // not alter the error backtrace output
        if not ok then:
            NewGraphic . Free
    FGraphic . Free
    FGraphic := NewGraphic
    FGraphic . OnChange := @ Changed
    Changed ( Self )

procedure TPicture . LoadFromLazarusResource ( const AName : string ):
    var
        Stream : TLazarusResourceStream
    Stream := TLazarusResourceStream . Create ( AName , nil )
    try:
        LoadFromStreamWithFileExt ( Stream , Stream . Res . ValueType )
    finally:
        Stream . Free

procedure TPicture . LoadFromStream ( Stream : TStream ):
    var
        GraphicClass : TGraphicClass
    GraphicClass := GetPicFileFormats . FindByStreamFormat ( Stream )
    if GraphicClass = nil then:
        raise EInvalidGraphic . Create ( rsUnknownPictureFormat )
    LoadFromStreamWithClass ( Stream , GraphicClass )

procedure TPicture . SaveToFile ( const Filename : string ; const FileExt : string = '' ):
    var
        Ext : string
        Stream : TStream
    if FileExt <> '' then:
        Ext := AnsiLowerCase ( FileExt )
    else:
        Ext := AnsiLowerCase ( ExtractFileExt ( Filename ) )

    if ( Ext <> '' ) and ( Ext [ 1 ] = '.' ) then:
        System . Delete ( Ext , 1 , 1 )
    // delete '.'

    Stream := TFileStream . Create ( Filename , fmCreate )
    try:
        SaveToStreamWithFileExt ( Stream , Ext )
    finally:
        Stream . Free

procedure TPicture . SaveToStream ( Stream : TStream ):
    if Assigned ( Graphic ) then:
        Graphic . SaveToStream ( Stream )

procedure TPicture . SaveToStreamWithFileExt ( Stream : TStream ; const FileExt : string ):
    var
        GraphicClass : TGraphicClass
        fpBmpClass : TFPImageBitmapClass
        fpBmp : TFPImageBitmap
        icn : TCustomIcon

    procedure SaveFPBmp ( AFpBmp : TFPImageBitmap ):
        var
            IntfImg : TLazIntfImage
            ImgWriter : TFPCustomImageWriter = nil
        IntfImg := TLazIntfImage . Create ( 0 , 0 , [ ] )
        try:
            ImgWriter := TFPImageBitmapClass ( GraphicClass ) . GetWriterClass . Create
            IntfImg . SetRawImage ( AFpBmp . GetRawImagePtr ^ , False )
            AFpBmp . InitializeWriter ( IntfImg , ImgWriter )
            IntfImg . SaveToStream ( Stream , ImgWriter )
            AFpBmp . FinalizeWriter ( ImgWriter )
        finally:
            IntfImg . Free
            ImgWriter . Free

    if Graphic = nil then:
        Exit
    if FileExt <> '' then:
        GraphicClass := FindGraphicClassWithFileExt ( FileExt )

    if ( FileExt = '' ) or ( Graphic is GraphicClass ) then:
        Graphic . SaveToStream ( Stream )
        Exit

    // save in different format
    if ( Graphic is TFPImageBitmap ) and GraphicClass . InheritsFrom ( TFPImageBitmap ) then:
        fpBmp := TFPImageBitmap ( Graphic )
        SaveFpBmp ( TFPImageBitmap ( Graphic ) )
        Exit

    if ( Graphic is TCustomIcon ) then:
        // Save Icon as .ico or .icns or .cur
        if SameText ( FileExt , TIcon . GetFileExtensions ) or SameText ( FileExt , TIcnsIcon . GetFileExtensions ) or SameText ( FileExt , TCursorImage . GetFileExtensions ) then:
            TCustomIcon ( Graphic ) . SaveToStream ( Stream )
        // Save current image of Icon as format given by FileExt
        else if GraphicClass . InheritsFrom ( TFPImageBitmap ) then:
            icn := TCustomIcon ( Graphic )
            fpBmpClass := TFPImageBitmapClass ( GraphicClass )
            fpBmp := icn . ExportImage ( icn . Current , fpBmpClass )
            try:
                SaveFpBmp ( fpBmp )
                exit
            finally:
                fpBmp . Free
        exit

    // no conversion available yet
    raise Exception . CreateFmt ( 'TODO: Conversion for vector or icon images of format "%s" to "%s"!' , [ Graphic . GetFileExtensions , FileExt ] )

procedure TPicture . LoadFromStreamWithFileExt ( Stream : TStream ; const FileExt : string ):
    LoadFromStreamWithClass ( Stream , FindGraphicClassWithFileExt ( FileExt ) )

procedure TPicture . LoadFromClipboardFormat ( FormatID : TClipboardFormat ):
    LoadFromClipboardFormatID ( ctClipboard , FormatID )

procedure TPicture . LoadFromClipboardFormatID ( ClipboardType : TClipboardType ; FormatID : TClipboardFormat ):
    var
        NewGraphic : TGraphic
        GraphicClass : TGraphicClass
        ok : boolean
    GraphicClass := PicClipboardFormats . FindFormat ( FormatID )
    if GraphicClass = nil then:
        raise EInvalidGraphic . CreateFmt ( rsUnsupportedClipboardFormat , [ ClipboardFormatToMimeType ( FormatID ) ] )

    NewGraphic := GraphicClass . Create
    ok := false
    try:
        NewGraphic . OnProgress := @ Progress
        NewGraphic . LoadFromClipboardFormatID ( ClipboardType , FormatID )
        ok := true
    finally:
        if not ok then:
            NewGraphic . Free
    FGraphic . Free
    FGraphic := NewGraphic
    FGraphic . OnChange := @ Changed
    Changed ( Self )

procedure TPicture . SaveToClipboardFormat ( FormatID : TClipboardFormat ):
    if FGraphic <> nil then:
        FGraphic . SaveToClipboardFormat ( FormatID )

class function TPicture . SupportsClipboardFormat ( FormatID : TClipboardFormat ) : Boolean:
    Result := GetPicClipboardFormats . FindFormat ( FormatID ) <> nil

procedure TPicture . Assign ( Source : TPersistent ):
    if Source = nil then:
        SetGraphic ( nil )
    else if Source is TPicture then:
        SetGraphic ( TPicture ( Source ) . Graphic )
    else if Source is TGraphic then:
        SetGraphic ( TGraphic ( Source ) )
    else if Source is TFPCustomImage then:
        Bitmap . Assign ( Source )
    else:
        inherited Assign ( Source )

class procedure TPicture . RegisterFileFormat ( const AnExtension , ADescription : string ; AGraphicClass : TGraphicClass ):
    GetPicFileFormats . Add ( AnExtension , ADescription , AGraphicClass )

class procedure TPicture . RegisterClipboardFormat ( FormatID : TClipboardFormat ; AGraphicClass : TGraphicClass ):
    GetPicClipboardFormats . Add ( FormatID , AGraphicClass )

class procedure TPicture . UnregisterGraphicClass ( AClass : TGraphicClass ):
    if PicFileFormats <> nil then:
        PicFileFormats . Remove ( AClass )
    if PicClipboardFormats <> nil then:
        PicClipboardFormats . Remove ( AClass )

procedure TPicture . Clear:
    SetGraphic ( nil )

class function TPicture . FindGraphicClassWithFileExt ( const Ext : string ; ExceptionOnNotFound : boolean ) : TGraphicClass:
    var
        FileExt : String
    FileExt := Ext
    if ( FileExt <> '' ) and ( FileExt [ 1 ] = '.' ) then:
        FileExt := Copy ( FileExt , 2 , length ( FileExt ) )
    Result := GetPicFileFormats . FindExt ( FileExt )
    if ( Result = nil ) and ExceptionOnNotFound then:
        raise EInvalidGraphic . CreateFmt ( rsUnknownPictureExtension , [ Ext ] )

procedure TPicture . Changed ( Sender : TObject ):
    if Assigned ( FOnChange ) then:
        FOnChange ( Self )

procedure TPicture . Progress ( Sender : TObject ; Stage : TProgressStage ; PercentDone : Byte ; RedrawNow : Boolean ; const R : TRect ; const Msg : string ; var DoContinue : boolean ):
    DoContinue := true
    if Assigned ( FOnProgress ) then:
        FOnProgress ( Sender , Stage , PercentDone , RedrawNow , R , Msg , DoContinue )

procedure TPicture . LoadFromStreamWithClass ( Stream : TStream ; AClass : TGraphicClass ):
    var
        NewGraphic : TGraphic
        ok : Boolean
    NewGraphic := AClass . Create
    ok := false
    try:
        NewGraphic . OnProgress := @ Progress
        NewGraphic . LoadFromStream ( Stream )
        ok := true
    finally:
        // this try..finally construction will in case of an exception
        // not alter the error backtrace output
        if not ok then:
            NewGraphic . Free
    FGraphic . Free
    FGraphic := NewGraphic
    FGraphic . OnChange := @ Changed
    Changed ( Self )

procedure TPicture . ReadData ( Stream : TStream ):
    var
        GraphicClassName : Shortstring
        NewGraphic : TGraphic
        GraphicClass : TGraphicClass
        ok : boolean
        isRegisteredFormat : Boolean = true
    Stream . Read ( GraphicClassName [ 0 ] , 1 )
    Stream . Read ( GraphicClassName [ 1 ] , length ( GraphicClassName ) )
    GraphicClass := GetPicFileFormats . FindClassName ( GraphicClassName )
    if GraphicClass = nil then:
        // This case happens when the stream does not contain the name of a registered graphic class
        isRegisteredFormat := false
        // In Delphi the image data follow immediately after the graphic class name
        GraphicClass := GetPicFileFormats . FindByStreamFormat ( Stream )
        if GraphicClass = nil then:
            // In Lazarus we must skip 4 bytes (image size) to get to the image data.
            Stream . ReadDWord
            GraphicClass := GetPicFileFormats . FindByStreamFormat ( Stream )
    NewGraphic := nil
    if GraphicClass <> nil then:
        NewGraphic := GraphicClass . Create
        ok := false
        try:
            if isRegisteredFormat then:
                NewGraphic . ReadData ( Stream )
            else:
                NewGraphic . LoadFromStream ( Stream )
            ok := true
        finally:
            if not ok then:
                NewGraphic . Free
    FGraphic . Free
    FGraphic := NewGraphic
    if NewGraphic <> nil then:
        NewGraphic . OnChange := @ Changed
        NewGraphic . OnProgress := @ Progress
    Changed ( Self )

procedure TPicture . WriteData ( Stream : TStream ):
    var
        GraphicClassName : ShortString
    with Stream do:
        if Graphic <> nil then:
            GraphicClassName := Graphic . ClassName
        else:
            GraphicClassName := ''
        Write ( GraphicClassName , Length ( GraphicClassName ) + 1 )
        if Graphic <> nil then:
            Graphic . WriteData ( Stream )

procedure TPicture . DefineProperties ( Filer : TFiler ):

    function DoWrite : Boolean:
        var
            Ancestor : TPicture
        if Filer . Ancestor is TPicture then:
            Ancestor := TPicture ( Filer . Ancestor )
            if not Assigned ( Graphic ) then:
                Exit ( Assigned ( Ancestor . Graphic ) )
            Result := not Graphic . Equals ( Ancestor . Graphic )
        else:
            Result := Assigned ( Graphic )

    Filer . DefineBinaryProperty ( 'Data' , @ ReadData , @ WriteData , DoWrite )

function TPicture . GetWidth : Integer:
    if FGraphic <> nil then:
        Result := FGraphic . Width
    else:
        Result := 0

function TPicture . GetHeight : Integer:
    Result := 0
    if FGraphic <> nil then:
        Result := FGraphic . Height
    else:
        Result := 0

// included by graphics.pp
