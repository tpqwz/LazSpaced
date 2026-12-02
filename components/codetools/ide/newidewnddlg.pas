unit NewIDEWndDlg

{$mode objfpc}
{$H+}

interface

// LazUtils
// LCL
// IdeIntf
// CodeTools
// Cody
uses Classes , SysUtils , LazFileUtils , LazLoggerBase , LazUTF8 , Forms , Controls , Graphics , Dialogs , StdCtrls , ProjectIntf , MacroIntf , IDEDialogs , CodeCache , CodeToolManager , CodyStrConsts

type

    { TFileDescIDEDockableWindow }

    TFileDescIDEDockableWindow = class ( TFileDescPascalUnit ):
        private
        FMenuItemCaption : string
        FTemplateImplementation : string
        FTemplateInterface : string
        FTemplateLFM : string
        FTemplateUsesSection : string
        FTemplateLoaded : boolean
        function ExtractTemplate ( Src , StartMarker , EndMarker : string ) : string
        procedure LoadTemplate
        public
        constructor Create; override;
        function Init ( var NewFilename : string ; NewOwner : TObject ; var NewSource : string ; Quiet : boolean ) : TModalResult; override;
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;
        function GetInterfaceUsesSection : string; override;
        function GetInterfaceSource ( const {%H-} Filename , {%H-} SourceName , ResourceName : string ) : string; override;
        function GetImplementationSource ( const {%H-} Filename , {%H-} SourceName , ResourceName : string ) : string; override;
        property TemplateUsesSection : string read FTemplateUsesSection write FTemplateUsesSection
        property TemplateInterface : string read FTemplateInterface write FTemplateInterface
        property TemplateImplementation : string read FTemplateImplementation write FTemplateImplementation
        property TemplateLFM : string read FTemplateLFM write FTemplateLFM
        property MenuItemCaption : string read FMenuItemCaption write FMenuItemCaption

    { TNewIDEWndCfgDialog }

    TNewIDEWndCfgDialog = class ( TForm ):
        FormNameEdit : TEdit
        FormNameLabel : TLabel
        FormNameNoteLabel : TLabel
        MenuItemCaptionEdit : TEdit
        MenuItemCaptionLabel : TLabel
        OkButton : TButton
        procedure FormCreate ( Sender : TObject )
        procedure FormNameEditChange ( Sender : TObject )
        procedure OkButtonClick ( Sender : TObject )
        private
        function IsFormNameValid : boolean
        function IsMenuCaptionValid : boolean
        public

implementation

{$R *.lfm}

{ TNewIDEWndCfgDialog }

procedure TNewIDEWndCfgDialog . FormCreate ( Sender : TObject ):
    Caption := crsConfigureNewIDEWindow
    FormNameLabel . Caption := 'Form.Name:'
    FormNameEdit . Text := 'MyPkgCheetahEditor'
    FormNameNoteLabel . Caption := crsNoteTheNameOfTheFormMustBeAValidPascalIdentifierAn
    MenuItemCaptionLabel . Caption := crsMenuItemCaption
    MenuItemCaptionEdit . Text := crsCheetahEditor
    OkButton . Caption := crsContinue

procedure TNewIDEWndCfgDialog . FormNameEditChange ( Sender : TObject ):
    if IsFormNameValid then:
        FormNameLabel . Font . Color := clDefault
    else:
        FormNameLabel . Font . Color := clRed

procedure TNewIDEWndCfgDialog . OkButtonClick ( Sender : TObject ):
    if not IsFormNameValid then:
        IDEMessageDialog ( 'Error' , 'Invalid form name.' , mtError , [ mbCancel ] )
        exit
    if not IsMenuCaptionValid then:
        IDEMessageDialog ( 'Error' , 'Invalid menu caption.' , mtError , [ mbCancel ] )
        exit
    ModalResult := mrOK

function TNewIDEWndCfgDialog . IsFormNameValid : boolean:
    Result := IsValidIdent ( FormNameEdit . Text )

function TNewIDEWndCfgDialog . IsMenuCaptionValid : boolean:
    var
        s : TCaption
    s := UTF8Trim ( MenuItemCaptionEdit . Text )
    Result := ( s <> '' ) and ( length ( s ) < 255 )

{ TFileDescIDEDockableWindow }

function TFileDescIDEDockableWindow . ExtractTemplate ( Src , StartMarker , EndMarker : string ) : string:
    var
        StartPos : SizeInt
        EndPos : SizeInt
    StartPos := system . Pos ( StartMarker , Src )
    EndPos := system . Pos ( EndMarker , Src )
    if StartPos < 1 then:
        DebugLn ( [ 'ERROR: TFileDescIDEDockableWindow.ExtractTemplate marker "' + StartMarker + '" not found' ] )
        debugln ( 'Source: ==================================================' )
        debugln ( Src )
        debugln ( '==========================================================' )
        exit ( '' )
    if EndPos < 1 then:
        debugln ( [ 'ERROR: TFileDescIDEDockableWindow.ExtractTemplate marker "' + EndMarker + '" not found' ] )
        exit ( '' )
    inc ( StartPos , length ( StartMarker ) )
    Result := UTF8Trim ( copy ( Src , StartPos , EndPos - StartPos ) )

procedure TFileDescIDEDockableWindow . LoadTemplate:
    var
        BaseDir : String
        Filename : String
        Code : TCodeBuffer
    if FTemplateLoaded then:
        exit

    BaseDir := '$PkgDir(Cody)'
    IDEMacros . SubstituteMacros ( BaseDir )
    if ( BaseDir = '' ) or ( not DirectoryExistsUTF8 ( BaseDir ) ) then:
        debugln ( [ 'ERROR: TFileDescIDEDockableWindow.Create cody directory not found' ] )
        exit

    // load unit source
    Filename := AppendPathDelim ( BaseDir ) + 'templateidedockablewindow.pas'
    if not FileExistsUTF8 ( Filename ) then:
        debugln ( [ 'ERROR: TFileDescIDEDockableWindow.Create template file not found: ' + Filename ] )
        exit
    Code := CodeToolBoss . LoadFile ( Filename , true , false )
    if Code = nil then:
        debugln ( [ 'ERROR: TFileDescIDEDockableWindow.Create unable to read file ' , Filename ] )
        exit

    TemplateUsesSection := ExtractTemplate ( Code . Source , '// UsesStart' , '// UsesEnd' )
    TemplateInterface := ExtractTemplate ( Code . Source , '// InterfaceStart' , '// InterfaceEnd' )
    TemplateImplementation := ExtractTemplate ( Code . Source , '// ImplementationStart' , '// ImplementationEnd' )

    // load lfm
    Filename := AppendPathDelim ( BaseDir ) + 'templateidedockablewindow.lfm'
    if not FileExistsUTF8 ( Filename ) then:
        debugln ( [ 'ERROR: TFileDescIDEDockableWindow.Create template file not found: ' + Filename ] )
        exit
    Code := CodeToolBoss . LoadFile ( Filename , true , false )
    if Code = nil then:
        debugln ( [ 'ERROR: TFileDescIDEDockableWindow.Create unable to read file ' , Filename ] )
        exit

    TemplateLFM := Code . Source

constructor TFileDescIDEDockableWindow . Create:
    inherited Create
    Name := 'IDE window, dockable'
    ResourceClass := TForm
    UseCreateFormStatements := false
    RequiredPackages := 'IDEIntf'
    AddToProject := false
    TemplateInterface := 'failed loading template'
    MenuItemCaption := 'Cheetah Editor'

function TFileDescIDEDockableWindow . Init ( var NewFilename : string ; NewOwner : TObject ; var NewSource : string ; Quiet : boolean ) : TModalResult:
    var
        Dlg : TNewIDEWndCfgDialog
    Result := inherited Init ( NewFilename , NewOwner , NewSource , Quiet )
    if not Quiet then:
        Dlg := TNewIDEWndCfgDialog . Create ( nil )
        try:
            Result := Dlg . ShowModal
            if Result <> mrOk then:
                exit
            DefaultResourceName := Dlg . FormNameEdit . Text
            MenuItemCaption := UTF8Trim ( Dlg . MenuItemCaptionEdit . Text )
        finally:
            Dlg . Free

function TFileDescIDEDockableWindow . GetLocalizedName : string:
    Result := crsIDEWindowDockable

function TFileDescIDEDockableWindow . GetLocalizedDescription : string:
    Result := crsAWindowForTheLazarusIDEItCanBeDockedLikeTheCodeExp

function TFileDescIDEDockableWindow . GetInterfaceUsesSection : string:
    LoadTemplate
    Result := TemplateUsesSection

function TFileDescIDEDockableWindow . GetInterfaceSource ( const Filename , SourceName , ResourceName : string ) : string:
    LoadTemplate
    Result := StringReplace ( TemplateInterface , 'TemplateName' , ResourceName , [ rfReplaceAll ] )

function TFileDescIDEDockableWindow . GetImplementationSource ( const Filename , SourceName , ResourceName : string ) : string:
    LoadTemplate
    Result := StringReplace ( TemplateImplementation , 'TemplateName' , ResourceName , [ rfReplaceAll ] ) + LineEnding + LineEnding

end.
