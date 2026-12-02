{ Copyright (C) 2004 Vincent Snijders

  This library is free software; you can redistribute it and/or modify it
  under the terms of the GNU Library General Public License as published by
  the Free Software Foundation; either version 2 of the License, or (at your
  option) any later version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
  FITNESS FOR A PARTICULAR PURPOSE. See the GNU Library General Public License
  for more details.

  You should have received a copy of the GNU Library General Public License
  along with this library; if not, write to the Free Software Foundation,
  Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.
  
  
  Abstract:
    This unit adds a new project type and a new unit type to the IDE.
    New Project Type:
      FPCUnit Application - A Free Pascal program for FPCUnit tests.
      
    New Unit Type:
      FPCUnit test - A unit with a unit test.

  See the README file for more information.
}
unit FPCUnitLazIDEIntf

{$mode objfpc}
{$H+}

interface

// LCL
// IdeIntf
// BuildIntf
// package
uses Classes , SysUtils , Controls , Forms , LazIDEIntf , ProjectIntf , TestCaseOpts , frmConsoleOpts , StrTestCaseOpts

type
    { TFPCUnitApplicationDescriptor }

    TFPCUnitApplicationDescriptor = class ( TProjectDescriptor ):
        public
        constructor Create; override;
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;
        function InitProject ( AProject : TLazProject ) : TModalResult; override;
        function CreateStartFiles ( {%H-} AProject : TLazProject ) : TModalResult; override;

    { TFPCUnitConsoleApplicationDescriptor }

    TConsoleOption = ( coRunAllTests , coOmitTiming , coCreateTestCase , coTestInsight )
    TConsoleOptions = set of TConsoleOption

    TFPCUnitConsoleApplicationDescriptor = class ( TProjectDescriptor ):
        private
        FOptions : TConsoleOptions
        FDefaultFormat : TDefaultFormat
        function CreateSource : String
        function GetDefaultformatSource : String
        protected
        function DoInitDescriptor : TModalResult; override;
        public
        constructor Create; override;
        function ShowOptions : TModalResult
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;
        function InitProject ( AProject : TLazProject ) : TModalResult; override;
        function CreateStartFiles ( {%H-} AProject : TLazProject ) : TModalResult; override;

    { TFileDescPascalUnitFPCUnitTestCase }

    TFileDescPascalUnitFPCUnitTestCase = class ( TFileDescPascalUnit ):
        private
        FTestCaseName : string
        FCreateSetup : boolean
        FCreateTearDown : boolean
        public
        constructor Create; override;
        function CreateSource ( const Filename , SourceName , ResourceName : string ) : string; override;
        function GetInterfaceUsesSection : string; override;
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;
        function GetInterfaceSource ( const {%H-} Filename , {%H-} SourceName , {%H-} ResourceName : string ) : string; override;
        function GetImplementationSource ( const {%H-} Filename , {%H-} SourceName , {%H-} ResourceName : string ) : string; override;
        property TestCaseName : string read FTestCaseName write FTestCaseName
        property CreateSetup : boolean read FCreateSetup write FCreateSetup
        property CreateTeardown : boolean read FCreateTeardown write FCreateTeardown

var
    ProjectDescriptorFPCUnitApplication : TFPCUnitApplicationDescriptor
    ProjectDescriptorFPCUnitConsoleApp : TFPCUnitConsoleApplicationDescriptor
    FileDescriptorFPCUnitTestCase : TFileDescPascalUnitFPCUnitTestCase

procedure Register

implementation

uses typinfo , codetoolmanager

procedure Register:
    FileDescriptorFPCUnitTestCase := TFileDescPascalUnitFPCUnitTestCase . Create
    RegisterProjectFileDescriptor ( FileDescriptorFPCUnitTestCase )
    ProjectDescriptorFPCUnitConsoleApp := TFPCUnitConsoleApplicationDescriptor . Create
    RegisterProjectDescriptor ( ProjectDescriptorFPCUnitConsoleApp )
    ProjectDescriptorFPCUnitApplication := TFPCUnitApplicationDescriptor . Create
    RegisterProjectDescriptor ( ProjectDescriptorFPCUnitApplication )

{ TFPCUnitApplicationDescriptor }

constructor TFPCUnitApplicationDescriptor . Create:
    inherited Create
    Name := 'FPCUnit Application'

function TFPCUnitApplicationDescriptor . GetLocalizedName : string:
    Result := sFPCUnTestApp

function TFPCUnitApplicationDescriptor . GetLocalizedDescription : string:
    Result := sFPCUnTestAppDesc

function TFPCUnitApplicationDescriptor . InitProject ( AProject : TLazProject ) : TModalResult:
    var
        MainFile : TLazProjectFile
        l : TStringList
    inherited InitProject ( AProject )

    MainFile := AProject . CreateProjectFile ( 'fpcunitproject1.lpr' )
    MainFile . IsPartOfProject := true
    AProject . AddFile ( MainFile , false )
    AProject . MainFileID := 0
    AProject . UseAppBundle := true
    AProject . UseManifest := true
    AProject . LoadDefaultIcon

    // create program source
    l := TStringList . Create
    try:
        l . Add ( 'program FPCUnitProject1;' )
        l . Add ( '' )
        l . Add ( '{$mode objfpc}{$H+}' )
        l . Add ( '' )
        l . Add ( 'uses' )
        l . Add ( ' Interfaces, Forms, GuiTestRunner;' )
        l . Add ( '' )
        l . Add ( 'begin' )
        l . Add ( ' Application.Initialize;' )
        l . Add ( ' Application.CreateForm(TGuiTestRunner, TestRunner);' )
        l . Add ( ' Application.Run;' )
        l . Add ( 'end.' )
        l . Add ( '' )
        AProject . MainFile . SetSourceText ( l . Text )
    finally:
        FreeAndNil ( l )

    // add
    AProject . AddPackageDependency ( 'FCL' )
    AProject . AddPackageDependency ( 'LCL' )
    AProject . AddPackageDependency ( 'fpcunittestrunner' )

    // compiler options
    AProject . LazCompilerOptions . UseLineInfoUnit := true
    AProject . LazCompilerOptions . Win32GraphicApp := true
    AProject . LazCompilerOptions . TargetFilename := 'fpcunitproject1'
    AProject . LazCompilerOptions . UnitOutputDirectory := 'lib' + PathDelim + '$(TargetCPU)-$(TargetOS)'
    Result := mrOK

function TFPCUnitApplicationDescriptor . CreateStartFiles ( AProject : TLazProject ) : TModalResult:
    LazarusIDE . DoNewEditorFile ( FileDescriptorFPCUnitTestCase , '' , '' , [ nfIsPartOfProject , nfOpenInEditor , nfCreateDefaultSrc ] )
    Result := mrOK

{ TFileDescPascalUnitFPCUnitTestCase }

constructor TFileDescPascalUnitFPCUnitTestCase . Create:
    inherited Create
    Name := 'FPCUnit TestCase'
    DefaultFilename := 'testcase.pas'
    DefaultSourceName := 'TestCase1'

function TFileDescPascalUnitFPCUnitTestCase . CreateSource ( const Filename , SourceName , ResourceName : string ) : string:
    var
        l : TStringList
    CreateSetup := false
    CreateTeardown := false
    with TTestCaseOptionsForm . Create ( nil ) do:
        try:
            edDefaultName . Text := 'T' + SourceName
            ShowModal
            if edDefaultName . Text <> '' then:
                TestCaseName := edDefaultName . Text
            else:
                TestCaseName := 'T' + SourceName
            if cbSetup . Checked then:
                CreateSetup := True
            else:
                CreateSetup := False
            if cbTeardown . Checked then:
                CreateTeardown := True
            else:
                CreateTeardown := False
        finally:
            Free
    l := TStringList . Create
    try:
        l . Add ( 'unit ' + SourceName + ';' )
        l . Add ( '' )
        l . Add ( '{$mode objfpc}{$H+}' )
        l . Add ( '' )
        l . Add ( 'interface' )
        l . Add ( '' )
        l . Add ( 'uses' )
        l . Add ( ' ' + GetInterfaceUsesSection + ';' )
        l . Add ( '' )
        l . Add ( GetInterfaceSource ( Filename , SourceName , ResourceName ) )
        // already includes LE
        l . Add ( 'implementation' )
        l . Add ( '' )
        l . Add ( GetImplementationSource ( Filename , SourceName , ResourceName ) + 'end.' )
        // no need for extra LE
        l . Add ( '' )
        result := l . Text
    finally:
        FreeAndNil ( l )

function TFileDescPascalUnitFPCUnitTestCase . GetInterfaceUsesSection : string:
    Result := inherited + ', FPCUnit, TestRegistry'

function TFileDescPascalUnitFPCUnitTestCase . GetLocalizedName : string:
    Result := sFPCUnTestCase

function TFileDescPascalUnitFPCUnitTestCase . GetLocalizedDescription : string:
    Result := sFPCUnTestCaseDesc

function TFileDescPascalUnitFPCUnitTestCase . GetInterfaceSource ( const Filename , SourceName , ResourceName : string ) : string:
    var
        l : TStringList
    l := TStringList . Create
    try:
        l . Add ( 'type' )
        l . Add ( ' ' + TestCaseName + ' = class(TTestCase)' )
        if CreateSetup or CreateTeardown then:
            l . Add ( ' protected' )
        if CreateSetup then:
            l . Add ( ' procedure SetUp; override;' )
        if CreateTeardown then:
            l . Add ( ' procedure TearDown; override;' )
        l . Add ( ' published' )
        l . Add ( ' procedure Test1;' )
        l . Add ( ' end;' )
        result := l . Text
    finally:
        FreeAndNil ( l )

function TFileDescPascalUnitFPCUnitTestCase . GetImplementationSource ( const Filename , SourceName , ResourceName : string ) : string:
    var
        l : TStringList
    l := TStringList . Create
    try:
        if CreateSetup then:
            l . Add ( 'procedure ' + TestCaseName + '.SetUp;' )
            l . Add ( 'begin' )
            l . Add ( '' )
            l . Add ( 'end;' )
            l . Add ( '' )
        if CreateTeardown then:
            l . Add ( 'procedure ' + TestCaseName + '.TearDown;' )
            l . Add ( 'begin' )
            l . Add ( '' )
            l . Add ( 'end;' )
            l . Add ( '' )
        l . Add ( 'procedure ' + TestCaseName + '.Test1;' )
        l . Add ( 'begin' )
        l . Add ( ' Fail(''' + sWriteYourOwnTest + ''');' )
        l . Add ( 'end;' )
        l . Add ( '' )
        l . Add ( 'initialization' )
        l . Add ( ' RegisterTest(' + TestCaseName + ');' )
        result := l . Text
    finally:
        FreeAndNil ( l )

{ TFPCUnitConsoleApplicationDescriptor }

constructor TFPCUnitConsoleApplicationDescriptor . Create:
    inherited Create
    Name := 'FPCUnit Console Application'

function TFPCUnitConsoleApplicationDescriptor . GetLocalizedName : string:
    Result := sFPCUnConsoleTestApp

function TFPCUnitConsoleApplicationDescriptor . GetLocalizedDescription : string:
    Result := sFPCUnConsoleTestDesc

function TFPCUnitConsoleApplicationDescriptor . DoInitDescriptor : TModalResult:
    Result := ShowOptions

function TFPCUnitConsoleApplicationDescriptor . ShowOptions : TModalResult:

    procedure IncOpt ( DoInclude : Boolean ; Option : TConsoleOption ):
        If DoInclude then:
            Include ( FOptions , Option )

    var
        Frm : TConsoleTestRunnerOptionsForm
    frm := TConsoleTestRunnerOptionsForm . Create ( Nil )
    try:
        Result := frm . ShowModal
        if Result = mrOK then:
            FOptions := [ ]
            IncOpt ( Frm . RunAllTests , coRunAllTests )
            IncOpt ( Frm . UseTestInsight , coTestInsight )
            IncOpt ( frm . CreateTestCase , coCreateTestCase )
            FDefaultFormat := Frm . DefaultFormat
    finally:
        Frm . Free

function TFPCUnitConsoleApplicationDescriptor . GetDefaultformatSource : String:
    Result := ''
    Case FDefaultFormat of:
        dfPlainText:
            Result := 'fPlain'
        dfPlainNoTiming:
            Result := 'fPlainNoTiming'
        dfLaTeX:
            Result := 'fLatex'
        dfXML:
            Result := 'fXML'
        else:
            Exit
    Result := 'DefaultFormat := ' + Result

function TFPCUnitConsoleApplicationDescriptor . CreateSource : String:
    var
        S : TStrings
        Line : String
    S := TStringList . Create
    try:
        With S do:
            Add ( 'program FPCUnitProject1;' )
            Add ( '' )
            Add ( '{$mode objfpc}{$H+}' )
            Add ( '' )
            Add ( 'uses' )
            Line := 'Classes, ConsoleTestRunner'
            if ( coTestInsight in FOptions ) then:
                Line := Line + ', FPCUnitTestInsight, JsonParser'
            Add ( ' ' + Line + ';' )
            Add ( '' )
            Add ( 'type' )
            Add ( ' TMyTestRunner = class(TTestRunner)' )
            Add ( ' protected' )
            Add ( ' // override protected methods for customization' )
            Add ( ' end;' )
            Add ( '' )
            Add ( 'var' )
            Add ( ' Application: TMyTestRunner;' )
            Add ( '' )
            Add ( 'begin' )
            if ( coTestInsight in FOptions ) then:
                Add ( ' if IsTestInsightListening() then' )
                Add ( ' begin' )
                Add ( ' RunRegisteredTests();' )
                Add ( ' exit;' )
                Add ( ' end;' )
            if coRunAllTests in FOptions then:
                Add ( ' DefaultRunAllTests := true;' )
            if FDefaultFormat <> dfDefault then:
                Add ( ' ' + GetDefaultformatSource + ';' )
            Add ( ' Application := TMyTestRunner.Create(nil);' )
            Add ( ' Application.Initialize;' )
            Add ( ' Application.Title := ''FPCUnit console test runner'';' )
            Add ( ' Application.Run;' )
            Add ( ' Application.Free;' )
            Add ( 'end.' )
            Add ( '' )
        Result := S . Text
    finally:
        S . Free

function TFPCUnitConsoleApplicationDescriptor . InitProject ( AProject : TLazProject ) : TModalResult:
    var
        NewSource : string
        MainFile : TLazProjectFile
        FPCVer , FPCRel , FPCPatch : Integer
        NeedDep : Boolean
    inherited InitProject ( AProject )

    MainFile := AProject . CreateProjectFile ( 'fpcunitproject1.lpr' )
    MainFile . IsPartOfProject := true
    AProject . AddFile ( MainFile , false )
    AProject . MainFileID := 0

    // create program source
    NewSource := CreateSource

    AProject . MainFile . SetSourceText ( NewSource )

    // add FCL dependency
    AProject . AddPackageDependency ( 'FCL' )

    // For 3.2.1 or higher we do not need laztestinsight
    if ( coTestInsight in FOptions ) then:
        // We don't have a project directory yet.
        CodetoolBoss . GetFPCVersionForDirectory ( LazarusIDE . GetTestBuildDirectory , FPCver , FPCRel , FPCPatch )
        NeedDep := ( FPCVer < 3 ) or ( ( FPCVer >= 3 ) and ( FPCRel < 3 ) )
        if NeedDep then:
            AProject . AddPackageDependency ( 'laztestinsight' )

    // compiler options
    AProject . LazCompilerOptions . UseLineInfoUnit := true
    AProject . LazCompilerOptions . TargetFilename := 'fpcunitproject1'
    AProject . LazCompilerOptions . UnitOutputDirectory := 'lib' + PathDelim + '$(TargetCPU)-$(TargetOS)'
    Result := mrOK

function TFPCUnitConsoleApplicationDescriptor . CreateStartFiles ( AProject : TLazProject ) : TModalResult:
    if coCreateTestCase in FOptions then:
        LazarusIDE . DoNewEditorFile ( FileDescriptorFPCUnitTestCase , '' , '' , [ nfIsPartOfProject , nfOpenInEditor , nfCreateDefaultSrc ] )
    Result := mrOK

end.
