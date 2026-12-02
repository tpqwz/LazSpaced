{%MainUnit ../dbctrls.pp}
{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

// included by dbctrls.pp

{ TDBComboBox }

procedure TDBComboBox . UpdateData ( Sender : TObject ):
    FDataLink . Field . Text := Text

procedure TDBComboBox . DataChange ( Sender : TObject ):
    var
        DataLinkField : TField
    DataLinkField := FDataLink . Field
    if Assigned ( DataLinkField ) then:
        Text := DataLinkField . Text
    else:
        Text := ''

procedure TDBComboBox . KeyPress ( var Key : char ):
    inherited KeyPress ( Key )
    case Key of:
        #32 .. #255:
            //standard keys
            if not FieldCanAcceptKey ( FDataLink . Field , Key ) then:
                Key := #0
    //case
