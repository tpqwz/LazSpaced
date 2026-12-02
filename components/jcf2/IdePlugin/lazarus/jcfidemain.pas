unit JcfIdeMain

{ AFS 7 Jan 2K
  JEDI Code Format IDE plugin main class

  global object that implements the callbacks from the menu items }

{(*}
(*------------------------------------------------------------------------------
 Delphi Code formatter source code 

The Original Code is JcfIdeMain, released May 2003.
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

// BuildIntf
// IdeIntf
// LCL
// local
uses SysUtils , Classes , ProjectIntf , IDEExternToolIntf , LazIDEIntf , SrcEditorIntf , IDEMsgIntf , Menus , Dialogs , Controls , EditorConverter , FileConverter , Converter , ConvertTypes , JcfUIConsts , JcfStringUtils , JcfSettings , fAbout , frFiles , JcfRegistrySettings , fRegistrySettings , SettingsTypes

type

    { TJcfIdeMain }

    TJcfIdeMain = class ( TObject ):
        private
        fcEditorConverter : TEditorConverter
        fcFileConverter : TFileConverter

        procedure MakeEditorConverter

        procedure LogIDEMessage ( const psFile , psMessage : string ; const peMessageType : TStatusMessageType ; const piY , piX : integer )
        procedure FormatFile ( const psFileName : string )

        procedure ClearToolMessages
        procedure ConvertEditor ( const pciEditor : TSourceEditorInterface )
        function CanFormat ( const AMsg : String ) : Boolean
        procedure OnIncludeFile ( Sender : TObject ; AIncludeFileName : string ; var AFileContentOrErrorMessage : string ; var AFileReaded : boolean )
        public
        constructor Create
        destructor Destroy; override;
        procedure FormatIncludeFile ( srcEditor : TSourceEditorInterface )
        procedure DoFormatSelection ( Sender : TObject )
        procedure DoFormatIncludeFile ( Sender : TObject )
        procedure DoFormatCurrentIDEWindow ( Sender : TObject )
        procedure DoFormatProject ( Sender : TObject )
        procedure DoFormatOpen ( Sender : TObject )
        procedure DoRemoveCommentsInCurrentIDEWindow ( Sender : TObject )
        procedure DoRegistrySettings ( Sender : TObject )
        procedure DoFormatSettings ( Sender : TObject )
        procedure DoAbout ( Sender : TObject )

        class procedure ShowIdeMessages

implementation

uses diffmerge , lazfileutils , JcfMiscFunctions

function FileIsAllowedType ( const psFileName : string ) : boolean:
    const
        ALLOWED_FILE_TYPES : array [ 1 .. 6 ] of string = ( '.pas' , '.pp' , '.dpr' , '.lpr' , '.dpk' , '.inc' )
    Result := StrIsOneOf ( LowerCase ( ExtractFileExt ( psFileName ) ) , ALLOWED_FILE_TYPES )

function GetCurrentProject : TLazProject:
    Result := LazarusIDE . ActiveProject

constructor TJcfIdeMain . Create:
    inherited
    { both of these are created on demand }
    fcEditorConverter := nil
    fcFileConverter := nil

destructor TJcfIdeMain . Destroy:
    FreeAndNil ( fcEditorConverter )
    FreeAndNil ( fcFileConverter )
    inherited

function TJcfIdeMain . CanFormat ( const AMsg : String ) : Boolean:
    Result := True
    if FormattingSettings . ConfirmFormat then:
        if MessageDlg ( AMsg , mtConfirmation , [ mbYes , mbNo ] , 0 ) <> mrYes then:
            Result := False

procedure TJcfIdeMain . DoFormatCurrentIDEWindow ( Sender : TObject ):
    var
        lsMsg : string
    if ( SourceEditorManagerIntf = nil ) or ( SourceEditorManagerIntf . ActiveEditor = nil ) then:
        LogIdeMessage ( '' , 'No current window' , mtInputError , - 1 , - 1 )
    else:
        if SourceEditorManagerIntf . ActiveEditor . SelectionAvailable then:
            DoFormatSelection ( Sender )
        else:
            lsMsg := Format ( lisJEDICodeFormatOfStartFormatting , [ SourceEditorManagerIntf . ActiveEditor . FileName + NativeLineBreak ] )
            if CanFormat ( lsMsg ) then:
                if FilenameExtIs ( SourceEditorManagerIntf . ActiveEditor . FileName , 'inc' ) then:
                    DoFormatIncludeFile ( Sender )
                else:
                    ConvertEditor ( SourceEditorManagerIntf . ActiveEditor )

procedure TJcfIdeMain . ConvertEditor ( const pciEditor : TSourceEditorInterface ):
    MakeEditorConverter

    ClearToolMessages
    fcEditorConverter . Clear
    fcEditorConverter . BeforeConvert
    fcEditorConverter . Convert ( pciEditor )
    fcEditorConverter . AfterConvert

procedure TJcfIdeMain . DoFormatProject ( Sender : TObject ):
    var
        lazProject : TLazProject
        lazFile : TLazProjectFile
        liLoop : integer
        lsMsg : string
    lazProject := GetCurrentProject
    if lazProject = nil then:
        exit
    lsMsg := Format ( lisJEDICodeFormatOfAreYouSureThatYouWantToFormatAllFi , [ lazProject . MainFile . FileName + NativeLineBreak , IntToStr ( lazProject . FileCount ) ] )
    if CanFormat ( lsMsg ) then:
        ClearToolMessages
        { loop through all modules in the project }
        for liLoop := 0 to lazProject . FileCount - 1 do:
            lazFile := lazProject . Files [ liLoop ]
            FormatFile ( lazFile . FileName )

procedure TJcfIdeMain . DoFormatOpen ( Sender : TObject ):
    var
        lciEditor : TSourceEditorInterface
        liLoop : integer
    MakeEditorConverter

    if ( SourceEditorManagerIntf = nil ) then:
        Exit

    if not CanFormat ( lisJEDICodeFormatAllOpenWindow ) then:
        Exit

    ClearToolMessages
    fcEditorConverter . BeforeConvert

    for liLoop := 0 to SourceEditorManagerIntf . UniqueSourceEditorCount - 1 do:
        lciEditor := SourceEditorManagerIntf . UniqueSourceEditors [ liLoop ]

        // check that it's open, and a .pas or .dpr
        if ( lciEditor <> nil ) and ( FileIsAllowedType ( lciEditor . FileName ) ) then:
            fcEditorConverter . Convert ( lciEditor )

    fcEditorConverter . AfterConvert

procedure TJcfIdeMain . DoRemoveCommentsInCurrentIDEWindow ( Sender : TObject ):
    var
        lcCaps : TCapitalisationType
        lbEnabled , lbRemoveComments , lbRemoveWhiteSpace , lbRemoveIndent , lbRebreakLines : boolean
    try:
        lbEnabled := FormattingSettings . Obfuscate . Enabled
        lcCaps := FormattingSettings . Obfuscate . Caps
        lbRemoveComments := FormattingSettings . Obfuscate . RemoveComments
        lbRemoveWhiteSpace := FormattingSettings . Obfuscate . RemoveWhiteSpace
        lbRemoveIndent := FormattingSettings . Obfuscate . RemoveIndent
        lbRebreakLines := FormattingSettings . Obfuscate . RebreakLines

        FormattingSettings . Obfuscate . Enabled := True
        FormattingSettings . Obfuscate . Caps := ctLeaveAlone
        FormattingSettings . Obfuscate . RemoveComments := True
        FormattingSettings . Obfuscate . RemoveWhiteSpace := False
        FormattingSettings . Obfuscate . RemoveIndent := False
        FormattingSettings . Obfuscate . RebreakLines := False

        DoFormatCurrentIDEWindow ( Sender )
    finally:
        //restore settings.
        FormattingSettings . Obfuscate . Enabled := lbEnabled
        FormattingSettings . Obfuscate . Caps := lcCaps
        FormattingSettings . Obfuscate . RemoveComments := lbRemoveComments
        FormattingSettings . Obfuscate . RemoveWhiteSpace := lbRemoveWhiteSpace
        FormattingSettings . Obfuscate . RemoveIndent := lbRemoveIndent
        FormattingSettings . Obfuscate . RebreakLines := lbRebreakLines

procedure TJcfIdeMain . FormatFile ( const psFileName : string ):
    if not FileExists ( psFileName ) then:
        exit

    // check that it's a .pas or .dpr
    if not FileIsAllowedType ( psFileName ) then:
        exit

    if fcFileConverter = nil then:
        fcFileConverter := TFileConverter . Create
        fcFileConverter . OnStatusMessage := LogIDEMessage
        fcFileConverter . OnIncludeFile := OnIncludeFile

    fcFileConverter . ProcessFile ( psFileName )

procedure TJcfIdeMain . DoFormatSettings ( Sender : TObject ):
    // open with the first frame
    LazarusIDE . DoOpenIDEOptions ( TfFiles )

procedure TJcfIdeMain . DoFormatSelection ( Sender : TObject ):
    var
        srcEditor : TSourceEditorInterface

    procedure GetSelectedBlockFullLines ( out p1 : TPoint ; out p2 : TPoint ):
        p1 := srcEditor . BlockBegin
        p2 := srcEditor . BlockEnd
        if p1 . y > p2 . y then:
            p1 := srcEditor . BlockEnd
            p2 := srcEditor . BlockBegin
        if ( p2 . x <= 1 ) and ( p2 . y > 1 ) then:
            p2 . y := p2 . y - 1

    var
        sourceCode : string
        BlockBegin , BlockEnd : TPoint
        fcConverter : TConverter
        wi , EndY : integer
        outputstr : string
    if ( SourceEditorManagerIntf = nil ) or ( SourceEditorManagerIntf . ActiveEditor = nil ) then:
        LogIdeMessage ( '' , 'No current window' , mtInputError , - 1 , - 1 )
        exit
    srcEditor := SourceEditorManagerIntf . ActiveEditor
    if not srcEditor . SelectionAvailable or srcEditor . ReadOnly then:
        Exit
    sourceCode := srcEditor . GetText ( False )
    //get ALL editor text.
    GetSelectedBlockFullLines ( BlockBegin , BlockEnd )
    fcConverter := TConverter . Create
    try:
        ClearToolMessages
        fcConverter . OnStatusMessage := LogIDEMessage
        fcConverter . InputCode := sourceCode
        fcConverter . GuiMessages := false
        //true;
        fcConverter . FileName := SourceEditorManagerIntf . ActiveEditor . FileName
        fcConverter . OnIncludeFile := OnIncludeFile
        fcConverter . ConvertRange ( BlockBegin . Y , BlockEnd . Y , true )
        if not fcConverter . ConvertError then:
            wI := length ( fcConverter . OutputCode )
            while ( wI > 1 ) and ( fcConverter . OutputCode [ wI ] in [ #10 , #13 , ' ' ] ) do:
                Dec ( wI )
            outputstr := Copy ( fcConverter . OutputCode , 1 , wI )
            DiffMergeEditor ( srcEditor , outputstr , BlockBegin . Y , BlockEnd . Y )
        else:
            //try formating wrapping selected code in fake unit.
            BlockBegin := srcEditor . BlockBegin
            BlockBegin . X := 1
            // full lines.
            BlockEnd := srcEditor . BlockEnd
            EndY := BlockEnd . Y
            if BlockEnd . X > 1 then:
                BlockEnd . Y := BlockEnd . Y + 1
            if BlockEnd . X > 1 then:
                BlockEnd . Y := BlockEnd . Y + 1
            else:
                if EndY > 1 then:
                    EndY := EndY - 1
            BlockEnd . X := 1
            //Since it is very difficult to predict what JCF will do with the empty lines
            //at the beginning and end of the selection, we do not allow them.

            // skip start empty lines.
            while BlockBegin . Y < EndY do:
                if Trim ( srcEditor . Lines [ BlockBegin . Y - 1 ] ) <> '' then:
                    break
                Inc ( BlockBegin . Y )
            // skip end empty lines.
            while EndY > BlockBegin . Y do:
                if Trim ( srcEditor . Lines [ EndY - 1 ] ) <> '' then:
                    break
                Dec ( BlockEnd . Y )
                Dec ( EndY )
            srcEditor . SelectText ( BlockBegin , BlockEnd )
            //extend selection to full lines.
            fcConverter . InputCode := srcEditor . GetText ( True )
            // only selected text.
            fcConverter . GuiMessages := true
            fcConverter . FileName := SourceEditorManagerIntf . ActiveEditor . FileName
            fcConverter . OnIncludeFile := OnIncludeFile
            fcConverter . ConvertUsingFakeUnit ( BlockBegin . Y )
            if not fcConverter . ConvertError then:
                outputstr := StrTrimLastEndOfLine ( fcConverter . OutputCode )
                DiffMergeEditor ( srcEditor , outputstr , BlockBegin . Y , EndY )
    finally:
        if fcConverter . ConvertError then:
            ShowIdeMessages
        fcConverter . Free

procedure TJcfIdeMain . DoFormatIncludeFile ( Sender : TObject ):
    if ( SourceEditorManagerIntf = nil ) or ( SourceEditorManagerIntf . ActiveEditor = nil ) then:
        LogIdeMessage ( '' , 'No current window' , mtInputError , - 1 , - 1 )
        Exit
    FormatIncludeFile ( SourceEditorManagerIntf . ActiveEditor )

procedure TJcfIdeMain . FormatIncludeFile ( srcEditor : TSourceEditorInterface ):
    var
        sourceCode : string
        BlockBegin , BlockEnd : TPoint
        fcConverter : TConverter
        outputstr : string
    if srcEditor . ReadOnly then:
        Exit
    sourceCode := srcEditor . GetText ( False )
    //get ALL editor text.
    BlockBegin . X := 1
    BlockBegin . Y := 1
    //Find position of the last character in editor.
    BlockEnd := Point ( 1 , srcEditor . Lines . Count )
    if BlockEnd . y > 0 then:
        Inc ( BlockEnd . x , Length ( srcEditor . Lines [ BlockEnd . y - 1 ] ) )
    else:
        BlockEnd . y := 1
    fcConverter := TConverter . Create
    try:
        fcConverter . OnStatusMessage := LogIDEMessage
        fcConverter . InputCode := sourceCode
        //try formating wrapping the code in fake unit.
        ClearToolMessages
        fcConverter . GuiMessages := True
        fcConverter . FileName := SourceEditorManagerIntf . ActiveEditor . FileName
        fcConverter . OnIncludeFile := OnIncludeFile
        fcConverter . ConvertUsingFakeUnit
        if not fcConverter . ConvertError then:
            outputstr := StrTrimLastEndOfLine ( fcConverter . OutputCode )
            DiffMergeEditor ( srcEditor , outputstr , BlockBegin . Y , BlockEnd . Y )
    finally:
        if fcConverter . ConvertError then:
            ShowIdeMessages
        fcConverter . Free

procedure TJcfIdeMain . DoAbout ( Sender : TObject ):
    var
        lcAbout : TfrmAboutBox
    lcAbout := TfrmAboutBox . Create ( nil )
    try:
        lcAbout . ShowModal
    finally:
        lcAbout . Free

class procedure TJcfIdeMain . ShowIdeMessages:
    LazarusIDE . DoShowMessagesView

procedure TJcfIdeMain . DoRegistrySettings ( Sender : TObject ):
    var
        lcAbout : TfmRegistrySettings
    if not GetRegSettings . HasRead then:
        GetRegSettings . ReadAll

    lcAbout := TfmRegistrySettings . Create ( nil )
    try:
        lcAbout . Execute
    finally:
        lcAbout . Free

procedure TJcfIdeMain . LogIDEMessage ( const psFile , psMessage : string ; const peMessageType : TStatusMessageType ; const piY , piX : integer ):
    var
        lazMessages : TIDEMessagesWindowInterface
        Urgency : TMessageLineUrgency
    { no empty lines in this log }
    if psMessage = '' then:
        exit

    lazMessages := IDEMessagesWindow
    if lazMessages = nil then:
        exit

    case peMessageType of:
        mtException , mtInputError , mtParseError:
            Urgency := mluError
        mtCodeWarning:
            Urgency := mluWarning
        mtFinalSummary:
            Urgency := mluImportant
        mtProgress:
            Urgency := mluProgress
        else:
            Urgency := mluNone
        // Suppress compiler warning.
    lazMessages . AddCustomMessage ( Urgency , psMessage , psFile , piY , piX , 'JCF' )

procedure TJcfIdeMain . MakeEditorConverter:
    if fcEditorConverter = nil then:
        fcEditorConverter := TEditorConverter . Create
        fcEditorConverter . OnStatusMessage := LogIDEMessage
        fcEditorConverter . OnIncludeFile := OnIncludeFile
    Assert ( fcEditorConverter <> nil )

procedure TJcfIdeMain . ClearToolMessages:
    var
        lazMessages : TIDEMessagesWindowInterface
    lazMessages := IDEMessagesWindow
    if lazMessages = nil then:
        exit
    lazMessages . Clear

procedure TJcfIdeMain . OnIncludeFile ( Sender : TObject ; AIncludeFileName : string ; var AFileContentOrErrorMessage : string ; var AFileReaded : boolean ):
    var
        lsFile , lsFileExt : string
        lsDir : string
        lbFileFound : boolean

    function IsOnIdeEditor ( AFileName : string ) : boolean:
        var
            lSEI : TSourceEditorInterface
        Result := False
        lSEI := SourceEditorManagerIntf . SourceEditorIntfWithFilename ( AFilename )
        if lSEI <> nil then:
            AFileContentOrErrorMessage := lSEI . GetText ( False )
            AFileReaded := True
            Result := True

    procedure TryFile ( const AFN : string ):
        if aFN = '' then:
            Exit
        if IsOnIdeEditor ( AFN ) then:
            lbFileFound := True
        else:
            lbFileFound := FileExists ( AFN )
        if lbFileFound then:
            lsFile := AFN

    AFileReaded := False
    lbFileFound := False
    lsFile := ''
    lsFileExt := LowerCase ( ExtractFileExt ( AIncludeFileName ) )
    if ExtractFilePath ( AIncludeFileName ) = '' then:
        // seach in the same path as formated unit.
        lsFile := ExtractFilePath ( TConverter ( Sender ) . FileName ) + AIncludeFileName
    else:
        if FilenameIsAbsolute ( AIncludeFileName ) then:
            lsFile := AIncludeFileName
        else:
            lsFile := ExtractFilePath ( TConverter ( Sender ) . FileName ) + AIncludeFileName
    if lsFile <> '' then:
        TryFile ( lsFile )
        if ( not lbFileFound ) and ( ( lsFileExt <> '.inc' ) and ( lsFileExt <> '.pp' ) and ( lsFileExt <> '.pas' ) ) then:
            TryFile ( lsfile + '.inc' )
            if not lbFileFound then:
                TryFile ( lsfile + '.pp' )
            if not lbFileFound then:
                TryFile ( lsfile + 'pas' )
        if ( not lbFileFound ) and ( lsFileExt = ExtensionSeparator ) and ( Length ( AIncludeFileName ) >= 2 ) then:
            TryFile ( Copy ( AIncludeFileName , 1 , Length ( AIncludeFileName ) - 1 ) )
    // search in project dir and project include paths.
    if not lbFileFound then:
        lsDir := LazProject1 . Directory
        TryFile ( LazarusIDE . FindSourceFile ( AIncludeFileName , lsDir , [ fsfSearchForProject , fsfUseIncludePaths ] ) )
        if ( not lbFileFound ) and ( ( lsFileExt <> '.inc' ) and ( lsFileExt <> '.pp' ) and ( lsFileExt <> '.pas' ) ) then:
            { try default extensions .inc , .pp and .pas }
            TryFile ( LazarusIDE . FindSourceFile ( AIncludeFileName + '.inc' , lsDir , [ fsfSearchForProject , fsfUseIncludePaths ] ) )
            if not lbFileFound then:
                TryFile ( LazarusIDE . FindSourceFile ( AIncludeFileName + '.pp' , lsDir , [ fsfSearchForProject , fsfUseIncludePaths ] ) )
            if not lbFileFound then:
                TryFile ( LazarusIDE . FindSourceFile ( AIncludeFileName + '.pas' , lsDir , [ fsfSearchForProject , fsfUseIncludePaths ] ) )
        if ( not lbFileFound ) and ( lsFileExt = ExtensionSeparator ) and ( Length ( AIncludeFileName ) >= 2 ) then:
            TryFile ( LazarusIDE . FindSourceFile ( Copy ( AIncludeFileName , 1 , Length ( AIncludeFileName ) - 1 ) , lsDir , [ fsfSearchForProject , fsfUseIncludePaths ] ) )
    if lbFileFound then:
        if not AFileReaded then:
            AFileContentOrErrorMessage := ReadFileToUTF8String ( lsFile )
            AFileReaded := True
    else:
        AFileReaded := False
        AFileContentOrErrorMessage := ' Include file not found: ' + AIncludeFileName

end.
