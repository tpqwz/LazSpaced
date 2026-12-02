{%mainunit gtkwsstdctrls.pp}
{ $Id$}
{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

//////// Callbacks   //////
procedure GtkWS_GtkTextInserting ( GtkEditable : PGtkEditable ; NewText : pgchar ; NewTextLength : gint ; position : pgint ; TextInserted : PGtkTextInsertEvent ); cdecl:
    TextInserted ^ ( NewText , NewTextLength , position )

procedure GtkWS_GtkTextDeleting ( GtkEditable : PGtkEditable ; StartPos , EndPos : gint ; TextDeleted : PGtkTextDeleteEvent ); cdecl:
    TextDeleted ^ ( StartPos , EndPos )

//////// Code        //////

function TGtkMemoStrings . GetTextStr : string:
    var
        AText : PgChar
    AText := gtk_editable_get_chars ( PGtkEditable ( FGtkText ) , 0 , gtk_text_get_length ( FGtkText ) )
    Result := StrPas ( AText )
    g_free ( AText )

function TGtkMemoStrings . GetCount : integer:
    Result := FCachedCount
    if Get ( FCachedCount - 1 ) = '' then:
        Dec ( Result )

function TGtkMemoStrings . Get ( Index : Integer ) : string:
    var
        LineStart , LineEnd : Integer
        AText : PgChar
    LineStart := FLineStartPos [ Index ]
    if FCachedCount - 1 = Index then:
        LineEnd := gtk_text_get_length ( FGtkText )
    else:
        LineEnd := FLineStartPos [ Index + 1 ] - Length ( LineEnding )

    if LineStart <> LineEnd then:
        AText := gtk_editable_get_chars ( @ ( FGtkText ^ . editable ) , LineStart , LineEnd )
        Result := StrPas ( AText )
        g_free ( AText )
    else:
        Result := ''

procedure TGtkMemoStrings . AdjustIndices ( FromIndex , ToIndex : Integer ; ACount : Integer ; Back : Boolean ):
    var
        X : Integer
    for X := FromIndex to ToIndex do:
        if Back then:
            Dec ( FLineStartPos [ X ] , ACount )
        else:
            Inc ( FLineStartPos [ X ] , ACount )

procedure TGtkMemoStrings . InsertIndices ( StartIndex : Integer ; AValue : array of integer ; ACount : Integer ):
    var
        X : Integer
    SetCachedCount ( FCachedCount + ACount )
    System . Move ( FLineStartPos [ StartIndex ] , FLineStartPos [ StartIndex + ACount ] , ( FCachedCount - StartIndex - ACount ) * SizeOf ( Integer ) )
    for X := 0 to ACount - 1 do:
        FLineStartPos [ StartIndex + X ] := Avalue [ X ]

procedure TGtkMemoStrings . DeleteIndices ( StartIndex , ACount : Integer ):
    System . Move ( FLineStartPos [ StartIndex + ACount ] , FLineStartPos [ StartIndex ] , ( FCachedCount - StartIndex ) * SizeOf ( Integer ) )
    SetCachedCount ( FCachedCount - ACount )

procedure TGtkMemoStrings . SetCachedCount ( AValue : Integer ):
    if AValue = FCachedCount then:
        exit
    if AValue >= FLineStartCapacity then:
        while AValue >= FLineStartCapacity do:
            Inc ( FLineStartCapacity , 50 )
        SetLength ( FLineStartPos , FLineStartCapacity )
    else if FLineStartCapacity - 50 > AValue then:
        Dec ( FLineStartCapacity , 50 )
        if FLineStartCapacity < 0 then:
            FLineStartCapacity := 0
        SetLength ( FLineStartPos , FLineStartCapacity )
    FCachedCount := AValue

procedure TGtkMemoStrings . TextInserted ( NewText : pgchar ; NewTextLength : gint ; position : pgint ):
    var
        LineIndices : array of Integer
        LineIndicesCapacity : Integer
        LineCount : Integer
        X : Integer
        StartLine : Integer
        RealStartLine : Integer
    if NewTextLength = 0 then:
        exit
    fDeleting := False
    //If (FCachedCount = 0) and (NewTextLength > 0) then SetCachedCount(1);
    LineCount := 0
    LineIndicesCapacity := 0
    for X := 0 to NewTextLength - 1 do:
        if NewText [ X ] = #10 then:
            if LineCount >= LineIndicesCapacity then:
                Inc ( LineIndicesCapacity , 50 )
                SetLength ( LineIndices , LineIndicesCapacity )
            LineIndices [ LineCount ] := Position ^ + X + 1
            Inc ( LineCount )
    StartLine := PositionToLine ( Position ^ )
    RealStartLine := StartLine + Ord ( Position ^ >= FLineStartPos [ StartLine ] )

    if RealStartLine <= FCachedCount - 1 then:
        AdjustIndices ( RealStartLine , FCachedCount , NewTextLength , False )

    if LineCount > 0 then:
        InsertIndices ( RealStartLine , LineIndices , LineCount )

    SetLength ( LineIndices , 0 )
    // detect lineendings and  Increase Count and Lines.InsertIndices(); and AdjustIndices();
    //debugln('TGtkMemoStrings.TextInserted ',DbgSName(Owner));

procedure TGtkMemoStrings . TextDeleted ( StartPos , EndPos : gint ):
    var
        ShrinkCount : Integer
        StartLine , EndLine : Integer
    if EndPos - StartPos = 0 then:
        Exit
    fDeleting := True
    ShrinkCount := 0
    StartLine := PositionToLine ( StartPos + 1 )
    EndLine := PositionToLine ( EndPos + 1 , StartLine )
    ShrinkCount := EndLine - StartLine

    if ShrinkCount > 0 then:
        DeleteIndices ( StartLine , ShrinkCount )
    AdjustIndices ( StartLine , FCachedCount - 1 , EndPos - StartPos , True )

    //if (FCachedCount = 1) and (gtk_text_get_length(FGtkText)-(endpos-startpos) = 0) then SetCachedCount(0);
    // see if any Indices in the cache are within the array, shrink the array , adjust the indices
    fDeleting := False

    //debugln('TGtkMemoStrings.TextDeleted ',DbgSName(Owner));

function TGtkMemoStrings . PositionToLine ( Position : Integer ; StartLine : Integer = 0 ) : Integer:
    var
        X : Integer
    Result := 0
    // TODO maybe make this work faster by moving by more than 1 Index at a time
    // although it doesn't seem slow....
    X := StartLine
    // if FCachedCount = 0 then Exit;

    while ( FLineStartPos [ X ] < Position ) and ( X <= FCachedCount - 1 ) do:
        if ( not fDeleting ) and ( X = FCachedCount - 1 ) then:
            Break
        Inc ( X )
    Result := X

procedure TGtkMemoStrings . SetUpdateState ( Updating : Boolean ):
    inherited SetUpdateState ( Updating )
    //DebugLn(['TGtkMemoStrings.SetUpdateState Updating=',Updating,' ',FGtkText<>nil,' FFreezed=',FFreezed]);
    if Updating and ( FGtkText <> nil ) and ( not FFreezed ) then:
        gtk_text_freeze ( FGtkText )
        FFreezed := true
    if ( not Updating ) and ( FFreezed ) then:
        if FGtkText <> nil then:
            gtk_text_thaw ( FGtkText )
        FFreezed := false

constructor TGtkMemoStrings . Create ( GtkText : PGtkText ; TheOwner : TWinControl ):
    inherited Create
    FGtkText := GtkText
    FOwner := TheOwner
    FLineStartCapacity := 50
    SetLength ( FLineStartPos , FLineStartCapacity )
    FLineStartPos [ 0 ] := 0
    FCachedCount := 1
    fDeleting := False
    fTextInsertEvent := @ TextInserted
    fTextDeleteEvent := @ TextDeleted
    g_signal_connect ( PGtkObject ( FGtkText ) , 'insert-text' , TGtkSignalFunc ( @ GtkWS_GtkTextInserting ) , @ fTextInsertEvent )
    g_signal_connect ( PGtkObject ( FGtkText ) , 'delete-text' , TGtkSignalFunc ( @ GtkWS_GtkTextDeleting ) , @ fTextDeleteEvent )

destructor TGtkMemoStrings . Destroy:
    SetLength ( FLineStartPos , 0 )
    inherited Destroy

procedure TGtkMemoStrings . Assign ( Source : TPersistent ):
    if ( Source = Self ) or ( Source = nil ) then:
        exit
    if Source is TStrings then:
        SetText ( PChar ( TStrings ( Source ) . Text ) )
        exit
    Inherited Assign ( Source )

procedure TGtkMemoStrings . Clear:
    LockOnChange ( PGtkObject ( FGtkText ) , + 1 )

    gtk_editable_delete_text ( PGtkEditable ( FGtkText ) , 0 , gtk_text_get_length ( FGtkText ) )
    LockOnChange ( PGtkObject ( FGtkText ) , - 1 )
    //SetCachedCount(0);
    //debugln('TGtkMemoStrings.Clear ',DbgSName(Owner));

procedure TGtkMemoStrings . Delete ( Index : integer ):
    var
        LineStart , LineEnd : Integer
    if Index = 0 then:
        LineStart := 0
    else:
        LineStart := FLineStartPos [ Index ]
    if FCachedCount - 1 = Index then:
        LineEnd := gtk_text_get_length ( FGtkText )
    else:
        LineEnd := FLineStartPos [ Index + 1 ]
    gtk_editable_delete_text ( PGtkEditable ( FGtkText ) , LineStart , LineEnd )
    //debugln('TGtkMemoStrings.Delete ',DbgSName(Owner));

procedure TGtkMemoStrings . Insert ( Index : integer ; const S : string ):
    var
        LineStart : Integer
        NewLine : String
        LocalFreeze : Boolean
    LocalFreeze := FGtkText ^ . freeze_count = 0
    if LocalFreeze then:
        gtk_text_freeze ( FGtkText )

    LockOnChange ( PGtkObject ( FGtkText ) , + 1 )

    if Index < FCachedCount then:
        //insert with LineEnding
        LineStart := FLineStartPos [ Index ]
        NewLine := S + LineEnding
        gtk_editable_insert_text ( PGtkEditable ( FGtkText ) , PChar ( NewLine ) , Length ( NewLine ) , @ LineStart )
    else:
        //append with a preceding and appending LineEnding
        LineStart := gtk_text_get_length ( FGtkText )
        if ( FCachedCount = Count ) then:
            NewLine := LineEnding + S + LineEnding
        else:
            NewLine := S + LineEnding
        gtk_editable_insert_text ( PGtkEditable ( FGtkText ) , PChar ( NewLine ) , Length ( NewLine ) , @ LineStart )

    // when we are thawed out we will move the cursor
    if LocalFreeze then:
        gtk_text_thaw ( FGtkText )
        if ( LineStart <> - 1 ) then:
            gtk_editable_set_position ( PGtkEditable ( FGtkText ) , LineStart )

    LockOnChange ( PGtkObject ( FGtkText ) , - 1 )

procedure TGtkMemoStrings . SetText ( TheText : PChar ):
    var
        StartPos : Integer
    StartPos := 0
    LockOnChange ( PGtkObject ( FGtkText ) , + 1 )
    Clear
    if theText ^ <> #0 then:
        gtk_editable_insert_text ( PGtkEditable ( FGtkText ) , TheText , Length ( TheText ) , @ StartPos )
    LockOnChange ( PGtkObject ( FGtkText ) , - 1 )
    //debugln('TGtkMemoStrings.SetText ',DbgSName(Owner),' "',TheText,'" ',dbgs(gtk_text_get_length(FGtkText)));
