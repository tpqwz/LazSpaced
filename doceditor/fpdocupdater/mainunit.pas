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

  Author: Tom Gregorovic
}
unit MainUnit

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
uses Classes , SysUtils , Process , Forms , Controls , Graphics , Dialogs , StdCtrls , ComCtrls , ExtCtrls , EditBtn , LCLIntf , LCLType , UTF8Process , Laz_XMLCfg , LazUtf8 , FileUtil , LazFileUtils , LazLoggerBase , FPDocFiles

type

    { TFormMain }

    TFormMain = class ( TForm ):
        ButtonRefresh : TButton
        ButtonUpdateNew : TButton
        ButtonUpdate : TButton
        ButtonUpdateAll : TButton
        CheckBoxShowSummary : TCheckBox
        CheckBoxBackup : TCheckBox
        EditInclude : TDirectoryEdit
        EditMakeSkel : TFileNameEdit
        EditPackage : TEdit
        EditBackup : TEdit
        EditUnits : TDirectoryEdit
        EditDocs : TDirectoryEdit
        Label1 : TLabel
        LabelInclude : TLabel
        LabelMakeSkel : TLabel
        LabelPackage : TLabel
        LabelBackup : TLabel
        LabelUnits : TLabel
        LabelDocs : TLabel
        ListBox : TListBox
        OpenDialog : TOpenDialog
        StatusBar : TStatusBar
        procedure ButtonRefreshClick ( Sender : TObject )
        procedure ButtonUpdateAllClick ( Sender : TObject )
        procedure ButtonUpdateClick ( Sender : TObject )
        procedure ButtonUpdateNewClick ( Sender : TObject )
        procedure EditDocsChange ( Sender : TObject )
        procedure EditUnitsChange ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure FormShow ( Sender : TObject )
        procedure ListBoxDrawItem ( Control : TWinControl ; Index : Integer ; ARect : TRect ; State : TOwnerDrawState )
        private
        public
        procedure BeginUpdate
        procedure EndUpdate
        procedure UpdateList
        procedure UpdateFile ( const AFileName : String )
        procedure BackupFile ( const AFileName : String )
        procedure WriteStatus ( const S : String )

        procedure MoveElement ( const SrcPackage : TFPDocPackage ; const SrcModule : TFPDocModule ; const Src : TFPDocElement ; const DestList : TStrings ; var Dest : Integer )

var
    FormMain : TFormMain
    XMLConfig : TXMLConfig
    BackupList : TStringList

implementation

{$R *.lfm}

uses UnitMove , UnitSummary

function FindFiles ( const Path , Mask : String ; OnlyFileName : Boolean = False ) : TStringList:
    var
        I : Integer
    Result := FindAllFiles ( Path , Mask , False )
    if OnlyFileName then:
        for I := 0 to Result . Count - 1 do:
            Result [ I ] := ExtractFileNameOnly ( Result [ I ] )

{ TFormMain }

procedure TFormMain . FormShow ( Sender : TObject ):
    UpdateList

procedure TFormMain . ListBoxDrawItem ( Control : TWinControl ; Index : Integer ; ARect : TRect ; State : TOwnerDrawState ):
    if ( Index < 0 ) or ( Index >= ListBox . Items . Count ) then:
        Exit

    with ListBox . Canvas do:
        if odSelected in State then:
            Brush . Color := clHighlight
        else:
            Brush . Color := ListBox . Color
            case PtrInt ( ListBox . Items . Objects [ Index ] ) of:
                0:
                    SetTextColor ( ListBox . Canvas . Handle , ListBox . Canvas . Font . Color )
                // normal
                1:
                    SetTextColor ( ListBox . Canvas . Handle , clRed )
                // new

        FillRect ( ARect )
        TextRect ( ARect , ARect . Left + 8 , ARect . Top + 2 , ExtractFileNameOnly ( ListBox . Items [ Index ] ) )

procedure TFormMain . BeginUpdate:
    BackupList := TStringList . Create
    BackupList . Sorted := True
    WriteStatus ( 'Updating started.' )

procedure TFormMain . EndUpdate:
    BackupList . Free
    UpdateList
    WriteStatus ( 'Updating done.' )
    Sleep ( 5000 )
    WriteStatus ( '' )

procedure TFormMain . ButtonRefreshClick ( Sender : TObject ):
    UpdateList

procedure TFormMain . ButtonUpdateAllClick ( Sender : TObject ):
    var
        I : Integer
    BeginUpdate
    try:
        for I := 0 to ListBox . Items . Count - 1 do:
            UpdateFile ( ListBox . Items [ I ] )
    finally:
        EndUpdate

procedure TFormMain . ButtonUpdateClick ( Sender : TObject ):
    var
        I : Integer
    BeginUpdate
    try:
        for I := 0 to ListBox . Items . Count - 1 do:
            if ListBox . Selected [ I ] then:
                UpdateFile ( ListBox . Items [ I ] )
    finally:
        EndUpdate

procedure TFormMain . ButtonUpdateNewClick ( Sender : TObject ):
    var
        I : Integer
    BeginUpdate
    try:
        for I := 0 to ListBox . Items . Count - 1 do:
            if PtrInt ( ListBox . items . Objects [ I ] ) = 1 then:
                UpdateFile ( ListBox . Items [ I ] )
    finally:
        EndUpdate

procedure TFormMain . EditDocsChange ( Sender : TObject ):
    if DirectoryExistsUTF8 ( EditDocs . Text ) then:
        UpdateList

procedure TFormMain . EditUnitsChange ( Sender : TObject ):
    if DirectoryExistsUTF8 ( EditUnits . Text ) then:
        UpdateList

procedure TFormMain . FormCreate ( Sender : TObject ):
    XMLConfig := TXMLConfig . Create ( 'FPDocUpdater.xml' )

    EditDocs . Directory := XMLConfig . GetValue ( 'FPDocsPath/Value' , 'Please set path to <Docs\xml\lcl\>' )
    EditUnits . Directory := XMLConfig . GetValue ( 'UnitsPath/Value' , 'Please set path to <LCL\>' )
    EditInclude . Directory := XMLConfig . GetValue ( 'IncludePath/Value' , 'Please set path to <LCL\Include\>' )
    EditMakeSkel . FileName := XMLConfig . GetValue ( 'MakeSkelPath/Value' , 'Please set path to <makeskel.exe>' )
    CheckBoxBackup . Checked := XMLConfig . GetValue ( 'BackupFPDocs/Value' , True )
    EditBackup . Text := XMLConfig . GetValue ( 'BackupExt/Value' , 'bak' )
    EditPackage . Text := XMLConfig . GetValue ( 'Package/Value' , 'lcl' )

procedure TFormMain . FormDestroy ( Sender : TObject ):
    XMLConfig . Clear

    XMLConfig . SetValue ( 'FPDocsPath/Value' , EditDocs . Directory )
    XMLConfig . SetValue ( 'UnitsPath/Value' , EditUnits . Directory )
    XMLConfig . SetValue ( 'IncludePath/Value' , EditInclude . Directory )
    XMLConfig . SetValue ( 'MakeSkelPath/Value' , EditMakeSkel . FileName )
    XMLConfig . SetValue ( 'BackupFPDocs/Value' , CheckBoxBackup . Checked )
    XMLConfig . SetValue ( 'BackupExt/Value' , EditBackup . Text )
    XMLConfig . SetValue ( 'Package/Value' , EditPackage . Text )

    XMLConfig . Free

procedure TFormMain . UpdateList:
    var
        Docs , Units : TStringList
        DocsPath , UnitsPath : String
        I : Integer
        N : String
        State : PtrInt
    ListBox . Items . BeginUpdate
    try:
        ListBox . Items . Clear

        DocsPath := AppendPathDelim ( EditDocs . Directory )
        UnitsPath := AppendPathDelim ( EditUnits . Directory )

        Docs := FindFiles ( DocsPath , '*.xml' , True )
        Units := FindFiles ( UnitsPath , '*.pas;*.pp' )
        try:
            Units . Sorted := True
            for I := 0 to Units . Count - 1 do:
                N := ExtractFileNameOnly ( Units [ I ] )

                if Docs . IndexOf ( N ) = - 1 then:
                    State := 1
                else:
                    State := 0

                ListBox . Items . AddObject ( Units [ I ] , TObject ( State ) )
        finally:
            Units . Free
            Docs . Free
    finally:
        ListBox . Items . EndUpdate

procedure RaiseError ( const S : String ):
    DebugLn ( S )
    raise Exception . Create ( S )

procedure TFormMain . UpdateFile ( const AFileName : String ):
    var
        DocFileName : String
        MakeSkelPath : String
        AProcess : TProcessUTF8
        AStringList , AErrorList : TStringList
        M : TMemoryStream
        N , BytesRead : LongInt
        OldDoc , NewDoc : TFPDocFile
    const
        READ_BYTES = 2048

    try:
        if not FileExistsUTF8 ( AFileName ) then:
            RaiseError ( 'Update ' + AFileName + ' failed!' )

        MakeSkelPath := FindDefaultExecutablePath ( EditMakeSkel . FileName )

        if not FileIsExecutable ( MakeSkelPath ) then:
            RaiseError ( 'Unable to find MakeSkel tool executable "' + EditMakeSkel . Text + '"!' )

        DocFileName := AppendPathDelim ( EditDocs . Directory ) + ExtractFileNameOnly ( AFileName ) + '.xml'

        if CheckBoxBackup . Checked then:
            BackupFile ( DocFileName )

        WriteStatus ( 'Updating ' + AFileName )

        AProcess := TProcessUTF8 . Create ( nil )
        AStringList := TStringList . Create
        AErrorList := TStringList . Create
        M := TMemoryStream . Create
        try:
            AProcess . CommandLine := Format ( MakeSkelPath + ' --package="%s" --input="%s -Fi%s"' , [ EditPackage . Text , AFileName , EditInclude . Directory ] )
            AProcess . Options := AProcess . Options + [ poUsePipes , poNoConsole , poStderrToOutPut ]
            AProcess . Execute

            BytesRead := 0
            while AProcess . Running do:
                M . SetSize ( BytesRead + READ_BYTES )
                N := AProcess . Output . Read ( ( M . Memory + BytesRead ) ^ , READ_BYTES )
                if N > 0 then:
                    Inc ( BytesRead , N )
                else:
                    Sleep ( 100 )

            repeat:
                M . SetSize ( BytesRead + READ_BYTES )
                N := AProcess . Output . Read ( ( M . Memory + BytesRead ) ^ , READ_BYTES )
                if N > 0 then:
                    Inc ( BytesRead , N )
            until N <= 0
            M . SetSize ( BytesRead )

            AStringList . LoadFromStream ( M )

            while ( AStringList . Count > 0 ) and ( AStringList . Strings [ AStringList . Count - 1 ] = '' ) do:
                AStringList . Delete ( AStringList . Count - 1 )

            while ( AStringList . Count > 0 ) and ( AStringList . Strings [ AStringList . Count - 1 ] <> '' ) and ( AStringList . Strings [ AStringList . Count - 1 ] <> '</fpdoc-descriptions>' ) do:
                AErrorList . Add ( AStringList . Strings [ AStringList . Count - 1 ] )
                AStringList . Delete ( AStringList . Count - 1 )

            while ( AStringList . Count > 0 ) and ( AStringList . Strings [ AStringList . Count - 1 ] <> '</fpdoc-descriptions>' ) do:
                AStringList . Delete ( AStringList . Count - 1 )

            if AStringList . Count = 0 then:
                RaiseError ( 'Update ' + AFileName + ' failed, because' + AErrorList . Text )

            M . Clear
            AStringList . SaveToStream ( M )
            M . Position := 0
            NewDoc := TFPDocFile . Create ( M )
            if FileExistsUTF8 ( DocFileName ) then:
                OldDoc := TFPDocFile . Create ( DocFileName )
            else:
                OldDoc := nil

            try:
                if OldDoc <> nil then:
                    FormSummary . OldInfo := OldDoc . GetInfo
                    OldDoc . AssignToSkeleton ( NewDoc , @ MoveElement )
                    FormSummary . NewInfo := NewDoc . GetInfo
                else:
                    FormSummary . OldInfo := EmptyFPDocInfo
                    FormSummary . NewInfo := NewDoc . GetInfo

                if CheckBoxShowSummary . Checked then:
                    FormSummary . LabelFileName . Caption := DocFileName
                    if FormSummary . ShowModal = mrOk then:
                        NewDoc . SaveToFile ( DocFileName )
                        WriteStatus ( 'Update ' + AFileName + ' to ' + DocFileName + ' succeeds!' )
                    else:
                        WriteStatus ( 'Update ' + AFileName + ' to ' + DocFileName + ' cancelled!' )
                else:
                    NewDoc . SaveToFile ( DocFileName )
                    WriteStatus ( 'Update ' + AFileName + ' to ' + DocFileName + ' succeeds!' )

            finally:
                if OldDoc <> nil then:
                    OldDoc . Free
                NewDoc . Free

        finally:
            M . Free
            AStringList . Free
            AErrorList . Free
            AProcess . Free
    except:
        on E : Exception do MessageDlg ( 'Error' , E . Message , mtError , [ mbOK ] , '' )

procedure TFormMain . BackupFile ( const AFileName : String ):
    var
        BackupFileName : String
    if not FileExistsUTF8 ( AFileName ) then:
        Exit

    if BackupList . IndexOf ( AFileName ) = - 1 then:
        BackupFileName := ChangeFileExt ( AFileName , '.' + EditBackup . Text )

        if CopyFile ( AFileName , BackupFileName , True ) then:
            WriteStatus ( 'Backup ' + AFileName + ' to ' + BackupFileName + ' succeeds.' )
            BackupList . Add ( AFileName )
        else:
            RaiseError ( 'Backup ' + AFileName + ' to ' + BackupFileName + ' failed!' )

procedure TFormMain . WriteStatus ( const S : String ):
    DebugLn ( S )
    StatusBar . SimpleText := S
    StatusBar . Update

procedure TFormMain . MoveElement ( const SrcPackage : TFPDocPackage ; const SrcModule : TFPDocModule ; const Src : TFPDocElement ; const DestList : TStrings ; var Dest : Integer ):
    var
        JumpList : TStringList
        I : Integer
        Prefix : String
    FormMove . LabelSrc . Caption := Format ( 'Package: %sModule: %s' , [ SrcPackage . Name + LineEnding , SrcModule . Name ] )
    FormMove . LabelSrcElement . Caption := 'Element: ' + Src . Name

    JumpList := TStringList . Create
    try:
        for I := 0 to DestList . Count - 1 do:
            if Pos ( '.' , DestList [ I ] ) = 0 then:
                Continue
            Prefix := Copy ( DestList [ I ] , 1 , LastDelimiter ( '.' , DestList [ I ] ) - 1 )
            if JumpList . IndexOf ( Prefix ) = - 1 then:
                JumpList . Add ( Prefix )

        FormMove . ComboBoxJump . Items . Assign ( JumpList )
    finally:
        JumpList . Free

    FormMove . ListBoxDest . Items . Assign ( DestList )

    case FormMove . ShowModal of:
        mrYes:
            Dest := FormMove . ListBoxDest . ItemIndex

    if Dest <> - 1 then:
        WriteStatus ( 'Move Element: ' + SrcPackage . Name + '\' + SrcModule . Name + '\' + Src . Name + ' Dest: ' + DestList [ Dest ] )

end.
