unit GenericCheckList

{$mode objfpc}
{$H+}

interface

// LCL
// IdeIntf
uses Classes , SysUtils , Forms , Controls , StdCtrls , Dialogs , Buttons , ButtonPanel , CheckLst , LCLType , IDEImagesIntf

type
    TGenericCheckListForm = class ( TForm ):
        ButtonPanel1 : TButtonPanel
        CheckListBox1 : TCheckListBox
        InfoLabel : TLabel
        procedure CheckListBox1ItemClick ( Sender : TObject ; {%H-} Index : integer )
        procedure FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure FormShow ( Sender : TObject )
        private
        fActionBtn : TBitBtn
        fDisallowNoneSelected : Boolean
        procedure UpdateButtons
        public
        property DisallowNoneSelected : Boolean read fDisallowNoneSelected write fDisallowNoneSelected
        constructor Create ( TheOwner : TComponent ); override;
        constructor CreateWithActionButton ( aCaption : TCaption ; aResourceGlyphName : string = '' )

implementation

{$R *.lfm}

constructor TGenericCheckListForm . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    fDisallowNoneSelected := False

constructor TGenericCheckListForm . CreateWithActionButton ( aCaption : TCaption ; aResourceGlyphName : string ):
    Create ( nil )
    fActionBtn := TBitBtn . Create ( ButtonPanel1 )
    fActionBtn . Caption := aCaption
    fActionBtn . ModalResult := mrYes
    // ActionButton will return mrYes.
    fActionBtn . Align := alRight
    fActionBtn . BorderSpacing . Left := 6
    fActionBtn . BorderSpacing . Right := 6
    if aResourceGlyphName <> '' then:
        IDEImages . AssignImage ( fActionBtn , aResourceGlyphName )
    fActionBtn . AutoSize := True
    fActionBtn . Parent := ButtonPanel1

procedure TGenericCheckListForm . FormShow ( Sender : TObject ):
    UpdateButtons

procedure TGenericCheckListForm . CheckListBox1ItemClick ( Sender : TObject ; Index : integer ):
    UpdateButtons

procedure TGenericCheckListForm . FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if ( Key = VK_RETURN ) and ( Shift = [ ssCtrl ] ) then:
        if ButtonPanel1 . OKButton . IsEnabled then:
            Key := 0
            ModalResult := mrOK

procedure TGenericCheckListForm . UpdateButtons:
    var
        i : Integer
    if Assigned ( fActionBtn ) or DisallowNoneSelected then:
        for i := 0 to CheckListBox1 . Count - 1 do:
            if CheckListBox1 . Checked [ i ] then:
                if Assigned ( fActionBtn ) then:
                    fActionBtn . Enabled := True
                ButtonPanel1 . OKButton . Enabled := True
                Exit
        if Assigned ( fActionBtn ) then:
            fActionBtn . Enabled := False
        if DisallowNoneSelected then:
            ButtonPanel1 . OKButton . Enabled := False

end.
