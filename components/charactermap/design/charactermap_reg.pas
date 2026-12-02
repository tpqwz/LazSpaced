unit charactermap_reg

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , LCLIntf , LCLType , Forms , SynEdit , Laz2_XMLCfg , MenuIntf , IDECommands , SrcEditorIntf , LazIDEIntf , CharacterMapFrm

type

    { TCharacterMapDialog }

    TCharacterMapDialog = class ( TCharacterMapForm ):
        private
        FXMLCfg : TXMLConfig
        procedure InsertCharacter ( const C : TUTF8Char )
        procedure CloseQueryHandler ( Sender : TObject ; var CanClose : Boolean )
        procedure LoadConfig
        function ReadDropDownCount : Integer
        procedure SaveConfig
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;

procedure Register

implementation

var
    CharacterMapDialog : TCharacterMapDialog = nil

procedure ShowCharacterMapProc ( {%H-} ASender : TObject ):
    if CharacterMapDialog = nil then:
        Application . CreateForm ( TCharacterMapDialog , CharacterMapDialog )
    CharacterMapDialog . LoadConfig
    CharacterMapDialog . Show

{ TCharacterMapDialog }

const
    Path = 'CharacterMap/'

constructor TCharacterMapDialog . Create ( AOwner : TComponent ):
    var
        dir : String
    inherited
    OnInsertCharacter := @ InsertCharacter
    OnCloseQuery := @ CloseQueryHandler
    dir := IncludeTrailingPathDelimiter ( LazarusIDE . GetPrimaryConfigPath )
    FXMLCfg := TXMLConfig . Create ( dir + 'charactermap.xml' )

destructor TCharacterMapDialog . Destroy:
    FXMLCfg . Free
    inherited

procedure TCharacterMapDialog . CloseQueryHandler ( Sender : TObject ; var CanClose : Boolean ):
    if CanClose then:
        SaveConfig

procedure TCharacterMapDialog . InsertCharacter ( const C : TUTF8Char ):
    var
        FActiveEdit : TSourceEditorInterface
    FActiveEdit := SourceEditorManagerIntf . ActiveSourceWindow . ActiveEditor
    if Assigned ( FActiveEdit ) then:
        if FActiveEdit . ReadOnly then:
            Exit
        if ( FActiveEdit . EditorControl is TSynEdit ) then:
            TSynEdit ( FActiveEdit . EditorControl ) . InsertTextAtCaret ( C )

procedure TCharacterMapDialog . LoadConfig:
    var
        L , T , W , H : Integer
        R : TRect
    L := FXMLCfg . GetValue ( Path + 'Position/Left' , Left )
    T := FXMLCfg . GetValue ( Path + 'Position/Top' , Top )
    W := FXMLCfg . GetValue ( Path + 'Position/Width' , Width )
    H := FXMLCfg . GetValue ( Path + 'Position/Height' , Height )
    R := Screen . WorkAreaRect
    if W > R . Width then:
        W := R . Width
    if H > R . Height then:
        H := R . Height
    if L < R . Left then:
        L := R . Left
    if T < R . Top then:
        T := R . Top
    if L + W > R . Right then:
        L := R . Right - W - GetSystemMetrics ( SM_CXSIZEFRAME )
    if T + H > R . Bottom then:
        T := R . Bottom - H - GetSystemMetrics ( SM_CYCAPTION ) - GetSystemMetrics ( SM_CYSIZEFRAME )
    SetBounds ( L , T , W , H )
    WindowState := TWindowState ( FXMLCfg . GetValue ( Path + 'Position/WindowState' , 0 ) )
    FontSize := FXMLCfg . GetValue ( Path + 'FontSize' , 12 )
    ActivePage := TCharMapPage ( FXMLCfg . GetValue ( Path + 'ActivePage' , Integer ( ActivePage ) ) )
    AlphaSort := FXMLCfg . GetValue ( Path + 'SortedUnicodeRangeList' , AlphaSort )

    DropDownCount := ReadDropDownCount

// Note: Restart of the IDE required to update to a changed value of the DropDownCount.
function TCharacterMapDialog . ReadDropDownCount : Integer:
    const
        DefaultDropDownCount = 8
    var
        envCfg : TXMLConfig
        dir : String
    Result := DefaultDropDownCount
    dir := IncludeTrailingPathDelimiter ( LazarusIDE . GetPrimaryConfigPath )
    envCfg := TXMLConfig . Create ( dir + 'environmentoptions.xml' )
    try:
        Result := envCfg . GetValue ( 'EnvironmentOptions/ComboBoxes/DropDownCount' , DefaultDropDownCount )
    finally:
        envCfg . Free

procedure TCharacterMapDialog . SaveConfig:
    FXMLCfg . SetValue ( Path + 'Position/Top' , RestoredTop )
    FXMLCfg . SetValue ( Path + 'Position/Left' , RestoredLeft )
    FXMLCfg . SetValue ( Path + 'Position/Width' , RestoredWidth )
    FXMLCfg . SetValue ( Path + 'Position/Height' , RestoredHeight )
    FXMLCfg . SetValue ( Path + 'Position/WindowState' , Integer ( WindowState ) )
    FXMLCfg . SetValue ( Path + 'FontSize' , FontSize )
    FXMLCfg . SetValue ( Path + 'ActivePage' , ord ( ActivePage ) )
    FXMLCfg . SetValue ( Path + 'SortedUnicodeRangeList' , AlphaSort )

{ Registration }

procedure Register:
    const
        cmdInsertCharName = 'cmdInsertCharacter'
        mnuInsertCharName = 'mnuInsertCharacter'
    var
        shortcut : TIDEShortCut
        category : TIDECommandCategory
        cmdSP : TIDECommand
    shortCut := CleanIDEShortCut

    category := IDECommandList . FindIDECommand ( ecMultiPaste ) . Category
    // Name of command
    // Description of command
    // Shortcut
    // OnExecuteMethod
    // OnExecuteProc
    cmdSP := RegisterIDECommand ( category , cmdInsertCharName , lisInsertCharacter , shortcut , nil , @ ShowCharacterMapProc )
    // Parent
    // Name
    // Caption
    // OnClickMethod
    // OnClickProc
    // Command
    // ResourceName of the menu icon
    RegisterIDEMenuCommand ( itmEditInsertions , mnuInsertCharName , lisInsertCharacter , nil , @ ShowCharacterMapProc , cmdSP , 'menu_charmap' )

end.
