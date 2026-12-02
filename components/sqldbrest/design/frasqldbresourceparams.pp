unit frasqldbresourceparams

{$mode objfpc}
{$H+}
{}
interface

uses Classes , SysUtils , Forms , Controls , ComCtrls , DB , sqldbrestschema , sqldbschemaedittools

type
    { TResourceParametersEditFrame }

    TResourceParametersEditFrame = class ( TBaseEditFrame ):
        ILParameters : TImageList
        LVParameters : TListView
        procedure LVParametersDblClick ( Sender : TObject )
        private
        FOnSelectParameter : TNotifyEvent
        FResource : TSQLDBRestResource
        procedure AddParameterToList ( Param : TSQLDBRestParam )
        procedure SetResource ( AValue : TSQLDBRestResource )
        procedure ShowParameter ( LI : TListItem ; Param : TSQLDBRestParam )
        protected
        procedure SetFrameData ( aData : TObject ); override;
        public
        Procedure ShowResource
        Function Modified : Boolean; override;
        Procedure SaveData; override;
        Function FrameCaption : String; override;
        Property Resource : TSQLDBRestResource Read FResource Write SetResource
        Property OnSelectParameter : TNotifyEvent Read FOnSelectParameter Write FOnSelectParameter

implementation

uses typinfo , sqldbrestconst

{$R *.lfm}

const
    idxParameters = 0
    idxParameter = 1

    { TResourceParametersEditFrame }

procedure TResourceParametersEditFrame . SetResource ( AValue : TSQLDBRestResource ):
    if FResource = AValue then:
        Exit
    FResource := AValue
    ShowResource

procedure TResourceParametersEditFrame . SetFrameData ( aData : TObject ):
    Resource := aData as TSQLDBRestResource

procedure TResourceParametersEditFrame . ShowParameter ( LI : TListItem ; Param : TSQLDBRestParam ):

    var
        i : Integer
        S : String

    LI . Data := Param
    LI . ImageIndex := idxParameter
    LI . Caption := Param . Name
    for I := 0 to LVParameters . ColumnCount - 1 do:
        LI . SubItems . Add ( '' )
    S := GetEnumName ( TypeInfo ( TFieldType ) , Ord ( Param . DataType ) )
    LI . SubItems [ 0 ] := S
    LI . SubItems [ 1 ] := Param . DefaultValue

procedure TResourceParametersEditFrame . LVParametersDblClick ( Sender : TObject ):
    if Assigned ( OnSelectParameter ) and Assigned ( LVParameters . Selected ) And Assigned ( LVParameters . Selected . Data ) then:
        OnSelectParameter ( TSQLDBRestResource ( LVParameters . Selected . Data ) )

procedure TResourceParametersEditFrame . AddParameterToList ( Param : TSQLDBRestParam ):

    var
        LI : TListItem

    LI := LVParameters . Items . Add
    ShowParameter ( LI , Param )

procedure TResourceParametersEditFrame . ShowResource:

    var
        I : Integer

    With LVParameters . Items do:
        BeginUpdate
        try:
            Clear
            if Not assigned ( Resource ) then:
                exit
            For I := 0 to Resource . Parameters . Count - 1 do:
                AddParameterToList ( Resource . Parameters [ I ] )
        finally:
            EndUpdate

function TResourceParametersEditFrame . Modified : Boolean:
    Result := False

procedure TResourceParametersEditFrame . SaveData:
    // nothing to do

function TResourceParametersEditFrame . FrameCaption : String:
    if FResource = Nil then:
        Result := SUnknownObject
    else:
        Result := Resource . ResourceName
    Result := Format ( SEditObjectParameter , [ Result ] )

end.
