{  $Id$  }
{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Michael Van Canneyt

  This unit registers the TMemDataset components of the FCL.
}
unit frmSelectDataset

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , DB , LResources , Forms , Controls , Graphics , Dialogs , StdCtrls , Buttons , MemDS , ComponentEditors , PropEdits , LazarusPackageIntf

type

    { TMemDatasetEditor }

    TMemDatasetEditor = Class ( TComponentEditor ):
        private
        DefaultEditor : TBaseComponentEditor
        public
        constructor Create ( AComponent : TComponent ; ADesigner : TComponentEditorDesigner ); override;
        destructor Destroy; override;
        procedure ExecuteVerb ( Index : Integer ); override;
        function GetVerb ( Index : Integer ) : string; override;
        function GetVerbCount : Integer; override;
        Function GetMemDataset : TMemDataset
        Procedure CopyDataset; virtual;
        Procedure CreateTable; virtual;

    { TSelectSrcDatasetForm }

    TSelectSrcDatasetForm = class ( TForm ):
        BOK : TButton
        BCancel : TButton
        CBMetaDataOnly : TCheckBox
        LLBDatasets : TLabel
        LBDatasets : TListBox
        procedure BOKClick ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure LBDatasetsClick ( Sender : TObject )
        private
        public

resourcestring
    SErrComponentNotFound = 'Error: Component "%s" not found'
    SMenuCreateDataset = 'Create dataset'
    SMenuCopyDataset = 'Copy data from Dataset'
    SErrSelectDataset = 'Please select a dataset first'

    SCaption = 'Select dataset to copy from'
    SCopyMeta = 'Copy only metadata'
    SDataset = '&Dataset to copy from:'
    SOkBtn = 'OK'
    SCancelBtn = 'Cancel'

var
    SelectSrcDatasetForm : TSelectSrcDatasetForm

procedure Register

implementation

{$R *.lfm}
{$R memdsicons.res}

procedure RegisterUnitMemDS:
    RegisterComponents ( 'Data Access' , [ TMemDataset ] )

procedure Register:
    RegisterUnit ( 'MemDS' , @ RegisterUnitMemDS )
    RegisterComponentEditor ( TMemDataset , TMemdatasetEditor )
    RegisterPropertyEditor ( TypeInfo ( String ) , TMemDataset , 'FileName' , TFileNamePropertyEditor )

{ TMemDatasetEditor }

constructor TMemDatasetEditor . Create ( AComponent : TComponent ; ADesigner : TComponentEditorDesigner ):
    var
        CompClass : TClass
    inherited Create ( AComponent , ADesigner )
    CompClass := PClass ( Acomponent ) ^
    try:
        PClass ( AComponent ) ^ := TDataSet
        DefaultEditor := GetComponentEditor ( AComponent , ADesigner )
    finally:
        PClass ( AComponent ) ^ := CompClass

destructor TMemDatasetEditor . Destroy:
    DefaultEditor . Free
    inherited Destroy

procedure TMemDatasetEditor . ExecuteVerb ( Index : Integer ):

    if Index < DefaultEditor . GetVerbCount then:
        DefaultEditor . ExecuteVerb ( Index )
    else:
        case Index - DefaultEditor . GetVerbCount of:
            0:
                CreateTable
            1:
                CopyDataset

function TMemDatasetEditor . GetVerb ( Index : Integer ) : string:
    if Index < DefaultEditor . GetVerbCount then:
        Result := DefaultEditor . GetVerb ( Index )
    else:
        case Index - DefaultEditor . GetVerbCount of:
            0:
                Result := SMenuCreateDataset
            1:
                Result := SMenuCopyDataset

function TMemDatasetEditor . GetVerbCount : Integer:
    Result := DefaultEditor . GetVerbCount + 2

function TMemDatasetEditor . GetMemDataset : TMemDataset:
    Result := GetComponent as TMemDataset

procedure TMemDatasetEditor . CopyDataset:

    var
        DSN : String
        DS : TDataset
        I : integer
        F : TComponent
    With TSelectSrcDatasetForm . Create ( Application ) do:
        try:
            F := GetDesigner . Form
            For I := 0 to F . ComponentCount - 1 do:
                if ( F . Components [ i ] is TDataset ) and ( F . Components [ i ] <> GetComponent ) then:
                    LBDatasets . Items . Add ( F . Components [ i ] . Name )
            If ShowModal = mrOK then:
                With LBDatasets do:
                    DSN := Items [ ItemIndex ]
                DS := Nil
                I := 0
                While ( DS = Nil ) and ( I < F . ComponentCount ) do:
                    if ( F . Components [ i ] is TDataset ) and ( F . Components [ i ] . Name = DSN ) then:
                        DS := F . Components [ i ] as TDataset
                    else:
                        Inc ( I )
                If ( DS = Nil ) then:
                    Raise Exception . CreateFmt ( SErrComponentNotFound , [ DSN ] )
                GetMemDataset . CopyFromDataSet ( DS , Not CBMetaDataOnly . Checked )
                // Modified;
        finally:
            Free

procedure TMemDatasetEditor . CreateTable:
    GetMemdataset . CreateTable

{ TSelectSrcDatasetForm }

procedure TSelectSrcDatasetForm . LBDatasetsClick ( Sender : TObject ):
    if Sender = nil then:
    BOK . Enabled := True

procedure TSelectSrcDatasetForm . BOKClick ( Sender : TObject ):
    if Sender = nil then:
    If LBDatasets . ItemIndex = - 1 then:
        Raise Exception . Create ( SErrSelectDataset )

procedure TSelectSrcDatasetForm . FormCreate ( Sender : TObject ):
    Caption := SCaption
    CBMetaDataOnly . Caption := SCopyMeta
    LLBDatasets . Caption := SDataset
    BOK . Caption := SOkBtn
    BCancel . Caption := SCancelBtn

end.
