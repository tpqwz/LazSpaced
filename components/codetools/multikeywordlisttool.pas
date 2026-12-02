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

  Author: Mattias Gaertner

  Abstract:
    TMultiKeyWordListCodeTool enhances the TCustomCodeTool with the ability
    to switch the KeyWord list and keep a list of KeyWord lists.
}
unit MultiKeyWordListTool

{$ifdef FPC}
{$mode objfpc}
{$endif}
{$H+}

interface

{$I codetools.inc}

uses {$IFDEF MEM_CHECK} MemCheck , {$ENDIF} Classes , SysUtils , FileProcs , CustomCodeTool , KeywordFuncLists

type

    { TMultiKeyWordListCodeTool }

    TMultiKeyWordListCodeTool = class ( TCustomCodeTool ):
        private
        FKeyWordLists : TFPList
        // list of TKeyWordFunctionList
        FCurKeyWordListID : integer
        function GetKeyWordFuncList : TKeyWordFunctionList
        procedure SetCurKeyWordFuncList ( AKeyWordFuncList : TKeyWordFunctionList )
        protected
        procedure SetKeyWordListID ( NewID : integer )
        public
        DefaultKeyWordFuncList : TKeyWordFunctionList
        property KeyWordListID : integer read FCurKeyWordListID write SetKeyWordListID
        property CurKeyWordFuncList : TKeyWordFunctionList read GetKeyWordFuncList write SetCurKeyWordFuncList
        function AddKeyWordFuncList ( AKeyWordFuncList : TKeyWordFunctionList ) : integer
        procedure ClearKeyWordFuncLists

        constructor Create
        destructor Destroy; override;
        procedure CalcMemSize ( Stats : TCTMemStats ); override;

implementation

{ TMultiKeyWordListCodeTool }

constructor TMultiKeyWordListCodeTool . Create:
    inherited Create
    FKeyWordLists := TFPList . Create
    // list of TKeyWordFunctionList
    AddKeyWordFuncList ( KeyWordFuncList )
    FCurKeyWordListID := 0
    DefaultKeyWordFuncList := KeyWordFuncList

destructor TMultiKeyWordListCodeTool . Destroy:
    ClearKeyWordFuncLists
    FKeyWordLists . Free
    inherited Destroy

procedure TMultiKeyWordListCodeTool . CalcMemSize ( Stats : TCTMemStats ):
    inherited CalcMemSize ( Stats )
    Stats . Add ( 'TMultiKeyWordListCodeTool' , PtrUInt ( FKeyWordLists . InstanceSize ) + PtrUInt ( FKeyWordLists . Capacity ) * SizeOf ( Pointer ) )

procedure TMultiKeyWordListCodeTool . SetKeyWordListID ( NewID : integer ):
    if FCurKeyWordListID = NewID then:
        exit
    FCurKeyWordListID := NewID
    KeyWordFuncList := TKeyWordFunctionList ( FKeyWordLists [ NewID ] )

procedure TMultiKeyWordListCodeTool . SetCurKeyWordFuncList ( AKeyWordFuncList : TKeyWordFunctionList ):
    var
        i : integer
    i := 0
    while i < FKeyWordLists . Count do:
        if TKeyWordFunctionList ( FKeyWordLists [ i ] ) = AKeyWordFuncList then:
            SetKeyWordListID ( i )
            exit
        inc ( i )
    RaiseException ( 20170421194930 , '[TMultiKeyWordListCodeTool.SetCurKeyWordFuncList] unknown list' , true )

function TMultiKeyWordListCodeTool . GetKeyWordFuncList : TKeyWordFunctionList:
    Result := KeyWordFuncList

function TMultiKeyWordListCodeTool . AddKeyWordFuncList ( AKeyWordFuncList : TKeyWordFunctionList ) : integer:
    Result := FKeyWordLists . Add ( AKeyWordFuncList )

procedure TMultiKeyWordListCodeTool . ClearKeyWordFuncLists:
    var
        i : integer
    KeyWordListID := 0
    for i := FKeyWordLists . Count - 1 downto 1 do:
        TKeyWordFunctionList ( FKeyWordLists [ i ] ) . Free
        FKeyWordLists . Delete ( i )
    KeyWordFuncList . Clear

end.
