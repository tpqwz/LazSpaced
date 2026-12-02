unit project_forms_options

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// BuildIntf
// IdeIntf
// IDE
uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , StdCtrls , Buttons , LazUTF8 , ProjPackIntf , IDEOptionsIntf , IDEOptEditorIntf , ProjectIntf , IDEImagesIntf , PackageDefs , Project , LazarusIDEStrConsts

type

    { TProjectFormsOptionsFrame }

    TProjectFormsOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        FormsAddToAutoCreatedFormsBtn : TSpeedButton
        FormsAutoCreatedLabel : TLabel
        FormsAutoCreatedListBox : TListBox
        FormsAutoCreateNewFormsCheckBox : TCheckBox
        FormsAvailFormsLabel : TLabel
        FormsAvailFormsListBox : TListBox
        FormsMoveAutoCreatedFormsDownBtn : TSpeedButton
        FormsMoveAutoCreatedFormUpBtn : TSpeedButton
        FormsRemoveFromAutoCreatedFormsBtn : TSpeedButton
        lblMiddle : TLabel
        procedure FormsAddToAutoCreatedFormsBtnClick ( Sender : TObject )
        procedure FormsMoveAutoCreatedFormsDownBtnClick ( Sender : TObject )
        procedure FormsMoveAutoCreatedFormUpBtnClick ( Sender : TObject )
        procedure FormsRemoveFromAutoCreatedFormsBtnClick ( Sender : TObject )
        private
        function FirstAutoCreateFormSelected : Integer
        function FirstAvailFormSelected : Integer
        procedure SelectOnlyThisAutoCreateForm ( Index : integer )
        public
        function GetTitle : string; override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

implementation

{$R *.lfm}

{ TProjectFormsOptionsFrame }

procedure TProjectFormsOptionsFrame . SelectOnlyThisAutoCreateForm ( Index : integer ):
    var
        i : integer
    with FormsAutoCreatedListBox do:
        for i := 0 to Items . Count - 1 do:
            Selected [ i ] := ( i = Index )

procedure TProjectFormsOptionsFrame . FormsMoveAutoCreatedFormUpBtnClick ( Sender : TObject ):
    var
        i : integer
        h : string
    i := FirstAutoCreateFormSelected
    if i < 1 then:
        Exit
    with FormsAutoCreatedListBox do:
        Items . BeginUpdate
        h := Items [ i ]
        Items [ i ] := Items [ i - 1 ]
        Items [ i - 1 ] := h
        Items . EndUpdate
    SelectOnlyThisAutoCreateForm ( i - 1 )

procedure TProjectFormsOptionsFrame . FormsRemoveFromAutoCreatedFormsBtnClick ( Sender : TObject ):
    var
        i , NewPos , cmp : integer
        OldFormName : string
    FormsAutoCreatedListBox . Items . BeginUpdate
    FormsAvailFormsListBox . Items . BeginUpdate
    i := 0
    while i < FormsAutoCreatedListBox . Items . Count do:
        if FormsAutoCreatedListBox . Selected [ i ] then:
            OldFormName := FormsAutoCreatedListBox . Items [ i ]
            FormsAutoCreatedListBox . Items . Delete ( i )
            NewPos := 0
            cmp := 1
            while ( NewPos < FormsAvailFormsListBox . Items . Count ) do:
                cmp := CompareText ( FormsAvailFormsListBox . Items [ NewPos ] , OldFormName )
                if cmp < 0 then:
                    Inc ( NewPos )
                else:
                    break
            if cmp = 0 then:
                continue
            FormsAvailFormsListBox . Items . Insert ( NewPos , OldFormName )
        else:
            Inc ( i )
    FormsAvailFormsListBox . Items . EndUpdate
    FormsAutoCreatedListBox . Items . EndUpdate

function TProjectFormsOptionsFrame . FirstAutoCreateFormSelected : Integer:
    Result := 0
    while ( Result < FormsAutoCreatedListBox . Items . Count ) and ( not FormsAutoCreatedListBox . Selected [ Result ] ) do:
        inc ( Result )
    if Result = FormsAutoCreatedListBox . Items . Count then:
        Result := - 1

function TProjectFormsOptionsFrame . FirstAvailFormSelected : Integer:
    Result := 0
    while ( Result < FormsAvailFormsListBox . Items . Count ) and ( not FormsAvailFormsListBox . Selected [ Result ] ) do:
        inc ( Result )
    if Result = FormsAvailFormsListBox . Items . Count then:
        Result := - 1

procedure TProjectFormsOptionsFrame . FormsMoveAutoCreatedFormsDownBtnClick ( Sender : TObject ):
    var
        i : integer
        h : string
    i := FirstAutoCreateFormSelected
    if ( i < 0 ) or ( i >= FormsAutoCreatedListBox . Items . Count - 1 ) then:
        exit
    with FormsAutoCreatedListBox do:
        Items . BeginUpdate
        h := Items [ i ]
        Items [ i ] := Items [ i + 1 ]
        Items [ i + 1 ] := h
        Items . EndUpdate
    SelectOnlyThisAutoCreateForm ( i + 1 )

procedure TProjectFormsOptionsFrame . FormsAddToAutoCreatedFormsBtnClick ( Sender : TObject ):
    var
        i : integer
        NewFormName : string
    FormsAutoCreatedListBox . Items . BeginUpdate
    with FormsAvailFormsListBox do:
        Items . BeginUpdate
        i := 0
        while i < Items . Count do:
            if Selected [ i ] then:
                NewFormName := Items [ i ]
                Items . Delete ( i )
                FormsAutoCreatedListBox . Items . Add ( NewFormName )
            else:
                Inc ( i )
        Items . EndUpdate
    FormsAutoCreatedListBox . Items . EndUpdate

function TProjectFormsOptionsFrame . GetTitle : string:
    Result := dlgPOFroms

procedure TProjectFormsOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    FormsAutoCreatedLabel . Caption := dlgAutoCreateForms
    FormsAutoCreatedListBox . Hint := dlgAutoCreateFormsHint
    FormsAvailFormsLabel . Caption := dlgAvailableForms
    FormsAvailFormsListBox . Hint := dlgAvailableFormsHint
    FormsAutoCreateNewFormsCheckBox . Caption := dlgAutoCreateNewForms
    IDEImages . AssignImage ( FormsMoveAutoCreatedFormUpBtn , 'arrow_up' )
    IDEImages . AssignImage ( FormsMoveAutoCreatedFormsDownBtn , 'arrow_down' )
    IDEImages . AssignImage ( FormsAddToAutoCreatedFormsBtn , 'arrow_left' )
    IDEImages . AssignImage ( FormsRemoveFromAutoCreatedFormsBtn , 'arrow_right' )

procedure TProjectFormsOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    var
        Project : TProject

    procedure FillAutoCreateFormsListbox:
        var
            sl : TStrings
        sl := Project . GetAutoCreatedFormsList
        FormsAutoCreatedListBox . Items . BeginUpdate
        FormsAutoCreatedListBox . Items . Clear
        if sl <> nil then:
            FormsAutoCreatedListBox . Items . Assign ( sl )
            sl . Free
        FormsAutoCreatedListBox . Items . EndUpdate

    function IndexOfAutoCreateForm ( FormName : string ) : integer:
        var
            p : integer
            S : String
        p := Pos ( ':' , FormName )
        if p > 0 then:
            SetLength ( FormName , p - 1 )
        Result := FormsAutoCreatedListBox . Items . Count - 1
        while ( Result >= 0 ) do:
            S := FormsAutoCreatedListBox . Items [ Result ]
            p := Pos ( ':' , S )
            if p > 0 then:
                SetLength ( S , p - 1 )
            if CompareText ( S , FormName ) = 0 then:
                Exit
            Dec ( Result )

    procedure FillAvailFormsListBox:
        var
            sl : TStringListUTF8Fast
            i : integer
        FormsAvailFormsListBox . Items . BeginUpdate
        FormsAvailFormsListBox . Items . Clear

        if ( Project <> nil ) then:
            sl := TStringListUTF8Fast . Create
            try:
                for i := 0 to Project . UnitCount - 1 do:
                    if ( Project . Units [ i ] . IsPartOfProject ) and ( Project . Units [ i ] . ComponentName <> '' ) and ( Project . Units [ i ] . ResourceBaseClass in [ pfcbcForm , pfcbcCustomForm , pfcbcDataModule ] ) and ( IndexOfAutoCreateForm ( Project . Units [ i ] . ComponentName ) < 0 ) then:
                        sl . Add ( Project . Units [ i ] . ComponentName )
                sl . Sort
                FormsAvailFormsListBox . Items . Assign ( sl )
            finally:
                sl . Free
        FormsAvailFormsListBox . Items . EndUpdate

    Project := ( AOptions as TProjectIDEOptions ) . Project
    FillAutoCreateFormsListbox
    FillAvailFormsListBox
    FormsAutoCreateNewFormsCheckBox . Checked := Project . AutoCreateForms

    FormsMoveAutoCreatedFormUpBtn . ShowHint := true
    FormsMoveAutoCreatedFormsDownBtn . ShowHint := true
    FormsMoveAutoCreatedFormUpBtn . Hint := lisMMMoveSelectedItemUp
    FormsMoveAutoCreatedFormsDownBtn . Hint := lisMMMoveSelectedItemDown

procedure TProjectFormsOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    var
        Project : TProject
    Project := ( AOptions as TProjectIDEOptions ) . Project
    Project . AutoCreateForms := FormsAutoCreateNewFormsCheckBox . Checked
    Project . TmpAutoCreatedForms := FormsAutoCreatedListBox . Items

class function TProjectFormsOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TProjectIDEOptions

initialization
RegisterIDEOptionsEditor ( GroupProject , TProjectFormsOptionsFrame , ProjectOptionsForms )

end.
