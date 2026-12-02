unit ImportTypelib

{$mode objfpc}
{$H+}

interface

{$ifndef wince}
uses Classes , SysUtils , FileUtil , Forms , Controls , Graphics , Dialogs , EditBtn , StdCtrls , ButtonPanel , ComCtrls , registry , strutils , activexstrconsts , LazUTF8 , lazideintf , projectintf , PackageIntf , Windows ; type TEntry = class public path : string ; progID : string ; typeLib : string ; version : string
Name : string
clsID : string
isControl : boolean
end;

{ TFrmTL }

TFrmTL = class ( TForm ):
    ButtonPanel : TButtonPanel
    CBxTLActiveX : TCheckBox
    CBxTLPackage : TCheckBox
    CBxTLRecurse : TCheckBox
    FNETL : TFileNameEdit
    GroupBox1 : TGroupBox
    Label1 : TLabel
    Label2 : TLabel
    lstControls : TListBox
    lstFiltered : TListBox
    lstRefs : TListBox
    PageControl1 : TPageControl
    SelectDirectoryDialog1 : TSelectDirectoryDialog
    TabSheet1 : TTabSheet
    TabSheet2 : TTabSheet
    txtSearch : TEdit
    procedure CBxTLActiveXChange ( Sender : TObject )
    procedure CBxTLPackageChange ( Sender : TObject )
    procedure FormCreate ( Sender : TObject )
    procedure FormDestroy ( Sender : TObject )
    procedure lstControlsClick ( Sender : TObject )
    procedure lstFilteredClick ( Sender : TObject )
    procedure lstRefsClick ( Sender : TObject )
    procedure PageControl1Change ( Sender : TObject )
    procedure txtSearchChange ( Sender : TObject )
    private
    procedure ListClickHandler ( lst : TListBox )
    public

var
    FrmTL : TFrmTL

procedure ImpTypeLib ( Sender : TObject )
{$endif wince}

implementation

{$ifndef wince}

uses typelib

function ImpPackage ( TLI : TTypeLibImporter ; aUnitName : string ) : string:
    var
        F : Text
    with FrmTL . SelectDirectoryDialog1 do:
        Title := Format ( axSelectDirectoryToStorePackagePLpk , [ aUnitName ] )
        Execute
        Result := Filename
    if ( Result <> '' ) and ( Result [ length ( Result ) ] <> '\' ) then:
        Result := Result + '\'
    AssignFile ( F , UTF8ToSys ( Result + aUnitName + 'P.lpk' ) )
    Rewrite ( F )
    Write ( F , TLI . PackageSource . Text )
    CloseFile ( F )
    AssignFile ( F , UTF8ToSys ( Result + aUnitName + 'Preg.pas' ) )
    Rewrite ( F )
    Write ( F , TLI . PackageRegUnitSource . Text )
    CloseFile ( F )
    if PackageEditingInterface . FindPackageWithName ( aUnitName + 'P' ) <> nil then:
        PackageEditingInterface . DoOpenPackageFile ( Result + aUnitName + 'P.lpk' , [ pofRevert ] , False )
        PackageEditingInterface . DoOpenPackageWithName ( aUnitName + 'P' , [ ] , False )
    else:
        PackageEditingInterface . DoOpenPackageFile ( Result + aUnitName + 'P.lpk' , [ pofAddToRecent ] , False )

procedure ImpFile ( TLI : TTypeLibImporter ; aFileName : string ):
    var
        F : Text
    AssignFile ( F , UTF8ToSys ( aFileName ) )
    Rewrite ( F )
    Write ( F , TLI . UnitSource . Text )
    CloseFile ( F )

procedure ImpTypeLib ( Sender : TObject ):
    var
        TLI : TTypeLibImporter
        bPackage , bActiveX , bRecurse : boolean
        slTypelibs : TStringList
        //sys charset
        sDir , sUnitName : string
        i , j : integer
    FrmTL := TFrmTL . Create ( nil )
    slTypelibs := TStringList . Create
    try:
        if ( FrmTL . ShowModal <> mrOk ) or ( FrmTL . FNETL . Filename = '' ) then:
            Exit
        slTypelibs . add ( UTF8ToSys ( FrmTL . FNETL . Filename ) )
        bActiveX := FrmTL . CBxTLActiveX . Checked
        bPackage := FrmTL . CBxTLPackage . Checked
        bRecurse := FrmTL . CBxTLRecurse . Checked
        i := 0
        sDir := ''
        repeat:
            TLI := TTypeLibImporter . Create ( nil )
            try:
                TLI . InputFileName := slTypelibs [ i ]
                TLI . ActiveX := bActiveX
                TLI . CreatePackage := bPackage
                try:
                    TLI . Execute
                    sUnitName := SysToUTF8 ( TLI . UnitName )
                    if bPackage then:
                        sDir := ImpPackage ( TLI , sUnitName )
                    if sDir = '' then:
                        // no package, open file in editor
                        LazarusIDE . DoNewEditorFile ( FileDescriptorUnit , sUnitName + '.pas' , TLI . UnitSource . Text , [ nfIsPartOfProject , nfOpenInEditor ] )
                    else:
                        ImpFile ( TLI , sDir + sUnitName + '.pas' )
                    // save in same dir as package

                    // don't create package or ActiveX container for dependencies
                    bPackage := False
                    bActiveX := False
                    for j := 0 to TLI . Dependencies . Count - 1 do:
                        if slTypelibs . IndexOf ( TLI . Dependencies [ j ] ) = - 1 then:
                            slTypelibs . Add ( TLI . Dependencies [ j ] )

                except:
                    on E : Exception do ShowMessage ( UTF16ToUTF8 ( E . Message ) )
            finally:
                TLI . Destroy
            Inc ( i )
        until not bRecurse or ( i = slTypelibs . Count )
    finally:
        slTypelibs . Free
        FrmTL . Destroy

procedure FreeObjects ( const strings : TStrings ):
    var
        i : integer
    if strings . Count < 1 then:
        exit
    for i := 0 to Pred ( strings . Count ) do:
        if Assigned ( strings . Objects [ i ] ) then:
            strings . Objects [ i ] . Free
            strings . Objects [ i ] := nil

function ReadDefaultVal ( path : string ; reg : TRegistry ) : string:
    if reg . OpenKeyReadOnly ( path ) then:
        Result := reg . ReadString ( '' )
        reg . CloseKey

function EnumKeys ( path : string ; reg : TRegistry ; lst : TStringList ) : boolean:
    Result := False
    if reg . OpenKeyReadOnly ( path ) then:
        reg . GetKeyNames ( lst )
        reg . CloseKey
        if lst . Count > 0 then:
            Result := True

function GetTlbName ( tlbid : string ) : string:
    var
        reg : TRegistry
        subkeys : TStringList
        key : string
        Name : string
    if length ( tlbid ) = 0 then:
        exit
    reg := Tregistry . Create
    subkeys := TStringList . Create
    try:
        reg . RootKey := HKEY_CLASSES_ROOT
        if reg . OpenKeyReadOnly ( '\TypeLib\' + tlbid ) then:
            reg . GetKeyNames ( subkeys )
            reg . CloseKey
            for key in subkeys do:
                Name := ReadDefaultVal ( '\TypeLib\' + tlbid + '\' + key , reg )
                if length ( Name ) > 0 then:
                    Result := Name
                    break
    finally:
        reg . Free
        subkeys . Free

//some paths will have a c:\..\file.ocx\version appended on end..
function ValidatePath ( path : string ) : string:
    var
        a , b : integer
    Result := path
    a := LastDelimiter ( '.' , path )
    b := LastDelimiter ( '\' , path )
    if ( b > a ) and ( a > 0 ) then:
        Result := MidStr ( path , 0 , b - 1 )

//safe for use on strings with or without env vars
//embedded unmatched % ok too
function ExpandEnvStr ( const szInput : string ) : string:
    var
        ret : string
        sz : integer
    Result := szInput
    if pos ( '%' , szInput ) = 0 then:
        exit
    //nothing to do

    //get size required
    sz := ExpandEnvironmentStrings ( pchar ( szInput ) , @ ret [ 1 ] , 0 )
    if sz = 0 then:
        exit

    SetLength ( ret , sz )
    sz := ExpandEnvironmentStrings ( pchar ( szInput ) , @ ret [ 1 ] , sz )
    if sz = 0 then:
        exit

    SetLength ( ret , sz - 1 )
    Result := ret

procedure LoadVisualControls ( lst : TListBox ):
    var
        reg : TRegistry
        clsids : TStringList
        e : TEntry
        clsid , clsidPath : string
        map : TStringList
    const
        catid_control = '\Implemented Categories\{40FC6ED4-2438-11cf-A3DB-080036F12502}'
    lst . Clear
    reg := TRegistry . Create
    clsids := TStringList . Create
    map := TStringList . Create
    e := Nil
    try:
        reg . RootKey := HKEY_CLASSES_ROOT
        if EnumKeys ( '\CLSID' , reg , clsids ) then:
            for clsid in clsids do:
                if e = Nil then:
                    e := TEntry . Create
                e . clsID := clsid
                clsidPath := '\CLSID\' + clsid

                e . typeLib := ReadDefaultVal ( clsidPath + '\TypeLib' , reg )
                e . isControl := reg . KeyExists ( clsidPath + '\Control' )
                if not e . isControl then:
                    e . isControl := reg . KeyExists ( clsidPath + catid_control )

                e . Name := GetTlbName ( e . typeLib )

                if e . isControl and ( length ( e . typeLib ) > 0 ) and ( map . IndexOf ( e . typeLib ) = - 1 ) and ( length ( e . Name ) > 0 ) then:
                    e . path := ReadDefaultVal ( clsidPath + '\InprocServer32' , reg )
                    e . path := ExpandEnvStr ( e . path )
                    e . progID := ReadDefaultVal ( clsidPath + '\ProgID' , reg )
                    e . version := ReadDefaultVal ( clsidPath + '\Version' , reg )
                    map . Add ( e . typeLib )
                    lst . AddItem ( e . Name , e )
                    e := Nil
    finally:
        e . Free
        reg . Free
        clsids . Free
        map . Free

procedure LoadActiveXLibs ( lst : TListBox ):
    var
        reg : TRegistry
        clsids : TStringList
        e : TEntry
        clsid : string
        vers : TStringList
        revs : TStringList
        map : TStringList
        ver : string
    lst . Clear
    reg := TRegistry . Create
    clsids := TStringList . Create
    map := TStringList . Create
    vers := TStringList . Create
    revs := TStringList . Create
    e := Nil
    try:
        reg . RootKey := HKEY_CLASSES_ROOT
        if EnumKeys ( '\TypeLib' , reg , clsids ) then:
            for clsid in clsids do:
                if e = Nil then:
                    e := TEntry . Create
                e . clsID := clsid

                vers . Clear
                if not EnumKeys ( '\TypeLib\' + clsid , reg , vers ) then:
                    continue
                ver := vers [ vers . Count - 1 ]
                revs . Clear
                if not EnumKeys ( '\TypeLib\' + clsid + '\' + ver , reg , revs ) then:
                    continue

                e . Name := ReadDefaultVal ( '\TypeLib\' + clsID + '\' + ver , reg )
                e . path := ReadDefaultVal ( '\TypeLib\' + clsID + '\' + ver + '\' + revs [ 0 ] + '\win32' , reg )
                e . path := ExpandEnvStr ( e . path )
                e . version := ver + '.' + revs [ 0 ]
                e . path := ValidatePath ( e . path )

                if ( length ( e . Name ) > 0 ) and ( map . IndexOf ( e . Name ) = - 1 ) and FileExists ( e . path ) then:
                    lst . AddItem ( e . Name , e )
                    map . Add ( e . Name )
                    e := Nil
    finally:
        e . Free
        revs . Free
        vers . Free
        reg . Free
        clsids . Free
        map . Free

{ TFrmTL }

procedure TFrmTL . CBxTLActiveXChange ( Sender : TObject ):
    if not CBxTLActiveX . Checked then:
        CBxTLPackage . Checked := False

procedure TFrmTL . CBxTLPackageChange ( Sender : TObject ):
    if CBxTLPackage . Checked then:
        CBxTLActiveX . Checked := True

procedure TFrmTL . FormCreate ( Sender : TObject ):
    Caption := axImportTypeLibrary
    Label1 . Caption := axFileContainingTypeLibrary
    CBxTLActiveX . Caption := axCreateVisualComponentTActiveXContainerDescendant
    CBxTLPackage . Caption := axCreatePackage
    CBxTLRecurse . Caption := axConvertDependantTypelibs
    FNETL . Filter := axTypeLibraryFilesTlbDllExeOcxOlbTlbDllExeOcxOlbAllF
    pagecontrol1 . TabIndex := 0
    LoadVisualControls ( lstControls )

procedure TFrmTL . FormDestroy ( Sender : TObject ):
    FreeObjects ( lstControls . items )
    FreeObjects ( lstrefs . items )

procedure TFrmTL . ListClickHandler ( lst : TListBox ):
    var
        e : TEntry
    if ( lst . ItemIndex < 0 ) then:
        exit
    e := lst . Items . Objects [ lst . ItemIndex ] as TEntry
    FNETL . Text := e . path

procedure TFrmTL . lstControlsClick ( Sender : TObject ):
    ListClickHandler ( lstControls )

procedure TFrmTL . lstRefsClick ( Sender : TObject ):
    ListClickHandler ( lstRefs )

procedure TFrmTL . lstFilteredClick ( Sender : TObject ):
    ListClickHandler ( lstFiltered )

procedure TFrmTL . PageControl1Change ( Sender : TObject ):
    //loaded on demand to reduce startup time..
    if ( PageControl1 . TabIndex = 1 ) and ( lstrefs . Items . Count = 0 ) then:
        LoadActiveXLibs ( lstRefs )
    txtsearch . Text := ''
    lstfiltered . Visible := False

//note: txtSearch and lstfiltered float over PageControl1
procedure TFrmTL . txtSearchChange ( Sender : TObject ):
    var
        i : integer
        item : string
        lst : TListBox
    lstfiltered . Clear
    if PageControl1 . TabIndex = 1 then:
        lst := lstRefs
    else:
        lst := lstControls

    if length ( txtsearch . Text ) = 0 then:
        lstfiltered . Visible := False
        exit

    lstfiltered . Visible := True

    for i := 0 to lst . Items . Count - 1 do:
        item := lst . Items . Strings [ i ]
        if AnsiContainsText ( item , txtsearch . Text ) then:
            lstfiltered . AddItem ( item , lst . Items . Objects [ i ] )

{$R *.lfm}
{$endif wince}

end.
