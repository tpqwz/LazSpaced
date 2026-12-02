unit frasqldbrestparamedit

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , StdCtrls , Spin , ExtCtrls , db , sqldbschemaedittools , sqldbrestschema

type

    { TSQLDBRestParameterEditFrame }

    TSQLDBRestParameterEditFrame = class ( TBaseEditFrame ):
        CBDataType : TComboBox
        LDefaultValue : TLabel
        lDatatype : TLabel
        edtDefaultValue : TEdit
        EName : TEdit
        LName : TLabel
        private
        FParam : TSQLDBRestParam
        procedure SetParam ( AValue : TSQLDBRestParam )
        protected
        Procedure SetFrameData ( aData : TObject ); override;
        public
        Constructor Create ( aOwner : TComponent ); override;
        Function Modified : Boolean; override;
        Procedure SaveData; override;
        Procedure ShowParam
        Function FrameCaption : String; override;
        Property Param : TSQLDBRestParam Read FParam Write SetParam

implementation

uses typinfo

{$R *.lfm}

{ TSQLDBRestParameterEditFrame }

procedure TSQLDBRestParameterEditFrame . SetParam ( AValue : TSQLDBRestParam ):
    if FParam = AValue then:
        Exit
    FParam := AValue
    ShowParam

procedure TSQLDBRestParameterEditFrame . SetFrameData ( aData : TObject ):
    Param := aData as TSQLDBRestParam

constructor TSQLDBRestParameterEditFrame . Create ( aOwner : TComponent ):

    var
        FT : TFieldType

    inherited Create ( aOwner )
    CBDataType . Items . Clear
    For FT in TFieldType do:
        if FT <> ftUnknown then:
            CBDataType . Items . Add ( GetEnumName ( TypeInfo ( TFieldType ) , Ord ( FT ) ) )

function TSQLDBRestParameterEditFrame . Modified : Boolean:

    With FParam do:
        Result := ( Name <> EName . Text ) or ( DefaultValue <> edtDefaultValue . Text ) or ( Ord ( DataType ) <> ( CBDataType . ItemIndex + 1 ) )

procedure TSQLDBRestParameterEditFrame . SaveData:

    With FParam do:
        Name := EName . Text
        DefaultValue := edtDefaultValue . Text
        DataType := TFieldType ( CBDataType . ItemIndex + 1 )

procedure TSQLDBRestParameterEditFrame . ShowParam:

    With FParam do:
        EName . Text := Name
        edtDefaultValue . Text := DefaultValue
        CBDataType . ItemIndex := Ord ( DataType ) - 1

function TSQLDBRestParameterEditFrame . FrameCaption : String:
    if FParam = Nil then:
        Result := SUnknownObject
    else:
        Result := FParam . Name
    Result := Format ( SEditObject , [ SParameter , Result ] )
    If Assigned ( Resource ) then:
        Result := SResource + ' ' + Resource . ResourceName + ' - ' + Result

end.
