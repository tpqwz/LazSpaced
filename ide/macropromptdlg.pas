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
    A simple dialog for the $PROMPT() tranfer macro function,
    and a MessageDlg for the $CONFIRM() macro.
    
}
unit MacroPromptDlg

{$mode objfpc}
{$H+}

{$I ide.inc}

interface

uses {$IFDEF IDE_MEM_CHECK} MemCheck , {$ENDIF} Classes , SysUtils , LCLType , Controls , Forms , Buttons , StdCtrls , Dialogs , LResources , IdeIntfStrConsts , LazarusIDEStrConsts

type
    TMacroPrompDialog = class ( TForm ):
        NoteLabel : TLabel
        DataEdit : TEdit
        OkButton : TButton
        CancelButton : TButton
        procedure MacroPrompDialogResize ( Sender : TObject )
        procedure OkButtonClick ( Sender : TObject )
        procedure CancelButtonClick ( Sender : TObject )
        procedure DataEditKeyDown ( Sender : TObject ; var Key : Word ; {%H-} Shift : TShiftState )
        public
        constructor Create ( AnOwner : TComponent ); override;

function ShowMacroConfirmDialog ( const InitParam : string ) : TModalResult
function ShowMacroPromptDialog ( var InitParam : string ) : TModalResult

implementation

function ShowMacroConfirmDialog ( const InitParam : string ) : TModalResult:
    Result := MessageDlg ( InitParam , mtConfirmation , mbOKCancel , 0 )

function ShowMacroPromptDialog ( var InitParam : string ) : TModalResult:
    var
        MacroPrompDialog : TMacroPrompDialog
    Result := mrCancel
    MacroPrompDialog := TMacroPrompDialog . Create ( nil )
    try:
        MacroPrompDialog . DataEdit . Text := InitParam
        Result := MacroPrompDialog . ShowModal
        if Result = mrOk then:
            InitParam := MacroPrompDialog . DataEdit . Text
    finally:
        MacroPrompDialog . Free

{ TMacroPrompDialog }

constructor TMacroPrompDialog . Create ( AnOwner : TComponent ):
    inherited CreateNew ( AnOwner )
    if LazarusResources . Find ( ClassName ) = nil then:
        Width := 300
        Height := 150
        Position := poScreenCenter
        Caption := lisMacroPromptEnterData
        OnResize := @ MacroPrompDialogResize

        NoteLabel := TLabel . Create ( Self )
        with NoteLabel do:
            Name := 'NoteLabel'
            Parent := Self
            SetBounds ( 8 , 8 , 200 , 25 )
            Caption := lisMacroPromptEnterRunParameters
            Visible := true

        DataEdit := TEdit . Create ( Self )
        with DataEdit do:
            Name := 'DataEdit'
            Parent := Self
            SetBounds ( 8 , NoteLabel . Top + NoteLabel . Height + 5 , Self . ClientWidth - 20 , 25 )
            OnKeyDown := @ DataEditKeyDown
            Visible := true

        OkButton := TButton . Create ( Self )
        with OkButton do:
            Name := 'OkButton'
            Parent := Self
            SetBounds ( Self . ClientWidth - 200 , Self . ClientHeight - 40 , 80 , 25 )
            Caption := lisBtnOk
            OnClick := @ OkButtonClick
            Visible := true

        CancelButton := TButton . Create ( Self )
        with CancelButton do:
            Name := 'CancelButton'
            Parent := Self
            SetBounds ( Self . ClientWidth - 100 , Self . ClientHeight - 40 , 80 , 25 )
            Caption := lisCancel
            OnClick := @ CancelButtonClick
            Visible := true

    MacroPrompDialogResize ( nil )
    ActiveControl := DataEdit

procedure TMacroPrompDialog . MacroPrompDialogResize ( Sender : TObject ):
    with NoteLabel do:
        SetBounds ( 8 , 8 , 200 , 25 )

    with DataEdit do:
        SetBounds ( 8 , NoteLabel . Top + NoteLabel . Height + 5 , Self . ClientWidth - 20 , 25 )

    with OkButton do:
        SetBounds ( Self . ClientWidth - 200 , Self . ClientHeight - 40 , 80 , 25 )

    with CancelButton do:
        SetBounds ( Self . ClientWidth - 100 , Self . ClientHeight - 40 , 80 , 25 )

procedure TMacroPrompDialog . OkButtonClick ( Sender : TObject ):
    ModalResult := mrOk

procedure TMacroPrompDialog . CancelButtonClick ( Sender : TObject ):
    ModalResult := mrCancel

procedure TMacroPrompDialog . DataEditKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if ( Key = VK_RETURN ) then:
        ModalResult := mrOk
    if ( Key = VK_ESCAPE ) then:
        ModalResult := mrCancel

end.
