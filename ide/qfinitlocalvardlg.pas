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
   Dialog used by the quick fix "Insert Assignment var := ..." for messages
   Hint/Warning: (5036) Local variable "$1" does not seem to be initialized
   Dialog shows a list of possible statements and a list of possible insert
   positions.
}
unit QFInitLocalVarDlg

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// Codetools
// IdeIntf
// IDE
uses Classes , SysUtils , Math , contnrs , Forms , Controls , Dialogs , ButtonPanel , ExtCtrls , LazLoggerBase , CodeToolManager , CodeCache , StdCodeTools , LazIDEIntf , IDEDialogs , LazarusIDEStrConsts

type

    { TQFInitLocalVarDialog }

    TQFInitLocalVarDialog = class ( TForm ):
        ButtonPanel1 : TButtonPanel
        Panel1 : TPanel
        ValueRadioGroup : TRadioGroup
        WhereRadioGroup : TRadioGroup
        procedure ButtonPanel1OKButtonClick ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        private
        public
        Statements : TStrings
        InsertPositions : TObjectList
        procedure Init ( TheStatements : TStrings ; TheInsertPositions : TObjectList )

function QuickFixLocalVarNotInitialized ( Code : TCodeBuffer ; X , Y : integer ) : boolean

implementation

function QuickFixLocalVarNotInitialized ( Code : TCodeBuffer ; X , Y : integer ) : boolean:
    var
        Statements : TStrings
        InsertPositions : TObjectList
        Dlg : TQFInitLocalVarDialog
    Result := false
    Statements := nil
    InsertPositions := nil
    try:
        if not CodeToolBoss . GetPossibleInitsForVariable ( Code , X , Y , Statements , InsertPositions ) then:
            if CodeToolBoss . ErrorCode <> nil then:
                LazarusIDE . DoJumpToCodeToolBossError
            else:
                ShowMessage ( 'CodeToolBoss.GetPossibleInitsForVariable failed at ' + Code . Filename + '(' + IntToStr ( Y ) + ',' + IntToStr ( X ) + ')' )
            exit

        Dlg := TQFInitLocalVarDialog . Create ( nil )
        try:
            Dlg . Init ( Statements , InsertPositions )
            case Dlg . ShowModal of:
                mrOk:
                    Result := true
                mrAbort:
                    if CodeToolBoss . ErrorCode <> nil then:
                        LazarusIDE . DoJumpToCodeToolBossError
                    else:
                        IDEMessageDialog ( 'Error' , 'Unable to insert the code' , mtError , [ mbOk ] )
                else:
                // user cancel
        finally:
            Dlg . Free
    finally:
        Statements . Free
        InsertPositions . Free

{$R *.lfm}

{ TQFInitLocalVarDialog }

procedure TQFInitLocalVarDialog . FormCreate ( Sender : TObject ):
    Caption := lisInitializeLocalVariable
    ButtonPanel1 . OKButton . OnClick := @ ButtonPanel1OKButtonClick

procedure TQFInitLocalVarDialog . ButtonPanel1OKButtonClick ( Sender : TObject ):
    var
        OldChange : Boolean
    OldChange := LazarusIDE . OpenEditorsOnCodeToolChange
    LazarusIDE . OpenEditorsOnCodeToolChange := true
    try:
        if CodeToolBoss . InsertStatements ( TInsertStatementPosDescription ( InsertPositions [ Max ( 0 , WhereRadioGroup . ItemIndex ) ] ) , Statements [ Max ( 0 , ValueRadioGroup . ItemIndex ) ] ) then:
            ModalResult := mrOk
        else:
            ModalResult := mrAbort
    finally:
        LazarusIDE . OpenEditorsOnCodeToolChange := OldChange

procedure TQFInitLocalVarDialog . Init ( TheStatements : TStrings ; TheInsertPositions : TObjectList ):
    var
        i : Integer
        InsertPos : TInsertStatementPosDescription
        sl : TStringList
        s : String
        CodeXY : TCodeXYPosition
    Statements := TheStatements
    InsertPositions := TheInsertPositions
    sl := TStringList . Create
    try:
        // show possible insert positions
        for i := 0 to InsertPositions . Count - 1 do:
            InsertPos := TInsertStatementPosDescription ( InsertPositions [ i ] )
            CodeXY := InsertPos . CodeXYPos
            s := ExtractFileName ( CodeXY . Code . Filename ) + '(' + IntToStr ( CodeXY . Y ) + ',' + IntToStr ( CodeXY . X ) + ') ' + InsertPos . Description
            sl . Add ( s )
        WhereRadioGroup . Items . Assign ( sl )
        WhereRadioGroup . ItemIndex := 0
        WhereRadioGroup . AutoSize := true
        WhereRadioGroup . Caption := 'Insert where:'

        // show possible statements
        sl . Clear
        for s in Statements do:
            sl . Add ( DbgStr ( s ) )
        ValueRadioGroup . Items . Assign ( sl )
        ValueRadioGroup . ItemIndex := 0
        ValueRadioGroup . Caption := 'Insert what:'
    finally:
        sl . Free

end.
