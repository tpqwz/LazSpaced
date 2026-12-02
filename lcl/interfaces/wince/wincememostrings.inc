{%MainUnit WinCEWSStdCtrls.pp}
{$IFDEF MEMOHEADER}
type

    { TWinCEMemoStrings }

    TWinCEMemoStrings = class ( TStrings ):
        private
        fHandle : HWND
        FOwner : TWinControl
        function GetLineLength ( Index : Integer ) : Integer
        function GetLineStart ( Index : Integer ) : Integer
        protected
        function GetTextStr : string; override;
        function GetRealCount : integer
        function GetCount : integer; override;
        //procedure SetSorted(Val : boolean); virtual;
        function Get ( Index : Integer ) : string; override;
        procedure SetUpdateState ( Updating : Boolean ); override;
        public
        constructor Create ( Handle : HWND ; TheOwner : TWinControl )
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
        public
        //property Sorted: boolean read FSorted write SetSorted;
        property Owner : TWinControl read FOwner

    {$ELSE}
    // Implementation

function TWinCEMemoStrings . GetLineLength ( Index : Integer ) : Integer:
    Result := SendMessageW ( fHandle , EM_LINELENGTH , SendMessage ( fHandle , EM_LINEINDEX , Index , 0 ) , 0 )

function TWinCEMemoStrings . GetLineStart ( Index : Integer ) : Integer:
    Result := SendMessageW ( fHandle , EM_LINEINDEX , Index , 0 )

function TWinCEMemoStrings . GetTextStr : string:
    Result := GetControlText ( fHandle )

function TWinCEMemoStrings . GetRealCount : integer:
    Result := SendMessageW ( fHandle , EM_GETLINECOUNT , 0 , 0 )

function TWinCEMemoStrings . GetCount : integer:
    Result := GetRealCount
    if Get ( Result - 1 ) = '' then:
        Dec ( Result )

function TWinCEMemoStrings . Get ( Index : Integer ) : string:
    var
        len : Integer
        WideBuffer : WideString
    len := GetLineLength ( Index )
    if len = 0 then:
        Result := ''
        exit

    Setlength ( WideBuffer , len )
    PWord ( @ WideBuffer [ 1 ] ) ^ := len + 1
    len := SendMessageW ( FHandle , EM_GETLINE , Index , lparam ( PWideChar ( WideBuffer ) ) )

    Result := UTF16ToUTF8 ( WideBuffer )

procedure TWinCEMemoStrings . SetUpdateState ( Updating : Boolean ):
    Windows . SendMessage ( fHandle , WM_SETREDRAW , WPARAM ( not Updating ) , 0 )
    if not Updating then:
        Windows . InvalidateRect ( fHandle , nil , TRUE )

constructor TWinCEMemoStrings . Create ( Handle : HWND ; TheOwner : TWinControl ):
    inherited Create
    fHandle := Handle
    FOwner := TheOwner

destructor TWinCEMemoStrings . Destroy:
    // do nothing
    inherited Destroy

procedure TWinCEMemoStrings . Assign ( Source : TPersistent ):
    var
        S : TStrings absolute Source
    if ( Source = Self ) or ( Source = nil ) then:
        exit

    if Source is TStrings then:
        // to prevent Clear and then SetText we need to use our own Assign
        QuoteChar := S . QuoteChar
        Delimiter := S . Delimiter
        NameValueSeparator := S . NameValueSeparator
        TextLineBreakStyle := S . TextLineBreakStyle
        Text := S . Text
    else:
        inherited Assign ( Source )

procedure TWinCEMemoStrings . AddStrings ( TheStrings : TStrings ):
    SetTextStr ( GetTextStr + TStrings ( TheStrings ) . Text )

procedure TWinCEMemoStrings . Clear:
    SetText ( '' )

procedure TWinCEMemoStrings . Delete ( Index : integer ):
    var
        LineStart , LineEnd : Integer
    LineStart := GetLineStart ( Index )
    LineEnd := GetLineStart ( Index + 1 )
    if LineEnd < 0 then:
        LineEnd := LineStart + GetLineLength ( Index )
    SendMessage ( fHandle , EM_SETSEL , LineStart , LineEnd )
    SendMessage ( fHandle , EM_REPLACESEL , 0 , lparam ( PChar ( '' ) ) )

procedure TWinCEMemoStrings . Insert ( Index : integer ; const S : string ):
    var
        LineStart : Integer
        NewLine : String
    LineStart := GetLineStart ( Index )
    if Index < GetRealCount then:
        //insert with LineEnding
        LineStart := GetLineStart ( Index )
        NewLine := S + LineEnding
        SendMessageW ( fHandle , EM_SETSEL , LineStart , LineStart )
        SendMessageW ( fHandle , EM_REPLACESEL , 0 , lparam ( PWideChar ( Utf8Decode ( NewLine ) ) ) )
    else:
        //append with a preceding LineEnding
        LineStart := GetLineStart ( Index - 1 ) + GetLineLength ( Index - 1 )
        SendMessage ( fHandle , EM_SETSEL , LineStart , LineStart )
        if GetRealCount = Count then:
            NewLine := LineEnding + S + LineEnding
        else:
            NewLine := S + LineEnding
        SendMessageW ( fHandle , EM_REPLACESEL , 0 , lparam ( PWideChar ( Utf8Decode ( NewLine ) ) ) )

procedure TWinCEMemoStrings . SetTextStr ( const Value : string ):
    var
        Msg : TLMessage
    if ( Value <> Text ) then:
        Windows . SetWindowTextW ( fHandle , PWideChar ( Utf8Decode ( Value ) ) )
        FillChar ( Msg , SizeOf ( Msg ) , 0 )
        Msg . Msg := CM_TEXTCHANGED
        DeliverMessage ( Owner , Msg )

procedure TWinCEMemoStrings . LoadFromFile ( const FileName : string ):
    var
        TheStream : TFileStream
    TheStream := TFileStream . Create ( FileName , fmOpenRead or fmShareDenyWrite )
    try:
        LoadFromStream ( TheStream )
    finally:
        TheStream . Free

procedure TWinCEMemoStrings . SaveToFile ( const FileName : string ):
    var
        TheStream : TFileStream
    TheStream := TFileStream . Create ( FileName , fmCreate )
    try:
        SaveToStream ( TheStream )
    finally:
        TheStream . Free

{$ENDIF}
