unit frPreProcessor
{(*}
(*------------------------------------------------------------------------------
 Delphi Code formatter source code

The Original Code is frPreProcessor.pas.
The Initial Developer of the Original Code is Anthony Steele.
Portions created by Anthony Steele are Copyright (C) 1999-2008 Anthony Steele.
All Rights Reserved.
Contributor(s): Anthony Steele.

The contents of this file are subject to the Mozilla Public License Version 1.1
(the "License"). you may not use this file except in compliance with the License.
You may obtain a copy of the License at http://www.mozilla.org/NPL/

Software distributed under the License is distributed on an "AS IS" basis,
WITHOUT WARRANTY OF ANY KIND, either express or implied.
See the License for the specific language governing rights and limitations
under the License.

Alternatively, the contents of this file may be used under the terms of
the GNU General Public License Version 2 or later (the "GPL")
See http://www.gnu.org/licenses/gpl.html
------------------------------------------------------------------------------*)
{*)}

{$mode delphi}

interface

{ preprocessor symbols }

uses Classes , StdCtrls , IDEOptionsIntf , IDEOptEditorIntf

type

    { TfPreProcessor }

    TfPreProcessor = class ( TAbstractIDEOptionsEditor ):
        mSymbols : TMemo
        cbEnable : TCheckBox
        lblSymbols : TLabel
        mOptions : TMemo
        lblCompilerOptions : TLabel
        procedure cbEnableChange ( Sender : TObject )
        procedure FrameResize ( Sender : TObject )
        public
        constructor Create ( AOwner : TComponent ); override;
        function GetTitle : String; override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( {%H-} AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( {%H-} AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

implementation

{$R *.lfm}

uses JcfSettings , JcfUIConsts , JcfIdeRegister

constructor TfPreProcessor . Create ( AOwner : TComponent ):
    inherited
    //fiHelpContext := HELP_CLARIFY;

function TfPreProcessor . GetTitle : String:
    Result := lisPrpPreProcessor

procedure TfPreProcessor . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    cbEnable . Caption := lisPrpEnablePreprocessorParsing
    lblSymbols . Caption := lisPrpSymbolsDefinedForConditionalCompilation
    lblCompilerOptions . Caption := lisPrpCompilerOptionsDefinedForConditionalCompilation
    cbEnableChange ( cbEnable )
    JCFOptionsFrameDialogs [ JCFOptionPreProcessor ] := Self

procedure TfPreProcessor . ReadSettings ( AOptions : TAbstractIDEOptions ):
    with FormattingSettings . PreProcessor do:
        cbEnable . Checked := Enabled
        mSymbols . Lines . Assign ( DefinedSymbols )
        mOptions . Lines . Assign ( DefinedOptions )

procedure TfPreProcessor . WriteSettings ( AOptions : TAbstractIDEOptions ):
    with FormattingSettings . PreProcessor do:
        Enabled := cbEnable . Checked
        DefinedSymbols . Assign ( mSymbols . Lines )
        DefinedOptions . Assign ( mOptions . Lines )

class function TfPreProcessor . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TIDEFormattingSettings

procedure TfPreProcessor . FrameResize ( Sender : TObject ):
    mSymbols . Height := ( mSymbols . Height + mOptions . Height ) div 2

procedure TfPreProcessor . cbEnableChange ( Sender : TObject ):
    var
        b : Boolean
    b := ( Sender as TCheckBox ) . Checked
    mSymbols . Enabled := b
    mOptions . Enabled := b

initialization
RegisterIDEOptionsEditor ( JCFOptionsGroup , TfPreProcessor , JCFOptionPreProcessor )
end.
