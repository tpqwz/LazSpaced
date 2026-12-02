unit test_nested_result_refs

{$mode ObjFPC}
{$H+}

interface
function Simple : boolean

implementation

function Simple : boolean:
    procedure Sub1:
        procedure Sub_Sub1:
            {findrefs:11,14;9,17;11,31;4,42}
            if Result then:
        if Result then:
    function Sub2 : word:
        function Sub_Sub2 : integer:
            {findrefs:8,22}
            Result := 1
        {findrefs:6,25}
        Result := 3
    procedure Sub3:

        procedure Sub_sub3_1:
            {findrefs:11,14;9,17;11,31;4,42}
            if Result then:
        var
            {findrefs:8,33;11,36;6,39}
            Result : integer
        procedure Sub_sub3_2:
            {findrefs:8,33;11,36;6,39}
            if Result > 1 then:
        {findrefs:8,33;11,36;6,39}
        Result := - 1
    {findrefs:11,14;9,17;11,31;4,42}
    Result := false

end.
