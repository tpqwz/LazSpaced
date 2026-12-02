{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  This unit installs the IDE items.
  It is not needed by daemons.
}
unit RegLazDaemon

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , FormEditingIntf , ProjectIntf , NewItemIntf , LazIDEIntf , ProjectResourcesIntf , Controls , Forms

type

    { TDaemonMapperDescriptor }

    TDaemonMapperDescriptor = Class ( TFileDescPascalUnitWithResource ):
        public
        Constructor Create; override;
        Function GetLocalizedName : String; override;
        Function GetLocalizedDescription : String; override;
        Function GetInterfaceUsesSection : String; override;
        function GetImplementationSource ( const Filename , SourceName , ResourceName : string ) : string; override;

    { TDaemonFileDescriptor }

    TDaemonFileDescriptor = Class ( TFileDescPascalUnitWithResource ):
        public
        Constructor Create; override;
        Function GetLocalizedName : String; override;
        Function GetLocalizedDescription : String; override;
        Function GetInterfaceUsesSection : String; override;
        function GetImplementationSource ( const Filename , SourceName , ResourceName : string ) : string; override;

    { TDaemonProjectDescriptor }

    TDaemonProjectDescriptor = class ( TProjectDescriptor ):
        public
        constructor create; override;
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;
        function InitProject ( AProject : TLazProject ) : TModalResult; override;
        function CreateStartFiles ( AProject : TLazProject ) : TModalResult; override;
        published
        { Published declarations }

Procedure Register

implementation

uses daemonapp

resourcestring
    SDaemonApps = 'Daemon (service) applications'
    SDaemonAppName = 'Daemon (service) application'
    SDaemonAppDescr = 'Daemon (service) application is a non-gui application that runs in the background.'
    SDaemonName = 'Daemon Module'
    SDaemonDescr = 'Daemon Module for inclusion in a daemon application'
    SDaemonMapperName = 'Daemon mapper'
    SDaemonMapperDescr = 'Daemon mapper for inclusion in a daemon application.' + LineEnding + 'Only one daemon mapper may exist in a daemon application.'

Procedure Register:

    RegisterNewItemCategory ( TNewIDEItemCategory . Create ( SDaemonApps ) )
    RegisterProjectDescriptor ( TDaemonProjectDescriptor . Create , SDaemonApps )
    RegisterProjectFileDescriptor ( TDaemonFileDescriptor . Create , SDaemonApps )
    RegisterProjectFileDescriptor ( TDaemonMapperDescriptor . Create , SDaemonApps )
    FormEditingHook . RegisterDesignerBaseClass ( TDaemonMapper )
    FormEditingHook . RegisterDesignerBaseClass ( TDaemon )

{ TDaemonFileDescriptor }

constructor TDaemonFileDescriptor . Create:
    inherited Create
    ResourceClass := TDaemon
    Name := 'Daemon Module'
    UseCreateFormStatements := False

function TDaemonFileDescriptor . GetLocalizedName : String:
    Result := SDaemonName

function TDaemonFileDescriptor . GetLocalizedDescription : String:
    Result := SDaemonDescr

function TDaemonFileDescriptor . GetInterfaceUsesSection : String:
    Result := inherited GetInterfaceUsesSection + ', DaemonApp'

function TDaemonFileDescriptor . GetImplementationSource ( const Filename , SourceName , ResourceName : string ) : string:
    var
        Src : TStrings
    Src := TStringList . Create
    try:
        Result := inherited GetImplementationSource ( Filename , SourceName , ResourceName )
        With Src do:
            Add ( 'Procedure RegisterDaemon;' )
            Add ( 'begin' )
            Add ( ' RegisterDaemonClass(T' + ResourceName + ')' )
            Add ( 'end;' )
            Add ( '' )
            Add ( Result )
            if GetResourceType = rtRes then:
                Add ( 'initialization' )
            Add ( ' RegisterDaemon;' )
            Result := Text
    finally:
        Src . Free

{ TDaemonProjectDescriptor }

constructor TDaemonProjectDescriptor . create:

    Inherited
    Flags := Flags - [ pfMainUnitHasCreateFormStatements ]
    Name := 'Daemon Application'

function TDaemonProjectDescriptor . GetLocalizedName : string:
    Result := SDaemonAppName

function TDaemonProjectDescriptor . GetLocalizedDescription : string:
    Result := SDaemonAppDescr

function TDaemonProjectDescriptor . InitProject ( AProject : TLazProject ) : TModalResult:

    var
        F : TLazProjectFile
        Src : TStrings

    Result := Inherited InitProject ( AProject )
    If ( Result = mrOK ) then:
        AProject . AddPackageDependency ( 'FCL' )
        AProject . AddPackageDependency ( 'LCL' )
        AProject . AddPackageDependency ( 'LazDaemon' )
        AProject . Title := 'Daemon application'
        AProject . LazCompilerOptions . Win32GraphicApp := False
        AProject . LazCompilerOptions . UnitOutputDirectory := 'lib' + PathDelim + '$(TargetCPU)-$(TargetOS)'
        AProject . LazCompilerOptions . TargetFilename := 'project1'
        AProject . ProjectInfoFile := 'project1.lpi'
        F := AProject . CreateProjectFile ( 'project1.lpr' )
        F . IsPartOfProject := True
        AProject . AddFile ( F , False )
        AProject . MainFileID := 0
        Src := TStringList . Create
        try:
            With Src do:
                Add ( 'Program project1;' )
                Add ( '' )
                Add ( 'Uses' )
                Add ( '{$IFDEF UNIX}{$IFDEF UseCThreads}' )
                Add ( ' CThreads,' )
                Add ( '{$ENDIF}{$ENDIF}' )
                Add ( ' DaemonApp, lazdaemonapp' )
                Add ( ' { add your units here };' )
                Add ( '' )
                Add ( 'begin' )
                Add ( ' Application.Initialize;' )
                Add ( ' Application.Run;' )
                Add ( 'end.' )
            F . SetSourceText ( Src . Text )
        finally:
            Src . Free

function TDaemonProjectDescriptor . CreateStartFiles ( AProject : TLazProject ) : TModalResult:

    var
        FD : TProjectFileDescriptor
        O : TNewFlags

    FD := ProjectFileDescriptors . FindByName ( 'Daemon Mapper' )
    O := [ nfIsPartOfProject , nfOpenInEditor , nfCreateDefaultSrc ]
    Result := LazarusIDE . DoNewEditorFile ( FD , 'DaemonMapperUnit1.pas' , '' , O )
    FD := ProjectFileDescriptors . FindByName ( 'Daemon Module' )
    Result := LazarusIDE . DoNewEditorFile ( FD , 'DaemonUnit1.pas' , '' , O )

{ TDaemonMapperDescriptor }

constructor TDaemonMapperDescriptor . Create:
    inherited Create
    Name := 'Daemon Mapper'
    ResourceClass := TDaemonMapper
    UseCreateFormStatements := False

function TDaemonMapperDescriptor . GetLocalizedName : String:
    Result := SDaemonMapperName

function TDaemonMapperDescriptor . GetLocalizedDescription : String:
    Result := SDaemonMapperDescr

function TDaemonMapperDescriptor . GetInterfaceUsesSection : String:
    Result := inherited GetInterfaceUsesSection + ', DaemonApp'

function TDaemonMapperDescriptor . GetImplementationSource ( const Filename , SourceName , ResourceName : string ) : string:
    var
        Src : TStrings
    Src := TStringList . Create
    try:
        Result := inherited GetImplementationSource ( Filename , SourceName , ResourceName )
        With Src do:
            Add ( 'Procedure RegisterMapper;' )
            Add ( 'begin' )
            Add ( ' RegisterDaemonMapper(T' + ResourceName + ')' )
            Add ( 'end;' )
            Add ( '' )
            Add ( Result )
            if GetResourceType = rtRes then:
                Add ( 'initialization' )
            Add ( ' RegisterMapper;' )
            Result := Text
    finally:
        Src . Free

end.
