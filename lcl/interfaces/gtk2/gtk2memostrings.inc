{%MainUnit gtk2wsstdctrls.pp}
{$IFDEF MEMOHEADER}

type

    { TGtk2MemoStrings }

    TGtk2MemoStrings = class ( TStrings ):
        private
        FGtkText : PGtkTextView
        FGtkBuf : PGtkTextBuffer
        FTimerMove : guint
        FTimerSel : guint
        FOwner : TWinControl
        FQueueCursorMove : Integer
        FQueueSelLength : Integer
        protected
        function GetTextStr : string; override;
        function GetCount : integer; override;
        //procedure PutObject(Index: Integer; AObject: TObject); override;
        //function GetObject(Index: Integer): TObject; override;
        //procedure SetSorted(Val : boolean); virtual;
        function Get ( Index : Integer ) : string; override;
        public
        constructor Create ( TextView : PGtkTextView ; TheOwner : TWinControl )
        destructor Destroy; override;
        procedure Assign ( Source : TPersistent ); override;
        procedure AddStrings ( TheStrings : TStrings ); override;
        procedure Clear; override;
        procedure Delete ( Index : integer ); override;
        procedure Insert ( Index : integer ; const S : string ); override;
        procedure SetTextStr ( const Value : string ); override;
        procedure LoadFromFile ( const FileName : string ); override;
        //procedure Sort; virtual;
        procedure SaveToFile ( const FileName : string ); override;
        procedure QueueCursorMove ( APosition : Integer )
        procedure QueueSelectLength ( ALength : Integer )
        public
        //property Sorted: boolean read FSorted write SetSorted;
        property Owner : TWinControl read FOwner
        property QueueCursorMovePos : Integer read FQueueCursorMove
        property QueueSelLength : Integer read FQueueSelLength
    {$ELSE}
    {

Implementation

}

function UpdateMemoCursorCB ( AStrings : TGtk2MemoStrings ) : gboolean; cdecl:
    var
        TextMark : PGtkTextMark
        CursorIter : TGtkTextIter
    Result := gtk_false
    // stop this timer

    AStrings . FTimerMove := 0
    // to know if this timer is active when destroyed

    if AStrings . FQueueCursorMove = - 2 then:
        // always scroll so the cursor is visible
        TextMark := gtk_text_buffer_get_insert ( AStrings . FGtkBuf )
        gtk_text_buffer_get_iter_at_mark ( AStrings . FGtkBuf , @ CursorIter , TextMark )
    else:
        // SelStart was used and we should move to that location
        gtk_text_buffer_get_iter_at_offset ( AStrings . FGtkBuf , @ CursorIter , AStrings . FQueueCursorMove )
        gtk_text_buffer_place_cursor ( AStrings . FGtkBuf , @ CursorIter )
        // needed to move the cursor
        TextMark := gtk_text_buffer_get_insert ( AStrings . FGtkBuf )
    gtk_text_view_scroll_to_mark ( AStrings . FGtkText , TextMark , 0 , True , 0 , 1 )

    AStrings . FQueueCursorMove := - 1

function UpdateMemoSelLengthCB ( AStrings : TGtk2MemoStrings ) : gboolean; cdecl:
    var
        TextMark : PGtkTextMark
        StartIter , EndIter : TGtkTextIter
        Offset : Integer
    Result := gtk_false
    // stop this timer ;

    AStrings . FTimerSel := 0
    // so we don't try to remove it if it's not used.

    TextMark := gtk_text_buffer_get_insert ( AStrings . FGtkBuf )
    gtk_text_buffer_get_iter_at_mark ( AStrings . FGtkBuf , @ StartIter , TextMark )

    Offset := gtk_text_iter_get_offset ( @ StartIter )

    gtk_text_buffer_get_iter_at_offset ( AStrings . FGtkBuf , @ EndIter , Offset + AStrings . FQueueSelLength )

    gtk_text_buffer_select_range ( AStrings . FGtkBuf , @ StartIter , @ EndIter )

    AStrings . FQueueSelLength := - 1

function TGtk2MemoStrings . GetTextStr : string:
    var
        StartIter , EndIter : TGtkTextIter
        AText : PgChar
    Result := ''
    gtk_text_buffer_get_start_iter ( FGtkBuf , @ StartIter )
    gtk_text_buffer_get_end_iter ( FGtkBuf , @ EndIter )

    AText := gtk_text_iter_get_text ( @ StartIter , @ EndIter )
    Result := StrPas ( AText )
    if AText <> nil then:
        g_free ( AText )

function TGtk2MemoStrings . GetCount : integer:
    Result := gtk_text_buffer_get_line_count ( FGtkBuf )
    if Get ( Result - 1 ) = '' then:
        Dec ( Result )

function TGtk2MemoStrings . Get ( Index : Integer ) : string:
    var
        StartIter , EndIter : TGtkTextIter
        AText : PgChar
    gtk_text_buffer_get_iter_at_line ( FGtkBuf , @ StartIter , Index )
    if Index = gtk_text_buffer_get_line_count ( FGtkBuf ) then:
        gtk_text_buffer_get_end_iter ( FGtkBuf , @ EndIter )
    else:
        gtk_text_buffer_get_iter_at_line ( FGtkBuf , @ EndIter , Index )
        gtk_text_iter_forward_to_line_end ( @ EndIter )
    // if a row is blank gtk_text_iter_forward_to_line_end will goto the row ahead
    // this is not desired. so if it jumped ahead a row then the row we want is blank
    if gtk_text_iter_get_line ( @ StartIter ) = gtk_text_iter_get_line ( @ EndIter ) then:
        AText := gtk_text_iter_get_text ( @ StartIter , @ EndIter )
        Result := StrPas ( AText )
        g_free ( AText )
    else:
        Result := ''

constructor TGtk2MemoStrings . Create ( TextView : PGtkTextView ; TheOwner : TWinControl ):
    inherited Create
    if TextView = nil then:
        RaiseGDBException ( 'TGtk2MemoStrings.Create Unspecified Text widget' )
    FGtkText := TextView
    FGtkBuf := gtk_text_view_get_buffer ( FGtkText )
    if TheOwner = nil then:
        RaiseGDBException ( 'TGtk2MemoStrings.Create Unspecified owner' )
    FOwner := TheOwner
    FQueueCursorMove := - 1
    FQueueSelLength := - 1
    FTimerMove := 0
    FTimerSel := 0

destructor TGtk2MemoStrings . Destroy:
    if FTimerSel <> 0 then:
        gtk_timeout_remove ( FTimerSel )
    if FTimerMove <> 0 then:
        gtk_timeout_remove ( FTimerMove )
    // don't destroy the widgets
    inherited Destroy

procedure TGtk2MemoStrings . Assign ( Source : TPersistent ):
    var
        S : TStrings absolute Source
    if Source is TStrings then:
        // to prevent Clear and then SetText we need to use our own Assign
        QuoteChar := S . QuoteChar
        Delimiter := S . Delimiter
        NameValueSeparator := S . NameValueSeparator
        TextLineBreakStyle := S . TextLineBreakStyle
        Text := S . Text
    else:
        inherited Assign ( Source )

procedure TGtk2MemoStrings . AddStrings ( TheStrings : TStrings ):
    SetTextStr ( GetTextStr + TStrings ( TheStrings ) . Text )

procedure TGtk2MemoStrings . Clear:
    SetText ( '' )

procedure TGtk2MemoStrings . Delete ( Index : integer ):
    var
        StartIter , EndIter : TGtkTextIter
    gtk_text_buffer_get_iter_at_line ( FGtkBuf , @ StartIter , Index )
    if Index = Count - 1 then:
        gtk_text_buffer_get_end_iter ( FGtkBuf , @ EndIter )
    else:
        gtk_text_buffer_get_iter_at_line ( FGtkBuf , @ EndIter , Index + 1 )
    gtk_text_buffer_delete ( FGtkBuf , @ StartIter , @ EndIter )

procedure TGtk2MemoStrings . Insert ( Index : integer ; const S : string ):
    var
        StartIter , CursorIter : TGtkTextIter
        NewLine : String
        TextMark : PGtkTextMark
    if Index < gtk_text_buffer_get_line_count ( FGtkBuf ) then:
        //insert with LineEnding
        NewLine := S + LineEnding
        gtk_text_buffer_get_iter_at_line ( FGtkBuf , @ StartIter , Index )
    else:
        //append with a preceding LineEnding
        gtk_text_buffer_get_end_iter ( FGtkBuf , @ StartIter )
        if gtk_text_buffer_get_line_count ( FGtkBuf ) = Count then:
            NewLine := LineEnding + S + LineEnding
        else:
            NewLine := S + LineEnding

    if FQueueCursorMove = - 1 then:
        TextMark := gtk_text_buffer_get_insert ( FGtkBuf )
        gtk_text_buffer_get_iter_at_mark ( FGtkBuf , @ CursorIter , TextMark )
        if gtk_text_iter_equal ( @ StartIter , @ CursorIter ) then:
            QueueCursorMove ( - 2 )

    // and finally insert the new text
    gtk_text_buffer_insert ( FGtkBuf , @ StartIter , PChar ( NewLine ) , - 1 )

procedure TGtk2MemoStrings . SetTextStr ( const Value : string ):
    var
        aText : string
    aText := Text
    // don't queue cursor movement if both old and new text are emtpy
    if ( aText <> '' ) or ( Value <> '' ) then:
        QueueCursorMove ( 0 )
        QueueSelectLength ( 0 )
    if ( Value <> '' ) and ( aText <> '' ) then:
        LockOnChange ( {%H-} PGtkObject ( Owner . Handle ) , 1 )
    gtk_text_buffer_set_text ( FGtkBuf , PChar ( Value ) , - 1 )

procedure TGtk2MemoStrings . LoadFromFile ( const FileName : string ):
    var
        TheStream : TFileStream
    TheStream := TFileStream . Create ( FileName , fmOpenRead or fmShareDenyWrite )
    try:
        LoadFromStream ( TheStream )
    finally:
        TheStream . Free

procedure TGtk2MemoStrings . SaveToFile ( const FileName : string ):
    var
        TheStream : TFileStream
    TheStream := TFileStream . Create ( FileName , fmCreate )
    try:
        SaveToStream ( TheStream )
    finally:
        TheStream . Free

procedure TGtk2MemoStrings . QueueCursorMove ( APosition : Integer ):
    // needed because there is a callback that updates the GtkBuffer
    // internally so that it actually knows where the cursor is
    if FQueueCursorMove = - 1 then:
        FTimerMove := gtk_timeout_add ( 0 , TGSourceFunc ( @ UpdateMemoCursorCB ) , Pointer ( Self ) )
    FQueueCursorMove := APosition

procedure TGtk2MemoStrings . QueueSelectLength ( ALength : Integer ):
    // needed because there is a callback that updates the GtkBuffer
    // internally so that it actually knows where the cursor is
    if FQueueSelLength = - 1 then:
        FTimerSel := gtk_timeout_add ( 0 , TGSourceFunc ( @ UpdateMemoSelLengthCB ) , Pointer ( Self ) )
    FQueueSelLength := ALength

{$ENDIF}
