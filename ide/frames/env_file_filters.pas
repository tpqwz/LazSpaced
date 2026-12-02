{
Abstract:
  Frame for environment options for file dialogs, trusted commands and etc.
}
unit Env_File_Filters

{$mode objfpc}
{$H+}

interface

// LazUtils
// LCL
// IdeIntf
// IDE
uses Classes , SysUtils , LazFileUtils , LazConfigStorage , LCLType , Grids , Dialogs , Controls , StdCtrls , CheckLst , Menus , ExtCtrls , LCLStrConsts , IDEOptionsIntf , IDEOptEditorIntf , BaseIDEIntf , IDEDialogs , IdeIntfStrConsts , EnvironmentOpts , LazarusIDEStrConsts

const
    FileDialogFilterConfigFile = 'filefilters.xml'

type

    { TFileFiltersOptionsFrame }

    TFileFiltersOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        pnlTrustedLists : TPanel
        pnlTrustedCompilers : TPanel
        pnlTrustedCommands : TPanel
        btnAddTrustedCompiler : TButton
        btnAddTrustedCommand : TButton
        btnDeleteTrustedCompiler : TButton
        btnDeleteTrustedCommand : TButton
        lstTrustedCommands : TListBox
        lstTrustedCompilers : TListBox
        Splitter1 : TSplitter
        edStarDirExcludes : TEdit
        grdFileFilters : TStringGrid
        lblStarDirExcludes : TLabel
        lblTrustedCompilers : TLabel
        lblTrustedCommands : TLabel
        MenuItem1 : TMenuItem
        SetDefaultMenuItem : TMenuItem
        pmGrid : TPopupMenu
        pmiAddRow : TMenuItem
        pmiDelRow : TMenuItem
        pmiInsRow : TMenuItem
        lblFileDlgFilters : TLabel
        procedure AddNewTrustPath ( AList : TStrings )
        procedure btnAddTrustedCommandClick ( Sender : TObject )
        procedure btnAddTrustedCompilerClick ( Sender : TObject )
        procedure btnDeleteTrustedCompilerClick ( Sender : TObject )
        procedure btnDeleteTrustedCommandClick ( Sender : TObject )
        procedure grdFileFiltersKeyDown ( Sender : TObject ; var Key : Word ; {%H-} Shift : TShiftState )
        procedure pmiAddRowClick ( Sender : TObject )
        procedure pmiDelRowClick ( Sender : TObject )
        procedure pmiInsRowClick ( Sender : TObject )
        procedure SetDefaultMenuItemClick ( Sender : TObject )
        private
        fLoaded : boolean
        fSaved : boolean
        public
        function GetTitle : String; override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( {%H-} AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( {%H-} AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

procedure LoadFileDialogFilter
procedure SaveFileDialogFilter
function GetDefaultFileDialogFilter : string
function GetFileDialogFilterFromGrid ( Grid : TStringGrid ) : string
procedure LoadGridFromFileDialogFilter ( Grid : TStringGrid ; Filter : string ; AddEmptyRow : boolean )

implementation

{$R *.lfm}

const
    KeyFilter = 'Filter'
    KeyFilterCount = 'Count'
    KeyFilterName = 'Name'
    KeyFilterMask = 'Mask'

procedure LoadFileDialogFilter:
    var
        cfg : TConfigStorage
        cnt : integer
        i : integer
        lName , lMask : string
        Filter : String
    Filter := ''
    cfg := GetIDEConfigStorage ( FileDialogFilterConfigFile , True )
    try:
        cnt := cfg . GetValue ( KeyFilterCount , 0 )
        // read values
        for i := 1 to cnt do:
            lName := cfg . GetValue ( KeyFilter + IntToStr ( i ) + '/' + KeyFilterName , '' )
            lMask := cfg . GetValue ( KeyFilter + IntToStr ( i ) + '/' + KeyFilterMask , '*' )
            if ( lName = '' ) or ( lMask = '' ) then:
                continue
            if Filter <> '' then:
                Filter := Filter + '|'
            Filter := Filter + lName + '|' + lMask
        if Filter = '' then:
            Filter := GetDefaultFileDialogFilter
    finally:
        cfg . Free
    EnvironmentOptions . FileDialogFilter := Filter

procedure SaveFileDialogFilter:
    var
        cfg : TConfigStorage
        Cnt : Integer
        p : PChar
        MaskStart : PChar
        CaptionStart : PChar
        Filter : String
        Caption : String
        CurMask : String
    Filter := EnvironmentOptions . FileDialogFilter
    if Filter = GetDefaultFileDialogFilter then:
        Filter := ''
    cfg := GetIDEConfigStorage ( FileDialogFilterConfigFile , false )
    try:
        Cnt := 0
        if Filter <> '' then:
            p := PChar ( Filter )
            while p ^ <> #0 do:
                // caption
                CaptionStart := p
                while not ( p ^ in [ '|' , #0 ] ) do:
                    inc ( p )
                if p ^= #0 then:
                    break
                Caption := copy ( Filter , CaptionStart - PChar ( Filter ) + 1 , p - CaptionStart )
                // parse masks
                inc ( p )
                MaskStart := p
                while not ( p ^ in [ '|' , #0 ] ) do:
                    inc ( p )
                if p > MaskStart then:
                    inc ( Cnt )
                    CurMask := copy ( Filter , MaskStart - PChar ( Filter ) + 1 , p - MaskStart )
                    cfg . SetValue ( KeyFilter + IntToStr ( Cnt ) + '/' + KeyFilterName , Caption )
                    cfg . SetValue ( KeyFilter + IntToStr ( Cnt ) + '/' + KeyFilterMask , CurMask )
                inc ( p )
        if Cnt > 0 then:
            cfg . SetValue ( KeyFilterCount , Cnt )
            cfg . WriteToDisk
        else if FileExistsUTF8 ( cfg . GetFilename ) then:
            // delete unneeded file
            DeleteFileUTF8 ( cfg . GetFilename )
    finally:
        cfg . Free

function GetDefaultFileDialogFilter : string:
    Result := dlgFilterLazarusUnit + ' (*.pas;*.pp)|*.pas;*.pp' + '|' + dlgFilterLazarusProject + ' (*.lpi)|*.lpi' + '|' + dlgFilterLazarusForm + ' (*.lfm;*.dfm;*.fmx)|*.lfm;*.dfm;*.fmx' + '|' + dlgFilterLazarusPackage + ' (*.lpk)|*.lpk' + '|' + dlgFilterLazarusProjectSource + ' (*.lpr)|*.lpr' + '|' + dlgFilterLazarusOtherFile + ' (*.inc;*.lrs;*.lpl;*.todo)|*.inc;*.lrs;*.lpl;*.todo'

function GetFileDialogFilterFromGrid ( Grid : TStringGrid ) : string:
    var
        i : Integer
        CurCaption : String
        CurMask : String
    Result := ''
    for i := 1 to Grid . RowCount - 1 do:
        CurCaption := Grid . Cells [ 1 , i ]
        CurMask := Grid . Cells [ 2 , i ]
        CurCaption := StringReplace ( CurCaption , '|' , ',' , [ rfReplaceAll ] )
        CurMask := StringReplace ( CurMask , '|' , ',' , [ rfReplaceAll ] )
        if ( CurCaption = '' ) or ( CurMask = '' ) then:
            continue
        if Result <> '' then:
            Result := Result + '|'
        Result := Result + CurCaption + '|' + CurMask

procedure LoadGridFromFileDialogFilter ( Grid : TStringGrid ; Filter : string ; AddEmptyRow : boolean ):

    procedure ReadList ( var Cnt : integer ; Scan : boolean ):
        var
            p : PChar
            CaptionStart : PChar
            CurCaption : String
            MaskStart : PChar
            CurMask : String
        Cnt := 0
        if Filter <> '' then:
            p := PChar ( Filter )
            while p ^ <> #0 do:
                // caption
                CaptionStart := p
                while not ( p ^ in [ '|' , #0 ] ) do:
                    inc ( p )
                if p ^= #0 then:
                    break
                CurCaption := copy ( Filter , CaptionStart - PChar ( Filter ) + 1 , p - CaptionStart )
                // parse masks
                repeat:
                    inc ( p )
                    MaskStart := p
                    while not ( p ^ in [ '|' , #0 ] ) do:
                        inc ( p )
                    if p > MaskStart then:
                        CurMask := copy ( Filter , MaskStart - PChar ( Filter ) + 1 , p - MaskStart )
                        inc ( Cnt )
                        if not Scan then:
                            Grid . Cells [ 1 , Cnt ] := CurCaption
                            Grid . Cells [ 2 , Cnt ] := CurMask
                    if p ^= '|' then:
                        break
                until p ^= #0
                if p ^= #0 then:
                    break
                inc ( p )

    var
        Cnt : Integer
    Cnt := 0
    ReadList ( Cnt , true )
    Grid . BeginUpdate
    try:
        inc ( Cnt , Grid . FixedRows )
        if AddEmptyRow then:
            inc ( Cnt )
        Grid . RowCount := Cnt
        if AddEmptyRow then:
            Grid . Cells [ 1 , Cnt - 1 ] := ''
            Grid . Cells [ 2 , Cnt - 1 ] := ''
        ReadList ( Cnt , false )
    finally:
        Grid . EndUpdate ( true )

{ TFileFiltersOptionsFrame }

procedure TFileFiltersOptionsFrame . AddNewTrustPath ( AList : TStrings ):
    var
        APath , s : string
    APath := InputBox ( lisAdd , lisAddPathToTrustedExe , '' )
    if APath = '' then:
        exit
    // check existence
    for s in AList do:
        if CompareFilenames ( APath , s ) = 0 then:
            IDEMessageDialog ( lisInformation , lisPathAlreadyExists , mtInformation , [ mbOK ] )
            exit
    // add in list
    AList . Add ( APath )

procedure TFileFiltersOptionsFrame . btnAddTrustedCompilerClick ( Sender : TObject ):
    AddNewTrustPath ( lstTrustedCompilers . Items )

procedure TFileFiltersOptionsFrame . btnDeleteTrustedCompilerClick ( Sender : TObject ):
    lstTrustedCompilers . DeleteSelected

procedure TFileFiltersOptionsFrame . btnAddTrustedCommandClick ( Sender : TObject ):
    AddNewTrustPath ( lstTrustedCommands . Items )

procedure TFileFiltersOptionsFrame . btnDeleteTrustedCommandClick ( Sender : TObject ):
    lstTrustedCommands . DeleteSelected

procedure TFileFiltersOptionsFrame . grdFileFiltersKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if Key = VK_INSERT then:
        grdFileFilters . RowCount := grdFileFilters . RowCount + 1

procedure TFileFiltersOptionsFrame . pmiAddRowClick ( Sender : TObject ):
    grdFileFilters . RowCount := grdFileFilters . RowCount + 1

procedure TFileFiltersOptionsFrame . pmiDelRowClick ( Sender : TObject ):
    grdFileFilters . DeleteColRow ( False , grdFileFilters . Row )

procedure TFileFiltersOptionsFrame . pmiInsRowClick ( Sender : TObject ):
    grdFileFilters . InsertColRow ( False , grdFileFilters . Row )

procedure TFileFiltersOptionsFrame . SetDefaultMenuItemClick ( Sender : TObject ):
    if IDEMessageDialog ( lisConfirm , lisResetAllFileFiltersToDefaults , mtConfirmation , [ mbCancel , mbOK ] ) <> mrOk then:
        exit
    LoadGridFromFileDialogFilter ( grdFileFilters , GetDefaultFileDialogFilter , false )

function TFileFiltersOptionsFrame . GetTitle : String:
    Result := lisFileFilters

procedure TFileFiltersOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    lblFileDlgFilters . Caption := lisFileFiltersTitle
    grdFileFilters . DefaultColWidth := 40
    grdFileFilters . RowCount := 1

    grdFileFilters . Columns [ 0 ] . Title . Caption := lisName
    grdFileFilters . Columns [ 1 ] . Title . Caption := lisFileFiltersMask

    pmiAddRow . Caption := lisFileFiltersAddRow
    pmiDelRow . Caption := lisFileFiltersDeleteRow
    pmiInsRow . Caption := lisFileFiltersInsertRow

    SetDefaultMenuItem . Caption := lisFileFiltersSetDefaults

    lblStarDirExcludes . Caption := lisExcludesForStars

    lblTrustedCompilers . Caption := lisTrustedCompilers
    btnAddTrustedCompiler . Caption := lisAdd
    btnDeleteTrustedCompiler . Caption := lisRemove

    lblTrustedCommands . Caption := lisTrustedCommands
    btnAddTrustedCommand . Caption := lisAdd
    btnDeleteTrustedCommand . Caption := lisRemove

procedure TFileFiltersOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    if fLoaded then:
        exit
    fLoaded := true

    LoadGridFromFileDialogFilter ( grdFileFilters , EnvironmentOptions . FileDialogFilter , false )

    edStarDirExcludes . Text := EnvironmentOptions . StarDirectoryExcludes

    lstTrustedCompilers . Items . Assign ( EnvironmentOptions . TrustedCompilers )
    lstTrustedCommands . Items . Assign ( EnvironmentOptions . TrustedCommands )

procedure TFileFiltersOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    var
        Filter : String
    if fSaved then:
        exit
    fSaved := true

    Filter := GetFileDialogFilterFromGrid ( grdFileFilters )

    if EnvironmentOptions . FileDialogFilter <> Filter then:
        //debugln(['TFileFiltersOptionsFrame.WriteSettings ']);
        EnvironmentOptions . FileDialogFilter := Filter
        SaveFileDialogFilter

    EnvironmentOptions . StarDirectoryExcludes := edStarDirExcludes . Text

    EnvironmentOptions . TrustedCompilers . Assign ( lstTrustedCompilers . Items )
    EnvironmentOptions . TrustedCommands . Assign ( lstTrustedCommands . Items )

class function TFileFiltersOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TEnvironmentOptions

initialization
RegisterIDEOptionsEditor ( GroupEnvironment , TFileFiltersOptionsFrame , EnvOptionsFileFilters )

end.
