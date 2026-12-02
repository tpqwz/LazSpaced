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
unit codetools_linesplitting_options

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
    { TCodetoolsLineSplittingOptionsFrame }

    TCodetoolsLineSplittingOptionsFrame = class ( TCodetoolsAtomCheckboxesOptionsFrame ):
        DoNotSplitLineAfterGroupBox : TGroupBox
        DoNotSplitLineInFrontGroupBox : TGroupBox
        LineLengthEdit : TEdit
        LineLengthLabel : TLabel
        SplitPreviewLabel : TLabel
        SplitPreviewSynEdit : TSynEdit
        procedure UpdateExample ( Sender : TObject )
        private
        BeautifyCodeOptions : TBeautifyCodeOptions
        FHighlighter : TPreviewPasSyn
        procedure UpdateSplitLineExample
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

{ TCodetoolsLineSplittingOptionsFrame }

procedure TCodetoolsLineSplittingOptionsFrame . UpdateExample ( Sender : TObject ):
    UpdateSplitLineExample
    UpdatePreviewSettings

procedure TCodetoolsLineSplittingOptionsFrame . UpdateSplitLineExample:
    const
        LineSplitExampleText = 'function F(Sender: TObject; const Val1, Val2, Val3:char; ' + 'var Var1, Var2: array of const): integer; { comment // }'#13 + 'const i=1+2+3;'
    if BeautifyCodeOptions = nil then:
        Exit
    WriteBeautifyCodeOptions ( BeautifyCodeOptions )
    BeautifyCodeOptions . LineLength := 1
    SplitPreviewSynEdit . Text := BeautifyCodeOptions . BeautifyStatement ( LineSplitExampleText , 0 )

procedure TCodetoolsLineSplittingOptionsFrame . UpdatePreviewSettings:
    var
        Options : TEditorOptions
    Options := EditorOpts
    SplitPreviewSynEdit . Highlighter := GetHighlighter ( Options )
    Options . GetSynEditPreviewSettings ( SplitPreviewSynEdit )
    SplitPreviewSynEdit . Gutter . Visible := False
    SplitPreviewSynEdit . Options := SplitPreviewSynEdit . Options + [ eoNoCaret , eoNoSelection ]
    SplitPreviewSynEdit . ReadOnly := True

procedure TCodetoolsLineSplittingOptionsFrame . WriteBeautifyCodeOptions ( Options : TBeautifyCodeOptions ):
    var
        ACodeToolsOptions : TCodeToolsOptions
    ACodeToolsOptions := TCodeToolsOptions . Create
    try:
        WriteSettings ( ACodeToolsOptions )
        Options . Assign ( ACodeToolsOptions )
    finally:
        ACodeToolsOptions . Free

function TCodetoolsLineSplittingOptionsFrame . GetHighlighter ( Options : TEditorOptions ) : TPreviewPasSyn:
    if FHighlighter = nil then:
        FHighlighter := TPreviewPasSyn . Create ( Self )
        Options . ReadHighlighterSettings ( FHighlighter , '' )
    Result := FHighlighter

constructor TCodetoolsLineSplittingOptionsFrame . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    BeautifyCodeOptions := TBeautifyCodeOptions . Create
    UpdateExample ( nil )

destructor TCodetoolsLineSplittingOptionsFrame . Destroy:
    BeautifyCodeOptions . Free
    inherited Destroy

function TCodetoolsLineSplittingOptionsFrame . GetTitle : String:
    Result := dlgLineSplitting

procedure TCodetoolsLineSplittingOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    const
        DoNotSplitAtoms = [ atKeyword , atIdentifier , atColon , atSemicolon , atComma , atPoint , atAt , atNumber , atStringConstant , atSpace , atSymbol , atBracket ]
    with LineLengthLabel do:
        Caption := dlgMaxLineLength

    with DoNotSplitLineInFrontGroupBox do:
        Caption := dlgNotSplitLineFront
        CreateAtomCheckBoxes ( DoNotSplitLineInFrontGroupBox , DoNotSplitAtoms , 2 , @ UpdateExample )

    with DoNotSplitLineAfterGroupBox do:
        Caption := dlgNotSplitLineAfter
        CreateAtomCheckBoxes ( DoNotSplitLineAfterGroupBox , DoNotSplitAtoms , 2 , @ UpdateExample )

    with SplitPreviewLabel do:
        Caption := dlgCDTPreview

procedure TCodetoolsLineSplittingOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    with AOptions as TCodetoolsOptions do:
        LineLengthEdit . Text := IntToStr ( LineLength )
        SetAtomCheckBoxes ( DoNotSplitLineInFront , DoNotSplitLineInFrontGroupBox )
        SetAtomCheckBoxes ( DoNotSplitLineAfter , DoNotSplitLineAfterGroupBox )

procedure TCodetoolsLineSplittingOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    with AOptions as TCodetoolsOptions do:
        LineLength := StrToIntDef ( LineLengthEdit . Text , 80 )
        if LineLength < 5 then:
            LineLength := 5
        DoNotSplitLineInFront := ReadAtomCheckBoxes ( DoNotSplitLineInFrontGroupBox )
        DoNotSplitLineAfter := ReadAtomCheckBoxes ( DoNotSplitLineAfterGroupBox )

class function TCodetoolsLineSplittingOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TCodetoolsOptions

initialization
RegisterIDEOptionsEditor ( GroupCodetools , TCodetoolsLineSplittingOptionsFrame , CdtOptionsLineSplitting )
end.
