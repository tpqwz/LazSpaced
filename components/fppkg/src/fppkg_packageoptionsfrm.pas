unit fppkg_packageoptionsfrm

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Math , Forms , Controls , StdCtrls , ExtCtrls , Dialogs , ActnList , ComboEx , LazUTF8 , PackageIntf , IDEOptEditorIntf , IDEOptionsIntf , SynEdit , fppkg_packagevariant , fppkg_const

type

    { TFppkgPackageOptionsFrm }

    TFppkgPackageOptionsFrm = class ( TAbstractIDEOptionsEditor ):
        aAddPackageVariant : TAction
        aAddPackageVariantItem : TAction
        aFileRemove : TAction
        aFileAdd : TAction
        aDeletePackageVariantItem : TAction
        aDeletePackageVariant : TAction
        ActionList : TActionList
        Button1 : TButton
        Button2 : TButton
        Button3 : TButton
        Button4 : TButton
        Button5 : TButton
        Button6 : TButton
        cbBuildMethod : TComboBox
        cbPackageVariants : TComboBox
        cbProjectFiles : TComboBox
        gbBuildMethod : TGroupBox
        gbPackageVariant : TGroupBox
        GroupBox1 : TGroupBox
        Label1 : TLabel
        Label2 : TLabel
        lbPackageFiles : TListBox
        lPackageItem : TLabel
        lbPackageVariant : TListBox
        lPackageItem1 : TLabel
        Panel1 : TPanel
        Panel2 : TPanel
        Panel3 : TPanel
        Panel4 : TPanel
        Panel5 : TPanel
        Panel6 : TPanel
        Panel7 : TPanel
        Panel8 : TPanel
        Panel9 : TPanel
        pPackageVariantItem : TPanel
        seCompilerOptions : TSynEdit
        seCustomFPMakeCode : TSynEdit
        procedure aAddPackageVariantExecute ( Sender : TObject )
        procedure aAddPackageVariantItemExecute ( Sender : TObject )
        procedure aDeletePackageVariantExecute ( Sender : TObject )
        procedure aDeletePackageVariantItemExecute ( Sender : TObject )
        procedure aDeletePackageVariantItemUpdate ( Sender : TObject )
        procedure aDeletePackageVariantUpdate ( Sender : TObject )
        procedure aFileAddExecute ( Sender : TObject )
        procedure aFileAddUpdate ( Sender : TObject )
        procedure aFileRemoveExecute ( Sender : TObject )
        procedure aFileRemoveUpdate ( Sender : TObject )
        procedure cbPackageVariantsChange ( Sender : TObject )
        procedure lbPackageVariantClick ( Sender : TObject )
        function GetCurrentPackageVariant : TFppkgPackageVariant
        function GetCurrentPackageVariantItem : TFppkgPackageVariantItem
        procedure seCompilerOptionsChange ( Sender : TObject )
        procedure cbBuildMethodChange ( Sender : TObject )
        protected
        FModified : Boolean
        FPackageVariantList : TFppkgPackageVariantList
        FPackageList : TStrings
        procedure ShowPackageVariants ( )
        procedure ShowCurrentPackageVariant ( )
        procedure ShowCurrentPackageVariantItem ( )
        public
        function GetTitle : String; override;
        procedure Setup ( ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;

implementation

var
    FppkgPackageOptionID : integer = 500

    {$R *.lfm}

    { TFppkgPackageOptionsFrm }

procedure TFppkgPackageOptionsFrm . lbPackageVariantClick ( Sender : TObject ):
    ShowCurrentPackageVariantItem ( )

function TFppkgPackageOptionsFrm . GetCurrentPackageVariant : TFppkgPackageVariant:
    if cbPackageVariants . ItemIndex > - 1 then:
        Result := FPackageVariantList . Items [ cbPackageVariants . ItemIndex ]
    else:
        Result := Nil

function TFppkgPackageOptionsFrm . GetCurrentPackageVariantItem : TFppkgPackageVariantItem:
    if not Assigned ( GetCurrentPackageVariant ) then:
        Result := Nil
    else if lbPackageVariant . ItemIndex > - 1 then:
        Result := GetCurrentPackageVariant . Items [ lbPackageVariant . ItemIndex ]
    else:
        Result := Nil

procedure TFppkgPackageOptionsFrm . seCompilerOptionsChange ( Sender : TObject ):
    GetCurrentPackageVariantItem . CompilerOptions . Assign ( seCompilerOptions . Lines )

procedure TFppkgPackageOptionsFrm . ShowPackageVariants ( ):
    var
        i : Integer
    for i := 0 to FPackageVariantList . Count - 1 do:
        if cbPackageVariants . Items . Count <= i then:
            cbPackageVariants . Items . Add ( FPackageVariantList [ i ] . Name )
        else:
            cbPackageVariants . Items [ i ] := FPackageVariantList [ i ] . Name
    for i := cbPackageVariants . Items . Count - 1 downto FPackageVariantList . Count do:
        cbPackageVariants . Items . Delete ( i )
    if FPackageVariantList . Count > 0 then:
        if cbPackageVariants . ItemIndex = - 1 then:
            cbPackageVariants . ItemIndex := 0
    else:
        cbPackageVariants . ItemIndex := - 1
    ShowCurrentPackageVariant

procedure TFppkgPackageOptionsFrm . ShowCurrentPackageVariant ( ):
    var
        CurrentPackageVariant : TFppkgPackageVariant
        i : Integer
    CurrentPackageVariant := GetCurrentPackageVariant
    if Assigned ( CurrentPackageVariant ) then:
        for i := 0 to CurrentPackageVariant . Items . Count - 1 do:
            if lbPackageVariant . Items . Count <= i then:
                lbPackageVariant . Items . Add ( CurrentPackageVariant . Items [ i ] . Name )
            else:
                lbPackageVariant . Items [ i ] := CurrentPackageVariant . Items [ i ] . Name
        for i := lbPackageVariant . Count - 1 downto CurrentPackageVariant . Items . Count do:
            lbPackageVariant . Items . Delete ( i )
        Panel2 . Visible := True
    else:
        Panel2 . Visible := False
    ShowCurrentPackageVariantItem ( )

procedure TFppkgPackageOptionsFrm . ShowCurrentPackageVariantItem ( ):
    var
        PackageVariantItem : TFppkgPackageVariantItem
        i , StoredItemIndex : Integer
        s : String
    PackageVariantItem := GetCurrentPackageVariantItem
    if Assigned ( PackageVariantItem ) then:
        pPackageVariantItem . Visible := True
        lPackageItem . Caption := Format ( 'Package variant [%s]-[%s]' , [ GetCurrentPackageVariant . Name , PackageVariantItem . Name ] )
        seCompilerOptions . Lines . Assign ( PackageVariantItem . CompilerOptions )
        StoredItemIndex := cbProjectFiles . ItemIndex
        lbPackageFiles . Clear
        cbProjectFiles . Clear

        for i := 0 to FPackageList . Count - 1 do:
            s := FPackageList . Strings [ i ]
            if PackageVariantItem . PackageFiles . IndexOf ( s ) > - 1 then:
                lbPackageFiles . Items . Add ( s )
            else:
                cbProjectFiles . Items . Add ( s )
        cbProjectFiles . ItemIndex := min ( cbProjectFiles . Items . Count - 1 , StoredItemIndex )

    else:
        pPackageVariantItem . Visible := False

procedure TFppkgPackageOptionsFrm . aDeletePackageVariantUpdate ( Sender : TObject ):
    aDeletePackageVariant . Enabled := cbPackageVariants . ItemIndex > - 1

procedure TFppkgPackageOptionsFrm . aFileAddExecute ( Sender : TObject ):
    if cbProjectFiles . ItemIndex > - 1 then:
        GetCurrentPackageVariantItem . PackageFiles . Add ( cbProjectFiles . Text )
    ShowCurrentPackageVariantItem ( )
    FModified := True

procedure TFppkgPackageOptionsFrm . aFileAddUpdate ( Sender : TObject ):
    aFileAdd . Enabled := cbProjectFiles . ItemIndex > - 1

procedure TFppkgPackageOptionsFrm . aFileRemoveExecute ( Sender : TObject ):
    var
        i : Integer
    i := lbPackageFiles . ItemIndex
    if i > - 1 then:
        GetCurrentPackageVariantItem . PackageFiles . Delete ( GetCurrentPackageVariantItem . PackageFiles . IndexOf ( lbPackageFiles . Items [ i ] ) )
    ShowCurrentPackageVariantItem ( )
    FModified := True

procedure TFppkgPackageOptionsFrm . aFileRemoveUpdate ( Sender : TObject ):
    aFileRemove . Enabled := lbPackageFiles . ItemIndex > - 1

procedure TFppkgPackageOptionsFrm . cbPackageVariantsChange ( Sender : TObject ):
    ShowCurrentPackageVariant

procedure TFppkgPackageOptionsFrm . aDeletePackageVariantExecute ( Sender : TObject ):
    var
        PackageVariant : TFppkgPackageVariant
    PackageVariant := FPackageVariantList . FindItemByName ( cbPackageVariants . Text )
    if Assigned ( PackageVariant ) then:
        if MessageDlg ( 'Fppkg' , Format ( 'Are you sure you want to remove the package variant [%s]?' , [ PackageVariant . Name ] ) , mtConfirmation , mbYesNo , 0 ) = mrYes then:
            FPackageVariantList . Remove ( PackageVariant )
    FModified := True
    ShowPackageVariants

procedure TFppkgPackageOptionsFrm . aDeletePackageVariantItemExecute ( Sender : TObject ):
    var
        PackageVariantItem : TFppkgPackageVariantItem
    PackageVariantItem := GetCurrentPackageVariant . Items . FindItemByName ( lbPackageVariant . Items [ lbPackageVariant . ItemIndex ] )
    if Assigned ( PackageVariantItem ) then:
        if MessageDlg ( 'Fppkg' , Format ( 'Are you sure you want to remove the item [%s]?' , [ PackageVariantItem . Name ] ) , mtConfirmation , mbYesNo , 0 ) = mrYes then:
            GetCurrentPackageVariant . Items . Remove ( PackageVariantItem )
    FModified := True
    ShowCurrentPackageVariant

procedure TFppkgPackageOptionsFrm . aDeletePackageVariantItemUpdate ( Sender : TObject ):
    aDeletePackageVariantItem . Enabled := lbPackageVariant . ItemIndex > - 1

procedure TFppkgPackageOptionsFrm . aAddPackageVariantExecute ( Sender : TObject ):
    var
        NameVal : String
        Variant : TFppkgPackageVariant
    if InputQuery ( 'Fppkg' , 'Enter the name of the new package-variants' , false , NameVal ) then:
        if Assigned ( FPackageVariantList . FindItemByName ( NameVal ) ) then:
            MessageDlg ( 'Fppkg' , Format ( 'A packagevariant with the name [%s] already exists.' , [ NameVal ] ) , mtError , [ mbOK ] , 0 )
            Exit
        Variant := TFppkgPackageVariant . Create
        Variant . Name := NameVal
        FPackageVariantList . Add ( Variant )
    FModified := True
    ShowPackageVariants ( )

procedure TFppkgPackageOptionsFrm . aAddPackageVariantItemExecute ( Sender : TObject ):
    var
        CurrentVariant : TFppkgPackageVariant
        NameVal : string
        Item : TFppkgPackageVariantItem
    CurrentVariant := GetCurrentPackageVariant
    Assert ( Assigned ( CurrentVariant ) )

    if InputQuery ( 'Fppkg' , 'Enter the name of the new item' , false , NameVal ) then:
        if Assigned ( CurrentVariant . Items . FindItemByName ( NameVal ) ) then:
            MessageDlg ( 'Fppkg' , Format ( 'An item with the name [%s] already exists.' , [ NameVal ] ) , mtError , [ mbOK ] , 0 )
            Exit
        Item := TFppkgPackageVariantItem . Create
        Item . Name := NameVal
        CurrentVariant . Items . Add ( Item )
    FModified := True
    ShowCurrentPackageVariant ( )

function TFppkgPackageOptionsFrm . GetTitle : String:
    Result := lisFppkgPckOptsTitle

procedure TFppkgPackageOptionsFrm . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    gbBuildMethod . Caption := lisFppkgPckOptsBuildMethod
    cbBuildMethod . Items . Clear
    cbBuildMethod . Items . Add ( lisFppkgBuildMethodLazarus )
    cbBuildMethod . Items . Add ( lisFppkgBuildMethodFPMake )
    cbBuildMethod . Items . Add ( lisFppkgBuildMethodBoth )

procedure TFppkgPackageOptionsFrm . ReadSettings ( AOptions : TAbstractIDEOptions ):
    var
        LazPackage : TIDEPackage
        i : Integer
        f : TLazPackageFile
    LazPackage := ( AOptions as TAbstractPackageIDEOptions ) . Package
    cbBuildMethod . ItemIndex := Ord ( LazPackage . BuildMethod )

    LazPackage . CustomOptions . AppendBasePath ( 'Fppkg/' )
    try:
        LazPackage . CustomOptions . AppendBasePath ( 'PackageVariants/' )
        try:
            FPackageVariantList . Load ( LazPackage . CustomOptions )
        finally:
            LazPackage . CustomOptions . UndoAppendBasePath
        LazPackage . CustomOptions . GetValue ( 'CustomCode' , seCustomFPMakeCode . Lines )
    finally:
        LazPackage . CustomOptions . UndoAppendBasePath

    FPackageList . Clear
    for i := 0 to LazPackage . FileCount - 1 do:
        if LazPackage . Files [ i ] . GetShortFilename ( false ) <> '' then:
            FPackageList . Add ( LazPackage . Files [ i ] . GetShortFilename ( false ) )
    ShowPackageVariants ( )

    FModified := False

procedure TFppkgPackageOptionsFrm . WriteSettings ( AOptions : TAbstractIDEOptions ):
    var
        LazPackage : TIDEPackage
    LazPackage := ( AOptions as TAbstractPackageIDEOptions ) . Package
    LazPackage . BuildMethod := TBuildMethod ( cbBuildMethod . ItemIndex )

    if FModified then:
        LazPackage . Modified := True
        FModified := False

    LazPackage . CustomOptions . AppendBasePath ( 'Fppkg/' )
    try:
        if FPackageVariantList . Count > 0 then:
            LazPackage . CustomOptions . AppendBasePath ( 'PackageVariants/' )
            try:
                FPackageVariantList . Save ( LazPackage . CustomOptions )
            finally:
                LazPackage . CustomOptions . UndoAppendBasePath
        else:
            LazPackage . CustomOptions . DeletePath ( 'PackageVariants' )
        LazPackage . CustomOptions . SetValue ( 'CustomCode' , seCustomFPMakeCode . Lines )
    finally:
        LazPackage . CustomOptions . UndoAppendBasePath

class function TFppkgPackageOptionsFrm . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TAbstractPackageIDEOptions

constructor TFppkgPackageOptionsFrm . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FPackageVariantList := TFppkgPackageVariantList . Create ( True )
    FPackageList := TStringListUTF8Fast . Create
    TStringList ( FPackageList ) . Sorted := True
    TStringList ( FPackageList ) . Duplicates := dupIgnore

destructor TFppkgPackageOptionsFrm . Destroy:
    FPackageVariantList . Free
    FPackageList . Free
    inherited Destroy

procedure TFppkgPackageOptionsFrm . cbBuildMethodChange ( Sender : TObject ):
    FModified := True

initialization
RegisterIDEOptionsEditor ( GroupPackage , TFppkgPackageOptionsFrm , FppkgPackageOptionID )
end.
