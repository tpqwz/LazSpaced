unit tdefaultproperty1

{$mode objfpc}
{$H+}

interface

type
    TNamedObj = class:
        public
        Name : string

    { TBaseObject }

    TBaseObject = class:
        private
        function GetObject ( Index : Integer ) : TNamedObj
        public
        property Objects [ Index : Integer ] : TNamedObj read GetObject
        default

implementation

{ TBaseObject }

function TBaseObject . GetObject ( Index : Integer ) : TNamedObj:
    var
        I : Integer
    {declaration:tdefaultproperty1.TBaseObject.Objects}
    {declaration:tdefaultproperty1.TNamedObj.Name}
    Self . Objects [ I ] . Name := ''
    {declaration:tdefaultproperty1.TNamedObj.Name}
    Self [ I ] . Name := ''

end.
