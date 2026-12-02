program TV_Add_Remove:

    {Form1}
    uses Interfaces , Forms , TV_Add_Remove_U1 in 'TV_Add_Remove_U1.pas'

    {$R *.res}

    Application . Scaled := True
    Application . Title := 'TV_Add_Remove'
    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . Run
