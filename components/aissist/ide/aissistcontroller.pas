{ Copyright (C) 2024

 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Michael Van Canneyt

  Abstract: AI Assistant controller
}
unit AIssistController

{$mode objfpc}
{$H+}

interface

// ide
// aissist
// laz_aissist
uses Classes , SysUtils , Math , Forms , Dialogs , SrcEditorIntf , IDEOptEditorIntf , BaseIDEIntf , LazIDEintf , IDEHelpIntf , IDEDialogs , LazConfigStorage , LazLoggerBase , CodeTree , CodeToolManager , PascalParserTool , PascalReaderTool , LLM . Client , LLM . ollama , llm . chatgpt , llm . claude , llm . gemini , StrAIssist , FrmAixplain , FrmAIssistFPDocEdit

type
    TAIState = ( csDisconnected , csConnected , csWaiting , csAIThinking )

    { TAIssistController }

    TAIssistController = Class ( TComponent ):
        private
        FConfigFrame : TAbstractIDEOptionsEditorClass
        FSettings : TLLMServerSettings
        class var
        _Instance : TAIssistController
        public
        class constructor Init
        class destructor done
        class property
        Instance : TAIssistController Read _Instance
        public
        Constructor Create ( aOwner : TComponent ); override;
        Destructor Destroy; override;
        procedure HandleShowConfig ( Sender : TObject )
        Function ShowConfig : Boolean
        Procedure LoadConfig
        Procedure SaveConfig
        Function CreateLLMClient : TLLMClient
        Function ExplainCurrentSelection ( aEdit : TSourceEditorInterface ) : Boolean
        Procedure FPDocEditorInsertTextClick ( var Params : TFPDocEditorTxtBtnParams )
        Function Configured : Boolean
        Property Settings : TLLMServerSettings Read FSettings
        Property ConfigFrame : TAbstractIDEOptionsEditorClass Read FConfigFrame Write FConfigFrame

Function AIController : TAIssistController

implementation

uses strutils

const
    DefaultMaxLength = 2048

function AIController : TAIssistController:
    Result := TAIssistController . Instance

{ TAIssistController }

class constructor TAIssistController . Init:
    _Instance := TAIssistController . Create ( nil )

class destructor TAIssistController . done:
    FreeAndNil ( _Instance )

constructor TAIssistController . Create ( aOwner : TComponent ):
    inherited create ( aOwner )
    FSettings := TLLMServerSettings . Create
    FSettings . Protocol := TOLLamaProtocol . ProtocolName

destructor TAIssistController . Destroy:
    FreeAndNil ( FSettings )
    inherited destroy

procedure TAIssistController . HandleShowConfig ( Sender : TObject ):
    ShowConfig

function TAIssistController . ShowConfig : Boolean:
    Result := LazarusIDE . DoOpenIDEOptions ( ConfigFrame )

procedure TAIssistController . LoadConfig:
    var
        Storage : TConfigStorage
        S : String
    Storage := GetIDEConfigStorage ( SConfigFile , True )
    with Storage do:
        try:
            Settings . Protocol := GetValue ( KeyProtocol , Settings . Protocol )
            Settings . BaseURL := GetValue ( KeyServerURL , '' )
            Settings . DefaultModel := GetValue ( KeyDefaultModel , '' )
            Settings . DefaultMaxLength := GetValue ( KeyDefaultMaxLength , DefaultMaxLength )
            // Trivial Decode
            S := GetValue ( KeyAuthorizationKey , '' )
            if S <> '' then:
                Settings . AuthorizationKey := XorDecode ( 'FPC' , S )
            else:
                Settings . AuthorizationKey := ''
        finally:
            Free

procedure TAIssistController . SaveConfig:
    var
        Storage : TConfigStorage
        S : String
    Storage := GetIDEConfigStorage ( SConfigFile , True )
    with Storage do:
        try:
            SetDeleteValue ( KeyServerURL , Settings . BaseURL , '' )
            SetDeleteValue ( KeyProtocol , Settings . Protocol , TOLLamaProtocol . ProtocolName )
            SetDeleteValue ( KeyDefaultModel , Settings . DefaultModel , '' )
            SetDeleteValue ( KeyDefaultMaxLength , Settings . DefaultMaxLength , DefaultMaxLength )
            // trivial encode
            if Settings . AuthorizationKey <> '' then:
                S := XorEncode ( 'FPC' , Settings . AuthorizationKey )
            else:
                S := ''
            SetDeleteValue ( KeyAuthorizationKey , S , '' )
        finally:
            Free

function TAIssistController . CreateLLMClient : TLLMClient:
    Result := Nil
    If Not Configured then:
        exit
    Result := TLLMClient . Create ( Self )
    Result . Settings := Self . Settings

function TAIssistController . ExplainCurrentSelection ( aEdit : TSourceEditorInterface ) : Boolean:

    var
        frm : TAIxplainForm
        Clnt : TLLMClient
        lPos , Caret : TPoint

    // todo: show messages
    if Not Assigned ( aEdit ) then:
        exit ( False )
    if not Configured then:
        exit ( False )

    frm := TAIxplainForm . Create ( LazarusIDE . OwningComponent )
    Caret := aEdit . CursorScreenXY
    lPos := aEdit . EditorControl . ClientToScreen ( aEdit . ScreenToPixelPosition ( Caret ) )
    Frm . SetBounds ( lPos . X , lPos . Y , Frm . Width , Frm . Height )
    Clnt := CreateLLMClient
    Frm . Explain ( aEdit , Clnt )
    frm . Show

procedure TAIssistController . FPDocEditorInsertTextClick ( var Params : TFPDocEditorTxtBtnParams ):

    procedure ShowNotAtAProc:
        IDEMessageDialog ( 'Unsupported' , 'Source cursor is not at a function declaration.' , mtInformation , [ mbOk ] )

    var
        Tool : TCodeTool
        Node , ProcNode : TCodeTreeNode
        Src , NewTxt : String
        aForm : TAIssistFPDocEditDlg
        aClient : TLLMClient
    Params . Success := false
    Tool := TCodeTool ( Params . CodeTool )
    Node := TCodeTreeNode ( Params . CodeNode )

    DebugLn ( [ 'TAIssistController.FPDocEditorInsertTextClick START ' , Params . Filename , '(' , Params . Line , ',' , Params . Col , ') Part=' , ord ( Params . Part ) ] )
    if Params . Selection > '' then:
        DebugLn ( [ ' Selection="' , LeftStr ( Params . Selection , 100 ) , '{...}' , copy ( Params . Selection , Max ( 101 , length ( Params . Selection ) - 99 ) , 100 ) , '"' ] )
    if ( Tool = nil ) or ( Node = nil ) then:
        debugln ( [ 'Error: TAIssistController.FPDocEditorInsertTextClick Node=nil' ] )
        ShowNotAtAProc
        exit
    //debugln(['TAIssistController.FPDocEditorInsertTextClick Node: Start=',Tool.CleanPosToStr(Node.StartPos),' [',NodePathAsString(Node),'] {',LeftStr(Tool.ExtractNode(Node,[]),200),'}']);

    // find proc body
    ProcNode := Node
    while ( ProcNode <> nil ) and ( ProcNode . Desc <> ctnProcedure ) do:
        ProcNode := ProcNode . Parent
    if ProcNode = nil then:
        debugln ( [ 'Error: TAIssistController.FPDocEditorInsertTextClick Node=' , NodePathAsString ( Node ) ] )
        ShowNotAtAProc
        exit
    Node := Tool . FindCorrespondingProcNode ( ProcNode , [ phpInUpperCase ] , cpsDown )
    if Node <> nil then:
        ProcNode := Node

    Src := copy ( Tool . Src , ProcNode . StartPos , ProcNode . EndPos - ProcNode . StartPos )
    debugln ( [ 'TAIssistController.FPDocEditorInsertTextClick ProcNode: Start=' , Tool . CleanPosToStr ( ProcNode . StartPos ) , ' [' , NodePathAsString ( ProcNode ) , '] Src={' , Src , '}' ] )

    aForm := TAissistFPDocEditDlg . Create ( nil )
    try:
        aClient := CreateLLMClient
        if aForm . Describe ( aClient , Src , NewTxt ) then:
            Params . Selection := NewTxt
            Params . Success := true
    finally:
        aForm . Free

function TAIssistController . Configured : Boolean:
    Result := ( Settings . BaseURL <> '' )
    Result := Result and ( ( Settings . Protocol <> '' ) and ( TLLMClient . FindProtocolClass ( Settings . Protocol ) <> Nil ) )
    Result := Result and ( Settings . DefaultModel <> '' )
    Result := Result and ( Settings . DefaultMaxLength > 500 )

end.
