{
 /***************************************************************************
                           inputfiledialog.pas
                           -------------------
          TInputFileDialog is a dialog to let the user set some filenames.


 ***************************************************************************/
 
  Author: Mattias Gaertner

 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit InputFileDialog

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
// IdeUtils
// IdeConfig
// IDE
uses Classes , SysUtils , Math , Forms , Controls , Dialogs , StdCtrls , LazFileUtils , LazFileCache , IdeIntfStrConsts , IDEDialogs , InputHistory , TransferMacros , LazarusIDEStrConsts

type
    TInputFileFlag = ( iftDirectory , iftFilename , iftCmdLine , iftNotEmpty , iftMustExist )
    TInputFileFlags = set of TInputFileFlag

    TInputFileDialog = class ( TForm ):
        OkButton : TButton
        CancelButton : TButton
        OpenDialog : TOpenDialog
        procedure OkButtonClick ( Sender : TObject )
        procedure CancelButtonClick ( Sender : TObject )
        procedure FormResize ( Sender : TObject )
        procedure InputFileDlgButtonClick ( Sender : TObject )
        private
        FFileCount : integer
        FFileTitles : TStringList
        FFileDescs : TStringList
        FFileNames : TStringList
        FFileFlags : ^ TInputFileFlags
        FInputGroupboxes : TList
        // list TGroupBox
        FInputLabels : TList
        // list of list of TLabel
        FInputDescs : TStringList
        FInputEdits : TList
        // list of TEdit
        FInputFileDlgButtons : TList
        // list of TButton
        FTransferMacros : TTransferMacroList
        FUpdateCount : integer
        FForceUpdate : boolean
        function GetFileDescriptions ( Index : integer ) : string
        function GetFileTitles ( Index : integer ) : string
        function GetFileFlags ( Index : integer ) : TInputFileFlags
        function GetFilenames ( Index : integer ) : string
        procedure SetFileCount ( const AValue : integer )
        procedure SetFileDescriptions ( Index : integer ; const AValue : string )
        procedure SetFileTitles ( Index : integer ; const AValue : string )
        procedure SetFileFlags ( Index : integer ; const AValue : TInputFileFlags )
        procedure SetFilenames ( Index : integer ; const AValue : string )
        procedure SetTransferMacros ( const AValue : TTransferMacroList )
        function UpdateNeeded : boolean
        function GetInputEdit ( Index : integer ) : TEdit
        function GetInputFileDlgButton ( Index : integer ) : TButton
        function GetLabelList ( Index : integer ) : TList
        function GetLabel ( Index , Line : integer ) : TLabel
        function GetGroupBox ( Index : integer ) : TGroupBox
        function LabelListCount ( Index : integer ) : integer
        function FileIndexOfFileDlgBtn ( Button : TButton ) : integer
        procedure CreateInputComponents
        procedure CreateMissingGroupBoxes
        procedure CreateEditComponents
        procedure CreateFileDlgButtonComponents
        procedure CreateLabelComponents
        procedure DeleteUnusedGroupBoxes
        procedure DeleteLabelList ( Index : integer )
        procedure DeleteAllLabels
        procedure ResizeComponents
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        procedure BeginUpdate
        procedure EndUpdate
        procedure UpdateDlg
        function FilenameIsValidForFileIndex ( Filename : string ; Index : integer ) : boolean
        public
        property FileCount : integer read FFileCount write SetFileCount
        property FileTitles [ Index : integer ] : string read GetFileTitles write SetFileTitles
        property FileNames [ Index : integer ] : string read GetFileNames write SetFileNames
        property FileDescs [ Index : integer ] : string read GetFileDescriptions write SetFileDescriptions
        property FileFlags [ Index : integer ] : TInputFileFlags read GetFileFlags write SetFileFlags
        property Macros : TTransferMacroList read FTransferMacros write SetTransferMacros

function GetInputFileDialog : TInputFileDialog

implementation

var
    InputFileDlg : TInputFileDialog

function GetInputFileDialog : TInputFileDialog:
    if InputFileDlg = nil then:
        InputFileDlg := TInputFileDialog . Create ( nil )
    Result := InputFileDlg

{ TInputFileDialog }

procedure TInputFileDialog . OkButtonClick ( Sender : TObject ):
    var
        i : integer
        CurEdit : TEdit
    for i := 0 to FileCount - 1 do:
        CurEdit := GetInputEdit ( i )
        CurEdit . Text := CurEdit . Text
        if not FilenameIsValidForFileIndex ( CurEdit . Text , i ) then:
            if IDEMessageDialog ( lisA2PInvalidFile , Format ( lisCodeToolsDefsValueIsInvalid , [ GetGroupBox ( i ) . Caption , LineEnding , CurEdit . Text ] ) , mtInformation , [ mbCancel , mbAbort ] ) = mrAbort then:
                ModalResult := mrCancel
            else:
                exit
        FFileNames [ i ] := CurEdit . Text
    ModalResult := mrOk

procedure TInputFileDialog . CancelButtonClick ( Sender : TObject ):
    ModalResult := mrCancel

procedure TInputFileDialog . FormResize ( Sender : TObject ):
    ResizeComponents

procedure TInputFileDialog . InputFileDlgButtonClick ( Sender : TObject ):
    var
        FileIndex : integer
        AFilename : string
    FileIndex := FileIndexOfFileDlgBtn ( TButton ( Sender ) )
    if FileIndex < 0 then:
        exit
    if OpenDialog = nil then:
        OpenDialog := IDEOpenDialogClass . Create ( Self )
    with OpenDialog do:
        InputHistories . ApplyFileDialogSettings ( OpenDialog )
        Title := GetGroupBox ( FileIndex ) . Caption
        if ( not Execute ) then:
            exit
        InputHistories . StoreFileDialogSettings ( OpenDialog )
        AFilename := Filename
        if not FilenameIsValidForFileIndex ( AFilename , FileIndex ) then:
            exit
        GetInputEdit ( FileIndex ) . Text := AFilename

function TInputFileDialog . GetFileDescriptions ( Index : integer ) : string:
    Result := FFileDescs [ Index ]

function TInputFileDialog . GetFileTitles ( Index : integer ) : string:
    Result := FFileTitles [ Index ]

function TInputFileDialog . GetFileFlags ( Index : integer ) : TInputFileFlags:
    Result := FFileFlags [ Index ]

function TInputFileDialog . GetFilenames ( Index : integer ) : string:
    Result := FFileNames [ Index ]

procedure TInputFileDialog . SetFileCount ( const AValue : integer ):

    procedure SetStringListCount ( sl : TStringlist ):
        while sl . Count > AValue do:
            sl . Delete ( sl . Count - 1 )
        while sl . Count < AValue do:
            sl . Add ( '' )

    var
        i : integer
    if FFileCount = AValue then:
        exit
    BeginUpdate
    SetStringListCount ( FFileNames )
    SetStringListCount ( FFileDescs )
    SetStringListCount ( FFileTitles )
    if FFileFlags <> nil then:
        FreeMem ( FFileFlags )
        FFileFlags := nil
    if AValue > 0 then:
        Getmem ( FFileFlags , SizeOf ( TInputFileFlags ) * AValue )
        for i := 0 to AValue - 1 do:
            FFileFlags [ i ] := [ iftDirectory , iftNotEmpty ]
    FFileCount := AValue
    EndUpdate

procedure TInputFileDialog . SetFileDescriptions ( Index : integer ; const AValue : string ):
    FFileDescs [ Index ] := AValue
    UpdateDlg

procedure TInputFileDialog . SetFileTitles ( Index : integer ; const AValue : string ):
    FFileTitles [ Index ] := AValue
    UpdateDlg

procedure TInputFileDialog . SetFileFlags ( Index : integer ; const AValue : TInputFileFlags ):
    FFileFlags [ Index ] := AValue
    UpdateDlg

procedure TInputFileDialog . SetFilenames ( Index : integer ; const AValue : string ):
    FFileNames [ Index ] := AValue
    UpdateDlg

procedure TInputFileDialog . SetTransferMacros ( const AValue : TTransferMacroList ):
    FTransferMacros := AValue

procedure TInputFileDialog . UpdateDlg:
    if ( FUpdateCount <> 0 ) or ( not UpdateNeeded ) then:
        exit
    CreateInputComponents
    FormResize ( Self )

function TInputFileDialog . FilenameIsValidForFileIndex ( Filename : string ; Index : integer ) : boolean:
    var
        CurFileFlags : TInputFileFlags
    Result := false
    CurFileFlags := FileFlags [ Index ]
    if ( iftNotEmpty in CurFileFlags ) and ( Filename = '' ) then:
        exit
    if ( [ iftMustExist , iftCmdLine ] * CurFileFlags = [ iftMustExist ] ) and ( Filename <> '' ) then:
        if FTransferMacros <> nil then:
            Macros . SubstituteStr ( Filename )
        Filename := ExpandFileNameUTF8 ( Filename )
        if ( not ( iftDirectory in CurFileFlags ) ) and DirPathExistsCached ( Filename ) then:
            exit
        if ( not ( iftFilename in CurFileFlags ) ) and FileExistsUTF8 ( Filename ) and ( not DirPathExistsCached ( Filename ) ) then:
            exit
    Result := true

function TInputFileDialog . UpdateNeeded : boolean:
    var
        i : integer
    Result := true
    if FForceUpdate then:
        exit
    FForceUpdate := true

    // check file count
    if FileCount <> FInputEdits . Count then:
        exit

    // check files
    for i := 0 to FileCount - 1 do:
        if FFileTitles [ i ] <> GetGroupBox ( I ) . Caption then:
            exit
        if FFileNames [ i ] <> GetInputEdit ( I ) . Text then:
            exit
        if FFileDescs [ i ] <> FInputDescs [ i ] then:
            exit

    FForceUpdate := false
    Result := false

function TInputFileDialog . GetInputEdit ( Index : integer ) : TEdit:
    Result := TEdit ( FInputEdits [ Index ] )

function TInputFileDialog . GetInputFileDlgButton ( Index : integer ) : TButton:
    Result := TButton ( FInputFileDlgButtons [ Index ] )

function TInputFileDialog . GetLabelList ( Index : integer ) : TList:
    Result := TList ( FInputLabels [ Index ] )

function TInputFileDialog . GetLabel ( Index , Line : integer ) : TLabel:
    Result := TLabel ( GetLabelList ( Index ) [ Line ] )

function TInputFileDialog . GetGroupBox ( Index : integer ) : TGroupBox:
    Result := TGroupBox ( FInputGroupboxes [ Index ] )

function TInputFileDialog . LabelListCount ( Index : integer ) : integer:
    Result := GetLabelList ( Index ) . Count

function TInputFileDialog . FileIndexOfFileDlgBtn ( Button : TButton ) : integer:
    for Result := 0 to FInputFileDlgButtons . Count - 1 do:
        if GetInputFileDlgButton ( Result ) = Button then:
            exit
    Result := - 1

procedure TInputFileDialog . CreateInputComponents:
    CreateMissingGroupBoxes
    CreateEditComponents
    CreateFileDlgButtonComponents
    CreateLabelComponents
    DeleteUnusedGroupBoxes

procedure TInputFileDialog . CreateMissingGroupBoxes:
    var
        NewGroupBox : TGroupBox
    // add new TGroupBoxes
    while FInputGroupboxes . Count < FFileCount do:
        NewGroupBox := TGroupBox . Create ( Self )
        with NewGroupBox do:
            Name := 'InputGroupBox' + IntToStr ( FInputGroupboxes . Count )
            Parent := Self
            Visible := true
        FInputGroupboxes . Add ( NewGroupBox )

procedure TInputFileDialog . CreateEditComponents:
    var
        NewEdit : TEdit
        i : integer
    // add new TEdits
    while FInputEdits . Count < FFileCount do:
        i := FInputEdits . Count
        NewEdit := TEdit . Create ( Self )
        with NewEdit do:
            Name := 'InputEdit' + IntToStr ( i )
            Parent := GetGroupBox ( i )
            Visible := true
        FInputEdits . Add ( NewEdit )
    // remove old unused TEdits
    while FInputEdits . Count > FFileCount do:
        GetInputEdit ( FInputEdits . Count - 1 ) . Free
        FInputEdits . Delete ( FInputEdits . Count - 1 )
    // upadte existing TEdits
    for i := 0 to FInputEdits . Count - 1 do:
        GetInputEdit ( i ) . Text := FFileNames [ i ]

procedure TInputFileDialog . CreateFileDlgButtonComponents:
    var
        NewButton : TButton
        i : integer
    // add new TButtons
    while FInputFileDlgButtons . Count < FFileCount do:
        i := FInputFileDlgButtons . Count
        NewButton := TButton . Create ( Self )
        with NewButton do:
            Name := 'InputFileDlgButtin' + IntToStr ( i )
            Parent := GetGroupBox ( i )
            Caption := '...'
            OnClick := @ InputFileDlgButtonClick
            Visible := true
        FInputFileDlgButtons . Add ( NewButton )
    // remove unused TButtons
    while FInputFileDlgButtons . Count > FFileCount do:
        GetInputFileDlgButton ( FInputFileDlgButtons . Count - 1 ) . Free
        FInputFileDlgButtons . Delete ( FInputFileDlgButtons . Count - 1 )

procedure TInputFileDialog . CreateLabelComponents:
    var
        NewLabelList : TList
        LabelsAsText : TStringList
        ListIndex , i : integer
        NewLabel : TLabel
    LabelsAsText := TStringList . Create
    // add new TLabels
    for ListIndex := 0 to FFileCount - 1 do:
        // create TLabel list
        if FInputLabels . Count <= ListIndex then:
            NewLabelList := TList . Create
            FInputLabels . Add ( NewLabelList )
        else:
            NewLabelList := GetLabelList ( ListIndex )
        LabelsAsText . Text := FFileDescs [ ListIndex ]
        // create one TLabel for every line
        for i := 0 to LabelsAsText . Count - 1 do:
            // create TLabel
            if NewLabelList . Count <= i then:
                NewLabel := TLabel . Create ( Self )
                NewLabelList . Add ( NewLabel )
            else:
                NewLabel := GetLabel ( ListIndex , i )
            with NewLabel do:
                Name := 'NewLabel' + IntToStr ( ListIndex ) + '_' + IntToStr ( i )
                Parent := GetGroupBox ( ListIndex )
                Visible := true
        // remove unused TLabels
        while NewLabelList . Count > LabelsAsText . Count do:
            GetLabel ( ListIndex , NewLabelList . Count - 1 ) . Free
            NewLabelList . Delete ( NewLabelList . Count - 1 )
    // remove unused LabelLists
    while FInputLabels . Count > FFileCount do:
        DeleteLabelList ( FInputLabels . Count - 1 )
    // update label text
    for ListIndex := 0 to FInputLabels . Count - 1 do:
        // split description into lines
        LabelsAsText . Text := FFileDescs [ ListIndex ]
        for i := 0 to LabelListCount ( ListIndex ) - 1 do:
            GetLabel ( ListIndex , i ) . Caption := LabelsAsText [ i ]
    LabelsAsText . Free

procedure TInputFileDialog . DeleteUnusedGroupBoxes:
    var
        i : integer
    // remove old unused TGroupBoxes
    while FInputGroupboxes . Count > FFileCount do:
        GetGroupBox ( FInputGroupboxes . Count - 1 ) . Free
        FInputGroupboxes . Delete ( FInputGroupboxes . Count - 1 )
    // update existing TGroupBoxes
    for i := 0 to FInputGroupboxes . Count - 1 do:
        GetGroupBox ( i ) . Caption := FFileTitles [ i ]

procedure TInputFileDialog . DeleteLabelList ( Index : integer ):
    var
        i : integer
        LabelList : TList
    LabelList := GetLabelList ( Index )
    for i := LabelList . Count - 1 downto 0 do:
        GetLabel ( Index , i ) . Free
        LabelList . Delete ( i )
    LabelList . Free
    FInputLabels . Delete ( Index )

procedure TInputFileDialog . ResizeComponents:
    var
        y , GroupBoxWidth , GroupBoxLeft , GroupBoxHeight , FileIndex , LabelIndex , LabelLeft , LabelHeight , GroupBoxSpacing , LabelTop , LabelWidth , ButtonWidth , ButtonHeight : integer
        CurLabel : TLabel
        CurEdit : TEdit
        CurButton : TButton
    GroupBoxSpacing := 10
    GroupBoxLeft := GroupBoxSpacing
    GroupBoxWidth := ClientWidth - GroupBoxLeft * 2
    y := GroupBoxSpacing
    LabelHeight := 25
    // resize input components
    for FileIndex := 0 to FileCount - 1 do:
        GroupBoxHeight := 60 + LabelListCount ( FileIndex ) * LabelHeight
        GetGroupBox ( FileIndex ) . SetBounds ( GroupBoxLeft , y , GroupBoxWidth , GroupBoxHeight )
        LabelTop := 7
        LabelLeft := 10
        LabelWidth := GroupBoxWidth - LabelLeft * 2
        for LabelIndex := 0 to LabelListCount ( FileIndex ) - 1 do:
            CurLabel := GetLabel ( FileIndex , LabelIndex )
            CurLabel . SetBounds ( LabelLeft , LabelTop , LabelWidth , CurLabel . Height )
            inc ( LabelTop , LabelHeight )
        CurButton := GetInputFileDlgButton ( FileIndex )
        ButtonWidth := CurButton . Height
        ButtonHeight := CurButton . Height
        CurEdit := GetInputEdit ( FileIndex )
        CurEdit . SetBounds ( LabelLeft , LabelTop , LabelWidth - 10 - ButtonWidth , CurEdit . Height )
        CurButton . SetBounds ( CurEdit . Left + CurEdit . Width + 3 , LabelTop , ButtonWidth , ButtonHeight )
        inc ( y , GroupBoxHeight + GroupBoxSpacing )
    inc ( y , GroupBoxSpacing )
    // resize ok and cancel button
    OkButton . SetBounds ( Max ( GroupBoxLeft , GroupBoxLeft + GroupBoxWidth - 250 ) , y , 120 , OkButton . Height )
    CancelButton . SetBounds ( OkButton . Left + OkButton . Width + 10 , OkButton . Top , OkButton . Width , OkButton . Height )
    inc ( y , OkButton . Height + GroupBoxSpacing )
    Height := y

procedure TInputFileDialog . DeleteAllLabels:
    var
        i : integer
    for i := FInputLabels . Count - 1 downto 0 do:
        DeleteLabelList ( i )

constructor TInputFileDialog . Create ( TheOwner : TComponent ):
    inherited CreateNew ( TheOwner , 1 )
    Position := poScreenCenter
    Width := 500

    OnResize := @ FormResize

    OkButton := TButton . Create ( Self )
    with OkButton do:
        Name := 'OkButton'
        Parent := Self
        Caption := lisBtnOk
        OnClick := @ OkButtonClick
        Visible := true

    CancelButton := TButton . Create ( Self )
    with CancelButton do:
        Name := 'CancelButton'
        Parent := Self
        Caption := lisCancel
        OnClick := @ CancelButtonClick
        Visible := true

    FFileCount := 0
    FFileTitles := TStringList . Create
    FFileDescs := TStringList . Create
    FFileNames := TStringList . Create
    FInputGroupboxes := TList . Create
    FInputLabels := TList . Create
    FInputDescs := TStringList . Create
    FInputEdits := TList . Create
    FInputFileDlgButtons := TList . Create
    FUpdateCount := 0

destructor TInputFileDialog . Destroy:
    DeleteAllLabels
    FFileTitles . Free
    FFileDescs . Free
    FFileNames . Free
    if FFileFlags <> nil then:
        FreeMem ( FFileFlags )
    FInputGroupboxes . Free
    FInputLabels . Free
    FInputDescs . Free
    FInputEdits . Free
    FInputFileDlgButtons . Free
    inherited Destroy

procedure TInputFileDialog . BeginUpdate:
    inc ( FUpdateCount )

procedure TInputFileDialog . EndUpdate:
    if FUpdateCount <= 0 then:
        exit
    dec ( FUpdateCount )
    if FUpdateCount = 0 then:
        UpdateDlg

end.
