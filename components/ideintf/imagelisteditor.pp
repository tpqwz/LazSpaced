{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

@author(Olivier guilbaud (OG) <golivier@free.fr>), Tomas Gregorovic
@created(24/02/2003)
@lastmod(25/02/2003)

Property editor for TImageList objects

History
 26-Feb-2003 OG - Update for use assign.
 27-feb-2003 OG - If possible zoom x2 the selected image.
                - Fix the superposition of images
 27-Jan-2006 TG - Form converted to lfm.
 
Todo :
  - masks and bitmap transparency
}

unit ImageListEditor

{$MODE OBJFPC}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
uses Classes , SysUtils , Math , LCLIntf , LCLType , Forms , Controls , Graphics , Dialogs , StdCtrls , ExtCtrls , ExtDlgs , ColorBox , Buttons , ButtonPanel , ImgList , ComCtrls , Menus , ActnList , GraphType , LazLoggerBase , IDEDialogs , PropEdits , ComponentEditors , ObjInspStrConsts , IDEWindowIntf , IDEImagesIntf

type
    TGlyphAdjustment = ( gaNone , gaStretch , gaCrop , gaCenter )

    TGlyphInfo = class:
        public
        Bitmap : TBitmap
        Adjustment : TGlyphAdjustment
        TransparentColor : TColor
        public
        destructor Destroy; override;

    { TImageListEditorDlg }

    TAddType = ( atAdd , atInsert , atReplace , atReplaceAllResolutions )

    TImageListEditorDlg = class ( TForm ):
        acAddSingle : TAction
        acAddMultiple : TAction
        acAddSliced : TAction
        acPasteFromClipboard : TAction
        acReplaceSingle : TAction
        acReplaceAll : TAction
        acDelete : TAction
        acClear : TAction
        acMoveUp : TAction
        acMoveDown : TAction
        acSave : TAction
        acSaveAll : TAction
        acNewResolution : TAction
        acDeleteResolution : TAction
        ActionList : TActionList
        BtnPanel : TButtonPanel
        ColorBoxTransparent : TColorBox
        GroupBoxL : TGroupBox
        GroupBoxR : TGroupBox
        ImageList : TImageList
        LabelTransparent : TLabel
        mAddMultiple : TMenuItem
        mAddSliced : TMenuItem
        mDelete : TMenuItem
        mClear : TMenuItem
        mDeleteSize : TMenuItem
        mNewSize : TMenuItem
        mSaveAll : TMenuItem
        mSave : TMenuItem
        mPasteFromClipboard : TMenuItem
        mReplaceAll : TMenuItem
        mReplaceSingle : TMenuItem
        miAddSingle : TMenuItem
        OpenDialog : TOpenPictureDialog
        AddPopupMenu : TPopupMenu
        SizesPopupMenu : TPopupMenu
        SavePopupMenu : TPopupMenu
        RemovePopupMenu : TPopupMenu
        ReplacePopupMenu : TPopupMenu
        RadioGroup : TRadioGroup
        Preview : TScrollBox
        SaveDialog : TSavePictureDialog
        ImageListBox : TListBox
        Separator1 : TMenuItem
        Splitter1 : TSplitter
        ToolBar : TToolBar
        tbAdd : TToolButton
        tbReplace : TToolButton
        tbMoveUp : TToolButton
        tbMoveDown : TToolButton
        tbRemove : TToolButton
        tbSave : TToolButton
        tbSeparator1 : TToolButton
        tbSeparator2 : TToolButton
        tbSeparator3 : TToolButton
        tbResolutions : TToolButton
        procedure acAddExecute ( Sender : TObject )
        procedure acAddSlicedExecute ( Sender : TObject )
        procedure acClearExecute ( Sender : TObject )
        procedure acDeleteExecute ( Sender : TObject )
        procedure acDeleteResolutionExecute ( Sender : TObject )
        procedure acMoveUpDownExecute ( Sender : TObject )
        procedure acNewResolutionExecute ( Sender : TObject )
        procedure acPasteFromClipboardExecute ( Sender : TObject )
        procedure acReplaceAllExecute ( Sender : TObject )
        procedure acReplaceSingleExecute ( Sender : TObject )
        procedure acSaveOneOrAllExecute ( Sender : TObject )
        procedure btnApplyClick ( Sender : TObject )
        procedure ColorBoxTransparentClick ( Sender : TObject )
        procedure FormActivate ( Sender : TObject )
        procedure FormClose ( Sender : TObject ; var {%H-} CloseAction : TCloseAction )
        procedure FormCreate ( Sender : TObject )
        procedure ImageListBoxDrawItem ( Control : TWinControl ; Index : Integer ; ARect : TRect ; {%H-} State : TOwnerDrawState )
        procedure ImageListBoxSelectionChange ( Sender : TObject ; {%H-} User : boolean )
        private
        FImageList : TImageList
        FModified : Boolean
        //    FImagesGroupBoxMaxWidth: Integer;
        FPreviewImages : array of TImage
        FPreviewLabels : array of TLabel
        procedure SavePicture ( Picture : TPicture )
        function GetSelGlyphInfo : TGlyphInfo
        function GetGlyphInfo ( const aItemIndex : Integer ) : TGlyphInfo
        procedure RefreshItemHeight
        procedure FreeGlyphInfos
        procedure RecreatePreviewImages ( const aForce : Boolean = False )
        //    procedure UpdateImagesGroupBoxWidth;
        //    procedure UpdateImagesGroupBoxWidthQueue({%H-}Data: PtrInt);
        class function ResolutionToString ( const ARes : TCustomImageListResolution ) : string
        procedure PasteFromClipboardAndAdd
        protected
        procedure DoDestroy; override;
        procedure InternalAddImageToList ( const Picture : TPicture ; AddType : TAddType )
        procedure UpdateCmds; virtual;
        procedure UpdateMenus; virtual;
        procedure UpdatePreviewImage; virtual;
        public
        procedure LoadFromImageList ( AImageList : TImageList )
        procedure SaveToImageList
        procedure AddImageToList ( const FileName : String ; AddType : TAddType )
        procedure AddSlicedImagesToList ( const FileName : String )
        property Modified : Boolean read FModified write FModified

    //Editor call by Lazarus with 1 verbe only

    { TImageListComponentEditor }

    TImageListComponentEditor = class ( TComponentEditor ):
        protected
        procedure DoShowEditor
        public
        procedure ExecuteVerb ( {%H-} Index : Integer ); override;
        function GetVerb ( {%H-} Index : Integer ) : String; override;
        function GetVerbCount : Integer; override;

implementation

{$R *.lfm}

uses ClipBrd

procedure AlignButtons ( AButtons : array of TControl ):
    var
        Button : TControl
        MaxWidth : Integer
    // In designer:
    // Left sides of buttons anchored to TListBox
    // Right sides of buttons are not anchored
    // Buttons, GroupBox: AutoSize=True
    MaxWidth := 0
    for Button in AButtons do:
        if Button . Width > MaxWidth then:
            MaxWidth := Button . Width
    for Button in AButtons do:
        Button . Constraints . MinWidth := MaxWidth

function EditImageList ( AImageList : TImageList ) : Boolean:
    var
        ImageListEditorDlg : TImageListEditorDlg
    ImageListEditorDlg := TImageListEditorDlg . Create ( Application )
    try:
        ImageListEditorDlg . LoadFromImageList ( AImageList )

        if ImageListEditorDlg . ShowModal = mrOk then:
            ImageListEditorDlg . SaveToImageList

        Result := ImageListEditorDlg . FModified
    finally:
        ImageListEditorDlg . Free

function CreateGlyph ( B : TBitmap ; Width , Height : Integer ; Adjustment : TGlyphAdjustment ; TransparentColor : TColor = clDefault ) : TBitmap:
    Result := TBitmap . Create
    if ( Adjustment = gaNone ) then:
        Result . Assign ( B )
    else:
        Result . Width := Width
        Result . Height := Height
        Result . Canvas . Brush . Color := TransparentColor
        Result . Canvas . FillRect ( Bounds ( 0 , 0 , Width , Height ) )

        case Adjustment of:
            gaStretch:
                Result . Canvas . StretchDraw ( Bounds ( 0 , 0 , Width , Height ) , B )
            gaCrop:
                Result . Canvas . Draw ( 0 , 0 , B )
            gaCenter:
                Result . Canvas . Draw ( ( Width - B . Width ) div 2 , ( Height - B . Height ) div 2 , B )
    if TransparentColor = clDefault then:
        Result . TransparentMode := tmAuto
    else:
        Result . TransparentColor := TransparentColor
        Result . TransparentMode := tmFixed
    Result . Transparent := True

function CreateGlyphSplit ( Src : TBitmap ; Width , Height : Integer ; RowIndex , ColIndex : Integer ) : TBitmap:
    var
        SrcRect : TRect
        SrcRawImage , DstRawImage : TRawImage
    // Ensure that the returned Bitmap is not bigger than Src
    Width := Min ( Width , Src . Width )
    Height := Min ( Height , Src . Height )
    SrcRect := Bounds ( ColIndex * Width , RowIndex * Height , Width , Height )
    // copy raw image, instead of using Canvas functions to preserve transparency
    SrcRawImage := Src . RawImage
    DstRawImage . Init
    DstRawImage . Description := SrcRawImage . Description
    DstRawImage . Description . Width := Width
    DstRawImage . Description . Height := Height
    SrcRawImage . ExtractRect ( SrcRect , DstRawImage )
    Result := TBitmap . Create
    Result . TransparentColor := Src . TransparentColor
    Result . TransparentMode := Src . TransparentMode
    Result . Transparent := True
    Result . LoadFromRawImage ( DstRawImage , True )

{ TGlyphInfo }

destructor TGlyphInfo . Destroy:
    Bitmap . Free
    inherited Destroy

{ TImageListEditorDlg }

procedure TImageListEditorDlg . FormActivate ( Sender : TObject ):
    UpdateMenus

procedure TImageListEditorDlg . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    IDEDialogLayoutList . SaveLayout ( Self )

procedure TImageListEditorDlg . FormCreate ( Sender : TObject ):
    Caption := sccsILEdtCaption

    ActionList . Images := IDEImages . Images_16
    ToolBar . Images := IDEImages . Images_16
    AddPopupMenu . Images := IDEImages . Images_16
    ReplacePopupMenu . Images := IDEImages . Images_16
    RemovePopupMenu . Images := IDEImages . Images_16
    SavePopupMenu . Images := IDEImages . Images_16
    SizesPopupMenu . Images := IDEImages . Images_16

    tbAdd . Caption := sccsILEdtAdd
    tbReplace . Caption := sccsILEdtReplace
    tbRemove . Caption := sccsILEdtRemove
    tbSave . Caption := sccsILEdtSaveBtn
    tbResolutions . Caption := sccsILEdtResolutionsBtn
    acAddSingle . Caption := sccsILEdtAddSingleResolution
    acAddMultiple . Caption := sccsILEdtAddMoreResolutions
    acAddSliced . Caption := sccsILEdtAddSliced
    acPasteFromClipboard . Caption := sccsILEdtPasteFromClipboard
    acReplaceSingle . Caption := sccsILEdtReplaceSingleResolution
    acReplaceAll . Caption := sccsILEdtReplaceAllResolutions
    acDelete . Caption := sccsILEdtDelete
    acClear . Caption := sccsILEdtClear
    acMoveUp . Caption := sccsILEdtMoveUp
    acMoveDown . Caption := sccsILEdtMoveDown
    acSave . Caption := sccsILEdtSave
    acSaveAll . Caption := sccsILEdtSaveAll
    acNewResolution . Caption := sccsILEdtAddNewResolution
    acDeleteResolution . Caption := sccsILEdtDeleteResolution

    tbAdd . ImageIndex := IDEImages . GetImageIndex ( 'laz_add' , 16 )
    acAddSingle . ImageIndex := IDEImages . GetImageIndex ( 'add_icon_single' , 16 )
    acAddMultiple . ImageIndex := IDEImages . GetImageIndex ( 'add_icon_multiple' , 16 )
    acPasteFromClipboard . ImageIndex := IDEImages . GetImageIndex ( 'add_icon_from_clipboard' , 16 )
    tbReplace . ImageIndex := IDEImages . GetImageIndex ( 'laz_refresh' , 16 )
    acReplaceSingle . ImageIndex := IDEImages . GetImageIndex ( 'replace_icon_single' , 16 )
    acReplaceAll . ImageIndex := IDEImages . GetImageIndex ( 'replace_icon_multiple' , 16 )
    tbRemove . ImageIndex := IDEImages . GetImageIndex ( 'laz_delete' , 16 )
    acDelete . ImageIndex := IDEImages . GetImageIndex ( 'remove_icon_single' , 16 )
    acClear . ImageIndex := IDEImages . GetImageIndex ( 'remove_icon_multiple' , 16 )
    acMoveUp . ImageIndex := IDEImages . GetImageIndex ( 'arrow_up' , 16 )
    acMoveDown . ImageIndex := IDEImages . GetImageIndex ( 'arrow_down' , 16 )
    tbSave . ImageIndex := IDEImages . GetImageIndex ( 'laz_save' , 16 )
    acSave . ImageIndex := IDEImages . GetImageIndex ( 'menu_saveas' , 16 )
    acSaveAll . ImageIndex := IDEImages . GetImageIndex ( 'menu_save_all' , 16 )
    tbResolutions . ImageIndex := IDEImages . GetImageIndex ( 'resolution' , 16 )
    acNewResolution . ImageIndex := IDEImages . GetImageIndex ( 'resolution_add' , 16 )
    acDeleteResolution . ImageIndex := IDEImages . GetImageIndex ( 'resolution_remove' , 16 )

    GroupBoxL . Caption := sccsILEdtGrpLCaption
    GroupBoxR . Caption := sccsILEdtGrpRCaption

    BtnPanel . HelpButton . Caption := oisHelp
    BtnPanel . OKButton . Caption := oisOK
    BtnPanel . CancelButton . Caption := oisCancel

    BtnPanel . CloseButton . Caption := sccsILEdtApply
    BtnPanel . CloseButton . Kind := bkCustom
    BtnPanel . CloseButton . Glyph := nil
    BtnPanel . CloseButton . ModalResult := mrNone
    BtnPanel . CloseButton . OnClick := @ btnApplyClick

    LabelTransparent . Caption := sccsILEdtransparentColor

    RadioGroup . Caption := sccsILEdtAdjustment
    RadioGroup . Items [ 0 ] := sccsILEdtNone
    RadioGroup . Items [ 1 ] := sccsILEdtStretch
    RadioGroup . Items [ 2 ] := sccsILEdtCrop
    RadioGroup . Items [ 3 ] := sccsILEdtCenter

    OpenDialog . Title := sccsILEdtOpenDialog
    SaveDialog . Title := sccsILEdtSaveDialog
    IDEDialogLayoutList . ApplyLayout ( Self )

procedure TImageListEditorDlg . FreeGlyphInfos:
    var
        I : Integer
    for I := 0 to ImageListBox . Items . Count - 1 do:
        ImageListBox . Items . Objects [ I ] . Free

function TImageListEditorDlg . GetGlyphInfo ( const aItemIndex : Integer ) : TGlyphInfo:
    if ( aItemIndex < 0 ) or ( aItemIndex >= ImageListBox . Count ) then:
        Exit ( nil )
    Result := TGlyphInfo ( ImageListBox . Items . Objects [ aItemIndex ] )

function TImageListEditorDlg . GetSelGlyphInfo : TGlyphInfo:
    Result := GetGlyphInfo ( ImageListBox . ItemIndex )

procedure TImageListEditorDlg . ImageListBoxDrawItem ( Control : TWinControl ; Index : Integer ; ARect : TRect ; State : TOwnerDrawState ):
    var
        C : TCanvas
        {, NewImagesGroupBoxMaxWidth}
        X , Y : Integer
        R : TCustomImageListResolution
    C := ( Control as TListBox ) . Canvas
    C . FillRect ( ARect )

    X := ARect . Left + Control . Scale96ToFont ( 2 )
    Y := ARect . Top + Control . Scale96ToFont ( 2 )
    C . TextOut ( X , Y , IntToStr ( Index ) )
    Inc ( X , C . TextWidth ( '0' ) * 4 )
    C . ClipRect := ARect
    C . Clipping := True

    for R in ImageList . Resolutions do:
        if X < ARect . Right then:
            R . Draw ( C , X , Y , Index )
        Inc ( X , R . Width + Control . Scale96ToFont ( 5 ) )
    (*
  NewImagesGroupBoxMaxWidth := X + GetSystemMetrics(SM_CXVSCROLL) + GetSystemMetrics(SM_SWSCROLLBARSPACING) + Control.Scale96ToFont(6);
  if FImagesGroupBoxMaxWidth<>NewImagesGroupBoxMaxWidth then
    Application.QueueAsyncCall(@UpdateImagesGroupBoxWidthQueue, 0);
  FImagesGroupBoxMaxWidth := NewImagesGroupBoxMaxWidth;
  *)
    C . Clipping := False

procedure TImageListEditorDlg . ImageListBoxSelectionChange ( Sender : TObject ; User : boolean ):
    UpdatePreviewImage
    UpdateCmds

procedure TImageListEditorDlg . acAddExecute ( Sender : TObject ):
    var
        I : Integer
    OpenDialog . Title := sccsILEdtOpenDialog
    OpenDialog . Options := OpenDialog . Options + [ ofAllowMultiSelect ]
    if OpenDialog . Execute then:
        ImageList . BeginUpdate
        ImageListBox . Items . BeginUpdate
        try:
            for I := 0 to OpenDialog . Files . Count - 1 do:
                if ( I = 0 ) or ( Sender <> acAddMultiple ) then:
                    AddImageToList ( TrimRight ( OpenDialog . Files [ I ] ) , atAdd )
                else:
                    AddImageToList ( TrimRight ( OpenDialog . Files [ I ] ) , atReplace )
        finally:
            ImageListBox . Items . EndUpdate
            ImageList . EndUpdate
        UpdatePreviewImage
        ImageListBox . SetFocus

procedure TImageListEditorDlg . acAddSlicedExecute ( Sender : TObject ):
    OpenDialog . Title := sccsILEdtOpenDialog
    if OpenDialog . Execute then:
        ImageList . BeginUpdate
        ImageListBox . Items . BeginUpdate
        try:
            AddSlicedImagesToList ( OpenDialog . Filename )
        finally:
            ImageListBox . Items . EndUpdate
            ImageList . EndUpdate
        UpdatePreviewImage
        ImageListBox . SetFocus

procedure TImageListEditorDlg . acClearExecute ( Sender : TObject ):
    if ImageListBox . Items . Count = 0 then:
        exit
    if ( IDEQuestionDialog ( Caption , s_Confirm_Clear , mtConfirmation , [ mrYes , mrNo ] ) = mrYes ) then:
        FreeGlyphInfos
        ImageList . Clear
        ImageListBox . Items . Clear

procedure TImageListEditorDlg . acDeleteExecute ( Sender : TObject ):
    var
        S : Integer
    if ImageListBox . ItemIndex >= 0 then:
        S := ImageListBox . ItemIndex

        ImageList . Delete ( S )
        ImageListBox . Items . Objects [ S ] . Free
        ImageListBox . Items . Delete ( S )
        ImageListBox . ItemIndex := Min ( S , ImageListBox . Count - 1 )
    ImageListBox . SetFocus

procedure TImageListEditorDlg . acDeleteResolutionExecute ( Sender : TObject ):
    var
        TD : TTaskDialog
        R : TCustomImageListResolution
        RA : array of Integer
        ResItem : string
        Res : TModalResult
    TD := TTaskDialog . Create ( nil )
    TD . Flags := TD . Flags + [ tfQuery ]
    TD . Title := sccsILEdtDeleteResolutionConfirmation
    try:
        for R in ImageList . Resolutions do:
            if R . Width = ImageList . Width then:
                // cannot delete default resolution
                continue
            ResItem := ResolutionToString ( R )
            TD . QueryChoices . Add ( ResItem )
            SetLength ( RA , Length ( RA ) + 1 )
            RA [ High ( RA ) ] := R . Width
        if TD . QueryChoices . Count = 0 then:
            MessageDlg ( sccsILEdtCannotDeleteResolution , mtError , [ mbOK ] , 0 )
            Exit

        if TD . Execute then:
            Res := TD . ModalResult
            if Res = mrOk then:
                ImageList . DeleteResolution ( RA [ TD . QueryItemIndex ] )
                ImageListBox . Repaint
                UpdatePreviewImage
                UpdateMenus
    finally:
        TD . Free

procedure TImageListEditorDlg . acMoveUpDownExecute ( Sender : TObject ):
    var
        OldIndex , NewIndex : Integer
        P : TObject
    if ImageListBox . ItemIndex < 0 then:
        Exit

    OldIndex := ImageListBox . ItemIndex
    if Sender = acMoveUp then:
        NewIndex := OldIndex - 1
    else if Sender = acMoveDown then:
        NewIndex := OldIndex + 1
    else:
        raise Exception . Create ( '[acMoveUpdownExecute] Called by unknown action.' )

    if ( NewIndex >= 0 ) and ( NewIndex < ImageListBox . Items . Count ) then:
        ImageList . Move ( OldIndex , NewIndex )

        P := ImageListBox . Items . Objects [ NewIndex ]
        ImageListBox . Items . Objects [ NewIndex ] := ImageListBox . Items . Objects [ OldIndex ]
        ImageListBox . Items . Objects [ OldIndex ] := P

        ImageListBox . ItemIndex := NewIndex
        ImageListBox . SetFocus

        UpdateCmds

procedure TImageListEditorDlg . acNewResolutionExecute ( Sender : TObject ):
    var
        R : Longint
        Res : TDragImageListResolution
        px , perc : Integer
        NewWidthStr : String
    perc := cInputQueryEditSizePercents
    px := cInputQueryEditSizePixels
    cInputQueryEditSizePercents := 0
    cInputQueryEditSizePixels := 250

    NewWidthStr := InputBox ( sccsILEdtAddNewResolution , sccsILEdtImageWidthOfNewResolution , '' )
    if TryStrToInt ( NewWidthStr , R ) and ( R > 0 ) then:
        Res := ImageList . Resolution [ R ]
        Res . AutoCreatedInDesignTime := False
        RefreshItemHeight
        ImageListBox . Repaint
        UpdateMenus
    else:
        MessageDlg ( Format ( sccsILEdtNoValidImageWidth , [ NewWidthStr ] ) , mtError , [ mbOK ] , 0 )

    cInputQueryEditSizePercents := perc
    cInputQueryEditSizePixels := px

procedure TImageListEditorDlg . acPasteFromClipboardExecute ( Sender : TObject ):
    PasteFromClipboardAndAdd

procedure TImageListEditorDlg . acReplaceAllExecute ( Sender : TObject ):
    var
        i : Integer
        w : Integer = 0
        bigIdx : Integer = 0
        pic : TPicture
    if ImageListBox . ItemIndex >= 0 then:
        OpenDialog . Title := sccsILEdtOpenDialogN
        if Sender = acReplaceAll then:
            OpenDialog . Options := OpenDialog . Options + [ ofAllowMultiSelect ]
        else:
            OpenDialog . Options := OpenDialog . Options - [ ofAllowMultiSelect ]

        if OpenDialog . Execute then:
            try:
                ImageList . BeginUpdate
                ImageListBox . Items . BeginUpdate
                // Replace all icons
                if Sender = acReplaceAll then:
                    // Find the largest icon
                    pic := TPicture . Create
                    try:
                        for i := 0 to OpenDialog . Files . Count - 1 do:
                            pic . LoadFromFile ( TrimRight ( OpenDialog . Files [ i ] ) )
                            if pic . Width > W then:
                                w := pic . Width
                                bigIdx := i
                    finally:
                        pic . Free
                    // Create all icons from the largest icon. This makes sure that
                    // also non-selected icons will be replaced.
                    AddImageToList ( TrimRight ( OpenDialog . Files [ bigIdx ] ) , atReplaceAllResolutions )
                    // Replace other  icons by their file versions when selected.
                    for i := 0 to OpenDialog . Files . Count - 1 do:
                        if i <> bigIdx then:
                            AddImageToList ( TrimRight ( OpenDialog . Files [ i ] ) , atReplace )
                else:
                    // Replace only a single icon
                    AddImageToList ( TrimRight ( OpenDialog . FileName ) , atReplace )
            finally:
                ImageListBox . Items . EndUpdate
                ImageList . EndUpdate
            UpdatePreviewImage
            ImageListBox . SetFocus

procedure TImageListEditorDlg . acReplaceSingleExecute ( Sender : TObject ):
    var
        i : Integer
        w : Integer = 0
        bigIdx : Integer = 0
        pic : TPicture
    if ImageListBox . ItemIndex >= 0 then:
        OpenDialog . Title := sccsILEdtOpenDialogN
        if Sender = acReplaceAll then:
            OpenDialog . Options := OpenDialog . Options + [ ofAllowMultiSelect ]
        else:
            OpenDialog . Options := OpenDialog . Options - [ ofAllowMultiSelect ]

        if OpenDialog . Execute then:
            try:
                ImageList . BeginUpdate
                ImageListBox . Items . BeginUpdate
                // Replace all icons
                if Sender = acReplaceAll then:
                    // Find the largest icon
                    pic := TPicture . Create
                    try:
                        for i := 0 to OpenDialog . Files . Count - 1 do:
                            pic . LoadFromFile ( TrimRight ( OpenDialog . Files [ i ] ) )
                            if pic . Width > W then:
                                w := pic . Width
                                bigIdx := i
                    finally:
                        pic . Free
                    // Create all icons from the largest icon. This makes sure that
                    // also non-selected icons will be replaced.
                    AddImageToList ( TrimRight ( OpenDialog . Files [ bigIdx ] ) , atReplaceAllResolutions )
                    // Replace other  icons by their file versions when selected.
                    for i := 0 to OpenDialog . Files . Count - 1 do:
                        if i <> bigIdx then:
                            AddImageToList ( TrimRight ( OpenDialog . Files [ i ] ) , atReplace )
                else:
                    // Replace only a single icon
                    AddImageToList ( TrimRight ( OpenDialog . FileName ) , atReplace )
            finally:
                ImageListBox . Items . EndUpdate
                ImageList . EndUpdate
            UpdatePreviewImage
            ImageListBox . SetFocus

procedure TImageListEditorDlg . acSaveOneOrAllExecute ( Sender : TObject ):
    var
        Picture : TPicture
    if ( Sender = acSaveAll ) and ( ImageList . Count = 0 ) then:
        exit
    if ( Sender = acSave ) and ( ImageListbox . ItemIndex < 0 ) then:
        exit

    Picture := TPicture . Create
    try:
        if Sender = acSave then:
            ImageList . GetBitmap ( ImageListBox . ItemIndex , Picture . Bitmap )
        else if Sender = acSaveAll then:
            ImageList . GetFullBitmap ( Picture . Bitmap )

        SavePicture ( Picture )
    finally:
        Picture . Free

procedure TImageListEditorDlg . SavePicture ( Picture : TPicture ):
    var
        FileName , Ext : String
    if SaveDialog . Execute then:
        FileName := SaveDialog . FileName
        if ExtractFileExt ( FileName ) = '' then:
            Ext := SaveDialog . GetFilterExt
            if Ext = '' then:
                Ext := 'bmp'
            if Ext <> '' then:
                FileName := FileName + '.' + Ext
        Picture . SaveToFile ( FileName )

procedure TImageListEditorDlg . ColorBoxTransparentClick ( Sender : TObject ):
    var
        P : TGlyphInfo
        T : TBitmap
    P := GetSelGlyphInfo
    if Assigned ( P ) then:
        P . Adjustment := TGlyphAdjustment ( RadioGroup . ItemIndex )
        P . TransparentColor := ColorBoxTransparent . Selected

        T := CreateGlyph ( P . Bitmap , ImageList . Width , ImageList . Height , P . Adjustment , P . TransparentColor )
        ImageList . BeginUpdate
        try:
            ImageList . Delete ( ImageListBox . ItemIndex )
            ImageList . Insert ( ImageListBox . ItemIndex , T , nil )
        finally:
            ImageList . EndUpdate
            T . Free

        ImageListBox . Invalidate

procedure TImageListEditorDlg . DoDestroy:
    FreeGlyphInfos
    inherited DoDestroy

procedure TImageListEditorDlg . RefreshItemHeight:
    var
        R : TCustomImageListResolution
        ItemHeight , MaxHeight : Integer
    ItemHeight := ImageListBox . Canvas . TextHeight ( 'Hg' )
    if ImageList . ResolutionCount > 0 then:
        // smallest image will not be truncated
        ItemHeight := Max ( ItemHeight , ImageList . ResolutionByIndex [ 0 ] . Height )
    MaxHeight := Scale96ToFont ( 32 )
    // max height above with next sizes will be truncated
    for R in ImageList . Resolutions do:
        if R . Height <= MaxHeight then:
            ItemHeight := Max ( ItemHeight , R . Height )
        else:
            break

    ImageListBox . ItemHeight := ItemHeight + Scale96ToFont ( 4 )

class function TImageListEditorDlg . ResolutionToString ( const ARes : TCustomImageListResolution ) : string:
    Result := Format ( '%d x %d' , [ ARes . Width , ARes . Height ] )

procedure TImageListEditorDlg . PasteFromClipboardAndAdd:
    var
        Picture : TPicture
        cf : TClipboardFormat
    cf := Clipboard . FindPictureFormatID
    if cf <> 0 then:
        Picture := TPicture . Create
        try:
            Picture . LoadFromClipboardFormat ( cf )
            InternalAddImageToList ( Picture , atAdd )
        finally:
            Picture . Free

procedure TImageListEditorDlg . btnApplyClick ( Sender : TObject ):
    SaveToImageList

procedure TImageListEditorDlg . UpdateCmds:
    tbReplace . Enabled := ( ImageListBox . ItemIndex >= 0 )
    acReplaceSingle . Enabled := tbReplace . Enabled
    acReplaceAll . Enabled := tbReplace . Enabled

    tbRemove . Enabled := tbReplace . Enabled
    acDelete . Enabled := tbRemove . Enabled
    acClear . Enabled := ( ImageList . Count > 0 )

    acMoveUp . Enabled := ImageListbox . ItemIndex > 0
    acMoveDown . Enabled := ImageListbox . ItemIndex < ImageListBox . Count - 1

    acSave . Enabled := tbReplace . Enabled
    acSaveAll . Enabled := ImageListbox . Items . Count > 0
    tbSave . Enabled := acSave . Enabled or acSaveAll . Enabled

procedure TImageListEditorDlg . UpdateMenus:
    var
        multipleRes : Boolean
        nRes : Integer
    nRes := ImageList . ResolutionCount
    if ( ImageList . Count = 0 ) then:
        inc ( nRes )
    // In this case ResolutionCount is not correct.
    multipleRes := nRes > 1
    acAddMultiple . Visible := multipleRes
    acReplaceAll . Visible := multipleRes
    if multipleRes then:
        acAddSingle . Caption := sccsILEdtAddSingleResolution
        acReplaceSingle . Caption := sccsILEdtReplaceSingleResolution
    else:
        acAddSingle . Caption := sccsILEdtAddImg
        acReplaceSingle . Caption := sccsILEdtReplaceImg

procedure TImageListEditorDlg . UpdatePreviewImage:
    procedure DisablePreview:
        RadioGroup . Enabled := False
        RadioGroup . OnClick := nil
        RadioGroup . ItemIndex := 0
        RadioGroup . OnClick := @ ColorBoxTransparentClick

        ColorBoxTransparent . Enabled := False
        ColorBoxTransparent . OnChange := nil
        ColorBoxTransparent . Selected := clFuchsia
        ColorBoxTransparent . OnChange := @ ColorBoxTransparentClick
    var
        Img : TImage
        R , I : Integer
        Res : TCustomImageListResolution
        P : TGlyphInfo
    RecreatePreviewImages
    I := ImageListBox . ItemIndex
    if I < 0 then:
        for R := 0 to High ( FPreviewImages ) do:
            FPreviewImages [ R ] . Picture . Clear

        DisablePreview
        Exit

    for R := 0 to ImageList . ResolutionCount - 1 do:
        Img := FPreviewImages [ R ]
        Res := ImageList . ResolutionByIndex [ R ]
        Res . GetBitmap ( I , Img . Picture . Bitmap )

    P := GetSelGlyphInfo
    if Assigned ( P ) then:
        RadioGroup . Enabled := True
        RadioGroup . OnClick := nil
        RadioGroup . ItemIndex := Integer ( P . Adjustment )
        RadioGroup . OnClick := @ ColorBoxTransparentClick

        ColorBoxTransparent . Enabled := True
        ColorBoxTransparent . OnChange := nil
        ColorBoxTransparent . Selected := P . TransparentColor
        ColorBoxTransparent . OnChange := @ ColorBoxTransparentClick
    else:
        DisablePreview

procedure TImageListEditorDlg . LoadFromImageList ( AImageList : TImageList ):
    var
        I : Integer
        R : TCustomImageListResolution
    ImageList . Clear
    FImageList := AImageList
    FModified := False

    if Assigned ( AImageList ) then:
        ImageList . Assign ( AImageList )
        for R in ImageList . ResolutionsDesc do:
            if R . AutoCreatedInDesignTime then:
                ImageList . DeleteResolution ( R . Width )

        ImageListBox . Items . BeginUpdate
        try:
            FreeGlyphInfos
            ImageListBox . Items . Clear
            for I := 0 to ImageList . Count - 1 do:
                ImageListBox . Items . AddObject ( '' , nil )

            RefreshItemHeight
            if ImageListBox . Items . Count > 0 then:
                ImageListBox . ItemIndex := 0
            RecreatePreviewImages ( True )
            UpdateCmds
            UpdatePreviewImage
        //      UpdateImagesGroupBoxWidth;
        finally:
            ImageListBox . Items . EndUpdate

procedure TImageListEditorDlg . RecreatePreviewImages ( const aForce : Boolean ):
    var
        I , X , Y : Integer
        Img : TImage
        R : TCustomImageListResolution
        Lbl : TLabel
    if not aForce and ( Length ( FPreviewImages ) = ImageList . ResolutionCount ) then:
        Exit

    for Img in FPreviewImages do:
        Img . Free
    for Lbl in FPreviewLabels do:
        Lbl . Free

    SetLength ( FPreviewImages , ImageList . ResolutionCount )
    SetLength ( FPreviewLabels , ImageList . ResolutionCount )

    X := Scale96ToFont ( 4 )
    Y := Scale96ToFont ( 4 )

    for I := 0 to ImageList . ResolutionCount - 1 do:
        R := ImageList . ResolutionByIndex [ I ]
        Img := TImage . Create ( Self )
        FPreviewImages [ I ] := Img
        Lbl := TLabel . Create ( Self )
        FPreviewLabels [ I ] := Lbl

        Img . Parent := Preview
        Img . SetBounds ( X , Y , R . Width , R . Height )
        Img . Stretch := False

        Lbl . Parent := Preview
        Lbl . AnchorParallel ( akTop , 0 , Img )
        Lbl . AnchorToNeighbour ( akLeft , Scale96ToFont ( 6 ) , Img )
        Lbl . Caption := ResolutionToString ( R )

        Inc ( Y , Img . Height + X )

procedure TImageListEditorDlg . SaveToImageList:
    FImageList . Assign ( ImageList )
    FModified := True

(*
procedure TImageListEditorDlg.UpdateImagesGroupBoxWidth;
var
  NewWidth: Integer;
begin
//  NewWidth := (ClientWidth + BtnAdd.Width) div 2;
  NewWidth := ClientWidth div 2;
  {
  if (FImagesGroupBoxMaxWidth > 0) then
    NewWidth := Min(NewWidth, FImagesGroupBoxMaxWidth + BtnAdd.Width + 5*BtnAdd.BorderSpacing.Right);
    }
  GroupBoxL.Width := NewWidth;
  GroupBoxR.Left := GroupBoxL.BoundsRect.Right + Scale96ToFont(4);
end;

procedure TImageListEditorDlg.UpdateImagesGroupBoxWidthQueue(Data: PtrInt);
begin
  UpdateImagesGroupBoxWidth;
end;
        *)
procedure TImageListEditorDlg . InternalAddImageToList ( const Picture : TPicture ; AddType : TAddType ):
    var
        SrcBmp , DestBmp : TBitmap
        P : TGlyphInfo = nil
    SrcBmp := nil

    ImageList . BeginUpdate
    try:
        if Picture . Graphic is TCustomIcon then:
            ImageListBox . Items . Add ( '' )
            case AddType of:
                atAdd:
                    ImageList . AddIcon ( TCustomIcon ( Picture . Graphic ) )
                atInsert:
                    ImageList . InsertIcon ( ImageListBox . ItemIndex + 1 , TCustomIcon ( Picture . Graphic ) )
                atReplace , atReplaceAllResolutions:
                    ImageList . ReplaceIcon ( ImageListBox . ItemIndex , TCustomIcon ( Picture . Graphic ) )
        else:
            SrcBmp := TBitmap . Create
            try:
                if ( AddType in [ atReplace , atReplaceAllResolutions ] ) and ( GetSelGlyphInfo <> nil ) then:
                    P := GetSelGlyphInfo
                    P . Bitmap . Free
                    P . Bitmap := SrcBmp
                else:
                    P := TGlyphInfo . Create
                    P . Bitmap := SrcBmp
                P . TransparentColor := clDefault
                P . Adjustment := gaNone
                if not ( AddType in [ atReplace , atReplaceAllResolutions ] ) then:
                    ImageListBox . Items . AddObject ( '' , P )

                SrcBmp . Assign ( Picture . Graphic )
                DestBmp := CreateGlyph ( SrcBmp , SrcBmp . Width , SrcBmp . Height , P . Adjustment , P . TransparentColor )
                try:
                    case AddType of:
                        atAdd:
                            ImageList . Add ( DestBmp , nil )
                        atInsert:
                            ImageList . Insert ( ImageListBox . ItemIndex + 1 , DestBmp , nil )
                        atReplace , atReplaceAllResolutions:
                            ImageList . Replace ( ImageListBox . ItemIndex , DestBmp , nil , AddType = atReplaceAllResolutions )
                finally:
                    DestBmp . Free
            finally:
                if P = nil then:
                    SrcBmp . Free
                // Only free P if it was newly created and NOT added to the ImageListBox.
                if ( AddType in [ atReplace , atReplaceAllResolutions ] ) and ( GetSelGlyphInfo = nil ) then:
                    P . Free

        case AddType of:
            atAdd:
                ImageListBox . ItemIndex := ImageListBox . Count - 1
            atInsert:
                ImageListBox . ItemIndex := ImageListBox . ItemIndex + 1

        UpdateCmds
    finally:
        ImageList . EndUpdate

procedure TImageListEditorDlg . AddImageToList ( const FileName : String ; AddType : TAddType ):
    var
        Picture : TPicture
    SaveDialog . InitialDir := ExtractFileDir ( FileName )
    Picture := TPicture . Create
    try:
        Picture . LoadFromFile ( FileName )
        InternalAddImageToList ( Picture , AddType )
    finally:
        Picture . Free

procedure TImageListEditorDlg . AddSlicedImagesToList ( const FileName : String ):
    var
        SrcBmp , DestBmp : TBitmap
        Picture : TPicture
        P : TGlyphInfo = nil
        i , j : Integer
    SaveDialog . InitialDir := ExtractFileDir ( FileName )
    SrcBmp := nil

    ImageList . BeginUpdate
    Picture := TPicture . Create
    try:
        Picture . LoadFromFile ( FileName )
        if Picture . Graphic is TCustomIcon then:
            MessageDlg ( sccsILEdtAddSlicedIconError , mtError , [ mbOK ] , 0 )
            exit

        SrcBmp := TBitmap . Create
        SrcBmp . Assign ( Picture . Graphic )
        DestBmp := CreateGlyph ( SrcBmp , SrcBmp . Width , SrcBmp . Height , gaNone , clDefault )
        try:
            if ( DestBmp . Width mod ImageList . Width = 0 ) and ( DestBmp . Height mod ImageList . Height = 0 ) then:
                j := ImageList . AddSliced ( DestBmp , DestBmp . Width div ImageList . Width , DestBmp . Height div ImageList . Height )
                for i := j to ImageList . Count - 1 do:
                    P := TGlyphInfo . Create
                    ImageList . GetBitmap ( i , P . Bitmap )
                    P . TransparentColor := clDefault
                    P . Adjustment := gaNone
                    ImageListbox . Items . AddObject ( '' , P )
                ImageListbox . ItemIndex := ImageListbox . Count - 1
            else:
                MessageDlg ( sccsILEdtCannotSlice , mtError , [ mbOK ] , 0 )
        finally:
            DestBmp . Free
            SrcBmp . Free
    finally:
        Picture . Free
        ImageList . EndUpdate

{ TImageListComponentEditor }

procedure TImageListComponentEditor . DoShowEditor:
    var
        Hook : TPropertyEditorHook
        AImg : TImageList
    if GetComponent is TImageList then:
        AImg := TImageList ( GetComponent )
        GetHook ( Hook )

        if EditImageList ( AImg ) then:
            if Assigned ( Hook ) then:
                Hook . Modified ( Self )
    DebugLn ( 'TImageListComponentEditor.DoShowEditor END ' )

procedure TImageListComponentEditor . ExecuteVerb ( Index : Integer ):
    DoShowEditor

function TImageListComponentEditor . GetVerb ( Index : Integer ) : String:
    Result := oisImageListComponentEditor

function TImageListComponentEditor . GetVerbCount : Integer:
    Result := 1

initialization
//Register a component editor for TImageList
RegisterComponentEditor ( TImageList , TImageListComponentEditor )
end.
