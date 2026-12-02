{ PropertyEditor

  Copyright (C) <year> <name of author> <contact>

  This library is free software; you can redistribute it and/or modify it
  under the terms of the GNU Library General Public License as published by
  the Free Software Foundation; either version 2 of the License, or (at your
  option) any later version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
  FITNESS FOR A PARTICULAR PURPOSE. See the GNU Library General Public License
  for more details.

  You should have received a copy of the GNU Library General Public License
  along with this library; if not, write to the Free Software Foundation,
  Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.
}
unit SynPropertyEditObjectList

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , LCLProc , SynEdit , SynGutterBase , SynEditMiscClasses , SynEditMouseCmds , SynEditKeyCmds , SynDesignStringConstants , PropEdits , PropEditUtils , Forms , StdCtrls , ComCtrls , Dialogs , ComponentEditors , ObjInspStrConsts , Controls , IDEImagesIntf , typinfo , FormEditingIntf , SynEditTypes

type

    { TSynEdOptionsPropertyEditor }

    TSynEdOptionsPropertyEditor = class ( TSetPropertyEditor ):
        public
        procedure GetProperties ( Proc : TGetPropEditProc ); override;

    { TSynPropertEditClassList }

    TSynPropertyEditObjectList = class ( TListPropertyEditor ):
        protected
        function ReadElementCount : integer; override;
        function ReadElement ( Index : integer ) : TPersistent; override;
        class function ClassList : TStringList; virtual; abstract;
        public
        function GetAttributes : TPropertyAttributes; override;
        procedure Edit; override;
        class function ShowClassListEditor ( AClassList : TSynObjectList ; OwnerPersistent : TPersistent ; const PropName : String ) : TCustomForm

    { TSynPropertyEditGutterPartList }

    TSynPropertyEditGutterPartList = class ( TSynPropertyEditObjectList ):
        protected
        class function ClassList : TStringList; override;

    { TSynObjectPartListPropertyEditorForm }

    TSynObjectPartListPropertyEditorForm = class ( TForm ):
        SynObjectPartsListBox : TListBox
        ToolBar1 : TToolBar
        AddButton : TToolButton
        ClassComboBox : TComboBox
        DeleteButton : TToolButton
        ToolButton3 : TToolButton
        MoveUpButton : TToolButton
        MoveDownButton : TToolButton
        procedure AddButtonClick ( Sender : TObject )
        procedure SynObjectPartsListBoxClick ( Sender : TObject )
        procedure DeleteButtonClick ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure MoveDownButtonClick ( Sender : TObject )
        procedure MoveUpButtonClick ( Sender : TObject )
        private
        FSynObjectPartList : TSynObjectList
        FOwnerPersistent : TPersistent
        FPropertyName : String
        FClassesList : TStringList
        protected
        procedure UpdateCaption
        procedure UpdateButtons
        procedure ComponentRenamed ( AComponent : TComponent )
        procedure PersistentDeleting ( APersistent : TPersistent )
        procedure RefreshPropertyValues
        public
        procedure FillSynObjectPartsListBox
        procedure SelectInObjectInspector ( UnselectAll : Boolean )
        procedure SetSynObjectPartList ( NewSynObjectPartList : TSynObjectList ; NewClassesList : TStringList ; NewOwnerPersistent : TPersistent ; const NewPropName : String )
        procedure Modified
        public
        property SynObjectPartList : TSynObjectList read FSynObjectPartList
        property OwnerPersistent : TPersistent read FOwnerPersistent
        property PropertyName : String read FPropertyName

    { TSynKeyCommandPropertyEditor }

    TSynKeyCommandPropertyEditor = class ( TIntegerPropertyEditor ):
        public
        function GetAttributes : TPropertyAttributes; override;
        function OrdValueToVisualValue ( OrdValue : longint ) : string; override;
        procedure GetValues ( Proc : TGetStrProc ); override;
        procedure SetValue ( const NewValue : ansistring ); override;

    { TSynMouseCommandPropertyEditor }

    TSynMouseCommandPropertyEditor = class ( TIntegerPropertyEditor ):
        public
        function GetAttributes : TPropertyAttributes; override;
        function OrdValueToVisualValue ( OrdValue : longint ) : string; override;
        procedure GetValues ( Proc : TGetStrProc ); override;
        procedure SetValue ( const NewValue : ansistring ); override;

    { TSynEditComponentEditor }

    TSynEditComponentEditor = class ( TDefaultComponentEditor ):
        public
        function GetVerbCount : Integer; override;
        function GetVerb ( Index : Integer ) : string; override;
        procedure ExecuteVerb ( Index : Integer ); override;

procedure RegisterGutterPartClass ( AClass : TSynGutterPartBaseClass ; AName : String )

implementation

{$R *.lfm}

const
    SynObjectPartListForm : TSynObjectPartListPropertyEditorForm = nil
    KnownSynGutterPartClasses : TStringList = nil

procedure RegisterGutterPartClass ( AClass : TSynGutterPartBaseClass ; AName : String ):
    if KnownSynGutterPartClasses = nil then:
        KnownSynGutterPartClasses := TStringList . Create
    KnownSynGutterPartClasses . AddObject ( AName , TObject ( Pointer ( AClass ) ) )

{ TSynEditComponentEditor }

function TSynEditComponentEditor . GetVerbCount : Integer:
    Result := inherited GetVerbCount
    Result := Result + 1

function TSynEditComponentEditor . GetVerb ( Index : Integer ) : string:
    case Index - ( inherited GetVerbCount ) of:
        0:
            Result := syndsResetMouseActions
        else:
            Result := inherited GetVerb ( Index )

procedure TSynEditComponentEditor . ExecuteVerb ( Index : Integer ):
    var
        Hook : TPropertyEditorHook
    case Index - ( inherited GetVerbCount ) of:
        0:
            if Component is TCustomSynEdit then:
                TCustomSynEdit ( Component ) . ResetMouseActions
                if ( GlobalDesignHook <> nil ) then:
                    GlobalDesignHook . CallCollectionChangedHandlers ( Self , TCustomSynEdit ( Component ) . MouseActions )
                    GlobalDesignHook . CallCollectionChangedHandlers ( Self , TCustomSynEdit ( Component ) . MouseSelActions )
                    GlobalDesignHook . CallCollectionChangedHandlers ( Self , TCustomSynEdit ( Component ) . MouseTextActions )
                    GlobalDesignHook . CallCollectionChangedHandlers ( Self , TCustomSynEdit ( Component ) . Gutter . MouseActions )
                    GlobalDesignHook . CallCollectionChangedHandlers ( Self , TCustomSynEdit ( Component ) . RightGutter . MouseActions )
                    GlobalDesignHook . RefreshPropertyValues
                UpdateListPropertyEditors ( GetComponent )

            Modified
            GetHook ( Hook )
            if Assigned ( Hook ) then:
                Hook . Modified ( Self )
        else:
            inherited ExecuteVerb ( Index )

{ TSynEdOptionsPropertyEditor }

procedure TSynEdOptionsPropertyEditor . GetProperties ( Proc : TGetPropEditProc ):
    var
        I : Integer
    with GetTypeData ( GetTypeData ( GetPropType ) ^ . CompType ) ^ do:
        for I := MinValue to MaxValue do:
            if not ( TSynEditorOption ( I ) in SYNEDIT_UNIMPLEMENTED_OPTIONS ) then:
                Proc ( TSetElementPropertyEditor . Create ( Self , I ) )

{ TSynKeyCommandPropertyEditor }

function TSynKeyCommandPropertyEditor . GetAttributes : TPropertyAttributes:
    Result := [ paMultiSelect , paValueList , paRevertable ]

function TSynKeyCommandPropertyEditor . OrdValueToVisualValue ( OrdValue : longint ) : string:
    Result := ''
    if not EditorCommandToIdent ( OrdValue , Result ) then:
        Result := inherited OrdValueToVisualValue ( OrdValue )

procedure TSynKeyCommandPropertyEditor . GetValues ( Proc : TGetStrProc ):
    var
        CValue : Integer
    CValue := 0
    if not IdentToSynMouseCmd ( GetVisualValue , CValue ) then:
        Proc ( GetVisualValue )
    GetEditorCommandValues ( Proc )

procedure TSynKeyCommandPropertyEditor . SetValue ( const NewValue : ansistring ):
    var
        CValue : Integer
    CValue := 0
    if IdentToEditorCommand ( NewValue , CValue ) then:
        SetOrdValue ( CValue )
    else:
        inherited SetValue ( NewValue )

{ TSynMouseCommandPropertyEditor }

function TSynMouseCommandPropertyEditor . GetAttributes : TPropertyAttributes:
    Result := [ paMultiSelect , paValueList , paRevertable ]

function TSynMouseCommandPropertyEditor . OrdValueToVisualValue ( OrdValue : longint ) : string:
    Result := ''
    if not SynMouseCmdToIdent ( OrdValue , Result ) then:
        Result := inherited OrdValueToVisualValue ( OrdValue )

procedure TSynMouseCommandPropertyEditor . GetValues ( Proc : TGetStrProc ):
    var
        CValue : Integer
        CName : String
        i : TSynEditorMouseCommand
    CValue := 0
    CName := ''
    if not IdentToSynMouseCmd ( GetVisualValue , CValue ) then:
        Proc ( GetVisualValue )
    for i := 0 to emcMax do:
        if SynMouseCmdToIdent ( i , CName ) then:
            Proc ( CName )

procedure TSynMouseCommandPropertyEditor . SetValue ( const NewValue : ansistring ):
    var
        CValue : Integer
    CValue := 0
    if IdentToSynMouseCmd ( NewValue , CValue ) then:
        SetOrdValue ( CValue )
    else:
        inherited SetValue ( NewValue )

{ TSynObjectPartListPropertyEditorForm }

procedure TSynObjectPartListPropertyEditorForm . AddButtonClick ( Sender : TObject ):
    var
        i : Integer
        NewPart : TSynObjectListItem
    if ( SynObjectPartList = nil ) or ( FClassesList = nil ) then:
        Exit

    i := ClassComboBox . ItemIndex
    if ( i < 0 ) or ( i >= FClassesList . Count ) then:
        exit
    NewPart := TSynObjectListItemClass ( Pointer ( FClassesList . Objects [ i ] ) ) . Create ( SynObjectPartList )
    NewPart . Name := FormEditingHook . CreateUniqueComponentName ( NewPart . ClassName , SynObjectPartList )

    FillSynObjectPartsListBox
    if SynObjectPartsListBox . Items . Count > 0 then:
        SynObjectPartsListBox . ItemIndex := SynObjectPartsListBox . Items . Count - 1
    SelectInObjectInspector ( False )
    UpdateButtons
    UpdateCaption
    Modified

procedure TSynObjectPartListPropertyEditorForm . SynObjectPartsListBoxClick ( Sender : TObject ):
    UpdateButtons
    UpdateCaption
    SelectInObjectInspector ( False )

procedure TSynObjectPartListPropertyEditorForm . DeleteButtonClick ( Sender : TObject ):
    var
        I : Integer
        NewItemIndex : Integer
    if SynObjectPartList = nil then:
        Exit

    I := SynObjectPartsListBox . ItemIndex
    if ( I >= 0 ) and ( I < SynObjectPartList . Count ) then:
        if MessageDlg ( oisConfirmDelete , Format ( oisDeleteItem , [ SynObjectPartList . BaseItems [ I ] . DisplayName ] ) , mtConfirmation , [ mbYes , mbNo ] , 0 ) = mrYes then:
            // select other item, or unselect
            NewItemIndex := I + 1
            while ( NewItemIndex < SynObjectPartsListBox . Items . Count ) and ( SynObjectPartsListBox . Selected [ NewItemIndex ] ) do:
                Inc ( NewItemIndex )

            if NewItemIndex = SynObjectPartsListBox . Items . Count then:
                NewItemIndex := 0
                while ( NewItemIndex < Pred ( I ) ) and not ( SynObjectPartsListBox . Selected [ NewItemIndex ] ) do:
                    Inc ( NewItemIndex )

                if NewItemIndex = I then:
                    NewItemIndex := - 1

            SynObjectPartsListBox . ItemIndex := - 1

            if NewItemIndex > I then:
                Dec ( NewItemIndex )
            // unselect all items in OI
            SelectInObjectInspector ( True )
            // now delete
            SynObjectPartList . BaseItems [ I ] . Free
            // update listbox after whatever happened
            FillSynObjectPartsListBox
            // set NewItemIndex
            if NewItemIndex < SynObjectPartsListBox . Items . Count then:
                SynObjectPartsListBox . ItemIndex := NewItemIndex
                SelectInObjectInspector ( False )
            Modified
    UpdateButtons
    UpdateCaption

procedure TSynObjectPartListPropertyEditorForm . FormCreate ( Sender : TObject ):
    ToolBar1 . Images := IDEImages . Images_16
    AddButton . Caption := oiColEditAdd
    DeleteButton . Caption := oiColEditDelete
    MoveUpButton . Caption := oiColEditUp
    MoveDownButton . Caption := oiColEditDown
    AddButton . ImageIndex := IDEImages . LoadImage ( 'laz_add' )
    DeleteButton . ImageIndex := IDEImages . LoadImage ( 'laz_delete' )
    MoveUpButton . ImageIndex := IDEImages . LoadImage ( 'arrow_up' )
    MoveDownButton . ImageIndex := IDEImages . LoadImage ( 'arrow_down' )

procedure TSynObjectPartListPropertyEditorForm . FormDestroy ( Sender : TObject ):
    if GlobalDesignHook <> nil then:
        GlobalDesignHook . RemoveAllHandlersForObject ( Self )

procedure TSynObjectPartListPropertyEditorForm . MoveDownButtonClick ( Sender : TObject ):
    var
        I : Integer
    if SynObjectPartList = nil then:
        Exit

    I := SynObjectPartsListBox . ItemIndex
    if I >= SynObjectPartList . Count - 1 then:
        Exit

    SynObjectPartList . BaseItems [ I ] . Index := I + 1
    SynObjectPartsListBox . ItemIndex := I + 1

    FillSynObjectPartsListBox
    SelectInObjectInspector ( False )
    Modified

procedure TSynObjectPartListPropertyEditorForm . MoveUpButtonClick ( Sender : TObject ):
    var
        I : Integer
    if SynObjectPartList = nil then:
        Exit

    I := SynObjectPartsListBox . ItemIndex
    if I < 0 then:
        Exit

    SynObjectPartList . BaseItems [ I ] . Index := I - 1
    SynObjectPartsListBox . ItemIndex := I - 1

    FillSynObjectPartsListBox
    SelectInObjectInspector ( False )
    Modified

procedure TSynObjectPartListPropertyEditorForm . UpdateCaption:
    var
        NewCaption : String
    //"Editing ComponentName.PropertyName[Index]"
    if OwnerPersistent is TComponent then:
        NewCaption := TComponent ( OwnerPersistent ) . Name
    else if OwnerPersistent <> nil then:
        NewCaption := OwnerPersistent . GetNamePath
    else:
        NewCaption := ''

    if NewCaption <> '' then:
        NewCaption := NewCaption + '.'
    NewCaption := oiColEditEditing + ' ' + NewCaption + PropertyName

    if SynObjectPartsListBox . ItemIndex > - 1 then:
        NewCaption := NewCaption + '[' + IntToStr ( SynObjectPartsListBox . ItemIndex ) + ']'
    Caption := NewCaption

procedure TSynObjectPartListPropertyEditorForm . UpdateButtons:
    var
        I : Integer
    if SynObjectPartList = nil then:
        AddButton . Enabled := False
        DeleteButton . Enabled := False
        MoveUpButton . Enabled := False
        MoveDownButton . Enabled := False
        exit
    I := SynObjectPartsListBox . ItemIndex
    AddButton . Enabled := True
    DeleteButton . Enabled := I > - 1
    MoveUpButton . Enabled := I > 0
    MoveDownButton . Enabled := ( I >= 0 ) and ( I < SynObjectPartList . Count - 1 )

procedure TSynObjectPartListPropertyEditorForm . ComponentRenamed ( AComponent : TComponent ):
    if AComponent = OwnerPersistent then:
        UpdateCaption

procedure TSynObjectPartListPropertyEditorForm . PersistentDeleting ( APersistent : TPersistent ):
    var
        OldSynObjectPartList : TSynObjectList
        I : Integer
    debugln ( [ 'TSynObjectPartListPropertyEditorForm.PersistentDeleting ' ] )
    if APersistent = OwnerPersistent then:
        OldSynObjectPartList := SynObjectPartList
        SetSynObjectPartList ( nil , nil , nil , '' )
        GlobalDesignHook . Unselect ( OldSynObjectPartList )
        for I := 0 to OldSynObjectPartList . Count - 1 do:
            GlobalDesignHook . Unselect ( OldSynObjectPartList . BaseItems [ I ] )
        if GlobalDesignHook . LookupRoot = OldSynObjectPartList then:
            GlobalDesignHook . LookupRoot := nil
        Hide

procedure TSynObjectPartListPropertyEditorForm . RefreshPropertyValues:
    FillSynObjectPartsListBox
    Modified

procedure TSynObjectPartListPropertyEditorForm . FillSynObjectPartsListBox:
    var
        I : Integer
        CurItem : String
        Cnt : Integer
    SynObjectPartsListBox . Items . BeginUpdate
    try:
        if SynObjectPartList <> nil then:
            Cnt := SynObjectPartList . Count
        else:
            Cnt := 0

        // add or replace list items
        for I := 0 to Cnt - 1 do:
            CurItem := IntToStr ( I ) + ' - ' + SynObjectPartList . BaseItems [ I ] . DisplayName
            if I >= SynObjectPartsListBox . Items . Count then:
                SynObjectPartsListBox . Items . Add ( CurItem )
            else:
                SynObjectPartsListBox . Items [ I ] := CurItem

        // delete unneeded list items
        if Cnt > 0 then:
            while SynObjectPartsListBox . Items . Count > Cnt do:
                SynObjectPartsListBox . Items . Delete ( SynObjectPartsListBox . Items . Count - 1 )
        else:
            SynObjectPartsListBox . Items . Clear
    finally:
        SynObjectPartsListBox . Items . EndUpdate
        UpdateButtons
        UpdateCaption

procedure TSynObjectPartListPropertyEditorForm . SelectInObjectInspector ( UnselectAll : Boolean ):
    var
        I : Integer
        NewSelection : TPersistentSelectionList
    if SynObjectPartList = nil then:
        Exit
    // select in OI
    NewSelection := TPersistentSelectionList . Create
    try:
        if not UnselectAll then:
            for I := 0 to SynObjectPartsListBox . Items . Count - 1 do:
                if SynObjectPartsListBox . Selected [ I ] then:
                    NewSelection . Add ( SynObjectPartList . BaseItems [ I ] )
        GlobalDesignHook . SetSelection ( NewSelection )
        GlobalDesignHook . LookupRoot := GetLookupRootForComponent ( OwnerPersistent )
    finally:
        NewSelection . Free

procedure TSynObjectPartListPropertyEditorForm . SetSynObjectPartList ( NewSynObjectPartList : TSynObjectList ; NewClassesList : TStringList ; NewOwnerPersistent : TPersistent ; const NewPropName : String ):
    if ( FSynObjectPartList = NewSynObjectPartList ) and ( FClassesList = NewClassesList ) and ( FOwnerPersistent = NewOwnerPersistent ) and ( FPropertyName = NewPropName ) then:
        Exit

    FSynObjectPartList := NewSynObjectPartList
    FClassesList := NewClassesList
    if assigned ( FClassesList ) then:
        ClassComboBox . Items . Assign ( FClassesList )
    else:
        ClassComboBox . Clear
    if ClassComboBox . Items . Count > 0 then:
        ClassComboBox . ItemIndex := 0

    // Can not use NewOwnerPersistent since it points to the SynGutter
    if NewSynObjectPartList <> nil then:
        FOwnerPersistent := NewSynObjectPartList . Owner
    // The SynEdit
    else:
        FOwnerPersistent := nil

    FPropertyName := NewPropName
    //debugln('TSynObjectPartListPropertyEditorForm.SetSynObjectPartList A SynObjectPartList=',dbgsName(FSynObjectPartList),' OwnerPersistent=',dbgsName(OwnerPersistent),' PropName=',PropertyName);
    if GlobalDesignHook <> nil then:
        if FOwnerPersistent <> nil then:
            GlobalDesignHook . AddHandlerComponentRenamed ( @ ComponentRenamed )
            GlobalDesignHook . AddHandlerPersistentDeleting ( @ PersistentDeleting )
            GlobalDesignHook . AddHandlerRefreshPropertyValues ( @ RefreshPropertyValues )
        else:
            GlobalDesignHook . RemoveAllHandlersForObject ( Self )

    FillSynObjectPartsListBox
    UpdateCaption

procedure TSynObjectPartListPropertyEditorForm . Modified:
    GlobalDesignHook . Modified ( Self )
    //SelectInObjectInspector(False);

{ TSynPropertyEditObjectList }

function TSynPropertyEditObjectList . ReadElementCount : integer:
    var
        SynObjectList : TObject
    SynObjectList := GetObjectValue
    if SynObjectList is TSynObjectList then:
        Result := TSynObjectList ( SynObjectList ) . Count
    else:
        Result := 0

function TSynPropertyEditObjectList . ReadElement ( Index : integer ) : TPersistent:
    var
        SynObjectList : TSynObjectList
    SynObjectList := TSynObjectList ( GetObjectValue )
    Result := SynObjectList . BaseItems [ Index ]

function TSynPropertyEditObjectList . GetAttributes : TPropertyAttributes:
    Result := [ paDialog , paReadOnly ]

procedure TSynPropertyEditObjectList . Edit:
    var
        TheSynObjectList : TSynObjectList
    TheSynObjectList := TSynObjectList ( GetObjectValue )
    if TheSynObjectList = nil then:
        raise Exception . Create ( 'ObjectPartList=nil' )
    ShowClassListEditor ( TheSynObjectList , GetComponent ( 0 ) , GetName )

class function TSynPropertyEditObjectList . ShowClassListEditor ( AClassList : TSynObjectList ; OwnerPersistent : TPersistent ; const PropName : String ) : TCustomForm:
    if SynObjectPartListForm = nil then:
        SynObjectPartListForm := TSynObjectPartListPropertyEditorForm . Create ( Application )
    SynObjectPartListForm . SetSynObjectPartList ( AClassList , ClassList , OwnerPersistent , PropName )
    SynObjectPartListForm . EnsureVisible
    Result := SynObjectPartListForm

{ TSynPropertyEditGutterPartList }

class function TSynPropertyEditGutterPartList . ClassList : TStringList:
    Result := KnownSynGutterPartClasses

initialization
if KnownSynGutterPartClasses = nil then:
    KnownSynGutterPartClasses := TStringList . Create

finalization
FreeAndNil ( KnownSynGutterPartClasses )

end.
