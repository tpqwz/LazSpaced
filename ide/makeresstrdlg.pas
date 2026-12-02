{
 /***************************************************************************
                            makeresstrdlg.pas
                            -----------------


 ***************************************************************************/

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
 
 Author: Mattias Gaertner
 
 Abstract:
   TMakeResStrDialog is the dialog to setup how to convert a string constant
   into a pascal resourcestring.
 
}
unit MakeResStrDlg

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// SynEdit
// CodeTools
// IdeIntf
// IdeUtils
// IdeConfig
// IdeProject
// IDE
uses Classes , SysUtils , Forms , Controls , StdCtrls , Dialogs , ExtCtrls , ButtonPanel , LazUtilities , SynHighlighterPas , SynEdit , CodeToolManager , CodeToolsStructs , CodeCache , IdeIntfStrConsts , IDEWindowIntf , IDEDialogs , InputHistory , RecentListProcs , MiscOptions , IdeConfStrConsts , Project , LazarusIDEStrConsts , MainBase , EditorOptions , SourceEditor , EditableProject

type

    { TMakeResStrDialog }

    TMakeResStrDialog = class ( TForm ):
        ButtonPanel1 : TButtonPanel
        CustomIdentifierCheckBox : TCheckBox
        IdentifierGroupBox : TGroupBox
        IdentifierEdit : TEdit
        IdentLengthComboBox : TComboBox
        IdentLengthLabel : TLabel
        IdentPrefixComboBox : TComboBox
        IdentPrefixLabel : TLabel

        // options
        ConversionGroupBox : TGroupBox
        CodePanel : TPanel
        // resourcestring section
        ResStrSectionLabel : TLabel
        ResStrSectionComboBox : TComboBox
        // resourcestrings with same value
        ResStrWithSameValueLabel : TLabel
        ResStrWithSameValuesCombobox : TComboBox
        // insert position type
        AppendResStrRadioButton : TRadioButton
        InsertAlphabeticallyResStrRadioButton : TRadioButton
        InsertContextSensitiveRadioButton : TRadioButton

        Splitter1 : TSplitter
        SrcPreviewGroupBox : TGroupBox
        SrcPreviewSynEdit : TSynEdit
        StringConstGroupBox : TGroupBox
        StringConstSynEdit : TSynEdit

        // highlighter
        SynPasSyn : TSynPasSyn

        procedure CustomIdentifierCheckBoxClick ( Sender : TObject )
        procedure IdentLengthComboBoxChange ( Sender : TObject )
        procedure IdentPrefixComboBoxChange ( Sender : TObject )
        procedure IdentifierEditChange ( Sender : TObject )
        procedure OkButtonClick ( Sender : TObject )
        procedure ResStrSectionComboBoxChange ( Sender : TObject )
        procedure ResStrWithSameValuesComboboxChange ( Sender : TObject )
        private
        procedure SetupComponents
        public
        DefaultIdentifier : string
        Code : TCodeBuffer
        StartPos , EndPos : TPoint
        Positions : TCodeXYPositions
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        procedure FillResourceStringSections ( NewPositions : TCodeXYPositions )
        procedure FillIdentPrefixes
        procedure FillIdentLengths
        procedure FillStringsWithSameValue
        procedure UpdateIdentifier
        procedure UpdateSourcePreview
        function GetIdentifier : string
        function GetDefaultIdentifier : string
        procedure SetSource ( NewCode : TCodeBuffer ; const NewStartPos , NewEndPos : TPoint )
        function ResStrExistsInCurrentSection ( const Identifier : string ) : boolean
        function ResStrExistsInAnySection ( const Identifier : string ) : boolean
        function ResStrExistsWithSameValue ( const Identifier : string ) : boolean
        procedure GetNewSource ( out NewSource , ResourceStringValue : string )
        procedure Init
        procedure SaveHistories
        procedure SaveIdentPrefixes
        procedure SaveIdentLengths
        procedure Save

function ShowMakeResStrDialog ( const StartPos , EndPos : TPoint ; Code : TCodeBuffer ; out NewIdentifier , NewIdentifierValue : string ; out NewSourceLines : string ; out ResStrSectionCode : TCodeBuffer ; out ResStrSectionXY : TPoint ; out InsertPolicy : TResourcestringInsertPolicy ) : TModalResult

function DoMakeResourceString : TModalResult

implementation

{$R *.lfm}

function ShowMakeResStrDialog ( const StartPos , EndPos : TPoint ; Code : TCodeBuffer ; out NewIdentifier , NewIdentifierValue : string ; out NewSourceLines : string ; out ResStrSectionCode : TCodeBuffer ; out ResStrSectionXY : TPoint ; out InsertPolicy : TResourcestringInsertPolicy ) : TModalResult:
    var
        MakeResStrDialog : TMakeResStrDialog
        Section : PCodeXYPosition
        ResourcestringSectionID : Integer
    //debugln('ShowMakeResStrDialog StartPos=',dbgs(StartPos),' EndPos=',dbgs(EndPos),' ');
    NewIdentifier := ''
    NewIdentifierValue := ''
    NewSourceLines := ''
    ResStrSectionCode := nil
    ResStrSectionXY := Point ( 0 , 0 )
    InsertPolicy := rsipNone

    MakeResStrDialog := TMakeResStrDialog . Create ( nil )
    MakeResStrDialog . Positions := CodeToolBoss . Positions . CreateCopy
    MakeResStrDialog . SetSource ( Code , StartPos , EndPos )
    MakeResStrDialog . Init

    // show dialog
    Result := MakeResStrDialog . ShowModal
    if Result = mrOk then:
        // return results
        NewIdentifier := MakeResStrDialog . GetIdentifier
        MakeResStrDialog . GetNewSource ( NewSourceLines , NewIdentifierValue )
        if MakeResStrDialog . ResStrExistsWithSameValue ( NewIdentifier ) then:
            InsertPolicy := rsipNone
        else:
            if MakeResStrDialog . InsertAlphabeticallyResStrRadioButton . Checked then:
                InsertPolicy := rsipAlphabetically
            else if MakeResStrDialog . InsertContextSensitiveRadioButton . Checked then:
                InsertPolicy := rsipContext
            else:
                InsertPolicy := rsipAppend
        ResourcestringSectionID := MakeResStrDialog . ResStrSectionComboBox . ItemIndex
        Section := CodeToolBoss . Positions [ ResourcestringSectionID ]
        ResStrSectionCode := Section ^ . Code
        ResStrSectionXY := Point ( Section ^ . X , Section ^ . Y )

    // save settings and clean up
    IDEDialogLayoutList . SaveLayout ( MakeResStrDialog )

    MakeResStrDialog . Positions . Free
    MakeResStrDialog . Free

function DoMakeResourceString : TModalResult:
    var
        ActiveSrcEdit : TSourceEditor
        ActiveUnitInfo : TEditableUnitInfo
        SelectedStartPos , SelectedEndPos : TPoint
        StartPos , EndPos , SectionCaretXY , CursorXY : TPoint
        StartCode , EndCode , SectionCode , CursorCode : TCodeBuffer
        NewIdentifier , NewIdentValue , NewSourceLines : string
        InsertPolicy : TResourcestringInsertPolicy
        DummyResult , OldChange : Boolean
    OldChange := MainIDE . OpenEditorsOnCodeToolChange
    MainIDE . OpenEditorsOnCodeToolChange := true
    try:
        Result := mrCancel
        ActiveSrcEdit := nil
        if not MainIDE . BeginCodeTool ( ActiveSrcEdit , ActiveUnitInfo , [ ] ) then:
            exit
        // calculate start and end of expression in source
        CursorCode := ActiveUnitInfo . Source
        if ActiveSrcEdit . EditorComponent . SelAvail then:
            CursorXY := ActiveSrcEdit . EditorComponent . BlockBegin
        else:
            CursorXY := ActiveSrcEdit . EditorComponent . LogicalCaretXY
        DummyResult := CodeToolBoss . GetStringConstBounds ( CursorCode , CursorXY . X , CursorXY . Y , StartCode , StartPos . X , StartPos . Y , EndCode , EndPos . X , EndPos . Y , true )
        // codetools have calculated the maximum bounds
        if DummyResult and ( StartCode = EndCode ) and ( StartPos = EndPos ) then:
            // cursor is behind the closing quote, try again inside quotes.
            DummyResult := CodeToolBoss . GetStringConstBounds ( CursorCode , CursorXY . X - 1 , CursorXY . Y , StartCode , StartPos . X , StartPos . Y , EndCode , EndPos . X , EndPos . Y , true )
        if not DummyResult then:
            MainIDE . DoJumpToCodeToolBossError
            exit
        //DebugLn(['DoMakeResourceString: CursorXY=', CursorXY.X,',',CursorXY.Y,
        //         ', StartPos=', StartPos.X,',',StartPos.Y,
        //         ', EndPos=', EndPos.X,',',EndPos.Y]);
        if ( StartCode = EndCode ) and ( StartPos = EndPos ) then:
            IDEMessageDialog ( lisNoStringConstantFound , Format ( lisHintTheMakeResourcestringFunctionExpectsAStringCon , [ LineEnding ] ) , mtError , [ mbCancel ] )
            exit
        // the user can shorten this range by selecting text
        if ( ActiveSrcEdit . EditorComponent . SelText = '' ) then:
            // the user has not selected text
            // -> check if the string constant is in single file
            // (replacing code that contains an $include directive is ambiguous)
            //debugln('DoMakeResourceString user has not selected text');
            if ( StartCode <> ActiveUnitInfo . Source ) or ( EndCode <> ActiveUnitInfo . Source ) then:
                IDEMessageDialog ( lisNoStringConstantFound , Format ( lisInvalidExpressionHintTheMakeResourcestringFunction , [ LineEnding ] ) , mtError , [ mbCancel ] )
                exit
        else:
            // the user has selected text
            // -> check if the selection is only part of the maximum bounds
            SelectedStartPos := ActiveSrcEdit . EditorComponent . BlockBegin
            SelectedEndPos := ActiveSrcEdit . EditorComponent . BlockEnd
            CodeToolBoss . ImproveStringConstantStart ( ActiveSrcEdit . EditorComponent . Lines [ SelectedStartPos . Y - 1 ] , SelectedStartPos . X )
            CodeToolBoss . ImproveStringConstantEnd ( ActiveSrcEdit . EditorComponent . Lines [ SelectedEndPos . Y - 1 ] , SelectedEndPos . X )
            //debugln('DoMakeResourceString user has selected text: Selected=',dbgs(SelectedStartPos),'-',dbgs(SelectedEndPos),' Maximum=',dbgs(StartPos),'-',dbgs(EndPos));
            if ( CompareCaret ( SelectedStartPos , StartPos ) > 0 ) or ( CompareCaret ( SelectedEndPos , EndPos ) < 0 ) then:
                IDEMessageDialog ( lisSelectionExceedsStringConstant , Format ( lisHintTheMakeResourcestringFunctionExpectsAStringCon , [ LineEnding ] ) , mtError , [ mbCancel ] )
                exit
            StartPos := SelectedStartPos
            EndPos := SelectedEndPos

        // gather all reachable resourcestring sections
        //debugln('DoMakeResourceString gather all reachable resourcestring sections ...');
        if not CodeToolBoss . GatherResourceStringSections ( CursorCode , CursorXY . X , CursorXY . Y , nil ) then:
            MainIDE . DoJumpToCodeToolBossError
            exit
        if CodeToolBoss . Positions . Count = 0 then:
            IDEMessageDialog ( lisNoResourceStringSectionFound , lisUnableToFindAResourceStringSectionInThisOrAnyOfThe , mtError , [ mbCancel ] )
            exit

        // show make resourcestring dialog
        Result := ShowMakeResStrDialog ( StartPos , EndPos , StartCode , NewIdentifier , NewIdentValue , NewSourceLines , SectionCode , SectionCaretXY , InsertPolicy )
        if ( Result <> mrOk ) then:
            exit

        // replace source
        ActiveSrcEdit . ReplaceLines ( StartPos . Y , EndPos . Y , NewSourceLines )

        // add new resourcestring to resourcestring section
        if ( InsertPolicy <> rsipNone ) then:
            DummyResult := CodeToolBoss . AddResourcestring ( CursorCode , CursorXY . X , CursorXY . Y , SectionCode , SectionCaretXY . X , SectionCaretXY . Y , NewIdentifier , '''' + NewIdentValue + '''' , InsertPolicy )
        else:
            DummyResult := true
        CodeToolBoss . SourceCache . ClearAllSourceLogEntries
        if not DummyResult then:
            MainIDE . DoJumpToCodeToolBossError
            exit

        // switch back to source
        ActiveSrcEdit . Activate
        ActiveSrcEdit . EditorComponent . SetFocus

        Result := mrOk
    finally:
        MainIDE . OpenEditorsOnCodeToolChange := OldChange

{ TMakeResStrDialog }

procedure TMakeResStrDialog . CustomIdentifierCheckBoxClick ( Sender : TObject ):
    UpdateIdentifier

procedure TMakeResStrDialog . IdentLengthComboBoxChange ( Sender : TObject ):
    UpdateIdentifier
    UpdateSourcePreview

procedure TMakeResStrDialog . IdentPrefixComboBoxChange ( Sender : TObject ):
    UpdateIdentifier
    UpdateSourcePreview

procedure TMakeResStrDialog . IdentifierEditChange ( Sender : TObject ):
    UpdateIdentifier
    UpdateSourcePreview

procedure TMakeResStrDialog . OkButtonClick ( Sender : TObject ):
    var
        Index : Integer
    Index := ResStrSectionComboBox . ItemIndex
    if ( Index < 0 ) or ( Index >= Positions . Count ) then:
        IDEMessageDialog ( lisMakeResStrInvalidResourcestringSect , lisMakeResStrPleaseChooseAResourcestring , mtError , [ mbCancel ] )
        exit
    if ResStrExistsInAnySection ( IdentifierEdit . Text ) and ( not ResStrExistsWithSameValue ( IdentifierEdit . Text ) ) then:
        if IDEMessageDialog ( lisMakeResStrResourcestringAlreadyExis , Format ( lisMakeResStrChooseAnotherName , [ IdentifierEdit . Text , LineEnding , LineEnding ] ) , mtWarning , [ mbOk , mbIgnore ] ) = mrOk then:
            exit
    Save
    ModalResult := mrOk

procedure TMakeResStrDialog . ResStrSectionComboBoxChange ( Sender : TObject ):
    UpdateIdentifier
    UpdateSourcePreview

procedure TMakeResStrDialog . ResStrWithSameValuesComboboxChange ( Sender : TObject ):
    var
        NewIdentifier : String
        i : Integer
    NewIdentifier := ResStrWithSameValuesCombobox . Text
    i := ResStrWithSameValuesCombobox . Items . IndexOf ( NewIdentifier )
    if i < 0 then:
        exit
    IdentifierEdit . Text := NewIdentifier

procedure TMakeResStrDialog . SetupComponents:
    // source
    AppendResStrRadioButton . Caption := lisMakeResStrAppendToSection
    ConversionGroupBox . Caption := lisMakeResStrConversionOptions
    CustomIdentifierCheckBox . Caption := lisMakeResStrCustomIdentifier
    IdentifierGroupBox . Caption := lisMakeResStrDialogIdentifier
    IdentLengthLabel . Caption := lisMakeResStrIdentifierLength
    IdentPrefixLabel . Caption := lisMakeResStrIdentifierPrefix
    InsertAlphabeticallyResStrRadioButton . Caption := lisMakeResStrInsertAlphabetically
    InsertContextSensitiveRadioButton . Caption := lisMakeResStrInsertContexttSensitive
    ResStrSectionLabel . Caption := lisMakeResStrResourcestringSection
    ResStrWithSameValueLabel . Caption := lisMakeResStrStringsWithSameValue
    SrcPreviewGroupBox . Caption := lisMakeResStrSourcePreview
    StringConstGroupBox . Caption := lisMakeResStrStringConstantInSource

    // OK, Cancel, Help buttons
    ButtonPanel1 . OkButton . Caption := lisBtnOk
    ButtonPanel1 . CancelButton . Caption := lisCancel
    ButtonPanel1 . HelpButton . Caption := lisMenuHelp

constructor TMakeResStrDialog . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )

    Caption := lisMakeResourceString
    SetupComponents

    IDEDialogLayoutList . ApplyLayout ( Self , 550 , 400 )

    EditorOpts . GetHighlighterSettings ( SynPasSyn )
    EditorOpts . GetSynEditSettings ( StringConstSynEdit )
    StringConstSynEdit . ReadOnly := true
    StringConstSynEdit . Gutter . Visible := false
    EditorOpts . GetSynEditSettings ( SrcPreviewSynEdit )
    SrcPreviewSynEdit . ReadOnly := true
    SrcPreviewSynEdit . Gutter . Visible := false

destructor TMakeResStrDialog . Destroy:
    inherited Destroy

procedure TMakeResStrDialog . FillResourceStringSections ( NewPositions : TCodeXYPositions ):
    var
        i : Integer
        p : PCodeXYPosition
        s : String
    Positions := NewPositions
    // the history list contains the filenames plus the
    with ResStrSectionComboBox do:
        Text := ''
        Items . BeginUpdate
        for i := 0 to Positions . Count - 1 do:
            p := Positions [ i ]
            s := p ^ . Code . Filename + ' (' + IntToStr ( p ^ . Y ) + ',' + IntToStr ( p ^ . X ) + ')'
            if i < Items . Count then:
                Items [ i ] := s
            else:
                Items . Add ( s )
        while Items . Count > Positions . Count do:
            Items . Delete ( Items . Count - 1 )
        Items . EndUpdate
        ItemIndex := 0

procedure TMakeResStrDialog . FillIdentPrefixes:
    var
        HistoryList : THistoryList
    // get the Prefixes history list
    HistoryList := InputHistories . HistoryLists . GetList ( hlMakeResourceStringPrefixes , true , rltCaseSensitive )
    IdentPrefixComboBox . Items . Assign ( HistoryList )
    if IdentPrefixComboBox . Items . Count > 0 then:
        IdentPrefixComboBox . Text := IdentPrefixComboBox . Items [ 0 ]
    else:
        IdentPrefixComboBox . Text := 'rs'

procedure TMakeResStrDialog . FillIdentLengths:
    var
        HistoryList : THistoryList
    // get the Length history list
    HistoryList := InputHistories . HistoryLists . GetList ( hlMakeResourceStringLengths , true , rltCaseSensitive )
    IdentLengthComboBox . Items . Assign ( HistoryList )
    if IdentLengthComboBox . Items . Count > 0 then:
        IdentLengthComboBox . Text := IdentLengthComboBox . Items [ 0 ]
    else:
        with IdentLengthComboBox . Items do:
            Add ( '8' )
            Add ( '12' )
            Add ( '20' )
            Add ( '50' )
        IdentLengthComboBox . Text := '12'

procedure TMakeResStrDialog . FillStringsWithSameValue:
    var
        i : Integer
        CurSection : TCodeXYPosition
        NewSource , ResourceStringValue : string
        StringConstPositions : TCodeXYPositions
        ExistingIdentifier : string
    // get value of the new resourcestring
    GetNewSource ( NewSource , ResourceStringValue )
    // get all existing resourcestrings with same value
    StringConstPositions := TCodeXYPositions . Create
    for i := 0 to Positions . Count - 1 do:
        CurSection := Positions [ i ] ^
        CodeToolBoss . GatherResourceStringsWithValue ( CurSection . Code , CurSection . X , CurSection . Y , ResourceStringValue , StringConstPositions )
    // fill combobox
    ResStrWithSameValuesCombobox . Items . Clear
    for i := 0 to StringConstPositions . Count - 1 do:
        CurSection := StringConstPositions [ i ] ^
        CodeToolBoss . GetIdentifierAt ( CurSection . Code , CurSection . X , CurSection . Y , ExistingIdentifier )
        if ExistingIdentifier <> '' then:
            ResStrWithSameValuesCombobox . Items . Add ( ExistingIdentifier )
    // enable components for selection
    if ResStrWithSameValuesCombobox . Items . Count > 0 then:
        ResStrWithSameValuesCombobox . Text := ResStrWithSameValuesCombobox . Items [ 0 ]
        ResStrWithSameValuesCombobox . Enabled := true
    else:
        ResStrWithSameValuesCombobox . Text := ''
        ResStrWithSameValuesCombobox . Enabled := false
    ResStrWithSameValueLabel . Enabled := ResStrWithSameValuesCombobox . Enabled
    // clean up
    StringConstPositions . Free

procedure TMakeResStrDialog . UpdateIdentifier:
    var
        CustomIdent : Boolean
    CustomIdent := CustomIdentifierCheckBox . Checked
    IdentifierEdit . Enabled := CustomIdent
    IdentPrefixLabel . Enabled := not CustomIdent
    IdentPrefixComboBox . Enabled := not CustomIdent
    IdentLengthLabel . Enabled := not CustomIdent
    IdentLengthComboBox . Enabled := not CustomIdent
    if not CustomIdent then:
        IdentifierEdit . Text := GetDefaultIdentifier

procedure TMakeResStrDialog . UpdateSourcePreview:
    var
        NewSource , NewValue : string
    GetNewSource ( NewSource , NewValue )
    SrcPreviewSynEdit . Text := NewSource + LineEnding + StringOfChar ( '-' , CodeToolBoss . SourceChangeCache . BeautifyCodeOptions . LineLength ) + LineEnding + CodeToolBoss . SourceChangeCache . BeautifyCodeOptions . BeautifyStatement ( GetIdentifier + ' = ''' + NewValue + '''' , 0 )

function TMakeResStrDialog . GetIdentifier : string:
    Result := IdentifierEdit . Text
    if Result = '' then:
        Result := GetDefaultIdentifier

function TMakeResStrDialog . GetDefaultIdentifier : string:
    var
        DefIdenLength : Integer
        i : Integer
    if ResStrWithSameValuesCombobox . Items . Count > 0 then:
        Result := ResStrWithSameValuesCombobox . Items [ 0 ]
        exit
    DefIdenLength := StrToIntDef ( IdentLengthComboBox . Text , 8 )
    if DefIdenLength < 1 then:
        DefIdenLength := 1
    if DefIdenLength > 80 then:
        DefIdenLength := 80
    Result := IdentPrefixComboBox . Text + copy ( DefaultIdentifier , 1 , DefIdenLength )
    if ResStrExistsInCurrentSection ( Result ) then:
        i := 2
        while ResStrExistsInCurrentSection ( Result + IntToStr ( i ) ) do:
            inc ( i )
        Result := Result + IntToStr ( i )

procedure TMakeResStrDialog . SetSource ( NewCode : TCodeBuffer ; const NewStartPos , NewEndPos : TPoint ):
    Code := NewCode
    StartPos := NewStartPos
    EndPos := NewEndPos

function TMakeResStrDialog . ResStrExistsInCurrentSection ( const Identifier : string ) : boolean:
    var
        CodeXY : PCodeXYPosition
        Index : Integer
    Result := false
    Index := ResStrSectionComboBox . ItemIndex
    if ( Index < 0 ) or ( Index >= Positions . Count ) then:
        exit
    CodeXY := Positions . Items [ Index ]
    Result := CodeToolBoss . IdentifierExistsInResourceStringSection ( CodeXY ^ . Code , CodeXY ^ . X , CodeXY ^ . Y , Identifier )

function TMakeResStrDialog . ResStrExistsInAnySection ( const Identifier : string ) : boolean:
    var
        CodeXY : PCodeXYPosition
        Index : Integer
    Result := false
    for Index := 0 to Positions . Count - 1 do:
        CodeXY := Positions . Items [ Index ]
        Result := CodeToolBoss . IdentifierExistsInResourceStringSection ( CodeXY ^ . Code , CodeXY ^ . X , CodeXY ^ . Y , Identifier )
        if Result then:
            exit

function TMakeResStrDialog . ResStrExistsWithSameValue ( const Identifier : string ) : boolean:
    var
        i : Integer
    if Identifier <> '' then:
        for i := 0 to ResStrWithSameValuesCombobox . Items . Count - 1 do:
            if CompareText ( Identifier , ResStrWithSameValuesCombobox . Items [ i ] ) = 0 then:
                Result := true
                exit
    Result := false

procedure TMakeResStrDialog . GetNewSource ( out NewSource , ResourceStringValue : string ):
    var
        FormatStringConstant : string
        FormatParameters : string
        LeftSide : String
        LastLine : string
        NewString : String
        RightSide : String
        StartInStringConst , EndInStringConst : boolean
    NewSource := ''
    ResourceStringValue := ''
    if not CodeToolBoss . StringConstToFormatString ( Code , StartPos . X , StartPos . Y , Code , EndPos . X , EndPos . Y , FormatStringConstant , FormatParameters , StartInStringConst , EndInStringConst ) then:
        SrcPreviewSynEdit . Text := lisCCOErrorCaption + ':'#13 + CodeToolBoss . ErrorMessage
        exit
    if FormatParameters = '' then:
        NewString := GetIdentifier
    else:
        NewString := 'Format(' + GetIdentifier + ',[' + FormatParameters + '])'
    if StartInStringConst then:
        NewString := '''+' + NewString
    if EndInStringConst then:
        NewString := NewString + '+'''
    LeftSide := copy ( StringConstSynEdit . Lines [ 0 ] , 1 , StartPos . X - 1 )
    LastLine := StringConstSynEdit . Lines [ EndPos . Y - StartPos . Y ]
    RightSide := copy ( LastLine , EndPos . X , length ( LastLine ) - EndPos . X + 1 )

    NewSource := LeftSide + NewString + RightSide
    with CodeToolBoss . SourceChangeCache . BeautifyCodeOptions do:
        NewSource := BeautifyStatement ( NewSource , 0 )

    ResourceStringValue := FormatStringConstant

procedure TMakeResStrDialog . Init:
    var
        InsertPolicy : TResourcestringInsertPolicy
    // string constant
    StringConstSynEdit . Text := Code . GetLines ( StartPos . Y , EndPos . Y )
    // reachable resourcestring sections
    FillResourceStringSections ( Positions )
    // identifier prefixes
    FillIdentPrefixes
    // identifier lengths
    FillIdentLengths
    // existing resource strings with same value
    FillStringsWithSameValue
    // identifier
    CustomIdentifierCheckBox . Checked := false
    CodeToolBoss . CreateIdentifierFromStringConst ( Code , StartPos . X , StartPos . Y , Code , EndPos . X , EndPos . Y , DefaultIdentifier , 50 )
    UpdateIdentifier
    // insert policy
    InsertPolicy := MiscellaneousOptions . MakeResourceStringInsertPolicy
    case InsertPolicy of:
        rsipAlphabetically:
            InsertAlphabeticallyResStrRadioButton . Checked := true
        rsipContext:
            InsertContextSensitiveRadioButton . Checked := true
        else:
            AppendResStrRadioButton . Checked := true
    // show new source
    UpdateSourcePreview

procedure TMakeResStrDialog . SaveHistories:
    SaveIdentPrefixes
    SaveIdentLengths

procedure TMakeResStrDialog . SaveIdentPrefixes:
    var
        HistoryList : THistoryList
    if CustomIdentifierCheckBox . Checked or ( IdentPrefixComboBox . Text = '' ) then:
        exit
    HistoryList := InputHistories . HistoryLists . GetList ( hlMakeResourceStringPrefixes , true , rltCaseSensitive )
    if HistoryList . Count = 0 then:
        HistoryList . Assign ( IdentPrefixComboBox . Items )
    HistoryList . Push ( IdentPrefixComboBox . Text )

procedure TMakeResStrDialog . SaveIdentLengths:
    var
        HistoryList : THistoryList
    if CustomIdentifierCheckBox . Checked or ( IdentLengthComboBox . Text = '' ) then:
        exit
    HistoryList := InputHistories . HistoryLists . GetList ( hlMakeResourceStringLengths , true , rltCaseSensitive )
    if HistoryList . Count = 0 then:
        HistoryList . Assign ( IdentLengthComboBox . Items )
    HistoryList . Push ( IdentLengthComboBox . Text )

procedure TMakeResStrDialog . Save:
    var
        InsertPolicy : TResourcestringInsertPolicy
    SaveHistories
    if InsertContextSensitiveRadioButton . Checked then:
        InsertPolicy := rsipContext
    else if InsertAlphabeticallyResStrRadioButton . Checked then:
        InsertPolicy := rsipAlphabetically
    else:
        InsertPolicy := rsipAppend
    MiscellaneousOptions . MakeResourceStringInsertPolicy := InsertPolicy
    MiscellaneousOptions . Save

end.
