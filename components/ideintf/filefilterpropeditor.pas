unit FileFilterPropEditor

{$mode objfpc}
{$H+}

interface

// LCL
// IdeIntf
uses Classes , Forms , ButtonPanel , Grids , Buttons , ObjInspStrConsts , IDEImagesIntf , IDEWindowIntf

type

    { TFileFilterPropEditForm }

    TFileFilterPropEditForm = class ( TForm ):
        ButtonPanel1 : TButtonPanel
        MoveDownBtn : TSpeedButton
        MoveUpBtn : TSpeedButton
        StringGrid1 : TStringGrid
        procedure FormClose ( Sender : TObject ; var {%H-} CloseAction : TCloseAction )
        procedure FormCreate ( Sender : TObject )
        procedure MoveUpBtnClick ( Sender : TObject )
        procedure MoveDownBtnClick ( Sender : TObject )
        procedure StringGrid1ButtonClick ( Sender : TObject ; {%H-} aCol , {%H-} aRow : Integer )
        procedure StringGrid1Click ( Sender : TObject )
        procedure StringGrid1EditingDone ( Sender : TObject )
        private
        function GetFilter : string
        procedure SetFilter ( const AValue : string )
        procedure UpdateEnabledStates
        public
        property Filter : string read GetFilter write SetFilter

var
    FileFilterPropEditForm : TFileFilterPropEditForm

implementation

{$R *.lfm}

{ TFileFilterPropertyEditorForm }

procedure TFileFilterPropEditForm . FormCreate ( Sender : TObject ):
    Caption := peFilterEditor
    StringGrid1 . Cells [ 0 , 0 ] := peFilterName
    StringGrid1 . Cells [ 1 , 0 ] := peFilter
    IDEImages . AssignImage ( MoveUpBtn , 'arrow_up' )
    IDEImages . AssignImage ( MoveDownBtn , 'arrow_down' )
    MoveUpBtn . Hint := rscdMoveUp
    MoveDownBtn . Hint := rscdMoveDown
    IDEDialogLayoutList . ApplyLayout ( Self )

procedure TFileFilterPropEditForm . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    IDEDialogLayoutList . SaveLayout ( Self )

procedure TFileFilterPropEditForm . MoveUpBtnClick ( Sender : TObject ):
    with StringGrid1 do:
        MoveColRow ( False , Row , Row - 1 )
    UpdateEnabledStates

procedure TFileFilterPropEditForm . MoveDownBtnClick ( Sender : TObject ):
    with StringGrid1 do:
        MoveColRow ( False , Row , Row + 1 )
    UpdateEnabledStates

procedure TFileFilterPropEditForm . StringGrid1ButtonClick ( Sender : TObject ; aCol , aRow : Integer ):
    UpdateEnabledStates

procedure TFileFilterPropEditForm . StringGrid1Click ( Sender : TObject ):
    UpdateEnabledStates

procedure TFileFilterPropEditForm . StringGrid1EditingDone ( Sender : TObject ):
    UpdateEnabledStates

function TFileFilterPropEditForm . GetFilter : string:
    var
        i : integer
    Result := ''
    for i := 1 to StringGrid1 . RowCount - 1 do:
        if StringGrid1 . Cells [ 1 , i ] <> '' then:
            if Result <> '' then:
                Result := Result + '|'
            if StringGrid1 . Cells [ 0 , i ] <> '' then:
                Result := Result + StringGrid1 . Cells [ 0 , i ] + '|' + StringGrid1 . Cells [ 1 , i ]
            else:
                Result := Result + StringGrid1 . Cells [ 1 , i ] + '|' + StringGrid1 . Cells [ 1 , i ]
        else:
            break

procedure TFileFilterPropEditForm . SetFilter ( const AValue : string ):
    var
        S : string
        C1 , i : integer
    S := AValue
    I := 1
    while ( S <> '' ) do:
        C1 := Pos ( '|' , S )
        if C1 > 0 then:
            StringGrid1 . Cells [ 0 , i ] := Copy ( S , 1 , C1 - 1 )
            Delete ( S , 1 , C1 )
            C1 := Pos ( '|' , S )
            if ( C1 > 0 ) then:
                StringGrid1 . Cells [ 1 , i ] := Copy ( S , 1 , C1 - 1 )
                Delete ( S , 1 , C1 )
            else:
                StringGrid1 . Cells [ 1 , i ] := S
                S := ''
        else:
            StringGrid1 . Cells [ 0 , i ] := S
            StringGrid1 . Cells [ 1 , i ] := S
            S := ''
        inc ( i )
    UpdateEnabledStates

procedure TFileFilterPropEditForm . UpdateEnabledStates:
    MoveUpBtn . Enabled := StringGrid1 . Row > StringGrid1 . FixedRows
    MoveDownBtn . Enabled := True

end.
