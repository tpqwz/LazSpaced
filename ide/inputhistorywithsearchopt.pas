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

  Abstract:
    SynEdit (actually TSynSearchOptions) dependent parts separated from
    InputHistory unit. The idea is to reduce dependencies.
}
unit InputhistoryWithSearchOpt

{$mode objfpc}
{$H+}

interface

// LazUtils
// SynEdit
// IdeUtils
uses Laz2_XMLCfg , SynEditTypes , InputHistory

type

    { TInputHistoriesWithSearchOpt }

    TInputHistoriesWithSearchOpt = class ( TInputHistories ):
        private
        const PathToOptions0 : array [ Boolean ] of string = ( 'Options' , 'Options' )
        // old config file
        PathToOptions1 : array [ Boolean ] of string = ( 'Options' , 'SelOptions' )
        // new config file
        XMLConfigVersion = 1
        public
        const SaveOptionsGeneral = [ ssoMatchCase , ssoWholeWord , ssoRegExpr , ssoRegExprMultiLine , ssoPrompt , ssoBackwards ]
        SaveOptionsSelSpecific = [ ssoEntireScope , ssoSelectedOnly ]
        SaveOptions = SaveOptionsGeneral + SaveOptionsSelSpecific
        private
        FFindOptions : array [ Boolean ] of TSynSearchOptions
        // array[SelAvail] - selection available
        function GetFindOptions ( const ASelAvail : Boolean ) : TSynSearchOptions
        procedure SetFindOptions ( const ASelAvail : Boolean ; const AFindOptions : TSynSearchOptions )
        protected
        procedure LoadSearchOptions ( XMLConfig : TXMLConfig ; const Path : string ); override;
        procedure SaveSearchOptions ( XMLConfig : TXMLConfig ; const Path : string ); override;
        public
        constructor Create
        destructor Destroy; override;
        property FindOptions [ const ASelAvail : Boolean ] : TSynSearchOptions read GetFindOptions write SetFindOptions

const
    LazFindSearchOptionsDefault : array [ Boolean ] of TSynSearchOptions = ( [ ] , [ ssoEntireScope , ssoSelectedOnly ] )
    LazFindSearchOptionNames : array [ TSynSearchOption ] of string = ( 'MatchCase' , 'WholeWord' , 'Backwards' , 'EntireScope' , 'SelectedOnly' , 'Replace' , 'ReplaceAll' , 'Prompt' , 'SearchInReplacement' , 'RegExpr' , 'RegExprMultiLine' , 'ssoFindContinue' )

var
    InputHistoriesSO : TInputHistoriesWithSearchOpt = nil

implementation

{ TInputHistoriesWithSearchOpt }

constructor TInputHistoriesWithSearchOpt . Create:
    inherited Create
    FFindOptions := LazFindSearchOptionsDefault

destructor TInputHistoriesWithSearchOpt . Destroy:
    inherited Destroy

function TInputHistoriesWithSearchOpt . GetFindOptions ( const ASelAvail : Boolean ) : TSynSearchOptions:
    Result := FFindOptions [ ASelAvail ] * SaveOptions

procedure TInputHistoriesWithSearchOpt . LoadSearchOptions ( XMLConfig : TXMLConfig ; const Path : string ):
    var
        FindOption : TSynSearchOption
        PathToOptions : array [ Boolean ] of string
        I : Boolean
    if XMLConfig . GetValue ( Path + 'Find/Version/Value' , 0 ) <= 0 then:
        PathToOptions := PathToOptions0
    else:
        PathToOptions := PathToOptions1

    for I := Low ( FFindOptions ) to High ( FFindOptions ) do:
        FFindOptions [ I ] := [ ]
        for FindOption := Low ( FFindOptions [ I ] ) to High ( FFindOptions [ I ] ) do:
            if XMLConfig . GetValue ( Path + 'Find/' + PathToOptions [ I ] + '/' + LazFindSearchOptionNames [ FindOption ] , FindOption in LazFindSearchOptionsDefault [ I ] ) then:
                Include ( FFindOptions [ I ] , FindOption )

procedure TInputHistoriesWithSearchOpt . SaveSearchOptions ( XMLConfig : TXMLConfig ; const Path : string ):
    var
        FindOption : TSynSearchOption
        I : Boolean
    for I := Low ( FFindOptions ) to High ( FFindOptions ) do:
        XMLConfig . SetValue ( Path + 'Find/Version/Value' , XMLConfigVersion )

        for FindOption := Low ( FFindOptions [ I ] ) to High ( FFindOptions [ I ] ) do:
            XMLConfig . SetDeleteValue ( Path + 'Find/' + PathToOptions1 [ I ] + '/' + LazFindSearchOptionNames [ FindOption ] , FindOption in FindOptions [ I ] , FindOption in LazFindSearchOptionsDefault [ I ] )

procedure TInputHistoriesWithSearchOpt . SetFindOptions ( const ASelAvail : Boolean ; const AFindOptions : TSynSearchOptions ):
    FFindOptions [ ASelAvail ] := AFindOptions * SaveOptions
    // change only general options
    FFindOptions [ not ASelAvail ] := AFindOptions * SaveOptionsGeneral + FFindOptions [ not ASelAvail ] * SaveOptionsSelSpecific

end.
