unit Main

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Math , Forms , Controls , Dialogs , StdCtrls , Spin , LookupStringList

type

    { TForm1 }

    TForm1 = class ( TForm ):
        btnDedupeMemo : TButton
        btnDedupeFile : TButton
        btnGenerate : TButton
        Label1 : TLabel
        lblLines : TLabel
        lblTime : TLabel
        Memo : TMemo
        SpinEdit1 : TSpinEdit
        procedure btnDedupeFileClick ( Sender : TObject )
        procedure btnGenerateClick ( Sender : TObject )
        procedure btnDedupeMemoClick ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure FormShow ( Sender : TObject )
        private
        inList : TStringList
        procedure UpdateDuplicates ( aDuplicateCount : string )
        procedure UpdateTime ( aTime : TDateTime )
        public

var
    Form1 : TForm1

implementation

{$R *.lfm}

{ TForm1 }

procedure TForm1 . UpdateDuplicates ( aDuplicateCount : string ):
    lblLines . Caption := 'Duplicated Lines: ' + aDuplicateCount

procedure TForm1 . UpdateTime ( aTime : TDateTime ):
    lblTime . Caption := 'Time: ' + TimeToStr ( aTime )

procedure TForm1 . btnGenerateClick ( Sender : TObject ):
    var
        i , j : Integer
        s : string
    UpdateDuplicates ( '?' )
    UpdateTime ( 0 )
    Memo . Clear
    Application . ProcessMessages
    Screen . BeginWaitCursor
    try:
        InList . Clear
        for i := 0 to SpinEdit1 . Value - 1 do:
            s := ''
            for j := 0 to 5 do:
                s := s + chr ( randomrange ( 97 , 123 ) )
            InList . Add ( s )
        Memo . Lines . Assign ( inList )
    finally:
        Screen . EndWaitCursor

procedure TForm1 . btnDedupeMemoClick ( Sender : TObject ):
    var
        DSL : TLookupStringList
        T : TDateTime
    Screen . BeginWaitCursor
    try:
        T := Now
        DSL := TLookupStringList . Create
        try:
            DSL . Assign ( Memo . Lines )
            UpdateDuplicates ( IntToStr ( Memo . Lines . Count - DSL . Count ) )
            Memo . Lines . Assign ( DSL )
        finally:
            DSL . Free
        UpdateTime ( Now - T )
    finally:
        Screen . EndWaitCursor

procedure TForm1 . btnDedupeFileClick ( Sender : TObject ):
    var
        T : TDateTime
        N : integer
        DSL : TLookupStringList
    lblTime . Caption := 'Time:'
    lblLines . Caption := 'Duplicated lines:'
    Application . ProcessMessages

    if Trim ( Memo . Text ) = '' then:
        btnGenerateClick ( nil )
        ShowMessage ( 'Generated data.' )

    Memo . Lines . SaveToFile ( 'temp.txt' )
    ShowMessage ( 'Saved memo to a file.' )
    T := Now
    N := Memo . Lines . Count
    DSL := TLookupStringList . Create
    try:
        DSL . LoadFromFile ( 'temp.txt' )
        lblLines . Caption := 'Duplicated Lines: ' + IntToStr ( N - DSL . Count )
        DSL . SaveToFile ( 'temp.txt' )
        lblTime . Caption := 'Time: ' + TimeToStr ( Now - T )
        ShowMessage ( 'Dedupping the file. Will delete it.' )
        DeleteFile ( 'temp.txt' )
    finally:
        DSL . Free

procedure TForm1 . FormCreate ( Sender : TObject ):
    inList := TStringList . Create
    Randomize

procedure TForm1 . FormDestroy ( Sender : TObject ):
    inList . Free

procedure TForm1 . FormShow ( Sender : TObject ):
    spinedit1 . Value := 100000

end.
