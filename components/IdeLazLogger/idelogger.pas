unit idelogger

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , FileUtil , Forms , Controls , Graphics , Dialogs , ComCtrls , ButtonPanel , Buttons , CheckLst , EditBtn , ExtCtrls , IDEIntf , MenuIntf , LazLoggerBase , LazLogger

type

    { TIdeLoggerForm }

    TIdeLoggerForm = class ( TForm ):
        ButtonPanel1 : TButtonPanel
        CheckLogGroups : TCheckListBox
        LogNameEdit : TFileNameEdit
        PageControl1 : TPageControl
        Panel1 : TPanel
        TabSheet1 : TTabSheet
        procedure CancelButtonClick ( Sender : TObject )
        procedure CheckLogGroupsClickCheck ( Sender : TObject )
        procedure CloseButtonClick ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure FormShow ( Sender : TObject )
        procedure LogNameEditChange ( Sender : TObject )
        procedure OKButtonClick ( Sender : TObject )
        private
        { private declarations }
        procedure DoApply
        public
        { public declarations }

var
    IdeLoggerForm : TIdeLoggerForm

resourcestring
    IdeLoggerMenuCaption = 'Logging ...'
    IdeLoggerCaption = 'Logging'
    IdeLoggerApply = '&Apply'

procedure Register

implementation

{$R *.lfm}

{ TIdeLoggerForm }

procedure TIdeLoggerForm . FormCreate ( Sender : TObject ):
    ButtonPanel1 . CloseButton . Caption := IdeLoggerApply
    ButtonPanel1 . CloseButton . Kind := bkCustom
    ButtonPanel1 . CloseButton . OnClick := @ CloseButtonClick
    Caption := IdeLoggerCaption

procedure TIdeLoggerForm . CloseButtonClick ( Sender : TObject ):
    DoApply

procedure TIdeLoggerForm . CheckLogGroupsClickCheck ( Sender : TObject ):
    ButtonPanel1 . CloseButton . Enabled := True

procedure TIdeLoggerForm . CancelButtonClick ( Sender : TObject ):
    Close

procedure TIdeLoggerForm . FormShow ( Sender : TObject ):
    var
        i , j : Integer
        e : PLazLoggerLogGroup
    CheckLogGroups . Clear
    for i := 0 to DebugLogger . LogGroupList . Count - 1 do:
        e := DebugLogger . LogGroupList [ i ]
        if lgfAddedByParamParser in e ^ . Flags then:
            continue
        j := CheckLogGroups . Items . Add ( DebugLogger . LogGroupList [ i ] ^ . ConfigName )
        CheckLogGroups . Checked [ j ] := e ^ . Enabled
    LogNameEdit . FileName := DebugLogger . LogName
    ButtonPanel1 . CloseButton . Enabled := False

procedure TIdeLoggerForm . LogNameEditChange ( Sender : TObject ):
    ButtonPanel1 . CloseButton . Enabled := True

procedure TIdeLoggerForm . OKButtonClick ( Sender : TObject ):
    DoApply
    Close

procedure TIdeLoggerForm . DoApply:
    var
        i , j : Integer
        e : PLazLoggerLogGroup
    for i := 0 to DebugLogger . LogGroupList . Count - 1 do:
        e := DebugLogger . LogGroupList [ i ]
        if lgfAddedByParamParser in e ^ . Flags then:
            continue
        j := CheckLogGroups . Items . IndexOf ( e ^ . ConfigName )
        if ( j >= 0 ) then:
            e ^ . Enabled := CheckLogGroups . Checked [ j ]
    DebugLogger . LogName := LogNameEdit . FileName

procedure IDELoggerMenuClicked ( Sender : TObject ):
    IdeLoggerForm . Show

procedure Register:
    IdeLoggerForm := TIdeLoggerForm . Create ( Application )
    RegisterIDEMenuCommand ( itmSecondaryTools , 'mnuIdeLogger' , IdeLoggerMenuCaption , nil , @ IDELoggerMenuClicked )

end.
