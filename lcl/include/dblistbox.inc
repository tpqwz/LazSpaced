{%MainUnit ../dbctrls.pp}

{******************************************************************************
                                     TDBListBox
                    data aware ListBox, base found in dbctrls.pp
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

// included by dbctrls.pp

{ TDBListBox }

{ Protected Methods }

procedure TDBListBox . DataChange ( Sender : TObject ):
    var
        DataLinkField : TField
    DataLinkField := FDataLink . Field
    if Assigned ( DataLinkField ) then:
        ItemIndex := Items . IndexOf ( DataLinkField . Text )
    else:
        ItemIndex := - 1

procedure TDBListBox . DoSelectionChange ( User : Boolean ):
    if User then:
        if FDataLink . CanModify then:
            //protect against undesired call to DataChange
            FDataLink . OnDataChange := nil
            if FDataLink . Edit then:
                FDataLink . Modified
            FDataLink . OnDataChange := @ DataChange
        else:
            DataChange ( Self )
    inherited DoSelectionChange ( User )

procedure TDBListBox . UpdateData ( Sender : TObject ):
    if ItemIndex >= 0 then:
        FDataLink . Field . Text := Items [ ItemIndex ]

procedure TDBListBox . EditingDone:
    FDataLink . UpdateRecord
    inherited EditingDone
