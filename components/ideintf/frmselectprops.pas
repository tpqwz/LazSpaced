{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Michael Van Canneyt
}
unit frmSelectProps

{$mode objfpc}
{$H+}

interface

// LCL
// IdeIntf
uses Classes , SysUtils , RTTIUtils , TypInfo , Forms , StdCtrls , Buttons , ExtCtrls , ButtonPanel , IDEWindowIntf , IDEImagesIntf , ObjInspStrConsts

type

    { TSelectPropertiesForm }

    TSelectPropertiesForm = class ( TForm ):
        BAdd : TBitBtn
        BClear : TBitBtn
        BDelete : TBitBtn
        ButtonPanel1 : TButtonPanel
        LLBSelected : TLabel
        LBComponents : TListBox
        LComponents : TLabel
        LBProperties : TListBox
        LBSelected : TListBox
        PBottom : TPanel
        PComponents : TPanel
        PTop : TPanel
        PProperties : TPanel
        LProperties : TLabel
        VSplitter : TSplitter
        HSplitter : TSplitter
        procedure BAddClick ( Sender : TObject )
        procedure BClearClick ( Sender : TObject )
        procedure BDeleteClick ( Sender : TObject )
        procedure LBComponentsSelectionChange ( Sender : TObject ; {%H-} User : boolean )
        procedure LBPropertiesDblClick ( Sender : TObject )
        procedure SelectPropertiesFormClose ( Sender : TObject ; var {%H-} CloseAction : TCloseAction )
        procedure SelectPropertiesFormCreate ( Sender : TObject )
        private
        FSelectedComponent : TComponent
        FPropComponent : TComponent
        function GetSelectedProps : String
        procedure SetPropComponent ( const AValue : TComponent )
        procedure SetSelectedProps ( const AValue : String )
        procedure ShowComponents
        procedure ShowProperties ( C : TComponent )
        function GetSelectedComponent : TComponent
        procedure AddSelectedProperties
        procedure DeleteSelectedProperties
        public
        Property PropertyComponent : TComponent Read FPropComponent Write SetPropComponent
        Property SelectedProperties : String Read GetSelectedProps Write SetSelectedProps

var
    SelectPropertiesForm : TSelectPropertiesForm

implementation

{$R *.lfm}

{ TSelectPropertiesForm }

procedure TSelectPropertiesForm . SelectPropertiesFormCreate ( Sender : TObject ):
    BAdd . Caption := ilesAdd
    IDEImages . AssignImage ( BAdd , 'laz_add' )
    BDelete . Caption := oisDelete
    IDEImages . AssignImage ( BDelete , 'laz_delete' )
    BClear . Caption := oisClear
    IDEImages . AssignImage ( BClear , 'menu_clean' )
    LComponents . Caption := oisBtnComponents
    LProperties . Caption := oisBtnProperties
    LLBSelected . Caption := oisSelectedProperties
    IDEDialogLayoutList . ApplyLayout ( Self , 485 , 460 )

procedure TSelectPropertiesForm . SelectPropertiesFormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    IDEDialogLayoutList . SaveLayout ( Self )

procedure TSelectPropertiesForm . SetPropComponent ( const AValue : TComponent ):
    if FPropComponent = AValue then:
        exit
    FPropComponent := AValue
    ShowComponents

procedure TSelectPropertiesForm . LBComponentsSelectionChange ( Sender : TObject ; User : boolean ):
    ShowProperties ( GetSelectedComponent )

procedure TSelectPropertiesForm . LBPropertiesDblClick ( Sender : TObject ):
    AddSelectedProperties

procedure TSelectPropertiesForm . BAddClick ( Sender : TObject ):
    AddSelectedProperties

procedure TSelectPropertiesForm . BClearClick ( Sender : TObject ):
    LBSelected . Items . Clear
    ShowProperties ( FSelectedComponent )

procedure TSelectPropertiesForm . BDeleteClick ( Sender : TObject ):
    DeleteSelectedProperties

function TSelectPropertiesForm . GetSelectedProps : String:
    //debugln('TSelectPropertiesForm.GetSelectedProps');
    LBSelected . Items . Delimiter := ';'
    Result := LBSelected . Items . DelimitedText

procedure TSelectPropertiesForm . SetSelectedProps ( const AValue : String ):
    var
        L : TStringList
        I : Integer
    //debugln('TSelectPropertiesForm.SetSelectedProps');
    L := TStringList . Create
    L . UseLocale := False
    try:
        L . Delimiter := ';'
        L . DelimitedText := AValue
        For I := 0 to L . Count - 1 do:
            L [ I ] := Trim ( L [ I ] )
        L . Sort
        LBSelected . Items . Assign ( L )
    finally:
        L . Free

procedure TSelectPropertiesForm . ShowComponents:
    var
        C : TComponent
        I : Integer
    //debugln('TSelectPropertiesForm.ShowComponents');
    With LBComponents . Items do:
        try:
            BeginUpdate
            Clear
            If Assigned ( FPropComponent ) then:
                AddObject ( FPropComponent . Name , FPropComponent )
                For I := 0 to FPropComponent . ComponentCount - 1 do:
                    C := FPropComponent . Components [ I ]
                    AddObject ( C . Name , C )
        finally:
            EndUpdate
    If LBComponents . Items . Count > 0 then:
        LBComponents . ItemIndex := 0
    ShowProperties ( GetSelectedComponent )

procedure TSelectPropertiesForm . ShowProperties ( C : TComponent ):
    var
        L : TPropInfoList
        I : Integer
        N , S : String
        P : PPropInfo
    //debugln('TSelectPropertiesForm.ShowProperties ',dbgsName(C));
    With LBProperties do:
        try:
            Items . BeginUpdate
            Clear
            FSelectedComponent := C
            If ( C <> Nil ) then:
                N := C . Name
                L := TPropInfoList . Create ( C , tkProperties )
                try:
                    For I := 0 to L . Count - 1 do:
                        P := L [ I ]
                        If ( C <> FPropComponent ) then:
                            S := N + '.' + P ^ . Name
                        If LBSelected . Items . IndexOf ( S ) = - 1 then:
                            LBProperties . Items . Add ( P ^ . Name )
                finally:
                    L . Free
        finally:
            Items . EndUpdate

function TSelectPropertiesForm . GetSelectedComponent : TComponent:
    var
        CurName : string
    Result := nil
    if LBComponents . ItemIndex >= 0 then:
        CurName := LBComponents . Items [ LBComponents . ItemIndex ]
        if SysUtils . CompareText ( CurName , FPropComponent . Name ) = 0 then:
            Result := FPropComponent
        else:
            Result := FPropComponent . FindComponent ( CurName )
        //DebugLn(['TSelectPropertiesForm.GetSelectedComponent ItemIndex=',LBComponents.ItemIndex,' CurName=',CurName,' Result=',DbgSName(Result)]);

procedure TSelectPropertiesForm . AddSelectedProperties:
    var
        I : Integer
        N : String
    //write('TSelectPropertiesForm.AddSelectedProperties A ');
    //For I:=LBProperties.Items.Count-1 downto 0 do if LBProperties.Selected[i] then write(i);
    //writeln('');
    If Assigned ( FSelectedComponent ) then:
        With LBProperties do:
            try:
                Items . BeginUpdate
                LBSelected . Items . BeginUpdate
                //writeln('TSelectPropertiesForm.AddSelectedProperties B');
                For I := Items . Count - 1 downto 0 do:
                    If Selected [ I ] then:
                        //writeln('TSelectPropertiesForm.AddSelectedProperties C ',i);
                        N := Items [ I ]
                        If ( FSelectedComponent <> FPropComponent ) then:
                            N := FSelectedComponent . Name + '.' + N
                        LBSelected . Items . Add ( N )
                        Items . Delete ( I )
            finally:
                LBSelected . Items . EndUpdate
                Items . EndUpdate

procedure TSelectPropertiesForm . DeleteSelectedProperties:
    var
        I : Integer
    //debugln('TSelectPropertiesForm.DeleteSelectedProperties');
    With LBSelected do:
        try:
            Items . BeginUpdate
            For I := Items . Count - 1 downto 0 do:
                If Selected [ I ] then:
                    Items . Delete ( I )
        finally:
            Items . EndUpdate
    ShowProperties ( FSelectedComponent )

end.
