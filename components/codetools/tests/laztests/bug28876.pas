program bug28876:

    {$mode objfpc}
    {$H+}

    uses Classes
    var
        AClass : TClass
    AClass := TObject
    {declaration:system.TObject.ClassName}
    AClass . ClassName
