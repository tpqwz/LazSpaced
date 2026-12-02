unit bug28861_unit2

{$mode delphi}

interface

uses bug28861_unit1

implementation

begin:
    {declaration:bug28861_unit1.TStringHelper.Twice}
    'Hello' . Twice
    {declaration:bug28861_unit1.TStringHelper.Thrice}
    'Hello' . Thrice
    {declaration:bug28861_unit1.TStringHelper.TheLength}
    'Hello' . TheLength
