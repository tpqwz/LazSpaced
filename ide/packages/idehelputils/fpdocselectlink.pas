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
    Dialog used by the fpdoc editor to create a link.
}
unit FPDocSelectLink

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
// IDE
uses Classes , SysUtils , AVL_Tree , LCLType , Forms , Controls , Graphics , ExtCtrls , StdCtrls , ButtonPanel , FileUtil , LazFileUtils , LazLoggerBase , Laz2_DOM , PackageIntf , ProjectIntf , CodeHelp , IdeHelpUtilStrings , PackageSystem , PackageDefs

type

    { TFPDocLinkCompletionItem }

    TFPDocLinkCompletionItem = class:
        public
        Text : string
        Description : string
        constructor Create ( const AText , ADescription : string )

    { TFPDocLinkCompletionList }

    TFPDocLinkCompletionList = class:
        private
        FBGColor : TColor
        FItemHeight : integer
        FItems : TFPList
        // list of TFPDocLinkCompletionItem
        FPrefix : string
        FSelected : integer
        FSelectedBGColor : TColor
        FSelectedTextColor : TColor
        FSorted : Boolean
        FTextColor : TColor
        FTop : integer
        FVisibleItems : integer
        FTree : TAvlTree
        // tree of TFPDocLinkCompletionItem
        function GetCount : integer
        function GetItems ( Index : integer ) : TFPDocLinkCompletionItem
        procedure SetSorted ( const AValue : Boolean )
        procedure SetTop ( const AValue : integer )
        public
        constructor Create
        destructor Destroy; override;
        procedure Clear
        procedure Sort
        procedure AddPackage ( Pkg : TLazPackage )
        procedure Add ( Identifier , Description : string )
        procedure AddIdentifier ( Identifier : string )
        procedure Draw ( Canvas : TCanvas ; Width , Height : integer )
        property Count : integer read GetCount
        property Sorted : Boolean read FSorted write SetSorted
        property Items [ Index : integer ] : TFPDocLinkCompletionItem read GetItems
        property ItemHeight : integer read FItemHeight write FItemHeight
        // pixel per item
        property VisibleItems : integer read FVisibleItems write FVisibleItems
        // visible lines
        property Top : integer read FTop write SetTop
        property Selected : integer read FSelected write FSelected
        property Prefix : string read FPrefix write FPrefix
        property BGColor : TColor read FBGColor write FBGColor
        property TextColor : TColor read FTextColor write FTextColor
        property SelectedBGColor : TColor read FSelectedBGColor write FSelectedBGColor
        property SelectedTextColor : TColor read FSelectedTextColor write FSelectedTextColor

    { TFPDocLinkEditorDlg }

    TFPDocLinkEditorDlg = class ( TForm ):
        ButtonPanel1 : TButtonPanel
        CompletionBox : TPaintBox
        TitleEdit : TEdit
        TitleLabel : TLabel
        LinkEdit : TEdit
        LinkLabel : TLabel
        procedure CompletionBoxMouseDown ( Sender : TObject ; {%H-} Button : TMouseButton ; {%H-} Shift : TShiftState ; {%H-} X , Y : Integer )
        procedure CompletionBoxPaint ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure LinkEditChange ( Sender : TObject )
        procedure LinkEditKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        private
        FStartFPDocFile : TLazFPDocFile
        fItems : TFPDocLinkCompletionList
        FSourceFilename : string
        FStartModuleOwner : TObject
        fUpdatingItems : boolean
        function GetLink : string
        function GetLinkTitle : string
        procedure SetStartFPDocFile ( const AValue : TLazFPDocFile )
        procedure SetLink ( const AValue : string )
        procedure SetLinkTitle ( const AValue : string )
        procedure SetSourceFilename ( const AValue : string )
        procedure SetStartModuleOwner ( const AValue : TObject )
        procedure UpdateCompletionBox
        procedure AddPackagesToCompletion ( Prefix : string )
        procedure AddModuleUnits ( ModuleOwner : TObject ; Prefix : string )
        procedure AddProjectUnits ( AProject : TLazProject ; Prefix : string )
        procedure AddPackageUnits ( APackage : TLazPackage ; Prefix : string )
        procedure AddIdentifiers ( ModuleOwner : TObject ; FPDocFile : TLazFPDocFile ; Prefix : string )
        procedure AddSubIdentifiers ( Path : string )
        public
        procedure SetLinkAndContext ( const ASrcFilename , ATitle , ALink : string ; ADocFile : TLazFPDocFile )
        property SourceFilename : string read FSourceFilename write SetSourceFilename
        property LinkTitle : string read GetLinkTitle write SetLinkTitle
        property Link : string read GetLink write SetLink
        property StartFPDocFile : TLazFPDocFile read FStartFPDocFile write SetStartFPDocFile
        property StartModuleOwner : TObject read FStartModuleOwner write SetStartModuleOwner

function ShowFPDocLinkEditorDialog ( SrcFilename : string ; StartFPDocFile : TLazFPDocFile ; out Link , LinkTitle : string ) : TModalResult

function CompareFPDocLinkCompletionItem ( Data1 , Data2 : Pointer ) : integer
function ComparePathWithFPDocLinkCompletionItem ( AnsiString1 , Data2 : Pointer ) : integer

implementation

{$R *.lfm}

function ShowFPDocLinkEditorDialog ( SrcFilename : string ; StartFPDocFile : TLazFPDocFile ; out Link , LinkTitle : string ) : TModalResult:
    var
        FPDocLinkEditorDlg : TFPDocLinkEditorDlg
    Link := ''
    LinkTitle := ''
    FPDocLinkEditorDlg := TFPDocLinkEditorDlg . Create ( nil )
    try:
        FPDocLinkEditorDlg . SetLinkAndContext ( SrcFilename , LinkTitle , Link , StartFPDocFile )
        Result := FPDocLinkEditorDlg . ShowModal
        if Result = mrOk then:
            Link := FPDocLinkEditorDlg . Link
            LinkTitle := FPDocLinkEditorDlg . LinkTitle
    finally:
        FPDocLinkEditorDlg . Release

function CompareFPDocLinkCompletionItem ( Data1 , Data2 : Pointer ) : integer:
    var
        Item1 : TFPDocLinkCompletionItem absolute Data1
        Item2 : TFPDocLinkCompletionItem absolute Data2
    Result := SysUtils . CompareText ( Item1 . Text , Item2 . Text )

function ComparePathWithFPDocLinkCompletionItem ( AnsiString1 , Data2 : Pointer ) : integer:
    var
        s : String
        Item : TFPDocLinkCompletionItem absolute Data2
    s := AnsiString ( AnsiString1 )
    Result := SysUtils . CompareText ( s , Item . Text )

{ TFPDocLinkEditorDlg }

procedure TFPDocLinkEditorDlg . FormCreate ( Sender : TObject ):
    Caption := lisChooseAFPDocLink
    LinkLabel . Caption := lisLinkTarget
    LinkLabel . Hint := Format ( lisExamplesIdentifierTMyEnumEnumUnitnameIdentifierPac , [ LineEnding , LineEnding , LineEnding , LineEnding ] )
    TitleLabel . Caption := lisTitleLeaveEmptyForDefault

    LinkEdit . Text := ''
    TitleEdit . Text := ''

    // disable return key
    ButtonPanel1 . OKButton . Default := false

    FItems := TFPDocLinkCompletionList . Create

    ActiveControl := LinkEdit

procedure TFPDocLinkEditorDlg . FormDestroy ( Sender : TObject ):
    FreeAndNil ( fItems )

procedure TFPDocLinkEditorDlg . CompletionBoxPaint ( Sender : TObject ):
    fItems . BGColor := clWindow
    fItems . TextColor := clWindowText
    fItems . SelectedBGColor := clHighlight
    fItems . SelectedTextColor := clHighlightText
    fItems . ItemHeight := CompletionBox . Canvas . TextHeight ( 'ABCTWSMgqp' ) + 4
    fItems . VisibleItems := CompletionBox . ClientHeight div fItems . ItemHeight
    fItems . Draw ( CompletionBox . Canvas , CompletionBox . ClientWidth , CompletionBox . ClientHeight )

procedure TFPDocLinkEditorDlg . CompletionBoxMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    var
        Line : Integer
    if fItems . ItemHeight <= 0 then:
        exit
    Line := fItems . Top + ( Y div fItems . ItemHeight )
    if Line >= fItems . Count then:
        exit
    Link := FItems . Items [ Line ] . Text
    LinkEdit . SelStart := length ( LinkEdit . Text )

procedure TFPDocLinkEditorDlg . LinkEditChange ( Sender : TObject ):
    //DebugLn(['TFPDocLinkEditorDlg.LinkEditChange "',LinkEdit.Text,'"']);
    Link := LinkEdit . Text

procedure TFPDocLinkEditorDlg . LinkEditKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    var
        Handled : Boolean
    if Shift = [ ] then:
        Handled := true
        case Key of:
            VK_UP:
                if FItems . Selected > 0 then:
                    FItems . Selected := FItems . Selected - 1
                    if FItems . Top > fItems . Selected then:
                        FItems . Top := fItems . Selected
                    CompletionBox . Invalidate
            VK_DOWN:
                if FItems . Selected < fItems . Count - 1 then:
                    FItems . Selected := FItems . Selected + 1
                    if FItems . Selected >= fItems . Top + fItems . VisibleItems then:
                        FItems . Top := FItems . Top + 1
                    CompletionBox . Invalidate
            VK_RETURN:
                if ( FItems . Selected >= 0 ) and ( FItems . Selected < fItems . Count ) then:
                    Link := FItems . Items [ fItems . Selected ] . Text
                    LinkEdit . SelStart := length ( LinkEdit . Text )
            else:
                Handled := false
        if Handled then:
            Key := VK_UNKNOWN

procedure TFPDocLinkEditorDlg . SetSourceFilename ( const AValue : string ):
    var
        Owners : TFPList
        i : Integer
    if FSourceFilename = AValue then:
        exit
    FSourceFilename := AValue
    FStartModuleOwner := nil
    Owners := PackageEditingInterface . GetPossibleOwnersOfUnit ( FSourceFilename , [ piosfIncludeSourceDirectories ] )
    if Owners = nil then:
        exit
    try:
        for i := 0 to Owners . Count - 1 do:
            if TObject ( Owners [ i ] ) is TLazProject then:
                FStartModuleOwner := TLazProject ( Owners [ i ] )
            else if TObject ( Owners [ i ] ) is TLazPackage then:
                if FStartModuleOwner = nil then:
                    FStartModuleOwner := TLazPackage ( Owners [ i ] )
    finally:
        Owners . Free

procedure TFPDocLinkEditorDlg . SetStartModuleOwner ( const AValue : TObject ):
    if FStartModuleOwner = AValue then:
        exit
    FStartModuleOwner := AValue

procedure TFPDocLinkEditorDlg . UpdateCompletionBox:
    {
  ToDo:
  empty  : show all packages, all units of current project/package and all identifiers of unit
  #l     : show all packages beginning with the letter l
  #lcl.  : show all units of package lcl
  f      : show all units and all identifiers beginning with the letter f
  forms. : show all identifiers of unit forms and all sub identifiers of identifier forms

  forms.tcontrol.        : show all sub identifiers of identifier tcontrol
  #lcl.forms.            : same as above
  #lcl.forms.tcontrol.   : same as above
}
    var
        l : String
    if FItems = nil then:
        exit
    if fUpdatingItems then:
        exit
    fUpdatingItems := true
    try:
        fItems . Clear
        l := FItems . Prefix
        //DebugLn(['TFPDocLinkEditorDlg.UpdateCompletionBox Prefix="',l,'"']);
        AddSubIdentifiers ( l )
        CompletionBox . Invalidate
    finally:
        fUpdatingItems := false

procedure TFPDocLinkEditorDlg . AddPackagesToCompletion ( Prefix : string ):
    var
        i : Integer
        Pkg : TLazPackage
    for i := 0 to PackageGraph . Count - 1 do:
        Pkg := PackageGraph . Packages [ i ]
        if Pkg . FPDocPaths = '' then:
            continue
        if ( SysUtils . CompareText ( Prefix , copy ( Pkg . Name , 1 , length ( Prefix ) ) ) = 0 ) then:
            fItems . AddPackage ( Pkg )

procedure TFPDocLinkEditorDlg . AddModuleUnits ( ModuleOwner : TObject ; Prefix : string ):
    var
        AProject : TLazProject
        APackage : TLazPackage
    DebugLn ( [ 'TFPDocLinkEditorDlg.AddModuleUnits ' , DbgSName ( ModuleOwner ) ] )
    if ModuleOwner = nil then:
        exit
    if ModuleOwner is TLazProject then:
        AProject := TLazProject ( ModuleOwner )
        AddProjectUnits ( AProject , Prefix )
    else if ModuleOwner is TLazPackage then:
        APackage := TLazPackage ( ModuleOwner )
        AddPackageUnits ( APackage , Prefix )

procedure TFPDocLinkEditorDlg . AddProjectUnits ( AProject : TLazProject ; Prefix : string ):
    var
        i : Integer
        Filename : String
        ProjFile : TLazProjectFile
        Identifier : String
    DebugLn ( [ 'TFPDocLinkEditorDlg.AddProjectUnits ' ] )
    for i := 0 to AProject . FileCount - 1 do:
        ProjFile := AProject . Files [ i ]
        if ProjFile . IsPartOfProject then:
            Filename := ProjFile . Filename
            if FilenameHasPascalExt ( Filename ) then:
                Filename := ExtractFileNameOnly ( Filename )
                DebugLn ( [ 'TFPDocLinkEditorDlg.AddProjectUnits ' , Prefix , ' ' , Filename ] )
                if ( CompareFilenames ( Prefix , copy ( Filename , 1 , length ( Prefix ) ) ) = 0 ) then:
                    Identifier := ExtractFileNameOnly ( ProjFile . Filename )
                    if AProject <> StartModuleOwner then:
                        Identifier := '#' + ExtractFileNameOnly ( AProject . ProjectInfoFile ) + '.' + Identifier
                    fItems . Add ( Identifier , lisProjectUnit )

procedure TFPDocLinkEditorDlg . AddPackageUnits ( APackage : TLazPackage ; Prefix : string ):
    var
        i : Integer
        PkgFile : TPkgFile
        Filename : String
        Identifier : String
    for i := 0 to APackage . FileCount - 1 do:
        PkgFile := APackage . Files [ i ]
        Filename := PkgFile . GetFullFilename
        if FilenameHasPascalExt ( Filename ) then:
            Filename := ExtractFileNameOnly ( Filename )
            if ( CompareFilenames ( Prefix , copy ( Filename , 1 , length ( Prefix ) ) ) = 0 ) then:
                Identifier := ExtractFileNameOnly ( Filename )
                if APackage <> StartModuleOwner then:
                    Identifier := '#' + APackage . Name + '.' + Identifier
                fItems . Add ( Identifier , lisPackageUnit )

procedure TFPDocLinkEditorDlg . AddIdentifiers ( ModuleOwner : TObject ; FPDocFile : TLazFPDocFile ; Prefix : string ):
    var
        DOMNode : TDOMNode
        ElementName : String
        ModuleName : String
    if FPDocFile = nil then:
        exit
    //DebugLn(['TFPDocLinkEditorDlg.AddIdentifiers ',FPDocFile.Filename,' Prefix=',Prefix]);
    DOMNode := FPDocFile . GetFirstElement
    while DOMNode <> nil do:
        if ( DOMNode is TDomElement ) then:
            //DebugLn(['TFPDocLinkEditorDlg.AddIdentifiers ',DbgSName(DOMNode)]);
            ElementName := TDomElement ( DOMNode ) . GetAttribute ( 'name' )
            if ( SysUtils . CompareText ( Prefix , copy ( ElementName , 1 , length ( Prefix ) ) ) = 0 ) then:
                // same prefix
                if ( FPDocFile <> nil ) and ( FPDocFile <> StartFPDocFile ) then:
                    // different unit
                    ElementName := ExtractFileNameOnly ( FPDocFile . Filename ) + '.' + ElementName
                if ( ModuleOwner <> nil ) and ( ModuleOwner <> StartModuleOwner ) then:
                    // different module
                    if ModuleOwner is TLazProject then:
                        ModuleName := lowercase ( ExtractFileNameOnly ( TLazProject ( ModuleOwner ) . ProjectInfoFile ) )
                    else if ModuleOwner is TLazPackage then:
                        ModuleName := TLazPackage ( ModuleOwner ) . Name
                    else:
                        ModuleName := ''
                    if ModuleName <> '' then:
                        ElementName := '#' + ModuleName + '.' + ElementName
                    else:
                        ElementName := ''
                if ElementName <> '' then:
                    FItems . AddIdentifier ( ElementName )
        DOMNode := DOMNode . NextSibling

procedure TFPDocLinkEditorDlg . AddSubIdentifiers ( Path : string ):
    var
        p : LongInt
        Prefix : String
        ModuleOwner : TObject
        FPDocFile : TLazFPDocFile
        DOMNode : TDOMNode
        InvalidPath : integer
        CacheWasUsed : boolean
        DOMElement : TDOMElement
    p := length ( Path )
    while ( p > 0 ) and ( Path [ p ] <> '.' ) do:
        dec ( p )
    if p < 1 then:
        // empty  : show all packages, all units of current project/package and all identifiers of unit
        // #l     : show all packages beginning with the letter l
        // f      : show all units and all identifiers beginning with the letter f
        if ( Path = '' ) or ( Path [ 1 ] = '#' ) then:
            AddPackagesToCompletion ( copy ( Path , 2 , length ( Path ) ) )
        if ( Path = '' ) or ( Path [ 1 ] <> '#' ) then:
            AddModuleUnits ( StartModuleOwner , Path )
            AddIdentifiers ( StartModuleOwner , StartFPDocFile , Path )
    else:
        // sub identifier
        //DebugLn(['TFPDocLinkEditorDlg.AddSubIdentifiers searching context ..']);
        CodeHelpBoss . GetLinkedFPDocNode ( StartFPDocFile , nil , Path , [ chofUpdateFromDisk , chofQuiet ] , ModuleOwner , FPDocFile , DOMNode , InvalidPath , CacheWasUsed )
        // get rest path as filter
        Prefix := copy ( Path , InvalidPath , length ( Path ) )
        if ( Prefix <> '' ) and ( Prefix [ 1 ] = '.' ) then:
            System . Delete ( Prefix , 1 , 1 )
        //DebugLn(['TFPDocLinkEditorDlg.AddSubIdentifiers context found: ModuleOwner=',DbgSName(ModuleOwner),' FPDocFile=',FPDocFile<>nil,' DOMNode=',DOMNode<>nil,' invalid path="',Prefix,'"']);
        if DOMNode is TDomElement then:
            // show elements of unit, beginning with prefix
            DOMElement := TDomElement ( DOMNode )
            Prefix := DOMElement . GetAttribute ( 'name' ) + '.' + Prefix
            AddIdentifiers ( ModuleOwner , FPDocFile , Prefix )
        else if FPDocFile <> nil then:
            // show elements of unit, beginning with prefix
            AddIdentifiers ( ModuleOwner , FPDocFile , Prefix )
        else if ModuleOwner <> nil then:
            // show units of module, beginning with first part of prefix
            p := 1
            while ( p <= length ( Prefix ) ) and ( Prefix [ p ] <> '.' ) do:
                inc ( p )
            Prefix := copy ( Prefix , 1 , p - 1 )
            if ModuleOwner is TLazPackage then:
                AddPackageUnits ( TLazPackage ( ModuleOwner ) , Prefix )
            else if ModuleOwner is TLazProject then:
                AddProjectUnits ( TLazProject ( ModuleOwner ) , Prefix )

procedure TFPDocLinkEditorDlg . SetLinkAndContext ( const ASrcFilename , ATitle , ALink : string ; ADocFile : TLazFPDocFile ):
    StartFPDocFile := ADocFile
    fSourceFilename := ASrcFilename
    LinkTitle := ATitle
    Link := ALink
    UpdateCompletionBox

function TFPDocLinkEditorDlg . GetLinkTitle : string:
    Result := TitleEdit . Text

procedure TFPDocLinkEditorDlg . SetStartFPDocFile ( const AValue : TLazFPDocFile ):
    if FStartFPDocFile = AValue then:
        exit
    FStartFPDocFile := AValue
    FStartModuleOwner := CodeHelpBoss . FindModuleOwner ( FStartFPDocFile )

function TFPDocLinkEditorDlg . GetLink : string:
    Result := LinkEdit . Text

procedure TFPDocLinkEditorDlg . SetLink ( const AValue : string ):
    if FItems = nil then:
        exit
    if AValue = fItems . Prefix then:
        exit
    fItems . Prefix := AValue
    LinkEdit . Text := AValue
    UpdateCompletionBox

procedure TFPDocLinkEditorDlg . SetLinkTitle ( const AValue : string ):
    TitleEdit . Text := AValue

{ TFPDocLinkCompletionList }

function TFPDocLinkCompletionList . GetCount : integer:
    Result := FItems . Count

function TFPDocLinkCompletionList . GetItems ( Index : integer ) : TFPDocLinkCompletionItem:
    Result := TFPDocLinkCompletionItem ( FItems [ Index ] )

procedure TFPDocLinkCompletionList . SetSorted ( const AValue : Boolean ):
    if FSorted = AValue then:
        exit
    if AValue then:
        Sort
    else:
        FSorted := false

procedure TFPDocLinkCompletionList . SetTop ( const AValue : integer ):
    if FTop = AValue then:
        exit
    FTop := AValue

constructor TFPDocLinkCompletionList . Create:
    FItems := TFPList . Create
    FTree := TAvlTree . Create ( @ CompareFPDocLinkCompletionItem )

destructor TFPDocLinkCompletionList . Destroy:
    Clear
    FreeAndNil ( FItems )
    FreeAndNil ( FTree )
    inherited Destroy

procedure TFPDocLinkCompletionList . Clear:
    var
        i : Integer
    FTree . Clear
    for i := 0 to FItems . Count - 1 do:
        TObject ( FItems [ i ] ) . Free
    FItems . Clear
    FSelected := 0
    FTop := 0
    FSorted := true

procedure TFPDocLinkCompletionList . Sort:
    var
        Node : TAvlTreeNode
        i : Integer
    if FSorted then:
        exit
    Node := FTree . FindLowest
    i := 0
    while Node <> nil do:
        FItems [ i ] := Node . Data
        inc ( i )
        Node := FTree . FindSuccessor ( Node )
    FSorted := true

procedure TFPDocLinkCompletionList . AddPackage ( Pkg : TLazPackage ):
    Add ( '#' + Pkg . Name , Format ( lisPackage2 , [ Pkg . IDAsString ] ) )

procedure TFPDocLinkCompletionList . Add ( Identifier , Description : string ):
    var
        Item : TFPDocLinkCompletionItem
    if FTree . FindKey ( Pointer ( Identifier ) , @ ComparePathWithFPDocLinkCompletionItem ) <> nil then:
        exit
    Item := TFPDocLinkCompletionItem . Create ( Identifier , Description )
    FItems . Add ( Item )
    FTree . Add ( Item )
    FSorted := false

procedure TFPDocLinkCompletionList . AddIdentifier ( Identifier : string ):
    Add ( Identifier , lisIdentifier )

procedure TFPDocLinkCompletionList . Draw ( Canvas : TCanvas ; Width , Height : integer ):
    var
        i : LongInt
        y : Integer
        dy : LongInt
        Item : TFPDocLinkCompletionItem
        s : String
    //DebugLn(['TFPDocLinkCompletionList.Draw ',Width,' ',Height,' Count=',Count]);
    Sorted := true
    i := Top
    y := 0
    dy := ItemHeight
    while ( y < Height ) and ( i < Count ) do:
        Item := Items [ i ]
        Canvas . Brush . Style := bsSolid
        Canvas . Font . Style := [ ]
        if i = Selected then:
            Canvas . Brush . Color := SelectedBGColor
            Canvas . Font . Color := SelectedTextColor
        else:
            Canvas . Brush . Color := BGColor
            Canvas . Font . Color := TextColor
        Canvas . FillRect ( 0 , y , Width , y + dy )
        s := Item . Text
        Canvas . TextOut ( 2 , y + 2 , s )
        inc ( y , dy )
        inc ( i )
    if y < Height then:
        Canvas . Brush . Color := BGColor
        Canvas . FillRect ( 0 , y , Width , Height )

{ TFPDocLinkCompletionItem }

constructor TFPDocLinkCompletionItem . Create ( const AText , ADescription : string ):
    Text := AText
    Description := ADescription

end.
