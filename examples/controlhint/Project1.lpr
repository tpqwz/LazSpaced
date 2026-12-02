program Project1:

    {$MODE Delphi}

    {Form1}
    uses Forms , Interfaces , Unit1 in 'Unit1.pas'

    {$R *.res}

    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . Run
