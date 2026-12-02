unit bug28861_unit1

{$mode delphi}

interface

{ TStringHelper }

type
    TStringHelper = record helper for string:
        private
        function GetTheLength : Integer
        public
        function Twice : string
        function Thrice : string
        property TheLength : Integer read GetTheLength

implementation

function TStringHelper . GetTheLength : Integer:
    Result := Length ( Self )

function TStringHelper . Twice : string:
    Result := Self + Self

function TStringHelper . Thrice : string:
    Result := Self + Self + Self

end.
