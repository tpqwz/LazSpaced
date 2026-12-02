unit frmBaseConfigCodeGenerator

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , fpddcodegen , Forms , Controls , Graphics , Dialogs , ExtCtrls , StdCtrls , EditBtn , ComCtrls , RTTIGrids , CheckLst , Buttons , ActnList , ButtonPanel , LazFileUtils , ldd_consts , SynEdit , SynHighlighterPas

type

    { TBaseConfigGeneratorForm }

    TBaseConfigGeneratorForm = class ( TForm ):
        ADown : TAction
        AUP : TAction
        ALList : TActionList
        PDlgButtons : TButtonPanel
        CBShowDialog : TCheckBox
        CLBFields : TCheckListBox
        FEFile : TFileNameEdit
        LSave : TLabel
        LFields : TLabel
        LProperties : TLabel
        PCConf : TPageControl
        PGenerator : TPanel
        Panel2 : TPanel
        PFieldList : TPanel
        PButtons : TPanel
        SBup : TSpeedButton
        SBDown : TSpeedButton
        Splitter1 : TSplitter
        GFieldProps : TTIPropertyGrid
        GCodeOptions : TTIPropertyGrid
        sePreview : TSynEdit
        SHPreview : TSynFreePascalSyn
        TSPreview : TTabSheet
        TSFields : TTabSheet
        TSOptions : TTabSheet
        procedure CLBFieldsClick ( Sender : TObject )
        procedure CLBFieldsItemClick ( Sender : TObject ; Index : integer )
        procedure CLBFieldsKeyUp ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure ADownExecute ( Sender : TObject )
        procedure AUpExecute ( Sender : TObject )
        procedure FEFileEditingDone ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure PCConfChange ( Sender : TObject )
        procedure Splitter1Moved ( Sender : TObject )
        private
        { private declarations }
        FLastName : String
        // Last Unit name assigned
        FFieldmap : TFieldPropDefs
        FGen : TDDCustomCodeGenerator
        FCodeOptions : TCodeGeneratorOptions
        procedure FormToGenerator
        Procedure GeneratorToForm
        function GetExtra : Boolean
        function GetFileName : String
        function GetShowResult : Boolean
        procedure MoveFieldDown
        function MoveFieldUp : Boolean
        procedure OnOkClick ( Sender : TObject )
        procedure SelectField ( F : TFieldPropDef )
        procedure SetExtra ( const AValue : Boolean )
        procedure SetFileName ( const AValue : String )
        procedure SetGen ( const AValue : TDDCustomCodeGenerator )
        procedure SetShowResult ( const AValue : Boolean )
        procedure ShowPreview
        procedure ShowSelectedField
        public
        { public declarations }
        Property Generator : TDDCustomCodeGenerator Read FGen Write SetGen
        Property ShowExtra : Boolean Read GetExtra Write SetExtra
        Property FileName : String Read GetFileName Write SetFileName
        Property ShowResult : Boolean Read GetShowResult Write SetShowResult

var
    BaseConfigGeneratorForm : TBaseConfigGeneratorForm

implementation

uses strutils , typinfo , lcltype

{$R *.lfm}

{ TBaseConfigGeneratorForm }

procedure TBaseConfigGeneratorForm . CLBFieldsClick ( Sender : TObject ):
    ShowSelectedField

procedure TBaseConfigGeneratorForm . CLBFieldsItemClick ( Sender : TObject ; Index : integer ):
    CLBFields . ItemIndex := Index
    ShowSelectedField
    With CLBFields do:
        If ( ItemIndex <> - 1 ) then:
            FFieldMap [ ItemIndex ] . Enabled := Checked [ ItemIndex ]
            GFieldProps . PropertyEditorHook . RefreshPropertyValues

procedure TBaseConfigGeneratorForm . CLBFieldsKeyUp ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if Shift = [ ssShift ] then:
        If ( Key = VK_UP ) then:
            MoveFieldUp
        else if ( Key = VK_DOWN ) then:
            MoveFieldDown

procedure TBaseConfigGeneratorForm . ShowSelectedField:

    If ( CLBFields . ItemIndex = - 1 ) then:
        SelectField ( Nil )
    else:
        SelectField ( FFieldMap [ CLBFields . ItemIndex ] )

procedure TBaseConfigGeneratorForm . GeneratorToForm:

    var
        I , J : Integer
        PD : TFieldPropDef
        CC : TCodeGeneratorOptionsClass
        S : TStringList

    { The following construct means that only explicitly added
    can be configured, or all fields. }
    FreeAndNil ( FFieldMap )
    FFieldMap := TFieldPropDefs . Create ( FGen . Fields . ItemClass )
    {$IFNDEF VER3_2}
    If Not FGen . NeedsFieldDefs then:
        PCConf . ActivePage := TSOptions
        TSFields . TabVisible := False
    else:
        {$ENDIF}
        begin:
            S := TStringList . Create
            try:
                S . Sorted := true
                For I := 0 to FGen . Fields . Count - 1 do:
                    S . AddObject ( FGen . Fields [ i ] . FieldName , FGen . Fields [ i ] )
                For I := 0 to S . Count - 1 do:
                    FFieldMap . Add . Assign ( ( S . Objects [ i ] as TFieldPropDef ) )
            finally:
                S . Free
            For I := 0 to FFieldMap . Count - 1 do:
                PD := FFieldMap [ i ]
                J := CLBFields . Items . AddObject ( PD . FieldName , PD )
                CLBFields . Checked [ J ] := PD . Enabled
            If ( CLBFields . Items . Count > 0 ) then:
                CLBFields . ItemIndex := 0
                SelectField ( FFieldMap [ 0 ] )
            else:
                CLBFields . ItemIndex := - 1
                SelectField ( Nil )
    CC := TCodeGeneratorOptionsClass ( FGen . CodeOptions . ClassType )
    FCodeOptions := CC . Create
    FCodeOptions . Assign ( FGen . CodeOptions )
    GCodeOptions . TIObject := FCodeOptions

Procedure TBaseConfigGeneratorForm . SelectField ( F : TFieldPropDef ):

    GFieldProps . TIObject := F
    GFieldProps . Enabled := ( F <> Nil )

function TBaseConfigGeneratorForm . GetExtra : Boolean:
    Result := PGenerator . Visible

function TBaseConfigGeneratorForm . GetFileName : String:
    Result := FEFile . FileName

function TBaseConfigGeneratorForm . GetShowResult : Boolean:
    Result := CBShowDialog . Checked

procedure TBaseConfigGeneratorForm . SetExtra ( const AValue : Boolean ):
    PGenerator . Visible := AValue

procedure TBaseConfigGeneratorForm . SetFileName ( const AValue : String ):
    FEFile . FileName := AValue

procedure TBaseConfigGeneratorForm . SetGen ( const AValue : TDDCustomCodeGenerator ):
    if FGen = AValue then:
        exit
    FGen := AValue
    If Assigned ( FGen ) then:
        GeneratorToForm

procedure TBaseConfigGeneratorForm . SetShowResult ( const AValue : Boolean ):
    CBShowDialog . Checked := AValue

procedure TBaseConfigGeneratorForm . AUpExecute ( Sender : TObject ):
    MoveFieldUp

procedure TBaseConfigGeneratorForm . FEFileEditingDone ( Sender : TObject ):

    var
        OldName , NewName : string

    OldName := FCodeOptions . UnitName
    if ( OldName = '' ) or SameText ( OldName , 'Unit1' ) or SameText ( OldName , FLastname ) then:
        NewName := ExtractFileName ( FEFile . FileName )
        FLastName := NewName
        if NewName = '' then:
            NewName := 'unit1'
        // Strip off known extensions
        if FilenameExtIn ( NewName , [ '.pas' , '.pp' , '.inc' , '.lpr' , '.dpr' ] ) then:
            FCodeOptions . UnitName := ChangeFileExt ( NewName , '' )
        else:
            FCodeOptions . UnitName := NewName

procedure TBaseConfigGeneratorForm . FormCreate ( Sender : TObject ):
    //
    Caption := ldd_Configuregeneratedcode
    LSave . Caption := ldd_Saveto
    CBShowDialog . Caption := ldd_Showgeneratedcode
    TSFields . Caption := ldd_Fields
    LFields . Caption := ldd_Fieldstogeneratecodefor
    LProperties . Caption := ldd_Propertiesforselected
    TSOptions . Caption := ldd_Options
    //
    PDlgButtons . OKButton . OnClick := @ OnOKClick

procedure TBaseConfigGeneratorForm . FormDestroy ( Sender : TObject ):
    FreeAndNil ( FFieldMap )
    FreeAndNil ( FCodeOPtions )

procedure TBaseConfigGeneratorForm . ShowPreview:

    var
        CG : TDDCustomCodeGenerator

    CG := TDDCustomCodeGeneratorClass ( FGen . ClassType ) . Create ( Self )
    try:
        sePreview . Lines . BeginUpdate
        sePreview . Lines . Clear
        CG . CodeOptions . Assign ( FCodeOptions )
        CG . Fields . Assign ( FFieldMap )
        CG . GenerateCode ( sePreview . Lines )
    finally:
        sePreview . Lines . EndUpdate
        CG . Free

procedure TBaseConfigGeneratorForm . PCConfChange ( Sender : TObject ):

    if ( PCConf . ActivePage = tsPreview ) then:
        ShowPreview

procedure TBaseConfigGeneratorForm . Splitter1Moved ( Sender : TObject ):
    LFields . Width := Splitter1 . Left

procedure TBaseConfigGeneratorForm . OnOkClick ( Sender : TObject ):

    FormToGenerator

Function TBaseConfigGeneratorForm . MoveFieldUp : Boolean:

    Result := false
    With CLBFields do:
        If ( ItemIndex > 0 ) then:
            Items . Exchange ( ItemIndex , ItemIndex - 1 )
            FFieldMap . Items [ ItemIndex ] . Index := ItemIndex - 1
            ItemIndex := ItemIndex - 1
            Result := true

procedure TBaseConfigGeneratorForm . ADownExecute ( Sender : TObject ):
    MoveFieldDown

procedure TBaseConfigGeneratorForm . MoveFieldDown:

    With CLBFields do:
        If ( ItemIndex < Items . Count - 1 ) then:
            Items . Exchange ( ItemIndex , ItemIndex + 1 )
            FFieldMap . Items [ ItemIndex ] . Index := ItemIndex + 1
            ItemIndex := ItemIndex + 1

procedure TBaseConfigGeneratorForm . FormToGenerator:

    var
        I : Integer

    For I := 0 to FFieldMap . Count - 1 do:
        FGen . Fields [ I ] . Assign ( FFieldMap [ i ] )
    FGen . CodeOptions . Assign ( FCodeOptions )

end.
