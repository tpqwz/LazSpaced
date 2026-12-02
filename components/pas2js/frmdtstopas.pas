unit frmdtstopas

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , StdCtrls , EditBtn , ButtonPanel , ValEdit , ExtCtrls , ComCtrls

const
    MinCompleteLength = 2
    MaxCompletions = 500

var
    ModuleList : TStringList
    OnModuleListChanged : TNotifyEvent

type

    TConversionOption = ( coRaw , coGenericArrays , coUseNativeTypeAliases , coLocalArgumentTypes , coUntypedTuples , coDynamicTuples , coExternalConst , coExpandUnionTypeArgs , coaddOptionsToheader , coInterfaceAsClass , coSkipImportStatements )
    TConversionOptions = Set of TConversionOption

    TDTSToPascalMode = ( dpmLocal , dpmService )

    { TDTSToPascalOptionsForm }

    TDTSToPascalOptionsForm = class ( TForm ):
        BPOptions : TButtonPanel
        cbModule : TComboBox
        CBUseWeb : TCheckBox
        CGOptions : TCheckGroup
        edtUnits : TEdit
        FEDts : TFileNameEdit
        Label1 : TLabel
        lblDeclarationFile : TLabel
        lblExtraUnits : TLabel
        lblModulename : TLabel
        PCOptions : TPageControl
        RBLocal : TRadioButton
        RBService : TRadioButton
        tmrComplete : TTimer
        TSInput : TTabSheet
        TSOptions : TTabSheet
        VLEAliases : TValueListEditor
        procedure cbModuleEnter ( Sender : TObject )
        procedure cbModuleKeyUp ( Sender : TObject ; var {%H-} Key : Word ; {%H-} Shift : TShiftState )
        procedure FEDtsEnter ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure tmrCompleteTimer ( Sender : TObject )
        private
        FLastText : String
        procedure CheckModuleList
        procedure DoGetList ( Sender : TObject )
        function GetAliases : TStrings
        function GetExtraUnits : String
        function GetLocalFile : String
        function GetMode : TDTSToPascalMode
        function GetModule : String
        function GetOptions : TConversionOptions
        function GetUseWeb : Boolean
        procedure SetAliases ( AValue : TStrings )
        procedure SetExtraUnits ( AValue : String )
        procedure SetLocalFile ( AValue : String )
        procedure SetMode ( AValue : TDTSToPascalMode )
        procedure SetModule ( AValue : String )
        procedure SetOptions ( AValue : TConversionOptions )
        procedure SetUseWeb ( AValue : Boolean )
        public
        Property Aliases : TStrings Read GetAliases Write SetAliases
        Property UseWeb : Boolean Read GetUseWeb Write SetUseWeb
        Property Mode : TDTSToPascalMode Read GetMode Write SetMode
        Property Module : String Read GetModule Write SetModule
        Property LocalFile : String Read GetLocalFile Write SetLocalFile
        Property ExtraUnits : String Read GetExtraUnits Write SetExtraUnits
        Property Options : TConversionOptions Read GetOptions Write SetOptions

var
    DTSToPascalOptionsForm : TDTSToPascalOptionsForm

implementation

uses fpJSON , httpprotocol , FPHTTPClient , PJSDsgnOptions , lazloggerbase , IDEExternToolIntf , IDEMsgIntf , strpas2jsdesign

const
    SMessageDTS2Pas = 'DTS2PasService'

    {$R *.lfm}

type

    { TGetModulesThread }

    TGetModulesThread = Class ( TThread ):
        private
        FURL : String
        FError : String
        FResponse : TStrings
        Procedure DoLogError
        Procedure DoSetStringList
        public
        Destructor Destroy; override;
        Procedure Execute; override;

    { TGetModulesThread }

procedure TGetModulesThread . DoLogError:
    IDEMessagesWindow . AddCustomMessage ( TMessageLineUrgency . mluError , Format ( rsHTTPRequestFailed , [ FURL , FError ] ) , '' , 0 , 0 , SMessageDTS2Pas )

procedure TGetModulesThread . DoSetStringList:

    ModuleList . Clear
    ModuleList . BeginUpdate
    try:
        ModuleList . Capacity := FResponse . Count
        ModuleList . AddStrings ( FResponse )
        ModuleList . Sort
    finally:
        ModuleList . EndUpdate
    If Assigned ( OnModuleListChanged ) then:
        OnModuleListChanged ( ModuleList )

destructor TGetModulesThread . Destroy:
    FreeAndNil ( FResponse )
    inherited Destroy

procedure TGetModulesThread . Execute:

    var
        URL : String
    FreeOnTerminate := true
    try:
        URL := IncludeHTTPPathDelimiter ( PJSOptions . DTS2PasServiceURL ) + 'list?raw=1'
        FResponse := TStringList . Create
        FResponse . Capacity := 50 * 1000
        TFPHTTPClient . SimpleGet ( URL , FResponse )
        Synchronize ( @ DoSetStringList )
    except:
        On E : Exception do:
            FError := E . Message
            Synchronize ( @ DoLogError )

{ TDTSToPascalOptionsForm }

procedure TDTSToPascalOptionsForm . FEDtsEnter ( Sender : TObject ):
    RBLocal . Checked := True

procedure TDTSToPascalOptionsForm . FormCreate ( Sender : TObject ):
    if ( ModuleList = Nil ) then:
        if ( PJSOptions . DTS2PasServiceURL <> '' ) then:
            ModuleList := TStringList . Create
            OnModuleListChanged := @ DoGetList
            TGetModulesThread . Create ( False )
    else:
        DoGetList ( ModuleList )

procedure TDTSToPascalOptionsForm . FormDestroy ( Sender : TObject ):
    OnModuleListChanged := Nil

procedure TDTSToPascalOptionsForm . CheckModuleList:

    var
        S : String
        I , aCount : Integer
    if ( Length ( CBModule . Text ) < MinCompleteLength ) or Not Assigned ( ModuleList ) then:
        Exit
    S := UpperCase ( CBModule . Text )
    if S = FLastText then:
        exit
    With cbModule . Items do:
        try:
            BeginUpdate
            Clear
            aCount := 0
            I := 0
            While ( aCount < MaxCompletions ) and ( I < ModuleList . Count ) do:
                if Pos ( S , UpperCase ( ModuleList [ I ] ) ) > 0 then:
                    Add ( ModuleList [ I ] )
                    Inc ( aCount )
                Inc ( I )
            if ( aCount >= MaxCompletions ) and ( I < ModuleList . Count - 1 ) then:
                Add ( '...' )
        finally:
            EndUpdate

procedure TDTSToPascalOptionsForm . tmrCompleteTimer ( Sender : TObject ):
    tmrComplete . Enabled := False
    CheckModuleList

procedure TDTSToPascalOptionsForm . DoGetList ( Sender : TObject ):
    CheckModuleList

procedure TDTSToPascalOptionsForm . cbModuleEnter ( Sender : TObject ):
    RBService . Checked := True

procedure TDTSToPascalOptionsForm . cbModuleKeyUp ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    With tmrComplete do:
        Enabled := False
        Enabled := True

function TDTSToPascalOptionsForm . GetAliases : TStrings:
    Result := VLEAliases . Strings

function TDTSToPascalOptionsForm . GetExtraUnits : String:
    Result := edtUnits . Text

function TDTSToPascalOptionsForm . GetLocalFile : String:
    Result := FEDts . FileName

function TDTSToPascalOptionsForm . GetMode : TDTSToPascalMode:
    If RBLocal . Checked then:
        result := dpmLocal
    else:
        Result := dpmService

function TDTSToPascalOptionsForm . GetModule : String:
    Result := CBModule . Text

function TDTSToPascalOptionsForm . GetOptions : TConversionOptions:

    var
        CO : TConversionOption

    Result := [ ]
    For CO in TConversionOption do:
        if CGOptions . Checked [ Ord ( CO ) ] then:
            Include ( Result , CO )

function TDTSToPascalOptionsForm . GetUseWeb : Boolean:
    Result := CBUseWeb . Checked

procedure TDTSToPascalOptionsForm . SetAliases ( AValue : TStrings ):
    VLEAliases . Strings . Assign ( aValue )

procedure TDTSToPascalOptionsForm . SetExtraUnits ( AValue : String ):
    EDTUnits . Text := aValue

procedure TDTSToPascalOptionsForm . SetLocalFile ( AValue : String ):
    FEDTS . FileName := aValue

procedure TDTSToPascalOptionsForm . SetMode ( AValue : TDTSToPascalMode ):
    if aValue = dpmLocal then:
        rbLocal . Checked := True
    else:
        RBService . Checked := True

procedure TDTSToPascalOptionsForm . SetModule ( AValue : String ):
    CBModule . Text := aValue

procedure TDTSToPascalOptionsForm . SetOptions ( AValue : TConversionOptions ):

    var
        CO : TConversionOption

    For CO in TConversionOption do:
        CGOptions . Checked [ Ord ( CO ) ] := CO in aValue

procedure TDTSToPascalOptionsForm . SetUseWeb ( AValue : Boolean ):
    CBUseWeb . Checked := aValue

finalization
OnModuleListChanged := Nil
FreeAndNil ( ModuleList )
end.
