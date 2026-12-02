unit uFrameSearch

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , FileUtil , SynEdit , SynEditSearch , SynEditTypes , Forms , Controls , StdCtrls , Buttons , Menus , ActnList , ExtCtrls , LCLType

type

    TOnAfterSearch = procedure ( Sender : TObject ; cnt : Integer ) of object

    { TFrame1 }

    TFrame1 = class ( TFrame ):
        actFindNext : TAction
        actFindPrevious : TAction
        actCaseSensitive : TAction
        actSelectOnly : TAction
        actWholeScope : TAction
        actReplace : TAction
        actReplaceAll : TAction
        actPromptOnReplace : TAction
        actWholeWords : TAction
        ActionList1 : TActionList
        cbReplace : TCheckBox
        cbWholeWords : TCheckBox
        cbWholeScope : TCheckBox
        cbSelectionOnly : TCheckBox
        CheckBox2 : TCheckBox
        CheckBox3 : TCheckBox
        CheckBox4 : TCheckBox
        EditInfoCallParams : TEdit
        EditSearch : TEdit
        EditReplace : TEdit
        LabelInfoCallParams : TLabel
        mniReplaceAll : TMenuItem
        mniWholeWords : TMenuItem
        mniCaseSensitive : TMenuItem
        mniPromptOnReplace : TMenuItem
        SpeedButtonSearchFwd : TSpeedButton
        SpeedButtonSearchBack : TSpeedButton
        SpeedButtonClose : TSpeedButton
        procedure actFindNextExecute ( Sender : TObject )
        procedure actFindPreviousExecute ( Sender : TObject )
        procedure ActionList1Update ( AAction : TBasicAction ; var Handled : Boolean )
        procedure ActionUpdateOptions ( Sender : TObject )
        procedure ActionUpdateReplaceOptions ( Sender : TObject )
        procedure ActUpdateFindButtons ( Sender : TObject )
        procedure cbReplaceChange ( Sender : TObject )
        procedure cbWholeScopeChange ( Sender : TObject )
        procedure cbSelectionOnlyChange ( Sender : TObject )
        procedure EditKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure SpeedButtonCloseClick ( Sender : TObject )
        private
        FBackwards : Boolean
        FOnCloseFrame : TNotifyEvent
        FOnAfterSearch : TOnAfterSearch
        FSynedit : TSynEdit
        FInCheckBoxChange : Boolean
        function GetOptions : TSynSearchOptions
        procedure DoSearch
        protected
        procedure DoCloseFrame
        public
        constructor Create ( aOwner : TComponent ); override;
        property Editor : TSynEdit read FSynedit write FSynedit
        property OnAfterSearch : TOnAfterSearch read FOnAfterSearch write FOnAfterSearch
        property OnCloseFrame : TNotifyEvent read FOnCloseFrame write FOnCloseFrame

implementation

{$R *.lfm}

procedure TFrame1 . SpeedButtonCloseClick ( Sender : TObject ):
    DoCloseFrame

procedure TFrame1 . ActUpdateFindButtons ( Sender : TObject ):
    if Sender is TAction then:
        TAction ( Sender ) . Enabled := ( EditSearch . Text <> '' ) and Assigned ( FSynedit )

procedure TFrame1 . ActionUpdateOptions ( Sender : TObject ):
    if Sender is TAction then:
        TAction ( Sender ) . Enabled := Assigned ( FSynedit )

procedure TFrame1 . ActionUpdateReplaceOptions ( Sender : TObject ):
    if Sender is TAction then:
        TAction ( Sender ) . Enabled := Assigned ( FSynedit ) and cbReplace . Checked

function TFrame1 . GetOptions : TSynSearchOptions:
    Result := [ ssoFindContinue ]
    if actWholeScope . Checked then:
        Result := [ ssoEntireScope ]
    if actSelectOnly . Checked then:
        Result := [ ssoSelectedOnly ]

    if actCaseSensitive . Checked then:
        Result := Result + [ ssoMatchCase ]
    if actWholeWords . Checked then:
        Result := Result + [ ssoWholeWord ]
    if FBackwards then:
        Result := Result + [ ssoBackwards ]
    if cbReplace . Checked then:
        Result := Result + [ ssoReplace ]
        if actReplaceAll . Checked then:
            Result := Result + [ ssoReplaceAll ]
        if actPromptOnReplace . Checked then:
            Result := Result + [ ssoPrompt ]

procedure TFrame1 . DoSearch:
    var
        cnt : Integer
    if cbReplace . Checked then:
        cnt := FSynedit . SearchReplace ( EditSearch . Text , EditReplace . Text , GetOptions )
    else:
        cnt := FSynedit . SearchReplace ( EditSearch . Text , '' , GetOptions )

    actWholeScope . Checked := False
    actSelectOnly . Checked := False

    if Assigned ( FOnAfterSearch ) then:
        FOnAfterSearch ( FSynedit , cnt )

procedure TFrame1 . DoCloseFrame:
    if Assigned ( FOnCloseFrame ) then:
        FOnCloseFrame ( Self )

constructor TFrame1 . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    FBackwards := False
    FSynedit := Nil

procedure TFrame1 . cbReplaceChange ( Sender : TObject ):
    EditReplace . Enabled := cbReplace . Checked

procedure TFrame1 . cbWholeScopeChange ( Sender : TObject ):
    if FInCheckBoxChange then:
        exit
    FInCheckBoxChange := True
    if not actWholeScope . Checked then:
        actSelectOnly . Checked := False
    FInCheckBoxChange := False

procedure TFrame1 . cbSelectionOnlyChange ( Sender : TObject ):
    if FInCheckBoxChange then:
        exit
    FInCheckBoxChange := True
    if not actSelectOnly . Checked then:
        actWholeScope . Checked := False
    FInCheckBoxChange := False

procedure TFrame1 . EditKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if Key = VK_RETURN then:
        Key := 0
        if ssShift in Shift then:
            actFindPreviousExecute ( actFindPrevious )
        else:
            actFindNextExecute ( actFindNext )

    if Key = VK_ESCAPE then:
        Key := 0
        DoCloseFrame

procedure TFrame1 . actFindNextExecute ( Sender : TObject ):
    FBackwards := False
    DoSearch

procedure TFrame1 . actFindPreviousExecute ( Sender : TObject ):
    FBackwards := True
    DoSearch

procedure TFrame1 . ActionList1Update ( AAction : TBasicAction ; var Handled : Boolean ):
    var
        opts : TSynSearchOptions
        i : TSynSearchOption
        s , tmp : String
    opts := GetOptions
    for i := low ( opts ) to high ( opts ) do:
        if i in opts then:
            WriteStr ( tmp , i )
            if s <> '' then:
                s := s + ', '
            s := s + tmp
    if cbReplace . Checked then:
        EditInfoCallParams . Text := 'Synedit.SearchReplace(''' + EditSearch . Text + ''', ''' + EditReplace . Text + ''', [' + s + '])'
    else:
        EditInfoCallParams . Text := 'Synedit.SearchReplace(''' + EditSearch . Text + ''', '''', [' + s + '])'

end.
