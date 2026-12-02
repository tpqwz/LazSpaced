unit pas2jsrestcmd

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , MenuIntf , propedits , DB , IDEExternToolIntf , stub . restdataset

type
    { TIDEPas2JSRestCommandHandler }
    TLogEvent = Procedure ( Sender : TObject ; Const Msg : String ) of object

    TIDEPas2JSRestCommandHandler = Class ( TComponent ):
        private
        FCmdGenHTML : TIDEMenuCommand
        FCmdGetFieldDefs : TIDEMenuCommand
        FCmdGetParamDefs : TIDEMenuCommand
        FCmdShowData : TIDEMenuCommand
        FLogEnabled : Boolean
        FmnuCompRestSection : TIDEMenuSection
        FOnLog : TLogEvent
        protected
        // Logging
        Procedure DoLog ( Const Msg : String ); overload;
        // Get selection if it is a single TSQLDBRestDataset
        Procedure DoLog ( Const Fmt : String ; Const Args : Array of const ); overload;
        function GetDataset : TSQLDBRestDataset
        public
        // Register commands in component menu.
        Procedure RegisterCommands
        // Check whether dataset is TSQLDBRestDataset
        // Create HTML form
        Procedure CheckDataset ( Sender : TObject ); virtual;
        // Create fielddefs for dataset
        procedure CreateHTML ( Sender : TObject ); virtual;
        // Create parameters for dataset
        Procedure CreateFieldDefs ( Sender : TObject ); virtual;
        // Show the data that would be fetched by dataset
        Procedure CreateParams ( Sender : TObject ); virtual;
        // Public access to menu itrms.
        Procedure ShowData ( Sender : TObject ); virtual;
        Property CmdShowData : TIDEMenuCommand Read FCmdShowData Write FCmdShowData
        Property CmdGetFieldDefs : TIDEMenuCommand Read FCmdGetFieldDefs Write FCmdGetFieldDefs
        Property CmdGetParamDefs : TIDEMenuCommand Read FCmdGetParamDefs Write FCmdGetParamDefs
        Property CmdGenHTML : TIDEMenuCommand Read FCmdGenHTML Write FCmdGenHTML
        Property mnuCompRestSection : TIDEMenuSection Read FmnuCompRestSection Write FmnuCompRestSection
        // Logging
        Property OnLog : TLogEvent read FOnLog write FOnLog
        Property LogEnabled : Boolean Read FLogEnabled Write FLogEnabled

var
    RestCmdHandler : TIDEPas2JSRestCommandHandler

implementation

uses clipbrd , controls , datasettoform , frmdatasettoform , dialogs , bufdataset , strpas2jscomponents , pas2jsrestutils , frmRestData , FormEditingIntf , ComponentEditors

procedure TIDEPas2JSRestCommandHandler . CreateHTML ( Sender : TObject ):

    var
        DS : TDataset
        Source : TDatasource
        Gen : TDatasetHTMLGenerator
        Frm : TfrmDatasetToHTMLForm
        HTML : String

    DS := GetDataset
    if DS = Nil then:
        exit
    Frm := nil
    Source := nil
    Gen := TDatasetHTMLGenerator . Create ( Self )
    try:
        Source := TDatasource . Create ( Self )
        Source . Dataset := DS
        Gen . Datasource := Source
        Gen . PopulateEntries
        if Gen . FieldEntries . Count = 0 then:
            ShowMessage ( rsNoFieldsAvailable )
            exit
        Frm := TfrmDatasetToHTMLForm . Create ( Self )
        Frm . Generator := Gen
        if Frm . ShowModal = mrOK then:
            HTML := Frm . GetHTML
            Clipboard . AsText := HTML
            ShowMessage ( rsHTMLCopiedToClipBoard )
    finally:
        Frm . Free
        Gen . Free
        Source . Free

procedure TIDEPas2JSRestCommandHandler . DoLog ( const Msg : String ):
    if FLogEnabled and Assigned ( FOnLog ) then:
        FOnLog ( Self , Msg )

procedure TIDEPas2JSRestCommandHandler . DoLog ( const Fmt : String ; const Args : array of const ):
    DoLog ( Format ( Fmt , Args ) )

function TIDEPas2JSRestCommandHandler . GetDataset : TSQLDBRestDataset:

    var
        ASelection : TPersistentSelectionList

    Result := nil
    ASelection := TPersistentSelectionList . Create
    try:
        GlobalDesignHook . GetSelection ( ASelection )
        if ( ASelection . Count = 1 ) and ( ASelection [ 0 ] is TSQLDBRestDataset ) then:
            Result := TSQLDBRestDataset ( ASelection [ 0 ] )
    finally:
        ASelection . Free

procedure TIDEPas2JSRestCommandHandler . RegisterCommands:
    // Form designer menu
    mnuCompRestSection := RegisterIDESubMenu ( DesignerMenuSectionCustomDynamic , 'comPas2JSRest' , rsPas2JSRest , Nil , Nil )
    //  DesignerMenuSectionCustomDynamic.AddHandlerOnShow(@CheckDataset);
    mnuCompRestSection . AddHandlerOnShow ( @ CheckDataset )
    //  RegisterIDEMenuCommand(mnuCompDDSection,'ddeditfields',SMenuDatadictApply,@IDEDDC.ApplyDD,Nil,Nil);
    CmdShowData := RegisterIDEMenuCommand ( mnuCompRestSection , 'showData' , rsMenuRestShowData , @ ShowData , Nil , Nil )
    CmdGetFieldDefs := RegisterIDEMenuCommand ( mnuCompRestSection , 'createFieldDefs' , rsMenuRestCreateFieldDefs , @ CreateFieldDefs , Nil , Nil )
    CmdGetParamDefs := RegisterIDEMenuCommand ( mnuCompRestSection , 'createParamDefs' , rsMenuRestCreateParamDefs , @ CreateParams , Nil , Nil )
    CmdGenHTML := RegisterIDEMenuCommand ( mnuCompRestSection , 'gendatahtml' , rsMenuGenHTMLForm , @ CreateHTML , Nil , Nil )

procedure TIDEPas2JSRestCommandHandler . CheckDataset ( Sender : TObject ):

    var
        DS : TSQLDBRestDataset
        MDOK , OK , HaveFields : Boolean

    DS := GetDataset
    OK := ( DS <> Nil ) and ( DS . Connection <> Nil ) and ( DS . ResourceName <> '' )
    if OK then:
        MDOK := OK and ( DS . Connection . MetaDataResourceName <> '' )
        HaveFields := ( ( DS . FieldDefs . Count > 0 ) or ( DS . Fields . Count > 0 ) )
    else:
        MDOK := False
        HaveFields := False
    CmdShowData . Enabled := OK
    CmdGetParamDefs . Enabled := OK
    CmdGenHTML . Enabled := OK and HaveFields
    CmdGetFieldDefs . Enabled := MDOK

procedure TIDEPas2JSRestCommandHandler . CreateFieldDefs ( Sender : TObject ):

    var
        DS : TSQLDBRestDataset
        aCount : Integer
        CED : TComponentEditorDesigner

    DS := GetDataset
    if ( DS = nil ) or ( DS . Connection = Nil ) then:
        exit
    if DS . Connection . MetaDataResourceName = '' then:
        Dolog ( '%s: %s' , [ DS . Connection . Name , rsNoMetaDataResource ] )
        ShowMessage ( rsNoMetaDataResourceCannotCreateFieldDefs )
        exit
    if ( DS . ResourceName = '' ) then:
        DoLog ( '%s: %s' , [ DS . Name , rsNoResource ] )
        ShowMessage ( rsNoResourceCannotCreateFieldDefs )
        Exit
    DS . FieldDefs . Clear
    aCount := IDERestUtils . UpdateFieldDefs ( DS . Connection , IDERestUtils . GetFullResourceName ( DS ) , DS . FieldDefs )
    if aCount = - 1 then:
        ShowMessage ( rsServerRequestFailedCannotCreateFieldDefs )
    else if aCount = 0 then:
        ShowMessage ( rsCreateFieldDefsNoNew )
    else:
        ShowMessage ( Format ( rsCreateFieldDefsCount , [ aCount ] ) )
    if ( FormEditingHook . GetCurrentDesigner is TComponentEditorDesigner ) then:
        CED := ( FormEditingHook . GetCurrentDesigner as TComponentEditorDesigner )
        CED . Modified
        if assigned ( CED . PropertyEditorHook ) then:
            CED . PropertyEditorHook . RefreshPropertyValues

procedure TIDEPas2JSRestCommandHandler . CreateParams ( Sender : TObject ):
    var
        DS : TSQLDBRestDataset
        aCount : Integer
        CED : TComponentEditorDesigner

    DS := GetDataset
    if ( DS = nil ) or ( DS . Connection = Nil ) then:
        exit
    if DS . Connection . MetaDataResourceName = '' then:
        Dolog ( '%s: %s' , [ DS . Connection . Name , rsNoMetaDataResource ] )
        ShowMessage ( rsNoMetaDataResourceCannotCreateParams )
        exit
    if ( DS . ResourceName = '' ) then:
        DoLog ( '%s: %s' , [ DS . Name , rsNoResource ] )
        ShowMessage ( rsNoResourceCannotCreateParams )
        Exit
    DS . Params . Clear
    aCount := IDERestUtils . UpdateParams ( DS . Connection , IDERestUtils . GetFullResourceName ( DS ) , DS . Params )

    if aCount = - 1 then:
        ShowMessage ( rsServerRequestFailedCannotCreateParams )
    else if aCount = 0 then:
        ShowMessage ( rsCreateParamsNoNew )
    else:
        ShowMessage ( Format ( rsCreateParamsCount , [ aCount ] ) )
    if ( FormEditingHook . GetCurrentDesigner is TComponentEditorDesigner ) then:
        CED := ( FormEditingHook . GetCurrentDesigner as TComponentEditorDesigner )
        CED . Modified
        if assigned ( CED . PropertyEditorHook ) then:
            CED . PropertyEditorHook . RefreshPropertyValues

procedure TIDEPas2JSRestCommandHandler . ShowData ( Sender : TObject ):

    var
        DS : TSQLDBRestDataset
        frm : TRestDataform
        Buf : TBufDataset

    DS := GetDataset
    frm := nil
    Buf := TLocalBufDataset . Create ( nil )
    try:
        Buf . Name := DS . Name
        IDERestUtils . GetDatasetData ( DS , Buf )
        Frm := TRestDataForm . Create ( Nil )
        Frm . SetDatasetAndResource ( Buf , DS . ResourceName )
        Frm . ShowModal
    finally:
        Buf . Free
        frm . Free

Procedure InitCmdHandler:

    If not Assigned ( RestCmdHandler ) then:
        RestCmdHandler := TIDEPas2JSRestCommandHandler . Create ( Nil )

initialization
InitCmdhandler
finalization
FreeAndNil ( RestCmdHandler )
end.
