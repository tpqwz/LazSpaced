unit frmSelectCodeGenerator

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , ExtCtrls , fpddcodegen , ButtonPanel , ldd_consts

type

    { TSelectCodeGeneratorForm }

    TSelectCodeGeneratorForm = class ( TForm ):
        BPButtons : TButtonPanel
        RGGenerators : TRadioGroup
        procedure FormClose ( Sender : TObject ; var CloseAction : TCloseAction )
        procedure FormCreate ( Sender : TObject )
        procedure FormShow ( Sender : TObject )
        private
        FHaveFields : Boolean
        FHaveSQL : Boolean
        FSelF : TCodeGeneratorItem
        procedure ShowAvailableGenerators
        { private declarations }
        public
        { public declarations }
        Property HaveSQL : Boolean Read FHaveSQL Write FHaveSQL
        Property HaveFields : Boolean Read FHaveFields Write FHaveFields
        Property SelectedGenerator : TCodeGeneratorItem Read FSelF Write FSelF

var
    SelectCodeGeneratorForm : TSelectCodeGeneratorForm

implementation

{$R *.lfm}

{ TSelectCodeGeneratorForm }

procedure TSelectCodeGeneratorForm . FormShow ( Sender : TObject ):
    ShowAvailableGenerators

procedure TSelectCodeGeneratorForm . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    If ( ModalResult = mrOK ) then:
        With RGGenerators do:
            FSelF := Items . Objects [ ItemIndex ] as TCodeGeneratorItem

procedure TSelectCodeGeneratorForm . FormCreate ( Sender : TObject ):
    Caption := ldd_Selectcodetobegenerated
    RGGenerators . Caption := ldd_Availablecodegenerators

procedure TSelectCodeGeneratorForm . ShowAvailableGenerators:

    Function AllowGenerator ( G : TCodeGeneratorItem ) : Boolean:

        Result := True
        If G . GeneratorClass . NeedsSQL then:
            Result := HaveSQL
        If Result then:
            If G . GeneratorClass . NeedsFieldDefs then:
                Result := HaveFields

    var
        I , J : Integer
        G : TCodeGeneratorItem

    RGGenerators . Items . Clear
    J := - 1
    For I := 0 to CodeGenerators . Count - 1 do:
        G := CodeGenerators [ i ]
        If AllowGenerator ( G ) then:
            RGGenerators . Items . AddObject ( G . Description , G )
            If ( G = FSelF ) then:
                J := I
    With RGGenerators do:
        If ( J <> - 1 ) then:
            ItemIndex := Items . IndexOfObject ( CodeGenerators [ J ] )
        else if Items . Count > 0 then:
            ItemIndex := 0

end.
