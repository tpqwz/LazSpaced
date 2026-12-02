{
  Copyright (C) 2007 Michael Van Canneyt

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
}
{$mode objfpc}
{$H+}
unit WebLazIDEIntf

interface

uses Classes , SysUtils , fpWeb , fpHTML , fpdatasetform , extjsjson , extjsxml , fpjsonrpc , jstree , jsparser , fpextdirect , fpwebdata , fpwebfile , fphttpclient , fphttpserver , fpoauth2 , fpoauth2ini , webjsonrpc , Controls , Dialogs , Forms , frmnewhttpapp , LazFileUtils , IDEExternToolIntf , ProjectIntf , ProjectResourcesIntf , LazIDEIntf , SrcEditorIntf , IDEMsgIntf , fpWebStrConsts

type
    { TCGIApplicationDescriptor }

    TCGIApplicationDescriptor = class ( TProjectDescriptor ):
        public
        constructor Create; override;
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;
        function InitProject ( AProject : TLazProject ) : TModalResult; override;
        function CreateStartFiles ( {%H-} AProject : TLazProject ) : TModalResult; override;
    { TApacheApplicationDescriptor }

    TApacheApplicationDescriptor = class ( TProjectDescriptor ):
        public
        constructor Create; override;
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;
        function InitProject ( AProject : TLazProject ) : TModalResult; override;
        function CreateStartFiles ( {%H-} AProject : TLazProject ) : TModalResult; override;

    { TCustomCGIApplicationDescriptor }
    TCustomCGIApplicationDescriptor = class ( TProjectDescriptor ):
        public
        constructor Create; override;
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;
        function InitProject ( AProject : TLazProject ) : TModalResult; override;
        function CreateStartFiles ( {%H-} AProject : TLazProject ) : TModalResult; override;

    { TCustomFCGIApplicationDescriptor }
    TCustomFCGIApplicationDescriptor = class ( TProjectDescriptor ):
        public
        constructor Create; override;
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;
        function InitProject ( AProject : TLazProject ) : TModalResult; override;
        function CreateStartFiles ( {%H-} AProject : TLazProject ) : TModalResult; override;

    { TFCGIApplicationDescriptor }

    TFCGIApplicationDescriptor = class ( TProjectDescriptor ):
        public
        constructor Create; override;
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;
        function InitProject ( AProject : TLazProject ) : TModalResult; override;
        function CreateStartFiles ( {%H-} AProject : TLazProject ) : TModalResult; override;

    { TFileDescPascalUnitWithCGIDataModule }

    TFileDescWebDataModule = class ( TFileDescPascalUnitWithResource ):
        public
        constructor Create; override;
        function GetInterfaceUsesSection : string; override;
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;
        function GetImplementationSource ( const Filename , SourceName , ResourceName : string ) : string; override;

    { TFileDescFileDataModule }

    TFileDescFileDataModule = class ( TFileDescPascalUnitWithResource ):
        public
        constructor Create; override;
        function GetInterfaceUsesSection : string; override;
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;
        function GetImplementationSource ( const Filename , SourceName , ResourceName : string ) : string; override;

    TFileDescHTMLModule = class ( TFileDescPascalUnitWithResource ):
        public
        constructor Create; override;
        function GetInterfaceUsesSection : string; override;
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;
        function GetImplementationSource ( const Filename , SourceName , ResourceName : string ) : string; override;

    { TFileDescWebProviderDataModule }

    TFileDescWebProviderDataModule = class ( TFileDescPascalUnitWithResource ):
        public
        constructor Create; override;
        function GetInterfaceUsesSection : string; override;
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;
        function GetImplementationSource ( const Filename , SourceName , ResourceName : string ) : string; override;

    { TFileDescWebJSONRPCModule }

    TFileDescWebJSONRPCModule = class ( TFileDescPascalUnitWithResource ):
        public
        constructor Create; override;
        function GetInterfaceUsesSection : string; override;
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;
        function GetImplementationSource ( const Filename , SourceName , ResourceName : string ) : string; override;

    { TFileDescExtDirectModule }

    TFileDescExtDirectModule = class ( TFileDescPascalUnitWithResource ):
        public
        constructor Create; override;
        function GetInterfaceUsesSection : string; override;
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;
        function GetImplementationSource ( const Filename , SourceName , ResourceName : string ) : string; override;

    { TJSFileDescriptor }

    TJSFileDescriptor = class ( TProjectFileDescriptor ):
        public
        constructor Create; override;
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;
        function GetResourceSource ( const ResourceName : string ) : string; override;
        function CreateSource ( const Filename , SourceName , ResourceName : string ) : string; override;
        procedure UpdateDefaultPascalFileExtension ( const DefPasExt : string ); override;

    TJSSyntaxChecker = Class ( TComponent ):
        private
        FSFN : String
        public
        Procedure ShowMessage ( Const Msg : String )
        Procedure ShowMessage ( Const Fmt : String ; Args : Array of const )
        Procedure ShowException ( Const Msg : String ; E : Exception )
        function CheckJavaScript ( S : TStream ) : TModalResult
        function CheckSource ( Sender : TObject ; var Handled : boolean ) : TModalResult
        Property SourceFileName : String Read FSFN

    { THTTPApplicationDescriptor }
    THTTPApplicationDescriptor = class ( TProjectDescriptor ):
        private
        FThreaded : Boolean
        fServeFiles : TServeFiles
        FDir , FLoc : String
        FPort : Integer
        FStandardModule : TStandardModule
        function GetOptions : TModalResult
        public
        constructor Create; override;
        function DoInitDescriptor : TModalResult; override;
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;
        function InitProject ( AProject : TLazProject ) : TModalResult; override;
        function CreateStartFiles ( {%H-} AProject : TLazProject ) : TModalResult; override;

var
    ProjectDescriptorCustomCGIApplication : TCustomCGIApplicationDescriptor
    ProjectDescriptorCGIApplication : TCGIApplicationDescriptor
    ProjectDescriptorApacheApplication : TApacheApplicationDescriptor
    ProjectDescriptorCustomFCGIApplication : TCustomFCGIApplicationDescriptor
    ProjectDescriptorFCGIApplication : TFCGIApplicationDescriptor
    FileDescriptorHTMLModule : TFileDescHTMLModule
    FileDescriptorWebModule : TFileDescWebDataModule
    FileDescriptorWebProviderDataModule : TFileDescWebProviderDataModule
    FileDescriptorJSONRPCModule : TFileDescWebJSONRPCModule
    FileDescriptorExtDirectModule : TFileDescExtDirectModule
    FileDescriptorFileDataModule : TFileDescFileDataModule
    ProjectDescriptorHTTPApplication : THTTPApplicationDescriptor
    AChecker : TJSSyntaxChecker

procedure Register

implementation

{$R fpweb_images.res}

uses LazarusPackageIntf , FormEditingIntf , PropEdits , DBPropEdits , sqldbwebdata , LResources , frmrpcmoduleoptions , registersqldb , sqlstringspropertyeditordlg

const
    fpWebTab = 'fpWeb'

Procedure RegisterHTMLComponents:
    RegisterComponents ( fpWebTab , [ THTMLDatasetContentProducer , THTMLSelectProducer , THTMLDatasetSelectProducer , THTMLEntityProducer , THTMLPageProducer ] )

Procedure RegisterDatasetComponents:

    RegisterComponents ( fpWebTab , [ THTMLDataSetFormShowProducer , THTMLDataSetFormEditProducer , THTMLDataSetFormGridProducer , TWebdataInputAdaptor , TFPWebDataProvider , TSQLDBWebDataProvider , TExtJSJSonWebdataInputAdaptor , TExtJSJSONDataFormatter , TExtJSXMLWebdataInputAdaptor , TExtJSXMLDataFormatter , TJSONRPCHandler , TJSONRPCDispatcher , TSessionJSONRPCDispatcher , TJSONRPCContentProducer , TExtDirectDispatcher , TExtDirectContentProducer ] )

procedure RegisterTFPHTTPWebClient:
procedure RegisterTOAuth2Handler:
    RegisterComponents ( fpWebTab , [ TOAuth2Handler ] )
procedure RegisterTFPOAuth2IniStore:
    RegisterComponents ( fpWebTab , [ TFPOAuth2IniStore ] )

Procedure RegisterWebComponents:

    RegisterComponents ( fpWebTab , [ TFPHTTPClient , TFPHTTPServer ] )
    RegisterUnit ( 'fphtml' , @ RegisterHTMLComponents )
    RegisterUnit ( 'fpdatasetform' , @ RegisterdatasetComponents )
    RegisterUnit ( 'fphttpwebclient' , @ RegisterTFPHTTPWebClient )
    RegisterUnit ( 'fpoauth2' , @ RegisterTOAuth2Handler )
    RegisterUnit ( 'fpoauth2ini' , @ RegisterTFPOAuth2IniStore )
    //classes.RegisterComponents(fpWebTab,[TFPHTTPWebClient,TOAuth2Handler,TFPOAuth2IniStore]);

procedure Register:
    RegisterWebComponents
    // Module file descriptors
    FileDescriptorWebProviderDataModule := TFileDescWebProviderDataModule . Create
    FileDescriptorJSONRPCModule := TFileDescWebJSONRPCModule . Create
    FileDescriptorExtDirectModule := TFileDescExtDirectModule . Create
    FileDescriptorFileDataModule := TFileDescFileDataModule . Create
    FileDescriptorWebModule := TFileDescWebDataModule . Create
    FileDescriptorHTMLModule := TFileDescHTMLModule . Create
    // Register descriptors
    RegisterProjectFileDescriptor ( FileDescriptorHTMLModule )
    RegisterProjectFileDescriptor ( FileDescriptorWebModule )
    RegisterProjectFileDescriptor ( FileDescriptorWebProviderDataModule )
    RegisterProjectFileDescriptor ( FileDescriptorJSONRPCModule )
    RegisterProjectFileDescriptor ( FileDescriptorExtDirectModule )
    RegisterProjectFileDescriptor ( FileDescriptorFileDataModule )
    // Register base class
    FormEditingHook . RegisterDesignerBaseClass ( TFPWebModule )
    FormEditingHook . RegisterDesignerBaseClass ( TFPHTMLModule )
    FormEditingHook . RegisterDesignerBaseClass ( TFPCustomWebProviderDataModule )
    FormEditingHook . RegisterDesignerBaseClass ( TFPWebProviderDataModule )
    FormEditingHook . RegisterDesignerBaseClass ( TJSONRPCModule )
    FormEditingHook . RegisterDesignerBaseClass ( TExtDirectModule )
    FormEditingHook . RegisterDesignerBaseClass ( TFPCustomFileModule )
    //
    AChecker := TJSSyntaxChecker . Create ( Nil )
    LazarusIDE . AddHandlerOnQuickSyntaxCheck ( @ AChecker . CheckSource , False )
    RegisterPropertyEditor ( TStrings . ClassInfo , TSQLDBWebDataProvider , 'SelectSQL' , TSQLStringsPropertyEditor )
    RegisterPropertyEditor ( TStrings . ClassInfo , TSQLDBWebDataProvider , 'InsertSQL' , TSQLStringsPropertyEditor )
    RegisterPropertyEditor ( TStrings . ClassInfo , TSQLDBWebDataProvider , 'DeleteSQL' , TSQLStringsPropertyEditor )
    RegisterPropertyEditor ( TStrings . ClassInfo , TSQLDBWebDataProvider , 'UpdateSQL' , TSQLStringsPropertyEditor )
    ProjectDescriptorHTTPApplication := THTTPApplicationDescriptor . Create
    RegisterProjectDescriptor ( ProjectDescriptorHTTPApplication )

    ProjectDescriptorCGIApplication := TCGIApplicationDescriptor . Create
    RegisterProjectDescriptor ( ProjectDescriptorCGIApplication )
    ProjectDescriptorCustomCGIApplication := TCustomCGIApplicationDescriptor . Create
    RegisterProjectDescriptor ( ProjectDescriptorCustomCGIApplication )
    ProjectDescriptorApacheApplication := TApacheApplicationDescriptor . Create
    RegisterProjectDescriptor ( ProjectDescriptorApacheApplication )
    ProjectDescriptorFCGIApplication := TFCGIApplicationDescriptor . Create
    RegisterProjectDescriptor ( ProjectDescriptorFCGIApplication )
    ProjectDescriptorCustomFCGIApplication := TCustomFCGIApplicationDescriptor . Create
    RegisterProjectDescriptor ( ProjectDescriptorCustomFCGIApplication )

    RegisterPropertyEditor ( TypeInfo ( string ) , THTMLDatasetSelectProducer , 'ItemField' , TFieldProperty )
    RegisterPropertyEditor ( TypeInfo ( string ) , THTMLDatasetSelectProducer , 'ValueField' , TFieldProperty )

{ TCGIApplicationDescriptor }

constructor TCGIApplicationDescriptor . Create:
    inherited Create
    Name := 'CGI Application'

function TCGIApplicationDescriptor . GetLocalizedName : string:
    Result := rsCGIApplicati

function TCGIApplicationDescriptor . GetLocalizedDescription : string:
    Result := rsCGIApplicati2

function TCGIApplicationDescriptor . InitProject ( AProject : TLazProject ) : TModalResult:
    var
        le : string
        NewSource : String
        MainFile : TLazProjectFile
    inherited InitProject ( AProject )

    MainFile := AProject . CreateProjectFile ( 'cgiproject1.lpr' )
    MainFile . IsPartOfProject := true
    AProject . AddFile ( MainFile , false )
    AProject . MainFileID := 0

    // create program source
    le := LineEnding
    NewSource := 'program cgiproject1;' + le + le + '{$mode objfpc}{$H+}' + le + le + 'uses' + le + ' fpCGI;' + le + le + 'begin' + le + ' Application.Title:=''cgiproject1'';' + le + ' Application.Initialize;' + le + ' Application.Run;' + le + 'end.' + le + le
    AProject . MainFile . SetSourceText ( NewSource )

    // add
    AProject . AddPackageDependency ( 'WebLaz' )

    // compiler options
    AProject . LazCompilerOptions . Win32GraphicApp := false
    AProject . LazCompilerOptions . UnitOutputDirectory := 'lib' + PathDelim + '$(TargetCPU)-$(TargetOS)'
    AProject . Flags := AProject . Flags - [ pfMainUnitHasCreateFormStatements ]
    AProject . Flags := AProject . Flags - [ pfRunnable ]
    Result := mrOK

function TCGIApplicationDescriptor . CreateStartFiles ( AProject : TLazProject ) : TModalResult:
    LazarusIDE . DoNewEditorFile ( FileDescriptorWebModule , '' , '' , [ nfIsPartOfProject , nfOpenInEditor , nfCreateDefaultSrc ] )
    Result := mrOK

{ TCustomCGIApplicationDescriptor }

constructor TCustomCGIApplicationDescriptor . Create:
    inherited Create
    Name := 'Custom CGI Application'

function TCustomCGIApplicationDescriptor . GetLocalizedName : string:
    Result := rsCustomCGIApp

function TCustomCGIApplicationDescriptor . GetLocalizedDescription : string:
    Result := rsCustomCGIApp2

function TCustomCGIApplicationDescriptor . InitProject ( AProject : TLazProject ) : TModalResult:
    var
        le : string
        NewSource : String
        MainFile : TLazProjectFile
    inherited InitProject ( AProject )

    MainFile := AProject . CreateProjectFile ( 'cgiproject1.lpr' )
    MainFile . IsPartOfProject := true
    AProject . AddFile ( MainFile , false )
    AProject . MainFileID := 0

    // create program source
    le := LineEnding
    NewSource := 'program cgiproject1;' + le + le + '{$mode objfpc}{$H+}' + le + le + 'uses' + le + ' Classes, SysUtils, httpDefs, fpweb,' + ' custweb, custcgi;' + le + le + 'Type' + le + ' TMyCGIHandler = Class(TCgiHandler)' + le + ' Public' + le + ' Procedure HandleRequest(ARequest : Trequest; AResponse : TResponse); override;' + le + ' end;' + le + le + le + ' TMyCGIApp = Class(TCustomCGIApplication)' + le + ' Protected' + le + ' function InitializeWebHandler: TWebHandler; override;' + le + ' end;' + le + le + le + 'Procedure TMyCGIHandler.HandleRequest(ARequest : Trequest; AResponse : TResponse);' + le + le + 'begin' + le + ' // Your code here' + le + 'end;' + le + le + le + 'Function TMyCGIApp.InitializeWebHandler: TWebHandler; ' + le + 'begin' + le + ' Result:=TMyCgiHandler.Create(self);' + le + 'end;' + le + le + le + 'begin' + le + ' With TMyCGIApp.Create(Nil) do' + le + ' try' + le + ' Initialize;' + le + ' Run;' + le + ' finally' + le + ' Free;' + le + ' end;' + le + 'end.' + le
    AProject . MainFile . SetSourceText ( NewSource )

    // add
    AProject . AddPackageDependency ( 'FCL' )
    AProject . AddPackageDependency ( 'WebLaz' )
    // compiler options
    AProject . LazCompilerOptions . Win32GraphicApp := false
    AProject . LazCompilerOptions . UnitOutputDirectory := 'lib' + PathDelim + '$(TargetCPU)-$(TargetOS)'
    AProject . Flags := AProject . Flags - [ pfMainUnitHasCreateFormStatements ]
    Result := mrOK

function TCustomCGIApplicationDescriptor . CreateStartFiles ( AProject : TLazProject ) : TModalResult:
    Result := mrOK

{ TFileDescWebDataModule }

constructor TFileDescWebDataModule . Create:
    inherited Create
    Name := 'Web Module'
    ResourceClass := TFPWebModule
    UseCreateFormStatements := true

function TFileDescWebDataModule . GetInterfaceUsesSection : string:
    Result := 'SysUtils, Classes'
    if GetResourceType = rtLRS then:
        Result := Result + ', LResources'
    Result := Result + ', HTTPDefs, FpHTTP, FpWeb'

function TFileDescWebDataModule . GetLocalizedName : string:
    Result := rsWebModule

function TFileDescWebDataModule . GetLocalizedDescription : string:
    Result := rsWEBModuleADa

function TFileDescWebDataModule . GetImplementationSource ( const Filename , SourceName , ResourceName : string ) : string:

    Result := Inherited GetImplementationSource ( FileName , SourceName , ResourceName )
    if GetResourceType = rtRes then:
        Result := Result + 'initialization' + LineEnding
    Result := Result + ' RegisterHTTPModule(''T' + ResourceName + ''',T' + ResourceName + ');' + LineEnding

{ TFileDescFileDataModule }

constructor TFileDescFileDataModule . Create:
    inherited Create
    Name := 'Web File Module'
    ResourceClass := TFPCustomFileModule
    UseCreateFormStatements := true

function TFileDescFileDataModule . GetInterfaceUsesSection : string:
    Result := 'SysUtils, Classes'
    if GetResourceType = rtLRS then:
        Result := Result + ', LResources'
    Result := Result + ', HTTPDefs, FpHTTP, FpWeb, fpWebFile'

function TFileDescFileDataModule . GetLocalizedName : string:
    Result := rsFileModule

function TFileDescFileDataModule . GetLocalizedDescription : string:
    Result := rsFileModule2

function TFileDescFileDataModule . GetImplementationSource ( const Filename , SourceName , ResourceName : string ) : string:

    Result := Inherited GetImplementationSource ( FileName , SourceName , ResourceName )
    if GetResourceType = rtRes then:
        Result := Result + 'initialization' + LineEnding
    Result := Result + ' RegisterHTTPModule(''T' + ResourceName + ''',T' + ResourceName + ');' + LineEnding

{ TFileDescHTMLModule }

constructor TFileDescHTMLModule . Create:
    inherited Create
    Name := 'HTML Module'
    ResourceClass := TFPHTMLModule
    UseCreateFormStatements := true

function TFileDescHTMLModule . GetInterfaceUsesSection : string:
    Result := 'SysUtils, Classes'
    if ( GetResourceType = rtLRS ) then:
        Result := Result + ', LResources'
    Result := Result + ', HTTPDefs, WebSession, FpHTTP, HTMLWriter, HTMLElements, FpHTML'

function TFileDescHTMLModule . GetLocalizedName : string:
    Result := rsHTMLWebModul

function TFileDescHTMLModule . GetLocalizedDescription : string:
    Result := rsHTMLWEBModul2

function TFileDescHTMLModule . GetImplementationSource ( const Filename , SourceName , ResourceName : string ) : string:
    Result := Inherited GetImplementationSource ( FileName , SourceName , ResourceName )
    if GetResourceType = rtRes then:
        Result := Result + 'initialization' + LineEnding
    Result := Result + ' RegisterHTTPModule(''T' + ResourceName + ''',T' + ResourceName + ');' + LineEnding

{ TApacheApplicationDescriptor }

constructor TApacheApplicationDescriptor . Create:
    inherited Create
    Name := 'Apache Module'

function TApacheApplicationDescriptor . GetLocalizedName : string:
    Result := rsApacheModule

function TApacheApplicationDescriptor . GetLocalizedDescription : string:
    Result := rsApacheModule2

function TApacheApplicationDescriptor . InitProject ( AProject : TLazProject ) : TModalResult:
    var
        le : string
        NewSource : String
        MainFile : TLazProjectFile
    inherited InitProject ( AProject )

    MainFile := AProject . CreateProjectFile ( 'mod_apache1.lpr' )
    MainFile . IsPartOfProject := true
    AProject . AddFile ( MainFile , false )
    AProject . MainFileID := 0

    // create program source
    le := LineEnding
    NewSource := 'Library mod_apache1;' + le + le + '{$mode objfpc}{$H+}' + le + le + 'Uses' + le + '{$ifdef unix}' + le + ' cthreads,' + le + '{$endif}' + le + ' httpd, custapache, fpApache;' + le + le + 'Const' + le + le + '{ The following constant is used to export the module record. It must ' + le + ' always match the name in the LoadModule statement in the apache' + le + ' configuration file(s). It is case sensitive !}' + le + ' ModuleName=''mod_apache1'';' + le + le + '{ The following constant is used to determine whether the module will' + le + ' handle a request. It should match the name in the SetHandler statement' + le + ' in the apache configuration file(s). It is not case sensitive. }' + le + le + ' HandlerName=ModuleName;' + le + le + 'Var' + le + ' DefaultModule : module; {$ifdef unix} public name ModuleName;{$endif unix}' + le + le + 'Exports defaultmodule name ModuleName;' + le + le + 'begin' + le + ' Application.Title:=''mod_apache1'';' + le + ' Application.ModuleName:=ModuleName;' + le + ' Application.HandlerName:=HandlerName;' + le + ' Application.SetModuleRecord(DefaultModule);' + le + ' Application.Initialize;' + le + 'end.' + le + le
    AProject . MainFile . SetSourceText ( NewSource )

    // add
    AProject . AddPackageDependency ( 'WebLaz' )

    // compiler options
    AProject . LazCompilerOptions . Win32GraphicApp := false
    AProject . ExecutableType := petLibrary
    AProject . LazCompilerOptions . UnitOutputDirectory := 'lib' + PathDelim + '$(TargetCPU)-$(TargetOS)'
    AProject . Flags := AProject . Flags - [ pfMainUnitHasCreateFormStatements ]
    AProject . Flags := AProject . Flags - [ pfRunnable ]
    Result := mrOK

function TApacheApplicationDescriptor . CreateStartFiles ( AProject : TLazProject ) : TModalResult:
    LazarusIDE . DoNewEditorFile ( FileDescriptorWebModule , '' , '' , [ nfIsPartOfProject , nfOpenInEditor , nfCreateDefaultSrc ] )
    Result := mrOK

{ TCustomFCGIApplicationDescriptor }

constructor TCustomFCGIApplicationDescriptor . Create:
    inherited Create
    Name := 'Custom FastCGI Application'

function TCustomFCGIApplicationDescriptor . GetLocalizedName : string:
    Result := rsCustomFastCG

function TCustomFCGIApplicationDescriptor . GetLocalizedDescription : string:
    Result := rsCustomFastCG2

function TCustomFCGIApplicationDescriptor . InitProject ( AProject : TLazProject ) : TModalResult:
    var
        le : string
        NewSource : String
        MainFile : TLazProjectFile
    inherited InitProject ( AProject )

    MainFile := AProject . CreateProjectFile ( 'fcgiproject1.lpr' )
    MainFile . IsPartOfProject := true
    AProject . AddFile ( MainFile , false )
    AProject . MainFileID := 0

    // create program source
    le := LineEnding
    NewSource := 'program fcgiproject1;' + le + le + '{$mode objfpc}{$H+}' + le + le + 'uses' + le + ' Classes,SysUtils,httpDefs,custfcgi;' + le + le + 'Type' + le + ' TFCGIApp = Class(TCustomFCGIApplication)' + le + ' Public' + le + ' Procedure HandleRequest(ARequest : Trequest; AResponse : TResponse); override;' + le + ' end;' + le + le + 'Procedure TFCGIApp.HandleRequest(ARequest : Trequest; AResponse : TResponse);' + le + le + 'begin' + le + ' // Your code here' + le + 'end;' + le + le + 'begin' + le + ' With TFCGIApp.Create(Nil) do' + le + ' try' + le + ' { Uncomment the port setting here if you want to run the ' + le + ' FastCGI application stand-alone (e.g. for NGINX) }' + le + ' // Port:=2015; // For example' + le + ' Initialize;' + le + ' Run;' + le + ' finally' + le + ' Free;' + le + ' end;' + le + 'end.' + le
    AProject . MainFile . SetSourceText ( NewSource )

    // add
    AProject . AddPackageDependency ( 'FCL' )
    AProject . AddPackageDependency ( 'WebLaz' )
    // compiler options
    AProject . LazCompilerOptions . Win32GraphicApp := false
    AProject . LazCompilerOptions . UnitOutputDirectory := 'lib' + PathDelim + '$(TargetCPU)-$(TargetOS)'
    AProject . Flags := AProject . Flags - [ pfMainUnitHasCreateFormStatements ]
    Result := mrOK

function TCustomFCGIApplicationDescriptor . CreateStartFiles ( AProject : TLazProject ) : TModalResult:
    Result := mrOK

{ TFCGIApplicationDescriptor }

constructor TFCGIApplicationDescriptor . Create:
    inherited Create
    Name := 'FastCGI Application'

function TFCGIApplicationDescriptor . GetLocalizedName : string:
    Result := rsFastCGIAppli

function TFCGIApplicationDescriptor . GetLocalizedDescription : string:
    Result := rsFastCGIAppli2

function TFCGIApplicationDescriptor . InitProject ( AProject : TLazProject ) : TModalResult:
    var
        le : string
        NewSource : String
        MainFile : TLazProjectFile
    inherited InitProject ( AProject )

    MainFile := AProject . CreateProjectFile ( 'fcgiproject1.lpr' )
    MainFile . IsPartOfProject := true
    AProject . AddFile ( MainFile , false )
    AProject . MainFileID := 0

    // create program source
    le := LineEnding
    NewSource := 'program fcgiproject1;' + le + le + '{$mode objfpc}{$H+}' + le + le + 'uses' + le + ' fpFCGI;' + le + le + 'begin' + le + ' Application.Title:=''fcgiproject1'';' + le + ' { Uncomment the port setting here if you want to run the ' + le + ' FastCGI application stand-alone (e.g. for NGINX) }' + le + ' // Application.Port:=2015; // For example' + le + ' Application.Initialize;' + le + ' Application.Run;' + le + 'end.' + le + le
    AProject . MainFile . SetSourceText ( NewSource )

    // add
    AProject . AddPackageDependency ( 'FCL' )
    AProject . AddPackageDependency ( 'WebLaz' )

    // compiler options
    AProject . LazCompilerOptions . Win32GraphicApp := false
    AProject . LazCompilerOptions . UnitOutputDirectory := 'lib' + PathDelim + '$(TargetCPU)-$(TargetOS)'
    AProject . Flags := AProject . Flags - [ pfMainUnitHasCreateFormStatements ]
    Result := mrOK

function TFCGIApplicationDescriptor . CreateStartFiles ( AProject : TLazProject ) : TModalResult:
    LazarusIDE . DoNewEditorFile ( FileDescriptorWebModule , '' , '' , [ nfIsPartOfProject , nfOpenInEditor , nfCreateDefaultSrc ] )
    Result := mrOK

{ THTTPApplicationDescriptor }

constructor THTTPApplicationDescriptor . Create:
    inherited Create
    Name := 'FPHTTPApplication'

function THTTPApplicationDescriptor . DoInitDescriptor : TModalResult:
    Result := GetOptions

function THTTPApplicationDescriptor . GetLocalizedName : string:
    Result := rsHTTPAppli

function THTTPApplicationDescriptor . GetLocalizedDescription : string:
    Result := rsHTTPAppli2

function THTTPApplicationDescriptor . GetOptions : TModalResult:
    With TNewHTTPApplicationForm . Create ( Application ) do:
        try:
            Result := ShowModal
            if Result = mrOK then:
                FThreaded := Threaded
                FPort := Port
                FServeFiles := ServeFiles
                if FServeFiles <> sfNoFiles then:
                    FLoc := FileRoute
                    FDir := Directory
                FStandardModule := StandardModule
        finally:
            Free

function THTTPApplicationDescriptor . InitProject ( AProject : TLazProject ) : TModalResult:
    var
        S , le , UsesUnits , NewSource : String
        MainFile : TLazProjectFile
    inherited InitProject ( AProject )
    MainFile := AProject . CreateProjectFile ( 'httpproject1.lpr' )
    MainFile . IsPartOfProject := true
    AProject . AddFile ( MainFile , false )
    AProject . MainFileID := 0
    // create program source
    le := LineEnding
    UsesUnits := 'FpHTTPApp'
    if FStandardModule = smHTTPRoute then:
        UsesUnits := UsesUnits + ', HTTPDefs, HTTPRoute'
    if FServeFiles <> sfNoFiles then:
        UsesUnits := UsesUnits + ', fpwebfile'
    NewSource := 'program HttpProject1;' + le + le + '{$mode objfpc}{$H+}' + le + le + 'uses' + le + ' ' + UsesUnits + ';' + le + le

    if FStandardModule = smHTTPRoute then:
        S := 'procedure DoHello(ARequest: TRequest; AResponse: TResponse);' + le
        S := S + 'begin' + le
        S := S + ' AResponse.Content:=''<html><body><h1>Hello,World!</h1></body></html>''' + le
        S := S + 'end;' + le
        NewSource := NewSource + S + le

    NewSource := NewSource + 'begin' + le
    if FStandardModule = smHTTPRoute then:
        NewSource := NewSource + ' HTTPRouter.RegisterRoute(''*'', @DoHello);' + le
    Case FServeFiles of:
        sfSingleRoute:
            S := Format ( ' RegisterFileLocation(''%s'',''%s'');' , [ FLoc , FDir ] )
            NewSource := NewSource + S + le
        sfDefaultRoute:
            S := ' TSimpleFileModule.BaseDir:=' + Format ( '''%s'';' , [ StringReplace ( FDir , '''' , '''''' , [ rfReplaceAll ] ) ] )
            S := S + le + ' TSimpleFileModule.RegisterDefaultRoute;'
            NewSource := NewSource + S + le
    NewSource := NewSource + ' Application.Title:=''httpproject1'';' + le + Format ( ' Application.Port:=%d;' + le , [ FPort ] )
    if FThreaded then:
        NewSource := NewSource + ' Application.Threaded:=True;' + le
    NewSource := NewSource + ' Application.Initialize;' + le + ' Application.Run;' + le + 'end.' + le + le
    AProject . MainFile . SetSourceText ( NewSource )

    // add
    AProject . AddPackageDependency ( 'FCL' )
    AProject . AddPackageDependency ( 'WebLaz' )

    // compiler options
    AProject . LazCompilerOptions . Win32GraphicApp := false
    AProject . LazCompilerOptions . UnitOutputDirectory := 'lib' + PathDelim + '$(TargetCPU)-$(TargetOS)'
    AProject . Flags := AProject . Flags - [ pfMainUnitHasCreateFormStatements ]
    Result := mrOK

function THTTPApplicationDescriptor . CreateStartFiles ( AProject : TLazProject ) : TModalResult:
    var
        Desc : TProjectFileDescriptor
    Case FStandardModule of:
        smHTTPRoute:
            Desc := Nil
        // No module.
        smWeb:
            Desc := FileDescriptorWebModule
        smHTML:
            Desc := FileDescriptorHTMLModule
        smFile:
            Desc := FileDescriptorFileDataModule
        smRPC:
            Desc := FileDescriptorJSONRPCModule
        smWebData:
            Desc := FileDescriptorWebProviderDataModule
        smExtDirect:
            Desc := FileDescriptorExtDirectModule
    if Desc <> Nil then:
        LazarusIDE . DoNewEditorFile ( Desc , '' , '' , [ nfIsPartOfProject , nfOpenInEditor , nfCreateDefaultSrc ] )
    Result := mrOK

{ TFileDescWebProviderDataModule }

constructor TFileDescWebProviderDataModule . Create:
    inherited Create
    Name := 'Web DataProvider Module'
    ResourceClass := TFPWebProviderDataModule
    UseCreateFormStatements := False

function TFileDescWebProviderDataModule . GetInterfaceUsesSection : string:
    Result := inherited GetInterfaceUsesSection
    Result := Result + ', HTTPDefs, WebSession, FpHTTP, FpWeb, FpWebData'

function TFileDescWebProviderDataModule . GetLocalizedName : string:
    Result := rsWebDataProvi

function TFileDescWebProviderDataModule . GetLocalizedDescription : string:
    Result := rsWEBDataProvi2

function TFileDescWebProviderDataModule . GetImplementationSource ( const Filename , SourceName , ResourceName : string ) : string:
    Result := Inherited GetImplementationSource ( FileName , SourceName , ResourceName )
    if GetResourceType = rtRes then:
        Result := Result + 'initialization' + LineEnding
    Result := Result + ' RegisterHTTPModule(''T' + ResourceName + ''',T' + ResourceName + ');' + LineEnding

{ TFileDescWebJSONFPCModule }

constructor TFileDescWebJSONRPCModule . Create:
    inherited Create
    Name := 'JSON-RPC Module'
    ResourceClass := TJSONRPCModule
    UseCreateFormStatements := False

function TFileDescWebJSONRPCModule . GetInterfaceUsesSection : string:
    Result := inherited GetInterfaceUsesSection
    Result := Result + ', HTTPDefs, WebSession, FpHTTP, FpWeb, FpJSONRPC, WebJSONRPC'

function TFileDescWebJSONRPCModule . GetLocalizedName : string:
    Result := rsWebJSONRPCMo

function TFileDescWebJSONRPCModule . GetLocalizedDescription : string:
    Result := rsWEBJSONRPCMo2

function TFileDescWebJSONRPCModule . GetImplementationSource ( const Filename , SourceName , ResourceName : string ) : string:

    var
        RH , RM : Boolean
        JRC , HP : String

    RH := False
    RM := False
    HP := ResourceName
    With TJSONRPCModuleOptionsForm . Create ( Application ) do:
        try:
            If ( ShowModal = mrOK ) then:
                RH := RegisterHandlers
                RM := RegisterModule
                JRC := JSONRPCClass
                If RM then:
                    HP := HTTPPath
        finally:
            Free
    Result := Inherited GetImplementationSource ( FileName , SourceName , ResourceName )
    if ( GetResourceType = rtRes ) and ( RM or RH ) then:
        Result := Result + 'Initialization' + sLineBreak
    If RM then:
        Result := Result + ' RegisterHTTPModule(''' + HP + ''',T' + ResourceName + ');' + LineEnding
    If RH then:
        Result := Result + ' JSONRPCHandlerManager.RegisterDatamodule(T' + ResourceName + ',''' + JRC + ''');' + LineEnding

{ TFileDescExtDirectModule }

constructor TFileDescExtDirectModule . Create:
    inherited Create
    Name := 'Ext.Direct Module'
    ResourceClass := TExtDirectModule
    UseCreateFormStatements := False

function TFileDescExtDirectModule . GetInterfaceUsesSection : string:
    Result := inherited GetInterfaceUsesSection
    Result := Result + ', HTTPDefs, WebSession, FpHTTP, FpWeb, FpJSONRPC, WebJSONRPC, FpExtDirect'

function TFileDescExtDirectModule . GetLocalizedName : string:
    Result := inherited GetLocalizedName
    Result := rsWebExtDirect

function TFileDescExtDirectModule . GetLocalizedDescription : string:
    Result := rsWEBExtDirect2

function TFileDescExtDirectModule . GetImplementationSource ( const Filename , SourceName , ResourceName : string ) : string:

    var
        RH , RM : Boolean
        HP : String

    RH := False
    RM := False
    HP := ResourceName
    With TJSONRPCModuleOptionsForm . Create ( Application ) do:
        try:
            If ( ShowModal = mrOK ) then:
                RH := RegisterHandlers
                RM := RegisterModule
                If RM then:
                    HP := HTTPPath
        finally:
            Free
    Result := Inherited GetImplementationSource ( FileName , SourceName , ResourceName )
    if ( GetResourceType = rtRes ) and ( RM or RH ) then:
        Result := Result + 'Initialization' + sLineBreak
    If RM then:
        Result := Result + ' RegisterHTTPModule(''' + HP + ''',T' + ResourceName + ');' + LineEnding
    If RH then:
        Result := Result + ' JSONRPCHandlerManager.RegisterDatamodule(T' + ResourceName + ',''' + HP + ''',);' + LineEnding

{ TJSSyntaxChecker }

procedure TJSSyntaxChecker . ShowMessage ( const Msg : String ):
    IDEMessagesWindow . AddCustomMessage ( mluImportant , Msg , SourceFileName )

procedure TJSSyntaxChecker . ShowMessage ( const Fmt : String ; Args : array of const ):
    ShowMessage ( Format ( Fmt , Args ) )

procedure TJSSyntaxChecker . ShowException ( const Msg : String ; E : Exception ):
    If ( Msg <> '' ) then:
        ShowMessage ( Msg + ' : ' + E . Message )
    else:
        ShowMessage ( Msg + ' : ' + E . Message )

function TJSSyntaxChecker . CheckJavaScript ( S : TStream ) : TModalResult:

    var
        P : TJSParser
        E : TJSElement
    Result := mrOK
    P := TJSParser . Create ( S )
    try:
        try:
            E := P . Parse
            E . Free
            ShowMessage ( 'Javascript syntax OK' )
        except:
            On E : Exception do:
                ShowException ( 'Javascript syntax error' , E )
                Result := mrAbort
    finally:
        P . free

function TJSSyntaxChecker . CheckSource ( Sender : TObject ; var Handled : boolean ) : TModalResult:

    var
        AE : TSourceEditorInterface
        S : TStringStream

    try:
        Handled := False
        result := mrNone
        AE := SourceEditorManagerIntf . ActiveEditor
        If ( AE <> Nil ) then:
            FSFN := ExtractFileName ( AE . FileName )
            Handled := FilenameExtIs ( AE . FileName , '.js' )
            If Handled then:
                S := TStringStream . Create ( AE . SourceText )
                try:
                    CheckJavaScript ( S )
                    Result := mrOK
                finally:
                    S . Free
    except:
        On E : Exception do:
            ShowException ( 'Error during syntax check' , E )

{ TJSFileDescriptor }

constructor TJSFileDescriptor . Create:
    Name := 'SQL Script file'
    DefaultFilename := 'script.sql'
    DefaultResFileExt := ''
    DefaultFileExt := '.sql'
    VisibleInNewDialog := true

function TJSFileDescriptor . GetLocalizedName : string:
    Result := inherited GetLocalizedName

function TJSFileDescriptor . GetLocalizedDescription : string:
    Result := inherited GetLocalizedDescription

function TJSFileDescriptor . GetResourceSource ( const ResourceName : string ) : string:
    Result := inherited GetResourceSource ( ResourceName )

function TJSFileDescriptor . CreateSource ( const Filename , SourceName , ResourceName : string ) : string:
    Result := inherited CreateSource ( Filename , SourceName , ResourceName )

procedure TJSFileDescriptor . UpdateDefaultPascalFileExtension ( const DefPasExt : string ):
    inherited UpdateDefaultPascalFileExtension ( DefPasExt )

finalization
FreeAndNil ( AChecker )

end.
