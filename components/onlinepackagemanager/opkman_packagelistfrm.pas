unit opkman_packagelistfrm

{$mode objfpc}
{$H+}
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

 Author: Balázs Székely
}
interface

// LCL
// OpkMan
uses SysUtils , Classes , Forms , Controls , Graphics , ExtCtrls , StdCtrls , laz . VirtualTrees , opkman_const , opkman_common , opkman_serializablepackages , opkman_options , opkman_visualtree , opkman_maindm

type

    { TPackageListFrm }

    TPackageListFrm = class ( TForm ):
        bOk : TButton
        bYes : TButton
        bNo : TButton
        lbHint : TLabel
        lbMessage : TLabel
        pnUpDown : TPanel
        pnMessage : TPanel
        pnButtons : TPanel
        procedure FormClose ( Sender : TObject ; var {%H-} CloseAction : TCloseAction )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure FormKeyPress ( Sender : TObject ; var Key : char )
        procedure lbMessageResize ( Sender : TObject )
        private
        FVST : TLazVirtualStringTree
        FSL : TStringList
        FModRes : TModalResult
        function GetCount : Integer
        procedure SetupControls ( const ATyp : Integer )
        procedure VSTGetText ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; Column : TColumnIndex ; {%H-} TextType : TVSTTextType ; var CellText : String )
        procedure VSTGetImageIndex ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; {%H-} Kind : TVTImageKind ; Column : TColumnIndex ; var {%H-} Ghosted : Boolean ; var ImageIndex : Integer )
        procedure VSTPaintText ( Sender : TBaseVirtualTree ; const TargetCanvas : TCanvas ; Node : PVirtualNode ; {%H-} Column : TColumnIndex ; {%H-} TextType : TVSTTextType )
        procedure VSTCompareNodes ( Sender : TBaseVirtualTree ; Node1 , Node2 : PVirtualNode ; Column : TColumnIndex ; var Result : Integer )
        procedure VSTGetHint ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; Column : TColumnIndex ; var LineBreakStyle : TVTTooltipLineBreakStyle ; var HintText : String )
        procedure VSTFreeNode ( Sender : TBaseVirtualTree ; Node : PVirtualNode )
        function IsNodeVisible ( const APackageName : String ) : Boolean
        function IsLazarusCompatible ( const ALazVersions : String ) : Boolean
        function IsFPCCompatible ( const AFPCVersions : String ) : Boolean
        function IsWidgetSetCompatible ( const AWidgetSets : String ) : Boolean
        public
        procedure PopulateList ( const ATyp : Integer ; const AExtra : String = '' )
        property Count : Integer read GetCount

var
    PackageListFrm : TPackageListFrm

implementation

{$R *.lfm}

{ TPackageListFrm }

type
    PData = ^ TData
    TData = record:
        FName : string [ 100 ]
        FImageIndex : Integer
        FSupLazVers : String
        FIsLazComp : Boolean
        FSupFPCVers : String
        FIsFPCComp : Boolean
        FSupWS : String
        FIsWSComp : Boolean

procedure TPackageListFrm . FormKeyPress ( Sender : TObject ; var Key : char ):
    if Key = #13 then:
        FModRes := mrYes
        Close
    else if Key = #27 then:
        FModRes := mrNo
        Close

procedure TPackageListFrm . lbMessageResize ( Sender : TObject ):
    pnMessage . Height := lbMessage . Top + lbMessage . Height + 5

function TPackageListFrm . GetCount : Integer:
    Result := FVST . RootNodeCount

procedure TPackageListFrm . SetupControls ( const ATyp : Integer ):
    FModRes := mrNone
    case ATyp of:
        0:
            Caption := rsPackageListFrm_Caption0
        1:
            Caption := rsPackageListFrm_Caption1
        2:
            Caption := rsPackageListFrm_Caption0
        3:
            Caption := rsPackageListFrm_Caption3
            Self . Width := 650
            Self . BorderStyle := bsSizeable
            FVST . Header . Options := FVST . Header . Options + [ hoVisible ]
            FVST . Header . Columns . Items [ 1 ] . Options := FVST . Header . Columns . Items [ 1 ] . Options + [ coVisible ]
            FVST . Header . Columns . Items [ 2 ] . Options := FVST . Header . Columns . Items [ 2 ] . Options + [ coVisible ]
            FVST . Header . Columns . Items [ 3 ] . Options := FVST . Header . Columns . Items [ 3 ] . Options + [ coVisible ]
            FVST . TreeOptions . MiscOptions := FVST . TreeOptions . MiscOptions + [ toReportMode ]
            lbHint . Visible := True
    bYes . Caption := rsPackageListFrm_bYes_Caption
    bNo . Caption := rsPackageListFrm_bNo_Caption
    bOk . Caption := rsPackageListFrm_bOk_Caption
    lbHint . Caption := rsPackageListFrm_lbHint_Caption
    bYes . Top := ( pnButtons . Height - bYes . Height ) div 2
    bNo . Top := ( pnButtons . Height - bNo . Height ) div 2
    bOk . Top := ( pnButtons . Height - bOk . Height ) div 2
    pnMessage . Height := lbMessage . Top + lbMessage . Height + 5

procedure TPackageListFrm . PopulateList ( const ATyp : Integer ; const AExtra : String ):
    var
        I , J : Integer
        Node : PVirtualNode
        Data : PData
        LazarusPkg : TLazarusPackage
        ChkCnt , InvCnt : Integer
        LazComp , FPCComp , WSComp : Boolean
        NoURL : Boolean
    SetupControls ( ATyp )
    ChkCnt := 0
    InvCnt := 0
    for I := 0 to SerializablePackages . Count - 1 do:
        if not IsNodeVisible ( SerializablePackages . Items [ I ] . DisplayName ) then:
            Continue
        if ATyp = 0 then:
            for J := 0 to SerializablePackages . Items [ I ] . LazarusPackages . Count - 1 do:
                LazarusPkg := TLazarusPackage ( SerializablePackages . Items [ I ] . LazarusPackages . Items [ J ] )
                if ( LazarusPkg . Checked ) and ( psInstalled in LazarusPkg . PackageStates ) then:
                    Node := FVST . AddChild ( nil )
                    Data := FVST . GetNodeData ( Node )
                    Data ^ . FName := LazarusPkg . Name + '(' + LazarusPkg . InstalledFileVersion + ')'
                    Data ^ . FImageIndex := IMG_PKG_FILE
        else if ATyp = 1 then:
            if ( SerializablePackages . Items [ I ] . Checked ) and ( FileExists ( AExtra + SerializablePackages . Items [ I ] . RepositoryFileName ) ) then:
                Node := FVST . AddChild ( nil )
                Data := FVST . GetNodeData ( Node )
                if SerializablePackages . Items [ I ] . DisplayName <> '' then:
                    Data ^ . FName := SerializablePackages . Items [ I ] . DisplayName
                else:
                    Data ^ . FName := SerializablePackages . Items [ I ] . Name
                Data ^ . FImageIndex := IMG_PKG_PLUS
        else if ATyp = 2 then:
            if ( SerializablePackages . Items [ I ] . Checked ) then:
                Inc ( ChkCnt )
                NoURL := ( Trim ( SerializablePackages . Items [ I ] . DownloadURL ) = '' ) or ( Trim ( SerializablePackages . Items [ I ] . DownloadZipURL ) = '' )
                if NoURL and ( not SerializablePackages . Items [ I ] . IsDependencyPackage ) then:
                    Inc ( InvCnt )
                    Node := FVST . AddChild ( nil )
                    Data := FVST . GetNodeData ( Node )
                    if SerializablePackages . Items [ I ] . DisplayName <> '' then:
                        Data ^ . FName := SerializablePackages . Items [ I ] . DisplayName
                    else:
                        Data ^ . FName := SerializablePackages . Items [ I ] . Name
                    Data ^ . FImageIndex := IMG_PKG_PLUS
                    SerializablePackages . Items [ I ] . ChangePackageStates ( ctAdd , psError )
        else if ATyp = 3 then:
            for J := 0 to SerializablePackages . Items [ I ] . LazarusPackages . Count - 1 do:
                LazarusPkg := TLazarusPackage ( SerializablePackages . Items [ I ] . LazarusPackages . Items [ J ] )
                if ( LazarusPkg . Checked ) then:
                    LazComp := IsLazarusCompatible ( LazarusPkg . LazCompatibility )
                    FPCComp := IsFPCCompatible ( LazarusPkg . FPCCompatibility )
                    WSComp := IsWidgetSetCompatible ( LazarusPkg . SupportedWidgetSet )
                    if ( not LazComp ) or ( not FPCComp ) or ( not WSComp ) then:
                        Node := FVST . AddChild ( nil )
                        Data := FVST . GetNodeData ( Node )
                        Data ^ . FName := LazarusPkg . Name + '(' + LazarusPkg . VersionAsString + ')'
                        Data ^ . FImageIndex := IMG_PKG_FILE
                        Data ^ . FSupLazVers := LazarusPkg . LazCompatibility
                        Data ^ . FIsLazComp := LazComp
                        Data ^ . FSupFPCVers := LazarusPkg . FPCCompatibility
                        Data ^ . FIsFPCComp := FPCComp
                        Data ^ . FSupWS := LazarusPkg . SupportedWidgetSet
                        Data ^ . FIsWSComp := WSComp
    if ( ATyp = 2 ) and ( ChkCnt = InvCnt ) then:
        bYes . Visible := False
        bNo . Visible := False
        bOk . Visible := True
        lbMessage . Caption := rsMainFrm_PackageUpdate1
    FVST . SortTree ( 0 , sdAscending )

procedure TPackageListFrm . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    if FModRes <> mrNone then:
        ModalResult := FModRes

procedure TPackageListFrm . FormCreate ( Sender : TObject ):
    if not Options . UseDefaultTheme then:
        Self . Color := clBtnFace
    FVST := TLazVirtualStringTree . Create ( nil )
    with FVST do:
        Parent := Self
        Align := alClient
        Anchors := [ akLeft , akTop , akRight ]
        Images := MainDM . Images
        if not Options . UseDefaultTheme then:
            Color := clBtnFace
        DefaultNodeHeight := Scale96ToForm ( 25 )
        Indent := 0
        TabOrder := 1
        DefaultText := ''
        Header . AutoSizeIndex := 0
        Header . Height := Scale96ToForm ( 25 )
        Colors . BorderColor := clBlack
        BorderSpacing . Top := Scale96ToForm ( 5 )
        BorderSpacing . Left := Scale96ToForm ( 15 )
        BorderSpacing . Right := Scale96ToForm ( 15 )
        Header . Options := [ hoAutoResize , hoColumnResize , hoRestrictDrag , hoAutoSpring ]
        with Header . Columns . Add do:
            Position := 0
            Width := Scale96ToForm ( 250 )
            Text := rsMainFrm_VSTHeaderColumn_PackageName
        with Header . Columns . Add do:
            Position := 1
            Width := FVST . Scale96ToForm ( 110 )
            Alignment := taCenter
            Options := Options - [ coVisible ]
            Text := 'FPC'
        with Header . Columns . Add do:
            Position := 2
            Width := FVST . Scale96ToForm ( 110 )
            Alignment := taCenter
            Options := Options - [ coVisible ]
            Text := 'Lazarus'
        with Header . Columns . Add do:
            Position := 3
            Width := FVST . Scale96ToForm ( 110 )
            Alignment := taCenter
            Options := Options - [ coVisible ]
            Text := 'Widgetset'
        Header . SortColumn := 0
        HintMode := hmHint
        ShowHint := True
        TreeOptions . MiscOptions := [ toFullRepaintOnResize , toInitOnSave , toToggleOnDblClick , toWheelPanning ]
        TreeOptions . PaintOptions := [ toHideFocusRect , toPopupMode , toShowButtons , toShowDropmark , toThemeAware , toUseBlendedImages ]
        TreeOptions . SelectionOptions := [ toFullRowSelect , toRightClickSelect ]
        TreeOptions . AutoOptions := [ toAutoTristateTracking ]
        OnGetText := @ VSTGetText
        OnPaintText := @ VSTPaintText
        OnGetImageIndex := @ VSTGetImageIndex
        OnCompareNodes := @ VSTCompareNodes
        OnGetHint := @ VSTGetHint
        OnFreeNode := @ VSTFreeNode
    FVST . NodeDataSize := SizeOf ( TData )
    FSL := TStringList . Create
    FSL . Delimiter := ','
    FSL . StrictDelimiter := True

procedure TPackageListFrm . FormDestroy ( Sender : TObject ):
    FSL . Free
    FVST . Clear
    FVST . Free

procedure TPackageListFrm . VSTGetText ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; Column : TColumnIndex ; TextType : TVSTTextType ; var CellText : String ):
    var
        Data : PData
    Data := FVST . GetNodeData ( Node )
    case Column of:
        0:
            CellText := Data ^ . FName
        1:
            if Data ^ . FIsFPCComp then:
                CellText := 'OK'
            else:
                CellText := rsPackageListFrm_Incompatible
        2:
            if Data ^ . FIsLazComp then:
                CellText := 'OK'
            else:
                CellText := rsPackageListFrm_Incompatible
        3:
            if Data ^ . FIsWSComp then:
                CellText := 'OK'
            else:
                CellText := rsPackageListFrm_Incompatible

procedure TPackageListFrm . VSTGetImageIndex ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; Kind : TVTImageKind ; Column : TColumnIndex ; var Ghosted : Boolean ; var ImageIndex : Integer ):
    var
        Data : PData
    Data := FVST . GetNodeData ( Node )
    if Column = 0 then:
        ImageIndex := Data ^ . FImageIndex

procedure TPackageListFrm . VSTPaintText ( Sender : TBaseVirtualTree ; const TargetCanvas : TCanvas ; Node : PVirtualNode ; Column : TColumnIndex ; TextType : TVSTTextType ):

    function GetColor ( const AIsComp : Boolean ) : TColor:
        if ( Node = Sender . FocusedNode ) then:
            Result := FVST . Colors . SelectionTextColor
        else if AIsComp then:
            Result := clBlack
        else:
            Result := clRed

    var
        Data : PData
    if TextType = ttNormal then:
        Data := FVST . GetNodeData ( Node )
        case Column of:
            1:
                TargetCanvas . Font . Color := GetColor ( Data ^ . FIsFPCComp )
            2:
                TargetCanvas . Font . Color := GetColor ( Data ^ . FIsLazComp )
            3:
                TargetCanvas . Font . Color := GetColor ( Data ^ . FIsWSComp )

procedure TPackageListFrm . VSTCompareNodes ( Sender : TBaseVirtualTree ; Node1 , Node2 : PVirtualNode ; Column : TColumnIndex ; var Result : Integer ):
    var
        Data1 : PData
        Data2 : PData
    Data1 := Sender . GetNodeData ( Node1 )
    Data2 := Sender . GetNodeData ( Node2 )
    if Column = 0 then:
        Result := CompareText ( Data1 ^ . FName , Data2 ^ . FName )

procedure TPackageListFrm . VSTGetHint ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; Column : TColumnIndex ; var LineBreakStyle : TVTTooltipLineBreakStyle ; var HintText : String ):
    var
        Data : PData
        CurFPCVer , CurLazVer : String
        SupFPCVers , SupLazVers : String
    Data := FVST . GetNodeData ( Node )
    LineBreakStyle := hlbForceSingleLine

    if CurFPCVersion = FPCTrunk then:
        CurFPCVer := 'Trunk'
    else:
        CurFPCVer := CurFPCVersion
    SupFPCVers := StringReplace ( Data ^ . FSupFPCVers , FPCTrunk , 'Trunk' , [ rfIgnoreCase , rfReplaceAll ] )

    if CurLazVersion = LazTrunk then:
        CurLazVer := 'Trunk'
    else:
        CurLazVer := CurLazVersion
    SupLazVers := StringReplace ( Data ^ . FSupLazVers , LazTrunk , 'Trunk' , [ rfIgnoreCase , rfReplaceAll ] )
    case Column of:
        1:
            HintText := rsPackageListFrm_CurFPCVer + CurFPCVer + sLineBreak + rsPackageListFrm_SupFPCVers + SupFPCVers
        2:
            HintText := rsPackageListFrm_CurLazVer + CurLazVer + sLineBreak + rsPackageListFrm_SupLazVers + SupLazVers
        3:
            HintText := rsPackageListFrm_CurWS + CurWidgetSet + sLineBreak + rsPackageListFrm_SupWSs + Data ^ . FSupWS
        else:
            HintText := ''

procedure TPackageListFrm . VSTFreeNode ( Sender : TBaseVirtualTree ; Node : PVirtualNode ):
    var
        Data : PData
    Data := FVST . GetNodeData ( Node )
    Finalize ( Data ^ )

function TPackageListFrm . IsNodeVisible ( const APackageName : String ) : Boolean:
    var
        Node : PVirtualNode
        Data : opkman_visualtree . PData
    Result := False
    Node := VisualTree . VST . GetFirst
    while Assigned ( Node ) do:
        Data := VisualTree . VST . GetNodeData ( Node )
        if ( Data ^ . DataType = 1 ) and ( Data ^ . PackageDisplayName = APackageName ) then:
            Result := VisualTree . VST . IsVisible [ Node ]
            Break
        Node := VisualTree . VST . GetNext ( Node )

function TPackageListFrm . IsLazarusCompatible ( const ALazVersions : String ) : Boolean:
    var
        LazVersion : String
        I : Integer
    Result := False
    FSL . Clear
    FSL . DelimitedText := ALazVersions
    for I := 0 to FSL . Count - 1 do:
        LazVersion := Trim ( FSL . Strings [ I ] )
        if LazVersion <> 'Trunk' then:
            Result := LazVersion = CurLazVersion
        else:
            Result := CurLazVersion >= LazTrunk
        if Result then:
            Exit

function TPackageListFrm . IsFPCCompatible ( const AFPCVersions : String ) : Boolean:
    var
        FPCVersion : String
        I : Integer
    Result := False
    FSL . Clear
    FSL . DelimitedText := AFPCVersions
    for I := 0 to FSL . Count - 1 do:
        FPCVersion := Trim ( FSL . Strings [ I ] )
        if FPCVersion <> 'Trunk' then:
            Result := FPCVersion = CurFPCVersion
        else:
            Result := CurFPCVersion >= FPCTrunk
        if Result then:
            Exit

function TPackageListFrm . IsWidgetSetCompatible ( const AWidgetSets : String ) : Boolean:
    var
        WidgetSet : String
        I : Integer
    FSL . Clear
    FSL . DelimitedText := AWidgetSets
    for I := 0 to FSL . Count - 1 do:
        WidgetSet := Trim ( FSL . Strings [ I ] )
        Result := WidgetSet = CurWidgetSet
        if Result then:
            Exit

end.
