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
unit codetools_space_options

{$mode objfpc}
{$H+}

interface

// LCL
// CodeTools
// SynEdit
// IdeIntf
// IDE
uses Classes , SysUtils , StdCtrls , SourceChanger , SynEdit , SynEditTypes , IDEOptionsIntf , IDEOptEditorIntf , EditorOptions , atom_checkboxes_options

type

    { TCodetoolsSpaceOptionsFrame }

    TCodetoolsSpaceOptionsFrame = class ( TCodetoolsAtomCheckboxesOptionsFrame ):
        DoInsertSpaceAfterGroupBox : TGroupBox
        DoInsertSpaceInFrontGroupBox : TGroupBox
        SpacePreviewLabel : TLabel
        SpacePreviewSynEdit : TSynEdit
        procedure UpdateExample ( Sender : TObject )
        private
        BeautifyCodeOptions : TBeautifyCodeOptions
        FHighlighter : TPreviewPasSyn
        procedure UpdateSpaceExample
        procedure UpdatePreviewSettings
        procedure WriteBeautifyCodeOptions ( Options : TBeautifyCodeOptions )
        function GetHighlighter ( Options : TEditorOptions ) : TPreviewPasSyn
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        function GetTitle : String; override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

implementation

{$R *.lfm}

uses CodeToolsOptions , LazarusIDEStrConsts

{ TCodetoolsSpaceOptionsFrame }

procedure TCodetoolsSpaceOptionsFrame . UpdateExample ( Sender : TObject ):
    UpdateSpaceExample
    UpdatePreviewSettings

procedure TCodetoolsSpaceOptionsFrame . UpdateSpaceExample:
    const
        //do not change this, Unicode characters are threated as symbols by CodeTools
        SpaceExampleText = 'function F(Sender:TObject;const Val1,Val2,Val3:char;' + 'var Var1,Var2:array of const):integer;'#13 + 'const i=1+2+3;'#13 + 'begin'#13 + ' A:=@B.C;D:=3;E:=X[5];'#13 + ' PRec^.F:=PArr^[5];'#13 + ' {$I unit1.lrs}'#13 + ' {$R-}{$R+}'#13 + ' // ąčęęėįšųūž'#13 + 'end;'
    if BeautifyCodeOptions = nil then:
        Exit
    WriteBeautifyCodeOptions ( BeautifyCodeOptions )
    BeautifyCodeOptions . LineLength := 40
    SpacePreviewSynEdit . Text := BeautifyCodeOptions . BeautifyStatement ( SpaceExampleText , 0 )

procedure TCodetoolsSpaceOptionsFrame . UpdatePreviewSettings:
    var
        Options : TEditorOptions
    Options := EditorOpts
    SpacePreviewSynEdit . Highlighter := GetHighlighter ( Options )
    Options . GetSynEditPreviewSettings ( SpacePreviewSynEdit )
    SpacePreviewSynEdit . Gutter . Visible := False
    SpacePreviewSynEdit . Options := SpacePreviewSynEdit . Options + [ eoNoCaret , eoNoSelection ]
    SpacePreviewSynEdit . ReadOnly := True

procedure TCodetoolsSpaceOptionsFrame . WriteBeautifyCodeOptions ( Options : TBeautifyCodeOptions ):
    with Options do:
        DoInsertSpaceInFront := ReadAtomCheckBoxes ( DoInsertSpaceInFrontGroupBox )
        DoInsertSpaceAfter := ReadAtomCheckBoxes ( DoInsertSpaceAfterGroupBox )

function TCodetoolsSpaceOptionsFrame . GetHighlighter ( Options : TEditorOptions ) : TPreviewPasSyn:
    if FHighlighter = nil then:
        FHighlighter := TPreviewPasSyn . Create ( Self )
        Options . ReadHighlighterSettings ( FHighlighter , '' )
    Result := FHighlighter

constructor TCodetoolsSpaceOptionsFrame . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    BeautifyCodeOptions := TBeautifyCodeOptions . Create
    UpdateExample ( nil )

destructor TCodetoolsSpaceOptionsFrame . Destroy:
    BeautifyCodeOptions . Free
    inherited Destroy

function TCodetoolsSpaceOptionsFrame . GetTitle : String:
    Result := dlgSpaceNotCosmos

procedure TCodetoolsSpaceOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    const
        DoInsertSpaceAtoms = [ atKeyword , atIdentifier , atColon , atSemicolon , atComma , atPoint , atAt , atNumber , atStringConstant , atSymbol , atBracket , atCaret ]
    with DoInsertSpaceInFrontGroupBox do:
        Caption := dlgInsSpaceFront
        CreateAtomCheckBoxes ( DoInsertSpaceInFrontGroupBox , DoInsertSpaceAtoms , 2 , @ UpdateExample )

    with DoInsertSpaceAfterGroupBox do:
        Caption := dlgInsSpaceAfter
        CreateAtomCheckBoxes ( DoInsertSpaceAfterGroupBox , DoInsertSpaceAtoms , 2 , @ UpdateExample )

    with SpacePreviewLabel do:
        Caption := dlgWRDPreview

procedure TCodetoolsSpaceOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    with AOptions as TCodetoolsOptions do:
        SetAtomCheckBoxes ( DoInsertSpaceInFront , DoInsertSpaceInFrontGroupBox )
        SetAtomCheckBoxes ( DoInsertSpaceAfter , DoInsertSpaceAfterGroupBox )

procedure TCodetoolsSpaceOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    with AOptions as TCodetoolsOptions do:
        DoInsertSpaceInFront := ReadAtomCheckBoxes ( DoInsertSpaceInFrontGroupBox )
        DoInsertSpaceAfter := ReadAtomCheckBoxes ( DoInsertSpaceAfterGroupBox )

class function TCodetoolsSpaceOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TCodetoolsOptions

initialization
RegisterIDEOptionsEditor ( GroupCodetools , TCodetoolsSpaceOptionsFrame , CdtOptionsSpace )
end.
