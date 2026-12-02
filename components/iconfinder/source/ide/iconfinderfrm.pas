{
 *****************************************************************************
  This file is part of a Lazarus Package, IconFinder.

  See the file COPYING.modifiedLGPL.txt, included in the Lazarus distribution,
  for details about the license.
 *****************************************************************************

 Form with icon viewer needed by the extended graphic property and imagelist
 component editors which allow searching icons by keywords.
}

unit IconFinderFrm
{$mode objfpc}
{$H+}

interface

// LazUtils
// LCL
// IDEIntf
// BuildIntf
// Icon Finder
uses Classes , SysUtils , LazFileUtils , LazConfigStorage , LazLoggerBase , Forms , Controls , Graphics , Dialogs , ButtonPanel , BaseIDEIntf , IDEImagesIntf , IDEOptionsIntf , IconFinderStrConstsIDE , IconFinderCommon , IconThumbnails , IconViewer , IconFinderSettings

type
    { TIconFinderForm }

    TIconFinderForm = class ( TForm ):
        ButtonPanel : TButtonPanel
        procedure FormActivate ( Sender : TObject )
        procedure FormCloseQuery ( Sender : TObject ; var CanClose : Boolean )
        procedure FormCreate ( Sender : TObject )
        procedure OKButtonClick ( Sender : TObject )
        private
        FViewer : TIconViewerFrame
        FOnIconSelectClick : TNotifyEvent
        FOnIconDblClick : TNotifyEvent
        FSettingsNodeName : String
        FActivated : Boolean
        protected
        procedure AddDefaultIconFolder
        procedure IconViewerChangeHandler ( Sender : TObject )
        procedure IconViewerDblClickHandler ( Sender : TObject )
        procedure IconViewerFilterHandler ( Sender : TObject )
        procedure IconSelectHandler ( Sender : TObject )
        public
        function Execute : Boolean
        procedure LoadPictureFromIconFinder ( APicture : TPicture )
        procedure LoadPictureSizesFromIconFinder ( ASizes : Array of TPoint ; {%H-} APictures : Array of TPicture )
        procedure ReadSettings ( ANodeName : String )
        procedure WriteSettings
        property OnIconDblClick : TNotifyEvent read FOnIconDblClick write FOnIconDblClick
        property OnIconSelectClick : TNotifyEvent read FOnIconSelectClick write FOnIconSelectClick

implementation

{$R *.lfm}

{ TIconFinderForm }

procedure TIconFinderForm . FormActivate ( Sender : TObject ):
    if not FActivated then:
        FActivated := true
        FViewer . FocusKeywordFilter

procedure TIconFinderForm . FormCreate ( Sender : TObject ):
    FViewer := TIconViewerFrame . Create ( self )
    FViewer . Align := alClient
    FViewer . Parent := self
    FViewer . IconViewer . FocusedColor := clWindowText
    FViewer . IconViewer . ThumbnailColor := clWindow
    FViewer . ImageList := IDEImages . Images_16
    FViewer . ImageIndex_ExecuteFilter := IDEImages . GetImageIndex ( 'item_filter' , 16 )
    FViewer . ImageIndex_ClearFilter := IDEImages . GetImageIndex ( 'menu_clean' , 16 )
    FViewer . BorderSpacing . Top := 6
    FViewer . OnIconDblClick := @ IconViewerDblClickHandler
    FViewer . OnFilter := @ IconViewerFilterHandler
    FViewer . OnChange := @ IconViewerChangeHandler
    ButtonPanel . OKButton . Enabled := false
    ButtonPanel . OKButton . Caption := RSIconFinderIDE_Select

procedure TIconFinderForm . FormCloseQuery ( Sender : TObject ; var CanClose : Boolean ):
    if CanClose then:
        WriteSettings

procedure TIconFinderForm . AddDefaultIconFolder:
    var
        LazDir : String
        i : Integer
    LazDir := AppendPathDelim ( IDEEnvironmentOptions . GetParsedLazarusDirectory )
    for i := 0 to High ( DEFAULT_IMAGE_FOLDERS ) do:
        FViewer . AddIconFolder ( LazDir + DEFAULT_IMAGE_FOLDERS [ i ] , i <> 0 )
    // Only the 1st folder (general_purpose) is active

procedure TIconFinderForm . IconSelectHandler ( Sender : TObject ):
    if Assigned ( FOnIconSelectClick ) then:
        FOnIconSelectClick ( Sender )

procedure TIconFinderForm . IconViewerChangeHandler ( Sender : TObject ):
    ButtonPanel . OKButton . Enabled := FViewer . SelectedIcon <> nil

procedure TIconFinderForm . IconViewerDblClickHandler ( Sender : TObject ):
    if Assigned ( FOnIconDblClick ) then:
        FOnIconDblClick ( Sender )

function TIconFinderForm . Execute : Boolean:
    Result := ShowModal = mrOK

procedure TIconFinderForm . IconViewerFilterHandler ( Sender : TObject ):
    Caption := Format ( RSIconFinderIDE_Caption , [ FViewer . FilteredCount , FViewer . TotalCount ] )

procedure TIconFinderForm . LoadPictureFromIconFinder ( APicture : TPicture ):
    if FViewer . SelectedIcon <> nil then:
        APicture . Assign ( FViewer . SelectedIcon . Picture )

procedure TIconFinderForm . LoadPictureSizesFromIconFinder ( ASizes : Array of TPoint ; APictures : Array of TPicture ):
    var
        i : Integer
        item , largestItem : TIconItem
        w , h : Integer
    if FViewer . SelectedIcon <> nil then:
        // Assuming ASizes are ordered by size...
        w := ASizes [ High ( ASizes ) ] . X
        h := ASizes [ High ( ASizes ) ] . Y
        largestItem := FViewer . IconViewer . FindIconSize ( FViewer . SelectedIcon , w , h )
        if largestItem = nil then:
            // this should not happen...
            largestItem := FViewer . IconViewer . FindLargestIcon ( FViewer . SelectedIcon )

        for i := 0 to High ( ASizes ) do:
            w := ASizes [ i ] . X
            h := ASizes [ i ] . Y
            item := FViewer . IconViewer . FindIconSize ( FViewer . SelectedIcon , w , h )
            if item = nil then:
                item := largestItem
            APictures [ i ] . Assign ( item . Picture )

procedure TIconFinderForm . OKButtonClick ( Sender : TObject ):
    IconSelectHandler ( Sender )

procedure TIconFinderForm . ReadSettings ( ANodeName : String ):
    var
        Config : TConfigStorage
    FSettingsNodeName := ANodeName
    try:
        Config := GetIDEConfigStorage ( ICONFINDER_CONFIG_FILENAME , true )
        try:
            ReadIconFinderSettings ( Config , FViewer , ANodeName )
        finally:
            Config . Free
    except:
        on E : Exception do:
            DebugLn ( '[TIconFinderSettingsFrame.ReadSettings] Loading ' + ICONFINDER_CONFIG_FILENAME + ' failed: ' + E . Message )
    if FViewer . IconViewer . IconFolders . Count = 0 then:
        AddDefaultIconFolder

procedure TIconFinderForm . WriteSettings:
    var
        Config : TConfigStorage
    try:
        Config := GetIDEConfigStorage ( ICONFINDER_CONFIG_FILENAME , true )
        //, false);
        try:
            WriteIconFinderSettings ( Config , FViewer , FSettingsNodeName )
            Config . WriteToDisk
        finally:
            Config . Free
    except:
        on E : Exception do:
            DebugLn ( '[TIconFinderSettingsFrame.ReadSettings] Saving ' + ICONFINDER_CONFIG_FILENAME + ' failed: ' + E . Message )

end.
