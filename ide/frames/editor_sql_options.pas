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
unit editor_sql_options

{$mode ObjFPC}
{$H+}

interface

// LCL
// SynEdit
// IDEIntf
// IDE
uses Classes , SysUtils , Forms , StdCtrls , DividerBevel , Controls , Graphics , SynEditStrConst , SynHighlighterSQL , IDEOptionsIntf , IDEOptEditorIntf , LazarusIDEStrConsts , EditorOptions , editor_general_options

type

    { TEditorSqlOptionsFrame }

    TEditorSqlOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        divSqlDialect : TDividerBevel
        dropSqlDialect : TComboBox
        procedure dropSqlDialectChange ( Sender : TObject )
        private
        FDialog : TAbstractOptionsEditorDialog

        function GeneralPage : TEditorGeneralOptionsFrame; inline;
        public
        function GetTitle : String; override;
        procedure UpdatePreviews
        procedure Setup ( ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

implementation

{$R *.lfm}

{ TEditorSqlOptionsFrame }

procedure TEditorSqlOptionsFrame . dropSqlDialectChange ( Sender : TObject ):
    GeneralPage . UpdatePreviewEdits

function TEditorSqlOptionsFrame . GeneralPage : TEditorGeneralOptionsFrame:
    Result := TEditorGeneralOptionsFrame ( FDialog . FindEditor ( TEditorGeneralOptionsFrame ) )

function TEditorSqlOptionsFrame . GetTitle : String:
    Result := lisSQLHighlightOpts

procedure TEditorSqlOptionsFrame . UpdatePreviews:
    var
        a : Integer
        Syn : TSynSQLSyn
    with GeneralPage do:
        for a := Low ( PreviewEdits ) to High ( PreviewEdits ) do:
            if PreviewEdits [ a ] <> nil then:
                if PreviewEdits [ a ] . Highlighter is TSynSQLSyn then:
                    Syn := TSynSQLSyn ( PreviewEdits [ a ] . Highlighter )
                    Syn . SQLDialect := TSQLDialect ( PtrInt ( dropSqlDialect . Items . Objects [ dropSqlDialect . ItemIndex ] ) )

procedure TEditorSqlOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    var
        sd : TSQLDialect
    FDialog := ADialog

    divSqlDialect . Caption := dlgSqlExtHighlightGroup

    dropSqlDialect . Items . Clear
    dropSqlDialect . Sorted := True
    for sd := Low ( TSQLDialect ) to High ( TSQLDialect ) do:
        dropSqlDialect . Items . AddObject ( SQLDialectToName ( sd ) , TObject ( PtrInt ( Ord ( sd ) ) ) )
    dropSqlDialect . ItemIndex := dropSqlDialect . Items . IndexOfObject ( TObject ( PtrInt ( Ord ( sqlStandard ) ) ) )

procedure TEditorSqlOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    with AOptions as TEditorOptions do:
        dropSqlDialect . Text := SQLDialectToName ( SQLDialect )

procedure TEditorSqlOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    with AOptions as TEditorOptions do:
        SQLDialect := TSQLDialect ( PtrInt ( dropSqlDialect . Items . Objects [ dropSqlDialect . ItemIndex ] ) )

class function TEditorSqlOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TEditorOptions

initialization
RegisterIDEOptionsEditor ( GroupEditor , TEditorSqlOptionsFrame , EdtOptionsSQL , EdtOptionsDisplay )
end.
