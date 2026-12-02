{
 *****************************************************************************
 *                              QtPrivate.pp                                 *
 *                              --------------                               *
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit qtprivate

{$mode objfpc}
{$H+}

interface

{$I qtdefines.inc}

// Bindings
// Free Pascal
// LCL
//Widgetset
uses qt5 , Classes , SysUtils , Forms , Controls , LCLType , LazUTF8 , ExtCtrls , StdCtrls , QtWidgets , qtproc

type

    { TQtComboStrings }

    TQtComboStrings = class ( TStringList ):
        private
        FSorted : Boolean
        FWinControl : TWinControl
        FOwner : TQtComboBox
        FChanging : boolean
        procedure SetSorted ( AValue : Boolean )
        protected
        procedure Put ( Index : Integer ; const S : string ); override;
        procedure InsertItem ( Index : Integer ; const S : string ; O : TObject ); override;
        public
        constructor Create ( AWinControl : TWinControl ; AOwner : TQtComboBox )
        destructor Destroy; override;
        function Add ( const S : String ) : Integer; override;
        procedure Assign ( Source : TPersistent ); override;
        procedure Clear; override;
        procedure Delete ( Index : Integer ); override;
        function Find ( const S : String ; out Index : Integer ) : Boolean
        function IndexOf ( const S : String ) : Integer; override;
        procedure Insert ( Index : Integer ; const S : String ); override;
        procedure Sort; override;
        procedure Exchange ( AIndex1 , AIndex2 : Integer ); override;
        public
        property Owner : TQtComboBox read FOwner
        property Sorted : Boolean read FSorted write SetSorted

    { TQtListStrings }

    TQtListStrings = class ( TStringList ):
        private
        FWinControl : TWinControl
        FOwner : TQtListWidget
        protected
        procedure Put ( Index : Integer ; const S : string ); override;
        procedure InsertItem ( Index : Integer ; const S : string ; O : TObject ); override;
        public
        constructor Create ( AWinControl : TWinControl ; AOwner : TQtListWidget )
        destructor Destroy; override;
        procedure Assign ( Source : TPersistent ); override;
        procedure Clear; override;
        procedure Delete ( Index : Integer ); override;
        procedure Move ( CurIndex , NewIndex : Integer ); override;
        procedure Sort; override;
        procedure Exchange ( AIndex1 , AIndex2 : Integer ); override;
        public
        property Owner : TQtListWidget read FOwner

    { TQtMemoStrings }

    TQtMemoStrings = class ( TStrings ):
        private
        FUpdating : boolean
        FTextChanged : Boolean
        // Inform TQtMemoStrings about change in TextChange event
        FStringList : TStringList
        // Holds the lines to show
        FHasTrailingLineBreak : Boolean
        // Indicates whether lines have trailing line break
        FOwner : TWinControl
        // Lazarus Control Owning MemoStrings
        procedure InternalUpdate
        procedure ExternalUpdate ( var AStr : WideString ; AClear , ABlockSignals : Boolean )
        function GetInternalText : string
        procedure SetInternalText ( const Value : string )
        protected
        function GetTextStr : string; override;
        function GetCount : integer; override;
        function Get ( Index : Integer ) : string; override;
        procedure Put ( Index : Integer ; const S : string ); override;
        procedure SetTextStr ( const Value : string ); override;
        procedure SetUpdateState ( Updating : Boolean ); override;
        public
        constructor Create ( TheOwner : TWinControl )
        destructor Destroy; override;
        function InUpdate : boolean
        procedure Assign ( Source : TPersistent ); override;
        procedure Clear; override;
        procedure Delete ( Index : integer ); override;
        procedure Insert ( Index : integer ; const S : string ); override;
        procedure LoadFromFile ( const FileName : string ); override;
        procedure SaveToFile ( const FileName : string ); override;
        public
        property Owner : TWinControl read FOwner
        property TextChanged : Boolean read FTextChanged write FTextChanged

implementation

{ TQtMemoStrings }

{------------------------------------------------------------------------------
  Private Method: TQtMemoStrings.InternalUpdate
  Params:  None
  Returns: Nothing

  Updates internal StringList from Qt Widget
 ------------------------------------------------------------------------------}
procedure TQtMemoStrings . InternalUpdate:
    var
        W : WideString
        TextEdit : TQtTextEdit
    W := ''
    if FOwner . HandleAllocated then:
        TextEdit := TQtTextEdit ( FOwner . Handle )
        W := TextEdit . getText
    if W <> '' then:
        SetInternalText ( UTF16ToUTF8 ( W ) )
    else:
        SetInternalText ( '' )
    FTextChanged := False

{------------------------------------------------------------------------------
  Private Method: TQtMemoStrings.ExternalUpdate
  Params:  AStr: Text for Qt Widget; Clear: if we must clear first
           ABlockSignals: block SignalTextChanged() so it does not send an
           message to LCL.
  Returns: Nothing

  Updates Qt Widget from text - If DelphiOnChange, generates OnChange Event
 ------------------------------------------------------------------------------}
procedure TQtMemoStrings . ExternalUpdate ( var AStr : WideString ; AClear , ABlockSignals : Boolean ):
    var
        W : WideString
        TextEdit : TQtTextEdit
    if not FOwner . HandleAllocated then:
        exit
    {$ifdef VerboseQtMemoStrings}
    writeln ( 'TQtMemoStrings.ExternalUpdate' )
    {$endif}
    TextEdit := TQtTextEdit ( FOwner . Handle )
    if ABlockSignals then:
        TextEdit . BeginUpdate
    W := AStr
    if AClear then:
        // never trigger changed signal when clearing text here.
        // we must clear text since QTextEdit can contain html text.
        TextEdit . BeginUpdate
        TextEdit . ClearText
        TextEdit . EndUpdate
        TextEdit . setText ( W )
    else:
        TextEdit . Append ( W )

    if TextEdit . getAlignment <> AlignmentMap [ TCustomMemo ( FOwner ) . Alignment ] then:
        TextEdit . setAlignment ( AlignmentMap [ TCustomMemo ( FOwner ) . Alignment ] )
    if ABlockSignals then:
        TextEdit . EndUpdate

function TQtMemoStrings . GetInternalText : string:
    var
        TextLen : Integer
    Result := FStringList . Text

    // Since TStringList.Text automatically adds line break to the last line,
    // we should remove it if original text does not contain it
    if not FHasTrailingLineBreak then:
        TextLen := Length ( Result )
        if ( TextLen > 0 ) and ( Result [ TextLen ] = #10 ) then:
            Dec ( TextLen )
        if ( TextLen > 0 ) and ( Result [ TextLen ] = #13 ) then:
            Dec ( TextLen )
        SetLength ( Result , TextLen )

procedure TQtMemoStrings . SetInternalText ( const Value : string ):
    var
        TextLen : Integer
    TextLen := Length ( Value )
    FHasTrailingLineBreak := ( TextLen > 0 ) and ( Value [ TextLen ] in [ #13 , #10 ] )
    FStringList . Text := Value

{------------------------------------------------------------------------------
  Method: TQtMemoStrings.GetTextStr
  Params:  None
  Returns: a string

  Return the whole StringList content as a single string
 ------------------------------------------------------------------------------}
function TQtMemoStrings . GetTextStr : string:
    {$ifdef VerboseQtMemoStrings}
    WriteLn ( 'TQtMemoStrings.GetTextStr' )
    {$endif}
    if FTextChanged and not InUpdate then:
        InternalUpdate
    Result := GetInternalText

{------------------------------------------------------------------------------
  Method: TQtMemoStrings.GetCount
  Params:  None
  Returns: an integer

  Return the current number of strings
 ------------------------------------------------------------------------------}
function TQtMemoStrings . GetCount : integer:
    {$ifdef VerboseQtMemoStrings}
    WriteLn ( 'TQtMemoStrings.GetCount' )
    {$endif}
    if FTextChanged and not InUpdate then:
        InternalUpdate
    Result := FStringList . Count

{------------------------------------------------------------------------------
  Method: TQtMemoStrings.Get
  Params:  String Index
  Returns: a string

  Return the string[Index], or an empty string of out of bounds.
 ------------------------------------------------------------------------------}
function TQtMemoStrings . Get ( Index : Integer ) : string:
    {$ifdef VerboseQtMemoStrings}
    WriteLn ( 'TQtMemoStrings.Get Index=' , Index , ' TextChanged ? ' , TextChanged )
    {$endif}
    if FTextChanged and not InUpdate then:
        InternalUpdate
    if Index < FStringList . Count then:
        Result := FStringList . Strings [ Index ]
    else:
        Result := ''

procedure TQtMemoStrings . Put ( Index : Integer ; const S : string ):
    var
        W : WideString
    {$ifdef VerboseQtMemoStrings}
    WriteLn ( 'TQtMemoStrings.Put Index=' , Index , ' S=' , S )
    {$endif}
    if FTextChanged and not InUpdate then:
        InternalUpdate
    FStringList [ Index ] := S
    if not InUpdate then:
        W := UTF8ToUTF16 ( S )
        TQtTextEdit ( FOwner . Handle ) . setLineText ( Index , W )
    FTextChanged := False

procedure TQtMemoStrings . SetTextStr ( const Value : string ):
    var
        W : WideString
    {$ifdef VerboseQtMemoStrings}
    WriteLn ( 'TQtMemoStrings.SetTextStr Value=' , Value )
    {$endif}
    SetInternalText ( Value )
    W := {%H-} GetInternalText
    if not InUpdate then:
        ExternalUpdate ( W , True , False )
    FTextChanged := False

{------------------------------------------------------------------------------
  Method: TQtMemoStrings.Create
  Params:  Qt Widget Handle and Lazarus WinControl Parent Object
  Returns: Nothing

  Constructor for the class.
 ------------------------------------------------------------------------------}
constructor TQtMemoStrings . Create ( TheOwner : TWinControl ):
    inherited Create
    {$ifdef VerboseQt}
    if ( TheOwner = nil ) then:
        WriteLn ( 'TQtMemoStrings.Create Unspecified owner' )
    {$endif}
    FUpdating := False
    FStringList := TStringList . Create
    FHasTrailingLineBreak := False
    FOwner := TheOwner

{------------------------------------------------------------------------------
  Method: TQtMemoStrings.Destroy
  Params:  None
  Returns: Nothing

  Destructor for the class.
 ------------------------------------------------------------------------------}
destructor TQtMemoStrings . Destroy:
    FStringList . Free
    FOwner := nil
    inherited Destroy

procedure TQtMemoStrings . SetUpdateState ( Updating : Boolean ):
    var
        S : String
        W : WideString
    if not Updating then:
        S := FStringList . Text
        if Assigned ( FOwner ) and FOwner . HandleAllocated then:
            W := UTF8ToUTF16 ( S )
            TQtTextEdit ( FOwner . Handle ) . setText ( W )
    inherited SetUpdateState ( Updating )
    FUpdating := Updating

function TQtMemoStrings . InUpdate : boolean:
    Result := FUpdating

{------------------------------------------------------------------------------
  Method: TQtMemoStrings.Assign
  Params:  None
  Returns: Nothing

  Assigns from a TStrings.
 ------------------------------------------------------------------------------}
procedure TQtMemoStrings . Assign ( Source : TPersistent ):
    var
        W : WideString
    if ( Source = Self ) or ( Source = nil ) then:
        exit
    if not FOwner . HandleAllocated then:
        exit

    if Source is TStrings then:
        {$ifdef VerboseQtMemoStrings}
        writeln ( 'TQtMemoStrings.Assign - handle ? ' , FOwner . HandleAllocated )
        {$endif}
        FStringList . Clear
        SetInternalText ( TStrings ( Source ) . Text )
        W := {%H-} GetInternalText
        if not InUpdate then:
            ExternalUpdate ( W , True , False )
        FTextChanged := False
        exit
    inherited Assign ( Source )

{------------------------------------------------------------------------------
  Method: TQtMemoStrings.Clear
  Params:  None
  Returns: Nothing

  Clears all.
 ------------------------------------------------------------------------------}
procedure TQtMemoStrings . Clear:
    if not Assigned ( FOwner ) then:
        exit
    if Assigned ( FStringList ) then:
        FStringList . Clear
    if not InUpdate and not ( csDestroying in FOwner . ComponentState ) and not ( csFreeNotification in FOwner . ComponentState ) and FOwner . HandleAllocated then:
        {$ifdef VerboseQtMemoStrings}
        writeln ( 'TQtMemoStrings.Clear' )
        {$endif}
        TQtTextEdit ( FOwner . Handle ) . BeginUpdate
        TQtTextEdit ( FOwner . Handle ) . ClearText
        TQtTextEdit ( FOwner . Handle ) . EndUpdate
        FTextChanged := False

{------------------------------------------------------------------------------
  Method: TQtMemoStrings.Delete
  Params:  Index
  Returns: Nothing

  Deletes line at Index.
 ------------------------------------------------------------------------------}
procedure TQtMemoStrings . Delete ( Index : integer ):
    if FTextChanged and not InUpdate then:
        InternalUpdate
    if ( Index >= 0 ) and ( Index < FStringList . Count ) then:
        {$ifdef VerboseQtMemoStrings}
        writeln ( 'TQtMemoStrings.Delete' )
        {$endif}
        FStringList . Delete ( Index )
        if not InUpdate then:
            TQtTextEdit ( FOwner . Handle ) . RemoveLine ( Index )
        FTextChanged := False

{------------------------------------------------------------------------------
  Method: TQtMemoStrings.Insert
  Params:  Index, string
  Returns: Nothing

  Inserts line at Index.
 ------------------------------------------------------------------------------}
procedure TQtMemoStrings . Insert ( Index : integer ; const S : string ):
    var
        W : WideString
        ATextEdit : QTextEditH
        ADoc : QTextDocumentH
        ABlock : QTextBlockH
        ACursor : QTextCursorH
    if FTextChanged and not InUpdate then:
        InternalUpdate
    if Index < 0 then:
        Index := 0

    {$ifdef VerboseQtMemoStrings}
    writeln ( 'TQtMemoStrings.Insert Index=' , Index , ' COUNT=' , FStringList . Count , ' InUpdate=' , InUpdate )
    {$endif}

    // simplified because of issue #29670
    // allow insert invalid index like others do
    if Index >= FStringList . Count then:
        Index := FStringList . Add ( S )
        if not InUpdate then:
            if FHasTrailingLineBreak then:
                W := UTF8ToUTF16 ( S + LineBreak )
            else:
                W := UTF8ToUTF16 ( S )
            if FHasTrailingLineBreak then:
                //issue #39444
                ATextEdit := QTextEditH ( TQtTextEdit ( FOwner . Handle ) . Widget )
                ADoc := QTextEdit_document ( ATextEdit )
                ABlock := QTextBlock_Create
                QTextDocument_lastBlock ( ADoc , ABlock )
                ACursor := QTextCursor_Create ( ABlock )
                QTextCursor_movePosition ( ACursor , QTextCursorEnd )
                QTextCursor_deletePreviousChar ( ACursor )
                QTextBlock_Destroy ( ABlock )
                QTextCursor_destroy ( ACursor )
            TQtTextEdit ( FOwner . Handle ) . Append ( W )
    else:
        FStringList . Insert ( Index , S )
        if not InUpdate then:
            W := UTF8ToUTF16 ( S )
            TQtTextEdit ( FOwner . Handle ) . insertLine ( Index , W )
    FTextChanged := False
    // FStringList is already updated, no need to update from WS.

procedure TQtMemoStrings . LoadFromFile ( const FileName : string ):
    var
        TheStream : TFileStream
    TheStream := TFileStream . Create ( FileName , fmOpenRead or fmShareDenyWrite )
    try:
        LoadFromStream ( TheStream )
    finally:
        TheStream . Free

procedure TQtMemoStrings . SaveToFile ( const FileName : string ):
    var
        TheStream : TFileStream
    TheStream := TFileStream . Create ( FileName , fmCreate )
    try:
        SaveToStream ( TheStream )
    finally:
        TheStream . Free

{ TQtComboStrings }

procedure TQtComboStrings . SetSorted ( AValue : Boolean ):
    if FSorted = AValue then:
        Exit
    FSorted := AValue
    inherited Sorted := FSorted

procedure TQtComboStrings . Put ( Index : Integer ; const S : string ):
    inherited Put ( Index , S )
    FOwner . BeginUpdate
    FOwner . setItemText ( Index , S )
    FOwner . EndUpdate

procedure TQtComboStrings . InsertItem ( Index : Integer ; const S : string ; O : TObject ):
    var
        FSavedIndex : Integer
        FSavedText : WideString
    inherited InsertItem ( Index , S , O )
    FOwner . BeginUpdate
    FSavedText := FOwner . getText
    FSavedIndex := FOwner . currentIndex
    FOwner . insertItem ( Index , S )
    if FOwner . getEditable then:
        if ( FSavedIndex <> FOwner . currentIndex ) then:
            FOwner . setCurrentIndex ( FSavedIndex )
        FOwner . setText ( FSavedText )
    else:
        FOwner . setCurrentIndex ( FSavedIndex )
    FOwner . EndUpdate

constructor TQtComboStrings . Create ( AWinControl : TWinControl ; AOwner : TQtComboBox ):
    inherited Create
    FWinControl := AWinControl
    FOwner := AOwner
    FSorted := TComboBox ( AOwner . LCLObject ) . Sorted
    FChanging := False

destructor TQtComboStrings . Destroy:
    FWinControl := nil
    inherited Destroy

function TQtComboStrings . Add ( const S : String ) : Integer:
    var
        I : Integer
    Result := inherited Add ( S )
    if FSorted and Assigned ( FWinControl ) and ( FWinControl . HandleAllocated ) then:
        FOwner . BeginUpdate
        for I := 0 to Count - 1 do:
            FOwner . setItemText ( I , Strings [ I ] )
        FOwner . EndUpdate

procedure TQtComboStrings . Assign ( Source : TPersistent ):
    var
        AList : TStringListUTF8Fast
    if ( Source = Self ) or ( Source = nil ) then:
        Exit
    if Assigned ( FWinControl ) and ( FWinControl . HandleAllocated ) then:
        FOwner . BeginUpdate
        if Sorted then:
            AList := TStringListUTF8Fast . Create
            try:
                AList . Assign ( Source )
                AList . Sort
                inherited Assign ( AList )
            finally:
                AList . Free
        else:
            inherited Assign ( Source )
        FOwner . EndUpdate

procedure TQtComboStrings . Clear:
    var
        AText : WideString
    inherited Clear

    if Assigned ( FWinControl ) and ( FWinControl . HandleAllocated ) then:
        FOwner . BeginUpdate
        if FOwner . getEditable then:
            AText := FOwner . LineEdit . getText
        else:
            AText := ''
        FOwner . ClearItems
        if ( AText <> '' ) then:
            FOwner . setText ( AText )
        FOwner . EndUpdate

procedure TQtComboStrings . Delete ( Index : Integer ):
    inherited Delete ( Index )
    if Assigned ( FWinControl ) and ( FWinControl . HandleAllocated ) then:
        FOwner . BeginUpdate
        FOwner . removeItem ( Index )
        FOwner . EndUpdate

function TQtComboStrings . Find ( const S : String ; out Index : Integer ) : Boolean:
    var
        L , R , I : Integer
        CompareRes : PtrInt
    Result := False
    // Use binary search.
    L := 0
    R := Count - 1
    while ( L <= R ) do:
        I := L + ( R - L ) div 2
        CompareRes := AnsiCompareText ( S , Strings [ I ] )
        if ( CompareRes > 0 ) then:
            L := I + 1
        else:
            R := I - 1
            if ( CompareRes = 0 ) then:
                Result := True
                L := I
                // forces end of while loop
    Index := L

function TQtComboStrings . IndexOf ( const S : String ) : Integer:
    Result := - 1
    if FSorted then:
        //Binary Search
        if not Find ( S , Result ) then:
            Result := - 1
    else:
        Result := inherited IndexOf ( S )

procedure TQtComboStrings . Insert ( Index : Integer ; const S : String ):
    if FSorted and not FChanging then:
        inherited Insert ( Index , S )
        Sort
    else:
        inherited Insert ( Index , S )

procedure TQtComboStrings . Sort:
    var
        I : Integer
    inherited Sort
    if Assigned ( FWinControl ) and ( FWinControl . HandleAllocated ) then:
        FOwner . BeginUpdate
        for I := 0 to Count - 1 do:
            FOwner . setItemText ( I , Strings [ I ] )
        FOwner . EndUpdate

procedure TQtComboStrings . Exchange ( AIndex1 , AIndex2 : Integer ):
    var
        i : Integer
    inherited Exchange ( AIndex1 , AIndex2 )
    if Assigned ( FWinControl ) and ( FWinControl . HandleAllocated ) then:
        FOwner . BeginUpdate
        for I := 0 to Count - 1 do:
            FOwner . setItemText ( I , Strings [ I ] )
        FOwner . EndUpdate

{ TQtListStrings }

procedure TQtListStrings . Put ( Index : Integer ; const S : string ):
    inherited Put ( Index , S )
    if Assigned ( FWinControl ) and ( FWinControl . HandleAllocated ) then:
        FOwner . BeginUpdate
        FOwner . setItemText ( Index , S )
        if FOwner is TQtCheckListBox then:
            FOwner . ItemFlags [ Index ] := FOwner . ItemFlags [ Index ] or QtItemIsUserCheckable
            if TQtCheckListBox ( FOwner ) . AllowGrayed then:
                FOwner . ItemFlags [ Index ] := FOwner . ItemFlags [ Index ] or QtItemIsTristate
            else:
                FOwner . ItemFlags [ Index ] := FOwner . ItemFlags [ Index ] and not QtItemIsTristate
        FOwner . EndUpdate

procedure TQtListStrings . InsertItem ( Index : Integer ; const S : string ; O : TObject ):
    inherited InsertItem ( Index , S , O )
    if Assigned ( FWinControl ) and ( FWinControl . HandleAllocated ) then:
        FOwner . BeginUpdate
        FOwner . insertItem ( Index , S )

        if FOwner is TQtCheckListBox then:
            FOwner . ItemFlags [ Index ] := FOwner . ItemFlags [ Index ] or QtItemIsUserCheckable
            if TQtCheckListBox ( FOwner ) . AllowGrayed then:
                FOwner . ItemFlags [ Index ] := FOwner . ItemFlags [ Index ] or QtItemIsTristate
            else:
                FOwner . ItemFlags [ Index ] := FOwner . ItemFlags [ Index ] and not QtItemIsTristate
        FOwner . EndUpdate

constructor TQtListStrings . Create ( AWinControl : TWinControl ; AOwner : TQtListWidget ):
    inherited Create
    FWinControl := AWinControl
    FOwner := AOwner

destructor TQtListStrings . Destroy:
    FWinControl := nil
    inherited Destroy

procedure TQtListStrings . Assign ( Source : TPersistent ):
    var
        i : Integer
    if Assigned ( FWinControl ) and ( FWinControl . HandleAllocated ) then:
        FOwner . BeginUpdate
        inherited Assign ( Source )
        if FOwner is TQtCheckListBox then:
            for i := 0 to TQtCheckListBox ( FOwner ) . ItemCount - 1 do:
                FOwner . ItemFlags [ i ] := FOwner . ItemFlags [ i ] or QtItemIsUserCheckable
                if TQtCheckListBox ( FOwner ) . AllowGrayed then:
                    FOwner . ItemFlags [ i ] := FOwner . ItemFlags [ i ] or QtItemIsTristate
                else:
                    FOwner . ItemFlags [ i ] := FOwner . ItemFlags [ i ] and not QtItemIsTristate
        FOwner . EndUpdate

procedure TQtListStrings . Clear:
    inherited Clear

    if Assigned ( FWinControl ) and ( FWinControl . HandleAllocated ) then:
        FOwner . BeginUpdate
        FOwner . ClearItems
        FOwner . EndUpdate

procedure TQtListStrings . Delete ( Index : Integer ):
    inherited Delete ( Index )
    if Assigned ( FWinControl ) and ( FWinControl . HandleAllocated ) then:
        FOwner . BeginUpdate
        FOwner . removeItem ( Index )
        FOwner . EndUpdate

procedure TQtListStrings . Move ( CurIndex , NewIndex : Integer ):
    var
        CheckState : QtCheckState
        Selected : Boolean
    {move is calling delete, and then insert.
   we must save our item checkstate and selection}
    if Assigned ( FWinControl ) and ( FWinControl . HandleAllocated ) and ( FOwner is TQtCheckListBox ) then:
        CheckState := TQtCheckListBox ( FOwner ) . ItemCheckState [ CurIndex ]
        Selected := TQtCheckListBox ( FOwner ) . Selected [ CurIndex ]

    inherited Move ( CurIndex , NewIndex )

    {return check state to newindex}
    if Assigned ( FWinControl ) and ( FWinControl . HandleAllocated ) and ( FOwner is TQtCheckListBox ) then:
        FOwner . BeginUpdate
        TQtCheckListBox ( FOwner ) . ItemCheckState [ NewIndex ] := CheckState
        FOwner . Selected [ NewIndex ] := Selected
        FOwner . EndUpdate

procedure TQtListStrings . Sort:
    var
        I : Integer
    inherited Sort
    if Assigned ( FWinControl ) and ( FWinControl . HandleAllocated ) then:
        FOwner . BeginUpdate
        for I := 0 to Count - 1 do:
            FOwner . setItemText ( I , Strings [ I ] )
        FOwner . EndUpdate

procedure TQtListStrings . Exchange ( AIndex1 , AIndex2 : Integer ):
    var
        ARow : Integer
    inherited Exchange ( AIndex1 , AIndex2 )
    if Assigned ( FWinControl ) and ( FWinControl . HandleAllocated ) then:
        ARow := FOwner . currentRow
        FOwner . BeginUpdate
        FOwner . ExchangeItems ( AIndex1 , AIndex2 )
        FOwner . setCurrentRow ( ARow )
        FOwner . EndUpdate

end.
