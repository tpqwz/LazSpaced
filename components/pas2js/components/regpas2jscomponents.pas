unit regpas2jscomponents

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , ProjectIntf , PropEdits , ComponentEditors , fpjsondataset , dbpropedits , stub . htmlfragment , stub . htmlactions , stub . data . htmlactions , stub . restdataset , stub . webwidget , stub . bootstrapwidgets , stub . bootstraptablewidget , stub . bulmawidgets , stub . templateloader , stub . jsondataset , stub . dbwebwidget , stub . dbhtmlwidgets , stub . fprpcclient

type

    { TFileDescHTMLFragment }

    TFileDescHTMLFragment = class ( TFileDescPascalUnitWithResource ):
        public
        constructor Create; override;
        Class Function HTMLBaseDir : String
        Procedure CheckHTMLFile ( Sender : TObject ; aComponent : TComponent ; var aHTMLFile : String )
        function GetInterfaceUsesSection : string; override;
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;
        function GetImplementationSource ( const Filename , SourceName , ResourceName : string ) : string; override;

    { TStubRequirements }

    TSQLDBRestStubRequirements = Class ( TComponentRequirements ):
        public
        Procedure RequiredUnits ( Units : TStrings ); override;

    { THTMLElementActionListRequirements }

    THTMLElementActionListRequirements = Class ( TComponentRequirements ):
        public
        Procedure RequiredUnits ( Units : TStrings ); override;

    { TDBElementActionRequirements }

    TDBElementActionRequirements = Class ( TComponentRequirements ):
        public
        Procedure RequiredUnits ( Units : TStrings ); override;

    { THTMLBootstrapWidgetRequirements }

    THTMLBootstrapWidgetRequirements = Class ( TComponentRequirements ):
        public
        Procedure RequiredUnits ( Units : TStrings ); override;

    { TRTLTemplateLoaderRequirements }

    TRTLTemplateLoaderRequirements = Class ( TComponentRequirements ):
        public
        Procedure RequiredUnits ( Units : TStrings ); override;

    { TRTLTemplateLoaderRequirements }

    { TJSONDatasetRequirements }

    TJSONDatasetRequirements = Class ( TComponentRequirements ):
        public
        Procedure RequiredUnits ( Units : TStrings ); override;

    { TDBBootstrapTableWidgetRequirements }

    TDBBootstrapTableWidgetRequirements = Class ( TComponentRequirements ):
        public
        Procedure RequiredUnits ( Units : TStrings ); override;

    { TDBWebWidgetRequirements }

    TDBWebWidgetRequirements = Class ( TComponentRequirements ):
        public
        Procedure RequiredUnits ( Units : TStrings ); override;

    { TDBHTMLWebWidgetRequirements }

    TDBHTMLWebWidgetRequirements = Class ( TComponentRequirements ):
        public
        Procedure RequiredUnits ( Units : TStrings ); override;

    { TBulmaWidgetRequirements }

    TBulmaWidgetRequirements = Class ( TComponentRequirements ):
        public
        Procedure RequiredUnits ( Units : TStrings ); override;

    { TFPRPCClientRequirements }

    TFPRPCClientRequirements = Class ( TComponentRequirements ):
        public
        Procedure RequiredUnits ( Units : TStrings ); override;

    { TLogBridge }

    TLogBridge = Class ( TObject ):
        private
        FView : String
        public
        Procedure DoLog ( Sender : TObject ; Const Msg : String )
        Property View : String Read FView Write FView

procedure Register

implementation

// LCL/Lazarus
// Pas2jsDesign
// pas2jscomponents
uses IDEWindowIntf , controls , forms , dialogs , formeditingintf , lazideintf , idemsgintf , IDEExternToolIntf , Menuintf , pjscontroller , idehtmltools , frmHTMLActionsEditor , strpas2jscomponents , pas2jsrestutils , pas2jsrestcmd , p2jselementactions , pas2jscompedits

{$r pas2jsc_images.res}

var
    FragmentDescr : TFileDescHTMLFragment
    LogBridge : TLogBridge

Procedure RegisterRequirements:

    RegisterComponentRequirements ( TSQLDBRestConnection , TSQLDBRestStubRequirements )
    RegisterComponentRequirements ( TSQLDBRestDataset , TSQLDBRestStubRequirements )
    RegisterComponentRequirements ( THTMLElementActionList , THTMLElementActionListRequirements )
    RegisterComponentRequirements ( THTMLElementAction , THTMLElementActionListRequirements )
    RegisterComponentRequirements ( THTMLCustomElementAction , THTMLElementActionListRequirements )
    RegisterComponentRequirements ( TDBHTMLElementAction , TDBElementActionRequirements )
    RegisterComponentRequirements ( TDBHTMLInputElementAction , TDBElementActionRequirements )
    RegisterComponentRequirements ( TDBHTMLButtonElementAction , TDBElementActionRequirements )
    RegisterComponentRequirements ( TBootstrapModal , THTMLBootstrapWidgetRequirements )
    RegisterComponentRequirements ( TBootstrapToastWidget , THTMLBootstrapWidgetRequirements )
    RegisterComponentRequirements ( TBulmaModal , TBulmaWidgetRequirements )
    RegisterComponentRequirements ( TBulmaToastWidget , TBulmaWidgetRequirements )
    RegisterComponentRequirements ( TTemplateLoader , TRTLTemplateLoaderRequirements )
    RegisterComponentRequirements ( TLocalJSONDataset , TJSONDatasetRequirements )
    RegisterComponentRequirements ( TDBBootstrapTableWidget , TDBBootstrapTableWidgetRequirements )
    RegisterComponentRequirements ( TDBLoopTemplateWidget , TDBWebWidgetRequirements )
    RegisterComponentRequirements ( TDBSelectWidget , TDBHTMLWebWidgetRequirements )
    RegisterComponentRequirements ( TPas2jsRPCClient , TFPRPCClientRequirements )

Procedure RegisterStandardHTMLActions:

    RegisterPas2JSAction ( THTMLElementAction , rsStandardHTMLAction )
    RegisterPas2JSAction ( TDBHTMLElementAction , rsDBHTMLAction )
    RegisterPas2JSAction ( TDBHTMLInputElementAction , rsDBEditHTMLAction )
    RegisterPas2JSAction ( TDBHTMLButtonElementAction , rsDBButtonHTMLAction )

Procedure RegisterComponentEditors:

    RegisterComponentEditor ( THTMLElementActionList , THTMLElementActionListComponentEditor )
    RegisterComponentEditor ( TBootstrapModal , TBootstrapModalComponentEditor )
    RegisterComponentEditor ( TDBBootstrapTableWidget , TBootstrapTableWidgetComponentEditor )
    RegisterComponentEditor ( TPas2JSRPCClient , TPas2JSRPCClientComponentEditor )

Procedure RegisterPropertyEditors:

    RegisterPropertyEditor ( TypeInfo ( String ) , THTMLCustomElementAction , 'ElementID' , TElementIDPropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( String ) , TDBHTMLInputElementAction , 'FieldName' , TDBHTMLElementActionFieldProperty )
    RegisterPropertyEditor ( TypeInfo ( String ) , TCustomHTMLFragment , 'HTMLFileName' , THTMLFileNamePropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( String ) , TCustomHTMLFragment , 'ParentID' , TProjectElementIDPropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( String ) , TSQLDBRestDataset , 'ResourceName' , TSQLDBRestResourceNamePropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( String ) , TSQLDBRestDataset , 'DatabaseConnection' , TSQLDBRestDatabaseConnectionPropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( String ) , TBootstrapModal , 'ParentID' , TElementIDPropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( String ) , TBootstrapModal , 'ElementID' , TElementIDPropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( String ) , TDBBootstrapTableWidget , 'ElementID' , TElementIDPropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( String ) , TDBBootstrapTableWidget , 'ParentID' , TElementIDPropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( String ) , TReferenceItem , 'Selector' , TElementIDSelectorPropertyEditor )
    //  RegisterPropertyEditor(TypeInfo(String),TDBHTMLButtonElementAction,'ElementID',TElementIDPropertyEditor);
    RegisterPropertyEditor ( TypeInfo ( String ) , TBootstrapModal , 'Template' , TTemplatePropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( String ) , TBootstrapModal , 'TemplateName' , TBootstrapModalTemplateNamePropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( string ) , TBSTableColumn , 'FieldName' , TBSColumnFieldProperty )
    RegisterPropertyEditor ( TypeInfo ( string ) , TBSTableColumn , 'WidthUnits' , TWidthUnitsProperty )
    RegisterPropertyEditor ( TypeInfo ( string ) , TBSTableColumn , 'ButtonURLTarget' , TTargetProperty )
    //
    RegisterPropertyEditor ( TypeInfo ( String ) , TBulmaModal , 'ParentID' , TElementIDPropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( String ) , TBulmaModal , 'ElementID' , TElementIDPropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( String ) , TBulmaModal , 'Template' , TTemplatePropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( String ) , TBulmaToastWidget , 'Header' , TTemplatePropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( String ) , TBulmaToastWidget , 'Body' , TTemplatePropertyEditor )

    // Maybe make a THTMLFragmentString = type string
    // Same for ElementID/ParentID : TDOMIDString = type string
    RegisterPropertyEditor ( TypeInfo ( String ) , TCustomLoopTemplateWidget , 'HeaderTemplate' , THTMLFragmentPropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( String ) , TCustomLoopTemplateWidget , 'ItemTemplate' , THTMLFragmentPropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( String ) , TCustomLoopTemplateWidget , 'FooterTemplate' , THTMLFragmentPropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( String ) , TCustomLoopTemplateWidget , 'ParentID' , TElementIDPropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( String ) , TCustomLoopTemplateWidget , 'ElementID' , TElementIDPropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( String ) , TLoopTemplateGroup , 'HeaderTemplate' , THTMLFragmentPropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( String ) , TLoopTemplateGroup , 'FooterTemplate' , THTMLFragmentPropertyEditor )

    RegisterPropertyEditor ( TypeInfo ( string ) , TDBSelectWidget , 'ItemField' , TFieldProperty )
    RegisterPropertyEditor ( TypeInfo ( string ) , TDBSelectWidget , 'ValueField' , TFieldProperty )
    RegisterPropertyEditor ( TypeInfo ( string ) , TDBHTMLElementAction , 'FieldName' , TFieldProperty )
    RegisterPropertyEditor ( TypeInfo ( String ) , TDBSelectWidget , 'ParentID' , TElementIDPropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( String ) , TDBSelectWidget , 'ElementID' , TElementIDPropertyEditor )

procedure RegisterHTMLFragmentHandling:

    FragmentDescr := TFileDescHTMLFragment . Create
    RegisterProjectFileDescriptor ( FragmentDescr )
    HTMLTools . RegisterComponent2HTMLFileHandler ( THTMLFragment , @ FragmentDescr . CheckHTMLFile )
    FormEditingHook . RegisterDesignerBaseClass ( THTMLFragment )

procedure RegisterRESTHandling:

    LogBridge := TLogBridge . Create
    LogBridge . View := 'IDE REST utils'
    IDERestUtils . OnLog := @ LogBridge . DoLog
    IDERestUtils . LogEnabled := True
    IDERestUtils . ShowRaw := True
    // Main menu
    With RestCmdHandler do:
        OnLog := @ LogBridge . DoLog
        RegisterCommands

procedure Register:

    RegisterComponents ( 'Pas2js' , [ THTMLElementActionList , TBootstrapModal , TBootstrapToastWidget , TTemplateLoader , TPas2jsRPCClient ] )
    RegisterComponents ( 'Pas2js Bulma' , [ TBulmaModal , TBulmaToastWidget ] )
    RegisterComponents ( 'Pas2js Data Access' , [ TSQLDBRestConnection , TSQLDBRestDataset , TLocalJSONDataset ] )
    RegisterComponents ( 'Pas2js Data Controls' , [ TDBBootstrapTableWidget , TDBLoopTemplateWidget , TDBSelectWidget ] )
    RegisterClasses ( [ TJSONDateField , TJSONTimeField , TJSONDateTimeField ] )
    RegisterClasses ( [ THTMLCustomElementAction , THTMLElementAction , TDBHTMLElementAction , TDBHTMLInputElementAction , TDBHTMLButtonElementAction ] )
    RegisterNoIcon ( [ THTMLCustomElementAction , THTMLElementAction , TDBHTMLInputElementAction , TDBHTMLButtonElementAction ] )
    RegisterRequirements
    RegisterStandardHTMLActions
    RegisterComponentEditors
    RegisterPropertyEditors
    RegisterHTMLFragmentHandling
    RegisterRESTHandling

{ TFPRPCClientRequirements }

procedure TFPRPCClientRequirements . RequiredUnits ( Units : TStrings ):
    Units . text := 'fprpcclient'

{ TBulmaWidgetRequirements }

procedure TBulmaWidgetRequirements . RequiredUnits ( Units : TStrings ):
    Units . text := 'bulmawidgets'

{ TDBHTMLWebWidgetRequirements }

procedure TDBHTMLWebWidgetRequirements . RequiredUnits ( Units : TStrings ):
    Units . Clear
    Units . Add ( 'dbhtmlwidgets' )
    Units . Add ( 'webwidget' )

{ TDBWebWidgetRequirements }

procedure TDBWebWidgetRequirements . RequiredUnits ( Units : TStrings ):
    Units . Clear
    Units . Add ( 'dbwebwidget' )
    Units . Add ( 'webwidget' )

{ TDBBootstrapTableWidgetRequirements }

procedure TDBBootstrapTableWidgetRequirements . RequiredUnits ( Units : TStrings ):
    Units . Clear
    Units . Add ( 'bootstraptablewidget' )

{ TJSONDatasetRequirements }

procedure TJSONDatasetRequirements . RequiredUnits ( Units : TStrings ):
    Units . Clear
    Units . Add ( 'localjsondataset' )
    Units . Add ( 'jsondataset' )

{ TDBElementActionRequirements }

procedure TDBElementActionRequirements . RequiredUnits ( Units : TStrings ):
    Units . Clear
    Units . Add ( 'Data.HTMLActions' )
    Units . Add ( 'Rtl.HTMLActions' )

{ TFileDescHTMLFragment }

constructor TFileDescHTMLFragment . Create:
    inherited Create
    Name := 'HTML Module'
    ResourceClass := THTMLFragment
    UseCreateFormStatements := False

class function TFileDescHTMLFragment . HTMLBaseDir : String:
    Result := TIDEHTMLTools . HTMLBaseDir

procedure TFileDescHTMLFragment . CheckHTMLFile ( Sender : TObject ; aComponent : TComponent ; var aHTMLFile : String ):

    if aComponent is THTMLFragment then:
        aHTMLFile := THTMLFragment ( aComponent ) . HTMLFileName
        if ( aHTMLFile <> '' ) then:
            // If it is a relative filename, assume it is relative to project filename.
            if ExpandFileName ( aHTMLFile ) <> aHTMLFile then:
                aHTMLFile := IncludeTrailingPathDelimiter ( HTMLBaseDir ) + aHTMLFile
                if Not FileExists ( aHTMLFile ) then:
                    aHTMLFile := ''

function TFileDescHTMLFragment . GetInterfaceUsesSection : string:
    Result := 'SysUtils, Classes, htmlfragment'

function TFileDescHTMLFragment . GetLocalizedName : string:
    Result := rsHTMLFragment

function TFileDescHTMLFragment . GetLocalizedDescription : string:
    Result := rsHTMLFragmentDescr

function TFileDescHTMLFragment . GetImplementationSource ( const Filename , SourceName , ResourceName : string ) : string:
    Result := inherited GetImplementationSource ( Filename , SourceName , ResourceName )

{ TRTLTemplateLoaderRequirements }

procedure TRTLTemplateLoaderRequirements . RequiredUnits ( Units : TStrings ):
    Units . Text := 'Rtl.TemplateLoader'

{ THTMLBootstrapWidgetRequirements }

procedure THTMLBootstrapWidgetRequirements . RequiredUnits ( Units : TStrings ):
    Units . Text := 'bootstrapwidgets'

{ TLogBridge }

procedure TLogBridge . DoLog ( Sender : TObject ; const Msg : String ):
    IDEMessagesWindow . AddCustomMessage ( TMessageLineUrgency . mluProgress , Msg , '' , 0 , 0 , View )

{ THTMLElementActionListRequirements }

procedure THTMLElementActionListRequirements . RequiredUnits ( Units : TStrings ):
    Units . Text := 'Rtl.HTMLActions'

{ TSQLDBRestStubRequirements }

procedure TSQLDBRestStubRequirements . RequiredUnits ( Units : TStrings ):
    Units . Clear
    Units . Add ( 'sqldbrestdataset' )
    Units . Add ( 'jsondataset' )

initialization

finalization
LogBridge . Free
LogBridge := nil
end.
