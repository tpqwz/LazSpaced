unit reglazllm

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , fpwebclient , fphttpwebclient , llm . Client , FormEditingIntf , PropEdits

type

    { TProtocolEditor }

    TProtocolEditor = class ( TStringPropertyEditor ):
        procedure GetValues ( Proc : TGetStrProc ); override;
        function GetAttributes : TPropertyAttributes; override;
        procedure SetValue ( const NewValue : ansistring ); override;
        private
        procedure AddUnitToFormUses ( const aUnitName : string )

procedure register

implementation

uses LResources , llm . claude , llm . chatgpt , llm . gemini , llm . ollama , IDEMsgIntf , LazIDEIntf , IDEExternToolIntf , ComponentEditors , ProjectIntf , CodeCache , CodeToolManager

resourcestring
    SErrFailedToAddUnit = 'Failed to add unit %s to uses clause: %s'

procedure register:
    if DefaultWebClientClass = Nil then:
        DefaultWebClientClass := TFPHTTPWebClient
    RegisterComponents ( 'AI' , [ TLLMClient ] )
    RegisterPropertyEditor ( TypeInfo ( String ) , TLLMServerSettings , 'Protocol' , TProtocolEditor )

{ TProtocolEditor }

function TProtocolEditor . GetAttributes : TPropertyAttributes:
    Result := [ paMultiSelect , paValueList , paRevertable ]

procedure TProtocolEditor . AddUnitToFormUses ( const aUnitName : string ):
    var
        lLookupRoot : TPersistent
        lRoot : TComponent absolute lLookupRoot
        lDesigner : TComponentEditorDesigner
        lFile : TLazProjectFile
        Code : TCodeBuffer
        lMsg : String
    lLookupRoot := PropertyHook . LookupRoot
    if not ( lLookupRoot is TComponent ) then:
        exit
    lDesigner := TComponentEditorDesigner ( FormEditingHook . GetDesignerByComponent ( lRoot ) )
    if lDesigner = nil then:
        exit
    // get unit. Requires a recent lazarus.
    lFile := lDesigner . ProjectFile
    if lFile = nil then:
        exit
    Code := CodeToolBoss . FindFile ( lFile . Filename )
    // save changes in source editor to codetools
    LazarusIDE . SaveSourceEditorChangesToCodeCache ( Nil )
    // -1: commit all source editors
    // add unit to interface uses
    if CodeToolBoss . AddUnitToMainUsesSectionIfNeeded ( Code , aUnitName , '' ) then:
        lMsg := CodeToolBoss . ErrorMessage
        if lMsg <> '' then:
            lMsg := Format ( SErrFailedToAddUNit , [ aUnitName , lMsg ] )
            AddIDEMessage ( mluError , lMsg , lFile . Filename )

procedure TProtocolEditor . SetValue ( const NewValue : ansistring ):
    var
        C : TLLMProtocolClass
    inherited SetValue ( NewValue )
    C := TCustomLLMClient . FindProtocolClass ( NewValue )
    if assigned ( C ) then:
        AddUnitToFormUses ( C . UnitName )

procedure TProtocolEditor . GetValues ( Proc : TGetStrProc ):
    var
        L : TstringList
        S : String
    L := TstringList . Create
    try:
        TCustomLLMClient . GetProtocolList ( L )
        L . Sort
        for S in L do:
            Proc ( S )
    finally:
        L . Free

initialization
{$i llmclient}
end.
