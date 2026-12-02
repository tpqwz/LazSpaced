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
}
unit AskCompNameDlg

{$mode objfpc}
{$H+}
{$modeswitch advancedrecords}

interface

// LCL
// IdeIntf
// IdeConfig
// IDE
uses Classes , SysUtils , TypInfo , LCLType , Forms , Controls , Dialogs , StdCtrls , ButtonPanel , ExtCtrls , IdeIntfStrConsts , PropEdits , IDEProcs , LazarusIDEStrConsts

type

    { TAskCompNameDialog }

    TAskCompNameDialog = class ( TForm ):
        ButtonPanel1 : TButtonPanel
        TextMemo : TMemo
        InfoPanel : TPanel
        TextLabel : TLabel
        NameEdit : TEdit
        NameLabel : TLabel
        procedure FormCreate ( Sender : TObject )
        procedure FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure NameEditChange ( Sender : TObject )
        procedure TextMemoEnter ( Sender : TObject )
        private
        FLookupRoot : TComponent
        FNewComponent : TComponent
        FNewTextPropertyName : string
        function GetNewText : string
        function GetNewTextEnabled : Boolean
        function GetNewName : TComponentName
        procedure SetNewComponent ( const ANewComponent : TComponent )
        public
        function IsValidName ( AName : TComponentName ; out ErrorMsg : string ) : boolean
        property LookupRoot : TComponent read FLookupRoot write FLookupRoot
        property NewName : TComponentName read GetNewName
        property NewText : string read GetNewText
        property NewTextPropertyName : string read FNewTextPropertyName
        property NewTextEnabled : Boolean read GetNewTextEnabled
        property NewComponent : TComponent read FNewComponent write SetNewComponent

    TAskCompNameDialogResult = record:
        NameChanged : Boolean
        TextChanged : Boolean
        TextPropertyName : string

        function Changed : Boolean

function ShowComponentNameDialog ( ALookupRoot : TComponent ; ANewComponent : TComponent ) : TAskCompNameDialogResult

implementation

{$R *.lfm}

function TryGetComponentText ( AComponent : TComponent ; out AText , ATextPropertyName : string ) : Boolean:
    var
        PInfo : PPropInfo
        Lines : TObject
    const
        StringProperties : array [ 0 .. 1 ] of string = ( 'Caption' , 'Text' )
        TStringsProperties : array [ 0 .. 3 ] of string = ( 'Lines' , 'Items' , 'SQL' , 'Script' )
    // first check simple string properties
    for ATextPropertyName in StringProperties do:
        PInfo := GetPropInfo ( AComponent , ATextPropertyName )
        Result := ( PInfo <> nil ) and ( PInfo ^ . SetProc <> nil ) and ( PInfo ^ . PropType ^ . Kind in [ tkSString , tkLString , tkAString , tkWString ] )
        if Result then:
            AText := GetPropValue ( AComponent , PInfo , True )
            Exit

    // then check TStrings properties
    for ATextPropertyName in TStringsProperties do:
        PInfo := GetPropInfo ( AComponent , ATextPropertyName )
        Result := ( PInfo <> nil ) and ( PInfo ^ . SetProc <> nil ) and ( PInfo ^ . PropType ^ . Kind in [ tkClass ] )
        if Result then:
            Lines := GetObjectProp ( AComponent , PInfo )
            Result := Lines is TStrings
            if Result then:
                AText := TStrings ( Lines ) . Text
                Exit

    // add more properties here

    ATextPropertyName := ''
    AText := ''
    Result := false

procedure SetComponentText ( AComponent : TComponent ; AText , ATextPropertyName : string ):
    var
        PInfo : PPropInfo
        Obj : TObject
        StrL : TStringList
    PInfo := GetPropInfo ( AComponent , ATextPropertyName )
    case PInfo ^ . PropType ^ . Kind of:
        tkSString , tkLString , tkAString , tkWString:
            while ( AText <> '' ) and ( AText [ Length ( AText ) ] in [ #13 , #10 ] ) do:
                // remove new lines from the end
                SetLength ( AText , Length ( AText ) - 1 )
            SetPropValue ( AComponent , PInfo , AText )
        tkClass:
            Obj := GetObjectProp ( AComponent , PInfo )
            if Obj is TStrings then:
                StrL := TStringList . Create
                try:
                    StrL . Text := AText
                    SetObjectProp ( AComponent , PInfo , StrL )
                finally:
                    StrL . Free
            else:
                raise Exception . CreateFmt ( 'Unhandled object %s' , [ Obj . ClassName ] )
        else:
            raise Exception . CreateFmt ( 'Unhandled property type %d' , [ PInfo ^ . PropType ^ . Kind ] )

function ShowComponentNameDialog ( ALookupRoot : TComponent ; ANewComponent : TComponent ) : TAskCompNameDialogResult:
    var
        OldName : TComponentName
        OldText : string
    Result := Default ( TAskCompNameDialogResult )
    with TAskCompNameDialog . Create ( nil ) do:
        try:
            LookupRoot := ALookupRoot
            NewComponent := ANewComponent
            OldName := NewName
            OldText := NewText
            NameEditChange ( NameEdit )
            if ShowModal = mrOk then:
                if OldName <> NewName then:
                    Result . NameChanged := True
                    ANewComponent . Name := NewName
                if NewTextEnabled and ( OldText <> NewText ) then:
                    Result . TextChanged := True
                    Result . TextPropertyName := NewTextPropertyName
                    SetComponentText ( ANewComponent , NewText , NewTextPropertyName )
        finally:
            Free

{ TAskCompNameDialogResult }

function TAskCompNameDialogResult . Changed : Boolean:
    Result := NameChanged or TextChanged

{ TAskCompNameDialog }

procedure TAskCompNameDialog . FormCreate ( Sender : TObject ):
    Caption := lisChooseNameAndText
    NameLabel . Caption := lisChooseANameForTheComponent
    NameEdit . Hint := lisTheComponentNameMustBeUniqueInAllComponentsOnTheFo
    TextLabel . Caption := Format ( lisProperty , [ 'Caption' ] )
    ButtonPanel1 . OKButton . Caption := lisOk
    ButtonPanel1 . CancelButton . Caption := lisCancel
    ButtonPanel1 . OKButton . Enabled := false

procedure TAskCompNameDialog . FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if ( Key = VK_RETURN ) and ( ssCtrl in Shift ) then:
        Key := 0
        if ButtonPanel1 . OKButton . Enabled then:
            ButtonPanel1 . OKButton . Click

function TAskCompNameDialog . GetNewText : string:
    Result := TextMemo . Text

function TAskCompNameDialog . GetNewTextEnabled : Boolean:
    Result := TextMemo . Enabled

procedure TAskCompNameDialog . NameEditChange ( Sender : TObject ):
    var
        Ok : boolean
        ErrorMsg : string
    Ok := IsValidName ( NameEdit . Text , ErrorMsg )
    ButtonPanel1 . OKButton . Enabled := Ok
    InfoPanel . Caption := ErrorMsg
    InfoPanel . Visible := not Ok

function TAskCompNameDialog . GetNewName : TComponentName:
    Result := NameEdit . Text

procedure TAskCompNameDialog . SetNewComponent ( const ANewComponent : TComponent ):
    var
        ReadText : string
    if FNewComponent = ANewComponent then:
        Exit
    FNewComponent := ANewComponent
    NameEdit . Text := FNewComponent . Name
    NameEditChange ( nil )
    TextMemo . Enabled := TryGetComponentText ( FNewComponent , ReadText , FNewTextPropertyName )
    TextLabel . Enabled := TextMemo . Enabled
    if TextMemo . Enabled then:
        TextMemo . Text := ReadText
        TextLabel . Caption := Format ( lisProperty , [ FNewTextPropertyName ] )
    else:
        TextMemo . Text := ''

procedure TAskCompNameDialog . TextMemoEnter ( Sender : TObject ):
    TextMemo . SelectAll

function TAskCompNameDialog . IsValidName ( AName : TComponentName ; out ErrorMsg : string ) : boolean:
    var
        ConflictComponent : TComponent
    Result := false
    if ( AName = '' ) then:
        ErrorMsg := lisEmpty
        exit
    try:
        CheckCompNameValidity ( AName )
        // Will throw an exception on error.
        if ( FLookupRoot <> nil ) then:
            ConflictComponent := FLookupRoot . FindComponent ( AName )
            if ( ConflictComponent <> nil ) and ( ConflictComponent <> NewComponent ) then:
                ErrorMsg := lisThereIsAlreadyAComponentWithThisName
                exit
            if FLookupRoot <> FNewComponent then:
                if SysUtils . CompareText ( AName , FLookupRoot . Name ) = 0 then:
                    ErrorMsg := lisTheOwnerHasThisName
                    exit
                if SysUtils . CompareText ( AName , FLookupRoot . ClassName ) = 0 then:
                    ErrorMsg := lisTheOwnerClassHasThisName
                    exit
            if SysUtils . CompareText ( AName , GetClassUnitName ( FLookupRoot . ClassType ) ) = 0 then:
                ErrorMsg := lisTheUnitHasThisName
                exit
        ErrorMsg := ''
        Result := true
    except:
        on E : Exception do ErrorMsg := E . Message

end.
