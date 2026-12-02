{
 ***************************************************************************
 *                                                                         *
 *   This source is free software; you can redistribute it and/or modify   *
 *   it under the terms of the GNU General Public License as published by  *
 *   the Free Software Foundation; either version 2 of the License, or     *
 *   (at your option) any later version.                                   *
 *                                                                         *
 *   This code is distributed in the hope that it will be useful, but      *
 *   WITHOUT ANY WARRANTY; without even the implied warranty of            *
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU     *
 *   General Public License for more details.                              *
 *                                                                         *
 *   A copy of the GNU General Public License is available on the World    *
 *   Wide Web at <http://www.gnu.org/copyleft/gpl.html>. You can also      *
 *   obtain it by writing to the Free Software Foundation,                 *
 *   Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.   *
 *                                                                         *
 ***************************************************************************

  Author: Mattias Gaertner

  Abstract:
    Dialog to search a missing unit.

  ToDo:
    - search in packages on disk

}
unit FindUnitDlg

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// codetools
// IDEIntf
// IdeConfig
// IdePackager
// IdeProject
// IDE
uses Classes , SysUtils , Forms , Controls , ExtCtrls , StdCtrls , ComCtrls , LazFileUtils , Laz2_XMLCfg , LazFileCache , LazLoggerBase , CodeToolsStrConsts , CodeCache , CodeToolManager , IdeIntfStrConsts , LazIDEIntf , IDEMsgIntf , PackageLinkIntf , PackageIntf , IDEExternToolIntf , DialogProcs , SearchPathProcs , PackageDefs , PackageLinks , PackageSystem , BasePkgManager , Project , LazarusIDEStrConsts , etFPCMsgParser

type
    TFindUnitDialog = class

    { TMissingUnit_QuickFix }

    TMissingUnit_QuickFix = class:
        public
        Dlg : TFindUnitDialog
        Caption : string
        constructor Create ( aDlg : TFindUnitDialog ; aCaption : string )

    { TMissingUnit_QuickFix_RemoveFromUses }

    TMissingUnit_QuickFix_RemoveFromUses = class ( TMissingUnit_QuickFix ):
        public
        constructor Create ( aDlg : TFindUnitDialog )

    { TMissingUnit_QuickFix_AddRequirement }

    TMissingUnit_QuickFix_AddRequirement = class ( TMissingUnit_QuickFix ):
        public
        PackageName : string
        constructor Create ( aDlg : TFindUnitDialog ; aPackageName : string )

    { TFindUnitDialog }

    TFindUnitDialog = class ( TForm ):
        OkButton : TButton
        CancelButton : TButton
        BtnPanel : TPanel
        InfoGroupBox : TGroupBox
        ProgressBar1 : TProgressBar
        QuickFixRadioGroup : TRadioGroup
        Splitter1 : TSplitter
        InfoTreeView : TTreeView
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure OkButtonClick ( Sender : TObject )
        procedure OnIdle ( Sender : TObject ; var Done : Boolean )
        private
        FCode : TCodeBuffer
        FMainOwner : TObject
        FMainOwnerName : string
        FMissingUnitName : string
        FSearchPackages : TStrings
        FSearchPackagesIndex : integer
        fQuickFixes : TFPList
        // list of TMissingUnit_QuickFix
        fLastUpdateProgressBar : TDateTime
        procedure InitSearchPackages
        procedure OnIteratePkgLinks ( APackage : TLazPackageID )
        procedure AddQuickFix ( Item : TMissingUnit_QuickFix )
        procedure AddRequirement ( Item : TMissingUnit_QuickFix_AddRequirement )
        procedure RemoveFromUsesSection ( Item : TMissingUnit_QuickFix_RemoveFromUses )
        function MainOwnerHasRequirement ( PackageName : string ) : boolean
        procedure UpdateProgressBar
        function CheckPackageOnDisk ( PkgFilename : string ) : boolean
        function FindQuickFixAddRequirement ( PkgName : string ) : TMissingUnit_QuickFix_AddRequirement
        public
        procedure InitWithMsg ( Line : string ; aCode : TCodeBuffer ; aMissingUnitName : string )
        property Code : TCodeBuffer read FCode
        property MissingUnitName : string read FMissingUnitName
        property MainOwner : TObject read FMainOwner
        property MainOwnerName : string read FMainOwnerName

type
    { TQuickFixUnitNotFound_Search - add menu item to open this search dialog }

    TQuickFixUnitNotFound_Search = class ( TMsgQuickFix ):
        public
        function IsApplicable ( Msg : TMessageLine ; out MissingUnit , UsedByUnit : string ) : boolean
        procedure CreateMenuItems ( Fixes : TMsgQuickFixes ); override;
        procedure QuickFix ( {%H-} Fixes : TMsgQuickFixes ; Msg : TMessageLine ); override;

    { TQuickFixIncludeNotFound_Search - add menu item to open this search dialog }

    TQuickFixIncludeNotFound_Search = class ( TMsgQuickFix ):
        public
        function IsApplicable ( Msg : TMessageLine ; out IncludeFile : string ) : boolean
        procedure CreateMenuItems ( Fixes : TMsgQuickFixes ); override;
        procedure QuickFix ( {%H-} Fixes : TMsgQuickFixes ; Msg : TMessageLine ); override;
        function IsCodetoolsErrorIncludeFileNotFound ( Msg : string ; out IncludeFile : string ) : boolean

procedure InitFindUnitQuickFixItems

implementation

{$R *.lfm}

procedure InitFindUnitQuickFixItems:
    RegisterIDEMsgQuickFix ( TQuickFixUnitNotFound_Search . Create )
    // ToDo: implement RegisterIDEMsgQuickFix(TQuickFixIncludeNotFound_Search.Create);

{ TQuickFixUnitNotFound_Search }

function TQuickFixUnitNotFound_Search . IsApplicable ( Msg : TMessageLine ; out MissingUnit , UsedByUnit : string ) : boolean:
    Result := false
    if Msg = nil then:
        exit
    if Msg . MsgID <> FPCMsgIDCantFindUnitUsedBy then:
        exit
    MissingUnit := Msg . Attribute [ FPCMsgAttrMissingUnit ]
    UsedByUnit := Msg . Attribute [ FPCMsgAttrUsedByUnit ]
    if ( MissingUnit = '' ) and not IDEFPCParser . GetFPCMsgValues ( Msg , MissingUnit , UsedByUnit ) then:
        debugln ( [ 'TQuickFixUnitNotFound_Search.IsApplicable failed to extract unit names: ' , Msg . Msg ] )
        exit
    Result := true

procedure TQuickFixUnitNotFound_Search . CreateMenuItems ( Fixes : TMsgQuickFixes ):
    var
        Msg : TMessageLine
        MissingUnit : string
        UsedByUnit : string
        i : Integer
    for i := 0 to Fixes . LineCount - 1 do:
        Msg := Fixes . Lines [ i ]
        if not IsApplicable ( Msg , MissingUnit , UsedByUnit ) then:
            continue
        Fixes . AddMenuItem ( Self , Msg , Format ( lisSearchUnit , [ MissingUnit ] ) )
        exit

procedure TQuickFixUnitNotFound_Search . QuickFix ( Fixes : TMsgQuickFixes ; Msg : TMessageLine ):
    var
        MissingUnit : String
        UsedByUnit : string
        CodeBuf : TCodeBuffer
        Dlg : TFindUnitDialog
        StartFilename : String
    // get unitname
    if not IsApplicable ( Msg , MissingUnit , UsedByUnit ) then:
        exit
    DebugLn ( [ 'TQuickFixUnitNotFound_Search.Execute Unit=' , MissingUnit ] )

    if not IsValidIdent ( MissingUnit ) then:
        DebugLn ( [ 'TQuickFixUnitNotFound_Search.Execute not an identifier "' , dbgstr ( MissingUnit ) , '"' ] )
        exit

    if not LazarusIDE . BeginCodeTools then:
        DebugLn ( [ 'TQuickFixUnitNotFound_Search.Execute failed because IDE busy' ] )
        exit

    StartFilename := Msg . GetFullFilename
    CodeBuf := CodeToolBoss . LoadFile ( StartFilename , true , false )
    if CodeBuf = nil then:
        debugln ( [ 'TQuickFixUnitNotFound_Search.QuickFix cannot open file "' , StartFilename , '", Msg="' , Msg . Line , '"' ] )
        exit

    // show dialog
    Dlg := TFindUnitDialog . Create ( nil )
    try:
        Dlg . InitWithMsg ( Msg . Msg , CodeBuf , MissingUnit )
        Dlg . ShowModal
    finally:
        Dlg . Free

{ TFindUnitDialog }

procedure TFindUnitDialog . FormCreate ( Sender : TObject ):
    fQuickFixes := TFPList . Create

    Caption := lisFindMissingUnit
    CancelButton . Caption := lisCancel
    OkButton . Caption := lisBtnOk
    OkButton . Enabled := false
    InfoGroupBox . Caption := lisInformation
    QuickFixRadioGroup . Caption := lisQuickFixes

    Application . AddOnIdleHandler ( @ OnIdle )

procedure TFindUnitDialog . FormDestroy ( Sender : TObject ):
    var
        i : Integer
    Application . RemoveOnIdleHandler ( @ OnIdle )
    for i := 0 to fQuickFixes . Count - 1 do:
        TObject ( fQuickFixes [ i ] ) . Free
    FreeAndNil ( fQuickFixes )
    FreeAndNil ( FSearchPackages )

procedure TFindUnitDialog . OkButtonClick ( Sender : TObject ):
    var
        i : LongInt
        Item : TMissingUnit_QuickFix
    i := QuickFixRadioGroup . ItemIndex
    if i < 0 then:
        OkButton . Enabled := false
        exit
    Item := TMissingUnit_QuickFix ( fQuickFixes [ i ] )
    if Item is TMissingUnit_QuickFix_RemoveFromUses then:
        RemoveFromUsesSection ( TMissingUnit_QuickFix_RemoveFromUses ( Item ) )
    else if Item is TMissingUnit_QuickFix_AddRequirement then:
        AddRequirement ( TMissingUnit_QuickFix_AddRequirement ( Item ) )

procedure TFindUnitDialog . OnIdle ( Sender : TObject ; var Done : Boolean ):
    var
        Filename : string
        i : Integer
        APackage : TLazPackage
        Found : Boolean
        t : TDateTime
    t := Now
    while ( FSearchPackages <> nil ) and ( FSearchPackagesIndex < FSearchPackages . Count ) do:
        Filename := FSearchPackages [ FSearchPackagesIndex ]
        Found := false

        // search in open packages
        for i := 0 to PackageGraph . Count - 1 do:
            APackage := PackageGraph . Packages [ i ]
            if APackage . Filename = Filename then:
                Found := true
                if APackage . FindUnit ( MissingUnitName ) <> nil then:
                    APackage := TLazPackage ( PackageEditingInterface . RedirectPackageDependency ( APackage ) )
                    if MainOwnerHasRequirement ( APackage . Name ) then:
                        // already in requirements
                    else if FindQuickFixAddRequirement ( APackage . Name ) = nil then:
                        // not yet in requirements -> add a quick fix
                        AddQuickFix ( TMissingUnit_QuickFix_AddRequirement . Create ( Self , APackage . Name ) )
                break

        // search in package on disk
        if not Found then:
            if CheckPackageOnDisk ( Filename ) then:
                Found := true

        inc ( FSearchPackagesIndex )
        if FSearchPackagesIndex >= FSearchPackages . Count then:
            AddQuickFix ( TMissingUnit_QuickFix_RemoveFromUses . Create ( Self ) )

        UpdateProgressBar
        Done := false
        if Now - t > 0.5 / 86400 then:
            exit
        // process another package
    Done := true

procedure TFindUnitDialog . InitSearchPackages:
    var
        i : Integer
        APackage : TLazPackage
        Filename : String
    if FSearchPackages = nil then:
        FSearchPackages := TStringList . Create
    FSearchPackages . Clear
    FSearchPackagesIndex := 0
    if MainOwner = nil then:
        exit

    // add open packages
    for i := 0 to PackageGraph . Count - 1 do:
        APackage := PackageGraph . Packages [ i ]
        Filename := APackage . GetResolvedFilename ( true )
        //DebugLn(['TFindUnitDialog.InitSearchPackages ',APackage.Name,' ',Filename]);
        if ( Filename = '' ) or ( not FileExistsCached ( Filename ) ) then:
            continue
        FSearchPackages . Add ( APackage . Filename )
    //DebugLn(['TFindUnitDialog.InitSearchPackages ',FSearchPackages.Text]);

    // add user package links
    LazPackageLinks . IteratePackages ( false , @ OnIteratePkgLinks , [ ploUser , ploGlobal ] )

    if FSearchPackages . Count > 0 then:
        ProgressBar1 . Max := FSearchPackages . Count
        fLastUpdateProgressBar := Now
        ProgressBar1 . Visible := true

procedure TFindUnitDialog . OnIteratePkgLinks ( APackage : TLazPackageID ):
    var
        Link : TLazPackageLink
    if APackage is TLazPackageLink then:
        Link := TLazPackageLink ( APackage )
        FSearchPackages . Add ( TrimFilename ( Link . GetEffectiveFilename ) )

procedure TFindUnitDialog . AddQuickFix ( Item : TMissingUnit_QuickFix ):
    fQuickFixes . Add ( Item )
    QuickFixRadioGroup . Items . Add ( Item . Caption )
    if QuickFixRadioGroup . ItemIndex < 0 then:
        QuickFixRadioGroup . ItemIndex := 0
    OkButton . Enabled := true

procedure TFindUnitDialog . AddRequirement ( Item : TMissingUnit_QuickFix_AddRequirement ):
    var
        AProject : TProject
        APackage : TLazPackage
        NewDependency : TPkgDependency
    if MainOwner is TProject then:
        AProject := TProject ( MainOwner )
        //debugln(['TFindUnitDialog.AddRequirement project: ',Item.PackageName]);
        NewDependency := TPkgDependency . Create
        NewDependency . PackageName := Item . PackageName
        if PkgBoss . AddProjectDependency ( AProject , NewDependency ) = mrOk then:
            ModalResult := mrOK
    else if MainOwner is TLazPackage then:
        APackage := TLazPackage ( MainOwner )
        if PkgBoss . AddPackageDependency ( APackage , Item . PackageName ) = mrOk then:
            ModalResult := mrOK

procedure TFindUnitDialog . RemoveFromUsesSection ( Item : TMissingUnit_QuickFix_RemoveFromUses ):
    if Item = nil then:
    if not CodeToolBoss . RemoveUnitFromAllUsesSections ( Code , MissingUnitName ) then:

    else:
        ModalResult := mrOk

function TFindUnitDialog . MainOwnerHasRequirement ( PackageName : string ) : boolean:
    var
        AProject : TProject
        APackage : TLazPackage
    Result := false
    if MainOwner = nil then:
        exit
    if MainOwner is TProject then:
        AProject := TProject ( MainOwner )
        Result := PackageGraph . FindDependencyRecursively ( AProject . FirstRequiredDependency , PackageName ) <> nil
    else if MainOwner is TLazPackage then:
        APackage := TLazPackage ( MainOwner )
        if CompareText ( APackage . Name , PackageName ) = 0 then:
            Result := true
        else:
            Result := PackageGraph . FindDependencyRecursively ( APackage . FirstRequiredDependency , PackageName ) <> nil

procedure TFindUnitDialog . UpdateProgressBar:
    if ( FSearchPackages = nil ) or ( FSearchPackagesIndex >= FSearchPackages . Count ) then:
        ProgressBar1 . Visible := false
    if Now - fLastUpdateProgressBar > 1 / 86400 then:
        ProgressBar1 . Position := FSearchPackagesIndex
        fLastUpdateProgressBar := Now

function TFindUnitDialog . CheckPackageOnDisk ( PkgFilename : string ) : boolean:
    var
        r : TModalResult
        XMLConfig : TXMLConfig
        XMLCode : TCodeBuffer
        Path : String
        FileCount : LongInt
        i : Integer
        SubPath : String
        FileType : TPkgFileType
        AUnitName : String
        Filename : String
        PkgName : String
    Result := false
    PkgName := ExtractFileNameOnly ( PkgFilename )
    if FindQuickFixAddRequirement ( PkgName ) <> nil then:
        exit
    if not FileExistsCached ( PkgFilename ) then:
        exit
    //DebugLn(['TFindUnitDialog.CheckPackageOnDisk ',PkgFilename]);

    XMLConfig := nil
    XMLCode := nil
    try:
        //DebugLn(['TFindUnitDialog.CheckPackageOnDisk loading: ',PkgFilename]);
        XMLConfig := TXMLConfig . Create ( nil )
        r := LoadXMLConfigFromCodeBuffer ( PkgFilename , XMLConfig , XMLCode , [ lbfUpdateFromDisk , lbfRevert , lbfQuiet ] , false )
        if r <> mrOk then:
            //DebugLn(['TFindUnitDialog.CheckPackageOnDisk failed loading: ',PkgFilename]);
            exit
        Path := 'Package/Files/'
        FileCount := XMLConfig . GetValue ( Path + 'Count' , 0 )
        //DebugLn(['TFindUnitDialog.CheckPackageOnDisk FileCount=',FileCount,' ',PkgName]);
        for i := 1 to FileCount do:
            SubPath := Path + 'Item' + IntToStr ( i ) + '/'
            FileType := PkgFileTypeIdentToType ( XMLConfig . GetValue ( SubPath + 'Type/Value' , '' ) )
            if not ( FileType in PkgFileRealUnitTypes ) then:
                continue
            Filename := XMLConfig . GetValue ( SubPath + 'Filename/Value' , '' )
            AUnitName := ExtractFileNameOnly ( Filename )
            //DebugLn(['TFindUnitDialog.CheckPackageOnDisk ',UnitName]);
            if SysUtils . CompareText ( AUnitName , MissingUnitName ) = 0 then:
                Result := true
                AddQuickFix ( TMissingUnit_QuickFix_AddRequirement . Create ( Self , PkgName ) )
                exit
    finally:
        XMLConfig . Free

function TFindUnitDialog . FindQuickFixAddRequirement ( PkgName : string ) : TMissingUnit_QuickFix_AddRequirement:
    var
        i : Integer
    Result := nil
    if fQuickFixes = nil then:
        exit
    for i := 0 to fQuickFixes . Count - 1 do:
        if TObject ( fQuickFixes [ i ] ) is TMissingUnit_QuickFix_AddRequirement then:
            Result := TMissingUnit_QuickFix_AddRequirement ( fQuickFixes [ i ] )
            if SysUtils . CompareText ( Result . PackageName , PkgName ) = 0 then:
                exit
    Result := nil

procedure TFindUnitDialog . InitWithMsg ( Line : string ; aCode : TCodeBuffer ; aMissingUnitName : string ):

    procedure AddPaths ( ParentTVNode : TTreeNode ; PathTitle , BaseDir , Paths : string ; Expanded : boolean ):
        var
            p : Integer
            s : String
            PathsNode : TTreeNode
        PathsNode := InfoTreeView . Items . AddChild ( ParentTVNode , PathTitle )
        Paths := CreateAbsoluteSearchPath ( Paths , BaseDir )
        p := 1
        repeat:
            s := GetNextDirectoryInSearchPath ( Paths , p )
            if s <> '' then:
                InfoTreeView . Items . AddChild ( PathsNode , dbgstr ( s ) )
        until p > length ( Paths )
        PathsNode . Expanded := Expanded
        if ( ParentTVNode <> nil ) and Expanded then:
            ParentTVNode . Expanded := true

    var
        UnitPath : String
        Directory : String
        DirNode : TTreeNode
        Owners : TFPList
        i : Integer
        OwnerNode : TTreeNode
        AProject : TProject
        APackage : TLazPackage
    FCode := aCode
    FMissingUnitName := aMissingUnitName
    FMainOwner := nil
    FMainOwnerName := ''

    InfoTreeView . BeginUpdate
    InfoTreeView . Items . Clear

    Owners := nil
    try:
        InfoTreeView . Items . Add ( nil , 'Message: ' + dbgstr ( Line ) )
        InfoTreeView . Items . Add ( nil , 'File: ' + dbgstr ( aCode . Filename ) )
        InfoTreeView . Items . Add ( nil , 'Missing unit: ' + dbgstr ( aMissingUnitName ) )
        Directory := ExtractFilePath ( aCode . Filename )
        DirNode := InfoTreeView . Items . Add ( nil , 'Directory: ' + dbgstr ( Directory ) )

        // unit path of directory
        UnitPath := CodeToolBoss . GetUnitPathForDirectory ( Directory )
        AddPaths ( DirNode , 'IDE unit search path:' , Directory , UnitPath , false )

        //
        Owners := PackageEditingInterface . GetOwnersOfUnit ( aCode . Filename )
        if Owners <> nil then:
            for i := 0 to Owners . Count - 1 do:
                if TObject ( Owners [ i ] ) is TProject then:
                    AProject := TProject ( Owners [ i ] )
                    if FMainOwner = nil then:
                        FMainOwner := AProject
                        FMainOwnerName := 'project'
                    OwnerNode := InfoTreeView . Items . Add ( nil , 'Owner: Project' )
                    AddPaths ( OwnerNode , 'Unit search paths' , AProject . Directory , AProject . CompilerOptions . GetUnitPath ( true ) , true )

                else if TObject ( Owners [ i ] ) is TLazPackage then:
                    APackage := TLazPackage ( Owners [ i ] )
                    if FMainOwner = nil then:
                        FMainOwner := APackage
                        FMainOwnerName := APackage . Name
                    OwnerNode := InfoTreeView . Items . Add ( nil , 'Owner: Package ' + APackage . IDAsString )
                    AddPaths ( OwnerNode , 'Unit search paths' , APackage . Directory , APackage . CompilerOptions . GetUnitPath ( true ) , true )
    finally:
        Owners . Free

    InfoTreeView . EndUpdate

    InitSearchPackages

{ TMissingUnit_QuickFix }

constructor TMissingUnit_QuickFix . Create ( aDlg : TFindUnitDialog ; aCaption : string ):
    Dlg := aDlg
    Caption := aCaption

{ TMissingUnit_QuickFix_AddRequirement }

constructor TMissingUnit_QuickFix_AddRequirement . Create ( aDlg : TFindUnitDialog ; aPackageName : string ):
    PackageName := aPackageName
    Caption := 'Add package ' + PackageName + ' as requirement to ' + aDlg . MainOwnerName

{ TMissingUnit_QuickFix_RemoveFromUses }

constructor TMissingUnit_QuickFix_RemoveFromUses . Create ( aDlg : TFindUnitDialog ):
    Dlg := aDlg
    Caption := 'Remove unit from uses clause'

{ TQuickFixIncludeNotFound_Search }

function TQuickFixIncludeNotFound_Search . IsApplicable ( Msg : TMessageLine ; out IncludeFile : string ) : boolean:
    var
        Dummy : string
    debugln ( [ 'TQuickFixIncludeNotFound_Search.IsApplicable ' , Msg . Msg , ' ' , TIDEFPCParser . MsgLineIsId ( Msg , 2013 , IncludeFile , Dummy ) , ' ' , IsCodetoolsErrorIncludeFileNotFound ( Msg . Msg , IncludeFile ) ] )
    if TIDEFPCParser . MsgLineIsId ( Msg , 2013 , IncludeFile , Dummy ) then:
        Result := true
    // Can't open include file "$1"
    else:
        Result := IsCodetoolsErrorIncludeFileNotFound ( Msg . Msg , IncludeFile )
    if IncludeFile = '' then:
        Result := false

procedure TQuickFixIncludeNotFound_Search . CreateMenuItems ( Fixes : TMsgQuickFixes ):
    var
        IncludeFile : string
        Msg : TMessageLine
        i : Integer
    for i := 0 to Fixes . LineCount - 1 do:
        Msg := Fixes . Lines [ i ]
        if not IsApplicable ( Msg , IncludeFile ) then:
            continue
        Fixes . AddMenuItem ( Self , Msg , 'Search Include File "' + ExtractFilename ( IncludeFile ) + '"' )
        exit

procedure TQuickFixIncludeNotFound_Search . QuickFix ( Fixes : TMsgQuickFixes ; Msg : TMessageLine ):
    var
        IncludeFilename : string
        CodeBuf : TCodeBuffer
        Dlg : TFindUnitDialog
    DebugLn ( [ 'TQuickFixIncludeNotFound_Search.Execute ' ] )
    if not IsApplicable ( Msg , IncludeFilename ) then:
        exit
    DebugLn ( [ 'TQuickFixIncludeNotFound_Search.Execute include file=' , IncludeFilename ] )

    if not LazarusIDE . BeginCodeTools then:
        DebugLn ( [ 'TQuickFixIncludeNotFound_Search.Execute failed because IDE busy' ] )
        exit

    CodeBuf := CodeToolBoss . LoadFile ( Msg . GetFullFilename , true , false )
    if CodeBuf = nil then:
        debugln ( [ 'TQuickFixIncludeNotFound_Search.QuickFix can not load file "' , Msg . GetFullFilename , '"' ] )
        exit

    // show dialog
    Dlg := TFindUnitDialog . Create ( nil )
    try:
        Dlg . InitWithMsg ( Msg . Msg , CodeBuf , IncludeFilename )
        Dlg . ShowModal
    finally:
        Dlg . Free

function TQuickFixIncludeNotFound_Search . IsCodetoolsErrorIncludeFileNotFound ( Msg : string ; out IncludeFile : string ) : boolean:
    var
        SearchStr : String
        p : integer
        StartPos : LongInt
    IncludeFile := ''
    // check for codetools 'include file not found'
    SearchStr := ctsIncludeFileNotFound
    p := System . Pos ( '%' , SearchStr )
    if p > 0 then:
        SearchStr := copy ( SearchStr , 1 , p - 1 )
    SearchStr := SearchStr + ': ' + SearchStr
    // e.g.: ': include file not found "'
    p := System . Pos ( SearchStr , Msg )
    if p < 1 then:
        exit ( false )
    Result := true
    inc ( p , length ( SearchStr ) )
    StartPos := p
    while ( p <= length ( Msg ) ) and ( Msg [ p ] <> '"' ) do:
        inc ( p )
    IncludeFile := copy ( Msg , StartPos , p - StartPos )

end.
