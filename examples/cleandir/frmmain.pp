{ Directory cleaning component configuration window

  Copyright (C) 2007 Michael Van Canneyt michael@freepascal.org

  This library is free software; you can redistribute it and/or modify it
  under the terms of the GNU Library General Public License as published by
  the Free Software Foundation; either version 2 of the License, or (at your
  option) any later version with the following modification:

  As a special exception, the copyright holders of this library give you
  permission to link this library with independent modules to produce an
  executable, regardless of the license terms of these independent modules,and
  to copy and distribute the resulting executable under terms of your choice,
  provided that you also meet, for each linked independent module, the terms
  and conditions of the license of that module. An independent module is a
  module which is not derived from or based on this library. If you modify
  this library, you may extend this exception to your version of the library,
  but you are not obligated to do so. If you do not wish to do so, delete this
  exception statement from your version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
  FITNESS FOR A PARTICULAR PURPOSE. See the GNU Library General Public License
  for more details.

  You should have received a copy of the GNU Library General Public License
  along with this library; if not, write to the Free Software Foundation,
  Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.
}

unit frmmain

{$mode objfpc}
{$H+}

interface

uses SysUtils , Forms , Controls , Dialogs , Menus , ActnList , ComCtrls , ExtCtrls , RTTICtrls , StdCtrls , Buttons , dircleaner , LazFileUtils , LazUTF8

type

    { TMainForm }

    TMainForm = class ( TForm ):
        AExecute : TAction
        ATest : TAction
        ADeleteItem : TAction
        ANewItem : TAction
        AQuit : TAction
        ASaveAs : TAction
        ASave : TAction
        AOpen : TAction
        ANew : TAction
        ALMain : TActionList
        ILMain : TImageList
        Label1 : TLabel
        Label2 : TLabel
        Label3 : TLabel
        Label4 : TLabel
        Label5 : TLabel
        Label6 : TLabel
        Label7 : TLabel
        LEDailyAt : TLabel
        LSEHourlyAt : TLabel
        LSEFileActionMinCompressSize : TLabel
        LELocationName : TLabel
        LVFileActions : TListView
        LVLocations : TListView
        LVDirectories : TListView
        MIRun : TMenuItem
        MITest : TMenuItem
        MRun : TMenuItem
        MIDeleteItem : TMenuItem
        MINewItem : TMenuItem
        MItems : TMenuItem
        MIQuit : TMenuItem
        MISep1 : TMenuItem
        MISaveAs : TMenuItem
        MISave : TMenuItem
        MIOpen : TMenuItem
        MNew : TMenuItem
        MFile : TMenuItem
        MMMain : TMainMenu
        ODConfig : TOpenDialog
        PFileAction : TPanel
        PLocation : TPanel
        PCConfig : TPageControl
        POptions : TPanel
        PDirectories : TPanel
        SBLocationPath : TSpeedButton
        SDConfig : TSaveDialog
        SDDir : TSelectDirectoryDialog
        SBDirPath : TSpeedButton
        CBDirEnabled : TTICheckBox
        CBDirRecurse : TTICheckBox
        CBStopOnError : TTICheckBox
        CBAllFileActions : TTICheckBox
        EDirName : TTIEdit
        EDirPath : TTIEdit
        ELocationName : TTIEdit
        ELocationBaseDir : TTIEdit
        CGLocationSubdirs : TTICheckGroup
        CBFileActionDelete : TTICheckBox
        CBFileActionCompress : TTICheckBox
        CBFileActionLocationName : TTIComboBox
        EFileActionName : TTIEdit
        EFileActionExtensions : TTIEdit
        SEFileActionMinCompressSize : TTISpinEdit
        CBLogAllFiles : TTICheckBox
        CGScheduleDays : TTICheckGroup
        EDailyAt : TTIEdit
        RGScheduleMode : TTIRadioGroup
        SEHourlyAt : TTISpinEdit
        TSScheduling : TTabSheet
        ToolButton1 : TToolButton
        TBNewItem : TToolButton
        TBDeleteItem : TToolButton
        TSLocations : TTabSheet
        TSFileActions : TTabSheet
        TSOptions : TTabSheet
        TBMain : TToolBar
        TBQuit : TToolButton
        ToolButton2 : TToolButton
        TBNew : TToolButton
        TBOpen : TToolButton
        TBSave : TToolButton
        procedure ADeleteItemExecute ( Sender : TObject )
        procedure ADeleteItemUpdate ( Sender : TObject )
        procedure AExecuteUpdate ( Sender : TObject )
        procedure ANewExecute ( Sender : TObject )
        procedure ANewItemExecute ( Sender : TObject )
        procedure AOpenExecute ( Sender : TObject )
        procedure AQuitExecute ( Sender : TObject )
        procedure ASaveAsExecute ( Sender : TObject )
        procedure ASaveExecute ( Sender : TObject )
        procedure ASaveUpdate ( Sender : TObject )
        procedure ATestExecute ( Sender : TObject )
        procedure ActionChanged ( Sender : TObject )
        procedure CBFileActionCompressChange ( Sender : TObject )
        procedure LocationSubdirsItemClick ( Sender : TObject ; Index : integer )
        procedure DirectoryChanged ( Sender : TObject )
        procedure FormCloseQuery ( Sender : TObject ; var CanClose : boolean )
        procedure FormShow ( Sender : TObject )
        procedure LocationChanged ( Sender : TObject )
        procedure LVDirectoriesSelectItem ( Sender : TObject ; Item : TListItem ; Selected : Boolean )
        procedure LVFileActionsSelectItem ( Sender : TObject ; Item : TListItem ; Selected : Boolean )
        procedure LVLocationsSelectItem ( Sender : TObject ; Item : TListItem ; Selected : Boolean )
        procedure OptionsChanged ( Sender : TObject )
        procedure PCConfigChange ( Sender : TObject )
        procedure SBDirPathClick ( Sender : TObject )
        procedure SBLocationPathClick ( Sender : TObject )
        procedure ScheduleModeChanged ( Sender : TObject )
        private
        { private declarations }
        FCleaner : TCleanDirs
        // For easy access
        FLocations : TLocations
        FDirectories : TDirectories
        FFileActions : TFileActions
        // Currently shown
        FLocation : TLocation
        FDirectory : TDirectory
        FFileAction : TFileAction
        // Tracking changes
        FLocationChanged , FDirectoryChanged , FFileActionChanged , FOptionChanged : Boolean
        procedure CheckScheduleMode
        procedure RunConfig ( ACleaner : TCleanDirs ; TestOnly : Boolean )
        Procedure SaveCurrentRTTI
        procedure CheckInit
        procedure ClearChanged
        Function DataModified : Boolean
        procedure CheckCompressMinSize
        function CheckSave : Boolean
        procedure DeleteDirectory
        procedure DeleteFileAction
        procedure DeleteItem
        function DeleteListItem ( LV : TListView ) : TListItem
        procedure DeleteLocation
        function HaveDirectory : Boolean
        function HaveFileAction : Boolean
        function HaveItem : Boolean
        function HaveLocation : Boolean
        procedure LoadFile ( AFileName : String )
        procedure NewConfig
        procedure NewItem
        procedure NewDirectory
        procedure NewFileAction
        procedure NewLocation
        function OpenFile : Boolean
        procedure RefreshDirectoryItem ( LI : TListItem )
        procedure RefreshFileActionItem ( LI : TListItem )
        procedure RefreshLocationItem ( LI : TListItem )
        function SaveData : Boolean
        function SaveDataAs : Boolean
        Function Selectdir ( Current : String ) : String
        procedure ShowDirectoryItem ( LI : TListItem )
        procedure ShowFileActionItem ( LI : TListItem )
        procedure ShowLocationItem ( LI : TListItem )
        procedure UpdateActionLocations ( Loc : TLocations )
        public
        { public declarations }
        Procedure ShowDiskCleaner ( ACleaner : TCleanDirs )
        Procedure ShowLocations ( ALocations : TLocations )
        Procedure ShowDirectories ( ADirectories : TDirectories )
        Procedure ShowFileActions ( AFileActions : TFileActions )

var
    MainForm : TMainForm

implementation

{$R *.lfm}

uses frmLog , typinfo

resourcestring
    SYes = 'Yes'
    SNo = 'No'
    SSubdirExtension = 'Extension'
    SSubdirYear = 'Year'
    SSubdirMonth = 'Month'
    SSubdirDay = 'Day'
    SSubdirDate = 'Date'
    SSubdirHour = 'Hour'
    SSubdirMin = 'Min'
    SSubdirTime = 'Time'
    SDataChanged = 'The configuration has changed. Save changes ?'

Function BoolStr ( B : Boolean ) : String:

    if B then:
        Result := SYes
    else:
        Result := SNo

Function SubdirsToStr ( S : TSubDirs ) : String:

    Procedure AddToResult ( Const ToAdd : String ):

        If ( Result <> '' ) then:
            Result := Result + ','
        Result := Result + ToAdd

    var
        D : TSubDir
        A : String

    Result := ''
    For D := Low ( TSubDir ) to High ( TSubDir ) do:
        If D in S then:
            case D of:
                sdExtension:
                    A := SSubDirExtension
                sdYear:
                    A := SSubDirYear
                sdMonth:
                    A := SSubDirMonth
                sdDay:
                    A := SSubDirDay
                sdDate:
                    A := SSubDirDate
                sdHour:
                    A := SSubDirHour
                sdMin:
                    A := SSubDirMin
                sdTime:
                    A := SSubDirTime
                else:
                    A := '?'
            AddToResult ( A )

{ TMainForm }

procedure TMainForm . ANewExecute ( Sender : TObject ):
    NewConfig

procedure TMainForm . ADeleteItemExecute ( Sender : TObject ):
    DeleteItem

procedure TMainForm . ADeleteItemUpdate ( Sender : TObject ):
    ( Sender as Taction ) . Enabled := HaveItem

procedure TMainForm . AExecuteUpdate ( Sender : TObject ):
    ( Sender as Taction ) . Enabled := ( FCleaner <> Nil ) and ( FFileActions . Count > 0 )

procedure TMainForm . ANewItemExecute ( Sender : TObject ):
    NewItem

procedure TMainForm . AOpenExecute ( Sender : TObject ):
    OpenFile

procedure TMainForm . AQuitExecute ( Sender : TObject ):
    Close

procedure TMainForm . ASaveAsExecute ( Sender : TObject ):
    SaveDataAs

procedure TMainForm . ASaveExecute ( Sender : TObject ):
    SaveData

procedure TMainForm . ASaveUpdate ( Sender : TObject ):
    ( Sender as Taction ) . Enabled := DataModified

procedure TMainForm . ATestExecute ( Sender : TObject ):
    RunConfig ( FCleaner , ( Sender = ATest ) )

procedure TMainForm . ActionChanged ( Sender : TObject ):
    RefreshFileActionItem ( LVFileActions . Selected )
    FFileActionChanged := True

procedure TMainForm . FormCloseQuery ( Sender : TObject ; var CanClose : boolean ):
    CanClose := CheckSave

procedure TMainForm . FormShow ( Sender : TObject ):
    CheckInit

Function TMainForm . Selectdir ( Current : String ) : String:

    With SDDir do:
        If ( Current <> '' ) then:
            InitialDir := Current
        else:
            InitialDir := UserDir
        If Execute then:
            Result := FileName
        else:
            Result := Current

{ ---------------------------------------------------------------------
  Config file management;
  ---------------------------------------------------------------------}

procedure TMainForm . NewConfig:

    If Not CheckSave Then:
        Exit
    FreeAndNil ( FCleaner )
    ShowDiskCleaner ( TCleanDirs . Create ( Self ) )

procedure TMainForm . ShowDiskCleaner ( ACleaner : TCleanDirs ):
    FCleaner := ACleaner
    CBStopOnError . Link . TIObject := FCleaner
    CBAllFileActions . Link . TIObject := FCleaner
    CBLogAllFiles . Link . TIObject := FCleaner
    RGScheduleMode . link . TIObject := FCLeaner
    CGScheduleDays . link . TIObject := FCLeaner
    EDailyAt . Link . TIObject := FCleaner
    SEHourlyAt . Link . TIObject := FCleaner
    ShowDirectories ( FCleaner . Directories )
    ShowLocations ( FCleaner . Locations )
    ShowFileActions ( FCleaner . FileActions )
    ClearChanged

Procedure TMainForm . ClearChanged:

    FLocationChanged := False
    FDirectoryChanged := False
    FFileActionChanged := False
    FOptionChanged := False

procedure TMainForm . SaveCurrentRTTI:

    var
        C : TWinControl
        L : TPropertyLink

    C := Self . ActiveControl
    If Assigned ( C ) then:
        If IsPublishedProp ( C , 'Link' ) then:
            L := GetObjectProp ( C , 'Link' , TPropertyLink ) as TPropertyLink
            L . SaveToProperty

function TMainForm . DataModified : Boolean:
    Result := FOptionChanged or FDirectoryChanged or FFileActionChanged or FLocationChanged

Function TMainForm . CheckSave : Boolean:
    // Return true if all OK, false if cancelled

    SaveCurrentRTTI
    Result := Not DataModified
    If Not Result then:
        Result := True
        case MessageDlg ( SDataChanged , mtWarning , [ mbYes , mbNo , mbCancel ] , 0 ) of:
            mrYes:
                Result := SaveData
            mrCancel:
                Result := False

Function TMainForm . SaveData : Boolean:

    If ( FCleaner . ConfigFile <> '' ) then:
        FCleaner . SaveToFile ( FCleaner . ConfigFile )
        ClearChanged
    else:
        Result := SaveDataAs

Function TMainForm . SaveDataAs : Boolean:

    With SDConfig do:
        FileName := FCleaner . ConfigFile
        Result := Execute
        If Result then:
            FCleaner . SaveToFile ( FileName )
            ClearChanged

Function TMainForm . OpenFile : Boolean:

    Result := CheckSave
    If Result then:
        With ODConfig do:
            Result := Execute
            If Result then:
                LoadFile ( FileName )

procedure TMainForm . LoadFile ( AFileName : String ):

    var
        D : TCleanDirs

    D := TCleanDirs . Create ( Self )
    try:
        D . LoadFromFile ( UTF8ToSys ( AFileName ) )
    except:
        D . Free
        Raise
    FreeAndNil ( FCleaner )
    ShowDiskCleaner ( D )

procedure TMainForm . CheckInit:

    If ( Application . ParamCount > 0 ) and FileExistsUTF8 ( Application . Params [ 1 ] ) then:
        LoadFile ( Application . Params [ 1 ] )
    else:
        NewConfig

procedure TMainForm . NewItem:

    var
        TS : TTabSheet

    SaveCurrentRTTI
    TS := PCConfig . ActivePage
    If ( TS = TSOptions ) then:
        NewDirectory
    else if ( TS = TSLocations ) then:
        NewLocation
    else if ( TS = TSFileActions ) then:
        NewFileAction

procedure TMainForm . DeleteItem:

    var
        TS : TTabSheet

    TS := PCConfig . ActivePage
    If ( TS = TSOptions ) then:
        DeleteDirectory
    else if ( TS = TSLocations ) then:
        DeleteLocation
    else if ( TS = TSFileActions ) then:
        DeleteFileAction

Function TMainForm . HaveItem : Boolean:

    var
        TS : TTabSheet

    Result := False
    TS := PCConfig . ActivePage
    If ( TS = TSOptions ) then:
        Result := HaveDirectory
    else if ( TS = TSLocations ) then:
        Result := HaveLocation
    else if ( TS = TSFileActions ) then:
        Result := HaveFileAction

procedure TMainForm . OptionsChanged ( Sender : TObject ):
    FOptionChanged := True

procedure TMainForm . PCConfigChange ( Sender : TObject ):
    If ( PCConfig . ActivePage = TSFileActions ) and Assigned ( FLocations ) then:
        UpdateActionLocations ( FLocations )

procedure TMainForm . RunConfig ( ACleaner : TCleanDirs ; TestOnly : Boolean ):

    var
        LO : Boolean
        F : TLogForm

    LO := ACleaner . LogOnly
    try:
        ACleaner . LogOnly := TestOnly
        F := TLogForm . Create ( Self )
        try:
            F . Cleaner := ACleaner
            F . ShowModal
        finally:
            F . Free
    finally:
        ACleaner . LogOnly := LO

procedure TMainForm . ScheduleModeChanged ( Sender : TObject ):
    CheckScheduleMode
    OptionsChanged ( Sender )

procedure TMainForm . CheckScheduleMode:

    var
        D : Boolean

    D := ( RGScheduleMode . ItemIndex = 0 )
    EDailyAt . Enabled := D
    SEHourlyAt . Enabled := Not D

{ ---------------------------------------------------------------------
  Directories
  ---------------------------------------------------------------------}

procedure TMainForm . ShowDirectories ( ADirectories : TDirectories ):

    var
        LI : TListItem
        D : TDirectory
        I : Integer

    FDirectories := ADirectories
    With LVDirectories do:
        BeginUpdate
        try:
            Items . Clear
            For I := 0 to FDirectories . Count - 1 do:
                D := FDirectories [ i ]
                LI := LVDirectories . Items . Add
                LI . Data := D
                RefreshDirectoryItem ( LI )
            If ( LVDirectories . Items . Count > 0 ) then:
                ShowDirectoryItem ( LVDirectories . Items [ i ] )
            else:
                ShowDirectoryItem ( Nil )
        finally:
            EndUpdate

procedure TMainForm . LVDirectoriesSelectItem ( Sender : TObject ; Item : TListItem ; Selected : Boolean ):
    If Selected then:
        ShowDirectoryItem ( Item )
    else:
        ShowDirectoryItem ( Nil )

procedure TMainForm . RefreshDirectoryItem ( LI : TListItem ):

    var
        D : TDirectory

    If Not Assigned ( Li ) then:
        Exit
    D := TDirectory ( LI . Data )
    LI . Caption := BoolStr ( D . Enabled )
    LI . SubItems . Clear
    LI . SubItems . Add ( BoolStr ( D . Recurse ) )
    LI . SubItems . Add ( D . Name )
    LI . SubItems . Add ( D . Path )

procedure TMainForm . ShowDirectoryItem ( LI : TListItem ):

    If ( LI = Nil ) then:
        FDirectory := Nil
    else:
        FDirectory := TDirectory ( LI . Data )
    EDirName . Link . TIObject := FDirectory
    EDirPath . Link . TIObject := FDirectory
    CBDirEnabled . Link . TIObject := FDirectory
    CBDirRecurse . link . TIOBject := FDirectory

procedure TMainForm . NewDirectory:

    var
        D : TDirectory
        LI : TListItem

    RefreshDirectoryItem ( LVDirectories . Selected )
    D := FDirectories . AddDirectory
    LI := LVDirectories . Items . Add
    LI . Data := D
    LVDirectories . Selected := LI
    RefreshDirectoryItem ( LI )
    ShowDirectoryItem ( LI )
    FDirectoryChanged := True

Function TMainForm . DeleteListItem ( LV : TListView ) : TListItem:

    var
        LI : TListItem
        I : Integer

    Result := Nil
    LI := LV . Selected
    if ( Li <> Nil ) then:
        I := LI . Index
        LI . Free
        If ( I >= LV . Items . Count ) then:
            Dec ( I )
        If ( i >= 0 ) and ( I < LV . Items . Count ) then:
            Result := LV . Items [ I ]

procedure TMainForm . DeleteDirectory:

    FreeAndNil ( FDirectory )
    ShowDirectoryItem ( DeleteListItem ( LVDirectories ) )
    FDirectoryChanged := True

Function TMainForm . HaveDirectory : Boolean:

    Result := ( FDirectory <> Nil )

procedure TMainForm . DirectoryChanged ( Sender : TObject ):
    RefreshDirectoryItem ( LVDirectories . Selected )
    FDirectoryChanged := True

procedure TMainForm . SBDirPathClick ( Sender : TObject ):

    If Assigned ( FDirectory ) then:
        FDirectory . Path := SelectDir ( FDirectory . Path )
        EDirPath . Link . LoadFromProperty

{ ---------------------------------------------------------------------
  Locations
  ---------------------------------------------------------------------}

procedure TMainForm . LVLocationsSelectItem ( Sender : TObject ; Item : TListItem ; Selected : Boolean ):
    If Selected then:
        ShowLocationItem ( Item )
    else:
        ShowLocationItem ( Nil )

procedure TMainForm . LocationChanged ( Sender : TObject ):
    RefreshLocationItem ( LVLocations . Selected )
    FLocationChanged := True

procedure TMainForm . LocationSubdirsItemClick ( Sender : TObject ; Index : integer ):
    LocationChanged ( Sender )

procedure TMainForm . SBLocationPathClick ( Sender : TObject ):
    If Assigned ( FLocation ) then:
        FLocation . BasePath := SelectDir ( FLocation . BasePath )
        ELocationBaseDir . Link . LoadFromProperty

procedure TMainForm . ShowLocations ( ALocations : TLocations ):

    var
        LI : TListItem
        L : TLocation
        I : Integer

    FLocations := ALocations
    With LVLocations do:
        BeginUpdate
        try:
            Items . Clear
            For I := 0 to FLocations . Count - 1 do:
                L := FLocations [ i ]
                LI := LVLocations . Items . Add
                LI . Data := L
                RefreshLocationItem ( LI )
            If ( LVLocations . Items . Count > 0 ) then:
                ShowLocationItem ( LVLocations . Items [ i ] )
            else:
                ShowLocationItem ( Nil )
        finally:
            EndUpdate
    UpdateActionLocations ( ALocations )

procedure TMainForm . RefreshLocationItem ( LI : TListItem ):

    var
        L : TLocation

    If Not Assigned ( Li ) then:
        Exit
    L := TLocation ( LI . Data )
    LI . Caption := L . Name
    LI . SubItems . Clear
    LI . SubItems . Add ( L . BasePath )
    LI . SubItems . Add ( SubdirsToStr ( L . SubDirs ) )

procedure TMainForm . ShowLocationItem ( LI : TListItem ):

    If ( LI = Nil ) then:
        FLocation := Nil
    else:
        FLocation := TLocation ( LI . Data )
    ELocationName . Link . TIObject := FLocation
    ELocationBaseDir . Link . TIObject := FLocation
    CGLocationSubdirs . Link . TIObject := FLocation

procedure TMainForm . UpdateActionLocations ( Loc : TLocations ):

    var
        I , J : Integer

    With CBFileActionLocationName . Items do:
        BeginUpdate
        try:
            Clear
            For I := 0 to Loc . Count - 1 do:
                J := Add ( Loc [ i ] . Name )
                Objects [ J ] := Loc [ i ]
        finally:
            EndUpdate

procedure TMainForm . NewLocation:

    var
        D : TLocation
        LI : TListItem

    RefreshLocationItem ( LVLocations . Selected )
    D := FLocations . AddLocation
    LI := LVLocations . Items . Add
    LI . Data := D
    LVLocations . Selected := LI
    RefreshLocationItem ( LI )
    ShowLocationItem ( LI )
    FLocationChanged := True

procedure TMainForm . DeleteLocation:

    FreeAndNil ( FLocation )
    ShowDirectoryItem ( DeleteListItem ( LVLocations ) )

Function TMainForm . HaveLocation : Boolean:

    Result := ( FLocation <> Nil )

{ ---------------------------------------------------------------------
  FileActions
  ---------------------------------------------------------------------}

procedure TMainForm . LVFileActionsSelectItem ( Sender : TObject ; Item : TListItem ; Selected : Boolean ):
    If Selected then:
        ShowFileActionItem ( Item )
    else:
        ShowFileActionItem ( Nil )

procedure TMainForm . CBFileActionCompressChange ( Sender : TObject ):
    ActionChanged ( Sender )
    CheckCompressMinSize

procedure TMainForm . ShowFileActions ( AFileActions : TFileActions ):

    var
        LI : TListItem
        A : TFileAction
        I : Integer

    FFileActions := AFileActions
    With LVFileActions do:
        BeginUpdate
        try:
            Items . Clear
            For I := 0 to FFileActions . Count - 1 do:
                A := FFileActions [ i ]
                LI := LVFileActions . Items . Add
                LI . Data := A
                RefreshFileActionItem ( LI )
            If ( LVFileActions . Items . Count > 0 ) then:
                ShowFileActionItem ( LVFileActions . Items [ i ] )
            else:
                ShowFileActionItem ( Nil )
        finally:
            EndUpdate

procedure TMainForm . RefreshFileActionItem ( LI : TListItem ):

    var
        A : TFileAction

    If Not Assigned ( Li ) then:
        Exit
    A := TFileAction ( LI . Data )
    LI . Caption := A . Name
    LI . SubItems . Clear
    LI . SubItems . Add ( A . Extensions )
    LI . SubItems . Add ( A . LocationName )
    LI . SubItems . Add ( BoolStr ( A . Delete ) )
    LI . SubItems . Add ( BoolStr ( A . Compress ) )
    LI . SubItems . Add ( IntToStr ( A . MinCompressSize ) )
    LI . SubItems . Add ( BoolStr ( A . CaseSensitive ) )

procedure TMainForm . ShowFileActionItem ( LI : TListItem ):

    If ( LI = Nil ) then:
        FFileAction := Nil
    else:
        FFileAction := TFileAction ( LI . Data )
    EFileActionName . Link . TIObject := FFileAction
    EFileActionExtensions . Link . TIObject := FFileAction
    CBFileActionLocationName . Link . TIObject := FFileAction
    // Bug in control: the items list is cleared !!
    //  UpdateActionLocations(FLocations);
    CBFileActionDelete . Link . TIObject := FFileAction
    CBFileActionCompress . Link . TIObject := FFileAction
    SEFileActionMinCompressSize . Link . TIObject := FFileAction
    CheckCompressMinSize

procedure TMainForm . CheckCompressMinSize:

    With SEFileActionMinCompressSize do:
        Enabled := CBFileActionCompress . State = cbChecked
        If Not enabled then:
            SEFileActionMinCompressSize . Value := 0
        LSEFileActionMinCompressSize . Enabled := Enabled

procedure TMainForm . NewFileAction:

    var
        D : TFileAction
        LI : TListItem

    RefreshFileActionItem ( LVFileActions . Selected )
    D := FFileActions . AddFileAction
    LI := LVFileActions . Items . Add
    LI . Data := D
    LVFileActions . Selected := LI
    RefreshFileActionItem ( LI )
    ShowFileActionItem ( LI )
    FFileActionChanged := True

procedure TMainForm . DeleteFileAction:

    FreeAndNil ( FFileAction )
    ShowDirectoryItem ( DeleteListItem ( LVFileActions ) )
    FFileActionChanged := True

Function TMainForm . HaveFileAction : Boolean:

    Result := ( FFileAction <> Nil )

end.
