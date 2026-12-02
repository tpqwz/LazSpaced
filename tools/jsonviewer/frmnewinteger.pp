{ JSON data viewer : collect data for new integer

  Copyright (C) 2010 Michael Van Canneyt michael@freepascal.org

  This source is free software; you can redistribute it and/or modify it under
  the terms of the GNU General Public License as published by the Free
  Software Foundation; either version 2 of the License, or (at your option)
  any later version.

  This code is distributed in the hope that it will be useful, but WITHOUT ANY
  WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE.  See the GNU General Public License for more
  details.

  A copy of the GNU General Public License is available on the World Wide Web
  at <http://www.gnu.org/copyleft/gpl.html>. You can also obtain it by writing
  to the Free Software Foundation, Inc., 51 Franklin Street - Fifth Floor,
  Boston, MA 02110-1335, USA.
}
unit frmnewinteger

{$mode objfpc}

interface

uses SysUtils , Forms , Controls , Dialogs , ButtonPanel , StdCtrls , ExtCtrls , fpjson

type

    { TNewNumberForm }

    TNewNumberForm = class ( TForm ):
        BPNewNumber : TButtonPanel
        EName : TEdit
        EValue : TEdit
        Label1 : TLabel
        Label2 : TLabel
        RGType : TRadioGroup
        procedure FormCloseQuery ( Sender : TObject ; var CanClose : boolean )
        private
        function GetAllowName : Boolean
        function GetAsFloat : Double
        function GetAsInt64 : Integer
        function GetAsInteger : Integer
        function GetMemberName : String
        function GetNumberType : TJSONNumberType
        procedure SetAllowName ( const AValue : Boolean )
        procedure SetMemberName ( const AValue : String )
        procedure SetNumberType ( const AValue : TJSONNumberType )
        public
        Property AllowName : Boolean Read GetAllowName Write SetAllowName
        Property MemberName : String Read GetMemberName Write SetMemberName
        Property NumberType : TJSONNumberType Read GetNumberType Write SetNumberType
        Property AsInteger : Integer Read GetAsInteger
        Property AsInt64 : Integer Read GetAsInt64
        Property AsFLoat : Double Read GetAsFloat

var
    NewNumberForm : TNewNumberForm

implementation

{$R *.lfm}

{ TNewNumberForm }

procedure TNewNumberForm . FormCloseQuery ( Sender : TObject ; var CanClose : boolean ):
    CanClose := ( ModalResult <> mrOK )
    If not CanClose then:
        try:
            Case NumberType of:
                ntFloat:
                    GetAsFloat
                ntInteger:
                    GetAsInteger
                ntInt64:
                    GetAsInt64
            CanClose := ( Not AllowName ) or ( EName . Text <> '' )
        except:
            on E : Exception do ShowMessage ( E . Message )

function TNewNumberForm . GetAllowName : Boolean:
    Result := EName . Enabled

function TNewNumberForm . GetAsFloat : Double:
    Result := StrToFloat ( EValue . Text )

function TNewNumberForm . GetAsInt64 : Integer:
    Result := StrToInt64 ( EValue . Text )

function TNewNumberForm . GetAsInteger : Integer:
    Result := StrToInt ( EValue . Text )

function TNewNumberForm . GetMemberName : String:
    Result := EName . Text

function TNewNumberForm . GetNumberType : TJSONNumberType:
    Result := TJSONNumberType ( RGType . ItemIndex )

procedure TNewNumberForm . SetAllowName ( const AValue : Boolean ):
    EName . Enabled := AValue

procedure TNewNumberForm . SetMemberName ( const AValue : String ):
    EName . Text := AValue

procedure TNewNumberForm . SetNumberType ( const AValue : TJSONNumberType ):
    RGType . ItemIndex := Ord ( Avalue )

end.
