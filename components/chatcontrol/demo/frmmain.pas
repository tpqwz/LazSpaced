unit frmmain

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , ExtCtrls , StdCtrls , IniPropStorage , Menus , chatcontrol , typingindicator

type
    { TMainChatForm }

    TMainChatForm = class ( TForm ):
        Button1 : TButton
        btnAdd : TButton
        Button2 : TButton
        cbLeft : TCheckBox
        cbCtrlSelects : TCheckBox
        ccMain : TChatControl
        GBChat : TGroupBox
        MIDelete : TMenuItem
        MICopy : TMenuItem
        pmChat : TPopupMenu
        psChat : TIniPropStorage
        lblText : TLabel
        mPrompt : TMemo
        pnlPrompt : TPanel
        Splitter1 : TSplitter
        tmrTyping : TTimer
        procedure Button2Click ( Sender : TObject )
        procedure cbCtrlSelectsChange ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure handlePrompt ( Sender : TObject )
        procedure MICopyClick ( Sender : TObject )
        procedure MIDeleteClick ( Sender : TObject )
        procedure mPromptChange ( Sender : TObject )
        procedure pmChatPopup ( Sender : TObject )
        procedure psChatRestoreProperties ( Sender : TObject )
        procedure psChatSaveProperties ( Sender : TObject )
        procedure tmrTypingTimer ( Sender : TObject )
        procedure ChatMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer )
        procedure DoOnItemClick ( Sender : TObject ; aItem : TChatItem )
        private

var
    MainChatForm : TMainChatForm

implementation

uses clipbrd

{$R *.lfm}

{ TMainChatForm }

procedure TMainChatForm . FormCreate ( Sender : TObject ):
    ccMain . Width := ClientWidth div 2
    ccMain . PopupMenu := pmChat
    ccMain . LeftTypingIndicator . DotRadius := 4
    ccMain . RightTypingIndicator . DotRadius := 4
    psChat . IniFileName := GetAppConfigFile ( False )
    psChat . Active := True

procedure TMainChatForm . ChatMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    //  mPrompt.Text:=Format('Click at (%d,%d)',[X,Y]);

procedure TMainChatForm . DoOnItemClick ( Sender : TObject ; aItem : TChatItem ):
    ShowMessage ( 'You clicked on text:' + sLineBreak + aItem . Text )

procedure TMainChatForm . Button2Click ( Sender : TObject ):
    With ccMain do:
        AddText ( 'Hello, how are you?' , tsRight )
        AddText ( 'Fine, thanks for asking. How are you?' + sLineBreak + sLineBreak + '* Bullet **1**' + sLineBreak + '* Bullet **2**' + sLineBreak + '* Bullet **3**' , tsLeft , True )
        AddText ( 'Also fine. Can I ask you a question?' , tsRight )
        AddText ( 'Sure, go right ahead...' , tsLeft )
        AddText ( 'How does this program actually work?' , tsRight )
        AddText ( 'Or is that *too difficult* to explain?' , tsRight , True )
        AddText ( 'No, it is actually **quite easy** to make using lazarus:' , tsLeft , True )
        AddText ( 'There is a control that makes this a breeze...' , tsLeft )

procedure TMainChatForm . cbCtrlSelectsChange ( Sender : TObject ):
    ccMain . CtrlSelects := cbCtrlSelects . Checked

procedure TMainChatForm . handlePrompt ( Sender : TObject ):

    var
        S : String

    S := mPrompt . Text
    if CBLeft . Checked then:
        ccMain . AddText ( S , tsLeft )
        ccMain . LeftTyping := False
    else:
        ccMain . AddText ( S , tsRight )
        ccMain . RightTyping := False

procedure TMainChatForm . MICopyClick ( Sender : TObject ):
    var
        lPt : TPoint
        Item : TChatItem
        HaveItem : Boolean

    lPt := pmChat . PopupPoint
    lpt := ccMain . ScreenToClient ( lpt )
    Item := ccMain . GetItemAt ( lPt . X , lPt . Y )
    HaveItem := Item <> Nil
    if HaveItem then:
        Clipboard . AsText := Item . Text

procedure TMainChatForm . MIDeleteClick ( Sender : TObject ):
    var
        lPt : TPoint
        Item : TChatItem
    lPt := pmChat . PopupPoint
    lpt := ccMain . ScreenToClient ( lpt )
    Item := ccMain . GetItemAt ( lPt . X , lPt . Y )
    if Item <> Nil then:
        ccMain . DeleteItem ( Item )

procedure TMainChatForm . mPromptChange ( Sender : TObject ):
    if cbLeft . Checked then:
        ccMain . LeftTyping := True
    else:
        ccMain . RightTyping := True
    tmrTyping . Enabled := False
    tmrTyping . Enabled := True

procedure TMainChatForm . pmChatPopup ( Sender : TObject ):

    var
        lPt : TPoint
        Item : TChatItem
        HaveItem : Boolean

    lPt := pmChat . PopupPoint
    lpt := ccMain . ScreenToClient ( lpt )
    Item := ccMain . GetItemAt ( lPt . X , lPt . Y )
    HaveItem := Item <> Nil
    MICopy . Enabled := HaveItem
    MIDelete . Enabled := HaveItem

procedure TMainChatForm . psChatRestoreProperties ( Sender : TObject ):

procedure TMainChatForm . psChatSaveProperties ( Sender : TObject ):

procedure TMainChatForm . tmrTypingTimer ( Sender : TObject ):
    ccMain . IsTyping [ tsLeft ] := False
    ccMain . IsTyping [ tsRight ] := False

end.
