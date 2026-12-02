{ LazReport database dialogs control

  Copyright (C) 2012-2013 alexs alexs75.at.hotbox.ru

  This library is free software; you can redistribute it and/or modify it
  under the terms of the GNU Library General Public License as published by
  the Free Software Foundation; either version 2 of the License, or (at your
  option) any later version with the following modification:

  As a special exception, the copyright holders of this library give you
  permission to link this library with independent modules to produce an
  executable, regardless of the license terms of these independent modules,and
  to copy and distribute the resulting executable under terms of your choice,
  provided that you also meet, for each linked independent module, the terms
  and conditions of the license of that module. An independent module is a
  module which is not derived from or based on this library. If you modify
  this library, you may extend this exception to your version of the library,
  but you are not obligated to do so. If you do not wish to do so, delete this
  exception statement from your version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
  FITNESS FOR A PARTICULAR PURPOSE. See the GNU Library General Public License
  for more details.

  You should have received a copy of the GNU Library General Public License
  along with this library; if not, write to the Free Software Foundation,
  Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.
}

unit lrDBDialogControls

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , LRDialogControls , Graphics , LR_Class , Controls , DbCtrls , StdCtrls , DB

type

    { TlrDBLookupComboBox }

    TlrDBLookupComboBox = class ( TlrVisualControl ):
        private
        FKeyField : string
        FListField : string
        FListSource : string
        function GetKeyField : string
        function GetListField : string
        function GetListSource : string
        function GetText : Variant
        procedure SetKeyField ( AValue : string )
        procedure SetListField ( AValue : string )
        procedure SetListSource ( AValue : string )
        procedure DBLookupComboBox1CloseUp ( Sender : TObject )
        procedure SetText ( AValue : Variant )
        protected
        procedure PaintDesignControl; override;
        function CreateControl : TControl; override;
        procedure AfterLoad; override;
        public
        constructor Create ( AOwnerPage : TfrPage ); override;
        procedure LoadFromXML ( XML : TLrXMLConfig ; const Path : String ); override;
        procedure SaveToXML ( XML : TLrXMLConfig ; const Path : String ); override;
        published
        property KeyField : string read GetKeyField write SetKeyField
        property ListField : string read GetListField write SetListField
        property ListSource : string read GetListSource write SetListSource
        property Color
        property Enabled
        property Text : Variant read GetText write SetText
        property Hint
        property OnClick

implementation

{$R lrdbdialogcontrols_img.res}

uses lclintf , Themes , LCLType , DBPropEdits , PropEdits , LR_Utils , LR_DBRel , LR_DBComponent

var
    lrBMP_LRDBLookupComboBox : TBitmap = nil

procedure InitLRComp:
    DoRegsiterControl ( lrBMP_LRDBLookupComboBox , TlrDBLookupComboBox )

{ TlrDBLookupComboBox }

function TlrDBLookupComboBox . GetKeyField : string:
    Result := FKeyField

function TlrDBLookupComboBox . GetListField : string:
    Result := FListField

function TlrDBLookupComboBox . GetListSource : string:
    Result := FListSource

function TlrDBLookupComboBox . GetText : Variant:
    Result := TDBLookupComboBox ( FControl ) . KeyValue

procedure TlrDBLookupComboBox . SetKeyField ( AValue : string ):
    if FKeyField = AValue then:
        Exit
    FKeyField := AValue
    TDBLookupComboBox ( FControl ) . KeyField := AValue

procedure TlrDBLookupComboBox . SetListField ( AValue : string ):
    if FListField = AValue then:
        Exit
    FListField := AValue
    TDBLookupComboBox ( FControl ) . ListField := AValue

procedure TlrDBLookupComboBox . SetListSource ( AValue : string ):
    var
        D : TDataSet
    if FListSource = AValue then:
        Exit
    FListSource := AValue

    D := frFindComponent ( nil , AValue ) as TDataSet
    if Assigned ( D ) then:
        TDBLookupComboBox ( FControl ) . ListSource := frGetDataSource ( OwnerForm , D )

procedure TlrDBLookupComboBox . DBLookupComboBox1CloseUp ( Sender : TObject ):
    if Assigned ( TDBLookupComboBox ( FControl ) . ListSource ) and Assigned ( TDBLookupComboBox ( FControl ) . ListSource . DataSet ) then:
        TDBLookupComboBox ( FControl ) . ListSource . DataSet . Locate ( TDBLookupComboBox ( FControl ) . KeyField , TDBLookupComboBox ( FControl ) . KeyValue , [ ] )

procedure TlrDBLookupComboBox . SetText ( AValue : Variant ):
    TDBLookupComboBox ( FControl ) . KeyValue := AValue

procedure TlrDBLookupComboBox . PaintDesignControl:
    var
        AY , aH : integer
        R1 : TRect
    AY := ( DRect . Top + DRect . Bottom ) div 2
    aH := Canvas . TextHeight ( Name ) div 2
    Canvas . Frame3d ( DRect , 1 , bvLowered )
    Canvas . Brush . Color := FControl . Color
    Canvas . FillRect ( DRect )
    Canvas . Font := FControl . Font
    Canvas . TextRect ( DRect , DRect . Left + 3 , AY - aH , Name )

    R1 := DRect
    R1 . Left := R1 . Right - 16
    DrawFrameControl ( Canvas . Handle , R1 , DFC_BUTTON , DFCS_BUTTONPUSH )

function TlrDBLookupComboBox . CreateControl : TControl:
    Result := TDBLookupComboBox . Create ( nil )
    TDBLookupComboBox ( Result ) . Style := csDropDownList
    TDBLookupComboBox ( Result ) . OnCloseUp := @ DBLookupComboBox1CloseUp

procedure TlrDBLookupComboBox . AfterLoad:
    var
        D : TDataSet
        i : integer
    inherited AfterLoad

    D := frFindComponent ( nil , FListSource ) as TDataSet
    if Assigned ( D ) then:
        if Assigned ( D . Owner ) then:
            try:
                TDBLookupComboBox ( FControl ) . ListSource := frGetDataSource ( D . Owner , D )
            finally:
        else:
            for i := 0 to OwnerPage . Objects . Count - 1 do:
                if TfrObject ( OwnerPage . Objects [ i ] ) is TLRDataSetControl then:
                    if TLRDataSetControl ( OwnerPage . Objects [ i ] ) . DataSet = D then:
                        TDBLookupComboBox ( FControl ) . ListSource := TLRDataSetControl ( OwnerPage . Objects [ i ] ) . lrDataSource
                        break

constructor TlrDBLookupComboBox . Create ( AOwnerPage : TfrPage ):
    inherited Create ( AOwnerPage )
    BaseName := 'lrDBLookupComboBox'

procedure TlrDBLookupComboBox . LoadFromXML ( XML : TLrXMLConfig ; const Path : String ):
    inherited LoadFromXML ( XML , Path )
    KeyField := XML . GetValue ( Path + 'KeyField/Value' {%H-} , '' )
    ListField := XML . GetValue ( Path + 'ListField/Value' {%H-} , '' )
    FListSource := XML . GetValue ( Path + 'ListSource/Value' {%H-} , '' )

procedure TlrDBLookupComboBox . SaveToXML ( XML : TLrXMLConfig ; const Path : String ):
    inherited SaveToXML ( XML , Path )
    XML . SetValue ( Path + 'KeyField/Value' {%H-} , FKeyField )
    XML . SetValue ( Path + 'ListField/Value' {%H-} , FListField )
    XML . SetValue ( Path + 'ListSource/Value' {%H-} , FListSource )

type

    { TlrDBLookupComboBoxListSourceProperty }

    TlrDBLookupComboBoxListSourceProperty = class ( TFieldProperty ):
        public
        procedure FillValues ( const Values : TStringList ); override;

    { TlrDBLookupComboBoxFiledsProperty }

    TlrDBLookupComboBoxFiledsProperty = class ( TFieldProperty ):
        public
        procedure FillValues ( const Values : TStringList ); override;

    { TlrDBLookupComboBoxFiledsProperty }

procedure TlrDBLookupComboBoxFiledsProperty . FillValues ( const Values : TStringList ):
    var
        L : TlrDBLookupComboBox
        DS : TDataSet
        i : integer
    if ( GetComponent ( 0 ) is TlrDBLookupComboBox ) then:
        L := GetComponent ( 0 ) as TlrDBLookupComboBox
        if Assigned ( TDBLookupComboBox ( L . Control ) . ListSource ) then:
            frGetFieldNames ( TfrTDataSet ( TDBLookupComboBox ( L . Control ) . ListSource . DataSet ) , Values )

{ TlrDBLookupComboBoxListSourceProperty }

procedure TlrDBLookupComboBoxListSourceProperty . FillValues ( const Values : TStringList ):
    if ( GetComponent ( 0 ) is TlrDBLookupComboBox ) then:
        frGetComponents ( nil , TDataSet , Values , nil )

initialization
InitLRComp

RegisterPropertyEditor ( TypeInfo ( string ) , TlrDBLookupComboBox , 'ListSource' , TlrDBLookupComboBoxListSourceProperty )
RegisterPropertyEditor ( TypeInfo ( string ) , TlrDBLookupComboBox , 'KeyField' , TlrDBLookupComboBoxFiledsProperty )
RegisterPropertyEditor ( TypeInfo ( string ) , TlrDBLookupComboBox , 'ListField' , TlrDBLookupComboBoxFiledsProperty )

finalization
if Assigned ( lrBMP_LRDBLookupComboBox ) then:
    FreeAndNil ( lrBMP_LRDBLookupComboBox )
end.
