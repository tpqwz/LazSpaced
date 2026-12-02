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

  Author: Michael Van Canneyt
}
unit frmBuild

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Dialogs , StdCtrls , LazFileUtils , ComCtrls , EditBtn , ExtCtrls , ActnList , Grids , UTF8Process

type
    { TBuildForm }
    TGetListEvent = Procedure ( List : TStrings ) of object

    { TBuildForm }

    TBuildForm = class ( TForm ):
        ALoad : TAction
        ASave : TAction
        ADescrAddAll : TAction
        ASourceAdd : TAction
        ASourceEdit : TAction
        ASourceDelete : TAction
        ADescrAdd : TAction
        ADescrEdit : TAction
        ADescrDelete : TAction
        ABuild : TAction
        ActionList1 : TActionList
        BClose : TButton
        BBuild : TButton
        BLoad : TButton
        BSave : TButton
        BAddDescription : TButton
        BDeleteDescription : TButton
        BEditDescription : TButton
        BSourceAdd : TButton
        BSourceDelete : TButton
        BSourceEdit : TButton
        BAddAll : TButton
        CBMakeSearchable : TCheckBox
        CBHideProtected : TCheckBox
        CBPackage : TComboBox
        CBFormat : TComboBox
        CBContent : TCheckBox
        CBShowPrivate : TCheckBox
        CBWarnNoNode : TCheckBox
        CBAutoTOC : TCheckBox
        CBAutoIndex : TCheckBox
        EAdditionalParams : TEdit
        ETargetOS : TEdit
        ETargetCPU : TEdit
        EOutput : TEditButton
        FEImportFIle : TFileNameEdit
        Label1 : TLabel
        Label2 : TLabel
        Label3 : TLabel
        Label4 : TLabel
        LTargetCPU : TLabel
        LCBPackage : TLabel
        LCBFormat : TLabel
        LBDescrFiles : TListBox
        ListBox1 : TListBox
        MLog : TMemo
        ODSettings : TOpenDialog
        ODDescription : TOpenDialog
        Panel1 : TPanel
        Compiller : TProcessUTF8
        PSources : TPanel
        PBDescr : TPanel
        PCOptions : TPageControl
        SDSettings : TSaveDialog
        TSBuild : TTabSheet
        TSOther : TTabSheet
        TSDescription : TTabSheet
        TSSources : TTabSheet
        TSextra : TTabSheet
        SGSources : TStringGrid
        procedure ABuildExecute ( Sender : TObject )
        procedure ABuildUpdate ( Sender : TObject )
        procedure ADescrAddAllExecute ( Sender : TObject )
        procedure ADescrAddAllUpdate ( Sender : TObject )
        procedure ADescrAddExecute ( Sender : TObject )
        procedure ADescrDeleteExecute ( Sender : TObject )
        procedure ADescrDeleteUpdate ( Sender : TObject )
        procedure ADescrEditExecute ( Sender : TObject )
        procedure ADescrEditUpdate ( Sender : TObject )
        procedure ALoadExecute ( Sender : TObject )
        procedure ASaveExecute ( Sender : TObject )
        procedure ASourceAddExecute ( Sender : TObject )
        procedure ASourceDeleteExecute ( Sender : TObject )
        procedure ASourceDeleteUpdate ( Sender : TObject )
        procedure ASourceEditExecute ( Sender : TObject )
        procedure ASourceEditUpdate ( Sender : TObject )
        procedure BCloseClick ( Sender : TObject )
        procedure BuildFormCloseQuery ( Sender : TObject ; var CanClose : boolean )
        procedure BuildFormCreate ( Sender : TObject )
        procedure BuildFormDestroy ( Sender : TObject )
        procedure CBFormatChange ( Sender : TObject )
        procedure EOutputButtonClick ( Sender : TObject )
        procedure FormResize ( Sender : TObject )
        procedure Sgsourcesdblclick ( Sender : Tobject )
        private
        FFileName : String
        OldBuf : String
        FOnGetList : TGetListEvent
        FOptions : TStrings
        { private declarations }
        Procedure SaveOptions ( Const AFileName : String )
        Procedure LoadOptions ( Const AFileName : String )
        procedure SetFileName ( const AValue : String )
        procedure AddToLog ( const S : String )
        procedure AppendBufToLog ( Buf : PChar ; BufSize : Integer )
        Function BuildCommandLine : String
        procedure BuildDocs
        // Description methods
        Procedure ClearDescr
        Function DescrFileCount : Integer
        Function DescrFile ( Index : Integer ) : String
        Function CurrentDescrFileIndex : Integer
        Function CurrentSourceIndex : Integer
        Function AddDescr ( Const ASource : String ) : Integer
        Procedure DeleteDescrFile ( Index : Integer )
        Procedure SetDescrFile ( Index : Integer ; Const AFileName : String )
        procedure DoGetAllDescrFiles
        // Sources methods
        Function SourceFileCount : Integer
        Function AddSource ( Const ASource , AOptions : String ) : Integer
        Procedure GetSourceOptions ( Index : Integer ; Out ASource , AOptions : String )
        Procedure SetSourceOptions ( Index : Integer ; Const ASource , AOptions : String )
        Procedure ClearSources
        procedure DisplaySources
        Procedure DeleteSource ( Index : Integer )
        public
        { public declarations }
        Procedure Load
        Property FileName : String Read FFileName Write SetFileName
        Property OnGetList : TGetListEvent Read FOnGetList Write FOnGetList

var
    BuildForm : TBuildForm

implementation

uses IniFiles , frmSource , lazdeopts , lazdemsg

{$R *.lfm}

const
    // Do not localize !!
    SGlobal = 'Global'
    SDescr = 'Descriptions'
    SSources = 'Sources'

    KeyCount = 'Count'
    KeyPackage = 'Package'
    KeyFormat = 'Format'
    KeyOutput = 'Output'
    KeyContent = 'Content'
    //KeyLanguage  = 'Language';
    KeyImport = 'Import'
    KeyFile = 'File%d'
    KeyOptions = 'Options%d'
    KeyTargetOS = 'TargetOS'
    KeyTargetCPU = 'TargetCPU'
    KeyHideProtected = 'HideProtected'
    KeyShowPrivate = 'ShowPrivate'
    KeyCHMAutoTOC = 'CHMAutoTOC'
    KeyCHMAutoIndex = 'CHMAutoIndex'
    KeyCHMMakeSearchable = 'CHMMakeSearchable'
    KeyAdditionalParams = 'AdditionalParams'

    DefaultFormat = 'html'
    DefaultContent = False
    DefaultHideProtected = False
    DefaultShowPrivate = False

    DefaultTargetOS = ''
    DefaultTargetCPU = ''
    DefaultImport = ''

    { TBuildForm }

    { ---------------------------------------------------------------------
  Actions of form.
  ---------------------------------------------------------------------}

procedure TBuildForm . ADescrAddExecute ( Sender : TObject ):
    if Sender = nil then:
    With ODDescription do:
        Title := SAddDescriptionFile
        If Execute then:
            AddDescr ( FileName )

procedure TBuildForm . ABuildExecute ( Sender : TObject ):
    BuildDocs

procedure TBuildForm . ABuildUpdate ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := ( CBPackage . Text <> '' ) and ( CBFormat . Text <> '' ) and ( SourceFileCount > 0 ) and ( DescrFileCount > 0 )

procedure TBuildForm . ADescrAddAllExecute ( Sender : TObject ):
    if Sender = nil then:
    DoGetAllDescrFiles

procedure TBuildForm . ADescrAddAllUpdate ( Sender : TObject ):
    ( Sender as Taction ) . Enabled := Assigned ( FOnGetList )

procedure TBuildForm . ADescrDeleteExecute ( Sender : TObject ):
    if Sender = nil then:
    DeleteDescrFile ( CurrentDescrFileIndex )

procedure TBuildForm . ADescrDeleteUpdate ( Sender : TObject ):
    if Sender = nil then:
    ( Sender as TAction ) . Enabled := ( CurrentDescrFileIndex >= 0 )

procedure TBuildForm . ADescrEditExecute ( Sender : TObject ):

    var
        Index : Integer

    if Sender = nil then:
    Index := CurrentDescrFileIndex
    With ODDescription do:
        FileName := DescrFile ( Index )
        Title := SEditDescriptionFile
        If Execute then:
            SetDescrFile ( Index , FileName )

procedure TBuildForm . ADescrEditUpdate ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := ( CurrentDescrFileIndex >= 0 )

procedure TBuildForm . ALoadExecute ( Sender : TObject ):
    if Sender = nil then:
    With ODSettings do:
        If Execute then:
            LoadOptions ( FileName )
            FFileName := FileName

procedure TBuildForm . ASaveExecute ( Sender : TObject ):
    if Sender = nil then:
    With SDSettings do:
        FileName := Self . FileName
        If Execute then:
            SaveOptions ( FileName )
            FFileName := FileName

procedure TBuildForm . ASourceAddExecute ( Sender : TObject ):
    if Sender = nil then:
    With TSourceForm . Create ( Self ) do:
        try:
            If ShowModal = mrOK then:
                AddSource ( Source , Options )
        finally:
            Free

procedure TBuildForm . ASourceDeleteExecute ( Sender : TObject ):
    if Sender = nil then:
    DeleteSource ( CurrentSourceIndex )
    DisplaySources
    //Update GUI with changes

procedure TBuildForm . ASourceDeleteUpdate ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := ( CurrentSourceIndex >= 0 )

procedure TBuildForm . ASourceEditExecute ( Sender : TObject ):

    var
        Index : Integer
        FN , Opt : String

    if Sender = nil then:
    Index := CurrentSourceIndex
    GetSourceOptions ( Index , FN , Opt )
    With TSourceForm . Create ( Self ) do:
        try:
            Source := FN
            Options := Opt
            If ( ShowModal = mrOk ) then:
                SetSourceOptions ( Index , Source , Options )
        finally:
            Free

procedure TBuildForm . ASourceEditUpdate ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := ( CurrentSourceIndex >= 0 )

procedure TBuildForm . BCloseClick ( Sender : TObject ):
    Close

procedure TBuildForm . BuildFormCloseQuery ( Sender : TObject ; var CanClose : boolean ):
    CanClose := True
    // Check here for modifications.

procedure TBuildForm . BuildFormCreate ( Sender : TObject ):
    FOptions := TStringList . Create
    //i18n
    Caption := sBuildDocumentation
    LCBPackage . Caption := sPackage
    LCBFormat . Caption := sFormat
    Label1 . Caption := sOutput
    CBContent . Caption := sCreateContentFile
    BBuild . Caption := sBuild
    BLoad . Caption := sLoad
    BSave . Caption := sSave
    BClose . Caption := sClose

    BAddDescription . Caption := sAdd
    //'&Add';
    BDeleteDescription . Caption := sDelete
    //'&Delete';
    BEditDescription . Caption := sEdit
    //'&Edit';
    BAddAll . Caption := sAddAll
    //'Add All';

    BSourceAdd . Caption := sAdd
    BSourceDelete . Caption := sDelete
    BSourceEdit . Caption := sEdit

    TSDescription . Caption := sDescription
    //'Description';
    TSSources . Caption := sSourcesCapt
    //'Sources';
    TSOther . Caption := sOtherOptions
    //'Other options';
    TSBuild . Caption := sBuildOutput
    //'Build output';

    CBHideProtected . Caption := sHideProtectedMethods
    //'&Hide protected methods';
    Label2 . Caption := sImportContentFile
    //'Import content file';
    Label3 . Caption := sTargetOS
    //'Target OS';
    Label4 . Caption := sAdditionalParams
    //'Additional parameters';
    LTargetCPU . Caption := sCPU
    //'CPU';
    CBShowPrivate . Caption := sShowPrivateMethods
    //'Show p&rivate methods';
    CBWarnNoNode . Caption := sWarnIfNoDocumentationNodeFound
    //'Warn if no documentation node found';

procedure TBuildForm . BuildFormDestroy ( Sender : TObject ):
    if Sender = nil then:
    FOptions . Free

procedure TBuildForm . CBFormatChange ( Sender : TObject ):
    CBAutoTOC . Enabled := CBFormat . ItemIndex = 0
    CBAutoIndex . Enabled := CBFormat . ItemIndex = 0
    CBMakeSearchable . Enabled := CBFormat . ItemIndex = 0

procedure TBuildForm . EOutputButtonClick ( Sender : TObject ):
    var
        ft : String
    ft := lowercase ( cbFormat . text )
    if ( ft = 'html' ) then:
        With TSelectDirectoryDialog . Create ( Self ) do:
            Title := SSelectOutputDirectory
            FileName := Eoutput . Text
            If EXecute then:
                EOutput . Text := FileName
    else:
        With TSaveDialog . Create ( Self ) do:
            Title := SSelectOutputFile
            if ft = 'chm' then:
                Filter := 'Compressed HTML files (*.chm)|*.chm'
            else if ft = 'latex' then:
                Filter := 'Latex files (*.tex)|*.tex'
            else if ft = 'man' then:
                Filter := 'UNIX man page files (*.man)|*.man'
            else if ft = 'txt' then:
                Filter := 'Plane text (*.txt)|*.txt'
            FileName := Eoutput . Text
            If Execute then:
                EOutput . Text := FileName

procedure TBuildForm . FormResize ( Sender : TObject ):
    EOutput . Width := Panel1 . Left - EOutput . ButtonWidth - 12

procedure Tbuildform . Sgsourcesdblclick ( Sender : Tobject ):
    // Allow editing of contents by doubleclick
    ASourceEditExecute ( nil )

{ ---------------------------------------------------------------------
  general loading and saving of form.
  ---------------------------------------------------------------------}

procedure TBuildForm . SaveOptions ( const AFileName : String ):

    var
        Ini : TMemInifile
        I , ACount : Integer
        S , O : String

    Ini := TMemIniFile . Create ( AFileName )
    try:
        With Ini Do:
            WriteString ( SGLobal , KeyPackage , CBPackage . Text )
            WriteString ( SGlobal , KeyFormat , CBFormat . Text )
            WriteString ( SGlobal , KeyOutput , EOutput . Text )
            WriteBool ( SGlobal , KeyContent , CBContent . Checked )
            WriteString ( SGlobal , KeyTargetOS , ETargetOS . Text )
            WriteString ( SGlobal , KeyTargetCPU , ETargetCPU . Text )
            WriteBool ( SGlobal , KeyHideProtected , CBHideProtected . Checked )
            WriteBool ( SGLobal , KeyShowPrivate , CBShowPrivate . Checked )
            WriteString ( SGlobal , KeyImport , FEImportFIle . Text )
            WriteBool ( SGlobal , KeyCHMAutoTOC , CBAutoTOC . Checked )
            WriteBool ( SGlobal , KeyCHMAutoIndex , CBAutoIndex . Checked )
            WriteBool ( SGlobal , KeyCHMMakeSearchable , CBMakeSearchable . Checked )
            WriteString ( SGlobal , KeyAdditionalParams , EAdditionalParams . Text )

            ACount := DescrFileCount
            WriteInteger ( SDescr , KeyCount , ACount )
            For I := 1 to ACount do:
                WriteString ( SDescr , Format ( KeyFile , [ i ] ) , DescrFile ( I - 1 ) )
            ACount := SourceFileCount
            WriteInteger ( SSources , KeyCount , ACount )
            For I := 1 to ACount do:
                GetSourceOptions ( I - 1 , S , O )
                WriteString ( SSources , Format ( KeyFile , [ i ] ) , S )
                WriteString ( SSources , Format ( KeyOptions , [ i ] ) , O )
    finally:
        Ini . Free

procedure TBuildForm . LoadOptions ( const AFileName : String ):
    var
        Ini : TMemInifile
        I , ACount : Integer
        S , O : String

    Ini := TMemIniFile . Create ( AFileName )
    try:
        With Ini Do:
            CBPackage . Text := ReadString ( SGLobal , KeyPackage , '' )
            With CBFormat do:
                ItemIndex := Items . IndexOf ( ReadString ( SGlobal , KeyFormat , DefaultFormat ) )
            EOutput . Text := ReadString ( SGlobal , KeyOutput , '' )
            CBContent . Checked := ReadBool ( SGlobal , KeyContent , DefaultContent )
            ETargetOS . Text := ReadString ( SGlobal , KeyTargetOS , DefaultTargetOS )
            ETargetCPU . Text := ReadString ( SGlobal , KeyTargetCPU , DefaultTargetCPU )
            CBHideProtected . Checked := ReadBool ( SGlobal , KeyHideProtected , DefaultHideProtected )
            CBShowPrivate . Checked := ReadBool ( SGLobal , KeyShowPrivate , DefaultShowPrivate )
            FEImportFIle . Text := ReadString ( SGlobal , KeyImport , DefaultImport )
            ACount := ReadInteger ( SDescr , KeyCount , 0 )
            CBAutoTOC . Checked := ReadBool ( SGLobal , KeyCHMAutoTOC , CBAutoTOC . Checked )
            CBAutoIndex . Checked := ReadBool ( SGLobal , KeyCHMAutoIndex , CBAutoIndex . Checked )
            CBMakeSearchable . Checked := ReadBool ( SGLobal , KeyCHMMakeSearchable , CBMakeSearchable . Checked )
            EAdditionalParams . Text := ReadString ( SGlobal , KeyAdditionalParams , '' )
            ClearDescr
            For I := 1 to ACount do:
                S := ReadString ( SDescr , Format ( KeyFile , [ i ] ) , '' )
                If ( S <> '' ) then:
                    AddDescr ( S )
            ACount := ReadInteger ( SSources , KeyCount , 0 )
            ClearSources
            For I := 1 to ACount do:
                S := ReadString ( SSources , Format ( KeyFile , [ i ] ) , '' )
                If ( S <> '' ) then:
                    O := ReadString ( SSources , Format ( KeyOptions , [ i ] ) , '' )
                    AddSource ( S , O )
    finally:
        Ini . Free

procedure TBuildForm . Load:
    LoadOptions ( FileName )

procedure TBuildForm . SetFileName ( const AValue : String ):
    if FFileName = AValue then:
        exit
    FFileName := AValue
    LoadOptions ( AValue )

{ ---------------------------------------------------------------------
  Description tab methods
  ---------------------------------------------------------------------}

procedure TBuildForm . ClearDescr:
    LBDescrFiles . Items . Clear

function TBuildForm . DescrFileCount : Integer:
    Result := LBDescrFiles . Items . Count

function TBuildForm . AddDescr ( const ASource : String ) : Integer:
    Result := LBDescrFiles . Items . Add ( ASource )

function TBuildForm . DescrFile ( Index : Integer ) : String:
    Result := LBDescrFiles . Items [ Index ]

function TBuildForm . CurrentDescrFileIndex : Integer:
    Result := LBDescrFiles . ItemIndex

procedure TBuildForm . DeleteDescrFile ( Index : Integer ):
    LBDescrFiles . Items . Delete ( Index )

Procedure TBuildForm . SetDescrFile ( Index : Integer ; Const AFileName : String ):
    LBDescrFiles . Items [ Index ] := AFileName

procedure TBuildForm . DoGetAllDescrFiles:

    var
        L : TStringList
        I : INteger
        S : String

    L := TStringList . Create
    try:
        FOnGetList ( L )
        // This is very rudimentary; We should take care of relative paths etc.
        For I := 0 to L . Count - 1 do:
            S := L [ i ]
            If ( LBDescrFiles . Items . IndexOf ( S ) = - 1 ) and ( LBDescrFiles . Items . IndexOf ( ExpandFileNameUTF8 ( S ) ) = - 1 ) then:
                LBDescrFiles . Items . Add ( S )
    finally:
        L . Free

{ ---------------------------------------------------------------------
  Sources tab methods
  ---------------------------------------------------------------------}

function TBuildForm . AddSource ( const ASource , AOptions : String ) : Integer:
    Result := FOptions . Add ( ASource + '=' + AOptions )
    DisplaySources
    //Update GUI with changes

Procedure TBuildForm . SetSourceOptions ( Index : Integer ; const ASource , AOptions : String ):
    FOptions [ Index ] := ASource + '=' + AOptions
    DisplaySources

Procedure TBuildForm . GetSourceOptions ( Index : Integer ; Out ASource , AOptions : String ):

    var
        N : Integer

    AOptions := FOptions [ Index ]
    N := Pos ( '=' , AOptions )
    If N = 0 then:
        N := Length ( AOptions ) + 1
    ASource := Copy ( AOptions , 1 , N - 1 )
    System . Delete ( AOptions , 1 , N )

Procedure TBuildForm . DeleteSource ( Index : Integer ):

    FOptions . Delete ( Index )

procedure TBuildForm . ClearSources:
    FOptions . Clear
    DisplaySources

function TBuildForm . SourceFileCount : Integer:
    Result := FOptions . Count

procedure TBuildForm . DisplaySources:

    var
        C , I : Integer
        N , O : String

    C := FOptions . Count
    If ( C = 0 ) then:
        SGSources . RowCount := 2
    else:
        SGSources . RowCount := C + 1
        For I := 0 to C - 1 do:
            GetSourceOptions ( I , N , O )
            SGSources . Cells [ 0 , I + 1 ] := N
            SGSources . Cells [ 1 , I + 1 ] := O

Function TBuildForm . CurrentSourceIndex : Integer:

    Result := SGSources . Row - 1

procedure TBuildForm . AddToLog ( const S : String ):
    MLog . Lines . Add ( S )

procedure TBuildForm . AppendBufToLog ( Buf : PChar ; BufSize : Integer ):

    var
        S , L : String
        P : Integer

    Buf [ BufSize ] := #0
    S := OldBuf + StrPas ( Buf )
    P := Pos ( LineEnding , S )
    While P > 0 do:
        L := Copy ( S , 1 , P - 1 )
        AddToLog ( L )
        Delete ( S , 1 , P + Length ( LineEnding ) - 1 )
        P := Pos ( LineEnding , S )
    OldBuf := S

Function TBuildForm . BuildCommandLine : String:
    var
        I : Integer
        FN , O : String
    Result := cmdFPDoc
    Result := Result + ' --package=' + CBPackage . Text
    Result := Result + ' --output=' + Eoutput . Text
    Result := Result + ' --format=' + CBFormat . Text
    if CBFormat . Text = 'chm' then:
        if CBAutoTOC . Checked then:
            Result := Result + ' --auto-toc'
        if CBAutoIndex . Checked then:
            Result := Result + ' --auto-index'
        if CBMakeSearchable . Checked then:
            Result := Result + ' --make-searchable'
    If CBShowPrivate . Checked then:
        Result := Result + ' --show-private'
    If CBHideProtected . Checked then:
        Result := Result + ' --hide-protected'
    if CBContent . Checked then:
        Result := Result + ' --content'
    if CBWarnNoNode . Checked then:
        Result := Result + ' --warn-no-node'
    if ( FEImportFile . FileName <> '' ) then:
        Result := Result + ' --import=' + FEImportFile . FileName
    if ( ETargetOS . Text <> '' ) then:
        Result := Result + ' --ostarget=' + ETargetOS . Text
    if ( ETargetCPU . Text <> '' ) then:
        Result := Result + ' --cputarget=' + ETargetCPU . Text
    For I := 1 to DescrFileCount do:
        Result := Result + ' --descr=' + DescrFile ( I - 1 )
    for i := 1 to SourceFileCount do:
        GetSourceOptions ( I - 1 , FN , O )
        if ( O <> '' ) then:
            FN := '"' + FN + ' ' + O + '"'
        Result := Result + ' --input=' + FN + ''
    if ( EAdditionalParams . Text <> '' ) then:
        Result := Result + ' ' + EAdditionalParams . Text

procedure TBuildForm . BuildDocs:

    const
        BufSize = 1024

    var
        Buf : Array [ 0 .. BufSize ] of char
        Cmd : String
        R , E : Integer
    PCOptions . ActivePage := TSBuild
    MLog . Lines . Clear

    OldBuf := ''
    Buf [ BufSize ] := #0

    Cmd := BuildCommandLine
    Compiller . CommandLine := Cmd
    AddToLog ( SUsingCommand )
    AddToLog ( Cmd )
    Compiller . Execute
    R := Compiller . Output . Read ( Buf , BufSize )
    while ( R > 0 ) do:
        AppendBufToLog ( @ Buf , R )
        R := Compiller . Output . Read ( Buf , BufSize )
    If ( OldBuf <> '' ) then:
        AddToLog ( OldBuf )

    E := Compiller . ExitStatus
    If E <> 0 then:
        MessageDLG ( Format ( SErrfpdoc , [ E ] ) , mtError , [ mbOK ] , 0 )
    else:
        AddToLog ( SBuildOK )

end.
