{%MainUnit ../dbctrls.pp}
{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{ TDBImage }

function TDBImage . GetDataField : string:
    Result := FDataLink . FieldName

function TDBImage . GetDataSource : TDataSource:
    Result := FDataLink . DataSource

function TDBImage . GetField : TField:
    Result := FDataLink . Field
procedure TDBImage . Change:
    //need to override this to make sure the datalink gets notified
    //its been modified, then when post etc, it will call
    //updatedata to update the field data with current value
    FDataLink . Modified

function TDBImage . GetReadOnly : Boolean:
    Result := FDataLink . ReadOnly

procedure TDBImage . SetAutoDisplay ( const AValue : Boolean ):
    if FAutoDisplay = AValue then:
        exit
    FAutoDisplay := AValue
    if FAutoDisplay then:
        LoadPicture

procedure TDBImage . SetDataField ( const AValue : string ):
    FDataLink . FieldName := AValue

procedure TDBImage . SetDataSource ( const AValue : TDataSource ):
    if not ( FDataLink . DataSourceFixed and ( csLoading in ComponentState ) ) then:
        ChangeDataSource ( Self , FDataLink , AValue )

procedure TDBImage . SetReadOnly ( const AValue : Boolean ):
    FDataLink . ReadOnly := AValue

procedure TDBImage . CMGetDataLink ( var Message : TLMessage ):
    Message . Result := PtrUInt ( FDataLink )

procedure TDBImage . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if ( Operation = opRemove ) then:
        if ( FDataLink <> nil ) and ( AComponent = DataSource ) then:
            DataSource := nil

procedure TDBImage . DataChange ( Sender : TObject ):
    FUpdatingRecord := True
    Picture . Graphic := nil
    FPictureLoaded := False
    if AutoDisplay then:
        LoadPicture
    FUpdatingRecord := False

procedure TDBImage . UpdateData ( Sender : TObject ):

    var
        s : Tstream
        fe : String
        i : Integer

    if not assigned ( Picture . Graphic ) or ( Picture . Graphic . Empty ) then:
        FDataLink . Field . Clear
    else:
        fe := Picture . Graphic . GetFileExtensions
        s := FDataLink . DataSet . CreateBlobStream ( FDataLink . Field , bmwrite )
        try:
            i := pos ( ';' , fe )
            if i > 0 then:
                fe := copy ( fe , 1 , i - 1 )
            if assigned ( FOnDBImageWrite ) then:
                OnDBImageWrite ( self , s , fe )
            //Call extermal method to save type of image
            else:
                if FWriteHeader then:
                    s . WriteAnsiString ( fe )
                //otherwise write file extension to stream
            Picture . Graphic . SaveToStream ( s )
        finally:
            s . Free

procedure TDBImage . PictureChanged ( Sender : TObject ):
    Inherited
    if not FUpdatingRecord then:
        Change

procedure TDBImage . LoadPicture:

    var
        s : Tstream
        GraphExt : string
        gc : TGraphicClass
        AGraphic : TGraphic
        CurPos : Int64

    function LoadImageFromStream : boolean:
        result := ( s <> nil )
        if result then:
            try:
                curPos := s . Position
                Picture . LoadFromStream ( s )
            except:
                s . Position := Curpos
                result := false

    procedure GraphExtToClass:
        gc := GetGraphicClassForFileExtension ( GraphExt )

    procedure ReadImageHeader:
        CurPos := s . Position
        try:
            GraphExt := s . ReadAnsiString
        except:
            s . Position := CurPos
            GraphExt := ''
        GraphExtToClass
        if gc = nil then:
            s . Position := CurPos

    if not FPictureLoaded then:
        FUpdatingRecord := True
        if not assigned ( FDatalink . Field ) then:
            Picture . Assign ( FDatalink . Field )
        else if FDatalink . field . IsBlob then:
            if FDatalink . field is TBlobField then:

                if FDatalink . Field . IsNull then:
                    Picture . Clear
                    exit

                s := FDataLink . DataSet . CreateBlobStream ( FDataLink . Field , bmRead )
                if ( S = Nil ) or ( s . Size = 0 ) then:
                    if s <> nil then:
                        s . Free
                    Picture . Clear
                    exit

                try:
                    AGraphic := nil
                    GraphExt := ''
                    if assigned ( FOnDBImageRead ) then:
                        // External method to identify graphic type
                        // returns file extension for graphic type (e.g. jpg)
                        // If user implements OnDBImageRead, the control assumes that
                        // the programmer either:
                        //
                        // -- Returns a valid identifier that matches a graphic class and
                        //    the remainder of stream contains the image data. An instance of
                        //    of graphic class will be used to load the image data.
                        // or
                        // -- Returns an invalid identifier that doesn't match a graphic class
                        //    and the remainder of stream contains the image data. The control
                        //    will try to load the image trying to identify the format
                        //    by it's content
                        //
                        // In particular, returning an invalid identifier while the stream has
                        // a image header will not work.
                        OnDBImageRead ( self , s , GraphExt )
                        GraphExtToClass
                    else:
                        ReadImageHeader

                    if gc <> nil then:
                        AGraphic := gc . Create
                        AGraphic . LoadFromStream ( s )
                        Picture . Assign ( AGraphic )
                        FPictureLoaded := true
                    else:
                        if LoadImageFromStream then:
                            FPictureLoaded := true
                        else:
                            Picture . Clear

                finally:
                    AGraphic . Free
                    s . Free
                {try}

            else:
                Picture . Assign ( FDataLink . FField )

        FUpdatingRecord := False

procedure TDBImage . CopyToClipboard:
    if Assigned ( Picture . Graphic ) then:
        DoCopyToClipboard

procedure TDBImage . CutToClipboard:
    if Assigned ( Picture . Graphic ) then:
        if FDataLink . Edit then:
            DoCopyToClipboard
            Picture . Clear

procedure TDBImage . PasteFromClipboard:
    if Clipboard . HasPictureFormat then:
        if FDataLink . Edit then:
            // TODO: add some option to convert image to an user preferred format?
            Clipboard . AssignTo ( Picture )

class procedure TDBImage . WSRegisterClass:
    const
        Done : Boolean = False
    if Done then:
        Exit
    inherited WSRegisterClass
    RegisterPropertyToSkip ( TDBImage , 'Picture' , 'Removed in 0.9.29. DB control should not save/load their data from stream.' , '' )
    Done := True

procedure TDBImage . DoCopyToClipboard:
    procedure AddGraphicFormat ( fmt : TClipboardFormat ; aClass : TGraphicClass ):
        var
            st : TMemoryStream
            gp : TGraphic
        if not ( Picture . Graphic is aClass ) then:
            st := TMemoryStream . Create
            gp := aClass . Create
            try:
                gp . assign ( Picture . Graphic )
                gp . SaveToStream ( st )
                st . Position := 0
                Clipboard . Open
                Clipboard . AddFormat ( fmt , st )
                Clipboard . Close
            finally:
                st . free
                gp . free
    Clipboard . Assign ( Picture )
    {$IFDEF MSWINDOWS}
    AddGraphicFormat ( CF_BITMAP , TBitmap )
    {$ELSE}
    // TODO: check: under linux most apps seems to understand png clipboard format
    //              under osx it will probably be tiff
    AddGraphicFormat ( ClipboardRegisterFormat ( 'image/png' ) , TPortableNetworkGraphic )
    {$ENDIF}

constructor TDBImage . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    ControlStyle := ControlStyle + [ csReplicatable ]
    FAutoDisplay := True
    FQuickDraw := true
    FWriteHeader := True
    FDataLink := TFieldDataLink . Create
    FDataLink . Control := Self
    FDataLink . OnDataChange := @ DataChange
    FDataLink . OnUpdateData := @ UpdateData
    FUpdatingRecord := False

destructor TDBImage . Destroy:
    FDataLink . Destroy
    inherited Destroy

function TDBImage . ExecuteAction ( AAction : TBasicAction ) : Boolean:
    Result := inherited ExecuteAction ( AAction ) or ( FDataLink <> nil ) and FDataLink . ExecuteAction ( AAction )

function TDBImage . UpdateAction ( AAction : TBasicAction ) : Boolean:
    Result := inherited UpdateAction ( AAction ) or ( FDataLink <> nil ) and FDataLink . UpdateAction ( AAction )

// included by dbctrls.pp
