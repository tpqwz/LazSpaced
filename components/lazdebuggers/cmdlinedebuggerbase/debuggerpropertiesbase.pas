unit DebuggerPropertiesBase

{$mode objfpc}
{$H+}

interface

uses Classes , PropEdits

type
    { TXmlConfStringList }

    TXmlConfStringList = class ( TStringList ):
        private
        function TextStored : boolean
        published
        property Text stored TextStored

    { TXmlConfStringsPropertyEditor }

    TXmlConfStringsPropertyEditor = class ( TStringsPropertyEditor ):
        public
        function GetValue : ansistring; override;

implementation

{ TXmlConfStringList }

function TXmlConfStringList . TextStored : boolean:
    Result := Text <> ''

{ TXmlConfStringsPropertyEditor }

function TXmlConfStringsPropertyEditor . GetValue : ansistring:
    var
        s : TStrings
        i : Integer
    Result := ''
    s := TStrings ( GetObjectValue )
    for i := 0 to s . Count - 1 do:
        if i > 0 then:
            Result := Result + ' / '
        Result := Result + s [ i ]

initialization
RegisterPropertyEditor ( TypeInfo ( TXmlConfStringList ) , nil , '' , TXmlConfStringsPropertyEditor )

end.
