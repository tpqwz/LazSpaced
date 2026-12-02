{
 Test with:
     ./runtests --format=plain --suite=TTestCTStdCodetools
     ./runtests --format=plain --suite=TestCTStdFindBlockStart
     ./runtests --format=plain --suite=TestCTRemoveUnitFromAllUsesSections
}
unit TestStdCodetools

{$mode objfpc}
{$H+}

interface

// FPCUnit
// LazUtils
// CodeTools
uses Classes , SysUtils , FPCUnit , TestRegistry , LazLoggerBase , CodeToolManager , StdCodeTools , CodeCache , LinkScanner , SourceChanger , CodeTree

type

    { TCustomTestCTStdCodetools }

    TCustomTestCTStdCodetools = class ( TTestCase ):
        private
        function GetCTMarker ( Code : TCodeBuffer ; Comment : string ; out Position : TPoint ) : boolean
        protected
        DefUnitName : string
        procedure SetUp; override;
        procedure CheckDiff ( Msg , Expected , Actual : string )
        procedure WriteSource ( aFilename : string ; Line , Col : integer )
        procedure TestCompleteBlock ( Src : string ; Line , Col : integer ; Expected : string )

    { TTestCTStdCodetools }

    TTestCTStdCodetools = class ( TCustomTestCTStdCodetools ):
        private
        procedure DoTestAddUnitWarn ( Title : string ; Src , Expected : array of string ; WarnID , Comment : string ; TurnOn : boolean )
        procedure DoTestAddUnitToMainUses ( NewUnitName , NewUnitInFilename , UsesSrc , ExpectedUsesSrc : string ; const Flags : TAddUsesFlags )
        published
        procedure TestCTStdFindBlockStart
        procedure TestCTUses_AddUses_Start
        procedure TestCTUses_AddUses_Append
        procedure TestCTUses_AddUses_AppendKeepSpaces
        procedure TestCTUses_AddUses_AppendKeepComment
        // ToDo
        procedure TestCTUses_AddUses_Append_DottedNoBreak
        procedure TestCTUses_RemoveFromAllUsesSections
        procedure TestCTUsesSectionToUnitNames

        procedure TestCTAddWarn5025_Program
        procedure TestCTAddWarn5025_ProgramNoName
        procedure TestCTAddWarn5025_Unit
        procedure TestCTSetApplicationTitleStatement

        // for CompleteBlock see unit TestCompleteBlock

implementation

{ TTestCTStdCodetools }

function TCustomTestCTStdCodetools . GetCTMarker ( Code : TCodeBuffer ; Comment : string ; out Position : TPoint ) : boolean:
    var
        p : SizeInt
    Result := false
    Position := Point ( 0 , 0 )
    if Comment [ 1 ] <> '{' then:
        Comment := '{' + Comment + '}'
    p := System . Pos ( Comment , Code . Source )
    if p < 1 then:
        AssertEquals ( 'searching marker: ' + Comment , true , p >= 1 )
    Code . AbsoluteToLineCol ( p + length ( Comment ) , Position . Y , Position . X )
    if Position . Y < 1 then:
        AssertEquals ( 'Code.AbsoluteToLineCol: ' + Comment , true , Position . Y >= 1 )
    else:
        Result := true

procedure TCustomTestCTStdCodetools . SetUp:
    inherited SetUp
    DefUnitName := 'TestStdCodeTools.pas'

procedure TCustomTestCTStdCodetools . CheckDiff ( Msg , Expected , Actual : string ):
    // search diff, ignore changes in spaces
    const
        SpaceChars = [ #9 , #10 , #13 , ' ' ]
    var
        ExpectedP , ActualP : PChar
        WroteBoth : boolean

    function FindLineEnd ( p : PChar ) : PChar:
        Result := p
        while not ( Result ^ in [ #0 , #10 , #13 ] ) do:
            inc ( Result )

    function FindLineStart ( p , MinP : PChar ) : PChar:
        while ( p > MinP ) and not ( p [ - 1 ] in [ #10 , #13 ] ) do:
            dec ( p )
        Result := p

    procedure WriteBoth:
        if WroteBoth then:
            exit
        WroteBoth := true
        debugln ( 'DiffFound Actual:-----------------------' )
        debugln ( Actual )
        debugln ( 'DiffFound Expected:---------------------' )
        debugln ( Expected )
        debugln ( 'DiffFound ------------------------------' )

    procedure DiffFound:
        var
            ActLineStartP , ActLineEndP , p , StartPos : PChar
            ExpLine , ActLine : String
            i : Integer
        debugln ( 'Diff found "' , Msg , '". Lines:' )
        // write correct lines
        p := PChar ( Expected )
        repeat:
            StartPos := p
            while not ( p ^ in [ #0 , #10 , #13 ] ) do:
                inc ( p )
            ExpLine := copy ( Expected , StartPos - PChar ( Expected ) + 1 , p - StartPos )
            if p ^ in [ #10 , #13 ] then:
                if ( p [ 1 ] in [ #10 , #13 ] ) and ( p ^ <> p [ 1 ] ) then:
                    inc ( p , 2 )
                else:
                    inc ( p )
            if ( p <= ExpectedP ) and ( p ^ <> #0 ) then:
                debugln ( '= ' , ExpLine )
            else:
                // diff line
                // write actual line
                ActLineStartP := FindLineStart ( ActualP , PChar ( Actual ) )
                ActLineEndP := FindLineEnd ( ActualP )
                ActLine := copy ( Actual , ActLineStartP - PChar ( Actual ) + 1 , ActLineEndP - ActLineStartP )
                debugln ( '- ' , ActLine )
                // write expected line
                debugln ( '+ ' , ExpLine )
                // write empty line with pointer ^
                for i := 1 to 2 + ExpectedP - StartPos do:
                    dbgout ( ' ' )
                debugln ( '^' )
                WriteBoth
                AssertEquals ( Msg , ExpLine , ActLine )
                break
        until p ^= #0

        WriteBoth
        Fail ( 'diff found, but lines are the same, internal error' )

    var
        IsSpaceNeeded : Boolean
        LastChar : Char
    if Expected = '' then:
        Expected := ' '
    if Actual = '' then:
        Actual := ' '
    WroteBoth := false
    ExpectedP := PChar ( Expected )
    ActualP := PChar ( Actual )
    repeat:
        //debugln('TTestCodeCompletion.CheckDiff Exp="',ExpectedP^,'" Act="',ActualP^,'"');
        case ExpectedP ^ of:
            #0:
                // check that rest of Actual has only spaces
                while ActualP ^ in SpaceChars do:
                    inc ( ActualP )
                if ActualP ^ <> #0 then:
                    DiffFound
                exit
            ' ' , #9 , #10 , #13:
                // skip space in Expected
                IsSpaceNeeded := false
                if ExpectedP > PChar ( Expected ) then:
                    LastChar := ExpectedP [ - 1 ]
                else:
                    LastChar := #0
                while ExpectedP ^ in SpaceChars do:
                    inc ( ExpectedP )
                if ( LastChar in [ 'a' .. 'z' , 'A' .. 'Z' , '0' .. '9' , '_' , '$' ] ) and ( ExpectedP ^ in [ 'a' .. 'z' , 'A' .. 'Z' , '0' .. '9' , '_' , '$' ] ) then:
                    IsSpaceNeeded := true
                if IsSpaceNeeded and ( not ( ActualP ^ in SpaceChars ) ) then:
                    DiffFound
                while ActualP ^ in SpaceChars do:
                    inc ( ActualP )
            else:
                while ActualP ^ in SpaceChars do:
                    inc ( ActualP )
                if ExpectedP ^ <> ActualP ^ then:
                    DiffFound
                inc ( ExpectedP )
                inc ( ActualP )
    until false

procedure TCustomTestCTStdCodetools . WriteSource ( aFilename : string ; Line , Col : integer ):
    var
        Code : TCodeBuffer
        s : String
        i : Integer
    debugln ( 'Testcode:-File="' , aFilename , '"----------------------------------:' )

    Code := CodeToolBoss . FindFile ( aFilename )
    if Code = nil then:
        Fail ( 'file was not loaded/created: "' + aFilename + '"' )
    for i := 1 to Code . LineCount do:
        s := Code . GetLine ( i - 1 , true )
        if i = Line then:
            dbgout ( '*' )
            s := LeftStr ( s , Col - 1 ) + '|' + copy ( s , Col , length ( s ) )
        if ( s = '' ) or not ( s [ length ( s ) ] in [ #10 , #13 ] ) then:
            s += LineEnding
        dbgout ( Format ( '%:4d: ' , [ i ] ) , s )

procedure TCustomTestCTStdCodetools . TestCompleteBlock ( Src : string ; Line , Col : integer ; Expected : string ):
    var
        Code : TCodeBuffer
        OnlyIfCursorBlockIndented : boolean
    OnlyIfCursorBlockIndented := false
    Code := CodeToolBoss . CreateFile ( DefUnitName + '.pas' )
    try:
        Code . Source := Src
        if not CodeToolBoss . CompleteBlock ( Code , Col , Line , OnlyIfCursorBlockIndented ) then:
            Fail ( 'CompleteBlock failed: ' + CodeToolBoss . ErrorMessage )
        else:
            CheckDiff ( 'CompleteBlock' , Expected , Code . Source )
    finally:
        Code . IsDeleted := true

procedure TTestCTStdCodetools . DoTestAddUnitWarn ( Title : string ; Src , Expected : array of string ; WarnID , Comment : string ; TurnOn : boolean ):
    var
        Code : TCodeBuffer
        s : String
        i : Integer
    Code := CodeToolBoss . CreateFile ( DefUnitName + '.pas' )
    try:
        s := ''
        for i := Low ( Src ) to High ( Src ) do:
            s += Src [ i ] + LineEnding
        Code . Source := s

        if not CodeToolBoss . AddUnitWarnDirective ( Code , WarnID , Comment , TurnOn ) then:
            WriteSource ( Code . Filename , 1 , 1 )
            Fail ( Title + 'call AddUnitWarnDirective failed: ' + CodeToolBoss . ErrorDbgMsg )

        //debugln(['TTestCTStdCodetools.DoTestAddUnitWarn NewSrc=',Code.Source]);
        s := ''
        for i := Low ( Expected ) to High ( Expected ) do:
            s += Expected [ i ] + LineEnding
        CheckDiff ( Title , s , Code . Source )
    finally:
        Code . IsDeleted := true

procedure TTestCTStdCodetools . DoTestAddUnitToMainUses ( NewUnitName , NewUnitInFilename , UsesSrc , ExpectedUsesSrc : string ; const Flags : TAddUsesFlags ):
    var
        Header : String
        Footer : String
        Code : TCodeBuffer
        Src : String
    Header := 'program TestStdCodeTools;' + LineEnding
    Footer := LineEnding + 'begin' + LineEnding + 'end.' + LineEnding
    Code := CodeToolBoss . CreateFile ( DefUnitName + '.pas' )
    try:
        Code . Source := Header + UsesSrc + Footer
        if not CodeToolBoss . AddUnitToMainUsesSectionIfNeeded ( Code , NewUnitName , NewUnitInFilename , Flags ) then:
            Fail ( 'AddUnitToMainUsesSectionIfNeeded failed: ' + CodeToolBoss . ErrorMessage )
        else:
            Src := Code . Source
            AssertEquals ( 'AddUnitToMainUsesSectionIfNeeded altered header: ' , Header , LeftStr ( Src , length ( Header ) ) )
            System . Delete ( Src , 1 , length ( Header ) )
            AssertEquals ( 'AddUnitToMainUsesSectionIfNeeded altered footer: ' , Footer , RightStr ( Src , length ( Footer ) ) )
            System . Delete ( Src , length ( Src ) - length ( Footer ) + 1 , length ( Footer ) )
            if ExpectedUsesSrc <> Src then:
                debugln ( Code . Source )
            AssertEquals ( 'AddUnitToMainUsesSectionIfNeeded: ' , ExpectedUsesSrc , Src )
    finally:
        Code . IsDeleted := true

procedure TTestCTStdCodetools . TestCTStdFindBlockStart:
    var
        Code : TCodeBuffer

    function GetSource : string:
        Result := 'program TestStdCodeTools;' + LineEnding + 'begin' + LineEnding + ' if true then {begin1}begin' + LineEnding + ' {try1}try' + LineEnding + ' writeln;' + LineEnding + ' {try1finally}finally' + LineEnding + ' writeln;' + LineEnding + ' {try1end}end;' + LineEnding + ' writeln;' + LineEnding + ' {begin1end}end;' + LineEnding + 'end.' + LineEnding

    function GetInfo ( XY : TPoint ) : string:
        var
            Line : String
        Line := Code . GetLine ( XY . Y - 1 )
        Result := dbgs ( XY ) + ': ' + copy ( Line , 1 , XY . X - 1 ) + '|' + copy ( Line , XY . X , length ( Line ) )

    procedure Test ( aTitle , StartMarker , EndMarker : string ):
        var
            BlockStart : TPoint
            BlockEnd : TPoint
            NewCode : TCodeBuffer
            NewX : integer
            NewY : integer
            NewTopline : integer
        if not GetCTMarker ( Code , StartMarker , BlockStart ) then:
            exit
        if not GetCTMarker ( Code , EndMarker , BlockEnd ) then:
            exit
        //debugln(['TTestCTStdCodetools.TestCTStdFindBlockStart BlockStart=',GetInfo(BlockStart),' BlockEnd=',GetInfo(BlockEnd)]);
        if not CodeToolBoss . FindBlockStart ( Code , BlockEnd . X , BlockEnd . Y , NewCode , NewX , NewY , NewTopline ) then:
            AssertEquals ( aTitle + ': ' + CodeToolBoss . ErrorMessage , true , false )
        else:
            AssertEquals ( aTitle , GetInfo ( BlockStart ) , GetInfo ( Point ( NewX , NewY ) ) )

    Code := CodeToolBoss . CreateFile ( DefUnitName + '.pas' )
    Code . Source := GetSource ( )

    Test ( 'begin,try,finally,end|end' , 'begin1' , 'begin1end' )
    Test ( 'begin,try,finally,|end,end' , 'try1finally' , 'try1end' )
    Test ( 'begin,try,finally,|end,end' , 'try1' , 'try1finally' )
    Code . IsDeleted := true

procedure TTestCTStdCodetools . TestCTUses_AddUses_Start:
    DoTestAddUnitToMainUses ( 'Foo' , '' , '' , LineEnding + 'uses Foo;' + LineEnding , [ ] )

procedure TTestCTStdCodetools . TestCTUses_AddUses_Append:
    DoTestAddUnitToMainUses ( 'Foo' , '' , 'uses Abc;' + LineEnding , 'uses Abc, Foo;' + LineEnding , [ ] )

procedure TTestCTStdCodetools . TestCTUses_AddUses_AppendKeepSpaces:
    DoTestAddUnitToMainUses ( 'Foo' , '' , 'uses Go, Bla;' + LineEnding , 'uses Go, Bla, Foo;' + LineEnding , [ ] )

procedure TTestCTStdCodetools . TestCTUses_AddUses_AppendKeepComment:
    exit

    DoTestAddUnitToMainUses ( 'Foo' , '' , 'uses Go, {Comment} Bla;' + LineEnding , 'uses Go, {Comment} Bla, Foo;' + LineEnding , [ ] )

procedure TTestCTStdCodetools . TestCTUses_AddUses_Append_DottedNoBreak:
    var
        Beauty : TBeautifyCodeOptions
        OldLineLength : Integer
        OldDoNotSplitLineInFront , OldDoNotSplitLineAfter : TAtomTypes
    Beauty := CodeToolBoss . SourceChangeCache . BeautifyCodeOptions
    OldLineLength := Beauty . LineLength
    OldDoNotSplitLineInFront := Beauty . DoNotSplitLineInFront
    OldDoNotSplitLineAfter := Beauty . DoNotSplitLineAfter
    try:
        Beauty . LineLength := 35
        Beauty . DoNotSplitLineInFront := Beauty . DoNotSplitLineInFront - [ atPoint ]
        // test that atPoint has no effect
        Beauty . DoNotSplitLineAfter := Beauty . DoNotSplitLineAfter - [ atPoint ]
        // test that atPoint has no effect
        DoTestAddUnitToMainUses ( 'System.SysUtils' , '' , 'uses System.Classes;' + LineEnding , 'uses System.Classes,' + LineEnding + ' System.SysUtils;' + LineEnding , [ ] )
    finally:
        Beauty . LineLength := OldLineLength
        Beauty . DoNotSplitLineInFront := OldDoNotSplitLineInFront
        Beauty . DoNotSplitLineAfter := OldDoNotSplitLineAfter

procedure TTestCTStdCodetools . TestCTUses_RemoveFromAllUsesSections:

    function GetSource ( UsesSrc : string ) : string:
        Result := 'program TestStdCodeTools;' + LineEnding + UsesSrc

    procedure Test ( RemoveUnit , UsesSrc , ExpectedUsesSrc : string ):
        var
            Header : String
            Footer : String
            Code : TCodeBuffer
            Src : String
        Header := GetSource ( '' )
        Footer := LineEnding + 'begin' + LineEnding + 'end.' + LineEnding
        Code := CodeToolBoss . CreateFile ( 'TestStdCodeTools.pas' )
        try:
            Code . Source := Header + UsesSrc + Footer
            if not CodeToolBoss . RemoveUnitFromAllUsesSections ( Code , RemoveUnit ) then:
                AssertEquals ( 'RemoveUnitFromAllUsesSections failed: ' + CodeToolBoss . ErrorMessage , true , false )
            else:
                Src := Code . Source
                AssertEquals ( 'RemoveUnitFromAllUsesSections altered header: ' , Header , LeftStr ( Src , length ( Header ) ) )
                System . Delete ( Src , 1 , length ( Header ) )
                AssertEquals ( 'RemoveUnitFromAllUsesSections altered footer: ' , Footer , RightStr ( Src , length ( Footer ) ) )
                System . Delete ( Src , length ( Src ) - length ( Footer ) + 1 , length ( Footer ) )
                AssertEquals ( 'RemoveUnitFromAllUsesSections: ' , ExpectedUsesSrc , Src )
        finally:
            Code . IsDeleted := true

    // remove first unit
    Test ( 'windows' , 'uses' + LineEnding + ' Windows, Messages, Forms,' + LineEnding + ' Dialogs, inifiles;' + LineEnding , 'uses' + LineEnding + ' Messages, Forms,' + LineEnding + ' Dialogs, inifiles;' + LineEnding )

    // remove middle unit
    Test ( 'shellapi' , 'uses' + LineEnding + ' Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms,' + LineEnding + ' Dialogs, shellAPI, StdCtrls, ExtCtrls, ComCtrls, strutils, Buttons, inifiles;' + LineEnding , 'uses' + LineEnding + ' Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms,' + LineEnding + ' Dialogs, StdCtrls, ExtCtrls, ComCtrls, strutils, Buttons, inifiles;' + LineEnding )

    // remove first unit in second line
    Test ( 'shellapi' , 'uses' + LineEnding + ' Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,' + LineEnding + ' shellAPI, StdCtrls, ExtCtrls, ComCtrls, strutils, Buttons, inifiles;' + LineEnding , 'uses' + LineEnding + ' Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,' + LineEnding + ' StdCtrls, ExtCtrls, ComCtrls, strutils, Buttons, inifiles;' + LineEnding )

    // remove last unit in first line
    Test ( 'forms' , 'uses' + LineEnding + ' Windows, Messages, Forms,' + LineEnding + ' Dialogs, inifiles;' + LineEnding , 'uses' + LineEnding + ' Windows, Messages,' + LineEnding + ' Dialogs, inifiles;' + LineEnding )

    // remove last unit
    Test ( 'inifiles' , 'uses' + LineEnding + ' Windows, Messages, Forms,' + LineEnding + ' Dialogs, inifiles;' + LineEnding , 'uses' + LineEnding + ' Windows, Messages, Forms,' + LineEnding + ' Dialogs;' + LineEnding )

procedure TTestCTStdCodetools . TestCTUsesSectionToUnitNames:

    procedure Test ( const UsesSrc , Expected : string ):
        var
            Tool : TCodeTool
            UsesNode : TCodeTreeNode
            sl : TStrings
            i : Integer
            Actual : String
            Code : TCodeBuffer
        Code := CodeToolBoss . CreateFile ( DefUnitName + '.pas' )
        try:
            Code . Source := 'program TestStdCodeTools;' + LineEnding + UsesSrc + LineEnding + 'begin' + LineEnding + 'end.' + LineEnding
            if not CodeToolBoss . Explore ( Code , Tool , false ) then:
                debugln ( [ 'Test ' , Code . Source ] )
                Fail ( 'Explore failed: ' + CodeToolBoss . ErrorMessage )
            UsesNode := Tool . FindMainUsesNode
            if UsesNode = nil then:
                Fail ( 'FindMainUsesNode failed' )
            sl := Tool . UsesSectionToUnitnames ( UsesNode )
            try:
                Actual := ''
                for i := 0 to sl . Count - 1 do:
                    if i > 0 then:
                        Actual += ','
                    Actual += sl [ i ]
                if Expected = Actual then:
                    exit
                debugln ( [ 'Test ' , Code . Source ] )
                AssertEquals ( Expected , Actual )
            finally:
                sl . Free
        finally:
            Code . IsDeleted := true

    Test ( 'uses Bla;' , 'Bla' )
    Test ( 'uses Foo, Bar;' , 'Bar,Foo' )
    Test ( 'uses NS.Foo, Foo.Bar.Bird;' , 'Foo.Bar.Bird,NS.Foo' )

procedure TTestCTStdCodetools . TestCTAddWarn5025_Program:
    DoTestAddUnitWarn ( 'TestCTAddUnitWarn' , [ 'program test1;' , 'begin' , 'end.' ] , [ 'program test1;' , '{$WARN 5025 off}' , 'begin' , 'end.' ] , '5025' , '' , false )

procedure TTestCTStdCodetools . TestCTAddWarn5025_ProgramNoName:
    DoTestAddUnitWarn ( 'TestCTAddUnitWarn' , [ 'begin' , 'end.' ] , [ '{$WARN 5025 off}' , 'begin' , 'end.' ] , '5025' , '' , false )

procedure TTestCTStdCodetools . TestCTAddWarn5025_Unit:
    DoTestAddUnitWarn ( 'TestCTAddUnitWarn' , [ 'unit test1;' , 'interface' , 'end.' ] , [ 'unit test1;' , '{$WARN 5025 off}' , 'interface' , 'end.' ] , '5025' , '' , false )

procedure TTestCTStdCodetools . TestCTSetApplicationTitleStatement:

    procedure TestSrc ( NewTitle , OldBeginEnd , NewBeginEnd : string ):
        var
            Header , OldSrc , ExpectedSrc , ActualSrc : String
            Code : TCodeBuffer
        Header := 'program TestStdCodeTools;' + LineEnding
        OldSrc := Header + OldBeginEnd
        ExpectedSrc := Header + NewBeginEnd
        Code := CodeToolBoss . CreateFile ( DefUnitName + '.pas' )
        try:
            Code . Source := OldSrc
            if not CodeToolBoss . SetApplicationTitleStatement ( Code , NewTitle ) then:
                debugln ( 'Src=[' )
                debugln ( OldSrc , ']' )
                AssertEquals ( 'SetApplicationTitleStatement failed: ' + CodeToolBoss . ErrorMessage , true , false )
            else:
                ActualSrc := Code . Source
                if ActualSrc = ExpectedSrc then:
                    exit
                debugln ( 'TTestCTStdCodetools.TestCTSetApplicationTitleStatement OldSrc:' )
                debugln ( OldSrc )
                debugln ( 'TTestCTStdCodetools.TestCTSetApplicationTitleStatement NewTitle="' , NewTitle , '" ExpectedSrc:' )
                debugln ( ExpectedSrc )
                debugln ( 'TTestCTStdCodetools.TestCTSetApplicationTitleStatement But found NewSrc:' )
                debugln ( ActualSrc )
                Fail ( 'SetApplicationTitleStatement with Title="' + NewTitle + '"' )
        finally:
            Code . IsDeleted := true

    procedure TestLines ( NewTitle : string ; OldBeginEnd , NewBeginEnd : array of string ):
        var
            OldSrc , NewSrc : String
            i : Integer
        OldSrc := ''
        for i := Low ( OldBeginEnd ) to High ( OldBeginEnd ) do:
            OldSrc += OldBeginEnd [ i ] + LineEnding
        NewSrc := ''
        for i := Low ( NewBeginEnd ) to High ( NewBeginEnd ) do:
            NewSrc += NewBeginEnd [ i ] + LineEnding
        TestSrc ( NewTitle , OldSrc , NewSrc )

    TestLines ( 'TitleNew' , [ 'begin' , 'end.' ] , [ 'begin' , ' Application.Title:=''TitleNew'';' , 'end.' ] )

    // test replace
    TestLines ( 'TitleNew' , [ 'begin' , ' Application.Title:=''TitleOld'';' , 'end.' ] , [ 'begin' , ' Application.Title:=''TitleNew'';' , 'end.' ] )

    // test add, ignoring Application as param
    TestLines ( 'TitleNew' , [ 'begin' , ' Client:=TClient.Create(Application);' , ' if not Client.ReadParams then exit;' , 'end.' ] , [ 'begin' , ' Application.Title:=''TitleNew'';' , ' Client:=TClient.Create(Application);' , ' if not Client.ReadParams then exit;' , 'end.' ] )

    // test add, behind Application:=Something; statement
    TestLines ( 'TitleNew' , [ 'begin' , ' Application:=TMyApplication.Create;' , ' if not Client.ReadParams then exit;' , 'end.' ] , [ 'begin' , ' Application:=TMyApplication.Create;' , ' Application.Title:=''TitleNew'';' , ' if not Client.ReadParams then exit;' , 'end.' ] )

initialization
RegisterTest ( TTestCTStdCodetools )

end.
