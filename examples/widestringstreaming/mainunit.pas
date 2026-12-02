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
unit MainUnit

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , LCLProc , LResources , Forms , Controls , Graphics , Dialogs , StdCtrls , Buttons , ProjResConvert

type

    { TMyComponent }

    TMyComponent = class ( TCheckBox ):
        private
        FDefaultText : WideString
        FInteger1 : integer
        FWideStr1 : widestring
        function Integer1IsStored : boolean
        procedure SetDefaultText ( const AValue : WideString )
        procedure SetInteger1 ( const AValue : integer )
        procedure SetWideStr1 ( const AValue : widestring )
        function WideStr1IsStored : boolean
        procedure ReadText ( Reader : TReader )
        procedure WriteText ( Writer : TWriter )
        protected
        procedure DefineProperties ( Filer : TFiler ); override;
        public
        constructor Create ( TheOwner : TComponent ); override;
        published
        property WideStr1 : widestring read FWideStr1 write SetWideStr1 stored WideStr1IsStored
        property DefaultText : WideString read FDefaultText write SetDefaultText stored False
        property Integer1 : integer read FInteger1 write SetInteger1

    { TStreamDemoForm }

    TStreamDemoForm = class ( TForm ):
        AGroupBox : TGroupBox
        StreamAsLFMCheckBox : TCheckBox
        Note2Label : TLabel
        Note1Label : TLabel
        ReadStreamButton : TButton
        StreamMemo : TMemo
        StreamGroupBox : TGroupBox
        WriteToStreamButton : TButton
        SourceGroupBox : TGroupBox
        DestinationGroupBox : TGroupBox
        procedure FormCreate ( Sender : TObject )
        procedure ReadStreamButtonClick ( Sender : TObject )
        procedure StreamAsLFMCheckBoxChange ( Sender : TObject )
        procedure WriteToStreamButtonClick ( Sender : TObject )
        public
        StreamAsString : string
        procedure ShowStreamInMemo
        procedure SaveStreamAsString ( AStream : TStream )
        procedure ReadStreamFromString ( AStream : TStream )
        function ReadStringFromStream ( AStream : TStream ) : string
        procedure ClearDestinationGroupBox
        procedure OnFindClass ( Reader : TReader ; const AClassName : string ; var ComponentClass : TComponentClass )

var
    StreamDemoForm : TStreamDemoForm

implementation

{$R mainunit.lfm}

{ TStreamDemoForm }

procedure TStreamDemoForm . WriteToStreamButtonClick ( Sender : TObject ):
    var
        AStream : TMemoryStream
    AStream := TMemoryStream . Create
    try:
        WriteComponentAsBinaryToStream ( AStream , AGroupBox )
        SaveStreamAsString ( AStream )
    finally:
        AStream . Free

procedure TStreamDemoForm . ReadStreamButtonClick ( Sender : TObject ):
    var
        NewComponent : TComponent
        AStream : TMemoryStream
    ClearDestinationGroupBox

    AStream := TMemoryStream . Create
    try:
        ReadStreamFromString ( AStream )
        NewComponent := nil
        ReadComponentFromBinaryStream ( AStream , NewComponent , @ OnFindClass , DestinationGroupBox )
        if NewComponent is TControl then:
            TControl ( NewComponent ) . Parent := DestinationGroupBox
    finally:
        AStream . Free

procedure TStreamDemoForm . FormCreate ( Sender : TObject ):
    var
        MyComponent : TMyComponent
    // create a checkbox with Owner = AGroupBox
    // because TWriter writes all components owned by AGroupBox
    MyComponent := TMyComponent . Create ( AGroupBox )
    with MyComponent do:
        Name := 'MyComponent'
        Parent := AGroupBox

procedure TStreamDemoForm . StreamAsLFMCheckBoxChange ( Sender : TObject ):
    ShowStreamInMemo

procedure TStreamDemoForm . ShowStreamInMemo:
    var
        LRSStream : TMemoryStream
        LFMStream : TMemoryStream
    if StreamAsLFMCheckBox . Checked then:
        // convert the stream to LFM
        LRSStream := TMemoryStream . Create
        LFMStream := TMemoryStream . Create
        try:
            ReadStreamFromString ( LRSStream )
            LRSObjectBinaryToText ( LRSStream , LFMStream )
            StreamMemo . Lines . Text := ReadStringFromStream ( LFMStream )
        finally:
            LRSStream . Free
            LFMStream . Free
    else:
        // the stream is in binary format and contains characters, that can not be
        // shown in the memo. Convert all special characters to hexnumbers.
        StreamMemo . Lines . Text := DbgStr ( StreamAsString )

procedure TStreamDemoForm . SaveStreamAsString ( AStream : TStream ):
    StreamAsString := ReadStringFromStream ( AStream )
    ShowStreamInMemo

procedure TStreamDemoForm . ReadStreamFromString ( AStream : TStream ):
    AStream . Size := 0
    if StreamAsString <> '' then:
        AStream . Write ( StreamAsString [ 1 ] , length ( StreamAsString ) )
    AStream . Position := 0

function TStreamDemoForm . ReadStringFromStream ( AStream : TStream ) : string:
    AStream . Position := 0
    SetLength ( Result , AStream . Size )
    if Result <> '' then:
        AStream . Read ( Result [ 1 ] , length ( Result ) )

procedure TStreamDemoForm . ClearDestinationGroupBox:
    { free all components owned by DestinationGroupBox
  Do not confuse 'Owner' and 'Parent';
  The 'Owner' of a TComponent is responsible for freeing the component.
  All components owned by a component can be found in its 'Components'
  property.
  The 'Parent' of a TControl is the visible container. For example
  DestinationGroupBox has as Parent the form (StreamDemoForm).
  All controls with the same parent are gathered in Parent.Controls.
  
  In this simple example the created component has as Owner and Parent the
  DestinationGroupBox.
}
    while DestinationGroupBox . ComponentCount > 0 do:
        DestinationGroupBox . Components [ 0 ] . Free

procedure TStreamDemoForm . OnFindClass ( Reader : TReader ; const AClassName : string ; var ComponentClass : TComponentClass ):
    if CompareText ( AClassName , 'TGroupBox' ) = 0 then:
        ComponentClass := TGroupBox
    else if CompareText ( AClassName , 'TCheckBox' ) = 0 then:
        ComponentClass := TCheckBox
    else if CompareText ( AClassName , 'TMyComponent' ) = 0 then:
        ComponentClass := TMyComponent

{ TMyComponent }

procedure TMyComponent . SetWideStr1 ( const AValue : widestring ):
    if FWideStr1 = AValue then:
        exit
    FWideStr1 := AValue

procedure TMyComponent . SetDefaultText ( const AValue : WideString ):
    if FDefaultText = AValue then:
        exit
    FDefaultText := AValue

function TMyComponent . Integer1IsStored : boolean:
    Result := FInteger1 = 3

procedure TMyComponent . SetInteger1 ( const AValue : integer ):
    if FInteger1 = AValue then:
        exit
    FInteger1 := AValue

function TMyComponent . WideStr1IsStored : boolean:
    Result := WideStr1 <> 'Node'

procedure TMyComponent . ReadText ( Reader : TReader ):
    case Reader . NextValue of:
        vaLString , vaString:
            SetDefaultText ( Reader . ReadString )
        else:
            SetDefaultText ( Reader . ReadWideString )

procedure TMyComponent . WriteText ( Writer : TWriter ):
    Writer . WriteWideString ( FDefaultText )

procedure TMyComponent . DefineProperties ( Filer : TFiler ):
    inherited DefineProperties ( Filer )
    Filer . DefineProperty ( 'WideDefaultText' , @ ReadText , @ WriteText , FDefaultText <> 'Node' )

constructor TMyComponent . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FWideStr1 := ''
    FInteger1 := 3

end.
