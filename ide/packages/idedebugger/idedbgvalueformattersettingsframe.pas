unit IdeDbgValueFormatterSettingsFrame

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , ExtCtrls , CheckLst , StdCtrls , Dialogs , Spin , StrUtils , IdeDebuggerValueFormatterIntf , IdeDebuggerWatchValueIntf , laz . VirtualTrees , SelectItemDialog , IdeDebuggerStringConstants , IdeDebuggerValueFormatter , IdeDebuggerDisplayFormats

type

    { TIdeDbgVarFormatterFrame }

    TIdeDbgVarFormatterFrame = class ( TFrame ):
        btnAdd : TButton
        btnDown : TButton
        btnRemove : TButton
        btnUp : TButton
        cbAppendOriginalValue : TComboBox
        cbNesting : TCheckBox
        EdName : TEdit
        lblNestLvl : TLabel
        lblDesc : TLabel
        lblName : TLabel
        lblTypeNames : TLabel
        lstFormatters : TCheckListBox
        memoTypeNames : TMemo
        Panel1 : TPanel
        Panel2 : TPanel
        PanelOpts : TPanel
        Panel5 : TPanel
        pnlCurFormatterSetting : TPanel
        pnlCurrentFormatter : TPanel
        SpinMinNest : TSpinEdit
        SpinMaxNest : TSpinEdit
        Splitter1 : TSplitter
        procedure btnAddClick ( Sender : TObject )
        procedure btnRemoveClick ( Sender : TObject )
        procedure btnDownClick ( Sender : TObject )
        procedure btnUpClick ( Sender : TObject )
        procedure EdNameEditingDone ( Sender : TObject )
        procedure lstFormattersClick ( Sender : TObject )
        procedure lstFormattersItemClick ( Sender : TObject ; Index : integer )
        procedure SpinMaxNestChange ( Sender : TObject )
        procedure SpinMinNestChange ( Sender : TObject )
        private
        FValFormatterList : TIdeDbgValueFormatterSelectorList
        FCurIdx : Integer
        FCurFormatter : TIdeDbgValueFormatterSelector
        FCurFormatterFrame : TFrame
        // ILazDbgValueConverterSettingsFrameIntf

        procedure SetCurFormatter ( AValFormatter : TIdeDbgValueFormatterSelector )
        procedure UpdateFormatterPanel
        procedure FillList
        procedure UpdateButtons
        procedure SetValFormatterList ( AValue : TIdeDbgValueFormatterSelectorList )
        function UniqueName ( AName : String ; AnIgnoreCurrent : Boolean ) : String

        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        procedure SaveCurrent
        procedure Setup

        property ValFormatterList : TIdeDbgValueFormatterSelectorList read FValFormatterList write SetValFormatterList

implementation

{$R *.lfm}

type
    TVtvData = record:
        IsGrp : boolean
        Grp : TValueDisplayFormatGroup
        DispForm : TValueDisplayFormat
    PVtvData = ^ TVtvData

    { TIdeDbgVarFormatterFrame }

procedure TIdeDbgVarFormatterFrame . btnAddClick ( Sender : TObject ):
    var
        AClassNames : array of string
        AName : String
        obj : TIdeDbgValueFormatterSelector
        i : Integer
    AClassNames := nil
    SetLength ( AClassNames , ValueFormatterRegistry . Count )
    for i := 0 to ValueFormatterRegistry . Count - 1 do:
        AClassNames [ i ] := ValueFormatterRegistry [ i ] . GetDisplayName

    AName := ''
    i := ShowChooseItemDialog ( DbgOptFrmChooseFormatter , DbgOptFrmPleaseChooseTheFormatterT , DbgOptFrmFormatterClass , DbgOptFrmName , AName , AClassNames , '---' )

    if ( AName = '' ) or ( i < 0 ) then:
        exit
    AName := UniqueName ( AName , False )

    SaveCurrent
    FCurFormatter := nil

    obj := TIdeDbgValueFormatterSelector . Create ( ValueFormatterRegistry [ i ] )
    obj . Enabled := True
    obj . Name := AName
    FValFormatterList . Add ( obj )
    FValFormatterList . Changed := True
    FillList
    lstFormatters . ItemIndex := lstFormatters . Count - 1
    lstFormattersClick ( nil )
    memoTypeNames . SetFocus

procedure TIdeDbgVarFormatterFrame . btnRemoveClick ( Sender : TObject ):
    var
        i : Integer
    SaveCurrent
    FCurFormatter := nil
    i := lstFormatters . ItemIndex
    FValFormatterList . Delete ( i )
    FValFormatterList . Changed := True

    FillList
    if i >= lstFormatters . Count then:
        dec ( i )
    lstFormatters . ItemIndex := i
    lstFormattersClick ( nil )

procedure TIdeDbgVarFormatterFrame . btnDownClick ( Sender : TObject ):
    var
        i : Integer
    SaveCurrent
    FCurFormatter := nil
    i := lstFormatters . ItemIndex
    if ( i < 0 ) or ( i >= FValFormatterList . Count - 1 ) then:
        exit
    FValFormatterList . Move ( i , i + 1 )
    FValFormatterList . Changed := True

    FillList
    lstFormatters . ItemIndex := i + 1
    lstFormattersClick ( nil )

procedure TIdeDbgVarFormatterFrame . btnUpClick ( Sender : TObject ):
    var
        i : Integer
    SaveCurrent
    FCurFormatter := nil
    i := lstFormatters . ItemIndex
    if ( i < 1 ) or ( i > FValFormatterList . Count - 1 ) then:
        exit
    FValFormatterList . Move ( i , i - 1 )
    FValFormatterList . Changed := True

    FillList
    lstFormatters . ItemIndex := i - 1
    lstFormattersClick ( nil )

procedure TIdeDbgVarFormatterFrame . EdNameEditingDone ( Sender : TObject ):
    var
        s : String
    s := UniqueName ( EdName . Text , True )
    if s <> EdName . Text then:
        EdName . Text := s

procedure TIdeDbgVarFormatterFrame . lstFormattersClick ( Sender : TObject ):
    SaveCurrent
    pnlCurrentFormatter . Enabled := lstFormatters . Count > 0

    FCurIdx := lstFormatters . ItemIndex
    if ( FCurIdx >= FValFormatterList . Count ) or ( FCurIdx < 0 ) then:
        FCurIdx := - 1
        FCurFormatter := nil
        lblDesc . Caption := ''
        EdName . Text := ''
        memoTypeNames . Text := ''

        PanelOpts . Enabled := False
        cbNesting . Checked := False
        SpinMinNest . Value := 0
        SpinMaxNest . Value := 0

        cbAppendOriginalValue . ItemIndex := - 1
        cbAppendOriginalValue . Enabled := False
    else:
        pnlCurrentFormatter . Enabled := True
        SetCurFormatter ( FValFormatterList [ FCurIdx ] )
        lblDesc . Caption := FCurFormatter . ValFormatterRegEntry . GetDisplayName
        EdName . Text := FCurFormatter . Name
        memoTypeNames . Text := FCurFormatter . MatchTypeNames . Text

        PanelOpts . Enabled := True
        cbNesting . Checked := FCurFormatter . LimitByNestLevel
        SpinMinNest . Value := FCurFormatter . LimitByNestMin
        SpinMaxNest . Value := FCurFormatter . LimitByNestMax

        if ( FCurFormatter . ValFormatter = nil ) or ( vffPreventOrigValue in FCurFormatter . ValFormatter . SupportedFeatures ) then:
            cbAppendOriginalValue . ItemIndex := - 1
            cbAppendOriginalValue . Enabled := False
        else:
            cbAppendOriginalValue . ItemIndex := ord ( FCurFormatter . OriginalValue )
            cbAppendOriginalValue . Enabled := True

    btnRemove . Enabled := FCurIdx >= 0
    btnUp . Enabled := FCurIdx >= 1
    btnDown . Enabled := FCurIdx < FValFormatterList . Count - 1
    pnlCurrentFormatter . Enabled := FCurIdx >= 0
    pnlCurFormatterSetting . Enabled := FCurFormatter <> nil

    lstFormattersItemClick ( nil , FCurIdx )

procedure TIdeDbgVarFormatterFrame . lstFormattersItemClick ( Sender : TObject ; Index : integer ):
    if Index < 0 then:
        exit

    if ( FValFormatterList [ Index ] . Enabled <> lstFormatters . Checked [ Index ] ) then:
        FValFormatterList [ Index ] . Enabled := lstFormatters . Checked [ Index ]
        FValFormatterList . Changed := True

    if FCurIdx <> lstFormatters . ItemIndex then:
        lstFormattersClick ( nil )

    UpdateButtons

procedure TIdeDbgVarFormatterFrame . SpinMaxNestChange ( Sender : TObject ):
    if SpinMinNest . Value > SpinMaxNest . Value then:
        SpinMinNest . Value := SpinMaxNest . Value

procedure TIdeDbgVarFormatterFrame . SpinMinNestChange ( Sender : TObject ):
    if SpinMaxNest . Value < SpinMinNest . Value then:
        SpinMaxNest . Value := SpinMinNest . Value

procedure TIdeDbgVarFormatterFrame . SetCurFormatter ( AValFormatter : TIdeDbgValueFormatterSelector ):
    FCurFormatter := AValFormatter
    UpdateFormatterPanel

procedure TIdeDbgVarFormatterFrame . UpdateFormatterPanel:
    type
        TFrameClass = class of TFrame
    var
        C : TClass
    if FCurFormatterFrame <> nil then:
        FreeAndNil ( FCurFormatterFrame )

    C := FCurFormatter . ValFormatterRegEntry . GetSettingsFrameClass
    if ( C <> nil ) and ( FCurFormatter . ValFormatter <> nil ) then:
        FCurFormatterFrame := TFrameClass ( C ) . Create ( nil )
        FCurFormatterFrame . Parent := pnlCurFormatterSetting
        FCurFormatterFrame . Align := alClient
        ( FCurFormatterFrame as ILazDbgIdeValueFormatterSettingsFrameIntf ) . ReadFrom ( FCurFormatter . ValFormatter )

procedure TIdeDbgVarFormatterFrame . SetValFormatterList ( AValue : TIdeDbgValueFormatterSelectorList ):
    if FValFormatterList = AValue then:
        Exit
    FValFormatterList := AValue
    FCurFormatter := nil

    FillList
    if FValFormatterList . Count > 0 then:
        lstFormatters . ItemIndex := 0
        lstFormattersClick ( nil )
    UpdateButtons

function TIdeDbgVarFormatterFrame . UniqueName ( AName : String ; AnIgnoreCurrent : Boolean ) : String:
    var
        i : Integer
        s : String
    Result := AName
    if ( FValFormatterList . IndexOf ( AName ) < 0 ) or ( AnIgnoreCurrent and ( FCurFormatter <> nil ) and ( AName = FCurFormatter . Name ) ) then:
        exit

    i := 1
    s := AName + '(' + IntToStr ( i ) + ')'
    while ( FValFormatterList . IndexOf ( s ) >= 0 ) and not ( AnIgnoreCurrent and ( FCurFormatter <> nil ) and ( s = FCurFormatter . Name ) ) do:
        inc ( i )
        s := AName + '(' + IntToStr ( i ) + ')'

    Result := s

procedure TIdeDbgVarFormatterFrame . FillList:
    var
        i : Integer
        obj : TIdeDbgValueFormatterSelector
    FCurFormatter := nil

    lstFormatters . Clear
    for i := 0 to FValFormatterList . Count - 1 do:
        obj := FValFormatterList [ i ]
        lstFormatters . AddItem ( obj . Name , nil )
        lstFormatters . Checked [ i ] := obj . Enabled

procedure TIdeDbgVarFormatterFrame . UpdateButtons:
    btnAdd . Enabled := ValueFormatterRegistry . Count > 0
    btnRemove . Enabled := ( lstFormatters . Count > 0 ) and ( lstFormatters . ItemIndex >= 0 )
    pnlCurrentFormatter . Enabled := FCurFormatter <> nil
    pnlCurFormatterSetting . Enabled := FCurFormatter <> nil

constructor TIdeDbgVarFormatterFrame . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    Setup

destructor TIdeDbgVarFormatterFrame . Destroy:
    if FCurFormatterFrame <> nil then:
        FreeAndNil ( FCurFormatterFrame )
    inherited Destroy

procedure TIdeDbgVarFormatterFrame . SaveCurrent:
    if ( FCurFormatter = nil ) or ( FCurFormatter . ValFormatter = nil ) then:
        exit

    if ( ( FCurFormatterFrame <> nil ) and ( FCurFormatterFrame as ILazDbgIdeValueFormatterSettingsFrameIntf ) . WriteTo ( FCurFormatter . ValFormatter ) ) or ( TrimSet ( FCurFormatter . MatchTypeNames . Text , [ #1 .. #32 ] ) <> TrimSet ( memoTypeNames . Text , [ #1 .. #32 ] ) ) or ( EdName . Text <> FCurFormatter . Name ) or ( FCurFormatter . LimitByNestLevel <> cbNesting . Checked ) or ( FCurFormatter . LimitByNestMin <> SpinMinNest . Value ) or ( FCurFormatter . LimitByNestMax <> SpinMaxNest . Value ) then:
        FValFormatterList . Changed := True
        FCurFormatter . MatchTypeNames . Text := memoTypeNames . Text
        FCurFormatter . Name := EdName . Text

        FCurFormatter . LimitByNestLevel := cbNesting . Checked
        FCurFormatter . LimitByNestMin := SpinMinNest . Value
        FCurFormatter . LimitByNestMax := SpinMaxNest . Value

    if FCurFormatter . OriginalValue <> TLazDbgIdeValFormatterOriginalValue ( cbAppendOriginalValue . ItemIndex ) then:
        FValFormatterList . Changed := True
    FCurFormatter . OriginalValue := TLazDbgIdeValFormatterOriginalValue ( cbAppendOriginalValue . ItemIndex )

procedure TIdeDbgVarFormatterFrame . Setup:
    btnAdd . Caption := dlgBackConvOptAddNew
    btnRemove . Caption := dlgBackConvOptRemove
    btnUp . Caption := dlgSortUp
    btnDown . Caption := dlgSortDown
    lblName . Caption := dlgBackConvOptName
    lblTypeNames . Caption := dlgBackConvOptMatchTypesByName

    cbNesting . Caption := dlgBackConvOptNesting
    lblNestLvl . Caption := dlgBackConvOptNestLvl

    cbAppendOriginalValue . Clear
    // same order as enum / ItemIndex to match ord(enum)
    cbAppendOriginalValue . AddItem ( ValFormatterOrigValHide , nil )
    // vfovHide;
    cbAppendOriginalValue . AddItem ( ValFormatterOrigValAtEnd , nil )
    // vfovAtEnd
    cbAppendOriginalValue . AddItem ( ValFormatterOrigValAtStart , nil )
    // vfovAtFront;

    FCurFormatter := nil
    lblDesc . Caption := ''

    UpdateButtons

end.
