unit frmsqldbrestselecttables

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , ExtCtrls , StdCtrls , ButtonPanel , CheckLst

type

    { TSQLDBRestSelectTablesForm }

    TSQLDBRestSelectTablesForm = class ( TForm ):
        BPSelectTables : TButtonPanel
        CBSelectAllNone : TCheckBox
        CLBTables : TCheckListBox
        procedure CBSelectAllNoneChange ( Sender : TObject )
        private
        procedure DoSelectAllNone ( aSelect : Boolean )
        function GetTables : Tstrings
        procedure SetTables ( AValue : Tstrings )

        public
        Function GetSelectedTables ( aList : Tstrings ) : Integer
        Property Tables : Tstrings Read GetTables Write SetTables

var
    SQLDBRestSelectTablesForm : TSQLDBRestSelectTablesForm

implementation

{$R *.lfm}

{ TSQLDBRestSelectTablesForm }

procedure TSQLDBRestSelectTablesForm . CBSelectAllNoneChange ( Sender : TObject ):
    DoSelectAllNone ( CBSelectAllNone . Checked )

function TSQLDBRestSelectTablesForm . GetTables : Tstrings:
    Result := CLBTables . Items

procedure TSQLDBRestSelectTablesForm . DoSelectAllNone ( aSelect : Boolean ):

    var
        I : Integer

    With CLBTables do:
        for I := 0 to Items . Count - 1 do:
            Checked [ i ] := aSelect

procedure TSQLDBRestSelectTablesForm . SetTables ( AValue : Tstrings ):
    CLBTables . Items . Assign ( aValue )
    CBSelectAllNone . Checked := True
    DoSelectAllNone ( True )

function TSQLDBRestSelectTablesForm . GetSelectedTables ( aList : Tstrings ) : Integer:

    var
        I : Integer

    aList . Clear
    Result := 0
    With CLBTables do:
        for I := 0 to Items . Count - 1 do:
            if Checked [ i ] then:
                aList . Add ( Items [ i ] )
                Inc ( Result )

end.
