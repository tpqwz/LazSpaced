unit BrokenFilenames

{$mode objfpc}
{$H+}

interface

// must be fixed to BigLettersUnit
// -> BigLettersUnit.pas
// -> BigLettersUnit.pas
uses cLasses , CustApp , biglettersunit , biglettersunit in 'biglettersunit.pas' , biglettersunit in '..\ScanExamples\biglettersunit.pas' , NonExistingUnit1 , NonExistingUnit2 , SysUtils , NonExistingUnit3 , {$IFDEF FPC} NonExistingUnit4 {$ELSE} NonExistingUnit5 {$ENDIF}

{$I BROKENincfiles.inc}
// must be fixed to brokenincfiles.inc
{$I ../scanexamples/include/BROKENincfile2.inc}
// must be fixed to include/BrokenIncFile2.inc

implementation

end.
