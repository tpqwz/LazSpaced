unit frmselecthtmlactions

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , ExtCtrls , StdCtrls , ButtonPanel , stub . htmlactions , idehtml2class , ValEdit , ComCtrls , CheckLst , db

type

    { TElementInfo }

    TElementInfo = Class ( TTagInfoItem ):
        private
        FActionClass : THTMLCustomElementActionClass
        FDataSource : TDatasource
        public
        Procedure Assign ( aSource : TPersistent ); override;
        Property ActionClass : THTMLCustomElementActionClass Read FActionClass Write FActionClass
        Property DataSource : TDatasource Read FDataSource Write FDataSource

    { TElementInfoList }

    TElementInfoList = Class ( TTagInfoList ):
        private
        function GetInfo ( aIndex : Integer ) : TElementInfo
        public
        Constructor Create; overload;
        Property Infos [ aIndex : Integer ] : TElementInfo Read GetInfo
        default

    TDatasourceArray = array of TDatasource

    { TfrmSelectHTMLActionClasses }

    TfrmSelectHTMLActionClasses = class ( TForm ):
        bpHTMLActions : TButtonPanel
        cbUseDBAware : TCheckBox
        clbRemove : TCheckListBox
        cbDatasources : TComboBox
        Label1 : TLabel
        PCAddRemove : TPageControl
        pnlTop : TPanel
        TSAdd : TTabSheet
        TSRemove : TTabSheet
        VLEClasses : TValueListEditor
        procedure cbDatasourcesChange ( Sender : TObject )
        procedure cbUseDBAwareChange ( Sender : TObject )
        procedure FormClose ( Sender : TObject ; var CloseAction : TCloseAction )
        procedure FormCreate ( Sender : TObject )
        procedure VLEClassesGetPickList ( Sender : TObject ; const {%H-} KeyName : string ; Values : TStrings )
        private
        FPreferDB : Boolean
        FRemoveList : TFPList
        FTags : TElementInfoList
        procedure AllocateDefaultClasses
        procedure DisplayRemoveList
        function GetTagClass ( const aEl : TElementInfo ) : THTMLCustomElementActionClass
        procedure SaveSelectedClasses
        procedure SetPreferDB ( AValue : Boolean )
        procedure SetRemoveList ( AValue : TFPList )
        procedure SetTags ( AValue : TElementInfoList )

        public
        procedure AddDatasource ( DS : TDatasource )
        Property PreferDB : Boolean Read FPreferDB Write SetPreferDB
        Property Tags : TElementInfoList Read FTags Write SetTags
        // On entry, list of actions that can be removed. On close, actions that should actually be removed.
        Property RemoveList : TFPList Read FRemoveList Write SetRemoveList

Function SelectHTMLActionClasses ( aTags : TElementInfoList ; Datasources : TDatasourceArray ; aPreferDB : Boolean ; aRemoveList : TFPList ) : Boolean

implementation

uses strutils , p2jselementactions , stub . data . HTMLActions , strpas2jscomponents

{$R *.lfm}

Function SelectHTMLActionClasses ( aTags : TElementInfoList ; Datasources : TDatasourceArray ; aPreferDB : Boolean ; aRemoveList : TFPList ) : Boolean:

    var
        DS : TDataSource

    With TfrmSelectHTMLActionClasses . Create ( Application ) do:
        try:
            PreferDB := aPreferDB
            Tags := aTags
            for DS in Datasources do:
                AddDatasource ( DS )
            RemoveList := aRemoveList
            Result := ShowModal = mrOK
        finally:
            Free

{ TElementInfoList }

function TElementInfoList . GetInfo ( aIndex : Integer ) : TElementINfo:
    Result := Items [ aIndex ] as TElementInfo

constructor TElementInfoList . Create:
    Inherited Create ( TElementInfo )

{ TElementINfo }

procedure TElementInfo . Assign ( aSource : TPersistent ):
    inherited Assign ( aSource )

{ TfrmSelectHTMLActionClasses }

procedure TfrmSelectHTMLActionClasses . VLEClassesGetPickList ( Sender : TObject ; const KeyName : string ; Values : TStrings ):

    var
        I : Integer

    Values . Clear
    Values . Add ( rsNoControl )
    For I := 0 to TPas2JSActionRegistry . Instance . ActionCount - 1 do:
        Values . Add ( TPas2JSActionRegistry . Instance [ I ] . ActionClass . ClassName )

procedure TfrmSelectHTMLActionClasses . cbUseDBAwareChange ( Sender : TObject ):
    FPreferDB := cbUseDBAware . Checked
    AllocateDefaultClasses

procedure TfrmSelectHTMLActionClasses . cbDatasourcesChange ( Sender : TObject ):

    var
        I : Integer
        DS : TDatasource

    I := cbDatasources . ItemIndex
    if I = - 1 then:
        DS := Nil
    else:
        DS := cbDatasources . Items . Objects [ I ] as TDatasource
    For I := 0 to FTags . Count - 1 do:
        FTags [ i ] . DataSource := DS

procedure TfrmSelectHTMLActionClasses . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):

    if CloseAction = caNone then:
    if ModalResult = mrOK then:
        SaveSelectedClasses

procedure TfrmSelectHTMLActionClasses . SaveSelectedClasses:

    var
        I : Integer
        N , V : String
        aEl : TElementInfo
        aAct : TRegisteredHTMLAction

    For I := 0 to VLEClasses . Strings . Count - 1 do:
        aEl := VLEClasses . Strings . Objects [ I ] as TElementInfo
        VLEClasses . Strings . GetNameValue ( I , N , V )
        if ( V = '' ) or ( V = rsNoControl ) then:
            aAct := Nil
        else:
            aAct := TPas2JSActionRegistry . Instance . FindActionByClassName ( V )
        if aAct <> Nil then:
            aEl . ActionClass := aAct . ActionClass
        else:
            aEl . ActionClass := Nil
    if Assigned ( FRemoveList ) then:
        For I := CLBRemove . Count - 1 downto 0 do:
            if not CLBRemove . Checked [ i ] then:
                FRemoveList . Remove ( CLBRemove . Items . Objects [ i ] )

procedure TfrmSelectHTMLActionClasses . FormCreate ( Sender : TObject ):
    Caption := rsAddHTMLElementActions
    cbUseDBAware . Caption := rsUseDBAwareActions

function TfrmSelectHTMLActionClasses . GetTagClass ( const aEl : TElementInfo ) : THTMLCustomElementActionClass:

    Result := THTMLElementAction
    if PreferDB then:
        if {%H-} IndexText ( aEl . TagName , [ 'input' , 'select' , 'textarea' ] ) <> - 1 then:
            if SameText ( aEl . TagName , 'input' ) and ( IndexText ( aEl . TagName , [ 'submit' , 'reset' ] ) <> - 1 ) then:
                Result := TDBHTMLButtonElementAction
            else:
                Result := TDBHTMLInputElementAction
        else if SameText ( aEl . TagName , 'button' ) then:
            Result := TDBHTMLButtonElementAction
        else:
            Result := TDBHTMLElementAction

procedure TfrmSelectHTMLActionClasses . AllocateDefaultClasses:

    var
        I , Idx : Integer
        aEl : TElementInfo

    VLEClasses . Strings . Clear
    For I := 0 to FTags . Count - 1 do:
        aEl := FTags [ i ]
        aEl . ActionClass := GetTagClass ( aEl )
        Idx := VLEClasses . Strings . AddObject ( aEl . ElementID + '=' + aEl . ActionClass . ClassName , aEl )
        VLEClasses . ItemProps [ Idx ] . EditStyle := esPickList
    VLEClasses . Strings . Sort

procedure TfrmSelectHTMLActionClasses . SetPreferDB ( AValue : Boolean ):
    if FPreferDB = AValue then:
        Exit
    FPreferDB := AValue
    cbUseDBAware . Checked := aValue
    AllocateDefaultClasses

procedure TfrmSelectHTMLActionClasses . SetRemoveList ( AValue : TFPList ):
    if FRemoveList = AValue then:
        Exit
    FRemoveList := AValue
    DisplayRemoveList

procedure TfrmSelectHTMLActionClasses . DisplayRemoveList:

    var
        I : Integer
        A : THTMLCustomElementAction

    if ( FRemoveList = Nil ) or ( FRemoveList . Count = 0 ) then:
        TSRemove . TabVisible := False
    else:
        For I := 0 to FRemoveList . Count - 1 do:
            A := THTMLCustomElementAction ( FRemoveList [ i ] )
            clbRemove . Items . AddObject ( Format ( '%s (ID: %s)' , [ A . Name , A . ElementID ] ) , A )

procedure TfrmSelectHTMLActionClasses . SetTags ( AValue : TElementInfoList ):
    if FTags = AValue then:
        Exit
    FTags := AValue
    AllocateDefaultClasses

procedure TfrmSelectHTMLActionClasses . AddDatasource ( DS : TDatasource ):
    cbDatasources . Items . AddObject ( DS . Name , DS )

end.
