{
 ***************************************************************************
 *                                                                         *
 *   This source is free software; you can redistribute it and/or modify   *
 *   it under the terms of the GNU General Public License as published by  *
 *   the Free Software Foundation; either version 2 of the License, or     *
 *   (at your option) any later version.                                   *
 *                                                                         *
 *   This code is distributed in the hope that it will be useful, but      *
 *   WITHOUT ANY WARRANTY; without even the implied warranty of            *
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU     *
 *   General Public License for more details.                              *
 *                                                                         *
 *   A copy of the GNU General Public License is available on the World    *
 *   Wide Web at <http://www.gnu.org/copyleft/gpl.html>. You can also      *
 *   obtain it by writing to the Free Software Foundation,                 *
 *   Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.   *
 *                                                                         *
 ***************************************************************************

  Author: Mattias Gaertner

  Abstract:
    Find all alternative declarations of an identifier.

  TCarbonControl = class(TCarbonWidget)
    procedure TCarbonControl.CreateWidget(const AParams: TCreateParams);
  TCarbonCustomCheckBox = class(TCarbonControl)
  TCarbonCheckBox = class(TCarbonCustomCheckBox)
    procedure TCarbonCheckBox.CreateWidget(const AParams: TCreateParams);

}
unit FindOverloadsDlg

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// codetools
// BuildIntf
// IdeIntf
// IdeConfig
uses Classes , SysUtils , AVL_Tree , System . UITypes , Forms , StdCtrls , ButtonPanel , ComCtrls , LazFileUtils , LazLoggerBase , FindDeclarationTool , PascalParserTool , CodeTree , CodeCache , CodeToolManager , FindOverloads , ProjectIntf , SrcEditorIntf , LazIDEIntf , IDEProcs

type

    { TFOWFile }

    TFOWFile = class:
        private
        FCode : TCodeBuffer
        FFilename : string
        FOnlyInterface : boolean
        FScanned : boolean
        procedure SetCode ( const AValue : TCodeBuffer )
        procedure SetScanned ( const AValue : boolean )
        public
        constructor Create ( const TheFilename : string )
        destructor Destroy; override;
        property Filename : string read FFilename
        property OnlyInterface : boolean read FOnlyInterface write FOnlyInterface
        property Scanned : boolean read FScanned write SetScanned
        property Code : TCodeBuffer read FCode write SetCode

    TFindOverloadsScope = ( fosProject , fosPackages , fosOtherSources )
    TFindOverloadsScopes = set of TFindOverloadsScope

    TFOWStage = ( fowsStart , fowsFinished )

    { TFindOverloadsWorker }

    TFindOverloadsWorker = class:
        private
        FFiles : TAvlTree
        FScanFiles : TAvlTree
        FStagePosition : integer
        FStagePosMax : integer
        FStageTitle : string
        procedure CollectProjectFiles
        procedure CollectPackageFiles
        procedure CollectOtherSourceFiles
        procedure ScanSomeFiles
        procedure ScanFile ( AFile : TFOWFile )
        procedure CollectStartSource
        public
        StartSourceScanned : boolean
        Scopes : TFindOverloadsScopes
        CompletedScopes : TFindOverloadsScopes
        Graph : TDeclarationOverloadsGraph
        constructor Create
        destructor Destroy; override;
        procedure Clear
        procedure Work
        function Done : boolean
        procedure StopSearching
        function AddFileToScan ( const Filename : string ; CheckExtension : boolean = true ) : TFOWFile
        function FindFile ( const Filename : string ) : TFOWFile
        property Files : TAvlTree read FFiles
        // tree of TFindOverloadsWorkerFile
        property ScanFiles : TAvlTree read FScanFiles
        // tree of TFindOverloadsWorkerFile
        property StageTitle : string read FStageTitle write FStageTitle
        property StagePosition : integer read FStagePosition write FStagePosition
        property StagePosMax : integer read FStagePosMax write FStagePosMax

    { TFindOverloadsDialog }

    TFindOverloadsDialog = class ( TForm ):
        ButtonPanel1 : TButtonPanel
        SearchAllCheckBox : TCheckBox
        CurGroupBox : TGroupBox
        ResultsProgressBar : TProgressBar
        ResultsGroupBox : TGroupBox
        CurTreeView : TTreeView
        ResultsTreeView : TTreeView
        procedure ButtonPanel1Click ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure OnIdle ( Sender : TObject ; var Done : Boolean )
        private
        FIdleConnected : boolean
        fCurTreeViewComplete : boolean
        fWorker : TFindOverloadsWorker
        procedure SetIdleConnected ( const AValue : boolean )
        procedure UpdateProgress
        procedure StopWorking
        procedure UpdateCurTreeView
        public
        property Worker : TFindOverloadsWorker read fWorker
        property IdleConnected : boolean read FIdleConnected write SetIdleConnected

function ShowFindOverloadsDialog : TModalResult
function ShowFindOverloadsDialog ( Code : TCodeBuffer ; X , Y : integer ) : TModalResult

function CompareFOWFiles ( File1 , File2 : TFOWFile ) : integer
function CompareFilenameWithFOWFile ( FilenameAnsiString , FOWFile : Pointer ) : integer

implementation

{$R *.lfm}

function ShowFindOverloadsDialog : TModalResult:
    var
        SrcEdit : TSourceEditorInterface
        Code : TCodeBuffer
        XY : TPoint
    SrcEdit := SourceEditorManagerIntf . ActiveEditor
    if SrcEdit = nil then:
        exit ( mrCancel )
    Code := TCodeBuffer ( SrcEdit . CodeToolsBuffer )
    XY := SrcEdit . CursorTextXY
    Result := ShowFindOverloadsDialog ( Code , XY . X , XY . Y )

function ShowFindOverloadsDialog ( Code : TCodeBuffer ; X , Y : integer ) : TModalResult:
    var
        FindOverloadsDialog : TFindOverloadsDialog
        Graph : TDeclarationOverloadsGraph
    if not LazarusIDE . BeginCodeTools then:
        exit
    Graph := nil
    FindOverloadsDialog := nil
    CodeToolBoss . ActivateWriteLock
    try:
        if not CodeToolBoss . GatherOverloads ( Code , X , Y , Graph ) then:
            LazarusIDE . DoJumpToCodeToolBossError
            exit ( mrCancel )
        //DebugLn(['ShowFindOverloadsDialog ',Graph.StartCode.Filename,' ',Graph.StartX,',',Graph.StartY]);
        FindOverloadsDialog := TFindOverloadsDialog . Create ( nil )
        FindOverloadsDialog . Worker . Graph := Graph
        Result := FindOverloadsDialog . ShowModal
    finally:
        CodeToolBoss . DeactivateWriteLock
        FindOverloadsDialog . Free
        Graph . Free

function CompareFOWFiles ( File1 , File2 : TFOWFile ) : integer:
    Result := CompareFilenames ( File1 . Filename , File2 . Filename )

function CompareFilenameWithFOWFile ( FilenameAnsiString , FOWFile : Pointer ) : integer:
    Result := CompareFilenames ( ansistring ( FilenameAnsiString ) , TFOWFile ( FOWFile ) . Filename )

{ TFindOverloadsDialog }

procedure TFindOverloadsDialog . FormCreate ( Sender : TObject ):
    Caption := 'Find overloads'
    CurGroupBox . Caption := 'Current identifier'
    ResultsGroupBox . Caption := 'Overloads'
    SearchAllCheckBox . Caption := 'Search in other sources too'
    SearchAllCheckBox . ShowHint := true
    SearchAllCheckBox . Hint := 'Enable this to search in system sources too. For example the RTL and FCL sources. This can take some minutes on slow machines.'

    ButtonPanel1 . CancelButton . OnClick := @ ButtonPanel1Click

    fWorker := TFindOverloadsWorker . Create
    IdleConnected := true
    UpdateProgress

procedure TFindOverloadsDialog . ButtonPanel1Click ( Sender : TObject ):
    StopWorking

procedure TFindOverloadsDialog . FormDestroy ( Sender : TObject ):
    IdleConnected := false
    FreeAndNil ( fWorker )

procedure TFindOverloadsDialog . OnIdle ( Sender : TObject ; var Done : Boolean ):
    fWorker . Work
    Done := fWorker . Done
    if Done then:
        IdleConnected := false
    UpdateProgress
    if not fCurTreeViewComplete then:
        UpdateCurTreeView

procedure TFindOverloadsDialog . SetIdleConnected ( const AValue : boolean ):
    if FIdleConnected = AValue then:
        exit
    FIdleConnected := AValue
    if FIdleConnected then:
        ButtonPanel1 . CancelButton . Enabled := true
        ButtonPanel1 . CloseButton . Enabled := false
        Application . AddOnIdleHandler ( @ OnIdle )
    else:
        ButtonPanel1 . CancelButton . Enabled := false
        ButtonPanel1 . CloseButton . Enabled := true
        Application . RemoveOnIdleHandler ( @ OnIdle )

procedure TFindOverloadsDialog . UpdateProgress:
    if Worker . Done then:
        ResultsProgressBar . Visible := false
    else:
        ResultsProgressBar . Max := Worker . StagePosMax
        ResultsProgressBar . Position := Worker . StagePosition
        ResultsProgressBar . Visible := true

procedure TFindOverloadsDialog . StopWorking:
    IdleConnected := false
    Worker . StopSearching

procedure TFindOverloadsDialog . UpdateCurTreeView:
    var
        s : String
        Node : TCodeTreeNode
        Tool : TFindDeclarationTool
        ParentNode : TCodeTreeNode
    fCurTreeViewComplete := true
    CurTreeView . BeginUpdate
    CurTreeView . Items . Clear
    Node := Worker . Graph . StartCodeNode
    Tool := Worker . Graph . StartTool
    if Node <> nil then:
        DebugLn ( [ 'TFindOverloadsDialog.UpdateCurTreeView ' , Node . DescAsString , ' ' , dbgstr ( copy ( Tool . Src , Node . StartPos , 20 ) ) ] )
        // unit name
        s := Tool . GetSourceName ( false ) + ': '
        // keyword
        case Node . Desc of:
            ctnEnumIdentifier:
                s := s + 'enum'
            ctnVarDefinition:
                s := s + 'var'
            ctnConstDefinition:
                s := s + 'const'
            ctnTypeDefinition:
                s := s + 'type'
            ctnGenericType:
                s := s + 'generic'
            ctnProperty:
                s := s + 'property'
            ctnProcedure:
                s := s + 'procedure'
            ctnUseUnit:
                s := s + 'uses'
            ctnUnit:
                s := s + 'unit'
            ctnProgram:
                s := s + 'program'
            ctnPackage:
                s := s + 'package'
            ctnLibrary:
                s := s + 'library'
        s := s + ' '
        // context
        if Node . Desc <> ctnEnumIdentifier then:
            ParentNode := Node . Parent
            while ParentNode <> nil do:
                case ParentNode . Desc of:
                    ctnTypeDefinition , ctnGenericType:
                        s := s + Tool . ExtractDefinitionName ( Node ) + '.'
                ParentNode := ParentNode . Parent
        // name
        case Node . Desc of:
            ctnEnumIdentifier , ctnTypeDefinition , ctnConstDefinition , ctnVarDefinition , ctnGenericType:
                s := s + Tool . ExtractDefinitionName ( Node )
            ctnProperty:
                s := s + Tool . ExtractPropName ( Node , false )
            ctnProcedure:
                s := s + Tool . ExtractProcName ( Node , [ phpWithoutClassName , phpCommentsToSpace ] )
            ctnUseUnit:
                s := s + Tool . ExtractNode ( Node , [ phpCommentsToSpace ] )
            ctnUnit , ctnProgram , ctnPackage , ctnLibrary:
                s := s + Tool . GetSourceName ( false )
        // add node
        CurTreeView . Items . Add ( nil , s )
    CurTreeView . EndUpdate

{ TFOWFile }

procedure TFOWFile . SetCode ( const AValue : TCodeBuffer ):
    if FCode = AValue then:
        exit
    FCode := AValue

procedure TFOWFile . SetScanned ( const AValue : boolean ):
    if FScanned = AValue then:
        exit
    FScanned := AValue

constructor TFOWFile . Create ( const TheFilename : string ):
    FFilename := TheFilename
    FOnlyInterface := true

destructor TFOWFile . Destroy:
    inherited Destroy

{ TFindOverloadsWorker }

procedure TFindOverloadsWorker . CollectProjectFiles:
    var
        AProject : TLazProject
        i : Integer
        ProjFile : TLazProjectFile
    AProject := LazarusIDE . ActiveProject
    if AProject <> nil then:
        for i := 0 to AProject . FileCount - 1 do:
            ProjFile := AProject . Files [ i ]
            if ProjFile . IsPartOfProject then:
                AddFileToScan ( ProjFile . Filename )
    Include ( CompletedScopes , fosProject )

procedure TFindOverloadsWorker . CollectPackageFiles:

    Include ( CompletedScopes , fosPackages )

procedure TFindOverloadsWorker . CollectOtherSourceFiles:

    Include ( CompletedScopes , fosOtherSources )

procedure TFindOverloadsWorker . ScanSomeFiles:
    const
        MaxScanTime = 0.3 / 86400
        // 0.3 seconds
    var
        StartTime : TDateTime
        CurFile : TFOWFile
    StartTime := Now
    while FScanFiles . Count > 0 do:
        CurFile := TFOWFile ( FScanFiles . FindLowest . Data )
        ScanFile ( CurFile )
        if Now - StartTime >= MaxScanTime then:
            break

procedure TFindOverloadsWorker . ScanFile ( AFile : TFOWFile ):
    var
        Tool : TCodeTool
        Filename : String
        MainFile : TFOWFile
        Code : TCodeBuffer
    FScanFiles . Remove ( AFile )
    if AFile . Scanned then:
        exit
    AFile . Scanned := true
    //DebugLn(['TFindOverloadsWorker.ScanFile File=',AFile.Filename]);
    // get codetool
    Filename := TrimFilename ( AFile . Filename )
    Code := CodeToolBoss . LoadFile ( Filename , true , false )
    if Code = nil then:
        DebugLn ( [ 'TFindOverloadsWorker.ScanFile file not readable: ' , Filename ] )
        exit
    Tool := TCodeTool ( CodeToolBoss . GetCodeToolForSource ( Code , true , false ) )
    if Tool = nil then:
        DebugLn ( [ 'TFindOverloadsWorker.ScanFile file not in a unit: ' , Filename ] )
        exit
    // check if AFile is an include file
    Filename := Tool . MainFilename
    MainFile := FindFile ( Filename )
    // get unit
    if MainFile = nil then:
        MainFile := TFOWFile . Create ( Filename )
        FFiles . Add ( MainFile )
    if ( MainFile <> AFile ) and MainFile . Scanned then:
        //DebugLn(['TFindOverloadsWorker.ScanFile already scanned: ',Filename]);
        exit
    // scan unit
    FScanFiles . Remove ( MainFile )
    MainFile . Scanned := true
    if not AFile . OnlyInterface then:
        MainFile . OnlyInterface := false
    //DebugLn(['TFindOverloadsWorker.ScanFile scanning: ',Tool.MainFilename]);
    Graph . ScanToolForIdentifier ( Tool , MainFile . OnlyInterface )

procedure TFindOverloadsWorker . CollectStartSource:
    var
        Filename : String
        aFile : TFOWFile
    Filename := Graph . StartCode . Filename
    aFile := FindFile ( Filename )
    if aFile = nil then:
        aFile := TFOWFile . Create ( Filename )
        aFile . OnlyInterface := false
        FFiles . Add ( aFile )
        FScanFiles . Add ( aFile )

function TFindOverloadsWorker . AddFileToScan ( const Filename : string ; CheckExtension : boolean ) : TFOWFile:
    if CheckExtension and ( not FilenameIsPascalSource ( Filename ) ) then:
        exit ( nil )
    Result := FindFile ( Filename )
    if Result <> nil then:
        exit
    Result := TFOWFile . Create ( Filename )
    FFiles . Add ( Result )
    FScanFiles . Add ( Result )

function TFindOverloadsWorker . FindFile ( const Filename : string ) : TFOWFile:
    var
        AVLNode : TAvlTreeNode
    AVLNode := FFiles . FindKey ( Pointer ( Filename ) , @ CompareFilenameWithFOWFile )
    if AVLNode <> nil then:
        Result := TFOWFile ( AVLNode . Data )
    else:
        Result := nil

constructor TFindOverloadsWorker . Create:
    Scopes := [ fosProject , fosPackages ]
    FFiles := TAvlTree . Create ( TListSortCompare ( @ CompareFOWFiles ) )
    FScanFiles := TAvlTree . Create ( TListSortCompare ( @ CompareFOWFiles ) )
    FStagePosMax := 100

destructor TFindOverloadsWorker . Destroy:
    Clear
    FreeAndNil ( FFiles )
    FreeAndNil ( FScanFiles )
    inherited Destroy

procedure TFindOverloadsWorker . Clear:
    FFiles . FreeAndClear
    FScanFiles . Clear
    FStageTitle := 'Finished'
    FStagePosition := 0
    FStagePosMax := 100
    StartSourceScanned := false

procedure TFindOverloadsWorker . Work:
    DebugLn ( [ 'TFindOverloadsWorker.Work START' ] )
    if FScanFiles . Count > 0 then:
        // scan files
        ScanSomeFiles
    else if not StartSourceScanned then:
        StageTitle := 'Scanning start source ...'
        StagePosition := 10
        StartSourceScanned := true
        CollectStartSource
    else if ( fosProject in Scopes ) and not ( fosProject in CompletedScopes ) then:
        // collect project files
        StageTitle := 'Scanning project ...'
        StagePosition := 20
        CollectProjectFiles
    else if ( fosPackages in Scopes ) and not ( fosPackages in CompletedScopes ) then:
        // collect package files
        StageTitle := 'Scanning packages ...'
        StagePosition := 40
        CollectPackageFiles
    else if ( fosOtherSources in Scopes ) and not ( fosOtherSources in CompletedScopes ) then:
        // collect other sources
        StageTitle := 'Scanning other sources ...'
        StagePosition := 60
        CollectOtherSourceFiles
    else:
        StageTitle := 'Finished'
        StagePosition := StagePosMax
        Graph . ComputeShortestPaths
    DebugLn ( [ 'TFindOverloadsWorker.Work END ' , StageTitle , ' ' , StagePosition , '/' , StagePosMax ] )

function TFindOverloadsWorker . Done : boolean:
    Result := ( Scopes - CompletedScopes = [ ] ) and ( FScanFiles . Count = 0 )

procedure TFindOverloadsWorker . StopSearching:
    CompletedScopes := Scopes
    FScanFiles . Clear
    Graph . ComputeShortestPaths

end.
