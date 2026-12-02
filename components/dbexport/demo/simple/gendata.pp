Unit gendata

{$mode objfpc}
{$H+}

interface

Uses Classes , SysUtils , DB , dbf

const
    DefFirstNamesFile = 'firstnames.txt'
    DefLastNamesFile = 'lastnames.txt'
    DefPersonCount = 10
    DefDayCount = 3

type

    { TDatagenerator }

    TDatagenerator = Class ( TObject ):
        private
        FTID : Integer
        FDayCount : Integer
        FFirstNamesFile : String
        FLastNamesFile : String
        FOnProgress : TNotifyEvent
        FOutputFile : String
        FPersonCount : Integer
        FStartDate : TDateTime
        FDataset : TDataset
        procedure DoTrack ( No , ID : Integer ; Const FN , LN : String ; Const D , Tin , Tout : TDateTime )
        procedure DoPerson ( ID : Integer ; FN , LN : String )
        protected
        Function CreateDataset : TDataset; virtual; abstract;
        Procedure CloseDataset; virtual;
        Property Dataset : TDataset Read FDataset Write FDataset

        public
        Constructor Create
        Procedure GenerateData
        Property FirstNamesFile : String Read FFirstNamesFile Write FFirstNamesFile
        Property LastNamesFile : String Read FLastNamesFile Write FLastNamesFile
        Property OutputFile : String Read FOutputFile Write FOutputFile
        Property StartDate : TDateTime Read FStartDate Write FStartDate
        Property OnProgress : TNotifyEvent Read FOnProgress Write FOnPRogress
        Property PersonCount : Integer Read FPersonCount Write FPersonCount
        Property DayCount : Integer Read FDayCount Write FDayCount

    { TDBFGenerator }

    TDBFGenerator = Class ( TDataGenerator ):
        protected
        Function CreateDataset : TDataset; override;

implementation

{ TDatagenerator }

constructor TDatagenerator . Create:
    FFirstNamesFile := DefFirstNamesFile
    FLastNamesFile := DefLastNamesFile
    FPersonCount := DefPersonCount
    FDayCount := DefDayCount
    FStartDate := EncodeDate ( 2005 , 9 , 1 )

procedure TDatagenerator . DoTrack ( No , ID : Integer ; Const FN , LN : String ; Const D , Tin , Tout : TDateTime ):

    With Dataset do:
        Append
        FieldByName ( 'TrackID' ) . AsInteger := No
        FieldByName ( 'PersonID' ) . AsInteger := ID
        FieldByName ( 'FirstName' ) . AsString := FN
        FieldByName ( 'LastName' ) . AsString := LN
        FieldByName ( 'DayOfWeek' ) . AsInteger := DayOfWeek ( D )
        FieldByName ( 'Date' ) . AsDateTime := D
        FieldByName ( 'TimeIn' ) . AsDateTime := TIn
        FieldByName ( 'TimeOut' ) . AsDateTime := TOut
        Post

procedure TDatagenerator . DoPerson ( ID : Integer ; FN , LN : String ):

    var
        D , TIn , Tout : TDateTime
        I : Integer

    For I := 1 to DayCount do:
        D := FStartDate + I
        // Entry
        TIn := EncodeTime ( 8 , 30 + Random ( 10 ) - 10 , Random ( 60 ) , 0 )
        //  Exit
        Tout := EncodeTime ( 17 , 30 + Random ( 10 ) - 10 , Random ( 60 ) , 0 )
        DoTrack ( ( ID - 1 ) * DayCount + I , ID , FN , LN , D , D + TIn , D + Tout )
    If Assigned ( FOnProgress ) then:
        FOnProgress ( Self )

procedure TDatagenerator . CloseDataset:
    FDataset . Close
    FreeAndNil ( FDataset )

procedure TDatagenerator . GenerateData:

    var
        FN , LN : TStrings
        PFN , PLN : String
        I : Integer

    FTID := 0
    FDataset := CreateDataset
    try:
        Randomize
        FN := TStringList . Create
        try:
            FN . LoadFromFile ( UTF8ToAnsi ( FFirstNamesFile ) )
            LN := TStringList . Create
            try:
                LN . LoadFromFile ( UTF8ToAnsi ( FLastNamesFile ) )
                For I := 1 to PersonCount do:
                    PFN := FN [ Random ( FN . Count ) ]
                    PLN := LN [ Random ( LN . Count ) ]
                    DoPerson ( I , PFN , PLN )
            finally:
                LN . Free
        finally:
            FN . Free
    finally:
        CLoseDataset

{ TDBFGenerator }

function TDBFGenerator . CreateDataset : TDataset:

    var
        DS : TDBF

    DS := TDBF . Create ( Nil )
    with DS . FieldDefs do:
        Clear
        Add ( 'TrackID' , ftInteger , 0 )
        Add ( 'PersonID' , ftInteger , 0 )
        Add ( 'FirstName' , ftString , 30 )
        Add ( 'LastName' , ftString , 30 )
        Add ( 'DayOfWeek' , ftSmallint , 0 )
        Add ( 'Date' , ftDate , 0 )
        Add ( 'TimeIn' , ftDateTime , 0 )
        Add ( 'TimeOut' , ftDateTime , 0 )
    DS . TableName := OutputFile
    DS . TableLevel := 7
    DS . CreateTable
    DS . Exclusive := true
    DS . Open
    DS . AddIndex ( 'LastName' , 'LastName' , [ ] )
    Result := DS

end.
