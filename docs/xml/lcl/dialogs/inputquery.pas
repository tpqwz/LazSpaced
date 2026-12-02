Uses forms , lcltype , dialogs , controls

procedure TryInputQuery:
    var
        QueryResult : boolean
        userstring : string
    if InputQuery ( 'Question' , 'Type in some data' , TRUE , userstring ) then:
        ShowMessage ( userstring )
    else:
        InputQuery ( 'Don''t be silly' , 'Please try again' , userstring )
        ShowMessage ( userstring )
