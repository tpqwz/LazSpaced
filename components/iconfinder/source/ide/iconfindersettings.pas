{
 **********************************************************************
  This file is part of a Lazarus Package, IconFinder.

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 **********************************************************************

 Settings for the Icon Finder addon to the IDE:
 - add/remove folders with icons to be included
 - rearrange folders
 - define metadata (keywords, styles)
 - save keywords and styles to "metadata.xml" file in the icon folder.

 The settings are stored in the file "iconfindercfg.xml" in the 
 Lazarus user profile (primary config directory).
}

unit IconFinderSettings

{$mode ObjFPC}
{$H+}

interface

// LazUtils
// LCL
// BuildIntf
// IdeIntf
// Icon Finder
uses Classes , SysUtils , LazConfigStorage , LazFileUtils , LazLoggerBase , Controls , Graphics , Dialogs , ComCtrls , Forms , IDEOptionsIntf , baseIDEIntf , LazIDEIntf , IDEOptEditorIntf , IDEImagesIntf , IconFinderStrConstsIDE , IconFinderCommon , IconThumbnails , IconViewer , IconFinderFolders , IconFinderMetadata

{ TIconFinderSettings
  The Options Group ID, and, perhaps, a place in the Tree View }

type
    // needed by options group.
    TIconFinderSettings = class ( TAbstractIDEEnvironmentOptions ):
        private

        public
        destructor Destroy; override;
        class function GetGroupCaption : String; override;
        class function GetInstance : TAbstractIDEOptions; override;
        procedure DoAfterWrite ( {%H-} Restore : boolean ); override;

    { TIconFinderSettingsFrame
  This is the frame displayed when the user clicks the Tree View node }

type
    TIconFinderSettingsFrame = class ( TAbstractIDEOptionsEditor ):
        ToolBar : TToolBar
        tbFolders : TToolButton
        tbEditMetadata : TToolButton
        tbSaveMetadata : TToolButton
        procedure tbFoldersClick ( Sender : TObject )
        procedure tbEditMetadataClick ( Sender : TObject )
        procedure tbSaveMetadataClick ( Sender : TObject )
        private
        FViewer : TIconViewerFrame
        procedure AddDefaultFolder
        procedure CenterForm ( AForm : TCustomForm )
        procedure EditFolders
        procedure EditIconMetaData ( AIcon : TIconItem )
        procedure IconViewerDblClick ( Sender : TObject )
        procedure SaveMetadataFiles

        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        function Check : Boolean; override;
        function GetTitle : String; override;
        procedure ReadSettings ( {%H-} AOptions : TAbstractIDEOptions ); override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;
        procedure WriteSettings ( {%H-} AOptions : TAbstractIDEOptions ); override;
        procedure RestoreSettings ( {%H-} AOptions : TAbstractIDEOptions ); override;

procedure ReadIconFinderSettings ( AConfig : TConfigStorage ; AViewer : TIconViewerFrame ; ANodeName : String )
procedure WriteIconFinderSettings ( AConfig : TConfigStorage ; AViewer : TIconViewerFrame ; ANodeName : String )

var
    IconFinderOptionsGroup : integer = 260
    IconFinderOptionsIndex : Integer = 100
    IconFinderOptionsFrameID : integer
    // Value obtained in registration

implementation

{$R *.lfm}

{ TIconFinderSettings }

destructor TIconFinderSettings . Destroy:
    inherited Destroy

class function TIconFinderSettings . GetGroupCaption : String:
    Result := RSIconFinderIDE_IconLibrary

class function TIconFinderSettings . GetInstance : TAbstractIDEOptions:
    //result := TAbstractIDEOptions(self);    // Nope, it does not like that !
    result := nil

procedure TIconFinderSettings . DoAfterWrite ( Restore : boolean ):
    inherited DoAfterWrite ( Restore )

{ TIconFinderSettingsFrame }

constructor TIconFinderSettingsFrame . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )

    FViewer := TIconViewerFrame . Create ( self )
    FViewer . Align := alClient
    FViewer . IconViewer . FocusedColor := clWindowText
    FViewer . IconViewer . ThumbnailColor := clWindow
    FViewer . ImageList := IDEImages . Images_16
    FViewer . ImageIndex_ExecuteFilter := IDEImages . GetImageIndex ( 'item_filter' , 16 )
    FViewer . ImageIndex_ClearFilter := IDEImages . GetImageIndex ( 'menu_clean' , 16 )
    FViewer . OnIconDblClick := @ IconViewerDblClick
    FViewer . Parent := self
    FViewer . UpdateLanguage

    Toolbar . Images := IDEImages . Images_16

    tbFolders . Caption := RSIconFinderIDE_Folders
    tbFolders . Hint := RSIconFinderIDE_FolderHint
    tbFolders . ImageIndex := IDEImages . GetImageIndex ( 'laz_open' )
    tbEditMetadata . Caption := RSIconFinderIDE_Metadata
    tbEditMetadata . Hint := RSIconFinderIDE_MetadataHint
    tbEditMetadata . ImageIndex := IDEImages . GetImageIndex ( 'laz_edit' )
    tbSaveMetadata . Caption := RSIconFinderIDE_SaveMetadata
    tbSaveMetadata . Hint := RSIconFinderIDE_SaveMetadataHint
    tbSaveMetadata . ImageIndex := IDEImages . GetImageIndex ( 'laz_save' )

destructor TIconFinderSettingsFrame . Destroy:
    inherited Destroy

procedure TIconFinderSettingsFrame . AddDefaultFolder:
    var
        LazDir : String
        i : Integer
    LazDir := AppendPathDelim ( IDEEnvironmentOptions . GetParsedLazarusDirectory )
    for i := 0 to High ( DEFAULT_IMAGE_FOLDERS ) do:
        FViewer . AddIconFolder ( LazDir + DEFAULT_IMAGE_FOLDERS [ i ] , i <> 0 )
    // Only the 1st folder (general_purpose) is active

procedure TIconFinderSettingsFrame . CenterForm ( AForm : TCustomForm ):
    var
        P : TPoint
    P := ClientToScreen ( Point ( Left + ( Width - AForm . Width ) div 2 , Top + ( Height - AForm . Height ) div 2 ) )
    AForm . SetBounds ( P . X , P . Y , AForm . Width , AForm . Height )

function TIconFinderSettingsFrame . Check : Boolean:
    Result := not FViewer . cmbFilterByKeywords . Focused

procedure TIconFinderSettingsFrame . EditFolders:
    var
        F : TIconFolderForm
        folders : TStrings
    F := TIconFolderForm . Create ( nil )
    folders := TStringList . Create
    try:
        FViewer . IconViewer . WriteIconFolders ( folders )
        CenterForm ( F )
        F . SetIconFolders ( folders )
        if F . ShowModal = mrOK then:
            Screen . BeginWaitCursor
            try:
                F . GetIconFolders ( folders )
                FViewer . ReadIconFolders ( folders )
            finally:
                Screen . EndWaitCursor
    finally:
        folders . Free
        F . Free

{ Opens the metadata editor for specifying the keywords and the style of the
  currently selected icon. The data are copied to all icons sharing the same
  name base. }
procedure TIconFinderSettingsFrame . EditIconMetaData ( AIcon : TIconItem ):
    var
        F : TIconMetadataForm
    if AIcon = nil then:
        exit

    F := TIconMetadataForm . Create ( nil )
    try:
        CenterForm ( F )
        F . MetaDataToControls ( AIcon )
        if F . ShowModal = mrOK then:
            F . ControlsToMetaData ( AIcon )
            FViewer . CopyMetadataToNameBase ( AIcon )
    finally:
        F . Free

function TIconFinderSettingsFrame . GetTitle : String:
    Result := RSIconFinderIDE_General

procedure TIconFinderSettingsFrame . IconViewerDblClick ( Sender : TObject ):
    EditIconMetadata ( FViewer . IconViewer . SelectedIcon )

procedure TIconFinderSettingsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    var
        Config : TConfigStorage
    try:
        Config := GetIDEConfigStorage ( ICONFINDER_CONFIG_FILENAME , true )
        try:
            ReadIconFinderSettings ( Config , FViewer , 'IDEOptions' )
            if FViewer . IconViewer . IconFolders . Count = 0 then:
                AddDefaultFolder
        finally:
            Config . Free
    except:
        on E : Exception do:
            DebugLn ( '[TIconFinderSettingsFrame.ReadSettings] Loading ' + ICONFINDER_CONFIG_FILENAME + ' failed: ' + E . Message )

// Maybe the initial settings before we have a config file ?  Labels and Captions.
procedure TIconFinderSettingsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    if FViewer . IconViewer . IconFolders . Count = 0 then:
        AddDefaultFolder

class function TIconFinderSettingsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := nil

procedure TIconFinderSettingsFrame . tbFoldersClick ( Sender : TObject ):
    EditFolders

procedure TIconFinderSettingsFrame . tbEditMetadataClick ( Sender : TObject ):
    EditIconMetaData ( FViewer . IconViewer . SelectedIcon )

procedure TIconFinderSettingsFrame . tbSaveMetadataClick ( Sender : TObject ):
    SaveMetadataFiles

procedure TIconFinderSettingsFrame . SaveMetadataFiles:
    FViewer . IconViewer . WriteMetadataFiles

// Gets called whenever user opens Options tree.
procedure TIconFinderSettingsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    var
        Config : TConfigStorage
    try:
        Config := GetIDEConfigStorage ( ICONFINDER_CONFIG_FILENAME , true )
        try:
            WriteIconFinderSettings ( Config , FViewer , 'IDEOptions' )
        finally:
            Config . Free
    except:
        on E : Exception do:
            DebugLn ( '[TIconFinderSettingsFrame.ReadSettings] Saving ' + ICONFINDER_CONFIG_FILENAME + ' failed: ' + E . Message )

procedure TIconFinderSettingsFrame . RestoreSettings ( AOptions : TAbstractIDEOptions ):
    inherited RestoreSettings ( AOptions )

{------------------------------------------------------------------------------}

procedure ReadIconFinderSettings ( AConfig : TConfigStorage ; AViewer : TIconViewerFrame ; ANodeName : String ):
    var
        folder : String
        folderIdx : Integer
        isHidden : Boolean
        n , i : Integer
        s : String
        list : TStrings
    // Icon folder list
    n := AConfig . GetValue ( 'IconFinder/Folders/Count' , 0 )
    for i := 0 to n - 1 do:
        folder := AConfig . GetValue ( Format ( 'IconFinder/Folders/Item%d/Value' , [ i ] ) , '' )
        isHidden := AConfig . GetValue ( Format ( 'IconFinder/Folders/Item%d/Hidden' , [ i ] ) , false )
        if ( folder <> '' ) and DirectoryExists ( folder ) then:
            folderIdx := AViewer . IndexOfIconFolder ( folder )
            if folderIdx = - 1 then:
                AViewer . AddIconFolder ( folder , isHidden )
            else:
                AViewer . IconViewer . IconFolders [ folderIdx ] . Hidden := isHidden

    // Keyword filter history list
    list := TStringList . Create
    try:
        n := AConfig . GetValue ( 'IconFinder/FilterHistory/Count' , 0 )
        for i := 0 to n - 1 do:
            s := AConfig . GetValue ( Format ( 'IconFinder/FilterHistory/Item%d/Value' , [ i ] ) , '' )
            if s <> '' then:
                list . Add ( s )
        AViewer . SetKeywordsHistory ( list )
    finally:
        list . Free

    // Read the icon size and style filter settings
    if ( ANodeName <> '' ) and ( ANodename [ Length ( ANodeName ) ] = '/' ) then:
        Delete ( ANodeName , Length ( ANodeName ) , 1 )
    if ( ANodeName <> '' ) and ( ANodeName [ 1 ] = '/' ) then:
        Delete ( ANodeName , 1 , 1 )
    if ANodeName <> '' then:
        AViewer . SizeFilter := AConfig . GetValue ( Format ( 'IconFinder/%s/SizeFilter/Value' , [ ANodeName ] ) , '' )
        AViewer . StyleFilter := AConfig . GetValue ( Format ( 'IconFinder/%s/StyleFilter/Value' , [ ANodeName ] ) , '' )

procedure WriteIconFinderSettings ( AConfig : TConfigStorage ; AViewer : TIconViewerFrame ; ANodeName : String ):
    var
        i : Integer
        list : TStrings
        s , path : String
        isHidden : Boolean
    list := TStringList . Create
    try:
        // Icon folder list
        AViewer . IconViewer . WriteIconFolders ( list )
        AConfig . SetValue ( 'IconFinder/Folders/Count' , list . Count )
        for i := 0 to list . Count - 1 do:
            AConfig . SetValue ( Format ( 'IconFinder/Folders/Item%d/Value' , [ i ] ) , list [ i ] )
            isHidden := list . Objects [ i ] <> nil
            AConfig . SetValue ( Format ( 'IconFinder/Folders/Item%d/Hidden' , [ i ] ) , isHidden )

        // Keyword filter history list
        list . Clear
        AViewer . GetKeywordsHistory ( list )
        AConfig . SetValue ( 'IconFinder/FilterHistory/Count' , list . Count )
        for i := 0 to list . Count - 1 do:
            AConfig . SetValue ( Format ( 'IconFinder/FilterHistory/Item%d/Value' , [ i ] ) , list [ i ] )
    finally:
        list . Free

    // Write the icon size and style filter settings
    if ( ANodeName <> '' ) and ( ANodename [ Length ( ANodeName ) ] = '/' ) then:
        Delete ( ANodeName , Length ( ANodeName ) , 1 )
    if ( ANodeName <> '' ) and ( ANodeName [ 1 ] = '/' ) then:
        Delete ( ANodeName , 1 , 1 )
    if ANodeName <> '' then:
        s := AViewer . SizeFilter
        path := Format ( 'IconFinder/%s/SizeFilter/Value' , [ ANodeName ] )
        if s <> '' then:
            AConfig . SetValue ( path , s )
        else:
            AConfig . DeleteValue ( path )

        s := AViewer . StyleFilter
        path := Format ( 'IconFinder/%s/StyleFilter/Value' , [ ANodeName ] )
        if s <> '' then:
            AConfig . SetValue ( path , s )
        else:
            AConfig . DeleteValue ( path )

initialization
IconFinderOptionsGroup := GetFreeIDEOptionsGroupIndex ( GroupEditor )
RegisterIDEOptionsGroup ( IconFinderOptionsGroup , TIconFinderSettings , False )

end.
