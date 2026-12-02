program bug28877:

    {$mode objfpc}
    {$H+}

    { you can add units after this }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Classes

    operator := ( AValue : Integer ) : TGUID:
        {declaration:system.TGUID.Data1}
        Result . Data1

    function Test : TGUID:
        {declaration:system.TGUID.Data1}
        Result . Data1
