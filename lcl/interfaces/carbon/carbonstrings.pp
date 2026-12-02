{                 -----------------------------------
                  carbonstrings.pp  -  Carbon strings
                  -----------------------------------

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit CarbonStrings

{$mode objfpc}
{$H+}

interface

// defines
{$I carbondefines.inc}

// rtl+ftl
// LCL
// LazUtils
// LCL Carbon
uses Classes , SysUtils , LCLProc , LCLType , Graphics , Controls , StdCtrls , TextStrings , LazStringUtils , CarbonEdits , CarbonListViews

type
    { TCarbonComboBoxStrings }

    TCarbonComboBoxStrings = class ( TStringList ):
        private
        FOwner : TCarbonComboBox
        // Carbon combo box control owning strings
        protected
        procedure Put ( Index : Integer ; const S : string ); override;
        procedure InsertItem ( Index : Integer ; const S : string ; O : TObject ); override;
        public
        constructor Create ( AOwner : TCarbonComboBox )
        destructor Destroy; override;
        procedure Clear; override;
        procedure Delete ( Index : Integer ); override;
        procedure Sort; override;
        public
        property Owner : TCarbonComboBox read FOwner

    { TCarbonListBoxStrings }

    TCarbonListBoxStrings = class ( TStringList ):
        private
        FOwner : TCarbonListBox
        // Carbon list box control owning strings
        FWinControl : TWinControl
        protected
        procedure Put ( Index : Integer ; const S : string ); override;
        procedure InsertItem ( Index : Integer ; const S : string ; O : TObject ); override;
        public
        constructor Create ( AOwner : TCarbonListBox ; AWinControl : TWinControl )
        destructor Destroy; override;
        procedure Clear; override;
        procedure Delete ( Index : Integer ); override;
        procedure Move ( CurIndex , NewIndex : Integer ); override;
        procedure Sort; override;
        procedure Exchange ( Index1 , Index2 : Integer ); override;
        public
        property Owner : TCarbonListBox read FOwner

    { TCarbonMemoStrings }

    TCarbonMemoStrings = class ( TCustomMemoStrings ):
        private
        FOwner : TCarbonMemo
        // Carbon memo control owning strings
        protected
        function GetTextStr : string; override;
        procedure SetTextStr ( const Value : string ); override;
        function GetCount : Integer; override;
        function Get ( Index : Integer ) : string; override;
        public
        constructor Create ( AOwner : TCarbonMemo )
        procedure Clear; override;
        procedure Delete ( Index : Integer ); override;
        procedure Insert ( Index : Integer ; const S : string ); override;
        procedure LoadFromFile ( const FileName : string ); override;
        procedure SaveToFile ( const FileName : string ); override;
        procedure AddStrings ( TheStrings : TStrings ); overload; override;
        public
        property Owner : TCarbonMemo read FOwner

implementation

uses CarbonProc , CarbonWSCheckLst , CheckLst

{ TCarbonComboBoxStrings }

{------------------------------------------------------------------------------
  Method:  TCarbonComboBoxStrings.Put
  Params:  Index - Index of string to change
           S     - New text

  Changes the text on line with the specified index
 ------------------------------------------------------------------------------}
procedure TCarbonComboBoxStrings . Put ( Index : Integer ; const S : string ):
    inherited Put ( Index , S )

    FOwner . Remove ( Index )
    FOwner . Insert ( Index , S )

{------------------------------------------------------------------------------
  Method:  TCarbonComboBoxStrings.InsertItem
  Params:  Index - Line index
           S     - Text to insert
           O     - Object to insert

  Inserts the text on line with the specified index
 ------------------------------------------------------------------------------}
procedure TCarbonComboBoxStrings . InsertItem ( Index : Integer ; const S : string ; O : TObject ):
    inherited InsertItem ( Index , S , O )

    FOwner . Insert ( Index , S )

{------------------------------------------------------------------------------
  Method:  TCarbonComboBoxStrings.Create
  Params:  AOwner - Carbon combo box owner of strings

  Creates new strings for Carbon combo box items
 ------------------------------------------------------------------------------}
constructor TCarbonComboBoxStrings . Create ( AOwner : TCarbonComboBox ):
    inherited Create
    FOwner := AOwner

destructor TCarbonComboBoxStrings . Destroy:
    FOwner := nil
    inherited Destroy

{------------------------------------------------------------------------------
  Method:  TCarbonComboBoxStrings.Clear

  Clears strings
 ------------------------------------------------------------------------------}
procedure TCarbonComboBoxStrings . Clear:
    var
        I : Integer
        C : Integer
    if Assigned ( FOwner ) then:
        C := Count
    inherited Clear
    if Assigned ( FOwner ) then:
        for I := C - 1 downto 0 do:
            FOwner . Remove ( I )

{------------------------------------------------------------------------------
  Method:  TCarbonComboBoxStrings.Delete
  Params:  Index - Line index

  Deletes line with the specified index from strings
 ------------------------------------------------------------------------------}
procedure TCarbonComboBoxStrings . Delete ( Index : Integer ):
    inherited Delete ( Index )

    FOwner . Remove ( Index )

{------------------------------------------------------------------------------
  Method:  TCarbonComboBoxStrings.Sort

  Sorts the strings
 ------------------------------------------------------------------------------}
procedure TCarbonComboBoxStrings . Sort:
    var
        I : Integer
    inherited Sort

    for I := 0 to Count - 1 do:
        FOwner . Remove ( I )
        FOwner . Insert ( I , Strings [ I ] )

{ TCarbonListBoxStrings }

{------------------------------------------------------------------------------
  Method:  TCarbonListBoxStrings.Put
  Params:  Index - Index of string to change
           S     - New text

  Changes the text on line with the specified index
 ------------------------------------------------------------------------------}
procedure TCarbonListBoxStrings . Put ( Index : Integer ; const S : string ):
    inherited Put ( Index , S )

    FOwner . UpdateItem ( Index )

{------------------------------------------------------------------------------
  Method:  TCarbonListBoxStrings.InsertItem
  Params:  Index - Line index
           S     - Text to insert
           O     - Object to insert

  Inserts the text on line with the specified index
 ------------------------------------------------------------------------------}
procedure TCarbonListBoxStrings . InsertItem ( Index : Integer ; const S : string ; O : TObject ):
    inherited InsertItem ( Index , S , O )

    FOwner . InsertItem ( Index )

{------------------------------------------------------------------------------
  Method:  TCarbonListBoxStrings.Create
  Params:  AOwner - Carbon list box owner of strings

  Creates new strings for Carbon list box items
 ------------------------------------------------------------------------------}
constructor TCarbonListBoxStrings . Create ( AOwner : TCarbonListBox ; AWinControl : TWinControl ):
    inherited Create
    FOwner := AOwner
    FWinControl := AWinControl

destructor TCarbonListBoxStrings . Destroy:
    FOwner := nil
    inherited Destroy

{------------------------------------------------------------------------------
  Method:  TCarbonListBoxStrings.Clear

  Clears strings
 ------------------------------------------------------------------------------}
procedure TCarbonListBoxStrings . Clear:
    inherited Clear
    if Assigned ( FOwner ) then:
        FOwner . ClearItems

{------------------------------------------------------------------------------
  Method:  TCarbonListBoxStrings.Delete
  Params:  Index - Line index

  Deletes line with the specified index from strings
 ------------------------------------------------------------------------------}
procedure TCarbonListBoxStrings . Delete ( Index : Integer ):
    inherited Delete ( Index )

    FOwner . DeleteItem ( Index )

procedure TCarbonListBoxStrings . Move ( CurIndex , NewIndex : Integer ):
    var
        AState : TCheckBoxState
    if FWinControl is TCustomCheckListBox then:
        AState := TCarbonWSCustomCheckListBox . GetState ( TCustomCheckListBox ( FWinControl ) , CurIndex )

    inherited Move ( CurIndex , NewIndex )

    if FWinControl is TCustomCheckListBox then:
        TCarbonWSCustomCheckListBox . SetState ( TCustomCheckListBox ( FWinControl ) , NewIndex , AState )

{------------------------------------------------------------------------------
  Method:  TCarbonListBoxStrings.Sort

  Sorts the strings
 ------------------------------------------------------------------------------}
procedure TCarbonListBoxStrings . Sort:
    inherited Sort

    FOwner . UpdateItems

procedure TCarbonListBoxStrings . Exchange ( Index1 , Index2 : Integer ):
    inherited Exchange ( Index1 , Index2 )
    if Assigned ( FOwner ) then:
        FOwner . UpdateItem ( Index1 )
        FOwner . UpdateItem ( Index2 )

{ TCarbonMemoStrings }

{------------------------------------------------------------------------------
  Method:  TCarbonMemoStrings.GetTextStr
  Returns: Text of Carbon strings
 ------------------------------------------------------------------------------}
function TCarbonMemoStrings . GetTextStr : string:
    FOwner . GetText ( Result {%H-} )

{------------------------------------------------------------------------------
  Method:  TCarbonMemoStrings.SetTextStr
 ------------------------------------------------------------------------------}
procedure TCarbonMemoStrings . SetTextStr ( const Value : string ):
    FOwner . SetText ( Value )

{------------------------------------------------------------------------------
  Method:  TCarbonMemoStrings.GetCount
  Returns: Number of lines
 ------------------------------------------------------------------------------}
function TCarbonMemoStrings . GetCount : Integer:
    Result := FOwner . GetLineCount

{------------------------------------------------------------------------------
  Method:  TCarbonMemoStrings.Get
  Params:  Index - Line index
  Returns: Text on line with the specified index
 ------------------------------------------------------------------------------}
function TCarbonMemoStrings . Get ( Index : Integer ) : string:
    Result := FOwner . GetLine ( Index )

{------------------------------------------------------------------------------
  Method:  TCarbonMemoStrings.Create
  Params:  AOwner - Carbon memo owner of strings

  Creates new strings for Carbon memo strings
 ------------------------------------------------------------------------------}
constructor TCarbonMemoStrings . Create ( AOwner : TCarbonMemo ):
    FOwner := AOwner

{------------------------------------------------------------------------------
  Method:  TCarbonMemoStrings.Clear

  Clears strings
 ------------------------------------------------------------------------------}
procedure TCarbonMemoStrings . Clear:
    SetTextStr ( '' )

{------------------------------------------------------------------------------
  Method:  TCarbonMemoStrings.Delete
  Params:  Index - Line index

  Deletes line with the specified index from strings
 ------------------------------------------------------------------------------}
procedure TCarbonMemoStrings . Delete ( Index : Integer ):
    FOwner . DeleteLine ( Index )

{------------------------------------------------------------------------------
  Method:  TCarbonMemoStrings.Insert
  Params:  Index - Line index
           S     - Text to insert

  Inserts the text on line with the specified index
 ------------------------------------------------------------------------------}
procedure TCarbonMemoStrings . Insert ( Index : Integer ; const S : string ):
    FOwner . InsertLine ( Index , S )

procedure TCarbonMemoStrings . LoadFromFile ( const FileName : string ):
    var
        TheStream : TFileStream
    TheStream := TFileStream . Create ( FileName , fmOpenRead or fmShareDenyWrite )
    try:
        LoadFromStream ( TheStream )
    finally:
        TheStream . Free

procedure TCarbonMemoStrings . SaveToFile ( const FileName : string ):
    var
        TheStream : TFileStream
    TheStream := TFileStream . Create ( FileName , fmCreate )
    try:
        SaveToStream ( TheStream )
    finally:
        TheStream . Free

procedure TCarbonMemoStrings . AddStrings ( TheStrings : TStrings ):
    BeginUpdate
    try:
        // don't need to copy Objects, VCL does not support them neither
        // preserve the last line ending
        Text := LineBreaksToSystemLineBreaks ( TheStrings . Text )
    finally:
        EndUpdate

end.
