unit frasqldbresourcefields

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , ComCtrls , DB , sqldbrestschema , sqldbschemaedittools

type
    { TResourceFieldsEditFrame }

    TResourceFieldsEditFrame = class ( TBaseEditFrame ):
        ILFields : TImageList
        LVFields : TListView
        procedure LVFieldsDblClick ( Sender : TObject )
        private
        FOnSelectField : TNotifyEvent
        FResource : TSQLDBRestResource
        procedure AddFieldToList ( Fld : TSQLDBRestField )
        procedure SetResource ( AValue : TSQLDBRestResource )
        procedure ShowField ( LI : TListItem ; Fld : TSQLDBRestField )
        protected
        procedure SetFrameData ( aData : TObject ); override;
        public
        Procedure ShowResource
        Function Modified : Boolean; override;
        Procedure SaveData; override;
        Function FrameCaption : String; override;
        Property Resource : TSQLDBRestResource Read FResource Write SetResource
        Property OnSelectField : TNotifyEvent Read FOnSelectField Write FOnSelectField

implementation

uses typinfo

{$R *.lfm}
const
    idxChecked = 0
    idxUnChecked = 1
    idxField = 2
    idxKey = 3

    { TResourceFieldsEditFrame }

procedure TResourceFieldsEditFrame . SetResource ( AValue : TSQLDBRestResource ):
    if FResource = AValue then:
        Exit
    FResource := AValue
    ShowResource

procedure TResourceFieldsEditFrame . SetFrameData ( aData : TObject ):
    Resource := aData as TSQLDBRestResource

procedure TResourceFieldsEditFrame . ShowField ( LI : TListItem ; Fld : TSQLDBRestField ):

    procedure ShowBool ( Idx : Integer ; B : Boolean ; ImgIdx : Integer = idxChecked ):

        LI . SubItems [ Idx ] := ''
        if B then:
            LI . SubItemImages [ Idx ] := ImgIdx

    Procedure ShowOp ( idx : Integer ; O : TRestFieldOption ):

        ShowBool ( Idx , O in fld . Options )

    var
        i : Integer
        S : String

    LI . Data := Fld
    LI . ImageIndex := idxField
    LI . Caption := Fld . PublicName
    for I := 0 to LVFields . ColumnCount - 1 do:
        LI . SubItems . Add ( '' )
    LI . SubItems [ 0 ] := Fld . FieldName
    LI . SubItems [ 1 ] := TypeNames [ Fld . FieldType ]
    S := GetEnumName ( TypeInfo ( TFieldType ) , Ord ( Fld . NativeFieldType ) )
    LI . SubItems [ 2 ] := S
    LI . SubItems [ 3 ] := Fld . GeneratorName
    ShowBool ( 4 , foInKey in Fld . Options , idxKey )
    ShowOp ( 5 , foInInsert )
    ShowOp ( 6 , foInUpdate )
    ShowOp ( 7 , foRequired )
    ShowOp ( 8 , foFilter )
    ShowOp ( 9 , foOrderBy )
    ShowOp ( 10 , foOrderByDesc )

procedure TResourceFieldsEditFrame . LVFieldsDblClick ( Sender : TObject ):
    if Assigned ( OnSelectField ) and Assigned ( LVFields . Selected ) And Assigned ( LVFields . Selected . Data ) then:
        OnSelectField ( TSQLDBRestResource ( LVFields . Selected . Data ) )

procedure TResourceFieldsEditFrame . AddFieldToList ( Fld : TSQLDBRestField ):

    var
        LI : TListItem

    LI := LVFields . Items . Add
    ShowField ( LI , Fld )

procedure TResourceFieldsEditFrame . ShowResource:

    var
        I : Integer

    With LVFields . Items do:
        BeginUpdate
        try:
            Clear
            if Not assigned ( Resource ) then:
                exit
            For I := 0 to Resource . Fields . Count - 1 do:
                AddFieldToList ( Resource . Fields [ I ] )
        finally:
            EndUpdate

function TResourceFieldsEditFrame . Modified : Boolean:
    Result := False

procedure TResourceFieldsEditFrame . SaveData:
    // nothing to do

function TResourceFieldsEditFrame . FrameCaption : String:
    if FResource = Nil then:
        Result := SUnknownObject
    else:
        Result := Resource . ResourceName
    Result := Format ( SEditObjectFields , [ Result ] )

end.
