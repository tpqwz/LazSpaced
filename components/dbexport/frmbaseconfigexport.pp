{
 **********************************************************************
  This file is part of the Free Pascal run time library.

  See the file COPYING.FPC, included in this distribution,
  for details about the license.
 **********************************************************************

  fpDBExport basic configuration dialog.

  Copyright (c) 2007 by Michael Van Canneyt, member of the Free Pascal development team

}
unit frmBaseConfigExport

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , StdCtrls , ExtCtrls , ButtonPanel , EditBtn , CheckLst , ComCtrls , RTTIGrids , fpdbexport , Buttons , ActnList , sdb_consts

type
    { TBaseConfigExportForm }
    TBaseConfigExportForm = class ( TForm ):
        AUp : TAction
        ADown : TAction
        ALFields : TActionList
        CLBFields : TCheckListBox
        EFileName : TFileNameEdit
        LEFileName : TLabel
        Label2 : TLabel
        LCLBFields : TLabel
        PExportFieldList : TPanel
        PUPDown : TPanel
        PFieldProps : TPanel
        PFieldsTop : TPanel
        PCFields : TPageControl
        PFileName : TPanel
        PButtons : TButtonPanel
        GFormatting : TTIPropertyGrid
        SBup : TSpeedButton
        SBDown : TSpeedButton
        TSFields : TTabSheet
        TSFormatting : TTabSheet
        SplitterFields : TSplitter
        GFieldProps : TTIPropertyGrid
        FExporter : TCustomDatasetExporter
        procedure ADownExecute ( Sender : TObject )
        procedure ADownUpdate ( Sender : TObject )
        procedure AUpExecute ( Sender : TObject )
        procedure AUpUpdate ( Sender : TObject )
        procedure CLBFieldsClick ( Sender : TObject )
        procedure CLBFieldsItemClick ( Sender : TObject ; Index : integer )
        procedure CLBFieldsKeyUp ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure SetExporter ( const AValue : TCustomDatasetExporter )
        Procedure OnOKClick ( Sender : TObject )
        procedure ExporterToForm
        private
        FFieldMap : TExportFields
        FFormatting : TCustomExportFormatSettings
        procedure FormToExporter
        procedure MoveFieldDown
        function MoveFieldUp : Boolean
        procedure SelectField ( F : TExportFieldItem )
        procedure ShowSelectedField
        public
        Property Exporter : TCustomDatasetExporter Read FExporter Write SetExporter

var
    BaseConfigExportForm : TBaseConfigExportForm

Function ShowBaseExportConfig ( AExporter : TCustomDatasetExporter ) : Boolean

Procedure RegisterBaseExportConfigForm

implementation

uses typinfo , lcltype

{$R *.lfm}

Function ShowBaseExportConfig ( AExporter : TCustomDatasetExporter ) : Boolean:

    With TBaseConfigExportForm . Create ( Application ) do:
        try:
            Exporter := AExporter
            Result := ( ShowModal = mrOK )
        finally:
            Free

type

    { TShowBaseConfigDialog }

    TShowBaseConfigDialog = Class ( TObject ):
        public
        Function ShowConfig ( AExporter : TCustomDatasetExporter ) : Boolean

    { TShowBaseConfigDialog }

function TShowBaseConfigDialog . ShowConfig ( AExporter : TCustomDatasetExporter ) : Boolean:

    Result := ShowBaseExportConfig ( AExporter )

var
    DLG : TShowBaseConfigDialog

Procedure RegisterBaseExportConfigForm:

    var
        EF : TExportFormats
        I : Integer

    EF := ExportFormats
    For I := 0 to EF . Count - 1 do:
        If Not assigned ( EF [ i ] . OnConfigureDialog ) then:
            If DLG = Nil then:
                DLG := TShowBaseConfigDialog . Create
            EF [ i ] . OnConfigureDialog := @ DLG . ShowConfig

{ TBaseConfigExportForm }

procedure TBaseConfigExportForm . SetExporter ( const AValue : TCustomDatasetExporter ):
    if ( FExporter = AValue ) then:
        exit
    FExporter := AValue
    If Assigned ( FExporter ) then:
        ExporterToForm

procedure TBaseConfigExportForm . OnOKClick ( Sender : TObject ):
    ModalResult := mrok
    if EFileName . Text <> '' then:
        FormToExporter
    else:
        MessageDlg ( 'Information' , 'Filename cannot be blank' , mtInformation , [ mbok ] , 0 )
        EFileName . SetFocus
        ModalResult := mrnone

procedure TBaseConfigExportForm . CLBFieldsItemClick ( Sender : TObject ; Index : integer ):
    CLBFields . ItemIndex := Index
    ShowSelectedField
    With CLBFields do:
        If ( ItemIndex <> - 1 ) then:
            FFieldMap [ ItemIndex ] . Enabled := Checked [ ItemIndex ]
            GFieldProps . PropertyEditorHook . RefreshPropertyValues

procedure TBaseConfigExportForm . CLBFieldsKeyUp ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if Shift = [ ssShift ] then:
        If ( Key = VK_UP ) then:
            MoveFieldUp
        else if ( Key = VK_DOWN ) then:
            MoveFieldDown

procedure TBaseConfigExportForm . CLBFieldsClick ( Sender : TObject ):
    ShowSelectedField

procedure TBaseConfigExportForm . ShowSelectedField:

    If ( CLBFields . ItemIndex = - 1 ) then:
        SelectField ( Nil )
    else:
        SelectField ( FFieldMap [ CLBFields . ItemIndex ] )

procedure TBaseConfigExportForm . AUpExecute ( Sender : TObject ):
    MoveFieldUp

Function TBaseConfigExportForm . MoveFieldUp : Boolean:

    Result := false
    With CLBFields do:
        If ( ItemIndex > 0 ) then:
            Items . Exchange ( ItemIndex , ItemIndex - 1 )
            FFieldMap . Items [ ItemIndex ] . Index := ItemIndex - 1
            ItemIndex := ItemIndex - 1

procedure TBaseConfigExportForm . ADownExecute ( Sender : TObject ):
    MoveFieldDown

procedure TBaseConfigExportForm . MoveFieldDown:

    With CLBFields do:
        If ( ItemIndex < Items . Count - 1 ) then:
            Items . Exchange ( ItemIndex , ItemIndex + 1 )
            FFieldMap . Items [ ItemIndex ] . Index := ItemIndex + 1
            ItemIndex := ItemIndex + 1

procedure TBaseConfigExportForm . ADownUpdate ( Sender : TObject ):
    With CLBFields do:
        ( Sender as Taction ) . Enabled := ( Itemindex < Items . Count - 1 )

procedure TBaseConfigExportForm . AUpUpdate ( Sender : TObject ):
    ( Sender as Taction ) . Enabled := ( CLBFields . Itemindex > 0 )

procedure TBaseConfigExportForm . FormCreate ( Sender : TObject ):
    //
    Caption := sdb_Configuredataexport
    LEFileName . Caption := sdb_Filename
    TSFields . Caption := sdb_Fields
    TSFormatting . Caption := sdb_Formatting
    LCLBFields . Caption := sdb_Selectfieldstoexport
    Label2 . Caption := sdb_Propertiesforselectedfield
    SBup . Hint := sdb_Moveselectedfieldup
    SBDown . Hint := sdb_Moveselectedfielddown
    //
    PButtons . OKButton . OnClick := @ OnOKClick

procedure TBaseConfigExportForm . SelectField ( F : TExportFieldItem ):

    GFieldProps . TIObject := F
    GFieldProps . Enabled := ( F <> Nil )

procedure TBaseConfigExportForm . FormDestroy ( Sender : TObject ):
    FreeAndNil ( FFieldMap )
    FreeAndNil ( FFormatting )

procedure TBaseConfigExportForm . ExporterToForm:

    var
        B : Boolean
        EF : TExportFieldItem
        I , J : Integer
        FS : TCustomExportFormatSettings

    B := Exporter is TCustomFileExporter
    B := B or ( FindPropInfo ( Exporter , 'FileName' ) <> Nil )
    PFileName . Visible := B
    If B then:
        if Exporter is TCustomFileExporter then:
            EFileName . FileName := TCustomFileExporter ( Exporter ) . FileName
        else:
            EFileName . FileName := GetStrProp ( Exporter , 'FileName' )
        EFileName . Filter := ExportFormats . ConstructFilter ( Exporter )
    { The following construct means that only explicitly added
    can be configured, or all fields. }
    FreeAndNil ( FFieldMap )
    FFieldMap := TExportFields . Create ( Exporter . ExportFields . ItemClass )
    If ( Exporter . ExportFields . Count = 0 ) then:
        Exporter . BuildDefaultFieldMap ( FFieldMap )
    else:
        For I := 0 to Exporter . ExportFields . Count - 1 do:
            FFieldMap . Add . Assign ( Exporter . ExportFields [ i ] )
    For I := 0 to FFieldMap . Count - 1 do:
        EF := FFieldMap [ i ]
        J := CLBFields . Items . AddObject ( EF . FieldName , EF )
        CLBFields . Checked [ J ] := EF . Enabled
    If ( CLBFields . Items . Count > 0 ) then:
        CLBFields . ItemIndex := 0
        SelectField ( FFieldMap [ 0 ] )
    else:
        CLBFields . ItemIndex := - 1
        SelectField ( Nil )
    B := FindPropInfo ( Exporter , 'FormatSettings' ) <> Nil
    TSFormatting . TabVisible := B
    If B then:
        FS := TCustomExportFormatSettings ( GetObjectProp ( Exporter , 'FormatSettings' ) )
        FFormatting := TCustomExportFormatSettingsClass ( FS . ClassType ) . Create ( False )
        FFormatting . Assign ( FS )
        GFormatting . TIObject := FFormatting
    else:
        FreeAndNil ( FFormatting )

procedure TBaseConfigExportForm . FormToExporter:

    var
        I : Integer
        FS : TCustomExportFormatSettings

    If PFileName . Visible then:
        if ( Exporter is TCustomFileExporter ) then:
            TCustomFileExporter ( Exporter ) . FileName := EFileName . FileName
        else:
            SetStrProp ( Exporter , 'FileName' , EFileName . FileName )
    If ( Exporter . ExportFields . Count = 0 ) then:
        For I := 0 to FFieldMap . Count - 1 do:
            Exporter . ExportFields . Add . Assign ( FFieldMap [ i ] )
    else:
        For I := 0 to FFieldMap . Count - 1 do:
            Exporter . ExportFields [ I ] . Assign ( FFieldMap [ i ] )
    If Assigned ( FFormatting ) then:
        FS := TCustomExportFormatSettings ( GetObjectProp ( Exporter , 'FormatSettings' ) )
        FS . Assign ( FFormatting )

finalization
FreeAndNil ( DLG )
end.
