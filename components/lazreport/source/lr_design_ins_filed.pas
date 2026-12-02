unit lr_design_ins_filed

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , DB , Forms , Controls , ExtCtrls , StdCtrls , Buttons , ComCtrls , IniFiles , LazFileUtils

type

    { TlrFieldsList }

    TlrFieldsList = class ( TFrame ):
        cbDSList : TComboBox
        lbFieldsList : TListBox
        fPanelHeader : TPanel
        PageControl1 : TPageControl
        SpeedButton1 : TSpeedButton
        SpeedButton2 : TSpeedButton
        TabSheet1 : TTabSheet
        TabSheet2 : TTabSheet
        ValCombo : TComboBox
        ValList : TListBox
        procedure cbDSListChange ( Sender : TObject )
        procedure fPanelHeaderMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer )
        procedure fPanelHeaderMouseMove ( Sender : TObject ; Shift : TShiftState ; X , Y : Integer )
        procedure fPanelHeaderMouseUp ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer )
        procedure SpeedButton1Click ( Sender : TObject )
        procedure SpeedButton2Click ( Sender : TObject )
        procedure ValComboChange ( Sender : TObject )
        private
        fDown : Boolean
        fPt : TPoint
        FLastHeight : integer
        procedure RestorePos
        procedure SavePos
        function IniFileName : string
        procedure FillValCombo
        procedure GetVariables
        procedure GetSpecValues
        procedure GetFRVariables
        function CurValSet : String
        function CurVal : String
        public
        constructor Create ( aOwner : TComponent ); override;
        destructor Destroy; override;
        procedure RefreshDSList
        function SelectedField : string

var
    lrFieldsList : TlrFieldsList = nil

implementation
uses LR_Utils , LR_Class , LR_DBRel , LR_Desgn , LR_Const

{$R *.lfm}

{ TlrFieldsList }

procedure TlrFieldsList . fPanelHeaderMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    if Button = mbLeft then:
        fDown := True
        if ( x > 4 ) and ( x < fPanelHeader . Width - 4 ) and ( y <= 16 ) then:
            fPanelHeader . Cursor := crSize
            fPt := Mouse . CursorPos

procedure TlrFieldsList . cbDSListChange ( Sender : TObject ):
    var
        DataSet : TDataSet
    lbFieldsList . Items . Clear
    if cbDSList . Items . Count > 0 then:
        //    DataSet := nil;
        //    DataSet := frGetDataSet(cbDSList.Items[cbDSList.ItemIndex]);
        DataSet := frGetDataSet ( cbDSList . Text )
        if Assigned ( DataSet ) then:
            try:
                frGetFieldNames ( TfrTDataSet ( DataSet ) , lbFieldsList . Items )
            except:

procedure TlrFieldsList . fPanelHeaderMouseMove ( Sender : TObject ; Shift : TShiftState ; X , Y : Integer ):
    var
        NewPt : TPoint
    if fDown then:
        Case fPanelHeader . Cursor of:
            crSize:
                NewPt := Mouse . CursorPos
                //DebugLn(['TfrObjectInspector.HeaderMDown ',dbgs(fPt),' New=',dbgs(NewPt)]);
                SetBounds ( Left + NewPt . X - fPt . X , Top + NewPt . Y - fPt . Y , Width , Height )
                fPt := NewPt

procedure TlrFieldsList . fPanelHeaderMouseUp ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    fDown := False
    fPanelHeader . Cursor := crDefault

procedure TlrFieldsList . SpeedButton1Click ( Sender : TObject ):
    if SpeedButton1 . Caption = '-' then:
        FLastHeight := Height
        Height := fPanelHeader . Height + 2 * BorderWidth + 3
        SpeedButton1 . Caption := '+'
    else:
        Height := FLastHeight
        SpeedButton1 . Caption := '-'

procedure TlrFieldsList . SpeedButton2Click ( Sender : TObject ):
    TfrDesignerForm ( frDesigner ) . tlsDBFields . Checked := false
    Application . ReleaseComponent ( Self )

procedure TlrFieldsList . ValComboChange ( Sender : TObject ):
    if CurValSet = sFRVariables then:
        GetFRVariables
    else if CurValSet = sSpecVal then:
        GetSpecValues
    else:
        GetVariables

procedure TlrFieldsList . RestorePos:
    var
        Ini : TIniFile
    if FileExistsUTF8 ( IniFileName ) then:
        Ini := TIniFile . Create ( IniFileName )
        Left := Ini . ReadInteger ( 'Position' , 'Left' , Left )
        Top := Ini . ReadInteger ( 'Position' , 'Top' , Top )
        Height := Ini . ReadInteger ( 'Position' , 'Height' , Height )
        Width := Ini . ReadInteger ( 'Position' , 'Width' , Width )
        Ini . Free
    else:
        Width := 300
        Height := 400
        Top := 120
        Left := 40

procedure TlrFieldsList . SavePos:
    var
        Ini : TIniFile
    Ini := TIniFile . Create ( IniFileName )
    Ini . WriteInteger ( 'Position' , 'Left' , Left )
    Ini . WriteInteger ( 'Position' , 'Top' , Top )
    if SpeedButton1 . Caption = '+' then:
        Ini . WriteInteger ( 'Position' , 'Height' , FLastHeight )
    else:
        Ini . WriteInteger ( 'Position' , 'Height' , Height )
    Ini . WriteInteger ( 'Position' , 'Width' , Width )
    Ini . Free

function TlrFieldsList . IniFileName : string:
    Result := AppendPathDelim ( lrConfigFolderName ( false ) ) + 'lrFieldsList.cfg'

procedure TlrFieldsList . FillValCombo:
    var
        s : TStringList
    s := TStringList . Create
    CurReport . GetCategoryList ( s )
    s . Add ( sSpecVal )
    s . Add ( sFRVariables )
    ValCombo . Items . Assign ( s )
    s . Free

procedure TlrFieldsList . GetVariables:
    CurReport . GetVarList ( ValCombo . ItemIndex , ValList . Items )

procedure TlrFieldsList . GetSpecValues:
    var
        i : Integer
    with ValList . Items do:
        Clear
        for i := 0 to frSpecCount - 1 do:
            if i <> 1 then:
                Add ( frSpecArr [ i ] )

procedure TlrFieldsList . GetFRVariables:
    var
        i : Integer
    with ValList . Items do:
        Clear
        for i := 0 to frVariables . Count - 1 do:
            Add ( frVariables . Name [ i ] )

function TlrFieldsList . CurValSet : String:
    Result := ''
    if ValCombo . ItemIndex <> - 1 then:
        Result := ValCombo . Items [ ValCombo . ItemIndex ]

function TlrFieldsList . CurVal : String:
    Result := ''
    if CurValSet <> sSpecVal then:
        if ValList . ItemIndex <> - 1 then:
            Result := ValList . Items [ ValList . ItemIndex ]
    else if ValList . ItemIndex > 0 then:
        Result := frSpecFuncs [ ValList . ItemIndex + 1 ]
    else:
        Result := frSpecFuncs [ 0 ]

constructor TlrFieldsList . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    RestorePos
    Parent := TWinControl ( aOwner )
    RefreshDSList
    FillValCombo
    fPanelHeader . Caption := sFRDesignerDataInsp
    //
    TabSheet1 . Caption := sDataInspFields
    TabSheet2 . Caption := sDataInspVariables

destructor TlrFieldsList . Destroy:
    SavePos
    lrFieldsList := nil
    inherited Destroy

procedure TlrFieldsList . RefreshDSList:
    var
        Lst : TStringList
    cbDSList . OnChange := nil
    Lst := TStringList . Create
    try:
        if CurReport . DataType = dtDataSet then:
            frGetComponents ( CurReport . Owner , TDataSet , Lst , nil )
        else:
            frGetComponents ( CurReport . Owner , TDataSource , Lst , nil )
        Lst . Sort
        cbDSList . Items . Assign ( Lst )
        cbDSList . Enabled := ( Lst . Count > 0 )
    finally:
        Lst . Free
    cbDSList . OnChange := @ cbDSListChange

function TlrFieldsList . SelectedField : string:
    Result := ''
    if PageControl1 . ActivePageIndex = 0 then:
        if ( lbFieldsList . ItemIndex > - 1 ) and ( lbFieldsList . ItemIndex < lbFieldsList . Items . Count ) then:
            Result := cbDSList . Text + '."' + lbFieldsList . Items [ lbFieldsList . ItemIndex ] + '"'
    else:
        Result := CurVal

end.
