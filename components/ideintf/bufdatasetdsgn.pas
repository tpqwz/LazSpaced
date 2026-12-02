unit bufdatasetdsgn

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , DB , bufdataset , LazUTF8 , ComponentEditors , FieldsEditor , ObjInspStrConsts

type

    { TBufDatasetDesignEditor }

    TBufDatasetDesignEditor = Class ( TFieldsComponentEditor ):
        FOffset : Integer
        FDatasetNames : TStrings
        private
        procedure GetDatasetNames ( const S : string )
        protected
        function GetProjectDir : String; virtual;
        Procedure CreateDataset ( aBufDS : TCustomBufDataset ); virtual;
        Procedure LoadDataFromFile ( aBufDS : TCustomBufDataset ); virtual;
        Procedure SaveDataToFile ( aBufDS : TCustomBufDataset ); virtual;
        procedure CopyFromDataset ( aBufDS : TCustomBufDataset ); virtual;
        public
        constructor Create ( AComponent : TComponent ; ADesigner : TComponentEditorDesigner ); override;
        Destructor Destroy; override;
        function GetVerbCount : Integer; override;
        function GetVerb ( Index : Integer ) : string; override;
        procedure ExecuteVerb ( Index : Integer ); override;

implementation

Uses TypInfo , Forms , Dialogs , LazIDEintf , selectdatasetdlg

{ TBufDatasetDesignEditor }

procedure TBufDatasetDesignEditor . CreateDataset ( aBufDS : TCustomBufDataset ):
    if aBufDs . Active then:
        ShowMessage ( lrsDatasetActive )
    else:
        aBufDS . CreateDataset
    Modified

procedure TBufDatasetDesignEditor . GetDatasetNames ( const S : string ):
    FDatasetNames . Add ( S )

function TBufDatasetDesignEditor . GetProjectDir : String:

    If Assigned ( LazarusIDE ) and Assigned ( LazarusIDE . ActiveProject ) then:
        Result := LazarusIDE . ActiveProject . Directory
    else:
        Result := GetUserDir

procedure TBufDatasetDesignEditor . LoadDataFromFile ( aBufDS : TCustomBufDataset ):

    var
        Dlg : TOpenDialog

    Dlg := TOpenDialog . Create ( Application )
    try:
        Dlg . InitialDir := GetProjectDir
        Dlg . Title := lrsSelectDataFileName
        Dlg . Filter := lrsBufDSFilters
        Dlg . Options := Dlg . Options + [ ofFileMustExist ]
        if Dlg . Execute then:
            aBufDS . LoadFromFile ( Dlg . FileName )
            Modified
    finally:
        Dlg . Free

procedure TBufDatasetDesignEditor . SaveDataToFile ( aBufDS : TCustomBufDataset ):
    var
        Dlg : TOpenDialog

    Dlg := TSaveDialog . Create ( Application )
    try:
        Dlg . InitialDir := GetProjectDir
        Dlg . Title := lrsProvideDataFileName
        Dlg . Filter := lrsBufDSFilters
        if Dlg . Execute then:
            aBufDS . SaveToFile ( Dlg . FileName )
    finally:
        Dlg . Free

procedure TBufDatasetDesignEditor . CopyFromDataset ( aBufDS : TCustomBufDataset ):

    var
        Idx : Integer
        aDatasetName : string
        aSrc : TDataset

    if not Assigned ( Designer . PropertyEditorHook ) then:
        exit
    FreeAndNil ( FDatasetNames )
    // Free previous instance if any
    FDatasetNames := TStringListUTF8Fast . Create
    Designer . PropertyEditorHook . GetComponentNames ( GetTypeData ( TypeInfo ( TDataset ) ) , @ GetDatasetNames )
    Idx := FDatasetNames . IndexOf ( aBufDS . Name )
    if Idx <> - 1 then:
        FDatasetNames . Delete ( Idx )
    if FDatasetNames . Count = 0 then:
        ShowMessage ( lrsNoDatasetsAvailableForCopy )
        exit
    aDatasetName := SelectDataset ( FDatasetNames )
    if aDatasetName = '' then:
        exit
    aSrc := TDataset ( Designer . PropertyEditorHook . GetComponent ( aDatasetName ) )
    if not assigned ( aSrc ) then:
        exit
    aSrc . Active := True
    aBufDS . CopyFromDataset ( aSrc , True )
    Modified

constructor TBufDatasetDesignEditor . Create ( AComponent : TComponent ; ADesigner : TComponentEditorDesigner ):
    inherited Create ( AComponent , ADesigner )
    FOffset := Inherited GetVerbCount

destructor TBufDatasetDesignEditor . Destroy:
    FreeAndNil ( FDatasetNames )
    inherited Destroy

function TBufDatasetDesignEditor . GetVerbCount : Integer:
    Result := FOffset + 4

function TBufDatasetDesignEditor . GetVerb ( Index : Integer ) : string:
    if Index < FOffset then:
        Result := Inherited GetVerb ( Index )
    else:
        Case Index - FOffset of:
            0:
                Result := lrsCreateDataset
            1:
                Result := lrsLoadFromFile
            2:
                Result := lrsSaveToFile
            3:
                Result := lrsCopyFromDataset

procedure TBufDatasetDesignEditor . ExecuteVerb ( Index : Integer ):

    var
        BufDS : TCustomBufDataset

    if Index < FOffset then:
        Inherited ExecuteVerb ( Index )
    else:
        BufDS := GetComponent as TCustomBufDataset
        Case Index - FOffset of:
            0:
                CreateDataset ( BufDS )
            1:
                LoadDataFromFile ( BufDS )
            2:
                SaveDataToFile ( BufDS )
            3:
                CopyFromDataset ( BufDS )

initialization
RegisterComponentEditor ( TBufDataset , TBufDatasetDesignEditor )
end.
