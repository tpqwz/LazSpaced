unit EditorToolBarOptions

{$mode objfpc}
{$H+}

interface

// LazUtils
// BuildIntf
// IdeConfig
uses Classes , SysUtils , Laz2_XMLCfg , LazConfigStorage , LazLoggerBase , BaseIDEIntf , ToolBarOptionsBase

type

    { TEditorToolBarOptions }

    TEditorToolBarOptions = class ( TIDEToolBarOptionsBase ):
        private
        FVisible : Boolean
        FPosition : string
        public
        const cDefaultVisible = true
        cDefaultPosition = 'Top'
        public
        constructor Create
        //destructor Destroy; override;
        procedure Clear
        function Equals ( Opts : TEditorToolBarOptions ) : boolean; overload;
        procedure Assign ( Source : TEditorToolBarOptions )
        procedure CreateDefaults
        procedure Load ( XMLConfig : TXMLConfig ; Path : String )
        procedure Save ( XMLConfig : TXMLConfig ; Path : String )
        published
        property Visible : Boolean read FVisible write FVisible
        property Position : string read FPosition write FPosition

implementation

const
    BasePath = 'EditorToolBarOptions/'
    cSettingsFile = 'editortoolbar.xml'

    { TEditorToolBarOptions }

constructor TEditorToolBarOptions . Create:
    inherited Create
    FVisible := cDefaultVisible
    FPosition := cDefaultPosition
    CreateDefaults

procedure TEditorToolBarOptions . Clear:
    inherited Clear
    FVisible := cDefaultVisible
    FPosition := cDefaultPosition

function TEditorToolBarOptions . Equals ( Opts : TEditorToolBarOptions ) : boolean:
    Result := inherited Equals ( Opts ) and ( FVisible = Opts . FVisible ) and ( FPosition = Opts . FPosition )

procedure TEditorToolBarOptions . Assign ( Source : TEditorToolBarOptions ):
    inherited Assign ( Source )
    FVisible := Source . FVisible
    FPosition := Source . FPosition

procedure TEditorToolBarOptions . CreateDefaults:
    ButtonNames . Clear
    ButtonNames . Add ( 'IDEMainMenu/Search/itmJumpings/itmJumpToSection/itmJumpToImplementation' )
    ButtonNames . Add ( 'IDEMainMenu/Search/itmJumpings/itmJumpBack' )
    ButtonNames . Add ( 'IDEMainMenu/Search/itmJumpings/itmJumpForward' )
    ButtonNames . Add ( cIDEToolbarDivider )

procedure TEditorToolBarOptions . Load ( XMLConfig : TXMLConfig ; Path : String ):
    var
        ButtonCount : Integer
        ButtonName : string
        I : Integer
        cfg : TConfigStorage
    Path := Path + BasePath
    if XMLConfig . HasPath ( Path + 'Count' , True ) then:
        FVisible := XMLConfig . GetValue ( Path + 'Visible' , cDefaultVisible )
        FPosition := XMLConfig . GetValue ( Path + 'Position' , cDefaultPosition )
        LoadButtonNames ( XMLConfig , Path )
    else:
        // Plan B: Load the old configuration. User settings are not lost.
        cfg := GetIDEConfigStorage ( cSettingsFile , True )
        try:
            FVisible := cfg . GetValue ( 'Visible' , True )
            FPosition := cfg . GetValue ( 'Position' , 'Top' )
            ButtonCount := cfg . GetValue ( 'Count' , 0 )
            if ButtonCount > 0 then:
                DebugLn ( 'TEditorToolBarOptions.Load: Using old configuration in editortoolbar.xml.' )
                // This used to be hard-coded in old version, add it now.
                ButtonNames . Add ( 'IDEMainMenu/Search/itmJumpings/itmJumpToSection/itmJumpToImplementation' )
                for I := 1 to ButtonCount do:
                    ButtonName := Trim ( cfg . GetValue ( 'Button' + Format ( '%2.2d' , [ I ] ) + '/Value' , '' ) )
                    if ButtonName <> '' then:
                        ButtonNames . Add ( ButtonName )
            else:
                // No old configuration, use defaults.
                CreateDefaults
        finally:
            cfg . Free

procedure TEditorToolBarOptions . Save ( XMLConfig : TXMLConfig ; Path : String ):
    Path := Path + BasePath
    XMLConfig . SetDeleteValue ( Path + 'Visible' , FVisible , cDefaultVisible )
    XMLConfig . SetDeleteValue ( Path + 'Position' , FPosition , cDefaultPosition )
    SaveButtonNames ( XMLConfig , Path )

end.
