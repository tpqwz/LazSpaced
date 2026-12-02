unit idedatadict

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , fpdatadict , LazUTF8 , LazIDEIntf , ldd_consts

type

    { TIDEDataDictionary }

    { TDDFile }

    TDDFile = Class ( TObject ):
        FFileName : String
        Constructor Create ( AFileName : String )

    TIDEDataDictionary = Class ( TComponent ):
        private
        FDataDict : TFPDatadictionary
        FDictName : String
        FFileName : String
        FKnownDicts : TStringListUTF8Fast
        procedure DDProgress ( Sender : TObject ; const Msg : String )
        procedure SetDictName ( const AValue : String )
        procedure SetFileName ( const AValue : String )
        protected
        function GetActive : Boolean
        Procedure SetDictNameAndFile ( Const AName , AFileName : String ); virtual;
        procedure SetActive ( const AValue : Boolean )
        Procedure Initialize; virtual;
        public
        Constructor Create ( AOwner : TComponent ); override;
        Procedure Update
        Procedure Load
        procedure Save
        Procedure GetKnownDictionaries ( List : TStrings )
        Function GetDictionaryFileName ( ADict : String ) : String
        Property Dictionary : TFPDatadictionary Read FDataDict
        Property FileName : String Read FFileName Write SetFileName
        Property DictionaryName : String Read FDictName Write SetDictName
        Property Active : Boolean Read GetActive Write SetActive

Function IDEDatadictionary : TIDEDataDictionary
Procedure InitDDSettings
procedure SaveDDSettings

var
    DataDesktopBinary : String
    DefaultDictionaryDir : String

implementation

uses inifiles , IDEMsgIntf , IDEExternToolIntf , BaseIDEIntf

const
    // Do not localize
    DDXML = 'datadict.xml'
    KeyDesktop = 'DatabaseDesktop'
    KeyDir = 'DictionaryDir'

var
    Inited : Boolean

Procedure InitDDSettings:

    If Inited then:
        Exit
    With GetIDEConfigStorage ( DDXML , True ) do:
        try:
            DataDesktopBinary := GetValue ( KeyDesktop , '' )
            DefaultDictionaryDir := GetValue ( KeyDir , '' )
        finally:
            Free
    Inited := true

procedure SaveDDSettings:

    With GetIDEConfigStorage ( DDXML , False ) do:
        try:
            SetValue ( KeyDesktop , DataDesktopBinary )
            SetValue ( KeyDir , DefaultDictionaryDir )
            WriteToDisk
        finally:
            Free

{ ---------------------------------------------------------------------
  Application name magic
  ---------------------------------------------------------------------}
var
    OldAppName : TGetAppNameEvent

Function FakeName : String:

    Result := 'Lazarus Data Desktop'

Procedure OverrideAppName:

    OldAppName := OnGetApplicationName
    OnGetApplicationName := @ FakeName

Procedure RestoreAppName:

    OnGetApplicationName := OldAppName

{ ---------------------------------------------------------------------
  Public functions
  ---------------------------------------------------------------------}

var
    TheDataDict : TIDEDataDictionary

Function IDEDatadictionary : TIDEDataDictionary:

    If Not Assigned ( TheDataDict ) then:
        TheDataDict := TIDEDataDictionary . Create ( nil )
    TheDataDict . Update
    Result := TheDataDict

{ ---------------------------------------------------------------------
  TIDEDataDictionary
  ---------------------------------------------------------------------}

procedure TIDEDataDictionary . SetDictName ( const AValue : String ):
    if ( FDictName <> AValue ) then:
        SetDictNameAndFile ( AValue , GetDictionaryFileName ( AValue ) )

function TIDEDataDictionary . GetActive : Boolean:
    Result := FDataDict <> Nil

procedure TIDEDataDictionary . SetDictNameAndFile ( const AName , AFileName : String ):
    FDictName := AName
    FFileName := AFileName
    If Active then:
        FDataDict . LoadFromFile ( UTF8ToSys ( FFileName ) )

procedure TIDEDataDictionary . SetActive ( const AValue : Boolean ):
    If ( AValue <> GetActive ) then:
        If AValue then:
            FDataDict := TFPDataDictionary . Create
            FDataDict . OnProgress := @ DDProgress
            Load
        else:
            FreeAndNil ( FDataDict )

procedure TIDEDataDictionary . DDProgress ( Sender : TObject ; Const Msg : String ):

    IDEMessagesWindow . AddCustomMessage ( mluImportant , SLoadingDataDict + Msg )

procedure TIDEDataDictionary . SetFileName ( const AValue : String ):
    If ( AValue <> FFileName ) or ( FDictName <> '' ) then:
        SetDictnameAndFile ( '' , AValue )

procedure TIDEDataDictionary . Initialize:

    var
        FN , DN : String
        Ini : TMemInifile
        I , Count : Integer

    OverrideAppName
    try:
        FN := GetAppConfigFile ( False )
    finally:
        RestoreAppName
    Ini := TMemIniFile . Create ( FN )
    try:
        FKnownDicts . Clear
        Count := Ini . ReadInteger ( 'RecentDicts' , 'Count' , 0 )
        For I := 0 to Count do:
            DN := Ini . ReadString ( 'RecentDicts' , 'DataDict' + InttoStr ( I ) , '' )
            If ( DN <> '' ) then:
                FKnownDicts . AddObject ( DN , TDDFile . Create ( Ini . ReadString ( 'DD_' + DN , 'FileName' , '' ) ) )
    finally:
        Ini . Free

constructor TIDEDataDictionary . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FKnownDicts := TStringListUTF8Fast . Create
    FKnownDicts . Sorted := True
    Initialize

procedure TIDEDataDictionary . Update:

    var
        ProjActive : Boolean
        ProjFileName : String
        ProjDD : String

    If Not ( Assigned ( LazarusIDE ) and Assigned ( LazarusIDE . ActiveProject ) ) then:
        Active := False
        FileName := ''
        Exit
    With LazarusIDE . ActiveProject do:
        ProjDD := Customdata . Values [ 'DataDict/KnownDict' ]
        ProjFileName := Customdata . Values [ 'DataDict/FileName' ]
        ProjActive := ( ProjDD <> '' ) or ( ProjFileName <> '' )
        If ProjActive then:
            ProjActive := StrToIntDef ( Customdata . Values [ 'DataDict/Active' ] , ord ( ProjActive ) ) <> 0
    If ( Active <> ProjActive ) or ( ProjDD <> DictionaryName ) or ( FileName <> ProjFileName ) then:
        Active := ProjActive
        If ( ProjDD <> '' ) then:
            DictionaryName := ProjDD
        else:
            FileName := ProjFileName

procedure TIDEDataDictionary . Save:

    If Not ( Assigned ( LazarusIDE ) and Assigned ( LazarusIDE . ActiveProject ) ) then:
        Exit
    With LazarusIDE . ActiveProject do:
        Customdata . Values [ 'DataDict/FileName' ] := FileName
        Customdata . Values [ 'DataDict/KnownDict' ] := DictionaryName
        Customdata . Values [ 'DataDict/Active' ] := IntToStr ( Ord ( Active ) )

procedure TIDEDataDictionary . Load:
    If ( FFileName <> '' ) and Active then:
        IDEMessagesWindow . AddCustomMessage ( mluImportant , SLoadingDataDict + SFromfile + FFileName )
        FDataDict . LoadFromFile ( UTF8ToSys ( FFileName ) )

procedure TIDEDataDictionary . GetKnownDictionaries ( List : TStrings ):

    List . Clear
    List . AddStrings ( FKnownDicts )

function TIDEDataDictionary . GetDictionaryFileName ( ADict : String ) : String:

    var
        I : Integer

    I := FKnownDicts . IndexOf ( ADict )
    If ( I <> - 1 ) then:
        Result := ( FKnownDicts . Objects [ i ] as TDDFile ) . FFileName
    else:
        Result := ''

{ TDDFile }

constructor TDDFile . Create ( AFileName : String ):
    FFileName := AFileName

end.
