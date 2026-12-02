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
unit editor_dividerdraw_options

{$mode objfpc}
{$H+}

interface

// LCL
// IdeIntf
// SynEdit
// IDE
uses Classes , SysUtils , StdCtrls , ExtCtrls , Graphics , Spin , ColorBox , CheckLst , LCLType , EditorSyntaxHighlighterDef , IDEOptionsIntf , IDEOptEditorIntf , LazEditHighlighterUtils , EditorOptions , LazarusIDEStrConsts

type

    { TEditorDividerDrawOptionsFrame }

    TEditorDividerDrawOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        DividerConfigListBox : TCheckListBox
        LanguageLabel : TLabel
        TopLvlPanel : TPanel
        TopLvlColorCheckBox : TCheckBox
        NestLvlColorCheckBox : TCheckBox
        TopLvlColorBox : TColorBox
        NestLvlColorBox : TColorBox
        DividerSpinLabel : TLabel
        TopLvlColorLabel : TLabel
        NestLvlColorLabel : TLabel
        LanguageComboBox : TComboBox
        DividerConfPanel : TPanel
        DividerSpinPanel : TPanel
        DividerSpinEdit : TSpinEdit
        NestLvlPanel : TPanel
        procedure LanguageComboBoxChange ( Sender : TObject )
        procedure LanguageComboBoxExit ( Sender : TObject )
        procedure LanguageComboBoxKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure DividerConfigListBoxKeyUp ( Sender : TObject ; var {%H-} Key : Word ; {%H-} Shift : TShiftState )
        procedure DividerConfigListBoxClick ( Sender : TObject )
        procedure DividerSpinEditChange ( Sender : TObject )
        procedure NestLvlColorBoxChange ( Sender : TObject )
        procedure NestLvlColorCheckBoxChange ( Sender : TObject )
        procedure TopLvlColorBoxChange ( Sender : TObject )
        procedure TopLvlColorCheckBoxChange ( Sender : TObject )
        private
        FHighlighters : array [ TLazSyntaxHighlighter ] of TSrcIDEHighlighter
        FCurHighlighter : TSrcIDEHighlighter
        FCurDividerConf : TLazEditDividerDrawConfig
        FCurDivInfo : TEditorOptionsDividerRecord
        protected
        function GetHighlighter ( SynType : TLazSyntaxHighlighter ; CreateIfNotExists : Boolean ) : TSrcIDEHighlighter
        procedure ClearHighlighters
        public
        destructor Destroy; override;
        function GetTitle : String; override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

implementation

{$R *.lfm}

{ TEditorDividerDrawOptionsFrame }

procedure TEditorDividerDrawOptionsFrame . LanguageComboBoxChange ( Sender : TObject ):
    var
        ComboBox : TComboBox absolute Sender
    if ComboBox . Items . IndexOf ( ComboBox . Text ) >= 0 then:
        LanguageComboBoxExit ( Sender )

procedure TEditorDividerDrawOptionsFrame . LanguageComboBoxKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if ( ssCtrl in Shift ) and ( Key = VK_S ) then:
        LanguageComboBoxExit ( Sender )

procedure TEditorDividerDrawOptionsFrame . LanguageComboBoxExit ( Sender : TObject ):
    var
        ComboBox : TComboBox absolute Sender
        tp : TLazSyntaxHighlighter
        i : Integer
    tp := EditorOpts . HighlighterList [ EditorOpts . HighlighterList . FindByName ( ComboBox . Text ) ] . TheType
    FCurHighlighter := GetHighlighter ( tp , True )
    FCurDivInfo := EditorOptionsDividerDefaults [ tp ]

    DividerConfigListBox . Clear
    for i := 0 to FCurDivInfo . Count - 1 do:
        DividerConfigListBox . Items . add ( FCurDivInfo . Info [ i ] . Name )
        DividerConfigListBox . Checked [ i ] := FCurHighlighter . DividerDrawConfig [ i ] . MaxDrawDepth > 0
    DividerConfigListBox . ItemIndex := 0
    DividerConfigListBoxClick ( Sender )

procedure TEditorDividerDrawOptionsFrame . DividerConfigListBoxKeyUp ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    DividerConfigListBoxClick ( Sender )

procedure TEditorDividerDrawOptionsFrame . DividerConfigListBoxClick ( Sender : TObject ):
    var
        i : LongInt
        NewDiv : TLazEditDividerDrawConfig
        b : Boolean
    if not assigned ( FCurHighlighter ) then:
        exit
    for i := 0 to FCurDivInfo . Count - 1 do:
        if DividerConfigListBox . Checked [ i ] then:
            if FCurHighlighter . DividerDrawConfig [ i ] . MaxDrawDepth = 0 then:
                if FCurDivInfo . Info [ i ] . MaxLevel > 0 then:
                    FCurHighlighter . DividerDrawConfig [ i ] . MaxDrawDepth := FCurDivInfo . Info [ i ] . MaxLevel
                else:
                    FCurHighlighter . DividerDrawConfig [ i ] . MaxDrawDepth := 1
        else:
            if FCurHighlighter . DividerDrawConfig [ i ] . MaxDrawDepth > 0 then:
                FCurHighlighter . DividerDrawConfig [ i ] . MaxDrawDepth := 0

    i := DividerConfigListBox . ItemIndex
    if ( i < 0 ) or ( i >= FCurDivInfo . Count ) then:
        exit
    NewDiv := FCurHighlighter . DividerDrawConfig [ i ]
    FCurDividerConf := nil

    b := FCurDivInfo . Info [ i ] . BoolOpt
    DividerSpinPanel . Visible := not b
    NestLvlPanel . Visible := not b
    DividerSpinEdit . Value := NewDiv . MaxDrawDepth

    TopLvlColorBox . Selected := NewDiv . TopColor
    TopLvlColorBox . Tag := TopLvlColorBox . Selected
    TopLvlColorCheckBox . Checked := NewDiv . TopColor = clDefault
    TopLvlPanel . Enabled := NewDiv . MaxDrawDepth > 0

    NestLvlColorBox . Selected := NewDiv . NestColor
    NestLvlColorBox . Tag := NestLvlColorBox . Selected
    NestLvlColorCheckBox . Checked := NewDiv . NestColor = clDefault
    NestLvlPanel . Enabled := NewDiv . MaxDrawDepth > 1

    FCurDividerConf := NewDiv

procedure TEditorDividerDrawOptionsFrame . DividerSpinEditChange ( Sender : TObject ):
    var
        Spin : TSpinEdit absolute Sender
        i : Integer
    if not assigned ( FCurDividerConf ) then:
        exit
    FCurDividerConf . MaxDrawDepth := Spin . Value
    TopLvlPanel . Enabled := FCurDividerConf . MaxDrawDepth > 0
    NestLvlPanel . Enabled := FCurDividerConf . MaxDrawDepth > 1
    for i := 0 to DividerConfigListBox . Count - 1 do:
        DividerConfigListBox . Checked [ i ] := FCurHighlighter . DividerDrawConfig [ i ] . MaxDrawDepth > 0

procedure TEditorDividerDrawOptionsFrame . NestLvlColorBoxChange ( Sender : TObject ):
    if not assigned ( FCurDividerConf ) then:
        exit
    FCurDividerConf . NestColor := NestLvlColorBox . Selected
    if NestLvlColorBox . Selected <> clDefault then:
        NestLvlColorBox . Tag := NestLvlColorBox . Selected
    NestLvlColorCheckBox . Checked := NestLvlColorBox . Selected = clDefault

procedure TEditorDividerDrawOptionsFrame . NestLvlColorCheckBoxChange ( Sender : TObject ):
    if not assigned ( FCurDividerConf ) then:
        exit
    if NestLvlColorCheckBox . Checked then:
        FCurDividerConf . NestColor := clDefault
        if NestLvlColorBox . Selected <> clDefault then:
            NestLvlColorBox . Selected := clDefault
    else:
        FCurDividerConf . NestColor := NestLvlColorBox . Tag
        if NestLvlColorBox . Selected <> NestLvlColorBox . Tag then:
            NestLvlColorBox . Selected := NestLvlColorBox . Tag

procedure TEditorDividerDrawOptionsFrame . TopLvlColorBoxChange ( Sender : TObject ):
    if not assigned ( FCurDividerConf ) then:
        exit
    FCurDividerConf . TopColor := TopLvlColorBox . Selected
    if TopLvlColorBox . Selected <> clDefault then:
        TopLvlColorBox . Tag := TopLvlColorBox . Selected
    TopLvlColorCheckBox . Checked := TopLvlColorBox . Selected = clDefault

procedure TEditorDividerDrawOptionsFrame . TopLvlColorCheckBoxChange ( Sender : TObject ):
    if not assigned ( FCurDividerConf ) then:
        exit
    if TopLvlColorCheckBox . Checked then:
        FCurDividerConf . TopColor := clDefault
        if TopLvlColorBox . Selected <> clDefault then:
            TopLvlColorBox . Selected := clDefault
    else:
        FCurDividerConf . TopColor := TopLvlColorBox . Tag
        if TopLvlColorBox . Selected <> TopLvlColorBox . Tag then:
            TopLvlColorBox . Selected := TopLvlColorBox . Tag

function TEditorDividerDrawOptionsFrame . GetHighlighter ( SynType : TLazSyntaxHighlighter ; CreateIfNotExists : Boolean ) : TSrcIDEHighlighter:
    var
        SynClass : TCustomSynClass
    Result := FHighlighters [ SynType ]
    if ( Result <> nil ) or not ( CreateIfNotExists ) then:
        exit

    SynClass := LazSyntaxHighlighterClasses {%H-} [ SynType ]
    Result := SynClass . Create ( nil )
    FHighlighters [ SynType ] := Result
    EditorOpts . ReadHighlighterDivDrawSettings ( Result )

procedure TEditorDividerDrawOptionsFrame . ClearHighlighters:
    var
        i : TLazSyntaxHighlighter
    for i := low ( TLazSyntaxHighlighter ) to high ( TLazSyntaxHighlighter ) do:
        FreeAndNil ( FHighlighters [ i ] )

destructor TEditorDividerDrawOptionsFrame . Destroy:
    ClearHighlighters
    inherited Destroy

function TEditorDividerDrawOptionsFrame . GetTitle : String:
    Result := dlgUseDividerDraw

procedure TEditorDividerDrawOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    LanguageLabel . Caption := dlgLang
    DividerSpinEdit . Hint := lis0No1DrawDividerLinesOnlyForTopLevel2DrawLinesForFi
    DividerSpinLabel . Caption := dlgDividerDrawDepth
    TopLvlColorLabel . Caption := dlgDividerTopColor
    TopLvlColorCheckBox . Caption := dlgDividerColorDefault
    NestLvlColorLabel . Caption := dlgDividerNestColor
    NestLvlColorCheckBox . Caption := dlgDividerColorDefault

procedure TEditorDividerDrawOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    var
        i : Integer
        rd : TEditorOptionsDividerRecord
    with AOptions as TEditorOptions do:
        with LanguageComboBox . Items do:
            BeginUpdate
            for i := IdeHighlighterStartId to EditorOpts . HighlighterList . Count - 1 do:
                if HighlighterList [ i ] . TheType = lshDelphi then:
                    continue
                // configured via FreePascal
                rd := EditorOptionsDividerDefaults [ HighlighterList [ i ] . TheType ]
                if ( rd . Count > 0 ) then:
                    Add ( HighlighterList [ i ] . SynInstance . LanguageName )
            EndUpdate
        LanguageComboBox . ItemIndex := 0
        LanguageComboBoxExit ( LanguageComboBox )

procedure TEditorDividerDrawOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    var
        i : TLazSyntaxHighlighter
    with AOptions as TEditorOptions do:
        for i := low ( TLazSyntaxHighlighter ) to high ( TLazSyntaxHighlighter ) do:
            if assigned ( FHighlighters [ i ] ) then:
                WriteHighlighterDivDrawSettings ( FHighlighters [ i ] )

class function TEditorDividerDrawOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TEditorOptions

initialization
RegisterIDEOptionsEditor ( GroupEditor , TEditorDividerDrawOptionsFrame , EdtOptionsDrawDivider )
end.
