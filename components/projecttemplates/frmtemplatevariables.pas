unit frmTemplateVariables

{$mode objfpc}
{$H+}

interface

// LCL
// ProjectTemplates
uses Classes , Controls , Forms , ExtCtrls , Grids , StdCtrls , EditBtn , ButtonPanel , ProjectTemplates , ptstrconst

type

    { TProjectVariablesForm }

    TProjectVariablesForm = class ( TForm ):
        ButtonPanel1 : TButtonPanel
        DEDestDir : TDirectoryEdit
        EProjectName : TEdit
        ProjNameLabel : TLabel
        DEDestDirLabel : TLabel
        PDescription : TPanel
        SGVariables : TStringGrid
        procedure BOKClick ( Sender : TObject )
        procedure EssentialDataChange ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure ProjectVariablesFormShow ( Sender : TObject )
        procedure SGVariablesSelectEditor ( Sender : TObject ; aCol , aRow : Integer ; var Editor : TWinControl )
        private
        FSChanged : Boolean
        FTemplates : TProjectTemplates
        FVariables : TStrings
        function GetProjectDir : String
        function GetProjectName : String
        procedure SetVariables ( const AValue : TStrings )
        public
        Property Templates : TProjectTemplates Read FTemplates Write FTemplates
        Property ProjectName : String Read GetProjectName
        Property ProjectDir : String Read GetProjectDir
        Property Variables : TStrings Read FVariables Write SetVariables
        Property SettingsChanged : Boolean Read FSChanged Write FSChanged

var
    ProjectVariablesForm : TProjectVariablesForm

implementation

{$R *.lfm}

{ TProjectVariablesForm }

procedure TProjectVariablesForm . ProjectVariablesFormShow ( Sender : TObject ):
    SGVariables . Cells [ 0 , 0 ] := SVariable
    SGVariables . Cells [ 1 , 0 ] := SValue
    SGVariables . Cells [ 2 , 0 ] := SDescription

procedure TProjectVariablesForm . SGVariablesSelectEditor ( Sender : TObject ; aCol , aRow : Integer ; var Editor : TWinControl ):
    if aCol <> 1 then:
        Editor := nil

procedure TProjectVariablesForm . BOKClick ( Sender : TObject ):

    var
        N , V : String
        I : Integer
    For I := 0 to FVariables . Count - 1 do:
        FVariables . GetNameValue ( I , N , V )
        V := SGVariables . Cells [ 1 , I + 1 ]
        if V = '' then:
            V := N
        // Let Value=Name if not given by user.
        FVariables [ i ] := N + '=' + V

procedure TProjectVariablesForm . EssentialDataChange ( Sender : TObject ):
    ButtonPanel1 . OKButton . Enabled := ( EProjectName . Text <> '' ) and ( DEDestDir . Text <> '' )

procedure TProjectVariablesForm . FormCreate ( Sender : TObject ):
    Caption := SNewFromTemplate
    ProjNameLabel . Caption := SNameforProject
    DEDestDirLabel . Caption := SCreateinDir
    PDescription . Caption := SThisProject
    // This is good for most projects and can be changed later. Only directory must be selected.
    EProjectName . Text := 'project1'
    EssentialDataChange ( Nil )

procedure TProjectVariablesForm . SetVariables ( const AValue : TStrings ):

    var
        N , V : String
        I , J : Integer

    FVariables := AValue
    If ( FVariables . Count = 0 ) then:
        SGVariables . Enabled := False
        PDescription . Caption := SNoAdditionalVars
    else:
        SGVariables . RowCount := FVariables . Count + 1
        For I := 1 to FVariables . Count do:
            FVariables . GetNameValue ( I - 1 , N , V )
            SGVariables . Cells [ 0 , I ] := N
            J := Pos ( '|' , V )
            if J > 0 then:
                SGVariables . Cells [ 1 , I ] := copy ( V , J + 1 , Length ( V ) )
                SGVariables . Cells [ 2 , I ] := copy ( V , 1 , J - 1 )
            else:
                SGVariables . Cells [ 1 , I ] := ''
                SGVariables . Cells [ 2 , I ] := V

function TProjectVariablesForm . GetProjectDir : String:
    Result := DEDestDir . Text

function TProjectVariablesForm . GetProjectName : String:
    Result := EProjectName . Text

end.
