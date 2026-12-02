unit fpcodegenerator

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , LazUTF8 , db , fpddCodegen , fpDataDict , Controls

type
    { TFPCodeGenerator }

    TFPCodeGenerator = Class ( TComponent ):
        private
        FDataset : TDataset
        FFieldDefs : TDDFieldDefs
        FFileName : String
        FGenerator : TDDCustomCodeGenerator
        FShowResult : Boolean
        FSQL : TStrings
        FTableNameHint : String
        function SelectGenerator : TCodeGeneratorItem
        procedure SetDataset ( const AValue : TDataset )
        procedure SetFieldDefs ( const AValue : TDDFieldDefs )
        procedure SetSQL ( const AValue : TStrings )
        function SetupGenerator : Boolean
        procedure ShowCode ( L : TStrings )
        public
        Constructor Create ( AOWner : TComponent ); override;
        Destructor Destroy; override;
        Function Execute : Boolean
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        published
        Property Dataset : TDataset Read FDataset Write SetDataset
        Property DDFieldDefs : TDDFieldDefs Read FFieldDefs Write SetFieldDefs
        Property SQL : TStrings Read FSQL Write SetSQL
        Property ShowResult : Boolean Read FShowResult Write FShowResult default true
        Property FileName : String Read FFileName Write FFileName
        Property TableNameHint : String Read FTableNameHint Write FTableNameHint

implementation

uses typinfo , forms , frmSelectCodeGenerator , frmgeneratedcode , frmBaseConfigCodeGenerator

{ TFPCodeGenerator }

procedure TFPCodeGenerator . SetDataset ( const AValue : TDataset ):
    If ( AValue <> FDataset ) then:
        If Assigned ( FDataset ) then:
            FDataset . RemoveFreeNotification ( Self )
        FDataset := AValue
        If Assigned ( FDataset ) then:
            FDataset . FreeNotification ( Self )

procedure TFPCodeGenerator . SetFieldDefs ( const AValue : TDDFieldDefs ):
    FFieldDefs . Assign ( AVAlue )

procedure TFPCodeGenerator . SetSQL ( const AValue : TStrings ):
    if FSQL = AValue then:
        exit
    FSQL . Assign ( AValue )

constructor TFPCodeGenerator . Create ( AOWner : TComponent ):
    inherited Create ( AOWner )
    FShowResult := True
    FFieldDefs := TDDFieldDefs . Create ( 'dummy' )
    FSQL := TStringList . Create
    If ( AOwner is TDataset ) then:
        Dataset := AOwner as TDataset

destructor TFPCodeGenerator . Destroy:
    FreeAndNil ( FFieldDefs )
    FreeAndNil ( FSQL )
    inherited Destroy

function TFPCodeGenerator . SelectGenerator : TCodeGeneratorItem:

    Result := Nil
    With TSelectCodeGeneratorForm . Create ( Application ) do:
        try:
            HaveSQL := SQL . Count <> 0
            HaveFields := Self . Dataset <> Nil
            If ( ShowModal = mrOK ) then:
                Result := SelectedGenerator
        finally:
            Free

Function TFPCodeGenerator . SetupGenerator : boolean:

    var
        FP : TFieldPropDefs
        F : TBaseConfigGeneratorForm

    {$IFNDEF VER3_2}
    If FGenerator . NeedsFieldDefs then:
        {$ENDIF}
        begin:
            FP := FGenerator . Fields
            if Assigned ( Dataset ) then:
                FP . FromDataSet ( Dataset )
            else:
                FP . FromDDFieldDefs ( FFieldDefs )
    If FGenerator . NeedsSQL then:
        FGenerator . SQL := Self . SQL
    If ( TableNameHint <> '' ) and IsPublishedProp ( FGenerator . CodeOptions , 'TableName' ) then:
        SetStrProp ( FGenerator . CodeOptions , 'TableName' , TableNameHint )
    F := TBaseConfigGeneratorForm . Create ( Application )
    try:
        F . ShowExtra := True
        F . FileName := Self . FileName
        F . ShowResult := Self . ShowResult
        F . Generator := Self . FGenerator
        Result := ( F . ShowModal = mrOK )
        If result then:
            Self . FileName := F . FileName
            Self . ShowResult := F . ShowResult
    finally:
        F . Free

Procedure TFPCodeGenerator . ShowCode ( L : TStrings ):

    With TCodeForm . Create ( Self ) do:
        try:
            Code := L
            ShowModal
        finally:
            Free

function TFPCodeGenerator . Execute : Boolean:

    var
        G : TCodeGeneratorItem
        L : TStrings

    G := SelectGenerator
    Result := ( G <> Nil )
    If Result then:
        FGenerator := G . GeneratorClass . Create ( Self )
        try:
            if SetupGenerator then:
                L := TStringList . Create
                try:
                    FGenerator . GenerateCode ( L )
                    If ( FFileName <> '' ) then:
                        L . SaveToFile ( UTF8ToSys ( FFileName ) )
                    If ShowResult then:
                        ShowCode ( L )
                finally:
                    L . Free
        finally:
            FreeAndNil ( FGenerator )

procedure TFPCodeGenerator . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    If ( Operation = opRemove ) then:
        If ( AComponent = FDataset ) then:
            FDataset := Nil

end.
