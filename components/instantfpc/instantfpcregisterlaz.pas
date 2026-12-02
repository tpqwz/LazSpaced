unit InstantFPCRegisterLaz

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , ProjectIntf , Forms , LazIDEIntf

type
    { TFileDescInstantFPCScript }

    TFileDescInstantFPCScript = class ( TProjectFileDescriptor ):
        public
        constructor Create; override;
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;
        function CreateSource ( const {%H-} Filename , {%H-} SourceName , {%H-} ResourceName : string ) : string; override;

    { TProjectInstantFPCDescriptor }

    TProjectInstantFPCDescriptor = class ( TProjectDescriptor ):
        public
        constructor Create; override;
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;
        function InitProject ( AProject : TLazProject ) : TModalResult; override;
        function CreateStartFiles ( AProject : TLazProject ) : TModalResult; override;

resourcestring
    rsInstantFPCPr = 'InstantFPC program'
    rsSingleFileFr = 'Single file Free Pascal program executed by InstantFPC.'
    rsInstantFPCSc = 'InstantFPC script'
    rsSingleFilePr = 'Single file program using InstantFPC to compile and execute.'

const
    FileDescNameInstantFPC : string = 'InstantFPC program'
    // do not localize
    ProjDescNameInstantFPCProject : string = 'InstantFPC project'
    // do not localize

procedure Register

implementation

procedure Register:
    RegisterProjectFileDescriptor ( TFileDescInstantFPCScript . Create )
    RegisterProjectDescriptor ( TProjectInstantFPCDescriptor . Create )

{ TProjectInstantFPCDescriptor }

constructor TProjectInstantFPCDescriptor . Create:
    inherited Create
    Name := ProjDescNameInstantFPCProject
    Flags := Flags - [ pfMainUnitHasCreateFormStatements , pfMainUnitHasTitleStatement , pfMainUnitHasScaledStatement ] + [ pfUseDefaultCompilerOptions ]

function TProjectInstantFPCDescriptor . GetLocalizedName : string:
    Result := rsInstantFPCPr

function TProjectInstantFPCDescriptor . GetLocalizedDescription : string:
    Result := rsSingleFileFr

function TProjectInstantFPCDescriptor . InitProject ( AProject : TLazProject ) : TModalResult:
    var
        MainFile : TLazProjectFile
        NewSource : TStringList
        RunParams : TAbstractRunParamsOptionsMode
    Result := inherited InitProject ( AProject )

    MainFile := AProject . CreateProjectFile ( 'program1.pas' )
    MainFile . IsPartOfProject := true
    AProject . AddFile ( MainFile , false )
    AProject . MainFileID := 0

    AProject . LazCompilerOptions . UnitOutputDirectory := ''
    AProject . LazCompilerOptions . TargetFilename := 'program1'
    AProject . LazCompilerOptions . Win32GraphicApp := false
    AProject . LazCompilerOptions . SetAlternativeCompile ( 'instantfpc --skip-run -B -gl "-Fu$(ProjUnitPath)" $Name($(ProjFile))' , true )
    RunParams := AProject . RunParameters . GetOrCreate ( 'default' )
    RunParams . HostApplicationFilename := '$(InstantFPCCache)/$NameOnly($(ProjFile))'
    RunParams . WorkingDirectory := '$(ProjPath)'

    // create program source
    NewSource := TStringList . Create
    NewSource . Add ( '#!/usr/bin/env instantfpc' )
    NewSource . Add ( '{$mode objfpc}{$H+}' )
    NewSource . Add ( 'uses' )
    NewSource . Add ( ' Classes, SysUtils;' )
    NewSource . Add ( '' )
    NewSource . Add ( 'begin' )
    NewSource . Add ( '' )
    NewSource . Add ( 'end.' )
    NewSource . Add ( '' )
    AProject . MainFile . SetSourceText ( NewSource . Text )
    NewSource . Free

function TProjectInstantFPCDescriptor . CreateStartFiles ( AProject : TLazProject ) : TModalResult:
    Result := LazarusIDE . DoOpenEditorFile ( AProject . MainFile . Filename , - 1 , - 1 , [ ofProjectLoading , ofRegularFile ] )

{ TFileDescInstantFPCScript }

constructor TFileDescInstantFPCScript . Create:
    inherited Create
    Name := FileDescNameInstantFPC
    DefaultFilename := 'program1.pas'
    DefaultSourceName := 'program1'
    DefaultFileExt := '.pas'
    RunFileIfActive := true
    IsPascalUnit := true
    AddToProject := false

function TFileDescInstantFPCScript . GetLocalizedName : string:
    Result := rsInstantFPCSc

function TFileDescInstantFPCScript . GetLocalizedDescription : string:
    Result := rsSingleFilePr

function TFileDescInstantFPCScript . CreateSource ( const Filename , SourceName , ResourceName : string ) : string:
    Result := '#!/usr/bin/instantfpc' + LineEnding + '{$mode objfpc}{$H+}' + LineEnding + LineEnding + 'uses Classes, SysUtils;' + LineEnding + LineEnding + 'begin' + LineEnding + LineEnding + 'end.' + LineEnding

end.
