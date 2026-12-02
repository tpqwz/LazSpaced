unit semiautotest

{$mode objfpc}
{$H+}

interface

// RTL, FCL
// LCL
// runtests
uses Classes , SysUtils , fpcunit , Interfaces , Forms , LCLType , StdCtrls , Controls , testglobals

type

    { TSemiAutomaticTest }

    TSemiAutomaticTest = class ( TTestCase ):
        protected
        FDialog : TForm
        FInstructions : TLabel
        FPass : TButton
        FFail : TButton
        public
        // Simple Yes-No dialog
        constructor Create; override;
        function ShowResultDialog ( const ATitle , AInstructions : string ) : Boolean
        // A dialog for testing the Canvas drawing
        function GetCanvasDialog ( var ADelta : TPoint ) : TForm
        // ADelta is the position where the drawing should start
        function ShowCanvasDialog ( const ATitle , AInstructions : string ) : Boolean

implementation

{ TSemiAutomaticTest }

constructor TSemiAutomaticTest . Create:
    inherited Create

    FDialog := TForm . Create ( Application )
    FDialog . Width := 240
    FDialog . Height := 240
    FDialog . Position := poScreenCenter

    FInstructions := TLabel . Create ( FDialog )
    FInstructions . Parent := FDialog
    FInstructions . Top := 10
    FInstructions . Left := 10
    FInstructions . AutoSize := False
    FInstructions . Width := FDialog . Width - 10
    FInstructions . WordWrap := True
    FInstructions . Height := 200

    FPass := TButton . Create ( FDialog )
    FPass . Parent := FDialog
    FPass . Caption := 'PASS'
    FPass . AutoSize := True
    FPass . Top := FDialog . Height - 35
    FPass . Left := 50
    FPass . ModalResult := mrYes

    FFail := TButton . Create ( FDialog )
    FFail . Parent := FDialog
    FFail . Caption := 'FAIL'
    FFail . AutoSize := True
    FFail . Top := FDialog . Height - 35
    FFail . Left := 150
    FFail . ModalResult := mrNo

function TSemiAutomaticTest . ShowResultDialog ( const ATitle , AInstructions : string ) : Boolean:
    Result := Application . MessageBox ( PChar ( AInstructions ) , PChar ( ATitle ) , MB_YESNO ) = IDYES

function TSemiAutomaticTest . GetCanvasDialog ( var ADelta : TPoint ) : TForm:
    Result := FDialog
    ADelta . X := 50
    ADelta . Y := 50

function TSemiAutomaticTest . ShowCanvasDialog ( const ATitle , AInstructions : string ) : Boolean:
    FInstructions . Caption := AInstructions
    FDialog . Caption := ATitle

    Result := FDialog . ShowModal ( ) = mrYes

end.
