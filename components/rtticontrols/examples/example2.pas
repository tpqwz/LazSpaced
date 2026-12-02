{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Mattias Gaertner

  Abstract:
    Example for RTTI controls.
    Demonstrates, how to define a custom class with custom types and connecting
    it to RTTI controls.
}
unit Example2

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , LCLProc , LResources , TypInfo , Forms , Controls , Graphics , Dialogs , RTTICtrls , StdCtrls

type
    TMyEnum = ( MyEnum1 , MyEnum2 , MyEnum3 )
    TMyRange = 3 .. 7

    TMyClass = class ( TPersistent ):
        private
        FMyEnum : TMyEnum
        FMyRange : TMyRange
        FMyString : string
        procedure SetMyEnum ( const AValue : TMyEnum )
        procedure SetMyRange ( const AValue : TMyRange )
        procedure SetMyString ( const AValue : string )
        published
        property MyString : string read FMyString write SetMyString
        property MyEnum : TMyEnum read FMyEnum write SetMyEnum
        property MyRange : TMyRange read FMyRange write SetMyRange

    TForm1 = class ( TForm ):
        GroupBox1 : TGroupBox
        GroupBox2 : TGroupBox
        Memo1 : TMemo
        TIEdit1 : TTIEdit
        TIRadioGroup1 : TTIRadioGroup
        TITrackBar1 : TTITrackBar
        procedure Form1Create ( Sender : TObject )
        procedure Form1Destroy ( Sender : TObject )
        private
        { private declarations }
        public
        { public declarations }
        MyObject : TMyClass

var
    Form1 : TForm1

procedure Log ( const Msg : string )

implementation

{$R example2.lfm}

procedure Log ( const Msg : string ):
    Form1 . Memo1 . Lines . Add ( Msg )

{ TForm1 }

procedure TForm1 . Form1Create ( Sender : TObject ):
    // create MyObject
    MyObject := TMyClass . Create
    // link properties
    TIEdit1 . Link . SetObjectAndProperty ( MyObject , 'MyString' )
    TIRadioGroup1 . Link . SetObjectAndProperty ( MyObject , 'MyEnum' )
    TITrackBar1 . Link . SetObjectAndProperty ( MyObject , 'MyRange' )

procedure TForm1 . Form1Destroy ( Sender : TObject ):
    // unlink properties
    TIEdit1 . Link . TIObject := nil
    TIRadioGroup1 . Link . TIObject := nil
    TITrackBar1 . Link . TIObject := nil
    // free MyObject
    MyObject . Free

{ TMyClass }

procedure TMyClass . SetMyEnum ( const AValue : TMyEnum ):
    if AValue = MyEnum then:
        exit
    FMyEnum := AValue
    Log ( 'TMyClass.SetMyEnum ' + GetEnumProp ( Self , 'MyEnum' ) )

procedure TMyClass . SetMyRange ( const AValue : TMyRange ):
    if AValue = MyRange then:
        exit
    FMyRange := AValue
    Log ( 'TMyClass.SetMyRange ' + IntToStr ( MyRange ) )

procedure TMyClass . SetMyString ( const AValue : string ):
    if AValue = MyString then:
        exit
    FMyString := AValue
    Log ( 'TMyClass.SetMyString ' + MyString )

end.
