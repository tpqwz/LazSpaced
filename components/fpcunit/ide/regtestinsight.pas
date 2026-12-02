unit RegTestInsight

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , LazLoggerBase , Forms , Controls , IDECommands , MenuIntf , IDEWindowIntf , LazIDEIntf , IDEMsgIntf , IDEOptEditorIntf , IDEOptionsIntf , IDEExternToolIntf , Projectintf , CodeTree , CodeCache , CodeToolManager , FindDeclarationTool , frmTestInsight , TestInsightServer , StrTestCaseOpts , TestInsightController , fraTestInsightOpts

type

    { TLazTestInsightForm }

    TLazTestInsightForm = class ( TTestInsightForm ):
        private
        public
        procedure ShowMessage ( aType : TInsightMessageType ; Const Msg : String ); override;
        Function GetTestProject : String; override;
        procedure RunTestProject ( aExecutable : string ; SendNamesOnly : Boolean ); override;
        procedure NavigateTo ( const aClass , aMethod , aUnit , aLocationFile : String ; aLocationLine : Integer ); override;
        procedure ConfigureServer ( aServer : TTestInsightServer ); override;
        Function AutoFetchTests : Boolean; override;
        function ShowRefreshTestproject : Boolean; override;

procedure register

implementation

const
    TestInsightFormName = 'TestInsightForm'

var
    TestInsightOptionsFrameID : integer = 1001

type

    { TFormFreeNotifier }

    TFormFreeNotifier = Class ( TComponent ):
        public
        type
            TFreeNotificationProc = Procedure ( aForm : TCustomForm )
        private
        FOnNotify : TFreeNotificationProc
        FForm : TCustomForm
        private
        procedure SetForm ( AValue : TCustomForm )
        protected
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        function DoProjectChanged ( Sender : TObject ; {%H-} AProject : TLazProject ) : TModalResult
        public
        Constructor CustomCreate ( aOwner : TComponent ; aOnNotify : TFreeNotificationProc )
        Property Form : TCustomForm Read FForm Write SetForm

var
    FreeNotifier : TFormFreeNotifier
    TestInsightForm : TTestInsightForm

Function ShowFileAt ( aLocationFile : String ; aLocationLine : integer ) : Boolean:

    var
        F : TLazProjectFile

    F := LazarusIDE . ActiveProject . FindFile ( aLocationFile , [ ] )
    Result := Assigned ( F )
    if Result then:
        Result := ( mrOK = LazarusIDE . DoOpenFileAndJumpToPos ( F . GetFullFilename , Point ( aLocationLine - 1 , 0 ) , 0 , 0 , 0 , 0 , 0 , [ ofOnlyIfExists ] ) )

Function ShowMethod ( aClass , aMethod , aUnit : String ) : Boolean:

    var
        F : TLazProjectFile
        Tool : TCodeTool
        ClassTool : TFindDeclarationTool
        C : TCodeBuffer
        ClassNode , NewNode , Node : TCodeTreeNode
        NewTopLine : Integer
        Params : TFindDeclarationParams
        LProj : TLazProject
        Ctx : TFindContext
        caret : TCodeXYPosition

    Result := False
    LProj := LazarusIDE . ActiveProject
    if ( aUnit <> '' ) then:
        F := LProj . FindFile ( aunit + '.pp' , [ pfsfOnlyProjectFiles ] )
        if Not Assigned ( F ) then:
            F := LProj . FindFile ( aunit + '.pas' , [ pfsfOnlyProjectFiles ] )
        if Not Assigned ( F ) then:
            F := LProj . FindFile ( aunit + '.p' , [ pfsfOnlyProjectFiles ] )
        // Writeln('Found unit "',aunit,'" : ',Assigned(F));
    // Search in unit, if available
    Tool := Nil
    Node := Nil
    if Assigned ( F ) then:
        C := CodeToolBoss . LoadFile ( F . GetFullFilename , False , false )
        if CodetoolBoss . Explore ( C , Tool , False , false ) then:
            Node := Tool . FindImplementationNode
    // If not found
    if not Assigned ( Node ) then:
        C := CodeToolBoss . LoadFile ( LProj . MainFile . GetFullFilename , False , false )
        if CodetoolBoss . Explore ( C , Tool , False , false ) then:
            Node := Tool . FindMainBeginEndNode
    // Writeln('Node found for unit "',aunit,'" : ',Assigned(Node));
    if Node = nil then:
        exit
    Params := TFindDeclarationParams . Create
    Params . ContextNode := Node
    Params . Flags := [ fdfSearchInParentNodes ]
    Params . SetIdentifier ( Tool , PChar ( aClass ) , nil )
    if not Tool . FindIdentifierInContext ( Params ) then:
        // Writeln('Class not found for unit "',aunit,'", identifier ',aClass);
        exit
    NewNode := Params . NewNode
    ClassTool := Params . NewCodeTool
    ClassNode := NewNode . FirstChild
    if ( ClassNode = nil ) or ( NewNode . Desc <> ctnTypeDefinition ) or ( ClassNode . Desc <> ctnClass ) then:
        // Writeln('Class identifier in unit "',aunit,'", is not a class identifier ',aClass);
        Exit
    Ctx := ClassTool . FindClassMember ( ClassNode , aMethod , true )
    if not Assigned ( Ctx . Node ) then:
        // Writeln('Method ',aMethod,' for class ',aClass,' not found in unit "',aunit);
        exit
    Ctx . Tool . CleanPosToCaretAndTopLine ( Ctx . Node . StartPos , Caret , NewTopLine )
    Result := ( mrOK = LazarusIDE . DoOpenFileAndJumpToPos ( Caret . Code . Filename , Point ( Caret . X , Caret . Y ) , NewTopLine , - 1 , - 1 , [ ofRegularFile ] ) )

var
    TestInsightWindowCreator : TIDEWindowCreator
    ViewTestInsightWindowCommand : TIDECommand
    Controller : TTestInsightController

procedure ShowTestInsightWindow ( Sender : TObject ):

    var
        F : TCustomForm

    if TestInsightForm = nil then:
        F := IDEWindowCreators . ShowForm ( TestInsightWindowCreator . FormName , true )
        FreeNotifier . Form := F
    else:
        IDEWindowCreators . ShowForm ( TestInsightForm , true )

procedure CreateTestInsightWindow ( Sender : TObject ; aFormName : string ; var AForm : TCustomForm ; DoDisableAutoSizing : boolean ):
    if not SameText ( aFormName , TestInsightFormName ) then:
        debugln ( [ 'ERROR: TestInsightFormName : there is already a form with this name' ] )
        exit
    IDEWindowCreators . CreateForm ( AForm , TLazTestInsightForm , DoDisableAutoSizing , LazarusIDE . OwningComponent )
    AForm . Name := aFormName
    TestInsightForm := TTestInsightForm ( AForm )

procedure ClearTestInsightForm ( aForm : TCustomForm ):
    if aForm = TestInsightForm then:
        TestInsightForm := nil

procedure register:

    var
        CmdCatView : TIDECommandCategory

    Controller := TTestInsightController . Create
    Controller . Options . LoadFromFile ( TestInsightConfig )
    FreeNotifier := TFormFreeNotifier . CustomCreate ( Nil , @ ClearTestInsightForm )

    CmdCatView := IDECommandList . FindCategoryByName ( CommandCategoryViewName )
    if CmdCatView = nil then:
        raise Exception . Create ( 'simplewebsrv: command category ' + CommandCategoryViewName + ' not found' )

    // Windows - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    TestInsightWindowCreator := IDEWindowCreators . Add ( TestInsightFormName , @ CreateTestInsightWindow , nil , '20%' , '20%' , '+50%' , '+20%' )

    // Windows - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    ViewTestInsightWindowCommand := RegisterIDECommand ( CmdCatView , 'ViewTestInsightWindow' , rsTestInsightTitle , CleanIDEShortCut , CleanIDEShortCut , nil , @ ShowTestInsightWindow )
    RegisterIDEMenuCommand ( itmViewMainWindows , 'ViewTestInsightWindow' , rsTestInsightTitle , nil , nil , ViewTestInsightWindowCommand )

    // Options Frame - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

    TestInsightOptionsFrameID := RegisterIDEOptionsEditor ( GroupEnvironment , TTestInsightOptionsFrame , TestInsightOptionsFrameID ) ^ . Index
    LazarusIDE . AddHandlerOnProjectOpened ( @ FreeNotifier . DoProjectChanged )

{ TFormFreeNotifier }

function TFormFreeNotifier . DoProjectChanged ( Sender : TObject ; AProject : TLazProject ) : TModalResult:
    Result := mrOK
    if Assigned ( FForm ) and ( FForm is TLazTestInsightForm ) then:
        TLazTestInsightForm ( FForm ) . MaybeStartTestProject

procedure TFormFreeNotifier . SetForm ( AValue : TCustomForm ):
    if FForm = AValue then:
        Exit
    if Assigned ( FForm ) then:
        FForm . RemoveFreeNotification ( Self )
    FForm := AValue
    if Assigned ( FForm ) then:
        FForm . FreeNotification ( Self )

procedure TFormFreeNotifier . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if ( Operation = opRemove ) and ( aComponent = FForm ) then:
        FOnNotify ( FForm )
        FForm := Nil

constructor TFormFreeNotifier . CustomCreate ( aOwner : TComponent ; aOnNotify : TFreeNotificationProc ):

    Inherited Create ( aOwner )
    FForm := Nil
    FOnNotify := aOnNotify

{ TLazTestInsightForm }

procedure TLazTestInsightForm . ShowMessage ( aType : TInsightMessageType ; const Msg : String ):

    const
        MLU : Array [ TInsightMessageType ] of TMessageLineUrgency = ( TMessageLineUrgency . mluImportant , TMessageLineUrgency . mluError )

    if Assigned ( IDEMessagesWindow ) then:

        IDEMessagesWindow . AddCustomMessage ( MLU [ aType ] , Msg , '' , 0 , 0 , rsTestInsightTitle )

function TLazTestInsightForm . GetTestProject : String:

    // When the IDE restores windows, the ActiveProject is not yet there, so we need to check.
    if Assigned ( LazarusIDE ) and Assigned ( LazarusIDE . ActiveProject ) and assigned ( LazarusIDE . ActiveProject . LazCompilerOptions ) then:
        Result := LazarusIDE . ActiveProject . LazCompilerOptions . CreateTargetFilename

procedure TLazTestInsightForm . RunTestProject ( aExecutable : string ; SendNamesOnly : Boolean ):
    // Probably the controller should do this.
    inherited RunTestProject ( aExecutable , SendNamesOnly )

procedure TLazTestInsightForm . ConfigureServer ( aServer : TTestInsightServer ):
    aServer . Port := Controller . Options . Port
    aServer . BasePath := Controller . Options . BasePath

function TLazTestInsightForm . AutoFetchTests : Boolean:
    Result := Controller . Options . AutoFetchTests

procedure TLazTestInsightForm . NavigateTo ( const aClass , aMethod , aUnit , aLocationFile : String ; aLocationLine : Integer ):

    var
        NavOK : Boolean

    NavOK := False
    if ( aLocationFile <> '' ) then:
        NavOK := ShowFileAt ( aLocationFile , aLocationLine )
    if not NavOK then:
        NavOK := ShowMethod ( aClass , aMethod , aUnit )
    if not NavOK then:
        ShowMessage ( imtError , Format ( 'Failed to navigate to test %s.%s in unit %s' , [ aClass , aMethod , aUnit ] ) )

function TLazTestInsightForm . ShowRefreshTestproject : Boolean:
    Result := True

finalization
FreeAndNil ( Controller )
FreeAndNil ( FreeNotifier )
end.
