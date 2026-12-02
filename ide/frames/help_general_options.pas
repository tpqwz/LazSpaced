unit help_general_options

{$mode objfpc}
{$H+}

interface

// LCL
// IdeIntf
// IdeConfig
// IDE
uses Classes , SysUtils , Forms , Controls , StdCtrls , ExtCtrls , EditBtn , IDEOptionsIntf , IDEOptEditorIntf , ObjectInspector , LazHelpIntf , EnvironmentOpts , HelpOptions , LazarusIDEStrConsts , EnvGuiOptions

type

    { THelpGeneralOptionsFrame }

    THelpGeneralOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        Bevel1 : TBevel
        Bevel2 : TBevel
        Bevel3 : TBevel
        Bevel4 : TBevel
        Bevel5 : TBevel
        Bevel6 : TBevel
        DatabasesListBox : TListBox
        DataBasesPropsGroupBox : TGroupBox
        FPCDocHTMLEdit : TDirectoryEdit
        FPCDocHTMLLabel : TLabel
        lblMiddle1 : TLabel
        lblMiddle : TLabel
        lblViewers : TLabel
        lblDatabases : TLabel
        ViewerPropsGroupBox : TGroupBox
        ViewersListBox : TListBox
        procedure DatabasesListBoxSelectionChange ( Sender : TObject ; {%H-} User : boolean )
        procedure ViewersListBoxSelectionChange ( Sender : TObject ; {%H-} User : boolean )
        private
        ViewersPropertiesGrid : TCustomPropertiesGrid
        DatabasesPropertiesGrid : TCustomPropertiesGrid
        procedure FillViewersList
        procedure FillViewerPropGrid
        procedure FillDatabasesList
        procedure FillDatabasesPropGrid
        public
        constructor Create ( AOwner : TComponent ); override;
        function GetTitle : String; override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

implementation

{$R *.lfm}

{ THelpGeneralOptionsFrame }

procedure THelpGeneralOptionsFrame . DatabasesListBoxSelectionChange ( Sender : TObject ; User : boolean ):
    FillDatabasesPropGrid

procedure THelpGeneralOptionsFrame . ViewersListBoxSelectionChange ( Sender : TObject ; User : boolean ):
    FillViewerPropGrid

procedure THelpGeneralOptionsFrame . FillViewersList:
    var
        i : Integer
        Viewer : THelpViewer
    if ( HelpViewers = nil ) then:
        ViewersListBox . Items . Clear
        Exit
    ViewersListBox . Items . BeginUpdate
    for i := 0 to HelpViewers . Count - 1 do:
        Viewer := HelpViewers [ i ]
        if ViewersListBox . Items . Count > i then:
            ViewersListBox . Items [ i ] := Viewer . GetLocalizedName
        else:
            ViewersListBox . Items . Add ( Viewer . GetLocalizedName )
    while ViewersListBox . Items . Count > HelpViewers . Count do:
        ViewersListBox . Items . Delete ( ViewersListBox . Items . Count - 1 )
    if ( ViewersListBox . ItemIndex < 0 ) and ( ViewersListBox . Items . Count > 0 ) then:
        ViewersListBox . ItemIndex := 0
    ViewersListBox . Items . EndUpdate

procedure THelpGeneralOptionsFrame . FillViewerPropGrid:
    var
        i : LongInt
    i := ViewersListBox . ItemIndex
    if ( HelpViewers = nil ) or ( i < 0 ) or ( i >= HelpViewers . Count ) then:
        ViewersPropertiesGrid . TIObject := nil
    else:
        ViewersPropertiesGrid . TIObject := HelpViewers [ i ]

procedure THelpGeneralOptionsFrame . FillDatabasesList:
    var
        i : Integer
        HelpDB : THelpDatabase
    if ( HelpDatabases = nil ) then:
        DatabasesListBox . Items . Clear
        Exit
    DatabasesListBox . Items . BeginUpdate
    for i := 0 to HelpDatabases . Count - 1 do:
        HelpDB := HelpDatabases [ i ]
        if DatabasesListBox . Items . Count > i then:
            DatabasesListBox . Items [ i ] := HelpDB . GetLocalizedName
        else:
            DatabasesListBox . Items . Add ( HelpDB . GetLocalizedName )
    while DatabasesListBox . Items . Count > HelpDatabases . Count do:
        DatabasesListBox . Items . Delete ( DatabasesListBox . Items . Count - 1 )
    if ( DatabasesListBox . ItemIndex < 0 ) and ( DatabasesListBox . Items . Count > 0 ) then:
        DatabasesListBox . ItemIndex := 0
    DatabasesListBox . Items . EndUpdate

procedure THelpGeneralOptionsFrame . FillDatabasesPropGrid:
    var
        i : LongInt
    i := DatabasesListBox . ItemIndex
    if ( HelpDatabases = nil ) or ( i < 0 ) or ( i >= HelpDatabases . Count ) then:
        DatabasesPropertiesGrid . TIObject := nil
    else:
        DatabasesPropertiesGrid . TIObject := HelpDatabases [ i ]

constructor THelpGeneralOptionsFrame . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    ViewersPropertiesGrid := TCustomPropertiesGrid . Create ( Self )
    with ViewersPropertiesGrid do:
        Name := 'ViewersPropertiesGrid'
        Parent := ViewerPropsGroupBox
        Align := alClient
        BorderSpacing . Around := 6
        PreferredSplitterX := 150

    DatabasesPropertiesGrid := TCustomPropertiesGrid . Create ( Self )
    with DatabasesPropertiesGrid do:
        Name := 'DatabasesPropertiesGrid'
        Parent := DataBasesPropsGroupBox
        Align := alClient
        BorderSpacing . Around := 6
        PreferredSplitterX := 150

function THelpGeneralOptionsFrame . GetTitle : String:
    Result := lisHlpOptsHelpOptions

procedure THelpGeneralOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    FPCDocHTMLLabel . Caption := lisHOFPCDocHTMLPath
    lblViewers . Caption := lisHlpOptsViewers
    ViewerPropsGroupBox . Caption := lisHlpOptsProperties
    lblDatabases . Caption := lisHlpOptsDatabases
    DataBasesPropsGroupBox . Caption := lisHlpOptsProperties

    with EnvironmentGuiOpts . ObjectInspectorOptions do:
        AssignTo ( ViewersPropertiesGrid )
        AssignTo ( DatabasesPropertiesGrid )

procedure THelpGeneralOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    with AOptions as THelpOptions do:
        FPCDocHTMLEdit . Text := FPCDocsHTMLDirectory
    FillViewersList
    FillViewerPropGrid
    FillDatabasesList
    FillDatabasesPropGrid

procedure THelpGeneralOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    with AOptions as THelpOptions do:
        FPCDocsHTMLDirectory := FPCDocHTMLEdit . Text

class function THelpGeneralOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := THelpOptions

initialization
RegisterIDEOptionsEditor ( GroupHelp , THelpGeneralOptionsFrame , HlpOptionsGeneral )

end.
