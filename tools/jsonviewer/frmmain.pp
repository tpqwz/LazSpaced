{ JSON data viewer main form

  Copyright (C) 2010 Michael Van Canneyt michael@freepascal.org

  This source is free software; you can redistribute it and/or modify it under
  the terms of the GNU General Public License as published by the Free
  Software Foundation; either version 2 of the License, or (at your option)
  any later version.

  This code is distributed in the hope that it will be useful, but WITHOUT ANY
  WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE.  See the GNU General Public License for more
  details.

  A copy of the GNU General Public License is available on the World Wide Web
  at <http://www.gnu.org/copyleft/gpl.html>. You can also obtain it by writing
  to the Free Software Foundation, Inc., 51 Franklin Street - Fifth Floor,
  Boston, MA 02110-1335, USA.
}

unit frmmain

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , TypInfo , fpJSON , jsonscanner , JSONParser , frarest , ExtCtrls , LCLType , clipbrd , Forms , Controls , Dialogs , ActnList , Menus , ComCtrls , IniPropStorage , PropertyStorage , DefaultTranslator , SynEdit , SynHighlighterJScript

type

    { TMainForm }

    { TJSONTab }
    TViewerOptions = Class ( TObject ):
        FOptions : TJSONOptions
        FQuoteStrings , FSortObjectMembers , FCompact , FNewObject , FShowRest , FSaveFormatted : Boolean

    TJSONTab = Class ( TTabsheet ):
        private
        FCurrentFind : TTreeNode
        FDocNo : Integer
        FFileName : String
        FIsRequestResult : Boolean
        FJSONData : TJSONData
        FModified : Boolean
        FOptions : TViewerOptions
        FTreeView : TTreeview
        FPageControl : TPageControl
        FSyn : TSynEdit
        procedure DoTabChange ( Sender : TObject )
        procedure JSONFromPreview
        procedure SetCurrentFind ( AValue : TTreeNode )
        procedure SetDocNo ( AValue : Integer )
        procedure SetFileName ( AValue : String )
        procedure SetIsRequestResult ( AValue : Boolean )
        procedure SetJSONData ( AValue : TJSONData )
        procedure SetModified ( AValue : Boolean )
        protected
        procedure CreatePageControl; virtual;
        Procedure SetCaption; virtual;
        public
        Constructor Create ( AOwner : TComponent ); override;
        Destructor Destroy; override;
        procedure ShowJSONData ( AParent : TTreeNode ; Data : TJSONData )
        procedure ShowJSONDocument
        Procedure ShowJSONDocumentText
        Property FileName : String read FFileName Write SetFileName
        Property TVJSON : TTreeview Read FTreeView
        // We own JSON
        Property Root : TJSONData Read FJSONData Write SetJSONData
        Property CurrentFind : TTreeNode Read FCurrentFind Write SetCurrentFind
        Property Modified : Boolean Read FModified Write SetModified
        Property DocNo : Integer Read FDocNo Write SetDocNo
        Property IsRequestResult : Boolean Read FIsRequestResult Write SetIsRequestResult
        // Just a reference
        Property Options : TViewerOptions Read FOptions Write FOptions

    TMainForm = class ( TForm ):
        ACopy : TAction
        AClose : TAction
        ACreateCode : TAction
        AAddToFavourites : TAction
        AFindNext : TAction
        AFind : TAction
        AExpandCurrentContainer : TAction
        AExpandAll : TAction
        APasteAsDocument : TAction
        APaste : TAction
        ACut : TAction
        ADeleteValue : TAction
        ANewBooleanValue : TAction
        ANewNullValue : TAction
        ANewNumberValue : TAction
        ANewStringValue : TAction
        ANewObject : TAction
        ANewArray : TAction
        AQuit : TAction
        ASaveAs : TAction
        ASave : TAction
        AOpen : TAction
        ANew : TAction
        ALJSON : TActionList
        FDJSON : TFindDialog
        ILJSON : TImageList
        MEDit : TMenuItem
        MenuItem10 : TMenuItem
        MenuItem11 : TMenuItem
        MenuItem12 : TMenuItem
        MenuItem13 : TMenuItem
        MenuItem14 : TMenuItem
        MenuItem15 : TMenuItem
        MIShowRest : TMenuItem
        MISaveFormatted : TMenuItem
        MSepFavourites : TMenuItem
        MFavourites : TMenuItem
        MIGenCode : TMenuItem
        MenuItem2 : TMenuItem
        MenuItem3 : TMenuItem
        MenuItem4 : TMenuItem
        MenuItem5 : TMenuItem
        MenuItem6 : TMenuItem
        MenuItem7 : TMenuItem
        MenuItem9 : TMenuItem
        MIQuoteStrings : TMenuItem
        MIAllowTrailingComma : TMenuItem
        MIAllowComments : TMenuItem
        MICompact : TMenuItem
        MIFInd : TMenuItem
        MIExpandCurrent : TMenuItem
        MIExpandAll : TMenuItem
        MIPasteAsDocument : TMenuItem
        MIpaste : TMenuItem
        MICut : TMenuItem
        MICopy : TMenuItem
        MISortMembers : TMenuItem
        MenuItem8 : TMenuItem
        MIDelete : TMenuItem
        PCJSON : TPageControl
        PMTreeView : TPopupMenu
        PSMain : TIniPropStorage
        MenuItem1 : TMenuItem
        MINewNull : TMenuItem
        MINewNumber : TMenuItem
        MINewBoolean : TMenuItem
        MINewString : TMenuItem
        MINewArray : TMenuItem
        MINewObject : TMenuItem
        MIdocument : TMenuItem
        MIStrict : TMenuItem
        MOptions : TMenuItem
        MIInsert : TMenuItem
        MIQuit : TMenuItem
        MISaveAs : TMenuItem
        MISave : TMenuItem
        MIOpen : TMenuItem
        MINew : TMenuItem
        MFile : TMenuItem
        MMJSON : TMainMenu
        ODJSON : TOpenDialog
        SDJSON : TSaveDialog
        SynJScriptSyn1 : TSynJScriptSyn
        TBJSON : TToolBar
        TBNew : TToolButton
        TBNewButton : TToolButton
        TBOpen : TToolButton
        TBSave : TToolButton
        ToolButton1 : TToolButton
        tbDeleteValue : TToolButton
        ToolButton3 : TToolButton
        ToolButton4 : TToolButton
        TBNEwNull : TToolButton
        TBNewBoolean : TToolButton
        TBNewNumber : TToolButton
        TBNewString : TToolButton
        TBNewArray : TToolButton
        ToolButton5 : TToolButton
        TBShowRest : TToolButton
        procedure AAddToFavouritesExecute ( Sender : TObject )
        procedure AAddToFavouritesUpdate ( Sender : TObject )
        procedure ACloseExecute ( Sender : TObject )
        procedure ACloseUpdate ( Sender : TObject )
        procedure ACopyExecute ( Sender : TObject )
        procedure ACopyUpdate ( Sender : TObject )
        procedure ACreateCodeExecute ( Sender : TObject )
        procedure ACreateCodeUpdate ( Sender : TObject )
        procedure ACutExecute ( Sender : TObject )
        procedure ACutUpdate ( Sender : TObject )
        procedure ADeleteValueExecute ( Sender : TObject )
        procedure ADeleteValueUpdate ( Sender : TObject )
        procedure AExpandAllExecute ( Sender : TObject )
        procedure AExpandAllUpdate ( Sender : TObject )
        procedure AExpandCurrentContainerExecute ( Sender : TObject )
        procedure AExpandCurrentContainerUpdate ( Sender : TObject )
        procedure AFindExecute ( Sender : TObject )
        procedure AFindNextExecute ( Sender : TObject )
        procedure AFindNextUpdate ( Sender : TObject )
        procedure ANewArrayExecute ( Sender : TObject )
        procedure ANewBooleanValueExecute ( Sender : TObject )
        procedure ANewNullValueExecute ( Sender : TObject )
        procedure ANewNumberValueExecute ( Sender : TObject )
        procedure ANewObjectExecute ( Sender : TObject )
        procedure ANewStringValueExecute ( Sender : TObject )
        procedure APasteAsDocumentExecute ( Sender : TObject )
        procedure APasteExecute ( Sender : TObject )
        procedure APasteUpdate ( Sender : TObject )
        procedure AQuitExecute ( Sender : TObject )
        procedure ASaveExecute ( Sender : TObject )
        procedure ContainerAvailable ( Sender : TObject )
        procedure ANewExecute ( Sender : TObject )
        procedure AOpenExecute ( Sender : TObject )
        procedure FDJSONFind ( Sender : TObject )
        procedure FormClose ( Sender : TObject ; var CloseAction : TCloseAction )
        procedure FormCloseQuery ( Sender : TObject ; var CanClose : boolean )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure FormShow ( Sender : TObject )
        procedure HaveData ( Sender : TObject )
        procedure MIAllowTrailingCommaClick ( Sender : TObject )
        procedure MIAllowCommentsClick ( Sender : TObject )
        procedure MICompactClick ( Sender : TObject )
        procedure MIdocumentClick ( Sender : TObject )
        procedure MIQuoteStringsClick ( Sender : TObject )
        procedure MISaveFormattedClick ( Sender : TObject )
        procedure MIShowRestClick ( Sender : TObject )
        procedure MISortMembersClick ( Sender : TObject )
        procedure MIStrictClick ( Sender : TObject )
        procedure PCJSONCloseTabClicked ( Sender : TObject )
        procedure PSMainStoredValues0Restore ( Sender : TStoredValue ; var Value : TStoredType )
        procedure PSMainStoredValues1Restore ( Sender : TStoredValue ; var Value : TStoredType )
        procedure PSMainStoredValues2Restore ( Sender : TStoredValue ; var Value : TStoredType )
        procedure PSMainStoredValues3Restore ( Sender : TStoredValue ; var Value : TStoredType )
        procedure PSMainStoredValues6Restore ( Sender : TStoredValue ; var Value : TStoredType )
        procedure PSMainStoredValues7Restore ( Sender : TStoredValue ; var Value : TStoredType )
        procedure PSMainStoredValues8Restore ( Sender : TStoredValue ; var Value : TStoredType )
        procedure PSMainStoredValues9Restore ( Sender : TStoredValue ; var Value : TStoredType )
        procedure TBShowRestClick ( Sender : TObject )
        procedure TVJSONEdited ( Sender : TObject ; Node : TTreeNode ; var S : string )
        procedure TVJSONEditing ( Sender : TObject ; Node : TTreeNode ; var AllowEdit : Boolean )
        private
        FFavouritesFileName : String
        FOptions : TViewerOptions
        PRest : TPanel
        FRest : TRestFrame
        FSplitter : TSplitter
        FRestPanelHeight : Integer
        procedure BuildFavourites
        function CheckClose ( T : TJSONTab ) : Boolean
        procedure CloseCurrent
        procedure DoFavouriteClick ( Sender : TObject )
        procedure DoRebuildFavourites ( Sender : TObject )
        procedure GetCurrentJSON ( Sender : TObject ; Stream : TStream )
        function GetDocNo : Integer
        procedure ShowRequestJSON ( Sender : TObject ; Stream : TStream )
        Procedure ShowRestpanel
        Procedure HideRestPanel
        function GetCurrentFind : TTreeNode
        function GetCurrenTJSONTab : TJSONTab
        function GetCurrentRoot : TJSONData
        function GetTVJSON : TTreeView
        procedure setCurrentFind ( AValue : TTreeNode )
        procedure AddDataToContainer ( const AMemberName : String ; D : TJSONData )
        procedure CopyCurrentData
        procedure DeleteCurrentValue
        function FindNode ( Start : TTreeNode ; const AText : String ; CaseInsensitive : Boolean ; WholeWord : Boolean ) : TTreeNode
        function GetNextSearchNode ( Anode : TTreeNode ) : TTreeNode
        procedure Modify
        Function NewJSONTab : TJSONTab
        procedure AddNewValue ( AType : TJSONType )
        function CurrentNode : TTreeNode
        function CurrentNodeType : TJSONType
        function CurrentData : TJSONData
        function CurrentContainerNode : TTreeNode
        function CurrentContainertype : TJSONtype
        Function CurrentContainer : TJSONData
        function FindContainerNode ( AStart : TTreeNode ) : TTreeNode
        function GetSaveFileName ( Force : Boolean ) : String
        function IsContainerNode ( ANode : TTreeNode ) : Boolean
        Function NewDocument : TJSONTab
        procedure OpenFile ( const AFileName : String )
        procedure PasteJSON ( DoClear : Boolean )
        procedure SaveToFile ( const AFileName : string )
        procedure SetCaption
        procedure ShowJSONDocument
        procedure ToggleOption ( O : TJSONOption ; Enable : Boolean )
        Property CurrentJSONTab : TJSONTab Read GetCurrenTJSONTab
        Property CurrentFind : TTreeNode Read GetCurrentFind Write setCurrentFind
        Property CurrentRoot : TJSONData Read GetCurrentRoot
        Property TVJSON : TTreeView Read GetTVJSON
        public

var
    MainForm : TMainForm

implementation

uses SynEditTypes , SynEditKeyCmds , frmcreatecode , msgjsonviewer , frmNewBoolean , frmNewINteger , frmNewString

{$R *.lfm}
const
    //      jtUnknown, jtNumber, jtString, jtBoolean, jtNull, jtArray, jtObject
    ImageTypeMap : Array [ TJSONtype ] of Integer = ( - 1 , 8 , 9 , 7 , 6 , 5 , 4 )
    JSONTypeNames : Array [ TJSONtype ] of string = ( 'Unknown' , 'Number' , 'String' , 'Boolean' , 'Null' , 'Array' , 'Object' )

    { TJSONTab }

procedure TJSONTab . SetJSONData ( AValue : TJSONData ):
    if ( FJSONData = AValue ) then:
        Exit
    FreeAndNil ( FJSONData )
    FJSONData := AValue
    Modified := True
    ShowJSONDocument

procedure TJSONTab . SetModified ( AValue : Boolean ):
    if FModified = AValue then:
        Exit
    FModified := AValue
    SetCaption

procedure TJSONTab . SetFileName ( AValue : String ):
    if FFileName = AValue then:
        Exit
    FFileName := AValue
    SetCaption

procedure TJSONTab . SetIsRequestResult ( AValue : Boolean ):
    if FIsRequestResult = AValue then:
        Exit
    FIsRequestResult := AValue
    SetCaption

procedure TJSONTab . SetCurrentFind ( AValue : TTreeNode ):
    if FCurrentFind = AValue then:
        Exit
    FCurrentFind := AValue

procedure TJSONTab . SetDocNo ( AValue : Integer ):
    if FDocNo = AValue then:
        Exit
    FDocNo := AValue
    SetCaption

procedure TJSONTab . DoTabChange ( Sender : TObject ):
    If ( ( Sender as TPageControl ) . ActivePageIndex = 1 ) then:
        ShowJSONDocumentText
    else:
        JSONFromPreview

constructor TJSONTab . Create ( AOwner : TComponent ):

    inherited Create ( AOwner )
    CreatePageControl

Procedure TJSONTab . CreatePageControl:

    var
        TS : TTabSheet

    FPageControl := TPageControl . Create ( Self . Owner )
    FPageControl . Parent := Self
    FPageControl . Align := alClient
    FPageControl . TabPosition := tpBottom
    FPageControl . OnChange := @ DoTabChange
    // Visual
    TS := TTabsheet . Create ( Self . Owner )
    TS . Caption := STabCaptionVisual
    TS . Parent := FPageControl
    FTreeView := TTreeview . Create ( Self . Owner )
    FTreeView . Parent := TS
    FTreeView . Options := [ tvoAutoItemHeight , tvoKeepCollapsedNodes , tvoRightClickSelect , tvoShowButtons , tvoShowLines , tvoShowRoot , tvoToolTips , tvoThemedDraw ]
    FTreeView . Align := alClient
    // Raw
    TS := TTabsheet . Create ( Self . Owner )
    TS . Caption := STabCaptionRaw
    TS . Parent := FPageControl
    FSyn := TSynEdit . Create ( Self . Owner )
    FSyn . Parent := TS
    FSyn . align := alClient
    FSyn . Options := FSyn . Options + [ eoPersistentCaret ]
    FSyn . Highlighter := MainForm . SynJScriptSyn1
    FSyn . Highlighter . Enabled := True

    SetCaption

destructor TJSONTab . Destroy:
    FreeAndNil ( FJSONData )
    inherited Destroy

procedure TJSONTab . SetCaption:

    var
        S : String

    S := ExtractFileName ( FFileName )
    if S = '' then:
        if IsRequestResult then:
            S := Format ( 'Request %d result' , [ docNo ] )
        else:
            S := Format ( 'New file %d' , [ docNo ] )
    if Modified then:
        S := S + ' *'
    Caption := S

{ TMainForm }
procedure TMainForm . ToggleOption ( O : TJSONOption ; Enable : Boolean ):
    var
        S : String
    if Enable then:
        Include ( FOptions . Foptions , O )
    else:
        Exclude ( FOptions . Foptions , O )
    S := GetEnumName ( TypeInfo ( TJSONOption ) , Ord ( O ) )
    Delete ( S , 1 , 2 )
    PSMain . StoredValue [ S ] := IntToStr ( Ord ( Enable ) )

procedure TMainForm . MIStrictClick ( Sender : TObject ):
    ToggleOption ( joStrict , ( Sender as TMenuItem ) . Checked )

procedure TMainForm . PCJSONCloseTabClicked ( Sender : TObject ):
    if CheckClose ( Sender as TJSONTab ) then:
        Application . ReleaseComponent ( Sender as TJSONTab )

procedure TMainForm . PSMainStoredValues0Restore ( Sender : TStoredValue ; var Value : TStoredType ):

    var
        S : String
        o : integer
        JO : TJSONOption
    S := Sender . Name
    O := GetEnumValue ( TypeInfo ( TJSONOption ) , 'jo' + S )
    if O <> - 1 then:
        JO := TJSONOption ( O )
        if StrToIntDef ( Value , 0 ) = 1 then:
            Include ( FOptions . Foptions , JO )
        else:
            Exclude ( FOptions . Foptions , JO )

procedure TMainForm . PSMainStoredValues1Restore ( Sender : TStoredValue ; var Value : TStoredType ):
    FOptions . FNewObject := StrToIntDef ( Value , 0 ) = 1

procedure TMainForm . PSMainStoredValues2Restore ( Sender : TStoredValue ; var Value : TStoredType ):
    FOptions . FSortObjectMembers := StrToIntDef ( Value , 0 ) = 1

procedure TMainForm . PSMainStoredValues3Restore ( Sender : TStoredValue ; var Value : TStoredType ):
    FOptions . FCompact := StrToIntDef ( Value , 0 ) = 1

procedure TMainForm . PSMainStoredValues6Restore ( Sender : TStoredValue ; var Value : TStoredType ):
    FOptions . FQuoteStrings := StrToIntDef ( Value , 0 ) = 1

procedure TMainForm . PSMainStoredValues7Restore ( Sender : TStoredValue ; var Value : TStoredType ):
    FRestPanelHeight := StrToIntDef ( Value , 0 )

procedure TMainForm . PSMainStoredValues8Restore ( Sender : TStoredValue ; var Value : TStoredType ):
    FOptions . FSaveFormatted := StrToIntDef ( Value , 0 ) = 1

procedure TMainForm . PSMainStoredValues9Restore ( Sender : TStoredValue ; var Value : TStoredType ):
    FOptions . FShowRest := StrToIntDef ( Value , 0 ) = 1
    if FOptions . FShowRest then:
        MIShowRest . Checked := True
        TBShowRest . Down := True
        TBShowRestClick ( Self )

procedure TMainForm . TBShowRestClick ( Sender : TObject ):
    if TBShowRest . Down then:
        ShowRestPanel
    else:
        HideRestPanel
    MIShowRest . Checked := TBShowRest . Down
    PSMain . StoredValue [ 'ShowRest' ] := IntToStr ( Ord ( TBShowRest . Down ) )

procedure TMainForm . TVJSONEdited ( Sender : TObject ; Node : TTreeNode ; var S : string ):

    var
        D : TJSONData
        O : TJSONObject
        L , I : Integer

    D := CurrentData
    If ( Node . Data = Nil ) then:
        // Member name change
        O := CurrentContainer as TJSONObject
        I := O . IndexOfName ( S )
        If ( I = - 1 ) then:
            I := O . IndexOf ( D )
            O . Extract ( I )
            O . Add ( S , D )
        else:
            if ( O . Items [ i ] <> D ) then:
                ShowMessage ( Format ( SDuplicateMemberName , [ S ] ) )
                S := O . Names [ I ]
    else:
        // value change
        try:
            L := Length ( S )
            if FOptions . FQuoteStrings and ( L >= 2 ) and ( S [ 1 ] = '"' ) and ( S [ L ] = '"' ) then:
                D . AsString := Copy ( S , 2 , L - 2 )
            else:
                D . AsString := S
        except:
            ShowMessage ( Format ( SErrInvalidValue , [ S ] ) )
            S := D . AsString
    Modify

procedure TMainForm . TVJSONEditing ( Sender : TObject ; Node : TTreeNode ; var AllowEdit : Boolean ):

    if ( Node . Data = Nil ) then:
        // Label node. Allow member name change for objects
        AllowEdit := ( CurrentContainerType = jtObject )
    else:
        // value node. Allow change for simple not null values
        AllowEdit := Not ( CurrentNodeType in [ jtNull , jtArray , jtObject ] )
    // compact mode is for viewing only. Editing does not work.
    if FOptions . FCompact then:
        AllowEdit := false

function TMainForm . GetCurrentFind : TTreeNode:

    var
        T : TJSONTab

    T := CurrentJSONTab
    If Assigned ( T ) then:
        Result := T . CurrentFind
    else:
        Result := Nil

function TMainForm . GetCurrenTJSONTab : TJSONTab:
    if PCJSON . ActivePage is TJSONTab then:
        Result := PCJSON . ActivePage as TJSONTab
    else:
        Result := Nil

function TMainForm . GetCurrentRoot : TJSONData:
    var
        T : TJSONTab

    T := GetCurrenTJSONTab
    if T = Nil then:
        Result := nil
    else:
        Result := T . Root

function TMainForm . GetTVJSON : TTreeView:

    var
        T : TJSONTab

    T := GetCurrenTJSONTab
    if T = Nil then:
        Result := nil
    else:
        Result := T . TVJSON

procedure TMainForm . setCurrentFind ( AValue : TTreeNode ):

    var
        T : TJSONTab

    T := CurrentJSONTab
    If Assigned ( T ) and ( AValue . TreeView = T . TVJSON ) then:
        T . CurrentFind := aValue

procedure TMainForm . Modify:
    SetCaption

function TMainForm . GetDocNo : Integer:

    var
        I , DC : Integer

    DC := 1
    For I := 0 to PCJSON . PageCount - 1 do:
        If ( PCJSON . Pages [ i ] is TJSONTab ) and ( TJSONTab ( PCJSON . Pages [ i ] ) . FileName = '' ) then:
            Inc ( DC )
    Result := DC

function TMainForm . NewJSONTab : TJSONTab:

    var
        DC : Integer

    DC := GetDocNo
    Result := TJSONTab . Create ( Self )
    Result . PageControl := PCJSON
    Result . TVJSON . PopupMenu := PMTreeView
    Result . TVJSON . Images := ILJSON
    Result . TVJSON . OnEdited := @ TVJSONEdited
    Result . TVJSON . OnEditing := @ TVJSONEditing
    Result . Options := FOptions
    Result . DocNo := DC
    Result . FileName := ''
    Result . ImageIndex := 16

procedure TMainForm . SetCaption:

    var
        FN : String

    If ( CurrentJSONTab = Nil ) or ( CurrentJSONTab . FileName = '' ) then:
        FN := SEmpty
    else:
        FN := CurrentJSONTab . FileName
    If CurrentJSONTab . Modified then:
        FN := FN + ' *'
    Caption := SCaption + ' [' + FN + ']'

procedure TMainForm . ANewExecute ( Sender : TObject ):
    var
        Tab : TJSONTab
    Tab := NewDocument
    If FOptions . FNewObject then:
        Tab . Root := TJSONObject . Create

function TMainForm . NewDocument : TJSONTab:

    Result := NewJSONTab
    PCJSON . ActivePage := Result
    {  FreeAndNil(FRoot);
  If FNewObject then
    FRoot:=TJSONObject.Create;
  ShowJSONDocument;
  FFileName:='';
  SetCaption;}

procedure TMainForm . ContainerAvailable ( Sender : TObject ):

    ( Sender as Taction ) . Enabled := Assigned ( TVJSON ) and ( ( TVJSON . Items . Count = 0 ) or ( Nil <> CurrentContainer ) )

procedure TMainForm . ASaveExecute ( Sender : TObject ):

    var
        S : String

    S := GetSaveFileName ( Sender = ASaveAs )
    If ( S <> '' ) then:
        SaveToFile ( S )

procedure TMainForm . AQuitExecute ( Sender : TObject ):
    Close

procedure TMainForm . ANewNullValueExecute ( Sender : TObject ):
    AddNewValue ( jtNull )

procedure TMainForm . ANewArrayExecute ( Sender : TObject ):
    AddNewValue ( jtArray )

procedure TMainForm . ADeleteValueUpdate ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := ( CurrentNodeType <> jtUnknown )

procedure TMainForm . AExpandAllExecute ( Sender : TObject ):
    With TVJSON do:
        if ( Items . Count > 0 ) then:
            Items [ 0 ] . Expand ( True )

procedure TMainForm . AExpandAllUpdate ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := Assigned ( CurrentJSONTab ) and Assigned ( CurrentJSONTab . Root )

procedure TMainForm . AExpandCurrentContainerExecute ( Sender : TObject ):

    var
        N : TTreeNode

    N := CurrentContainerNode
    If Assigned ( N ) then:
        N . Expand ( True )

procedure TMainForm . AExpandCurrentContainerUpdate ( Sender : TObject ):
    ( Sender as TACtion ) . Enabled := ( CurrentContainerType <> jtUnknown )

procedure TMainForm . AFindExecute ( Sender : TObject ):
    With FDJSON do:
        Execute

procedure TMainForm . AFindNextExecute ( Sender : TObject ):
    FDJSONFind ( Sender )

procedure TMainForm . AFindNextUpdate ( Sender : TObject ):
    ( Sender as TAction ) . ENabled := Assigned ( CurrentJSONTab ) and ( CurrentJSONTab . CurrentFind <> Nil )

procedure TMainForm . ADeleteValueExecute ( Sender : TObject ):

    DeleteCurrentValue

procedure TMainForm . DeleteCurrentValue:

    var
        PN : TTreeNode
        P , D : TJSONData

    D := CurrentData
    If ( CurrentContainerNode = CurrentNode ) then:
        PN := FindContainerNode ( CurrentNode . Parent )
    else:
        PN := CurrentContainerNode
    If ( PN = Nil ) then:
        CurrentJSONTab . Root := Nil
    else:
        P := TJSONData ( PN . Data )
        If P . JSONType = jtArray then:
            TJSONArray ( P ) . Remove ( D )
        else if P . JSONType = jtObject then:
            TJSONObject ( P ) . Remove ( D )
        PN := PN . Parent
        If PN <> Nil then:
            PN . DeleteChildren
            CurrentJSONTab . ShowJSONData ( PN , P )
        else:
            CurrentJSONTab . ShowJSONDocument
    Modify

procedure TMainForm . ACopyUpdate ( Sender : TObject ):
    ( Sender as Taction ) . Enabled := Assigned ( CurrentData )

procedure TMainForm . ACreateCodeExecute ( Sender : TObject ):
    CreateCodeFromJSON ( CurrentRoot )

procedure TMainForm . ACreateCodeUpdate ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := Assigned ( CurrentRoot )

procedure TMainForm . ACutExecute ( Sender : TObject ):
    CopyCurrentData
    DeleteCurrentValue

procedure TMainForm . ACopyExecute ( Sender : TObject ):
    CopyCurrentData

procedure TMainForm . ACloseUpdate ( Sender : TObject ):

    ( Sender as TAction ) . Enabled := Assigned ( CurrentJSONTab )

procedure TMainForm . ACloseExecute ( Sender : TObject ):

    CloseCurrent

procedure TMainForm . AAddToFavouritesUpdate ( Sender : TObject ):

    ( Sender as TAction ) . Enabled := Assigned ( FRest ) and ( FRest . HaveFavouriteData )

procedure TMainForm . AAddToFavouritesExecute ( Sender : TObject ):

    if Assigned ( FRest ) then:
        FRest . AddtoFavourites

procedure TMainForm . CloseCurrent:

    var
        T : TJSONTab

    T := CurrentJSONTab
    if CheckClose ( t ) then:
        T . Free

procedure TMainForm . GetCurrentJSON ( Sender : TObject ; Stream : TStream ):

    var
        S : TJSONStringType

    if Assigned ( CurrentData ) then:
        S := CurrentData . FormatJSON ( )
        Stream . WriteBuffer ( S [ 1 ] , Length ( S ) )

procedure TMainForm . ShowRequestJSON ( Sender : TObject ; Stream : TStream ):

    var
        D : TJSONData
        DC : Integer

    Stream . Position := 0
    D := GetJSON ( Stream )
    DC := GetDocNo
    With NewDocument do:
        Root := D
        IsRequestResult := True
        DocNo := DC

procedure TMainForm . ShowRestpanel:

    if Assigned ( PRest ) then:
        PRest . Visible := True
        FSplitter . Visible := True
        Exit
    PRest := TPanel . Create ( Self )
    FRest := TRestFrame . Create ( self )
    PRest . BevelInner := bvNone
    PRest . BevelOuter := bvNone
    PRest . Top := TBJSON . Top + TBJSON . Height + 3
    if FRestPanelHeight > 0 then:
        PRest . Height := FRestPanelHeight
    else:
        PRest . Height := FRest . Height + 1
    PRest . Parent := Self
    PRest . Align := alTop
    FSplitter := TSplitter . Create ( Self )
    FSplitter . Align := alTop
    FSplitter . Top := PRest . Top + PRest . Height + 3
    FSplitter . Parent := Self
    FRest . Parent := PRest
    FRest . Align := alClient
    FRest . OnSendContent := @ GetCurrentJSON
    FRest . OnContentReceived := @ ShowRequestJSON
    FRest . OnFavouritesChanged := @ DoRebuildFavourites
    if FileExists ( FFavouritesFileName ) then:
        FRest . LoadFavourites ( FFavouritesFileName )
    MFavourites . Visible := True

procedure TMainForm . HideRestPanel:

    if not Assigned ( PRest ) then:
        Exit
    PRest . Visible := False
    FSplitter . Visible := False
    MFavourites . Visible := False

Function TMainForm . CheckClose ( T : TJSONTab ) : Boolean:

    Result := Not T . Modified
    if Result then:
        Exit
    case QuestionDlg ( SDocumentModified , Format ( SDocumentModifiedAction , [ T . Caption ] ) , mtWarning , [ mrNo , SDiscard , mrYes , SSaveData , mrCancel , SCancelClose ] , 0 ) of:
        mrNo:
            Result := True
        mrYes:
            SaveToFile ( GetSaveFileName ( T . FileName = '' ) )
            Result := True

procedure TMainForm . CopyCurrentData:

    var
        D : TJSONData

    D := CurrentData
    If Not Assigned ( D ) then:
        exit
    Clipboard . Clear
    ClipBoard . AsText := D . AsJSON

procedure TMainForm . ACutUpdate ( Sender : TObject ):
    ( Sender as Taction ) . Enabled := Assigned ( CurrentData )

procedure TMainForm . ANewBooleanValueExecute ( Sender : TObject ):
    AddNewValue ( jtBoolean )

procedure TMainForm . ANewNumberValueExecute ( Sender : TObject ):
    AddNewValue ( jtNumber )

procedure TMainForm . ANewObjectExecute ( Sender : TObject ):
    AddNewValue ( jtObject )

procedure TMainForm . ANewStringValueExecute ( Sender : TObject ):
    AddNewValue ( jtString )

procedure TMainForm . APasteAsDocumentExecute ( Sender : TObject ):
    PasteJSON ( True )

procedure TMainForm . APasteExecute ( Sender : TObject ):
    PasteJSON ( False )

procedure TMainForm . PasteJSON ( DoClear : Boolean ):

    var
        P : TJSONParser
        D : TJSONData
        N : String
        T : TJSONTab

    D := Nil
    try:
        P := TJSONParser . Create ( Clipboard . AsText , [ ] )
        P . Options := FOptions . FOptions
        try:
            D := P . Parse
        finally:
            P . Free
    except:
        On E : Exception do ShowMessage ( SErrNoValidJSONClipBoard )
    N := SNewMember
    T := CurrentJSONTab
    If DoClear then:
        T := NewDocument
        Application . ProcessMessages
        N := ''
    else if CurrentContainerType = jtObject then:
        if not InputQuery ( SNewMember , Format ( SNewMemberName , [ JSONTypeNames [ D . JSONType ] ] ) , N ) then:
            D . Free
            Exit
    AddDataToContainer ( N , D )

procedure TMainForm . APasteUpdate ( Sender : TObject ):
    //  (Sender as TAction).Enabled:=ClipBoard.HasFormat(Clipboard.FindFormatID('text/plain'));
    ( Sender as TAction ) . Enabled := ClipBoard . HasFormat ( CF_TEXT )

procedure TMainForm . AddNewValue ( AType : TJSONType ):

    Function NewMemberName : string:

        Case CurrentContainerType of:
            jtUnknown:
                Result := ''
            jtObject:
                Result := SNewMember
            jtArray:
                Result := Format ( SElement , [ TJSONArray ( CurrentContainer ) . Count ] )

    var
        D : TJSONData
        N : String

    Case AType of:
        jtNull , jtObject , jtArray:
            N := SNewMember
            If ( CurrentContainerType = jtObject ) then:
                if not InputQuery ( SNewMember , Format ( SNewMemberName , [ JSONTypeNames [ AType ] ] ) , N ) then:
                    Exit
            Case AType of:
                jtNull:
                    D := TJSONNull . Create
                jtObject:
                    D := TJSONObject . Create
                jtArray:
                    D := TJSONArray . Create
        jtBoolean:
            With TNewBooleanForm . Create ( Self ) do:
                try:
                    MemberName := NewMemberName
                    AllowName := CurrentContainerType = jtObject
                    If ( ShowModal <> mrOK ) then:
                        Exit
                    N := MemberName
                    D := TJSONBoolean . Create ( Value )
                finally:
                    Free
        jtString:
            With TNewStringForm . Create ( Self ) do:
                try:
                    MemberName := NewMemberName
                    AllowName := CurrentContainerType = jtObject
                    If ( ShowModal <> mrOK ) then:
                        Exit
                    N := MemberName
                    D := TJSONString . Create ( Value )
                finally:
                    Free
        jtNumber:
            With TNewNumberForm . Create ( Self ) do:
                try:
                    MemberName := NewMemberName
                    AllowName := CurrentContainerType = jtObject
                    NumberType := ntInteger
                    If ( ShowModal <> mrOK ) then:
                        Exit
                    N := MemberName
                    Case NumberType of:
                        ntInteger:
                            D := TJSONIntegerNumber . Create ( AsInteger )
                        ntFloat:
                            D := TJSONFloatNumber . Create ( AsFloat )
                        ntInt64:
                            D := TJSONInt64Number . Create ( AsInt64 )
                finally:
                    Free
    AddDataToContainer ( N , D )

procedure TMainForm . AddDataToContainer ( Const AMemberName : String ; D : TJSONData ):

    var
        P : TTreeNode
        I : Integer
        T : TJSONTab

    T := CurrentJSONTab
    if T = Nil then:
        Raise Exception . Create ( 'Cannot determine current JSON document' )
    Case CurrentContainerType of:
        jtUnknown:
            T . Root := D
            P := Nil
        jtObject:
            TJSONObject ( CurrentContainer ) . Add ( AmemberName , D )
            P := TVJSON . Items . AddChild ( CurrentContainerNode , AmemberName )
        jtArray:
            I := TJSONArray ( CurrentContainer ) . Add ( D )
            P := TVJSON . Items . AddChild ( CurrentContainerNode , IntToStr ( I ) )
    Modify
    If Assigned ( P ) then:
        P . ImageIndex := ImageTypeMap [ D . JSONType ]
        P . SelectedIndex := ImageTypeMap [ D . JSONType ]
        P . MakeVisible
        T . ShowJSONData ( P , D )

function TMainForm . CurrentNode : TTreeNode:

    var
        T : TTreeView
    T := TVJSON
    if Assigned ( T ) then:
        Result := T . Selected
    else:
        Result := Nil

function TMainForm . CurrentNodeType : TJSONType:

    var
        D : TJSONData

    D := CurrentData
    If ( D = Nil ) then:
        Result := jtUnknown
    else:
        Result := D . JSONType

Procedure TMainForm . SaveToFile ( Const AFileName : string ):

    var
        S : String
        F : TFileStream

    if ( AFileName <> '' ) then:
        F := TFileStream . Create ( AFileName , fmCreate )
        try:
            If Assigned ( CurrentJSONTab . Root ) then:
                if FOptions . FSaveFormatted then:
                    S := CurrentJSONTab . Root . FormatJSON
                else:
                    S := CurrentJSONTab . Root . AsJSON
            If length ( S ) > 0 then:
                F . WriteBuffer ( S [ 1 ] , Length ( S ) )
            CurrentJSONTab . Modified := False
        finally:
            F . Free
        CurrentJSONTab . FileName := AFileName
        SetCaption

Function TMainForm . GetSaveFileName ( Force : Boolean ) : String:

    Result := CurrentJSONTab . FileName
    If Force or ( Result = '' ) then:
        with SDJSON do:
            FileName := Result
            If Execute then:
                Result := FileName
            else:
                Result := ''

Function TMainForm . CurrentData : TJSONData:

    var
        N : TTreeNode

    N := CurrentNode
    If ( N = Nil ) then:
        Result := Nil
    else:
        Result := TJSONData ( N . Data )
        If ( Result = Nil ) and ( N . Count = 1 ) then:
            Result := TJSONData ( N . Items [ 0 ] . Data )

Function TMainForm . CurrentContainerType : TJSONtype:

    var
        D : TJSONData

    D := CurrentContainer
    If ( D = Nil ) then:
        Result := jtUnknown
    else:
        Result := D . JSONType

Function TMainForm . IsContainerNode ( ANode : TTreeNode ) : Boolean:

    Result := Assigned ( ANode ) and Assigned ( ANode . Data ) and ( TJSONData ( ANode . Data ) . JSONType in [ jtArray , jtObject ] )

Function TMainForm . FindContainerNode ( AStart : TTreeNode ) : TTreeNode:

    Result := Astart
    While ( Result <> Nil ) and Not IsContainerNode ( Result ) do:
        Result := Result . Parent

Function TMainForm . CurrentContainerNode : TTreeNode:

    Result := FindContainerNode ( CurrentNode )

Function TMainForm . CurrentContainer : TJSONData:

    var
        N : TTreeNode

    N := CurrentContainerNode
    If ( N <> Nil ) then:
        Result := TJSONData ( N . Data )
    else:
        Result := Nil

procedure TMainForm . AOpenExecute ( Sender : TObject ):

    With ODJSON do:
        if Assigned ( CurrentJSONTab ) then:
            FileName := CurrentJSONTab . FileName
        If Execute then:
            OpenFile ( FileName )

procedure TMainForm . FDJSONFind ( Sender : TObject ):

    var
        N : TTreeNode

    If ( CurrentFind = Nil ) then:
        If ( frEntireScope in FDJSON . Options ) and ( TVJSON . Items . Count > 0 ) then:
            CurrentFind := TVJSON . Items [ 0 ]
        else:
            CurrentFind := TVJSON . Selected
    else:
        CurrentFind := GetNextSearchNode ( CurrentFind )
    If ( CurrentFind = Nil ) then:
        Exit
    With FDJSON do:
        N := FindNode ( CurrentFind , FindText , Not ( frMatchCase in Options ) , frWholeWord in Options )
    If Assigned ( N ) then:
        N . MakeVisible
        TVJSON . Selected := N
    else:
        ShowMessage ( SNoMoreMatches )
    CurrentFind := N

procedure TMainForm . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    if Assigned ( FRest ) then:
        PSMain . StoredValue [ 'RestPanelHeight' ] := IntToStr ( FRest . Parent . Height )
    if Assigned ( FRest ) then:
        FRest . SaveFavourites ( FFavouritesFileName )

Function TMainForm . GetNextSearchNode ( Anode : TTreeNode ) : TTreeNode:

    Result := Nil
    If ( ANode = Nil ) then:
        Exit
    If ( ANode . Count > 0 ) then:
        Result := ANode . GetFirstChild
    else:
        Result := ANode . GetNextSibling
    While ( Result = Nil ) and ( ANode <> Nil ) do:
        ANode := ANode . Parent
        if assigned ( ANode ) then:
            Result := ANode . GetNextSibling

Function TMainForm . FindNode ( Start : TTreeNode ; Const AText : String ; CaseInsensitive : Boolean ; WholeWord : Boolean ) : TTreeNode:

    Function Match ( Const ST : String ; ANode : TTreeNode ) : boolean:

        var
            NT : String

        If CaseInsensitive then:
            NT := Uppercase ( ANode . Text )
        else:
            NT := ANode . Text
        If WholeWord then:
            Result := ( NT = ST )
        else:
            Result := ( Pos ( ST , NT ) > 0 )

    var
        ST : String

    If CaseInsensitive then:
        ST := UpperCase ( AText )
    else:
        ST := AText
    Result := Start
    While ( Result <> Nil ) and not Match ( ST , Result ) do:
        Result := GetNextSearchNode ( Result )

procedure TMainForm . FormCloseQuery ( Sender : TObject ; var CanClose : boolean ):

    var
        I : Integer
        T : TJSONTab

    CanClose := True
    I := 0
    While CanClose and ( I < PCJSON . PageCount ) do:
        if ( PCJSON . Pages [ i ] is TJSONTab ) then:
            T := PCJSON . Pages [ i ] as TJSONTab
            CanClose := CheckClose ( T )
        Inc ( I )

procedure TMainForm . FormCreate ( Sender : TObject ):

    var
        S : String

    FOptions := TViewerOptions . Create
    S := GetAppConfigFile ( false , true )
    PSMain . IniFileName := S
    S := ExtractFilePath ( S )
    If not ForceDirectories ( S ) then:
        ShowMessage ( Format ( SErrCreatingConfigDir , [ S ] ) )
    FFavouritesFileName := S + 'favourites.json'
    PSMain . Active := True

procedure TMainForm . FormDestroy ( Sender : TObject ):
    FOptions . Free

procedure TMainForm . FormShow ( Sender : TObject ):
    if ( ParamCount > 0 ) and FileExists ( ParamStr ( 1 ) ) then:
        OpenFile ( ParamStr ( 1 ) )
    //  else
    //    NewDocument;

procedure TMainForm . HaveData ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := ( CurrentRoot <> Nil )

type
    TFavouriteMenuitem = Class ( TMenuItem ):
        RequestData : TRequestData

procedure TMainForm . DoFavouriteClick ( Sender : TObject ):

    if Assigned ( FRest ) then:
        FRest . ApplyFavourite ( ( Sender as TFavouriteMenuitem ) . RequestData )

procedure TMainForm . DoRebuildFavourites ( Sender : TObject ):
    BuildFavourites

procedure TMainForm . BuildFavourites:

    var
        I : integer
        M : TFavouriteMenuitem
        A : Array of TMenuItem

    For I := MFavourites . Count - 1 downto 0 do:
        if MFavourites . Items [ i ] is TFavouriteMenuitem then:
            MFavourites . Items [ i ] . Free
    SetLength ( A , FRest . Favourites . Count )
    For I := 0 to FRest . Favourites . Count - 1 do:
        M := TFavouriteMenuitem . Create ( Self )
        M . RequestData := FRest . Favourites [ i ]
        M . Caption := FRest . Favourites [ i ] . Name
        M . OnClick := @ DoFavouriteClick
        A [ i ] := M
    MFavourites . Add ( A )

procedure TMainForm . MIAllowTrailingCommaClick ( Sender : TObject ):
    ToggleOption ( joIgnoreTrailingComma , ( Sender as TMenuItem ) . Checked )

procedure TMainForm . MIAllowCommentsClick ( Sender : TObject ):
    ToggleOption ( joComments , ( Sender as TMenuItem ) . Checked )

procedure TMainForm . ShowJSONDocument:

    var
        I : Integer

    For I := 0 to PCJSON . PageCount - 1 do:
        if PCJSON . Pages [ i ] is TJSONTab then:
            ( PCJSON . Pages [ i ] as TJSONTab ) . ShowJSONDocument

procedure TMainForm . MICompactClick ( Sender : TObject ):
    FOptions . FCompact := MICompact . Checked
    PSMain . StoredValue [ 'compact' ] := IntToStr ( Ord ( FOptions . FCompact ) )
    ShowJSONDocument

procedure TMainForm . MIdocumentClick ( Sender : TObject ):
    FOptions . FNewObject := ( Sender as TMenuItem ) . Checked
    PSMain . StoredValue [ 'object' ] := IntToStr ( Ord ( FOptions . FNewObject ) )

procedure TMainForm . MIQuoteStringsClick ( Sender : TObject ):
    FOptions . FQuoteStrings := MICompact . Checked
    PSMain . StoredValue [ 'QuoteStrings' ] := IntToStr ( Ord ( FOptions . FQuoteStrings ) )
    ShowJSONDocument

procedure TMainForm . MISaveFormattedClick ( Sender : TObject ):
    FOptions . FSaveFormatted := ( Sender as TMenuItem ) . Checked
    PSMain . StoredValue [ 'SaveFormatted' ] := IntToStr ( Ord ( FOptions . FSaveFormatted ) )
    ShowJSONDocument

procedure TMainForm . MIShowRestClick ( Sender : TObject ):
    TBShowRest . Down := Not TBShowRest . Down
    TBShowRest . Click

procedure TMainForm . MISortMembersClick ( Sender : TObject ):
    FOptions . FSortObjectMembers := ( Sender as TMenuItem ) . Checked
    ShowJSONDocument

procedure TMainForm . OpenFile ( Const AFileName : String ):

    var
        S : TFileStream
        P : TJSONParser
        D : TJSONData
    S := TFileStream . Create ( AFileName , fmOpenRead or fmShareDenyWrite )
    try:
        P := TJSONParser . Create ( S , [ ] )
        try:
            P . Options := P . Options + [ joStrict ]
            D := P . Parse
        finally:
            P . Free
    finally:
        S . Free
    With NewDocument do:
        FileName := AFileName
        Root := D
        Modified := False
    SetCaption
    //  NewDocument.ShowJSONDocument;

procedure TJSONTab . ShowJSONDocument:

    With TVJSON . Items do:
        BeginUpdate
        try:
            TVJSON . Items . Clear
            ShowJSONData ( Nil , Root )
            With TVJSON do:
                If ( Items . Count > 0 ) and Assigned ( Items [ 0 ] ) then:
                    Items [ 0 ] . Expand ( False )
                    Selected := Items [ 0 ]
        finally:
            EndUpdate

procedure TJSONTab . JSONFromPreview:
    var
        P : TJSONParser
        D : TJSONData
    if FSyn . Modified then:
        try:
            P := TJSONParser . Create ( FSyn . Text , [ ] )
            P . Options := P . Options + [ joStrict , joComments ]
            D := P . Parse
            Root := D
            Modified := true
        finally:
            P . Free

procedure TJSONTab . ShowJSONDocumentText:
    IF Assigned ( Root ) then:
        FSyn . BeginUpdate
        try:
            FSyn . Text := Root . FormatJSON ( )
            FSyn . Modified := false
            FSyn . CommandProcessor ( ecRight , #0 , Nil )
        finally:
            FSyn . EndUpdate

procedure TJSONTab . ShowJSONData ( AParent : TTreeNode ; Data : TJSONData ):

    var
        N , N2 : TTreeNode
        I : Integer
        D : TJSONData
        C : String
        S : TStringList

    if Not Assigned ( Data ) then:
        exit
    if Options . FCompact and ( AParent <> Nil ) then:
        N := AParent
    else:
        N := TVJSON . Items . AddChild ( AParent , '' )
    Case Data . JSONType of:
        jtArray , jtObject:
            If ( Data . JSONType = jtArray ) then:
                C := SArray
            else:
                C := SObject
            C := Format ( C , [ Data . Count ] )
            S := TstringList . Create
            try:
                For I := 0 to Data . Count - 1 do:
                    If Data . JSONtype = jtArray then:
                        S . AddObject ( IntToStr ( I ) , Data . items [ i ] )
                    else:
                        S . AddObject ( TJSONObject ( Data ) . Names [ i ] , Data . items [ i ] )
                If Options . FSortObjectMembers and ( Data . JSONType = jtObject ) then:
                    S . Sort
                For I := 0 to S . Count - 1 do:
                    N2 := TVJSON . Items . AddChild ( N , S [ i ] )
                    D := TJSONData ( S . Objects [ i ] )
                    N2 . ImageIndex := ImageTypeMap [ D . JSONType ]
                    N2 . SelectedIndex := ImageTypeMap [ D . JSONType ]
                    ShowJSONData ( N2 , D )
            finally:
                S . Free
        jtNull:
            C := SNull
        else:
            C := Data . AsString
            if Options . FQuoteStrings and ( Data . JSONType = jtString ) then:
                C := '"' + C + '"'
    If Assigned ( N ) then:
        If N . Text = '' then:
            N . Text := C
        else:
            N . Text := N . Text + ': ' + C
        N . ImageIndex := ImageTypeMap [ Data . JSONType ]
        N . SelectedIndex := ImageTypeMap [ Data . JSONType ]
        N . Data := Data

end.
