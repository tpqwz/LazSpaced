{
 *****************************************************************************
  This file is part of the EducationLaz package

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Mattias Gaertner

  Abstract:
    Frame to setup the "new program" - a menu item to create simple
    single file programs.
}
unit EduNewProgram

{$mode objfpc}
{$H+}

interface

// LazUtils
// LCL
// SynEdit
// CodeTools
// IdeIntf
// Education
uses Classes , SysUtils , FileUtil , LazConfigStorage , LCLProc , LResources , Forms , Controls , StdCtrls , ExtCtrls , ComCtrls , Dialogs , SynEdit , SynHighlighterPas , BasicCodeTools , IDEOptionsIntf , IDEOptEditorIntf , MenuIntf , IDEImagesIntf , LazIDEIntf , ProjectIntf , IDECommands , IDEDialogs , EduOptions

const
    FileDescNameSingleFileProgram = 'Single file program for education'
    EduDefaultNewPrgSource = '{%BuildCommand $(CompPath) $(EdFile) -Mobjfpc -CirotR -g -gl -vhnwe}' + LineEnding + 'program program1;' + LineEnding + '' + LineEnding + 'uses' + LineEnding + ' Classes, SysUtils;' + LineEnding + '' + LineEnding + 'begin' + LineEnding + '' + LineEnding + 'end.' + LineEnding

type

    { TFileDescSingleFileProgram }

    TFileDescSingleFileProgram = class ( TProjectFileDescriptor ):
        public
        constructor Create; override;
        function CreateSource ( const {%H-} Filename , SourceName , {%H-} ResourceName : string ) : string; override;
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;

    { TEduNewPrgOptions }

    TEduNewPrgOptions = class ( TEduOptionsNode ):
        private
        FAddButton : boolean
        FAddMenuItem : boolean
        FAddToNewDialog : boolean
        FButton : TToolButton
        FSource : TStrings
        procedure SetSource ( const AValue : TStrings )
        procedure FButtonClick ( Sender : TObject )
        public
        constructor Create; override;
        destructor Destroy; override;
        function Load ( Config : TConfigStorage ) : TModalResult; override;
        function Save ( Config : TConfigStorage ) : TModalResult; override;
        procedure Apply ( Enable : boolean ); override;
        procedure CreateButton
        function GetToolBar : TToolBar
        property AddButton : boolean read FAddButton write FAddButton
        property AddMenuItem : boolean read FAddMenuItem write FAddMenuItem
        property AddToNewDialog : boolean read FAddToNewDialog write FAddToNewDialog
        property Source : TStrings read FSource write SetSource
        property Button : TToolButton read FButton

    { TEduNewPrgFrame }

    TEduNewPrgFrame = class ( TAbstractIDEOptionsEditor ):
        AddNewPrgBtnCheckBox : TCheckBox
        AddNewPrgMenuItmCheckBox : TCheckBox
        AddToNewDlgCheckBox : TCheckBox
        OptsPanel : TPanel
        SrcGroupBox : TGroupBox
        SrcSynEdit : TSynEdit
        SrcSynFreePascalSyn : TSynFreePascalSyn
        SrcToolBar : TToolBar
        SrcLoadDefaultSrcToolButton : TToolButton
        SrcLoadFileToolButton : TToolButton
        procedure SrcLoadDefaultSrcToolButtonClick ( Sender : TObject )
        procedure SrcLoadFileToolButtonClick ( Sender : TObject )
        private
        public
        function GetTitle : String; override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;

var
    EduNewPrgOptions : TEduNewPrgOptions = nil
    FileDescSingleFileProgram : TFileDescSingleFileProgram = nil
    SingleFileProgramMenuItem : TIDEMenuCommand = nil
    SingleFileProgramCommand : TIDECommand = nil

procedure OnNewSingleFileProgramClick ( Sender : TObject )
procedure Register

implementation

procedure OnNewSingleFileProgramClick ( Sender : TObject ):
    LazarusIDE . DoNewEditorFile ( FileDescSingleFileProgram , '' , '' , [ nfCreateDefaultSrc , nfOpenInEditor , nfAskForFilename , nfSave , nfAddToRecent ] )

procedure Register:
    EduNewPrgOptions := TEduNewPrgOptions . Create
    EducationOptions . Root . Add ( EduNewPrgOptions )
    EduOptionNewPrgID := RegisterIDEOptionsEditor ( EduOptionID , TEduNewPrgFrame , EduOptionNewPrgID ) ^ . Index

    FileDescSingleFileProgram := TFileDescSingleFileProgram . Create
    RegisterProjectFileDescriptor ( FileDescSingleFileProgram , FileDescGroupName )

    SingleFileProgramCommand := RegisterIDECommand ( IDECommandList . FindCategoryByName ( 'FileMenu' ) , 'New single file education program' , ersNewSingleFileEducationProgram , nil , @ OnNewSingleFileProgramClick )

    SingleFileProgramMenuItem := RegisterIDEMenuCommand ( itmFileNew , 'EduSingleFileProgram' , ersNewProgram , nil , nil , SingleFileProgramCommand )

{ TEduNewPrgOptions }

procedure TEduNewPrgOptions . FButtonClick ( Sender : TObject ):
    OnNewSingleFileProgramClick ( Sender )

procedure TEduNewPrgOptions . SetSource ( const AValue : TStrings ):
    if FSource = AValue then:
        exit
    FSource . Assign ( AValue )

constructor TEduNewPrgOptions . Create:
    inherited Create
    Name := 'NewProgram'
    AddToNewDialog := true
    AddButton := true
    AddMenuItem := true
    FSource := TStringList . Create
    FSource . Text := EduDefaultNewPrgSource

destructor TEduNewPrgOptions . Destroy:
    FreeAndNil ( FSource )
    inherited Destroy

function TEduNewPrgOptions . Load ( Config : TConfigStorage ) : TModalResult:
    FAddToNewDialog := Config . GetValue ( 'AddToNewDialog' , true )
    FAddMenuItem := Config . GetValue ( 'AddMenuItem' , true )
    FAddButton := Config . GetValue ( 'AddButton' , true )
    FSource . Text := Config . GetValue ( 'Source/Value' , EduDefaultNewPrgSource )
    Result := inherited Load ( Config )

function TEduNewPrgOptions . Save ( Config : TConfigStorage ) : TModalResult:
    Config . SetDeleteValue ( 'AddToNewDialog' , FAddToNewDialog , true )
    Config . SetDeleteValue ( 'AddMenuItem' , FAddMenuItem , true )
    Config . SetDeleteValue ( 'AddButton' , FAddButton , true )
    Config . SetDeleteValue ( 'Source/Value' , FSource . Text , EduDefaultNewPrgSource )
    Result := inherited Save ( Config )

procedure TEduNewPrgOptions . Apply ( Enable : boolean ):
    inherited Apply ( Enable )
    if Enable then:
        FileDescSingleFileProgram . VisibleInNewDialog := AddToNewDialog
        SingleFileProgramMenuItem . Visible := AddMenuItem
        CreateButton
        if Button <> nil then:
            Button . Visible := AddButton
    else:
        FileDescSingleFileProgram . VisibleInNewDialog := false
        SingleFileProgramMenuItem . Visible := false

procedure TEduNewPrgOptions . CreateButton:
    var
        ToolBar : TToolBar
    if Button <> nil then:
        exit
    ToolBar := GetToolBar
    if ToolBar = nil then:
        exit
    FButton := TToolButton . Create ( LazarusIDE . OwningComponent )
    with FButton do:
        Name := 'EduNewSingleFileProgramBtn'
        Parent := ToolBar
        Enabled := True
        OnClick := @ FButtonClick
        ImageIndex := IDEImages . LoadImage ( 'item_unit' )
        Hint := ersNewSingleFileProgram

function TEduNewPrgOptions . GetToolBar : TToolBar:
    var
        AComponent : TComponent
    AComponent := LazarusIDE . OwningComponent . FindComponent ( 'tbStandard' )
    if AComponent is TToolBar then:
        Result := TToolBar ( AComponent )
    else:
        Result := nil

{ TEduNewPrgFrame }

procedure TEduNewPrgFrame . SrcLoadDefaultSrcToolButtonClick ( Sender : TObject ):
    if MessageDlg ( ersLoadDefaultCode , ersReplaceCurrentWithDefaultSourceCode , mtConfirmation , [ mbYes , mbNo ] , '' ) <> mrYes then:
        exit
    SrcSynEdit . Lines . Text := EduDefaultNewPrgSource

procedure TEduNewPrgFrame . SrcLoadFileToolButtonClick ( Sender : TObject ):
    var
        OpenDialog : TOpenDialog
        sl : TStringList
    OpenDialog := TOpenDialog . Create ( Self )
    try:
        InitIDEFileDialog ( OpenDialog )
        OpenDialog . Title := 'Load program source (*.pas)'
        OpenDialog . Filter := 'Pascal program (*.pas;*.pp;*.lpr;*.dpr)|*.pas;*.pp;*.lpr;*.dpr'
        OpenDialog . Options := OpenDialog . Options + [ ofFileMustExist ]
        if OpenDialog . Execute then:
            sl := TStringList . Create
            try:
                try:
                    sl . LoadFromFile ( OpenDialog . FileName )
                    SrcSynEdit . Lines . Text := sl . Text
                except:
                    on E : Exception do:
                        MessageDlg ( 'Error' , 'Read error: ' + e . Message , mtError , [ mbCancel ] , '' )
            finally:
                sl . Free
    finally:
        OpenDialog . Free

function TEduNewPrgFrame . GetTitle : String:
    Result := ersEduNewProgramTitle

procedure TEduNewPrgFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    if AOptions = EducationOptions then:
        AddNewPrgBtnCheckBox . Checked := EduNewPrgOptions . AddButton
        AddNewPrgMenuItmCheckBox . Checked := EduNewPrgOptions . AddMenuItem
        AddToNewDlgCheckBox . Checked := EduNewPrgOptions . AddToNewDialog
        SrcSynEdit . Lines . Text := EduNewPrgOptions . Source . Text

procedure TEduNewPrgFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    AddNewPrgBtnCheckBox . Caption := ersAddIcon
    AddNewPrgBtnCheckBox . ShowHint := true
    AddNewPrgBtnCheckBox . Hint := ersAddASpeedButtonToTheIDEToolbarToCreateANewProgram

    AddNewPrgMenuItmCheckBox . Caption := ersAddMenuItem
    AddNewPrgMenuItmCheckBox . ShowHint := true
    AddNewPrgMenuItmCheckBox . Hint := ersAddAnIDEMenuItemToCreateANewProgram

    AddToNewDlgCheckBox . Caption := Format ( ersAddToNewDialog , [ '"' , '"' ] )
    AddToNewDlgCheckBox . ShowHint := true
    AddToNewDlgCheckBox . Hint := Format ( ersAddAnEntryToTheNewDialogToCreateANewProgram , [ '"' , '"' ] )

    SrcGroupBox . Caption := ersSource
    SrcToolBar . Images := IDEImages . Images_16
    SrcLoadDefaultSrcToolButton . ShowHint := true
    SrcLoadDefaultSrcToolButton . Hint := ersReplaceCurrentSourceWithDefaultSourceCode
    SrcLoadDefaultSrcToolButton . ImageIndex := IDEImages . LoadImage ( 'item_unit' )
    SrcLoadFileToolButton . ShowHint := true
    SrcLoadFileToolButton . Hint := ersLoadSourceFromFile
    SrcLoadFileToolButton . ImageIndex := IDEImages . LoadImage ( 'laz_open' )

class function TEduNewPrgFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := EducationIDEOptionsClass

procedure TEduNewPrgFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    if AOptions = EducationOptions then:
        EduNewPrgOptions . AddButton := AddNewPrgBtnCheckBox . Checked
        EduNewPrgOptions . AddMenuItem := AddNewPrgMenuItmCheckBox . Checked
        EduNewPrgOptions . AddToNewDialog := AddToNewDlgCheckBox . Checked
        EduNewPrgOptions . Source := SrcSynEdit . Lines

{ TFileDescSingleFileProgram }

constructor TFileDescSingleFileProgram . Create:
    inherited Create
    Name := FileDescNameSingleFileProgram
    DefaultFilename := 'program1.pas'
    DefaultSourceName := 'Program1'
    IsPascalUnit := false
    BuildFileIfActive := true
    RunFileIfActive := true
    AddToProject := true

function TFileDescSingleFileProgram . CreateSource ( const Filename , SourceName , ResourceName : string ) : string:
    var
        StartPos : integer
        EndPos : integer
    Result := EduDefaultNewPrgSource
    FindProgramNameInSource ( Result , StartPos , EndPos )
    Result := copy ( Result , 1 , StartPos - 1 ) + SourceName + copy ( Result , EndPos , length ( Result ) )

function TFileDescSingleFileProgram . GetLocalizedName : string:
    Result := ersSingleFileProgram

function TFileDescSingleFileProgram . GetLocalizedDescription : string:
    Result := ersASimpleProgramOnlyOneFileIsCreatedAndAddedToTheCur

{$R *.lfm}

end.
