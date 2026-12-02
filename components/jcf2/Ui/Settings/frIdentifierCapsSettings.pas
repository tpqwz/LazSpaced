{(*}
(*------------------------------------------------------------------------------
 Delphi Code formatter source code 

The Original Code is frIdentifierCapsSettings.pas, released June 2005.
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

unit frIdentifierCapsSettings

{$mode delphi}

interface

uses Classes , StdCtrls , IDEOptionsIntf , IDEOptEditorIntf

type

    { TfIdentifierCapsSettings }

    TfIdentifierCapsSettings = class ( TAbstractIDEOptionsEditor ):
        Label1 : TLabel
        cbEnableAnyWords : TCheckBox
        mWords : TMemo
        procedure cbEnableAnyWordsClick ( Sender : TObject )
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

constructor TfIdentifierCapsSettings . Create ( AOwner : TComponent ):
    inherited
    //fiHelpContext := HELP_CLARIFY_CAPITALISATION;

function TfIdentifierCapsSettings . GetTitle : String:
    Result := lisCapsIdentifiersIdentifiers

procedure TfIdentifierCapsSettings . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    cbEnableAnyWords . Caption := lisCapsAnyWordEnable
    Label1 . Caption := lisCapsIdentifiersSetCapitalisationOnTheseIdentifiers
    JCFOptionsFrameDialogs [ JCFOptionIdentifiers ] := Self

procedure TfIdentifierCapsSettings . ReadSettings ( AOptions : TAbstractIDEOptions ):
    with FormattingSettings . IdentifierCaps do:
        cbEnableAnyWords . Checked := Enabled
        mWords . Lines . Assign ( Words )

procedure TfIdentifierCapsSettings . WriteSettings ( AOptions : TAbstractIDEOptions ):
    with FormattingSettings . IdentifierCaps do:
        Enabled := cbEnableAnyWords . Checked
        Words . Assign ( mWords . Lines )

class function TfIdentifierCapsSettings . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TIDEFormattingSettings

procedure TfIdentifierCapsSettings . cbEnableAnyWordsClick ( Sender : TObject ):
    mWords . Enabled := cbEnableAnyWords . Checked

procedure TfIdentifierCapsSettings . FrameResize ( Sender : TObject ):
    mWords . Height := ClientHeight - ( cbEnableAnyWords . Top + cbEnableAnyWords . Height + GUI_PAD )

initialization
RegisterIDEOptionsEditor ( JCFOptionsGroup , TfIdentifierCapsSettings , JCFOptionIdentifiers , JCFOptionObjectPascal )
end.
