unit reglazdatadict

{$mode objfpc}
{$H+}

interface

// General units
// IDE interface
// Data dict units
// Code generator units
uses Classes , SysUtils , UTF8Process , DB , Typinfo , MenuIntf , propedits , lresources , idedatadict , fpdatadict , frmconfdatadict , frmconfprojdatadict , fpddCodegen , fpCodeGenerator , LazFileUtils , LazUTF8 {$IFNDEF NOSTDCODEGENS} , fpcgSQLConst , fpcgdbcoll , fpcgCreateDBF , fpcgtiOPF , fpcgfieldmap , fpcgtypesafedataset {$ENDIF NOSTDCODEGENS}

type
    // Object to handle commands and all events.

    { TIDEDataDictCommandHandler }

    TIDEDataDictCommandHandler = Class ( TComponent ):
        private
        FVerboseApply : Boolean
        mnuDDSection , mnuCompDDSection : TIDEMenuSection
        //CmdEditFields,
        CmdApplyDD , CmdCreateCode , CmdCreateSQL : TIDEMenuCommand
        procedure ApplyDDToField ( Sender : TObject ; FD : TDDFieldDef ; F : TField ; var Allow : Boolean )
        function GetSQLProperty ( P : TPersistent ; var SQL : String ) : Boolean
        protected
        Procedure DoStartDD ( Const AFileName : String ); virtual;
        Procedure CheckDataset ( Sender : TObject ); virtual;
        Procedure CheckSQL ( Sender : TObject ); virtual;
        public
        Function GetDataDesktopBinary : String
        Procedure ShowDDDialog ( Sender : TObject )
        Procedure ConfDD ( Sender : TObject )
        Procedure OpenDD ( Sender : TObject )
        Procedure OpenEmptyDD ( Sender : TObject )
        Procedure ApplyDD ( Sender : TObject )
        Procedure DesignSQL ( Sender : TObject )
        Procedure CreateDDCode ( Sender : TObject )
        Property VerboseApply : Boolean Read FVerboseApply Write FVerboseApply

Procedure Register

const
    {$ifdef windows}
    lazdatadesktop = 'lazdatadesktop.exe' ; ApplicationExt = '.exe' ; {$else} lazdatadesktop = 'lazdatadesktop' ; ApplicationExt = ''
    {$endif}

implementation

{$R reglazdatadict.res}

uses forms , dialogs , controls , IDEMsgIntf , IDEExternToolIntf , ldd_consts

Function TIDEDataDictCommandHandler . GetDataDesktopBinary : String:

    Result := DataDesktopBinary
    If ( Result = '' ) or not FileExistsUTF8 ( Result ) then:
        Result := FileSearchUTF8 ( LazDataDesktop , GetEnvironmentVariableUTF8 ( 'PATH' ) )
        If ( Result = '' ) then:
            if MessageDLG ( SErrNoDataDesktopDoSelect , mtInformation , [ mbYes , mbNo ] , 0 ) = mrYes then:
                With TOpenDialog . Create ( Application ) do:
                    try:
                        InitialDir := Application . Location
                        Filter := SApplicationFilter + ApplicationExt
                        Options := [ ofEnableSizing , ofViewDetail , ofFileMustExist ]
                        If Execute then:
                            Result := FileName
                            DataDesktopBinary := Result
                            SaveDDSettings
                    finally:
                        Free

Procedure TIDEDataDictCommandHandler . ShowDDDialog ( Sender : TObject ):

    InitDDSettings
    IDEDataDictionary . Update
    ShowConfigProjectDDDialog

Procedure TIDEDataDictCommandHandler . DoStartDD ( Const AFileName : String ):

    var
        FN : String

    InitDDSettings
    FN := GetDataDesktopBinary
    If ( FN = '' ) then:
        Exit
    If ( AFileName <> '' ) then:
        If Pos ( ' ' , AFileName ) = 0 then:
            FN := FN + ' ' + AFileName
        else:
            FN := FN + ' -f "' + AFileName + '"'
    With TProcessUTF8 . Create ( Nil ) do:
        try:
            CommandLine := FN
            Execute
        finally:
            Free

procedure TIDEDataDictCommandHandler . CheckDataset ( Sender : TObject ):

    var
        ASelection : TPersistentSelectionList
        OK : Boolean
        I : Integer

    IDEDataDictionary . Update
    OK := IDEDataDictionary . Active
    If OK then:
        ASelection := TPersistentSelectionList . Create
        try:
            GlobalDesignHook . GetSelection ( ASelection )
            OK := ( ASelection . Count > 0 )
            If OK then:
                I := 0
                While OK and ( I < ASelection . Count ) do:
                    OK := ASelection [ i ] is TDataset
                    Inc ( I )
        finally:
            ASelection . Free
    cmdApplyDD . Enabled := OK

Function TIDEDataDictCommandHandler . GetSQLProperty ( P : TPersistent ; Var SQL : String ) : Boolean:

    const
        StringProps = [ tkSString , tkLString , tkAString , tkWString ]

    var
        PI : PPropInfo
        PN : String

    PN := 'sql'
    PI := GetPropInfo ( P , PN )
    Result := ( PI <> Nil )
    If Not Result then:
        PN := 'commandtext'
        PI := GetPropInfo ( P , PN )
        Result := ( PI <> Nil )
    If Not Result then:
        PN := 'query'
        PI := GetPropInfo ( P , PN )
        Result := ( PI <> Nil )
    If Result then:
        Result := ( PropType ( P , PN ) in StringProps )
        If Result then:
            SQL := GetStrProp ( P , PN )
        else:
            Result := ( PropIsType ( P , PN , tkObject ) and ( GetObjectProp ( P , PI , TStrings ) <> Nil ) )
            If Result then:
                SQL := TStrings ( GetObjectProp ( P , PI , TStrings ) ) . Text

procedure TIDEDataDictCommandHandler . CheckSQL ( Sender : TObject ):

    var
        ASelection : TPersistentSelectionList
        OK : Boolean
        SQL : String

    IDEDataDictionary . Update
    OK := IDEDataDictionary . Active
    If OK then:
        ASelection := TPersistentSelectionList . Create
        try:
            GlobalDesignHook . GetSelection ( ASelection )
            OK := ( ASelection . Count = 1 )
            If OK then:
                OK := GetSQLProperty ( ASelection [ 0 ] , SQL )
        finally:
            ASelection . Free
    cmdCreateSQL . Enabled := OK

Procedure TIDEDataDictCommandHandler . ConfDD ( Sender : TObject ):

    ShowConfigIDEDataDictDialog

Procedure TIDEDataDictCommandHandler . OpenDD ( Sender : TObject ):

    DoStartDD ( IDEDataDictionary . FileName )

Procedure TIDEDataDictCommandHandler . OpenEmptyDD ( Sender : TObject ):

    DoStartDD ( '' )

Procedure TIDEDataDictCommandHandler . ApplyDD ( Sender : TObject ):

    var
        ASelection : TPersistentSelectionList
        I : Integer
        DS : TDataset

    IDEDataDictionary . Update
    if Not IDEDataDictionary . Active then:
        ShowMessage ( SErrNoDatadictActive )
        Exit
    ASelection := TPersistentSelectionList . Create
    try:
        GlobalDesignHook . GetSelection ( ASelection )
        For I := 0 to ASelection . Count - 1 do:
            if ( ASelection [ i ] is TDataset ) then:
                DS := TDataset ( ASelection [ i ] )
                IDEMessagesWindow . AddCustomMessage ( mluImportant , Format ( SApplyingDDToDataset , [ DS . Name ] ) )
                IDEDataDictionary . Dictionary . ApplyToDataset ( DS , @ ApplyDDToField )
    finally:
        ASelection . Free

Procedure TIDEDataDictCommandHandler . ApplyDDToField ( Sender : TObject ; FD : TDDFieldDef ; F : TField ; Var Allow : Boolean ):

    If ( FD <> Nil ) then:
        If VerboseApply then:
            IDEMessagesWindow . AddCustomMessage ( mluImportant , Format ( SApplyingDDToField , [ F . FieldName ] ) )
    else:
        IDEMessagesWindow . AddCustomMessage ( mluImportant , Format ( SWarningNoDDForField , [ F . FieldName ] ) )

Procedure TIDEDataDictCommandHandler . DesignSQL ( Sender : TObject ):

    ShowMessage ( SNotYetImplemted )

procedure TIDEDataDictCommandHandler . CreateDDCode ( Sender : TObject ):

    var
        ASelection : TPersistentSelectionList
        DS : TDataset
        HaveSQL : Boolean
        ASQL : String

    ASelection := TPersistentSelectionList . Create
    try:
        GlobalDesignHook . GetSelection ( ASelection )
        If ( ASelection . Count = 1 ) then:
            if ( ASelection [ 0 ] is TDataset ) then:
                DS := TDataset ( ASelection [ 0 ] )
                HaveSQL := GetSQLproperty ( DS , ASQL )
                With TFPCodeGenerator . Create ( DS ) do:
                    try:
                        If HaveSQL then:
                            SQL . Text := ASQL
                        Execute
                    finally:
                        Free
        else:
            ShowMessage ( Format ( SWrongSelection , [ ASelection . Count ] ) )
    finally:
        ASelection . Free

var
    IDEDDC : TIDEDataDictCommandHandler

Procedure InitDDC:

    If not Assigned ( IDEDDC ) then:
        IDEDDC := TIDEDataDictCommandHandler . Create ( Nil )

Procedure Register:

    RegisterComponents ( 'Data Access' , [ TFPCodeGenerator ] )
    InitDDC
    // Main menu
    With IDEDDC do:
        mnuDDSection := RegisterIDESubMenu ( mnuProject , 'Datadict' , SMenuDataDict , Nil , Nil )
        RegisterIDEMenuCommand ( mnuDDSection , 'set' , SMenuConfProjDataDict , @ ShowDDDialog , Nil )
        RegisterIDEMenuCommand ( mnuDDSection , 'open' , SMenuOpenDataDict , @ OpenDD , Nil )
        RegisterIDEMenuCommand ( mnuDDSection , 'conf' , SMenuConfDataDict , @ ConfDD , Nil )
        // Form designer menu
        mnuCompDDSection := RegisterIDESubMenu ( DesignerMenuSectionCustomDynamic , 'comdatadict' , SMenuDataDict , Nil , Nil )
        mnuCompDDSection . AddHandlerOnShow ( @ CheckDataset )
        CmdApplyDD := RegisterIDEMenuCommand ( mnuCompDDSection , 'ddapply' , SMenuDatadictApply , @ ApplyDD , Nil , Nil )
        //  RegisterIDEMenuCommand(mnuCompDDSection,'ddeditfields',SMenuDatadictApply,@IDEDDC.ApplyDD,Nil,Nil);
        CmdCreateSQL := RegisterIDEMenuCommand ( mnuCompDDSection , 'dddesignsql' , SMenuDatadictDesignSQL , @ DesignSQL , Nil , Nil )
        CmdCreateCode := RegisterIDEMenuCommand ( mnuCompDDSection , 'ddcreatecode' , SMenuDatadictCreateCode , @ CreateDDCode , Nil , Nil )
        RegisterIDEMenuCommand ( itmSecondaryTools , 'Datadict' , SMenuDatadesktop , @ OpenEmptyDD , Nil )
    //  RegisterComponentEditor(TDataset, TDataDictComponentEditor);

initialization

finalization
FreeAndNil ( IDEDDC )
end.
