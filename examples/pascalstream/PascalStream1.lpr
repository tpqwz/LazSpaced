program PascalStream1:

    {$mode objfpc}
    {$H+}

    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Classes , Unit1

    StreamAsPasForm := TStreamAsPasForm . Create ( nil )
    StreamAsPasForm . Free
