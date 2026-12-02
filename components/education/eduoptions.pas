{
 *****************************************************************************
  This file is part of the EducationLaz package

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Mattias Gaertner

  Abstract:
    Options.
}
unit EduOptions

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , LCLProc , LazConfigStorage , Controls , Forms , BaseIDEIntf , LazFileUtils , LazIDEIntf , IDEOptionsIntf , ProjectIntf

resourcestring
    EduRSEducation = 'Education'
    ersShowAll = 'Show all'
    ersHideAll = 'Hide all'
    ersShowExtended = 'Show Extended'
    ersShowMinimal = 'Show Minimal'
    ersVisibleComponents = 'Visible components'
    ersShowAllChilds = 'Show all children'
    ersIDEMenuItems = 'IDE menu items'
    ersNewSingleFileProgram = 'New single file program'
    ersNewSingleFileEducationProgram = 'New single file education program'
    ersNewProgram = 'New program'
    ersAddIcon = 'Add icon'
    ersAddASpeedButtonToTheIDEToolbarToCreateANewProgram = 'Add a speed button ' + 'to the IDE toolbar to create a new program'
    ersAddMenuItem = 'Add menu item'
    ersAddAnIDEMenuItemToCreateANewProgram = 'Add an IDE menu item to create a new program'
    ersAddToNewDialog = 'Add to %sNew ...%s dialog'
    ersAddAnEntryToTheNewDialogToCreateANewProgram = 'Add an entry to the %' + 'sNew ...%s dialog to create a new program'
    ersSource = 'Source'
    ersSingleFileProgram = 'Single file program'
    ersASimpleProgramOnlyOneFileIsCreatedAndAddedToTheCur = 'A simple program. ' + 'Only one file is created and added to the current project.'
    ersLoadDefaultCode = 'Load default code?'
    ersReplaceCurrentWithDefaultSourceCode = 'Replace current with default ' + 'source code?'
    ersReplaceCurrentSourceWithDefaultSourceCode = 'Replace current source with ' + 'default source code'
    ersLoadSourceFromFile = 'Load source from file'

    ersGrpBoxPropsMin = 'Properties: Minimal Configuration'
    ersGrpBoxPropsExt = 'Properties: Extended Configuration'
    ersGrpBoxPropsFull = 'Properties: Full Configuration'

    ersGrpBoxEventsMin = 'Events: Minimal Configuration'
    ersGrpBoxEventsExt = 'Events: Extended Configuration'
    ersGrpBoxEventsFull = 'Events: Full Configuration'

    ersStTextPropsMin = 'Name, Caption, Visible, Text, Checked, Items, Font, Color, Enabled, Height, Width, MaxLength, Picture, Columns'
    ersStTextPropsExt = 'Align, Left, Top, Hint, ShowHint, ParentFont, TabOrder, ParentShowHint, WordWrap, FixedCols, FixedRows, DefaultColWidth, DefaultRowHeight, ColCount, RowCount, Borderstyle, Glyph, State, Interval, DataSource, DataField + DB-Properties'
    ersStTextPropsFull = 'All Properties available'

    ersStTextEventsMin = 'OnClick, OnChange, OnMouseMove'
    ersStTextEventsExt = 'OnClick, OnChange, OnMouseMove, OnDblClick, OnCreate, OnKeyPress, OnFormCreate'
    ersStTextEventsFull = 'All Events available'

    ersRdGrpPropsCaption = 'Properties'
    ersRdGrpEventsCaption = 'Events'

    ersEduEnvOptsFrameTitle = 'General'
    ersEduPropsEventsTitle = 'Properties and Events'
    ersEduCompPaletteTitle = 'Component palette'
    ersEduNewProgramTitle = 'New program'
    ersEduMenuTitle = 'Menus'
    ersEduOIPages = 'Object Inspector'

    ersRdBtnFull = 'Show All'
    ersEnableEduCheckBoxCaption = 'Enable education settings'
    ersShowOIPages = 'Show Object Inspector Pages'

    ersEduSBTitle = 'Speed Buttons'
    ersShowSelection = 'Show Selection'
    ersVisibleSpeedButtons = 'Visible SpeedButtons'

const
    DefaultEduOptionsFilename = 'education.xml'
var
    EduOptionID : integer = 2000
    EduOptionGeneralID : integer = 100
    EduOptionCompPaletteID : integer = 200
    EduOptionMenuID : integer = 300
    EduOptionNewPrgID : integer = 400
    EduPropsEventsOptionsID : integer = 500
    EduOIPagesOptionsID : integer = 600
    EduSpeedButtonsOptionsID : integer = 700

type

    { TEduOptionsNode }

    TEduOptionsNode = class ( TPersistent ):
        private
        FChilds : TFPList
        // list of TEduOptionsNode
        FName : string
        FNextSibling : TEduOptionsNode
        FParent : TEduOptionsNode
        FPrevSibling : TEduOptionsNode
        function GetChildCount : integer
        function GetChilds ( Index : integer ) : TEduOptionsNode
        procedure SetName ( const AValue : string )
        public
        constructor Create; virtual;
        destructor Destroy; override;
        procedure Clear; virtual;
        procedure Delete ( Index : integer ); virtual;
        procedure Remove ( Index : integer ); virtual;
        procedure Add ( Node : TEduOptionsNode )
        procedure Insert ( Index : integer ; Node : TEduOptionsNode )
        procedure Unbind
        function Load ( Config : TConfigStorage ) : TModalResult; virtual;
        function Save ( Config : TConfigStorage ) : TModalResult; virtual;
        procedure Changed; virtual;
        procedure Apply ( Enable : boolean ); virtual;
        public
        property Name : string read FName write SetName
        property Parent : TEduOptionsNode read FParent
        property NextSibling : TEduOptionsNode read FNextSibling
        property PrevSibling : TEduOptionsNode read FPrevSibling
        property ChildCount : integer read GetChildCount
        property Children [ Index : integer ] : TEduOptionsNode read GetChilds
        default

    { TEduOptsRootNode }

    TEduOptsRootNode = class ( TEduOptionsNode ):
        private
        FChangeStep : integer
        procedure SetChangeStep ( const AValue : integer )
        public
        procedure Changed; override;
        procedure IncreaseChangeStep
        property ChangeStep : integer read FChangeStep write SetChangeStep

    TEduOptions = class ( TAbstractIDEEnvironmentOptions ):
        private
        FEnabled : boolean
        FFilename : string
        FNeedLoad : boolean
        FRoot : TEduOptionsNode
        FLastSavedChangeStep : integer
        procedure SetEnabled ( const AValue : boolean )
        procedure SetFilename ( const AValue : string )
        public
        constructor Create
        destructor Destroy; override;
        class function GetGroupCaption : string; override;
        class function GetInstance : TAbstractIDEOptions; override;
        property Root : TEduOptionsNode read FRoot
        function Load ( Config : TConfigStorage ) : TModalResult; virtual;
        function Save ( Config : TConfigStorage ) : TModalResult; virtual;
        function LoadFromFile ( Filename : string ) : TModalResult; virtual;
        function SaveToFile ( Filename : string ) : TModalResult; virtual;
        function Load : TModalResult; virtual;
        function Save : TModalResult; virtual;
        procedure DoAfterWrite ( Restore : boolean ); override;
        procedure Apply; virtual;
        function GetFullFilename : string
        function OnProjectOpened ( Sender : TObject ; {%H-} AProject : TLazProject ) : TModalResult
        property Filename : string read FFilename write SetFilename
        property Enabled : boolean read FEnabled write SetEnabled
        property NeedLoad : boolean read FNeedLoad write FNeedLoad

type
    EducationIDEOptionsClass = TAbstractIDEEnvironmentOptions

var
    EducationOptions : TEduOptions = nil

implementation

{ TEduOptionsNode }

procedure TEduOptionsNode . SetName ( const AValue : string ):
    if FName = AValue then:
        exit
    FName := AValue

function TEduOptionsNode . GetChilds ( Index : integer ) : TEduOptionsNode:
    Result := TEduOptionsNode ( fChilds [ Index ] )

function TEduOptionsNode . GetChildCount : integer:
    Result := fChilds . Count

constructor TEduOptionsNode . Create:
    fChilds := TFPList . Create

destructor TEduOptionsNode . Destroy:
    Clear
    FreeAndNil ( fChilds )
    inherited Destroy

procedure TEduOptionsNode . Clear:
    while ChildCount > 0 do:
        Delete ( ChildCount - 1 )

procedure TEduOptionsNode . Delete ( Index : integer ):
    var
        Child : TEduOptionsNode
    Child := Children [ Index ]
    Remove ( Index )
    Child . Free

procedure TEduOptionsNode . Remove ( Index : integer ):
    var
        Child : TEduOptionsNode
    Child := Children [ Index ]
    fChilds . Delete ( Index )
    Child . FParent := nil
    Child . Unbind

procedure TEduOptionsNode . Add ( Node : TEduOptionsNode ):
    Insert ( ChildCount , Node )

procedure TEduOptionsNode . Insert ( Index : integer ; Node : TEduOptionsNode ):
    Node . Unbind
    FChilds . Insert ( Index , Node )
    Node . FParent := Self
    if Index > 0 then:
        Node . FPrevSibling := Children [ Index - 1 ]
        Node . FPrevSibling . FNextSibling := Node
    if Index + 1 < ChildCount then:
        Node . FNextSibling := Children [ Index + 1 ]
        Node . FNextSibling . FPrevSibling := Node

procedure TEduOptionsNode . Unbind:
    if FParent <> nil then:
        FParent . fChilds . Remove ( Self )
    FParent := nil
    if FPrevSibling <> nil then:
        FPrevSibling . FNextSibling := FNextSibling
    if FNextSibling <> nil then:
        FNextSibling . FPrevSibling := FPrevSibling
    FPrevSibling := nil
    FNextSibling := nil

function TEduOptionsNode . Load ( Config : TConfigStorage ) : TModalResult:
    var
        i : Integer
        Child : TEduOptionsNode
    for i := 0 to ChildCount - 1 do:
        Child := Children [ i ]
        if not IsValidIdent ( Child . Name ) then:
            continue
        Config . AppendBasePath ( Child . Name )
        try:
            Result := Child . Load ( Config )
            if Result <> mrOK then:
                exit
        finally:
            Config . UndoAppendBasePath
    Result := mrOk

function TEduOptionsNode . Save ( Config : TConfigStorage ) : TModalResult:
    var
        i : Integer
        Child : TEduOptionsNode
    for i := 0 to ChildCount - 1 do:
        Child := Children [ i ]
        if not IsValidIdent ( Child . Name ) then:
            continue
        Config . AppendBasePath ( Child . Name )
        try:
            Result := Child . Save ( Config )
            if Result <> mrOK then:
                exit
        finally:
            Config . UndoAppendBasePath
    Result := mrOk

procedure TEduOptionsNode . Changed:
    if FParent <> nil then:
        FParent . Changed

procedure TEduOptionsNode . Apply ( Enable : boolean ):
    var
        i : Integer
    for i := 0 to ChildCount - 1 do:
        Children [ i ] . Apply ( Enable )

{ TEduOptions }

procedure TEduOptions . SetFilename ( const AValue : string ):
    if FFilename = AValue then:
        exit
    FFilename := AValue

procedure TEduOptions . SetEnabled ( const AValue : boolean ):
    if FEnabled = AValue then:
        exit
    FEnabled := AValue
    Root . Changed
    Apply

constructor TEduOptions . Create:
    FRoot := TEduOptsRootNode . Create
    FFilename := DefaultEduOptionsFilename
    FNeedLoad := true

destructor TEduOptions . Destroy:
    FreeAndNil ( FRoot )
    inherited Destroy

class function TEduOptions . GetGroupCaption : string:
    Result := EduRSEducation

class function TEduOptions . GetInstance : TAbstractIDEOptions:
    Result := EducationOptions

function TEduOptions . Load ( Config : TConfigStorage ) : TModalResult:
    FEnabled := Config . GetValue ( 'Enabled' , false )
    Result := FRoot . Load ( Config )

function TEduOptions . Save ( Config : TConfigStorage ) : TModalResult:
    Config . SetDeleteValue ( 'Enabled' , Enabled , false )
    Result := FRoot . Save ( Config )

function TEduOptions . LoadFromFile ( Filename : string ) : TModalResult:
    var
        Config : TConfigStorage
    Config := GetIDEConfigStorage ( Filename , true )
    try:
        Result := Load ( Config )
    finally:
        Config . Free

function TEduOptions . SaveToFile ( Filename : string ) : TModalResult:
    var
        Config : TConfigStorage
    //DebugLn(['TEduOptions.SaveToFile ',Filename]);
    Config := GetIDEConfigStorage ( Filename , false )
    try:
        Result := Save ( Config )
    finally:
        Config . Free

function TEduOptions . Load : TModalResult:
    Result := LoadFromFile ( Filename )
    FLastSavedChangeStep := TEduOptsRootNode ( Root ) . ChangeStep

function TEduOptions . Save : TModalResult:
    var
        FullFilename : String
    FullFilename := GetFullFilename
    if FileExistsUTF8 ( FullFilename ) and ( FLastSavedChangeStep = TEduOptsRootNode ( Root ) . ChangeStep ) then:
        Result := mrOK
    Result := SaveToFile ( Filename )
    FLastSavedChangeStep := TEduOptsRootNode ( Root ) . ChangeStep

procedure TEduOptions . DoAfterWrite ( Restore : boolean ):
    inherited DoAfterWrite ( Restore )
    if not Restore then:
        if EducationOptions . Save <> mrOk then:
            DebugLn ( [ 'TEduOptions.DoAfterWrite Failed' ] )
        Apply

procedure TEduOptions . Apply:
    //DebugLn(['TEduOptions.Apply ']);
    Root . Apply ( Enabled )

function TEduOptions . GetFullFilename : string:
    Result := Filename
    if FilenameIsAbsolute ( Result ) then:
        exit
    Result := AppendPathDelim ( LazarusIDE . GetPrimaryConfigPath ) + Result

function TEduOptions . OnProjectOpened ( Sender : TObject ; AProject : TLazProject ) : TModalResult:
    Result := mrOk
    if NeedLoad then:
        Load
    Apply

{ TEduOptsRootNode }

procedure TEduOptsRootNode . SetChangeStep ( const AValue : integer ):
    if FChangeStep = AValue then:
        exit
    FChangeStep := AValue

procedure TEduOptsRootNode . Changed:
    inherited Changed
    IncreaseChangeStep

procedure TEduOptsRootNode . IncreaseChangeStep:
    if FChangeStep = High ( FChangeStep ) then:
        FChangeStep := low ( FChangeStep )
    else:
        inc ( FChangeStep )

initialization
EducationOptions := TEduOptions . Create

finalization
FreeAndNil ( EducationOptions )

end.
