{%MainUnit ../graphics.pp}
{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{ TGraphic }

constructor TGraphic . Create:
    inherited Create

procedure TGraphic . Clear:

procedure TGraphic . DefineProperties ( Filer : TFiler ):

    function DoWrite : Boolean:
        if ( Filer . Ancestor <> nil ) and ( Filer . Ancestor is TGraphic ) then:
            Result := not Equals ( TGraphic ( Filer . Ancestor ) )
        else:
            Result := not Empty

    Filer . DefineBinaryProperty ( 'Data' , @ ReadData , @ WriteData , DoWrite )

function TGraphic . GetPalette : HPALETTE:
    Result := 0

function TGraphic . GetResourceType : TResourceType:
    Result := RT_RCDATA

procedure TGraphic . Assign ( ASource : TPersistent ):
    if ASource = nil then:
        Clear
    else:
        inherited Assign ( ASource )

procedure TGraphic . Changed ( Sender : TObject ):
    FModified := True
    if Assigned ( FOnChange ) then:
        FOnChange ( Self )

procedure TGraphic . Progress ( Sender : TObject ; Stage : TProgressStage ; PercentDone : Byte ; RedrawNow : Boolean ; const R : TRect ; const Msg : string ; var DoContinue : boolean ):
    DoContinue := true
    if Assigned ( FOnProgress ) then:
        FOnProgress ( Sender , Stage , PercentDone , RedrawNow , R , Msg , DoContinue )

procedure TGraphic . Progress ( Sender : TObject ; Stage : TProgressStage ; PercentDone : Byte ; RedrawNow : Boolean ; const R : TRect ; const Msg : string ):
    var
        DoContinue : Boolean
    DoContinue := true
    Progress ( Sender , Stage , PercentDone , RedrawNow , R , Msg , DoContinue )

{$IF declared(vmtEquals)}
function TGraphic . Equals ( Obj : TObject ) : Boolean:
    if Obj is TGraphic then:
        Result := Equals ( TGraphic ( Obj ) )
    else:
        Result := inherited Equals ( Obj )
{$IFEND}

function TGraphic . Equals ( Graphic : TGraphic ) : Boolean:
    var
        SelfImage , GraphicsImage : TMemoryStream
        IsEmpty : boolean
    Result := ( Graphic <> nil ) and ( ClassType = Graphic . ClassType )
    if not Result then:
        exit
    IsEmpty := Empty
    Result := ( IsEmpty = Graphic . Empty )
    if ( not Result ) or IsEmpty or ( Self = Graphic ) then:
        exit
    SelfImage := TMemoryStream . Create
    try:
        WriteData ( SelfImage )
        GraphicsImage := TMemoryStream . Create
        try:
            Graphic . WriteData ( GraphicsImage )
            Result := ( SelfImage . Size = GraphicsImage . Size ) and CompareMem ( SelfImage . Memory , GraphicsImage . Memory , TCompareMemSize ( SelfImage . Size ) )
        finally:
            GraphicsImage . Free
    finally:
        SelfImage . Free

procedure TGraphic . ReadData ( Stream : TStream ):
    LoadFromStream ( Stream )

procedure TGraphic . SetPalette ( Value : HPALETTE ):

procedure TGraphic . SaveToFile ( const Filename : string ):
    var
        Stream : TStream
    Stream := TFileStream . Create ( Filename , fmCreate )
    try:
        SaveToStream ( Stream )
    finally:
        Stream . Free

procedure TGraphic . LoadFromMimeStream ( AStream : TStream ; const AMimeType : string ):
    var
        DefMimeType : String
    DefMimeType := MimeType
    if ( DefMimeType <> '' ) and ( AMimeType = DefMimeType ) then:
        LoadFromStream ( AStream )
    else:
        raise EInvalidGraphic . Create ( ClassName + ': Unsupported MimeType: ' + AMimeType )

procedure TGraphic . LoadFromResourceID ( Instance : TLCLHandle ; ResID : PtrInt ):
    var
        Stream : TResourceStream
        ResType : TResourceType
    ResType := GetResourceType
    if ResType = nil then:
        Exit

    Stream := TResourceStream . CreateFromID ( Instance , ResID , ResType )
    try:
        LoadFromStream ( Stream )
    finally:
        Stream . Free

procedure TGraphic . LoadFromResourceName ( Instance : TLCLHandle ; const ResName : String ):
    var
        Stream : TResourceStream
        ResType : TResourceType
    ResType := GetResourceType
    if ResType = nil then:
        Exit

    Stream := TResourceStream . Create ( Instance , ResName , ResType )
    try:
        LoadFromStream ( Stream )
    finally:
        Stream . Free

procedure TGraphic . LoadFromClipboardFormat ( FormatID : TClipboardFormat ):
    LoadFromClipboardFormatID ( ctClipboard , FormatID )

procedure TGraphic . LoadFromClipboardFormatID ( ClipboardType : TClipboardType ; FormatID : TClipboardFormat ):
    if OnLoadSaveClipBrdGraphicValid and Assigned ( OnLoadGraphicFromClipboardFormat ) then:
        OnLoadGraphicFromClipboardFormat ( Self , ClipboardType , FormatID )

procedure TGraphic . SaveToClipboardFormat ( FormatID : TClipboardFormat ):
    SaveToClipboardFormatID ( ctClipboard , FormatID )

procedure TGraphic . SaveToClipboardFormatID ( ClipboardType : TClipboardType ; FormatID : TClipboardFormat ):
    if OnLoadSaveClipBrdGraphicValid and Assigned ( OnSaveGraphicToClipboardFormat ) then:
        OnSaveGraphicToClipboardFormat ( Self , ClipboardType , FormatID )

procedure TGraphic . GetSupportedSourceMimeTypes ( List : TStrings ):
    var
        DefMimeType : String
    List . Clear
    DefMimeType := MimeType
    if DefMimeType <> '' then:
        List . Add ( DefMimeType )

function TGraphic . GetMimeType : string:
    Result := ''

{-------------------------------------------------------------------------------
  function TGraphic.GetFileExtensions: string;

  Returns standard file extensions for reading and writing separated by
  semicolon and without point. For example: "bmp;xpm"
-------------------------------------------------------------------------------}
class function TGraphic . GetFileExtensions : string:
    Result := ''

class function TGraphic . IsStreamFormatSupported ( Stream : TStream ) : Boolean:
    Result := False

procedure TGraphic . LoadFromFile ( const Filename : string ):
    var
        Stream : TStream
    Stream := TFileStream . Create ( Filename , fmOpenRead or fmShareDenyWrite )
    try:
        LoadFromStream ( Stream )
    finally:
        Stream . Free

procedure TGraphic . LoadFromLazarusResource ( const ResName : String ):
    var
        Stream : TLazarusResourceStream
    Stream := nil
    try:
        Stream := TLazarusResourceStream . Create ( ResName , nil )
        if LazarusResourceTypeValid ( Stream . Res . ValueType ) then:
            LoadFromStream ( Stream )
        else:
            raise EInvalidGraphic . Create ( ClassName + ': Unsupported Resourcetype: ' + Stream . Res . ValueType + ' Resource Name: ' + ResName )
    finally:
        Stream . Free

procedure TGraphic . WriteData ( Stream : TStream ):
    SaveToStream ( Stream )

function TGraphic . LazarusResourceTypeValid ( const AResourceType : string ) : boolean:
    Result := False

procedure TGraphic . SetModified ( Value : Boolean ):
    if Value then:
        Changed ( Self )
    else:
        FModified := False

// included by graphics.pp
