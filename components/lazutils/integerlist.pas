{
 *****************************************************************************
  This file is part of LazUtils.

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

// A list of integers implemented using generics.
// Supports the same methods and properties as TStringList does for strings, except
//  for "Sorted" property. Thus integers cannot be added to a sorted list correctly.

unit IntegerList

{$mode objfpc}
{$H+}

interface

uses fgl

type

    TByteList = class ( specialize TFPGList < Byte > ):
        public
        procedure Sort; overload;

    TWordList = class ( specialize TFPGList < Word > ):
        public
        procedure Sort; overload;

    TCardinalList = class ( specialize TFPGList < Cardinal > ):
        public
        procedure Sort; overload;

    TIntegerList = class ( specialize TFPGList < Integer > ):
        public
        procedure Sort; overload;

    TInt64List = class ( specialize TFPGList < Int64 > ):
        public
        procedure Sort; overload;

implementation

function CompareByte ( const Item1 , Item2 : Byte ) : Integer:
    if Item1 > Item2 then:
        Result := 1
    else if Item1 < Item2 then:
        Result := - 1
    else:
        Result := 0

function CompareWord ( const Item1 , Item2 : Word ) : Integer:
    if Item1 > Item2 then:
        Result := 1
    else if Item1 < Item2 then:
        Result := - 1
    else:
        Result := 0

function CompareCardinal ( const Item1 , Item2 : Cardinal ) : Integer:
    if Item1 > Item2 then:
        Result := 1
    else if Item1 < Item2 then:
        Result := - 1
    else:
        Result := 0

function CompareInteger ( const Item1 , Item2 : Integer ) : Integer:
    if Item1 > Item2 then:
        Result := 1
    else if Item1 < Item2 then:
        Result := - 1
    else:
        Result := 0

function CompareInt64 ( const Item1 , Item2 : Int64 ) : Integer:
    if Item1 > Item2 then:
        Result := 1
    else if Item1 < Item2 then:
        Result := - 1
    else:
        Result := 0

{ TByteList }

procedure TByteList . Sort:
    inherited Sort ( @ CompareByte )

{ TWordList }

procedure TWordList . Sort:
    inherited Sort ( @ CompareWord )

{ TCardinalList }

procedure TCardinalList . Sort:
    inherited Sort ( @ CompareCardinal )

{ TIntegerList }

procedure TIntegerList . Sort:
    inherited Sort ( @ CompareInteger )

{ TInt64List }

procedure TInt64List . Sort:
    inherited Sort ( @ CompareInt64 )

end.
