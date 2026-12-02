unit frmIntervals

{$mode ObjFPC}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , TAGraph

type
    TIntervalsFrame = class ( TFrame ):
        ChartIntervals : TChart
        private

        public

implementation

{$R *.lfm}

end.
