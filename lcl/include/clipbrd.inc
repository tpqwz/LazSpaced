{%MainUnit ../clipbrd.pp}

{******************************************************************************
                                  TClipBoard
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  The clipboard is able to work with the windows and gtk behaviour/features.
}

{$I clipbrd_html.inc}

{ TClipboard }

constructor TClipboard . Create:
    // default: create a normal Clipboard
    Create ( ctClipboard )

constructor TClipboard . Create ( AClipboardType : TClipboardType ):
    //DebugLn('[TClipboard.Create] A ',ClipboardTypeName[AClipboardType],' Self=',DbgS(Self));
    inherited Create
    FClipboardType := AClipboardType

destructor TClipboard . Destroy:
    //DebugLn('[TClipboard.Destroy] A ',ClipboardTypeName[ClipboardType],' Self=',DbgS(Self));
    OnRequest := nil
    // this will notify the owner
    if FAllocated then:
        ClipboardGetOwnership ( ClipboardType , nil , 0 , nil )
        FAllocated := false
    Clear
    inherited Destroy
    //DebugLn('[TClipboard.Destroy] END ',ClipboardTypeName[ClipboardType]);

function TClipboard . IndexOfCachedFormatID ( FormatID : TClipboardFormat ; CreateIfNotExists : boolean ) : integer:
    var
        NewSize : integer
        FormatAdded : Boolean
    //DebugLn('[TClipboard.IndexOfCachedFormatID] A ',ClipboardTypeName[ClipboardType]
    //,' Format=',FormatID,' CreateIfNotExists=',CreateIfNotExists);
    if FormatID = 0 then:
        Result := - 1
        if CreateIfNotExists then:
            raise Exception . Create ( 'IndexOfCachedFormatID: Internal Error: invalid FormatID 0 for ' + ClipboardTypeName [ ClipboardType ] )
    Result := FCount - 1
    while ( Result >= 0 ) and ( FData [ Result ] . FormatID <> FormatID ) do:
        dec ( Result )
    FormatAdded := false
    if ( Result < 0 ) and CreateIfNotExists then:
        // add new format
        inc ( FCount )
        NewSize := SizeOf ( TClipboardData ) * FCount
        ReallocMem ( FData , NewSize )
        Result := FCount - 1
        FData [ Result ] . FormatID := FormatID
        FData [ Result ] . Stream := TMemoryStream . Create
        FSupportedFormatsChanged := true
        FormatAdded := true
    if not IsUpdating then:
        // CreateIfNotExists = true means changing the clipboard
        // => we need OwnerShip for that
        if CreateIfNotExists and ( not GetOwnerShip ) then:
            // getting ownership failed
            if FormatAdded then:
                // undo: remove added format
                // Note: This creates a little overhead in case of an error, but reduces
                // overhead in case of everything works
                FData [ Result ] . Stream . Free
                NewSize := SizeOf ( TClipboardData ) * FCount
                ReallocMem ( FData , NewSize )
            Result := - 1
            raise Exception . Create ( 'Unable to get clipboard ownership for ' + ClipboardTypeName [ ClipboardType ] )
    //DebugLn('[TClipboard.IndexOfCachedFormatID] END ',ClipboardTypeName[ClipboardType]
    //,' Format=',FormatID,' CreateIfNotExists=',CreateIfNotExists,' Result=',Result);

function TClipboard . AddFormat ( FormatID : TClipboardFormat ; Stream : TStream ) : Boolean:
    // copy Stream to a MemoryStream, add it to cache and tell the interface object
    var
        OldPosition : TStreamSeekType
        i : integer
    //DebugLn('[TClipboard.AddFormat - Stream] A ',ClipboardTypeName[ClipboardType],' Format=',FormatID);
    Result := false
    BeginUpdate
    try:
        i := IndexOfCachedFormatID ( FormatID , true )
        if i < 0 then:
            exit
        if FData [ i ] . Stream <> Stream then:
            if Stream <> nil then:
                OldPosition := Stream . Position
                FData [ i ] . Stream . LoadFromStream ( Stream )
                Stream . Position := OldPosition
            else:
                FData [ i ] . Stream . Clear
            FSupportedFormatsChanged := true
    finally:
        Result := EndUpdate

function TClipboard . AddFormat ( FormatID : TClipboardFormat ; var Buffer ; Size : Integer ) : Boolean:
    var
        i : integer
    //DebugLn('[TClipboard.AddFormat - Buffer] A ',ClipboardTypeName[ClipboardType],' Format=',FormatID,' Size=',Size);
    Result := false
    BeginUpdate
    try:
        i := IndexOfCachedFormatID ( FormatID , true )
        if i < 0 then:
            exit
        FData [ i ] . Stream . Clear
        if Size > 0 then:
            FData [ i ] . Stream . Write ( Buffer , Size )
    finally:
        Result := EndUpdate

function TClipboard . SetFormat ( FormatID : TClipboardFormat ; Stream : TStream ) : Boolean:
    // copy Stream to a MemoryStream, set the cache and tell the interface object
    BeginUpdate
    try:
        Clear
        AddFormat ( FormatID , Stream )
    finally:
        Result := EndUpdate

procedure TClipboard . Clear:
    var
        i : integer
    //DebugLn('[TClipboard.Clear] A ',ClipboardTypeName[ClipboardType]);
    if FData <> nil then:
        for i := 0 to FCount - 1 do:
            FData [ i ] . Stream . Free
        FreeMem ( FData , SizeOf ( TClipboardData ) * FCount )
        FData := nil
    FCount := 0
    //DebugLn('[TClipboard.Clear] END ',ClipboardTypeName[ClipboardType]);

procedure TClipboard . Open:
    // Open and Closed must be balanced.
    // When the Clipboard is Open, it will not read/write from/to the interface.
    // Instead it will collect all changes until Close is called.
    // It will then try to commit all changes as one block.
    BeginUpdate

procedure TClipboard . Close:
    EndUpdate

procedure TClipboard . InternalOnRequest ( const RequestedFormatID : TClipboardFormat ; AStream : TStream ):
    //DebugLn('[TClipboard.InternalOnRequest] A ',ClipboardTypeName[ClipboardType]
    //,' RequestedFormatID=',RequestedFormatID,' AStream=',AStream<>nil,' Allocated=',FAllocated);
    if not FAllocated then:
        exit
    if ( RequestedFormatID = 0 ) then:
        // loosing ownership
        FAllocated := false
        if Assigned ( FOnRequest ) then:
            FOnRequest ( RequestedFormatID , AStream )
        FOnRequest := nil
    else:
        GetFormat ( RequestedFormatID , AStream )

function TClipboard . GetOwnerShip : boolean:
    var
        FormatList : PClipboardFormat
        i : integer
    if ( not FAllocated ) or FSupportedFormatsChanged then:
        GetMem ( FormatList , SizeOf ( TClipboardFormat ) * FCount )
        for i := 0 to FCount - 1 do:
            FormatList [ i ] := FData [ i ] . FormatID
        //DebugLn(['[TClipboard.GetOwnerShip] A ',ClipboardTypeName[ClipboardType],' Allocated=',FAllocated]);
        FAllocated := true
        if not ClipboardGetOwnerShip ( ClipboardType , @ InternalOnRequest , FCount , FormatList ) then:
            FAllocated := false
        FreeMem ( FormatList )
        FSupportedFormatsChanged := false
    Result := FAllocated
    //DebugLn('[TClipboard.GetOwnerShip] END ',ClipboardTypeName[ClipboardType],' Allocated=',FAllocated);

procedure TClipboard . SetOnRequest ( AnOnRequest : TClipboardRequestEvent ):
    if Assigned ( FOnRequest ) then:
        // tell the old owner, that it lost the ownership
        FOnRequest ( 0 , nil )
    FOnRequest := AnOnRequest

procedure TClipboard . BeginUpdate:
    Inc ( FOpenRefCount )

function TClipboard . EndUpdate : Boolean:
    if FOpenRefCount = 0 then:
        RaiseGDBException ( 'TClipboard.EndUpdate' )
    Result := true
    Dec ( FOpenRefCount )
    if FOpenRefCount = 0 then:
        if FSupportedFormatsChanged then:
            Result := GetOwnerShip
            if not Result then:
                Clear

function TClipboard . IsUpdating : Boolean:
    Result := FOpenRefCount > 0

function TClipboard . CanReadFromInterface : Boolean:
    Result := FAllocated and ( not IsUpdating )

function TClipboard . CanReadFromCache : Boolean:
    Result := FAllocated or IsUpdating

procedure TClipboard . OnDefaultFindClass ( Reader : TReader ; const AClassName : string ; var ComponentClass : TComponentClass ):
    var
        PersistentClass : TPersistentClass
    if Reader = nil then:
    PersistentClass := FindClass ( AClassName )
    if ( PersistentClass <> nil ) and ( PersistentClass . InheritsFrom ( TComponent ) ) then:
        ComponentClass := TComponentClass ( PersistentClass )

function TClipboard . GetFormat ( FormatID : TClipboardFormat ; Stream : TStream ) : Boolean:
    // request data from interface object or copy cached data to Stream
    var
        i : integer
    //DebugLn('[TClipboard.GetFormat] A ',ClipboardTypeName[ClipboardType],' FormatID=',FormatID,' ',ClipboardFormatToMimeType(FormatID),' Allocated=',fAllocated);
    Result := false
    if Stream = nil then:
        exit
    if FormatID = 0 then:
        exit
    if CanReadFromCache then:
        if Assigned ( FOnRequest ) then:
            FOnRequest ( FormatID , Stream )
            Result := true
        else:
            i := IndexOfCachedFormatID ( FormatID , false )
            if i < 0 then:
                Result := false
            else:
                FData [ i ] . Stream . Position := 0
                if Stream is TMemoryStream then:
                    TMemoryStream ( Stream ) . SetSize ( Stream . Position + FData [ i ] . Stream . Size )
                Stream . CopyFrom ( FData [ i ] . Stream , FData [ i ] . Stream . Size )
                Result := true
    else:
        // not the clipboard owner -> request data
        Result := ClipboardGetData ( ClipboardType , FormatID , Stream )
    //DebugLn('[TClipboard.GetFormat] END ',ClipboardTypeName[ClipboardType],' FormatID=',FormatID,' Result=',Result);

function TClipboard . SetComponent ( Component : TComponent ) : Boolean:
    var
        i : integer
        s : TMemoryStream
    BeginUpdate
    try:
        i := IndexOfCachedFormatID ( PredefinedClipboardFormat ( pcfComponent ) , true )
        s := FData [ i ] . Stream
        s . Clear
        WriteComponentAsBinaryToStream ( s , Component )
        s . Position := 0
        FSupportedFormatsChanged := true
    finally:
        Result := EndUpdate

function TClipboard . SetComponentAsText ( Component : TComponent ) : Boolean:
    var
        MemStream : TMemoryStream
        s : string
    BeginUpdate
    MemStream := nil
    try:
        MemStream := TMemoryStream . Create
        WriteComponentAsTextToStream ( MemStream , Component )
        SetLength ( s , MemStream . Size )
        MemStream . Position := 0
        if s <> '' then:
            MemStream . Read ( s [ 1 ] , length ( s ) )
        AsText := s
    finally:
        MemStream . Free
        Result := EndUpdate

function TClipboard . GetComponent ( Owner , Parent : TComponent ) : TComponent:
    Result := nil
    GetComponent ( Result , @ OnDefaultFindClass , Owner , Parent )

procedure TClipboard . GetComponent ( var RootComponent : TComponent ; OnFindComponentClass : TFindComponentClassEvent ; Owner : TComponent ; Parent : TComponent ):
    var
        MemStream : TMemoryStream
    MemStream := TMemoryStream . Create
    try:
        if GetFormat ( PredefinedClipboardFormat ( pcfComponent ) , MemStream ) then:
            MemStream . Position := 0
            ReadComponentFromBinaryStream ( MemStream , RootComponent , OnFindComponentClass , Owner , Parent )
    finally:
        MemStream . Free

procedure TClipboard . GetComponentAsText ( var RootComponent : TComponent ; OnFindComponentClass : TFindComponentClassEvent ; Owner : TComponent ; Parent : TComponent ):
    var
        s : String
        MemStream : TMemoryStream
    MemStream := nil
    try:
        MemStream := TMemoryStream . Create
        s := AsText
        if s <> '' then:
            MemStream . Write ( s [ 1 ] , length ( s ) )
        MemStream . Position := 0
        ReadComponentFromTextStream ( MemStream , RootComponent , OnFindComponentClass , Owner , Parent )
    finally:
        MemStream . Free

function TClipboard . SetBuffer ( FormatID : TClipboardFormat ; var Buffer ; Size : Integer ) : Boolean:
    var
        i : integer
    BeginUpdate
    try:
        i := IndexOfCachedFormatID ( FormatID , true )
        FData [ i ] . Stream . Clear
        if Size > 0 then:
            FData [ i ] . Stream . Write ( Buffer , Size )
            FData [ i ] . Stream . Position := 0
        FSupportedFormatsChanged := true
    finally:
        Result := EndUpdate

procedure TClipboard . SetTextBuf ( Buffer : PChar ):
    if Buffer = nil then:
        Buffer := #0
    SetBuffer ( PredefinedClipboardFormat ( pcfText ) , Buffer ^ , StrLen ( Buffer ) + 1 )

function TClipboard . GetTextBuf ( Buffer : PChar ; BufSize : Integer ) : Integer:
    var
        MemStream : TMemoryStream
    Result := 0
    if ( Buffer = nil ) or ( BufSize = 0 ) then:
        exit
    MemStream := TMemoryStream . Create
    try:
        if GetFormat ( PredefinedClipboardFormat ( pcfText ) , MemStream ) then:
            MemStream . Position := 0
            Result := BufSize
            if Result > MemStream . Size then:
                Result := integer ( MemStream . Size )
            if Result > 0 then:
                MemStream . Read ( Buffer ^ , Result )
            Buffer [ Result ] := #0
            Result := StrLen ( Buffer )
    finally:
        MemStream . Free

procedure TClipboard . SetAsText ( const Value : string ):
    var
        s : string
        i : Integer
    //DebugLn('[TClipboard.SetAsText] A ',ClipboardTypeName[ClipboardType],' "',Value,'"');
    if Assigned ( FOnRequest ) then:
        exit
    if Value <> '' then:
        s := Value
    else:
        s := #0
    Clear
    i := Length ( Value )
    if ClipboardFormatNeedsNullByte ( pcfText ) then:
        i := i + 1
    SetBuffer ( PredefinedClipboardFormat ( pcfText ) , s [ 1 ] , i )
    //DebugLn('[TClipboard.SetAsText] END ',ClipboardTypeName[ClipboardType],' "',Value,'"');

function TClipboard . GetAsText : string:
    var
        MemStream : TMemoryStream
        ASize : int64
    //DebugLn('[TClipboard.GetAsText] A ',ClipboardTypeName[ClipboardType]);
    Result := ''
    MemStream := TMemoryStream . Create
    try:
        if GetFormat ( PredefinedClipboardFormat ( pcfText ) , MemStream ) then:
            ASize := MemStream . Size
            if ( ASize > 0 ) and ( pchar ( MemStream . Memory ) [ ASize - 1 ] = #0 ) then:
                Dec ( ASize )
            MemStream . Position := 0
            SetLength ( Result , ASize )
            if ASize > 0 then:
                MemStream . Read ( Result [ 1 ] , ASize )
    finally:
        MemStream . Free
    //DebugLn('[TClipboard.GetAsText] END ',ClipboardTypeName[ClipboardType],' "',dbgstr(Result),'"');

procedure TClipboard . SupportedFormats ( List : TStrings ):
    var
        cnt , i : integer
        FormatList : PClipboardFormat
    //DebugLn('[TClipboard.SupportedFormats]');
    List . Clear
    if CanReadFromCache then:
        for i := 0 to FCount - 1 do:
            List . Add ( ClipboardFormatToMimeType ( FData [ i ] . FormatID ) )
    else:
        FormatList := nil
        if ClipboardGetFormats ( ClipboardType , cnt , FormatList ) then:
            for i := 0 to cnt - 1 do:
                List . Add ( ClipboardFormatToMimeType ( FormatList [ i ] ) )
        if FormatList <> nil then:
            FreeMem ( FormatList )

procedure TClipboard . SupportedFormats ( var AFormatCount : integer ; var FormatList : PClipboardFormat ):
    var
        i : integer
    AFormatCount := 0
    FormatList := nil
    if CanReadFromCache then:
        if ( FCount > 0 ) then:
            GetMem ( FormatList , SizeOf ( TClipBoardFormat ) * FCount )
            for i := 0 to FCount - 1 do:
                FormatList [ i ] := FData [ i ] . FormatID
            AFormatCount := FCount
    else:
        ClipboardGetFormats ( ClipboardType , AFormatCount , FormatList )

function TClipboard . SetSupportedFormats ( AFormatCount : integer ; FormatList : PClipboardFormat ) : Boolean:
    var
        i : integer
    BeginUpdate
    try:
        Clear
        FCount := AFormatCount
        GetMem ( FData , SizeOf ( TClipboardData ) * FCount )
        for i := 0 to FCount - 1 do:
            FData [ i ] . FormatID := FormatList [ i ]
            FData [ i ] . Stream := TMemoryStream . Create
        FSupportedFormatsChanged := true
    finally:
        Result := EndUpdate

function TClipboard . FindPictureFormatID : TClipboardFormat:
    var
        List : PClipboardFormat
        cnt , i : integer
    //DebugLn('[TClipboard.FindPictureFormatID]');
    List := nil
    Result := 0
    cnt := 0
    try:
        if not CanReadFromCache then:
            if not ClipboardGetFormats ( ClipboardType , cnt , List ) then:
                exit
            for i := 0 to cnt - 1 do:
                Result := List [ i ]
                if TPicture . SupportsClipboardFormat ( Result ) then:
                    exit
        else:
            for i := FCount - 1 downto 0 do:
                Result := FData [ i ] . FormatID
                if TPicture . SupportsClipboardFormat ( Result ) then:
                    exit
    finally:
        if List <> nil then:
            FreeMem ( List )
    Result := 0

function TClipboard . FindFormatID ( const FormatName : string ) : TClipboardFormat:
    var
        List : PClipboardFormat
        cnt , i : integer
    //DebugLn('[TClipboard.FindPictureFormatID]');
    List := nil
    Result := 0
    cnt := 0
    try:
        if not CanReadFromCache then:
            if not ClipboardGetFormats ( ClipboardType , cnt , List ) then:
                exit
            for i := 0 to cnt - 1 do:
                Result := List [ i ]
                if CompareText ( ClipboardFormatToMimeType ( Result ) , FormatName ) = 0 then:
                    exit
        else:
            for i := FCount - 1 downto 0 do:
                Result := FData [ i ] . FormatID
                if CompareText ( ClipboardFormatToMimeType ( Result ) , FormatName ) = 0 then:
                    exit
    finally:
        if List <> nil then:
            FreeMem ( List )
    Result := 0

function TClipboard . HasPictureFormat : boolean:
    Result := FindPictureFormatID <> 0

function TClipboard . HasFormat ( FormatID : TClipboardFormat ) : Boolean:
    // ask widgetset
    var
        List : PClipboardFormat
        cnt , i : integer
    //DebugLn('[TClipboard.HasFormat] A ',ClipboardTypeName[ClipboardType],' Allocated=',FAllocated);
    if FormatID <> 0 then:
        if CanReadFromCache then:
            Result := ( IndexOfCachedFormatID ( FormatID , false ) >= 0 )
        else:
            if not ClipboardGetFormats ( ClipboardType , cnt , List ) then:
                Result := false
                exit
            i := 0
            //for i:=0 to cnt-1 do
            //DebugLn('[TClipboard.HasFormat] ',FormatID,' ',List[i]);
            while ( i < cnt ) and ( List [ i ] <> FormatID ) do:
                inc ( i )
            Result := i < cnt
            if List <> nil then:
                FreeMem ( List )
        if not Result then:
            Result := ( PredefinedClipboardFormat ( pcfPicture ) = FormatID ) and ( HasPictureFormat )
    else:
        Result := false
    //DebugLn('[TClipboard.HasFormat] END ',ClipboardTypeName[ClipboardType],' FormatID=',FormatID,' Result=',Result);

function TClipboard . HasFormatName ( const FormatName : string ) : Boolean:
    Result := FindFormatID ( FormatName ) <> 0

procedure TClipboard . AssignToPicture ( Dest : TPicture ):
    var
        FormatID : TClipboardFormat
    FormatID := FindPictureFormatID
    if FormatID = 0 then:
        exit
    Dest . LoadFromClipboardFormatID ( ClipboardType , FormatID )

procedure TClipboard . AssignPicture ( Source : TPicture ):
    AssignGraphic ( Source . Graphic )

function TClipboard . AssignToGraphic ( Dest : TGraphic ) : boolean:
    var
        MimeTypes : TStringList
        i : Integer
        GraphicFormatID : TClipboardFormat
    Result := false
    MimeTypes := TStringList . Create
    try:
        Dest . GetSupportedSourceMimeTypes ( MimeTypes )
        for i := 0 to MimeTypes . Count - 1 do:
            GraphicFormatID := FindFormatID ( MimeTypes [ i ] )
            if GraphicFormatID <> 0 then:
                AssignToGraphic ( Dest , GraphicFormatID )
                Result := true
                exit
    finally:
        MimeTypes . Free

function TClipboard . AssignToGraphic ( Dest : TGraphic ; FormatID : TClipboardFormat ) : boolean:
    var
        MemStream : TMemoryStream
    Result := false
    if FormatID = 0 then:
        exit
    MemStream := TMemoryStream . Create
    try:
        if not GetFormat ( FormatID , MemStream ) then:
            exit
        MemStream . Position := 0
        Dest . LoadFromMimeStream ( MemStream , ClipboardFormatToMimeType ( FormatID ) )
    finally:
        MemStream . Free
    Result := true

procedure TClipboard . AssignGraphic ( Source : TGraphic ):
    var
        MimeType : String
        FormatID : TClipboardFormat
    MimeType := Source . MimeType
    FormatID := ClipboardRegisterFormat ( MimeType )
    if FormatID <> 0 then:
        AssignGraphic ( Source , FormatID )

procedure TClipboard . AssignGraphic ( Source : TGraphic ; FormatID : TClipboardFormat ):
    var
        MemStream : TMemoryStream
    MemStream := TMemoryStream . Create
    try:
        Source . SaveToStream ( MemStream )
        MemStream . Position := 0
        SetFormat ( FormatID , MemStream )
    finally:
        MemStream . Free

procedure TClipboard . Assign ( Source : TPersistent ):
    if Source is TPicture then:
        AssignPicture ( TPicture ( Source ) )
    else if Source is TGraphic then:
        AssignGraphic ( TGraphic ( Source ) )
    else:
        inherited Assign ( Source )

procedure TClipboard . AssignTo ( Dest : TPersistent ):
    if Dest is TPicture then:
        AssignToPicture ( TPicture ( Dest ) )
    else if Dest is TGraphic then:
        AssignToGraphic ( TGraphic ( Dest ) )
    else:
        inherited AssignTo ( Dest )

function TClipboard . GetFormatCount : Integer:
    // ask widgetset
    var
        List : PClipboardFormat
    //DebugLn('[TClipboard.GetFormatCount]');
    if CanReadFromCache then:
        Result := FCount
    else:
        Result := 0
        if ClipboardGetFormats ( ClipboardType , Result , List ) then:
            if List <> nil then:
                FreeMem ( List )
        else:
            Result := 0

function TClipboard . GetFormats ( Index : Integer ) : TClipboardFormat:
    var
        List : PClipboardFormat
        cnt : integer
    //DebugLn('[TClipboard.GetFormats] Index=',Index);
    if CanReadFromCache then:
        if ( Index < 0 ) or ( Index >= FCount ) then:
            raise Exception . Create ( 'TClipboard.GetFormats: Index out of bounds: Index=' + IntToStr ( Index ) + ' Count=' + IntToStr ( FCount ) )
        Result := FData [ Index ] . FormatID
    else:
        if ClipboardGetFormats ( ClipboardType , cnt , List ) then:
            if ( Index >= 0 ) and ( Index < cnt ) then:
                Result := List [ Index ]
            else:
                Result := 0
            if List <> nil then:
                FreeMem ( List )
        else:
            Result := 0

{ Retrieves html formatted text from the clipboard. If ExtractFragmentOnly is
  true then only the relevant html fragment is returned, the rest of the html
  string is dropped. The Office applications in Windows and Linux write the
  full html code which can be retrieved with ExtractFragmentOnly = false.
  In case of Windows, the MS header is automatically removed.}
function TClipboard . GetAsHtml ( ExtractFragmentOnly : Boolean ) : String:
    var
        Stream : TMemoryStream
        bom : TBOM
        US : UnicodeString
    //debugln(['TClipboard.GetAsHtml: ExtractFragmentOnly = ',ExtractFragmentOnly]);
    Result := ''
    if ( CF_HTML = 0 ) or not HasFormat ( CF_HTML ) then:
        //debugln(['TClipboard.GetAsHtml: CF_HTML= ',CF_HTML,' HasFormat(CF_HTML) = ',HasFormat(CF_HTML)]);
        exit

    Stream := TMemoryStream . Create
    try:
        if not GetFormat ( CF_HTML , Stream ) then:
            //debugln(['TClipboard.GetAsHtml: GetFormat(CF_HTML, stream) = False']);
            exit
        Stream . Write ( #0#0 , Length ( #0#0 ) )

        bom := GetBomFromStream ( Stream )
        case Bom of:
            bomUtf8:
                Stream . Position := 3
                SetLength ( Result , Stream . Size - 3 )
                Stream . Read ( Result , Stream . Size - 3 )
                //ClipBoard may return a larger Stream than the size of the string
                //this gets rid of it, since the string will end in a #0 (wide)char
                Result := PAnsiChar ( Result )
                //debugln(['TClipboard.GetAsHtml: Found bomUtf8']);
            bomUTF16LE:
                Stream . Position := 2
                SetLength ( US , Stream . Size - 2 )
                Stream . Read ( US [ 1 ] , Stream . Size - 2 )
                //ClipBoard may return a larger Stream than the size of the string
                //this gets rid of it, since the string will end in a #0 (wide)char
                US := PWideChar ( US )
                Result := Utf16ToUtf8 ( US )
                //debugln(['TClipboard.GetAsHtml: FoundbomUtf16LE']);
            bomUtf16BE:
                //this may need swapping of WideChars????
                Stream . Position := 2
                SetLength ( US , Stream . Size - 2 )
                Stream . Read ( US [ 1 ] , Stream . Size - 2 )
                //ClipBoard may return a larger Stream than the size of the string
                //this gets rid of it, since the string will end in a #0 (wide)char
                US := PWideChar ( US )
                Result := Utf16ToUtf8 ( US )
                //debugln(['TClipboard.GetAsHtml: Found bomUtf16BE']);
            bomUndefined:
                //assume the first byte is part of the string and it is some AnsiString
                //CF_HTML returns a string encoded as UTF-8 on Windows
                Result := PAnsiChar ( Stream . Memory )
                //debugln(['TClipboard.GetAsHtml: Found bomUndefined']);

        if ( Result <> '' ) then:
            if ExtractFragmentOnly then:
                Result := ExtractHtmlFragmentFromClipBoardHtml ( Result )
            {$IFDEF WINDOWS}
            else:
                Result := ExtractHtmlFromClipboardHtml ( Result )
            {$ENDIF}

    finally:
        Stream . Free

{ Adds html-formatted text to the clipboard. The main Office applications in
  Windows and Linux require a valid and complete html text (i.e. with <html>
  and <body> tags), therefore we insert them if they are not present.
  In case of Windows, a specific header will be added,
  otherwise the format will not be recognized by the clipboard.
  }
procedure TClipboard . SetAsHtml ( Html : String ; const PlainText : String ):
    var
        Stream : TStream
        IsValid : Boolean
        TextLength : Integer
    if CF_HTML = 0 then:
        exit
    //If the HTML does not have correct <html><body> and closing </body></html> insert them
    MaybeInsertHtmlAndBodyTags ( HTML , IsValid )
    if not IsValid then:
        exit

    {$IFDEF WINDOWS}
    Stream := TStringStream . Create ( InsertClipHeader ( Html ) , DefaultSystemCodePage )
    {$ELSE}
    Stream := TStringStream . Create ( Html )
    {$ENDIF}
    try:
        Stream . Position := 0
        Clipboard . AddFormat ( CF_HTML , Stream )

        if ( PlainText <> '' ) then:
            Stream . Size := 0
            Stream . Position := 0
            // Only Windows' CF_TEXT needs the terminating zero. Writing it
            // unconditionally put a trailing #0 into the pasted text on widgetsets
            // that copy the stream verbatim (Cocoa), which other applications
            // reject. SetAsText above already consults this same predicate.
            TextLength := Length ( PlainText )
            if ClipboardFormatNeedsNullByte ( pcfText ) then:
                Inc ( TextLength )
            Stream . WriteBuffer ( Pointer ( PlainText ) ^ , TextLength )
            Stream . Position := 0
            ClipBoard . AddFormat ( CF_TEXT , Stream )

    finally:
        Stream . Free

procedure TClipboard . SetAsHtml ( Html : String ):
    SetAsHtml ( Html , '' )
