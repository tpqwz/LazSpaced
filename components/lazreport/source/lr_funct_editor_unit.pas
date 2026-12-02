unit lr_funct_editor_unit

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , StdCtrls , ExtCtrls , LR_Class , ButtonPanel , LR_Const

type

    { TLR_FunctEditorForm }

    TLR_FunctEditorForm = class ( TForm ):
        ButtonPanel1 : TButtonPanel
        Label1 : TLabel
        Label2 : TLabel
        ListBox1 : TListBox
        ListBox2 : TListBox
        Panel1 : TPanel
        Splitter1 : TSplitter
        procedure FormClose ( Sender : TObject ; var {%H-} CloseAction : TCloseAction )
        procedure FormCreate ( Sender : TObject )
        procedure ListBox1Click ( Sender : TObject )
        procedure ListBox2Click ( Sender : TObject )
        procedure ListBox2DblClick ( Sender : TObject )
        private
        { private declarations }
        public
        CurentFunctionDescription : TfrFunctionDescription

implementation

{$R *.lfm}

{ TLR_FunctEditorForm }

procedure TLR_FunctEditorForm . FormCreate ( Sender : TObject ):
    var
        i , j : integer
        F : TfrFunctionLibrary
        FD : TfrFunctionDescription
    for i := 0 to frFunctionsCount - 1 do:
        F := frFunctions [ i ] . FunctionLibrary
        for j := 0 to F . FunctionCount - 1 do:
            FD := F . Description [ j ]
            if Assigned ( FD ) then:
                if ListBox1 . Items . IndexOf ( FD . funGroup ) = - 1 then:
                    ListBox1 . Items . Add ( FD . funGroup )
    if ListBox1 . Items . Count > 0 then:
        ListBox1 . ItemIndex := 0
    ListBox1Click ( nil )
    CurentFunctionDescription := nil
    Caption := sFunctions

procedure TLR_FunctEditorForm . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    if ModalResult = mrOk then:
        if ( ListBox2 . Items . Count > 0 ) and ( ListBox2 . ItemIndex > - 1 ) and ( ListBox2 . ItemIndex < ListBox2 . Items . Count ) then:
            CurentFunctionDescription := TfrFunctionDescription ( ListBox2 . Items . Objects [ ListBox2 . ItemIndex ] )

procedure TLR_FunctEditorForm . ListBox1Click ( Sender : TObject ):
    var
        i , j : integer
        F : TfrFunctionLibrary
        FD : TfrFunctionDescription
        GrpName : string
    if ( ListBox1 . Items . Count > 0 ) and ( ListBox1 . ItemIndex > - 1 ) and ( ListBox1 . ItemIndex < ListBox1 . Items . Count ) then:
        GrpName := ListBox1 . Items [ ListBox1 . ItemIndex ]
        ListBox2 . Items . Clear
        for i := 0 to frFunctionsCount - 1 do:
            F := frFunctions [ i ] . FunctionLibrary
            for j := 0 to F . FunctionCount - 1 do:
                FD := F . Description [ j ]
                if Assigned ( FD ) then:
                    if FD . funGroup = GrpName then:
                        ListBox2 . Items . Add ( FD . funName )
                        ListBox2 . Items . Objects [ ListBox2 . Items . Count - 1 ] := FD
        if ListBox2 . Items . Count > 0 then:
            ListBox2 . ItemIndex := 0
        ListBox2Click ( nil )

procedure TLR_FunctEditorForm . ListBox2Click ( Sender : TObject ):
    var
        FD : TfrFunctionDescription
        S : string
    if ( ListBox2 . Items . Count > 0 ) and ( ListBox2 . ItemIndex > - 1 ) and ( ListBox2 . ItemIndex < ListBox2 . Items . Count ) then:
        FD := TfrFunctionDescription ( ListBox2 . Items . Objects [ ListBox2 . ItemIndex ] )
        if Assigned ( FD ) then:
            S := FD . funDescription
            Label1 . Caption := Copy ( S , 1 , Pos ( '/' , S ) - 1 )
            Delete ( S , 1 , Pos ( '/' , S ) )
            Label2 . Caption := S

procedure TLR_FunctEditorForm . ListBox2DblClick ( Sender : TObject ):
    ModalResult := mrOk

end.
