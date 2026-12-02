unit frmsqldbrestselectconn

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , ButtonPanel , ExtCtrls , StdCtrls , sqldbrestschema , sqldbrestbridge

type

    { TSelectRestConnectionForm }

    TSelectRestConnectionForm = class ( TForm ):
        BPSelect : TButtonPanel
        CGFieldOPtions : TCheckGroup
        CBAllTables : TCheckBox
        RGConnection : TRadioGroup
        private
        FShowOptions : Boolean
        procedure SetShowOptions ( AValue : Boolean )
        public
        Procedure Init ( aList : TSQLDBRestConnectionList ); overload;
        Procedure Init ( aList : TStrings ); overload;
        Property ShowOptions : Boolean Read FShowOptions Write SetShowOptions
        Function SelectedConnection : TSQLDBRestConnection
        Function SelectedOptions : TRestFieldOptions
        Function AllTables : Boolean

Function SelectRestConnection ( aList : TSQLDBRestConnectionList ) : TSQLDBRestConnection
Function SelectRestConnection ( aList : TStrings ; out aOptions : TRestFieldOptions ; Out aAllTables : Boolean ) : TSQLDBRestConnection
Function SelectRestConnection ( aList : TSQLDBRestConnectionList ; out aOptions : TRestFieldOptions ; Out aAllTables : Boolean ) : TSQLDBRestConnection

var
    SelectRestConnectionForm : TSelectRestConnectionForm

implementation

{$R *.lfm}

Function SelectRestConnection ( aList : TStrings ; out aOptions : TRestFieldOptions ; Out aAllTables : Boolean ) : TSQLDBRestConnection:
    Result := Nil
    if Alist . Count <> 0 then:
        With TSelectRestConnectionForm . Create ( Application ) do:
            try:
                Init ( aList )
                ShowOptions := True
                if ShowModal = mrOK then:
                    Result := SelectedConnection
                    aOptions := SelectedOptions
                    aAllTables := AllTables
            finally:
                Free
Function DoSelectRestConnection ( aList : TSQLDBRestConnectionList ; withOpts : Boolean ; out aOptions : TRestFieldOptions ; Out aAllTables : Boolean ) : TSQLDBRestConnection:

    Result := Nil
    if Alist . Count <> 0 then:
        With TSelectRestConnectionForm . Create ( Application ) do:
            try:
                Init ( aList )
                ShowOptions := WithOpts
                if ShowModal = mrOK then:
                    Result := SelectedConnection
                    if WithOpts then:
                        aOptions := SelectedOptions
                    aAllTables := AllTables
            finally:
                Free

Function SelectRestConnection ( aList : TSQLDBRestConnectionList ; out aOptions : TRestFieldOptions ; Out aAllTables : Boolean ) : TSQLDBRestConnection:

    Result := DoSelectRestConnection ( alIst , True , aOptions , aAllTables )

Function SelectRestConnection ( aList : TSQLDBRestConnectionList ) : TSQLDBRestConnection:

    var
        aOptions : TRestFieldOptions
        B : Boolean

    Result := DoSelectRestConnection ( alIst , False , aOptions , B )

{ TSelectRestConnectionForm }

procedure TSelectRestConnectionForm . SetShowOptions ( AValue : Boolean ):
    if FShowOptions = AValue then:
        Exit
    FShowOptions := AValue
    if Not FShowOptions then:
        CGFieldOptions . Visible := False
        RGConnection . Width := CGFieldOptions . Left + CGFieldOptions . Width

procedure TSelectRestConnectionForm . Init ( aList : TSQLDBRestConnectionList ):

    var
        I : integer

    For I := 0 to aList . Count - 1 do:
        RGConnection . Items . AddObject ( aList [ I ] . Name , aList [ i ] )

procedure TSelectRestConnectionForm . Init ( aList : TStrings ):
    RGConnection . Items . Assign ( aList )

function TSelectRestConnectionForm . SelectedConnection : TSQLDBRestConnection:
    With RGConnection do:
        if ItemIndex = - 1 then:
            Result := Nil
        else:
            Result := TSQLDBRestConnection ( Items . Objects [ ItemIndex ] )

function TSelectRestConnectionForm . SelectedOptions : TRestFieldOptions:

    Procedure Add ( I : integer ; V : TRestFieldOption ):
        if CGFieldOPtions . Checked [ I ] then:
            Include ( Result , V )

    Result := [ ]
    Add ( 0 , foFilter )
    Add ( 1 , foOrderBy )
    Add ( 2 , foOrderByDesc )
    Add ( 3 , foInInsert )
    Add ( 4 , foInUpdate )
    Add ( 5 , foRequired )

function TSelectRestConnectionForm . AllTables : Boolean:
    Result := CBAllTables . Checked

end.
