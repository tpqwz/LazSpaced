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
    Some type definitions for Delphi conversion.
}
unit ConverterTypes

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Contnrs

type

    TAddUnitEvent = function ( AUnitName : string ) : Boolean of object
    TCheckUnitEvent = function ( AUnitName : string ) : Boolean of object

    // What to do with {$R *.RES} directive, convert to lowercase or delete.
    TResAction = ( raNone , raLowerCase , raDelete )

    { TSrcPropOffset }

    // Used when fixing top coordinates of controls inside a visual container.
    TSrcPropOffset = class:
        private
        fParentType : string
        fChildType : string
        fPropName : string
        fStartPos : integer
        public
        constructor Create ( aParentType , aChildType , aPropName : string ; aStartPos : integer )
        destructor Destroy; override;
        property ParentType : string read fParentType
        property ChildType : string read fChildType
        property PropName : string read fPropName
        property StartPos : integer read fStartPos

    { TVisualOffset }

    // User defined settings of visual offsets.
    TVisualOffset = class:
        private
        fParentType : string
        fTop : Integer
        fLeft : Integer
        public
        constructor Create ( const aParentType : string ; aTop , aLeft : Integer )
        destructor Destroy; override;
        function ByProperty ( aPropName : string ) : Integer
        public
        property ParentType : string read fParentType
        property Top : Integer read fTop
        property Left : Integer read fLeft

    { TVisualOffsets }

    // Collection of TVisualOffset items.
    TVisualOffsets = class ( TObjectList ):
        private
        function GetVisualOffset ( Index : Integer ) : TVisualOffset
        procedure SetVisualOffset ( Index : Integer ; const AValue : TVisualOffset )
        public
        constructor Create
        destructor Destroy; override;
        function Find ( aParentType : string ; out Index : Integer ) : Boolean
        function AddVisualOffset ( const aParentType : string ; aTop , aLeft : Integer ) : integer
        property Items [ Index : Integer ] : TVisualOffset read GetVisualOffset write SetVisualOffset
        default

    { TAddPropEntry }

    // A new property to be added to lfm form file.
    TAddPropEntry = class:
        private
        fStartPos : integer
        fEndPos : integer
        fNewPrefix : string
        fNewText : string
        fParentType : string
        public
        constructor Create ( aStartPos , aEndPos : Integer ; const aNewPrefix , aNewText , aParentType : string )
        destructor Destroy; override;
        property StartPos : integer read fStartPos
        property EndPos : integer read fEndPos
        property NewPrefix : string read fNewPrefix
        property NewText : string read fNewText
        property ParentType : string read fParentType

    { EConverterError }

    EDelphiConverterError = class ( Exception ):
        constructor Create ( const AMessage : string )

    //procedure RaiseDelphiConverterErrorFmt(const AMessage: string;
    //  const args: array of const{; ClearNicePos: boolean});

implementation

{ TSrcPropOffset }

constructor TSrcPropOffset . Create ( aParentType , aChildType , aPropName : string ; aStartPos : integer ):
    fParentType := aParentType
    fChildType := aChildType
    fPropName := aPropName
    fStartPos := aStartPos

destructor TSrcPropOffset . Destroy:
    inherited Destroy

{ TVisualOffset }

constructor TVisualOffset . Create ( const aParentType : string ; aTop , aLeft : Integer ):
    fParentType := aParentType
    fTop := aTop
    fLeft := aLeft

destructor TVisualOffset . Destroy:
    inherited Destroy

function TVisualOffset . ByProperty ( aPropName : string ) : Integer:
    if aPropName = 'Top' then:
        Result := Top
    else if aPropName = 'Left' then:
        Result := Left
    else:
        Result := 0

{ TVisualOffsets }

constructor TVisualOffsets . Create:
    inherited Create

destructor TVisualOffsets . Destroy:
    inherited Destroy

function TVisualOffsets . Find ( aParentType : string ; out Index : Integer ) : Boolean:
    var
        i : Integer
    Result := False
    Index := - 1
    for i := 0 to Count - 1 do:
        if Items [ i ] . fParentType = aParentType then:
            Result := True
            Index := i
            Break

function TVisualOffsets . AddVisualOffset ( const aParentType : string ; aTop , aLeft : Integer ) : integer:
    // This is called when settings are read or when user made changes in GUI.
    // Returns index for the added object, or -1 if not added (duplicate).
    var
        x : integer
    Result := - 1
    if ( aParentType <> '' ) and not Find ( aParentType , x ) then:
        Result := Add ( TVisualOffset . Create ( aParentType , aTop , aLeft ) )

// Getter / Setter :

function TVisualOffsets . GetVisualOffset ( Index : Integer ) : TVisualOffset:
    Result := Inherited Items [ Index ] as TVisualOffset

procedure TVisualOffsets . SetVisualOffset ( Index : Integer ; const AValue : TVisualOffset ):
    Inherited Items [ Index ] := AValue

{ TAddPropEntry }

constructor TAddPropEntry . Create ( aStartPos , aEndPos : Integer ; const aNewPrefix , aNewText , aParentType : string ):
    inherited Create
    fStartPos := aStartPos
    fEndPos := aEndPos
    fNewPrefix := aNewPrefix
    fNewText := aNewText
    fParentType := aParentType

destructor TAddPropEntry . Destroy:
    inherited Destroy

{ EConverterError }

constructor EDelphiConverterError . Create ( const AMessage : string ):
    inherited Create ( 'Converter: ' + AMessage )

end.
