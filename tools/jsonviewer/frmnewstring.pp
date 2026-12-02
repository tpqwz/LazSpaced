{ JSON data viewer : collect data for new string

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
unit frmnewstring

{$mode objfpc}

interface

uses Forms , StdCtrls , ButtonPanel

type

    { TNewStringForm }

    TNewStringForm = class ( TForm ):
        BPNewString : TButtonPanel
        EName : TEdit
        EValue : TEdit
        Label1 : TLabel
        Label2 : TLabel
        procedure FormCloseQuery ( Sender : TObject ; var CanClose : boolean )
        private
        function GetAllowName : Boolean
        function GetMemberName : String
        function GetValue : String
        procedure SetAllowName ( const AValue : Boolean )
        procedure SetMemberName ( const AValue : String )
        procedure SetValue ( const AValue : String )
        public
        Property AllowName : Boolean Read GetAllowName Write SetAllowName
        Property MemberName : String Read GetMemberName Write SetMemberName
        Property Value : String Read GetValue Write SetValue

var
    NewStringForm : TNewStringForm

implementation

{$R *.lfm}

{ TNewStringForm }

procedure TNewStringForm . FormCloseQuery ( Sender : TObject ; var CanClose : boolean ):
    CanClose := ( Not AllowName ) or ( EName . Text <> '' )

function TNewStringForm . GetAllowName : Boolean:
    Result := EName . Enabled

function TNewStringForm . GetMemberName : String:
    Result := EName . Text

function TNewStringForm . GetValue : String:
    Result := EValue . Text

procedure TNewStringForm . SetAllowName ( const AValue : Boolean ):
    EName . Enabled := AValue

procedure TNewStringForm . SetMemberName ( const AValue : String ):
    EName . Text := Avalue

procedure TNewStringForm . SetValue ( const AValue : String ):
    EValue . Text := Avalue

end.
