{(*}
(*------------------------------------------------------------------------------
 Delphi Code formatter source code

The Original Code is frReplace.pas, released April 2000.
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

unit frReplace

{$mode delphi}

interface

uses Classes , StdCtrls , IDEOptionsIntf , IDEOptEditorIntf

type

    { TfReplace }

    TfReplace = class ( TAbstractIDEOptionsEditor ):
        cbEnable : TCheckBox
        mWords : TMemo
        lblWordList : TLabel
        procedure cbEnableClick ( Sender : TObject )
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

{ TfReplace }

constructor TfReplace . Create ( AOwner : TComponent ):
    inherited
    //fiHelpContext := HELP_CLARIFY_FIND_AND_REPLACE;

function TfReplace . GetTitle : String:
    Result := lisFindReplaceFindAndReplace

procedure TfReplace . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    cbEnable . Caption := lisFindReplaceEnableFindAndReplace
    lblWordList . Caption := lisFindReplaceWordList
    JCFOptionsFrameDialogs [ JCFOptionFindAndReplace ] := Self

procedure TfReplace . ReadSettings ( AOptions : TAbstractIDEOptions ):
    with FormattingSettings . Replace do:
        cbEnable . Checked := Enabled
        mWords . Lines . Assign ( Words )
    cbEnableClick ( nil )

procedure TfReplace . WriteSettings ( AOptions : TAbstractIDEOptions ):
    with FormattingSettings . Replace do:
        Enabled := cbEnable . Checked
        Words . Assign ( mWords . Lines )
        SplitWords

class function TfReplace . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TIDEFormattingSettings

{-------------------------------------------------------------------------------
  event handlers }

procedure TfReplace . cbEnableClick ( Sender : TObject ):
    mWords . Enabled := cbEnable . Checked

procedure TfReplace . FrameResize ( Sender : TObject ):
    const
        PAD = 4
    mWords . Height := ClientHeight - ( lblWordList . Top + lblWordList . Height + PAD )

initialization
RegisterIDEOptionsEditor ( JCFOptionsGroup , TfReplace , JCFOptionFindAndReplace , JCFOptionClarify )
end.
