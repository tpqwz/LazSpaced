{  $Id$  }
{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit XMLPropStorage

{$mode objfpc}
{$H+}

interface

// RTL, FCL
// LCL
// LazUtils
uses Classes , SysUtils , XMLConf , DOM , XMLRead , XMLWrite , Forms , LazConfigStorage , LazUTF8 , LazLoggerBase

type
    { TPropStorageXMLConfig }

    TPropStorageXMLConfig = class ( TXMLConfig ):
        public
        procedure DeleteSubNodes ( const ARootNode : String )
        procedure LoadFromStream ( s : TStream ); virtual;
        procedure SaveToStream ( s : TStream ); virtual;
        property XMLDoc : TXMLDocument read Doc

    { TCustomXMLPropStorage }

    TCustomXMLPropStorage = class ( TFormPropertyStorage ):
        private
        FCount : Integer
        FFileName : String
        FXML : TPropStorageXMLConfig
        FRootNodePath : String
        protected
        function GetXMLFileName : string; virtual;
        function RootSection : String; Override;
        function FixPath ( const APath : String ) : String; virtual;
        Property XMLConfig : TPropStorageXMLConfig Read FXML
        public
        procedure StorageNeeded ( ReadOnly : Boolean ); override;
        procedure FreeStorage; override;
        function DoReadString ( const Section , Ident , TheDefault : string ) : string; override;
        procedure DoWriteString ( const Section , Ident , Value : string ); override;
        procedure DoEraseSections ( const ARootSection : String ); override;
        public
        property FileName : String Read FFileName Write FFileName
        property RootNodePath : String Read FRootNodePath Write FRootNodePath

    { TXMLPropStorage }

    TXMLPropStorage = class ( TCustomXMLPropStorage ):
        published
        property StoredValues
        property FileName
        property RootNodePath
        property Active
        property OnSavingProperties
        property OnSaveProperties
        property OnRestoringProperties
        property OnRestoreProperties

    { TXMLConfigStorage }

    TXMLConfigStorage = class ( TConfigStorage ):
        private
        FFilename : string
        FFreeXMLConfig : boolean
        FXMLConfig : TXMLConfig
        protected
        function GetFullPathValue ( const APath , ADefault : String ) : String; override;
        function GetFullPathValue ( const APath : String ; ADefault : Integer ) : Integer; override;
        function GetFullPathValue ( const APath : String ; ADefault : Boolean ) : Boolean; override;
        procedure SetFullPathValue ( const APath , AValue : String ); override;
        procedure SetDeleteFullPathValue ( const APath , AValue , DefValue : String ); override;
        procedure SetFullPathValue ( const APath : String ; AValue : Integer ); override;
        procedure SetDeleteFullPathValue ( const APath : String ; AValue , DefValue : Integer ); override;
        procedure SetFullPathValue ( const APath : String ; AValue : Boolean ); override;
        procedure SetDeleteFullPathValue ( const APath : String ; AValue , DefValue : Boolean ); override;
        procedure DeleteFullPath ( const APath : string ); override;
        procedure DeleteFullPathValue ( const APath : string ); override;
        public
        procedure Clear; override;
        constructor Create ( const Filename : string ; LoadFromDisk : Boolean ); override;
        constructor Create ( TheXMLConfig : TXMLConfig )
        constructor Create ( TheXMLConfig : TXMLConfig ; const StartPath : string )
        constructor Create ( s : TStream ; const StartPath : string = '' )
        destructor Destroy; override;
        property XMLConfig : TXMLConfig read FXMLConfig
        property FreeXMLConfig : boolean read FFreeXMLConfig write FFreeXMLConfig
        procedure WriteToDisk; override;
        function GetFilename : string; override;
        procedure SaveToStream ( s : TStream ); virtual;

procedure Register

implementation

{$IFDEF FPC_HAS_CPSTRING}
{$WARN IMPLICIT_STRING_CAST OFF}
{$WARN IMPLICIT_STRING_CAST_LOSS OFF}
{$ENDIF}

procedure Register:
    RegisterComponents ( 'Misc' , [ TXMLPropStorage ] )

{ TCustomXMLPropStorage }

procedure TCustomXMLPropStorage . StorageNeeded ( ReadOnly : Boolean ):
    If ( FXML = Nil ) and not ( csDesigning in ComponentState ) then:
        FXML := TPropStorageXMLConfig . Create ( nil )
        FXML . FileName := GetXMLFileName
    Inc ( FCount )
    //debugln('TCustomXMLPropStorage.StorageNeeded ',dbgsname(FXML),' ',dbgs(FXML),' FCount=',dbgs(FCount));

procedure TCustomXMLPropStorage . FreeStorage:
    Dec ( FCount )
    //debugln('TCustomXMLPropStorage.FreeStorage ',dbgsname(FXML),' ',dbgs(FXML),' FCount=',dbgs(FCount));
    If ( FCount <= 0 ) then:
        FCount := 0
        FreeAndNil ( FXML )

function TCustomXMLPropStorage . GetXMLFileName : string:
    if ( FFileName <> '' ) then:
        Result := FFileName
    else if csDesigning in ComponentState then:
        raise Exception . Create ( 'TCustomXMLPropStorage.GetXMLFileName: missing Filename' )
    else:
        {$ifdef unix}
        Result := IncludeTrailingPathDelimiter ( GetEnvironmentVariableUTF8 ( 'HOME' ) ) + '.' + ExtractFileName ( Application . ExeName )

        {$else}
        Result := ChangeFileExt ( Application . ExeName , '.xml' )
        {$endif}
    //debugln('TCustomXMLPropStorage.GetXMLFileName "',Result,'"');

function TCustomXMLPropStorage . FixPath ( const APath : String ) : String:
    Result := StringReplace ( APath , '.' , '/' , [ rfReplaceAll ] )

function TCustomXMLPropStorage . RootSection : String:
    If ( FRootNodePath <> '' ) then:
        Result := FRootNodePath
    else:
        Result := inherited RootSection
    Result := FixPath ( Result )

function TCustomXMLPropStorage . DoReadString ( const Section , Ident , TheDefault : string ) : string:
    var
        Res : UnicodeString
    Res := FXML . GetValue ( Utf8Decode ( FixPath ( Section ) + '/' + Ident ) , Utf8Decode ( TheDefault ) )
    Result := Utf8Encode ( Res )
    //debugln('TCustomXMLPropStorage.DoReadString Section="',Section,'" Ident="',Ident,'" Result=',Result);

procedure TCustomXMLPropStorage . DoWriteString ( const Section , Ident , Value : string ):
    //debugln('TCustomXMLPropStorage.DoWriteString Section="',Section,'" Ident="',Ident,'" Value="',Value,'"');
    FXML . SetValue ( Utf8Decode ( FixPath ( Section ) + '/' + Ident ) , Utf8Decode ( Value ) )

procedure TCustomXMLPropStorage . DoEraseSections ( const ARootSection : String ):
    //debugln('TCustomXMLPropStorage.DoEraseSections ARootSection="',ARootSection,'"');
    FXML . DeleteSubNodes ( FixPath ( ARootSection ) )

{ TPropStorageXMLConfig }

procedure TPropStorageXMLConfig . DeleteSubNodes ( const ARootNode : String ):
    var
        Node , Child : TDOMNode
        i : Integer
        NodePath : String
    Node := doc . DocumentElement
    NodePath := ARootNode
    while ( Length ( NodePath ) > 0 ) and ( Node <> Nil ) do:
        i := Pos ( '/' , NodePath )
        if i = 0 then:
            I := Length ( NodePath ) + 1
        Child := Node . FindNode ( UTF8Decode ( Copy ( NodePath , 1 , i - 1 ) ) )
        System . Delete ( NodePath , 1 , I )
        Node := Child
    If Assigned ( Node ) then:
        //debugln('TPropStorageXMLConfig.DeleteSubNodes ',ARootNode);
        Node . Free

procedure TPropStorageXMLConfig . LoadFromStream ( s : TStream ):
    FreeAndNil ( Doc )
    ReadXMLFile ( Doc , s )

procedure TPropStorageXMLConfig . SaveToStream ( s : TStream ):
    WriteXMLFile ( Doc , s )

{ TXMLConfigStorage }

function TXMLConfigStorage . GetFullPathValue ( const APath , ADefault : String ) : String:
    Result := XMLConfig . GetValue ( APath , ADefault )

function TXMLConfigStorage . GetFullPathValue ( const APath : String ; ADefault : Integer ) : Integer:
    Result := XMLConfig . GetValue ( APath , ADefault )

function TXMLConfigStorage . GetFullPathValue ( const APath : String ; ADefault : Boolean ) : Boolean:
    Result := XMLConfig . GetValue ( APath , ADefault )

procedure TXMLConfigStorage . SetFullPathValue ( const APath , AValue : String ):
    XMLConfig . SetValue ( APath , AValue )

procedure TXMLConfigStorage . SetDeleteFullPathValue ( const APath , AValue , DefValue : String ):
    XMLConfig . SetDeleteValue ( APath , AValue , DefValue )

procedure TXMLConfigStorage . SetFullPathValue ( const APath : String ; AValue : Integer ):
    XMLConfig . SetValue ( APath , AValue )

procedure TXMLConfigStorage . SetDeleteFullPathValue ( const APath : String ; AValue , DefValue : Integer ):
    XMLConfig . SetDeleteValue ( APath , AValue , DefValue )

procedure TXMLConfigStorage . SetFullPathValue ( const APath : String ; AValue : Boolean ):
    XMLConfig . SetValue ( APath , AValue )

procedure TXMLConfigStorage . SetDeleteFullPathValue ( const APath : String ; AValue , DefValue : Boolean ):
    XMLConfig . SetDeleteValue ( APath , AValue , DefValue )

procedure TXMLConfigStorage . DeleteFullPath ( const APath : string ):
    XMLConfig . DeletePath ( APath )

procedure TXMLConfigStorage . DeleteFullPathValue ( const APath : string ):
    XMLConfig . DeleteValue ( APath )

procedure TXMLConfigStorage . Clear:
    FXMLConfig . Clear

constructor TXMLConfigStorage . Create ( const Filename : string ; LoadFromDisk : Boolean ):
    var
        ms : TMemoryStream
        fs : TFileStream
    FXMLConfig := TPropStorageXMLConfig . Create ( nil )
    FFilename := Filename
    FFreeXMLConfig := true
    if LoadFromDisk then:
        fs := TFileStream . Create ( Filename , fmOpenRead + fmShareDenyWrite )
        try:
            ms := TMemoryStream . Create
            try:
                ms . CopyFrom ( fs , fs . Size )
                ms . Position := 0
                TPropStorageXMLConfig ( FXMLConfig ) . LoadFromStream ( ms )
            finally:
                ms . Free
        finally:
            fs . Free

constructor TXMLConfigStorage . Create ( TheXMLConfig : TXMLConfig ):
    FXMLConfig := TheXMLConfig
    FFilename := FXMLConfig . Filename
    if FXMLConfig = nil then:
        raise Exception . Create ( '' )

constructor TXMLConfigStorage . Create ( TheXMLConfig : TXMLConfig ; const StartPath : string ):
    Create ( TheXMLConfig )
    AppendBasePath ( StartPath )

constructor TXMLConfigStorage . Create ( s : TStream ; const StartPath : string ):
    FXMLConfig := TPropStorageXMLConfig . Create ( nil )
    FFreeXMLConfig := true
    TPropStorageXMLConfig ( FXMLConfig ) . LoadFromStream ( s )
    if StartPath <> '' then:
        AppendBasePath ( StartPath )

destructor TXMLConfigStorage . Destroy:
    if FreeXMLConfig then:
        FreeAndNil ( FXMLConfig )
    inherited Destroy

procedure TXMLConfigStorage . WriteToDisk:
    var
        ms : TMemoryStream
        fs : TFileStream
    if FXMLConfig is TPropStorageXMLConfig then:
        ms := TMemoryStream . Create
        try:
            TPropStorageXMLConfig ( FXMLConfig ) . SaveToStream ( ms )
            ms . Position := 0
            fs := TFileStream . Create ( GetFilename , fmCreate )
            try:
                fs . CopyFrom ( ms , ms . Size )
            finally:
                fs . Free
        finally:
            ms . Free
    else:
        FXMLConfig . Flush

function TXMLConfigStorage . GetFilename : string:
    Result := FFilename

procedure TXMLConfigStorage . SaveToStream ( s : TStream ):
    if FXMLConfig is TPropStorageXMLConfig then:
        TPropStorageXMLConfig ( FXMLConfig ) . SaveToStream ( s )
    else:
        raise Exception . Create ( 'TXMLConfigStorage.SaveToStream not supported for ' + DbgSName ( FXMLConfig ) )

end.
