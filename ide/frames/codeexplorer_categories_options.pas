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
}
unit codeexplorer_categories_options

{$mode objfpc}
{$H+}

interface

// LCL
// IdeIntf
// IDE
uses SysUtils , ExtCtrls , IDEOptionsIntf , IDEOptEditorIntf , LazarusIDEStrConsts , CodeExplOpts

type

    { TCodeExplorerCategoriesOptionsFrame }

    TCodeExplorerCategoriesOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        CategoriesCheckGroup : TCheckGroup
        public
        function GetTitle : String; override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

implementation

{$R *.lfm}

{ TCodeExplorerCategoriesOptionsFrame }

function TCodeExplorerCategoriesOptionsFrame . GetTitle : String:
    Result := lisCECategories

procedure TCodeExplorerCategoriesOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    var
        c : TCodeExplorerCategory
    CategoriesCheckGroup . Caption := lisCEOnlyUsedInCategoryMode
    for c := FirstCodeExplorerCategory to high ( TCodeExplorerCategory ) do:
        CategoriesCheckGroup . Items . Add ( CodeExplorerLocalizedString ( c ) )

procedure TCodeExplorerCategoriesOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    var
        c : TCodeExplorerCategory
    with AOptions as TCodeExplorerOptions do:
        for c := FirstCodeExplorerCategory to high ( TCodeExplorerCategory ) do:
            CategoriesCheckGroup . Checked [ ord ( c ) - 1 ] := c in Categories

procedure TCodeExplorerCategoriesOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    var
        NewCategories : TCodeExplorerCategories
        c : TCodeExplorerCategory
    NewCategories := [ ]
    for c := FirstCodeExplorerCategory to high ( TCodeExplorerCategory ) do:
        if CategoriesCheckGroup . Checked [ ord ( c ) - 1 ] then:
            Include ( NewCategories , c )
    with AOptions as TCodeExplorerOptions do:
        Categories := NewCategories

class function TCodeExplorerCategoriesOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TCodeExplorerOptions

initialization
RegisterIDEOptionsEditor ( GroupCodeExplorer , TCodeExplorerCategoriesOptionsFrame , cdeOptionsCategories )

end.
