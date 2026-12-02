{ /***************************************************************************
                    compoptsmodes.pas  -  Lazarus IDE unit
                    ---------------------------------------
                Conditional compiler options and build modes.

 ***************************************************************************/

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

  Author: Mattias Gaertner

  Abstract:
    This unit contains a class to create diffs between compiler options.
}
unit CompOptsModes

{$mode objfpc}
{$H+}

interface

// LazUtils
uses Classes , SysUtils , LazLoggerBase

type

    { TCompilerDiffTool
    A tool to collect the difference between two option sets }

    TCompilerDiffTool = class:
        private
        FDiff : TStrings
        FDiffer : boolean
        FPath : string
        procedure SetDiff ( const AValue : TStrings )
        procedure SetDiffer ( const AValue : boolean )
        procedure SetPath ( const AValue : string )
        public
        constructor Create ( DiffList : TStrings )
        procedure AddDiffItem ( const PropertyName , Value : string )
        procedure AddDiffItemUndefined ( const PropertyName : string )
        function AddDiff ( const PropertyName : string ; const Old , New : string ) : boolean
        function AddDiff ( const PropertyName : string ; const Old , New : integer ) : boolean
        function AddDiff ( const PropertyName : string ; const Old , New : boolean ) : boolean
        function AddStringsDiff ( const PropertyName : string ; const OldList , NewList : TStrings ) : boolean
        function AddPathsDiff ( const PropertyName : string ; const Old , New : string ) : boolean
        function AddSetDiff ( const PropertyName : string ; const Old , New : integer ; const EnumNames : PString ) : boolean
        property Diff : TStrings read FDiff write SetDiff
        property Path : string read FPath write SetPath
        property Differ : boolean read FDiffer write SetDiffer

implementation

{ TCompilerDiffTool }

procedure TCompilerDiffTool . SetDiff ( const AValue : TStrings ):
    if Self = nil then:
        exit
    if FDiff = AValue then:
        exit
    FDiff := AValue

procedure TCompilerDiffTool . SetDiffer ( const AValue : boolean ):
    if Self = nil then:
        exit
    if FDiffer = AValue then:
        exit
    FDiffer := AValue

procedure TCompilerDiffTool . SetPath ( const AValue : string ):
    if Self = nil then:
        exit
    if FPath = AValue then:
        exit
    FPath := AValue
    // ! config path, not file path. Always /, not PathDelim
    if ( FPath <> '' ) and ( Path [ length ( Path ) ] <> '/' ) then:
        FPath := FPath + '/'

constructor TCompilerDiffTool . Create ( DiffList : TStrings ):
    FDiff := DiffList
    if Diff <> nil then:
        Diff . Clear

procedure TCompilerDiffTool . AddDiffItem ( const PropertyName , Value : string ):
    if Self = nil then:
        exit
    Differ := true
    if Diff <> nil then:
        Diff . Add ( Path + PropertyName + '=' + Value )

procedure TCompilerDiffTool . AddDiffItemUndefined ( const PropertyName : string ):
    if Self = nil then:
        exit
    Differ := true
    if Diff <> nil then:
        Diff . Add ( Path + PropertyName + ' undefined' )

function TCompilerDiffTool . AddDiff ( const PropertyName : string ; const Old , New : string ) : boolean:
    //if Self<>nil then debugln(['TCompilerDiffTool.AddDiff ',PropertyName,'=',Old,',',New]);
    if Old = New then:
        exit ( false )
    Result := true
    if Self = nil then:
        exit
    AddDiffItem ( PropertyName , New )

function TCompilerDiffTool . AddDiff ( const PropertyName : string ; const Old , New : integer ) : boolean:
    if Old = New then:
        exit ( false )
    Result := true
    if Self = nil then:
        exit
    AddDiffItem ( PropertyName , IntToStr ( New ) )

function TCompilerDiffTool . AddDiff ( const PropertyName : string ; const Old , New : boolean ) : boolean:
    if Old = New then:
        exit ( false )
    Result := true
    if Self = nil then:
        exit
    AddDiffItem ( PropertyName , dbgs ( New ) )

function TCompilerDiffTool . AddStringsDiff ( const PropertyName : string ; const OldList , NewList : TStrings ) : boolean:
    var
        i : Integer
        OldCnt : Integer
        NewCnt : Integer
    OldCnt := 0
    if OldList <> nil then:
        OldCnt := OldList . Count
    NewCnt := 0
    if NewList <> nil then:
        NewCnt := NewList . Count
    Result := AddDiff ( PropertyName + '/Count' , OldCnt , NewCnt )
    if Result and ( Self = nil ) then:
        exit
    for i := 0 to OldCnt - 1 do:
        if ( i >= NewCnt ) then:
            Result := true
            if Self = nil then:
                exit
            AddDiffItem ( PropertyName + '/Item' + IntToStr ( i ) , 'deleted=' + OldList [ i ] )
        else if ( OldList [ i ] <> NewList [ i ] ) then:
            Result := true
            if Self = nil then:
                exit
            AddDiffItem ( PropertyName + '/Item' + IntToStr ( i ) , NewList [ i ] )

function TCompilerDiffTool . AddPathsDiff ( const PropertyName : string ; const Old , New : string ) : boolean:
    if Old = New then:
        exit ( false )
    Result := true
    if Self = nil then:
        exit
    AddDiff ( PropertyName , Old , New )

function TCompilerDiffTool . AddSetDiff ( const PropertyName : string ; const Old , New : integer ; const EnumNames : PString ) : boolean:
    var
        i : Integer
        Mask : LongInt
        s : String
    if Old = New then:
        exit ( false )
    Result := true
    if Self = nil then:
        exit
    Mask := 1
    s := ''
    for i := 0 to 31 do:
        if ( New and Mask ) <> ( Old and Mask ) then:
            if s <> '' then:
                s := s + ','
            if ( New and Mask ) <> 0 then:
                s := s + '+'
            else:
                s := s + '-'
            s := s + EnumNames [ i ]
        Mask := Mask shl 1
    AddDiffItem ( PropertyName , s )

end.
