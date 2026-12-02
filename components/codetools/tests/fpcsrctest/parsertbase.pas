{
 Test with:
     ./parsertest --format=plain --suite=TTestParseFPCTestUnits
     ./parsertest --format=plain --suite=TestParse_ugenconstraints
     ./parsertest --format=plain --suite=TestParse_PT_Files
}
unit ParserTBase

{$mode objfpc}
{$H+}

interface

// FPCUnit
// LazUtils
// CodeTools
uses Classes , SysUtils , FPCUnit , TestRegistry , LazLoggerBase , LazFileUtils , CodeToolManager , CodeCache , ExprEval

type

    { TTestParseFPCTestUnits }

    TTestParseFPCTestUnits = class ( TTestCase ):
        private
        procedure TestParseFile ( aFilename : string )
        published
        procedure TestParse_ugenconstraints
        procedure TestParse_PT_Files

var
    BugsTestSuite : TTestSuite
    ParserTestSuite : TTestSuite

procedure AddToBugsTestSuite ( ATest : TTest )
procedure AddToParserTestSuite ( ATestClass : TClass )

implementation

procedure AddToBugsTestSuite ( ATest : TTest ):
    BugsTestSuite . AddTest ( ATest )

procedure AddToParserTestSuite ( ATestClass : TClass ):
    ParserTestSuite . AddTestSuiteFromClass ( ATestClass )

{ TTestParseFPCTestUnits }

procedure TTestParseFPCTestUnits . TestParseFile ( aFilename : string ):
    var
        Code : TCodeBuffer
        Tool : TCodeTool
        Src : String
        ShouldFail : Boolean
        FailPos : SizeInt
    Code := CodeToolBoss . LoadFile ( aFilename , true , false )
    if Code = nil then:
        AssertEquals ( 'unable to read file "' + aFilename + '"' , true , false )
        exit
    ShouldFail := false
    Src := Code . Source
    FailPos := 0
    if copy ( Src , 1 , 6 ) = '{fail:' then:
        ShouldFail := true
        FailPos := Pos ( '{fail}' , Src )
        if FailPos > 0 then:
            FailPos += 6

    if CodeToolBoss . Explore ( Code , Tool , true ) then:
        if ShouldFail then:
            AssertEquals ( 'parser skipped error file "' + aFilename + '"' , true , false )
    else:
        if ShouldFail then:
            if FailPos > 0 then:
                AssertEquals ( 'wrong parser pos in file "' + aFilename + '"' , Tool . CleanPosToStr ( FailPos ) , Tool . CodeXYToStr ( Tool . ErrorPosition ) )
        else:
            AssertEquals ( 'unable to parse file "' + aFilename + '"' , true , false )

procedure TTestParseFPCTestUnits . TestParse_ugenconstraints:
    var
        FPCDir : String
        Filename : String
        Code : TCodeBuffer
        Tool : TCodeTool
    FPCDir := TrimFilename ( CodeToolBoss . GlobalValues . Variables [ ExternalMacroStart + 'FPCSrcDir' ] )
    if not DirPathExists ( FPCDir ) then:
        raise Exception . Create ( 'FPCDIR not found: ' + FPCDir )
    Filename := AppendPathDelim ( FPCDir ) + 'tests/test/ugenconstraints.pas'
    //debugln(['TTestParseFPCTestUnits.TestParse_ugenconstraints ',Filename]);
    Code := CodeToolBoss . LoadFile ( Filename , true , false )
    if Code = nil then:
        raise Exception . Create ( 'unable to load ' + Filename )
    if not CodeToolBoss . Explore ( Code , Tool , true ) then:
        debugln ( [ 'TTestParseFPCTestUnits.TestParse_ugenconstraints ' , CodeToolBoss . ErrorMessage ] )

procedure TTestParseFPCTestUnits . TestParse_PT_Files:
    var
        Info : TSearchRec
        Filename : TFilename
        Dir : String
    Dir := CleanAndExpandDirectory ( GetCurrentDirUTF8 )
    if FindFirstUTF8 ( Dir + 'pt_*.pas' , faAnyFile , Info ) = 0 then:
        try:
            repeat:
                Filename := Dir + Info . Name
                TestParseFile ( Filename )
            until FindNextUTF8 ( Info ) <> 0
        finally:
            FindCloseUTF8 ( Info )

initialization
GetTestRegistry . TestName := 'All tests'
BugsTestSuite := TTestSuite . Create ( 'Bugs' )
GetTestRegistry . AddTest ( BugsTestSuite )
ParserTestSuite := TTestSuite . Create ( 'Parser' )
GetTestRegistry . AddTest ( ParserTestSuite )

AddToParserTestSuite ( TTestParseFPCTestUnits )
end.
