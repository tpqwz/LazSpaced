{
 *****************************************************************************
 *                             TagsParamsHelper.pas                          *
 *                              --------------                               *
 *            Taglist and parameter handling for Amiga-sytle systems         *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit TagsParamsHelper

{$mode objfpc}
{$H+}

interface

uses {$ifdef HASAMIGA} Exec , Utility , {$endif} Classes , SysUtils , Math

{$ifndef HASAMIGA}
type
    TTagItem = record:
        ti_Tag : NativeUInt
        ti_Data : NativeUInt
    PTagItem = ^ TTagItem

const
    TAG_DONE = 0
    {$endif}

const
    TagTrue = 1
    TagFalse = 0

type

    { TATagList }

    TATagList = object:
        private
        List : array of TTagItem
        procedure TagDbgOut ( txt : string )
        public
        procedure Clear
        function GetTagPointer : PTagItem
        procedure AddTag ( Tag : LongWord ; Data : NativeUInt )
        procedure AddTags ( const AList : array of NativeUInt )
        procedure DebugPrint

    { TAParamList }

    TAParamList = object:
        private
        List : array of NativeUInt
        public
        procedure SetParams ( AList : array of NativeUInt )
        function GetParamPointer : Pointer

operator := ( AList : TATagList ) : PTagItem
operator := ( APList : TAParamList ) : Pointer
operator := ( APList : TAParamList ) : PNativeInt

implementation

{ TAParamList }

procedure TAParamList . SetParams ( AList : array of NativeUInt ):
    var
        i : Integer
    SetLength ( List , Length ( AList ) )
    for i := 0 to High ( List ) do:
        List [ i ] := AList [ i ]

function TAParamList . GetParamPointer : Pointer:
    if Length ( List ) > 0 then:
        Result := @ ( List [ 0 ] )
    else:
        Result := nil

operator := ( APList : TAParamList ) : Pointer:
    Result := APList . GetParamPointer

operator := ( APList : TAParamList ) : PNativeInt:
    Result := APList . GetParamPointer

{ TATagList }

procedure TATagList . Clear:
    SetLength ( List , 1 )
    List [ 0 ] . ti_Tag := TAG_DONE
    List [ 0 ] . ti_Data := 0

function TATagList . GetTagPointer : PTagItem:
    //DebugPrint;
    Result := @ ( List [ 0 ] )

procedure TATagList . AddTag ( Tag : LongWord ; Data : NativeUInt ):
    var
        CurIdx : Integer
    if Tag = TAG_DONE then:
        Exit
    CurIdx := Max ( 0 , High ( List ) )
    SetLength ( List , CurIdx + 2 )
    List [ CurIdx ] . ti_Tag := Tag
    List [ CurIdx ] . ti_Data := Data
    List [ CurIdx + 1 ] . ti_Tag := TAG_DONE
    List [ CurIdx + 1 ] . ti_Data := TAG_DONE

procedure TATagList . AddTags ( const AList : array of NativeUInt ):
    var
        Tag : LongWord
        Data : NativeUInt
        i : Integer
    i := 0
    while i <= High ( AList ) do:
        Tag := AList [ i ]
        Inc ( i )
        if i <= High ( AList ) then:
            Data := AList [ i ]
            Self . AddTag ( Tag , Data )
            Inc ( i )
        else:
            if Tag <> TAG_DONE then:
                {$ifdef HASAMIGA}
                SysDebugln ( 'AddTags called with odd number of Parameter (' + IntToStr ( Length ( AList ) ) + ')' )
                {$else}
                Writeln ( 'AddTags called with odd number of Parameter (' + IntToStr ( Length ( AList ) ) + ')' )
                {$endif}

procedure TATagList . TagDbgOut ( txt : string ):
    {$ifdef HASAMIGA}
    SysDebugln ( 'TagList(' + HexStr ( @ List [ 0 ] ) + '):' + txt )
    {$else}
    Writeln ( 'TagList(' + HexStr ( @ List [ 0 ] ) + '):' + txt )
    {$endif}

procedure TATagList . DebugPrint:
    var
        i : Integer
    TagDbgOut ( 'List with ' + IntToStr ( Length ( List ) ) + ' Entries.' )
    for i := 0 to High ( List ) do:
        TagDbgOut ( '+ ' + IntToStr ( i ) + '. ' + HexStr ( @ List [ i ] ) )
        TagDbgOut ( ' ' + IntToStr ( i ) + '. Tag: ' + HexStr ( Pointer ( List [ i ] . ti_Tag ) ) + ' Data: ' + HexStr ( Pointer ( List [ i ] . ti_Data ) ) )
        TagDbgOut ( '- ' + IntToStr ( i ) + '. ' + HexStr ( @ List [ i ] ) )
    TagDbgOut ( 'End Of List' )

operator := ( AList : TATagList ) : PTagItem:
    Result := AList . GetTagPointer

end.
