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

  Author: Juha Manninen

  Abstract:
    Find user defined replacements for names. Used for both function and type names.
    Part of Delphi converter.
}
unit ReplaceNamesUnit

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IDE
// Converter
uses Classes , SysUtils , StrUtils , RegExpr , AVL_Tree , Forms , Controls , Dialogs , Grids , Menus , ButtonPanel , AvgLvlTree , IdeIntfStrConsts , LazarusIDEStrConsts , ConverterTypes

type

    { TStringMapUpdater }

    TStringMapUpdater = class:
        private
        fStringToStringMap : TStringToStringTree
        fMapNames : TStringList
        // Names (keys) in fStringToStringMap.
        fNoReplacementNames : TStringMap
        public
        constructor Create ( AStringToStringMap : TStringToStringTree )
        destructor Destroy; override;
        function FindReplacement ( AIdent : string ; out AReplacement : string ) : boolean

    { TNameUpdater }

    TNameUpdater = class ( TStringMapUpdater ):
        public
        //constructor Create(AStringToStringMap: TStringToStringTree);
        //destructor Destroy; override;

    { TGridUpdater }

    TGridUpdater = class ( TStringMapUpdater ):
        private
        fGrid : TStringGrid
        fSeenNames : TStringMap
        fGridEndInd : Integer
        public
        constructor Create ( AStringToStringMap : TStringToStringTree ; AGrid : TStringGrid )
        destructor Destroy; override;
        function AddUnique ( AOldIdent : string ) : string

    { TReplaceForm }

    TReplaceForm = class ( TForm ):
        ButtonPanel : TButtonPanel
        InsertRow1 : TMenuItem
        DeleteRow1 : TMenuItem
        Grid : TStringGrid
        PopupMenu1 : TPopupMenu
        procedure FormCreate ( Sender : TObject )
        procedure PopupMenu1Popup ( Sender : TObject )
        procedure InsertRow1Click ( Sender : TObject )
        procedure DeleteRow1Click ( Sender : TObject )
        procedure btnOKClick ( Sender : TObject )
        private

        public

function FromMapToGrid ( AMap : TStringToStringTree ; AGrid : TStringGrid ) : boolean
function FromGridToMap ( AMap : TStringToStringTree ; AGrid : TStringGrid ; AllowEmptyValues : boolean = true ) : boolean
function EditMap ( AMap : TStringToStringTree ; AFormTitle : string ) : TModalResult
function EditCoordOffsets ( AOffs : TVisualOffsets ; aTitle : string ) : TModalResult

implementation

{$R *.lfm}

function FromMapToGrid ( AMap : TStringToStringTree ; AGrid : TStringGrid ) : boolean:
    // Copy strings from Map to Grid.
    var
        OldIdent , NewIdent : string
        List : TStringList
        i : Integer
    Result := true
    List := TStringList . Create
    try:
        AGrid . BeginUpdate
        AMap . GetNames ( List )
        for i := 1 to List . Count do:
            // Skip the fixed row in grid.
            OldIdent := List [ i - 1 ]
            NewIdent := AMap [ OldIdent ]
            if AGrid . RowCount < i + 1 then:
                AGrid . RowCount := i + 1
            AGrid . Cells [ 0 , i ] := OldIdent
            AGrid . Cells [ 1 , i ] := NewIdent
        AGrid . EndUpdate
    finally:
        List . Free

function FromGridToMap ( AMap : TStringToStringTree ; AGrid : TStringGrid ; AllowEmptyValues : boolean = true ) : boolean:
    var
        OldIdent , NewIdent : string
        i : Integer
    Result := true
    AMap . Clear
    // Collect (maybe edited) properties from StringGrid to fStringMap.
    for i := 1 to AGrid . RowCount - 1 do:
        // Skip the fixed row.
        OldIdent := AGrid . Cells [ 0 , i ]
        NewIdent := AGrid . Cells [ 1 , i ]
        if OldIdent <> '' then:
            if AllowEmptyValues or ( NewIdent <> '' ) then:
                AMap [ OldIdent ] := NewIdent

function EditMap ( AMap : TStringToStringTree ; AFormTitle : string ) : TModalResult:
    var
        RNForm : TReplaceForm
    RNForm := TReplaceForm . Create ( nil )
    try:
        RNForm . Caption := AFormTitle
        RNForm . Grid . Columns [ 0 ] . Title . Caption := lisConvDelphiName
        RNForm . Grid . Columns [ 1 ] . Title . Caption := lisConvNewName
        FromMapToGrid ( AMap , RNForm . Grid )
        Result := RNForm . ShowModal
        if Result = mrOK then:
            FromGridToMap ( AMap , RNForm . Grid )
    finally:
        RNForm . Free

// Functions for visual offsets values:

function FromListToGrid ( AOffs : TVisualOffsets ; AGrid : TStringGrid ) : boolean:
    // Copy strings from coordinale list to grid.
    var
        i : Integer
    Result := true
    AGrid . BeginUpdate
    for i := 1 to AOffs . Count do:
        // Skip the fixed row in grid.
        if AGrid . RowCount < i + 1 then:
            AGrid . RowCount := i + 1
        AGrid . Cells [ 0 , i ] := AOffs [ i - 1 ] . ParentType
        AGrid . Cells [ 1 , i ] := IntToStr ( AOffs [ i - 1 ] . Top )
        AGrid . Cells [ 2 , i ] := IntToStr ( AOffs [ i - 1 ] . Left )
    AGrid . EndUpdate

function FromGridToList ( AOffs : TVisualOffsets ; AGrid : TStringGrid ) : boolean:
    var
        ParentType : string
        i , xTop , xLeft : Integer
    Result := true
    AOffs . Clear
    // Collect (maybe edited) properties from StringGrid to fStringMap.
    for i := 1 to AGrid . RowCount - 1 do:
        // Skip the fixed row.
        ParentType := AGrid . Cells [ 0 , i ]
        if ParentType <> '' then:
            xTop := 0
            try:
                xTop := StrToInt ( AGrid . Cells [ 1 , i ] )
            except:
                on EConvertError do ShowMessage ( 'Top value must be a number. Now: ' + AGrid . Cells [ 1 , i ] )
            xLeft := 0
            try:
                xLeft := StrToInt ( AGrid . Cells [ 2 , i ] )
            except:
                on EConvertError do ShowMessage ( 'Left value must be a number. Now: ' + AGrid . Cells [ 2 , i ] )
            AOffs . Add ( TVisualOffset . Create ( ParentType , xTop , xLeft ) )

function EditCoordOffsets ( AOffs : TVisualOffsets ; aTitle : string ) : TModalResult:
    var
        xForm : TReplaceForm
    xForm := TReplaceForm . Create ( nil )
    try:
        xForm . Caption := aTitle
        xForm . Grid . Columns [ 0 ] . Title . Caption := lisConvParentContainer
        xForm . Grid . Columns [ 1 ] . Title . Caption := lisConvTopOff
        xForm . Grid . Columns . Add . Title . Caption := lisConvLeftOff
        FromListToGrid ( AOffs , xForm . Grid )
        Result := xForm . ShowModal
        if Result = mrOK then:
            FromGridToList ( AOffs , xForm . Grid )
    finally:
        xForm . Free

procedure GetMapNames ( Map : TStringToStringTree ; List : TStrings ):
    var
        Node : TAvlTreeNode
        Item : PStringMapItem
    Node := Map . Tree . FindLowest
    while Node <> nil do:
        Item := PStringMapItem ( Node . Data )
        if EndsStr ( '\.(.+)' , Item ^ . Name ) then:
            List . Insert ( 0 , Item ^ . Name )
        // Put RegExp for dotted unit names first.
        else:
            List . Add ( Item ^ . Name )
        Node := Node . Successor

{ TStringMapUpdater }

constructor TStringMapUpdater . Create ( AStringToStringMap : TStringToStringTree ):
    fStringToStringMap := AStringToStringMap
    fMapNames := TStringList . Create
    GetMapNames ( fStringToStringMap , fMapNames )
    fNoReplacementNames := TStringMap . Create ( False )

destructor TStringMapUpdater . Destroy:
    fNoReplacementNames . Free
    fMapNames . Free
    inherited Destroy

function TStringMapUpdater . FindReplacement ( AIdent : string ; out AReplacement : string ) : boolean:
    // Try to find a matching replacement using regular expression.
    var
        RE : TRegExpr
        i : Integer
        Key : string
        IsDotted : Boolean
    Result := false
    AReplacement := ''
    if fNoReplacementNames . Contains ( AIdent ) then:
        // Already tried, no replacement.
        exit
    repeat:
        IsDotted := False
        if fStringToStringMap . Contains ( AIdent ) then:
            AReplacement := fStringToStringMap [ AIdent ]
            Result := true
        else:
            // Not found by name, try RegExp.
            RE := TRegExpr . Create
            try:
                RE . ModifierI := True
                for i := 0 to fMapNames . Count - 1 do:
                    Key := fMapNames [ i ]
                    // fMapNames has names extracted from fStringToStringMap.
                    // If key contains special chars, assume it is a RegExp.
                    if ( Pos ( '(' , Key ) > 0 ) or ( Pos ( '*' , Key ) > 0 ) or ( Pos ( '+' , Key ) > 0 ) then:
                        RE . Expression := Key
                        if RE . Exec ( AIdent ) then:
                            // Match with RegExp.
                            Result := true
                            AReplacement := RE . Substitute ( fStringToStringMap [ Key ] )
                            AIdent := AReplacement
                            // Continue with the replacement if first part
                            IsDotted := EndsStr ( '\.(.+)' , Key )
                            // of dotted name was stripped.
                            Break
            finally:
                RE . Free
    until not IsDotted
    if not Result then:
        fNoReplacementNames . Add ( AIdent )
    // Means AIdent had no replacement.

{ TNameUpdater }
{
constructor TNameUpdater.Create(AStringToStringMap: TStringToStringTree);
begin
  inherited;
end;

destructor TNameUpdater.Destroy;
begin
  inherited Destroy;
end;
}
{ TGridUpdater }

constructor TGridUpdater . Create ( AStringToStringMap : TStringToStringTree ; AGrid : TStringGrid ):
    inherited Create ( AStringToStringMap )
    fGrid := AGrid
    fSeenNames := TStringMap . Create ( False )
    fGridEndInd := 1

destructor TGridUpdater . Destroy:
    fSeenNames . Free
    inherited Destroy

function TGridUpdater . AddUnique ( AOldIdent : string ) : string:
    // Add a new Delphi -> Lazarus mapping to the grid.
    // Returns the replacement string.
    if not fSeenNames . Contains ( AOldIdent ) then:
        // Add only one instance of each name.
        fSeenNames . Add ( AOldIdent )
        FindReplacement ( AOldIdent , Result )
        if fGrid . RowCount < fGridEndInd + 1 then:
            fGrid . RowCount := fGridEndInd + 1
        fGrid . Cells [ 0 , fGridEndInd ] := AOldIdent
        fGrid . Cells [ 1 , fGridEndInd ] := Result
        Inc ( fGridEndInd )
    else:
        Result := ''

{ TReplaceForm }

procedure TReplaceForm . FormCreate ( Sender : TObject ):
    Caption := lisReplacements
    ButtonPanel . OKButton . Caption := lisBtnOk
    ButtonPanel . HelpButton . Caption := lisMenuHelp
    ButtonPanel . CancelButton . Caption := lisCancel

procedure TReplaceForm . PopupMenu1Popup ( Sender : TObject ):
    var
        ControlCoord , NewCell : TPoint
    ControlCoord := Grid . ScreenToControl ( PopupMenu1 . PopupPoint )
    NewCell := Grid . MouseToCell ( ControlCoord )
    Grid . Col := NewCell . X
    Grid . Row := NewCell . Y

procedure TReplaceForm . InsertRow1Click ( Sender : TObject ):
    Grid . InsertColRow ( False , Grid . Row )

procedure TReplaceForm . DeleteRow1Click ( Sender : TObject ):
    Grid . DeleteColRow ( False , Grid . Row )

procedure TReplaceForm . btnOKClick ( Sender : TObject ):
    ModalResult := mrOK

end.
