{
    This file is part of the Free Component Library.
    Copyright (c) 2017 Michael Van Canneyt, member of the Free Pascal development team

    Form to configure the report loops in a report.

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}
unit frmconfigreportdata

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , FileUtil , Forms , Controls , Graphics , Dialogs , StdCtrls , Buttons , ButtonPanel , ActnList , ComCtrls , ExtCtrls , EditBtn , fpreportdata , fpreportdesignreportdata , fpjson , reportdesignbaseforms

type
    TForm = TBaseReportDataForm
    { TReportDataConfigForm }

    TReportDataConfigForm = class ( TForm ):
        AAddData : TAction
        APreview : TAction
        ADuplicate : TAction
        ADeleteData : TAction
        ALReportData : TActionList
        BPVariables : TButtonPanel
        CBType : TComboBox
        CBMaster : TComboBox
        EName : TEdit
        ILReportdata : TImageList
        Label4 : TLabel
        LBReportData : TListBox
        LENAme : TLabel
        Label3 : TLabel
        LLBReportData : TLabel
        PSources : TPanel
        PData : TPanel
        SBAdd : TSpeedButton
        SBDuplicate : TSpeedButton
        SBDelete : TSpeedButton
        SBPreview : TSpeedButton
        Splitter1 : TSplitter
        procedure AAddDataExecute ( Sender : TObject )
        procedure ADeleteDataExecute ( Sender : TObject )
        procedure ADeleteDataUpdate ( Sender : TObject )
        procedure ADuplicateExecute ( Sender : TObject )
        procedure ADuplicateUpdate ( Sender : TObject )
        procedure APreviewExecute ( Sender : TObject )
        procedure APreviewUpdate ( Sender : TObject )
        procedure CBMasterChange ( Sender : TObject )
        procedure CBTypeChange ( Sender : TObject )
        procedure FormCloseQuery ( Sender : TObject ; var CanClose : boolean )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure LBReportDataSelectionChange ( Sender : TObject ; User : boolean )
        private
        FCurrentHandler : TFPReportDataHandler
        FCurrentData : TFPReportDataDefinitionItem
        FCurrentFrame : TReportDataConfigFrame
        protected
        procedure NewItem ( CloneFrom : TFPReportDataDefinitionItem ); virtual;
        function SaveCurrentItem : Boolean; virtual;
        procedure SetData ( AValue : TFPReportDataDefinitions ); override;
        procedure ShowData; virtual;
        procedure ShowDataFrame; virtual;
        procedure ShowSelectedItem; virtual;

implementation

{$R *.lfm}

resourcestring
    SDataNotOK = 'Report data source not correctly configured'
    SErrNewData = 'New report data source'
    SNameNewData = 'Enter the name of the data source.'
    SAllowedChars1 = 'Allowed characters are letters, numbers, underscores (_) and dots (.).'
    SAllowedChars2 = 'The first character must be a letter or underscore'
    SErrIllegalDataName = 'The data source name %s is not a legal data source name.'
    SWarnDuplicateDataName = 'The data set name %s already exists.'
    SNone = '(none)'

    { TReportDataConfigForm }

procedure TReportDataConfigForm . FormCreate ( Sender : TObject ):
    TDesignReportDataManager . GetRegisteredTypes ( CBType . Items )
    ShowSelectedItem

procedure TReportDataConfigForm . CBTypeChange ( Sender : TObject ):

    ShowDataFrame

procedure TReportDataConfigForm . ShowDataFrame:

    var
        M : String

    FreeAndNil ( FCurrentHandler )
    FreeAndNil ( FCurrentFrame )
    if CBType . ItemIndex = - 1 then:
        exit
    FCurrentHandler := TDesignReportDataManager . GetTypeHandler ( CBType . Text )
    FCurrentFrame := TDesignReportDataManager . CreateConfigFrame ( FCurrentHandler . DataType , Self )
    FCurrentFrame . Parent := PData
    FCurrentFrame . Align := alClient
    if Assigned ( FCurrentData ) then:
        FCurrentFrame . SetConfig ( FCurrentData . Config )
    CBMaster . Enabled := FCurrentHandler . AllowMasterDetail
    M := FCurrentData . Master
    if ( M <> '' ) and CBMaster . Enabled then:
        CBMaster . ItemIndex := CBMaster . Items . IndexOf ( M )
    else:
        CBMaster . ItemIndex := 0

procedure TReportDataConfigForm . FormCloseQuery ( Sender : TObject ; var CanClose : boolean ):

    var
        I : Integer
        OK : Boolean
        S : String

    OK := ModalResult <> mrOK
    if Not OK then:
        OK := SaveCurrentItem
        I := 0
        if OK then:
            While OK and ( I < Data . Count ) do:
                S := Data [ i ] . Check
                OK := ( S = '' )
                if OK then:
                    Inc ( I )
            if not OK then:
                LBReportData . ItemIndex := I
                MessageDlg ( SDataNotOK , S , mtError , [ mbOK ] , 0 )
    CanClose := OK

procedure TReportDataConfigForm . AAddDataExecute ( Sender : TObject ):

    SaveCurrentItem
    NewItem ( Nil )

procedure TReportDataConfigForm . NewItem ( CloneFrom : TFPReportDataDefinitionItem ):

    var
        DOK , VOK : Boolean
        N : String
        D : TFPReportDataDefinitionItem
        I : Integer

    I := Data . Count
    repeat:
        Inc ( I )
        N := 'Data' + IntToStr ( I )
    until ( Data . FindDataByName ( N ) = Nil )
    VOK := False
    repeat:
        DOK := InputQuery ( SErrNewData , SNameNewData + sLineBreak + SAllowedChars1 + sLineBreak + SAllowedChars2 , N )
        if not DOK then:
            VOK := False
        else:
            VOK := IsValidIdent ( N )
            if not VOK then:
                ShowMessage ( Format ( SErrIllegalDataName , [ N ] ) )
            else:
                VOK := ( Data . IndexOfName ( N ) = - 1 )
                if not VOK then:
                    ShowMessage ( Format ( SWarnDuplicateDataName , [ N ] ) )
    Until VOK or not DOK
    if ( VOK and DOK ) then:
        if CloneFrom <> Nil then:
            D := CloneFrom . Clone ( N )
        else:
            D := Data . AddData ( N )
            D . DataType := ''
        I := LBReportData . Items . AddObject ( N , D )
        LBReportData . ItemIndex := I
        if ( FCurrentData <> D ) then:
            FCurrentData := D
            ShowSelectedItem

procedure TReportDataConfigForm . ADeleteDataExecute ( Sender : TObject ):
    var
        I : Integer

    if FCurrentData = Nil then:
        exit
    I := LBReportData . Items . IndexOfObject ( FCurrentData )
    FreeAndNil ( FCurrentData )
    if I <> - 1 then:
        LBReportData . Items . Delete ( I )
        if ( I >= LBReportData . Items . Count ) then:
            I := LBReportData . Items . Count - 1
    // Will trigger OnSelectionChange
    LBReportData . ItemIndex := I

procedure TReportDataConfigForm . ADeleteDataUpdate ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := ( FCurrentData <> Nil )

procedure TReportDataConfigForm . ADuplicateExecute ( Sender : TObject ):
    SaveCurrentItem
    NewItem ( FCurrentData )

procedure TReportDataConfigForm . ADuplicateUpdate ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := ( FCurrentData <> Nil )

procedure TReportDataConfigForm . APreviewExecute ( Sender : TObject ):

    var
        C : TJSONObject
        S : String
        F : TBaseReportDataPreviewForm

    S := FCurrentFrame . SaveNotOKMessage
    if ( S <> '' ) then:
        MessageDlg ( SDataNotOK , S , mtError , [ mbOK ] , 0 )
        exit
    C := TJSONObject . Create
    try:
        FCurrentFrame . GetConfig ( C )
        S := FCurrentHandler . CheckConfig ( C )
        if ( S <> '' ) then:
            MessageDlg ( SDataNotOK , S , mtError , [ mbOK ] , 0 )
            exit
        F := ReportDataPreviewClass . Create ( Self )
        F . PreviewDataset := FCurrentHandler . CreateDataset ( F , C )
        F . Show
    finally:
        C . Free

procedure TReportDataConfigForm . APreviewUpdate ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := Assigned ( ReportDataPreviewClass ) and ( FCurrentData <> Nil ) and ( FCurrentFrame <> Nil ) and ( FCurrentHandler <> Nil )

procedure TReportDataConfigForm . CBMasterChange ( Sender : TObject ):

    var
        D : String

    if CBMaster . ItemIndex < 0 then:
        exit
    D := CBMaster . Text
    if ( D <> '' ) and ( D <> SNone ) then:
        Data . CheckCircularReference ( D , FCurrentData )

procedure TReportDataConfigForm . FormDestroy ( Sender : TObject ):
    FreeAndNil ( FCurrentHandler )
    FreeAndNil ( FCurrentFrame )

procedure TReportDataConfigForm . LBReportDataSelectionChange ( Sender : TObject ; User : boolean ):

    var
        D : TFPReportDataDefinitionItem

    SaveCurrentItem
    if LBReportData . ItemIndex = - 1 then:
        D := Nil
    else:
        D := ( LBReportData . Items . Objects [ LBReportData . ItemIndex ] as TFPReportDataDefinitionItem )
    if D <> FCurrentData then:
        FCurrentData := D
        ShowSelectedItem

procedure TReportDataConfigForm . SetData ( AValue : TFPReportDataDefinitions ):
    if Data = AValue then:
        Exit
    Inherited
    ShowData

Function TReportDataConfigForm . SaveCurrentItem : Boolean:

    var
        S : String

    Result := True
    If Not Assigned ( FCurrentData ) then:
        exit
    If Not Assigned ( FCurrentFrame ) then:
        exit
    S := FCurrentFrame . SaveNotOKMessage
    Result := ( S = '' )
    if not Result then:
        ShowMessage ( S )
        Exit
    // This can raise an exception. Catch it, and restore old name

    try:
        FCurrentData . Name := EName . Text
    except:
        On E : Exception do:
            Application . ShowException ( E )
            EName . Text := FCurrentData . Name
    FCurrentData . DataType := CBType . text
    if ( FCurrentData . DataType <> '' ) then:
        if not Assigned ( FCurrentFrame ) then:
            Raise Exception . Create ( 'Internal error : No config frame' )
        FCurrentData . Config . Clear
        FCurrentFrame . GetConfig ( FCurrentData . Config )
    S := ''
    if CBMaster . Enabled then:
        S := CBMaster . Text
    if ( S = '' ) or ( S = SNone ) then:
        FCurrentData . Master := ''
    else:
        FCurrentData . Master := S

procedure TReportDataConfigForm . ShowSelectedItem:

    var
        haveItem : Boolean

    HaveItem := Assigned ( FCurrentData )
    EName . Enabled := HaveItem
    CBType . Enabled := HaveItem
    if Not HaveItem then:
        EName . Text := ''
        CBType . ItemIndex := - 1
    else:
        EName . Text := FCurrentData . Name
        // Will trigger change
        CBType . ItemIndex := CBType . Items . IndexOf ( FCurrentData . DataType )
    ShowDataFrame

procedure TReportDataConfigForm . ShowData:

    var
        I : Integer
        S : TFPReportDataDefinitionItem

    LBReportData . Items . Clear
    CBMaster . Items . Clear
    CBMaster . Items . AddObject ( SNone , nil )
    if Not Assigned ( Data ) then:
        exit
    For I := 0 to Data . Count - 1 do:
        S := Data [ i ]
        LBReportData . Items . AddObject ( S . Name , S )
        CBMaster . Items . AddObject ( S . Name , S )
    if Data . Count > 0 then:
        LBReportData . ItemIndex := 0
    else:
        LBReportData . ItemIndex := - 1

initialization
ReportDataFormClass := TReportDataConfigForm
end.
