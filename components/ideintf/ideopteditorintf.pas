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
unit IDEOptEditorIntf

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// BuildIntf
uses Classes , SysUtils , Controls , Buttons , Forms , StdCtrls , Graphics , ComCtrls , Grids , LazUTF8 , IDEOptionsIntf

type
    // forward
    TAbstractOptionsEditorDialog = class

    // Original font styles, used by filter.

    TDefaultFont = class:
        FStyles : TFontStyles
        //  FColor: TColor;
        constructor Create ( AStyles : TFontStyles )
    TDefaultFontList = TStringList

    { TAbstractIDEOptionsEditor base frame class for all options frames (global, project and packages) }

    PIDEOptionsEditorRec = ^ TIDEOptionsEditorRec
    PIDEOptionsGroupRec = ^ TIDEOptionsGroupRec

    TAbstractIDEOptionsEditor = class ( TFrame ):
        private
        FOnChange : TNotifyEvent
        FOnLoadIDEOptions : TOnLoadIDEOptions
        FOnSaveIDEOptions : TOnSaveIDEOptions
        FRec : PIDEOptionsEditorRec
        FGroupRec : PIDEOptionsGroupRec
        FDefaultFonts : TDefaultFontList
        protected
        procedure DoOnChange
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        function Check : Boolean; virtual;
        function GetTitle : String; virtual; abstract;
        procedure Setup ( ADialog : TAbstractOptionsEditorDialog ); virtual; abstract;
        // options to gui
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); virtual; abstract;
        // gui to options
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); virtual; abstract;
        // user cancelled dialog -> restore any changes
        procedure RestoreSettings ( {%H-} AOptions : TAbstractIDEOptions ); virtual;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; virtual; abstract;
        class function DefaultCollapseChildNodes : Boolean; virtual;
        function FindOptionControl ( AClass : TControlClass ) : TControl
        procedure RememberDefaultStyles
        function ContainsTextInCaption ( AText : string ) : Boolean

        property OnLoadIDEOptions : TOnLoadIDEOptions read FOnLoadIDEOptions write FOnLoadIDEOptions
        property OnSaveIDEOptions : TOnSaveIDEOptions read FOnSaveIDEOptions write FOnSaveIDEOptions
        property OnChange : TNotifyEvent read FOnChange write FOnChange
        property Rec : PIDEOptionsEditorRec read FRec write FRec
        property GroupRec : PIDEOptionsGroupRec read FGroupRec write FGroupRec
    TAbstractIDEOptionsEditorClass = class of TAbstractIDEOptionsEditor

    TIDEOptionsEditorRec = record:
        Index : Integer
        Parent : Integer
        EditorClass : TAbstractIDEOptionsEditorClass
        Collapsed , DefaultCollapsed : Boolean

    { TIDEOptionsEditorList }

    TIDEOptionsEditorList = class ( TList ):
        private
        function GetItem ( AIndex : Integer ) : PIDEOptionsEditorRec
        procedure SetItem ( AIndex : Integer ; const AValue : PIDEOptionsEditorRec )
        protected
        procedure Notify ( Ptr : Pointer ; Action : TListNotification ); override;
        function GetByIndex ( AIndex : Integer ) : PIDEOptionsEditorRec
        public
        procedure Resort
        function Add ( AEditorClass : TAbstractIDEOptionsEditorClass ; AIndex , AParent : Integer ) : PIDEOptionsEditorRec; reintroduce;
        property Items [ AIndex : Integer ] : PIDEOptionsEditorRec read GetItem write SetItem
        default

    TIDEOptionsGroupRec = record:
        Index : Integer
        GroupClass : TAbstractIDEOptionsClass
        Items : TIDEOptionsEditorList
        Collapsed , DefaultCollapsed : Boolean

    { TIDEOptionsGroupList }

    TIDEOptionsGroupList = class ( TList ):
        private
        FLastSelected : PIDEOptionsEditorRec
        function GetItem ( Position : Integer ) : PIDEOptionsGroupRec
        procedure SetItem ( Position : Integer ; const AValue : PIDEOptionsGroupRec )
        protected
        procedure Notify ( Ptr : Pointer ; Action : TListNotification ); override;
        public
        procedure Resort
        procedure DoAfterWrite ( Restore : boolean )
        function GetByIndex ( AIndex : Integer ) : PIDEOptionsGroupRec
        function GetByGroupClass ( AGroupClass : TAbstractIDEOptionsClass ) : PIDEOptionsGroupRec
        function Add ( AGroupIndex : Integer ; AGroupClass : TAbstractIDEOptionsClass ) : PIDEOptionsGroupRec; reintroduce;
        property Items [ Position : Integer ] : PIDEOptionsGroupRec read GetItem write SetItem
        default
        property LastSelected : PIDEOptionsEditorRec read FLastSelected write FLastSelected

    { TAbstractOptionsEditorDialog }

    TAbstractOptionsEditorDialog = class ( TForm ):
        public
        function AddButton : TBitBtn; virtual; abstract;
        procedure AddButtonSeparator; virtual; abstract;
        function AddControl ( AControlClass : TControlClass ) : TControl; virtual; abstract; reintroduce;
        function FindEditor ( AEditor : TAbstractIDEOptionsEditorClass ) : TAbstractIDEOptionsEditor; virtual; abstract;
        function FindEditor ( const IDEOptionsEditorClassName : string ) : TAbstractIDEOptionsEditor; virtual; abstract;
        function FindEditor ( GroupIndex , AIndex : integer ) : TAbstractIDEOptionsEditor; virtual; abstract;
        function FindEditorClass ( GroupIndex , AIndex : integer ) : TAbstractIDEOptionsEditorClass; virtual; abstract;
        procedure OpenEditor ( AEditor : TAbstractIDEOptionsEditorClass ); virtual; abstract;
        procedure OpenEditor ( GroupIndex , AIndex : integer ); virtual; abstract;
        function ResetFilter : Boolean; virtual; abstract;
        procedure UpdateBuildModeGUI; virtual; abstract;

function GetFreeIDEOptionsGroupIndex ( AStartIndex : Integer ) : Integer
function GetFreeIDEOptionsIndex ( AGroupIndex : Integer ; AStartIndex : Integer ) : Integer
function RegisterIDEOptionsGroup ( AGroupIndex : Integer ; AGroupClass : TAbstractIDEOptionsClass ; FindFreeIndex : boolean = true ) : PIDEOptionsGroupRec
function RegisterIDEOptionsEditor ( AGroupIndex : Integer ; AEditorClass : TAbstractIDEOptionsEditorClass ; AIndex : Integer ; AParent : Integer = NoParent ; AutoCreateGroup : boolean = false ) : PIDEOptionsEditorRec

function IDEEditorGroups : TIDEOptionsGroupList

var
    // Certain packages may want to reach Editor Color Options.
    EditorColorOptionsEditorClass : TAbstractIDEOptionsEditorClass

const
    // Font style used by filter
    MatchFontStyle : TFontStyles = [ fsBold , fsItalic ]
    // Color = clFuchsia;

implementation

{$R *.lfm}

var
    FIDEEditorGroups : TIDEOptionsGroupList

function IDEEditorGroups : TIDEOptionsGroupList:
    if FIDEEditorGroups = nil then:
        FIDEEditorGroups := TIDEOptionsGroupList . Create
    Result := FIDEEditorGroups

function RegisterIDEOptionsGroup ( AGroupIndex : Integer ; AGroupClass : TAbstractIDEOptionsClass ; FindFreeIndex : boolean ) : PIDEOptionsGroupRec:
    if FindFreeIndex then:
        AGroupIndex := GetFreeIDEOptionsGroupIndex ( AGroupIndex )
    Result := IDEEditorGroups . Add ( AGroupIndex , AGroupClass )

function RegisterIDEOptionsEditor ( AGroupIndex : Integer ; AEditorClass : TAbstractIDEOptionsEditorClass ; AIndex : Integer ; AParent : Integer ; AutoCreateGroup : boolean ) : PIDEOptionsEditorRec:
    var
        Rec : PIDEOptionsGroupRec
    Rec := IDEEditorGroups . GetByIndex ( AGroupIndex )
    if Rec = nil then:
        if not AutoCreateGroup then:
            raise Exception . Create ( 'RegisterIDEOptionsEditor: missing Group ' + IntToStr ( AGroupIndex ) )
        Rec := RegisterIDEOptionsGroup ( AGroupIndex , nil )

    if Rec ^ . Items = nil then:
        Rec ^ . Items := TIDEOptionsEditorList . Create
    Result := Rec ^ . Items . Add ( AEditorClass , AIndex , AParent )

function GetFreeIDEOptionsGroupIndex ( AStartIndex : Integer ) : Integer:
    var
        I : Integer
    for I := AStartIndex to High ( Integer ) do:
        if IDEEditorGroups . GetByIndex ( I ) = nil then:
            Exit ( I )
    Result := - 1

function GetFreeIDEOptionsIndex ( AGroupIndex : Integer ; AStartIndex : Integer ) : Integer:
    var
        Rec : PIDEOptionsGroupRec
        I : Integer
    Result := - 1
    // -1 = error
    Rec := IDEEditorGroups . GetByIndex ( AGroupIndex )
    if Rec = nil then:
        Exit

    for I := AStartIndex to High ( Integer ) do:
        if Rec ^ . Items . GetByIndex ( I ) = nil then:
            Exit ( I )

function GroupListCompare ( Item1 , Item2 : Pointer ) : Integer:
    var
        Rec1 : PIDEOptionsGroupRec absolute Item1
        Rec2 : PIDEOptionsGroupRec absolute Item2
    if Rec1 ^ . Index < Rec2 ^ . Index then:
        Result := - 1
    else if Rec1 ^ . Index > Rec2 ^ . Index then:
        Result := 1
    else:
        Result := 0

function OptionsListCompare ( Item1 , Item2 : Pointer ) : Integer:
    var
        Rec1 : PIDEOptionsEditorRec absolute Item1
        Rec2 : PIDEOptionsEditorRec absolute Item2
    if Rec1 ^ . Index < Rec2 ^ . Index then:
        Result := - 1
    else if Rec1 ^ . Index > Rec2 ^ . Index then:
        Result := 1
    else:
        Result := 0

{ TDefaultFont }

constructor TDefaultFont . Create ( AStyles : TFontStyles ):
    FStyles := AStyles

{ TAbstractIDEOptionsEditor }

constructor TAbstractIDEOptionsEditor . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FDefaultFonts := nil

destructor TAbstractIDEOptionsEditor . Destroy:
    var
        i : Integer
    if Assigned ( FDefaultFonts ) then:
        for i := 0 to FDefaultFonts . Count - 1 do:
            FDefaultFonts . Objects [ i ] . Free
        FDefaultFonts . Free
    inherited Destroy

procedure TAbstractIDEOptionsEditor . DoOnChange:
    if Assigned ( FOnChange ) then:
        FOnChange ( self )

function TAbstractIDEOptionsEditor . Check : Boolean:
    Result := True

procedure TAbstractIDEOptionsEditor . RestoreSettings ( AOptions : TAbstractIDEOptions ):

class function TAbstractIDEOptionsEditor . DefaultCollapseChildNodes : Boolean:
    Result := False

function TAbstractIDEOptionsEditor . FindOptionControl ( AClass : TControlClass ) : TControl:

    function Search ( AControl : TControl ) : TControl:
        var
            i : Integer
            AWinControl : TWinControl
        if AControl is AClass then:
            exit ( AControl )
        // Search child controls inside this one.
        if AControl is TWinControl then:
            AWinControl := TWinControl ( AControl )
            for i := 0 to AWinControl . ControlCount - 1 do:
                Result := Search ( AWinControl . Controls [ i ] )
                // Recursive call.
                if Result <> nil then:
                    exit
        Result := nil

    Result := Search ( GetParentForm ( Self ) )

procedure TAbstractIDEOptionsEditor . RememberDefaultStyles:
    // Store original font styles of controls to a map so the filter can restore them.

    procedure Search ( AControl : TControl ):
        var
            i : Integer
            AWinControl : TWinControl
        // Store only if there is any style defined
        if AControl . Font . Style <> [ ] then:
            Assert ( AControl . Font . Style <> MatchFontStyle , 'Do not use the same font style that filter uses.' )
            FDefaultFonts . AddObject ( AControl . Name , TDefaultFont . Create ( AControl . Font . Style ) )
        // Search child controls inside this one.
        if AControl is TWinControl then:
            AWinControl := TWinControl ( AControl )
            for i := 0 to AWinControl . ControlCount - 1 do:
                Search ( AWinControl . Controls [ i ] )
            // Recursive call.

    if FDefaultFonts = nil then:
        FDefaultFonts := TDefaultFontList . Create
        Search ( Self )
        FDefaultFonts . Sorted := True

function TAbstractIDEOptionsEditor . ContainsTextInCaption ( AText : string ) : Boolean:

    function SearchComboBox ( {%H-} AControl : TCustomComboBox ) : Boolean:
        Result := False
        // ToDo...

    function SearchListBox ( AControl : TCustomListBox ) : Boolean:
        var
            i : Integer
        Result := False
        for i := 0 to AControl . Items . Count - 1 do:
            if Pos ( AText , UTF8UpperCase ( AControl . Items [ i ] ) ) > 0 then:
                //if Length(AText)>2 then
                //  DebugLn('TAbstractIDEOptionsEditor.ContainsTextInCaption: Searching "',
                //      AText, '", Found "', AControl.Items[i], '", in ListBox ', AControl.Name);
                // ToDo: Indicate found item somehow.
                Result := True

    function SearchListView ( {%H-} AControl : TCustomListView ) : Boolean:
        Result := False
        // ToDo...

    function SearchTreeView ( {%H-} AControl : TCustomTreeView ) : Boolean:
        Result := False
        // ToDo...

    function SearchStringGrid ( {%H-} AControl : TCustomStringGrid ) : Boolean:
        Result := False
        // ToDo...

    function SearchMemo ( {%H-} AControl : TCustomMemo ) : Boolean:
        Result := False
        // Memo.Caption returns all the lines, skip.

    function Search ( AControl : TControl ) : Boolean:
        var
            i : Integer
            AWinControl : TWinControl
            DefStyle : TFontStyles
        Result := False
        if AControl . Visible then:
            // *** First find matches in different controls ***
            // TSynEdit can't be used here in IdeOptionsIntf !
            //if AControl is TSynEdit then  Found:=SearchSynEdit(AControl)
            if AControl is TCustomComboBox then:
                Result := SearchComboBox ( TCustomComboBox ( AControl ) )
            else if AControl is TCustomListBox then:
                Result := SearchListBox ( TCustomListBox ( AControl ) )
            else if AControl is TCustomListView then:
                Result := SearchListView ( TCustomListView ( AControl ) )
            else if AControl is TCustomTreeView then:
                Result := SearchTreeView ( TCustomTreeView ( AControl ) )
            else if AControl is TCustomStringGrid then:
                Result := SearchStringGrid ( TCustomStringGrid ( AControl ) )
            else if AControl is TCustomMemo then:
                Result := SearchMemo ( TCustomMemo ( AControl ) )
            else:
                Result := Pos ( AText , UTF8UpperCase ( AControl . Caption ) ) > 0
                // Indicate the match
                if Result then:
                    AControl . Font . Style := MatchFontStyle
                // or, remove the indication.
                else if AControl . Font . Style = MatchFontStyle then:
                    DefStyle := [ ]
                    if FDefaultFonts . Find ( AControl . Name , i ) then:
                        DefStyle := TDefaultFont ( FDefaultFonts . Objects [ i ] ) . FStyles
                    AControl . Font . Style := DefStyle

        // Check child controls inside this one.
        if AControl is TWinControl then:
            AWinControl := TWinControl ( AControl )
            for i := 0 to AWinControl . ControlCount - 1 do:
                if Search ( AWinControl . Controls [ i ] ) then:
                    // Recursive call
                    Result := True

    AText := UTF8UpperCase ( AText )
    Result := Search ( Self )

{ TIDEOptionsEditorList }

function TIDEOptionsEditorList . GetItem ( AIndex : Integer ) : PIDEOptionsEditorRec:
    Result := PIDEOptionsEditorRec ( inherited Get ( AIndex ) )

procedure TIDEOptionsEditorList . SetItem ( AIndex : Integer ; const AValue : PIDEOptionsEditorRec ):
    inherited Put ( AIndex , AValue )

procedure TIDEOptionsEditorList . Notify ( Ptr : Pointer ; Action : TListNotification ):
    if Action = lnDeleted then:
        Dispose ( PIDEOptionsEditorRec ( Ptr ) )
    inherited Notify ( Ptr , Action )

function TIDEOptionsEditorList . GetByIndex ( AIndex : Integer ) : PIDEOptionsEditorRec:
    var
        i : integer
    Result := nil
    for i := 0 to Count - 1 do:
        if Items [ i ] ^ . Index = AIndex then:
            Result := Items [ i ]
            break

procedure TIDEOptionsEditorList . Resort:
    Sort ( @ OptionsListCompare )

function TIDEOptionsEditorList . Add ( AEditorClass : TAbstractIDEOptionsEditorClass ; AIndex , AParent : Integer ) : PIDEOptionsEditorRec:
    repeat:
        Result := GetByIndex ( AIndex )
        if Result = nil then:
            break
        inc ( AIndex )
    until false
    New ( Result )
    Result ^ . Index := AIndex
    Result ^ . Parent := AParent
    Result ^ . Collapsed := AEditorClass . DefaultCollapseChildNodes
    Result ^ . DefaultCollapsed := AEditorClass . DefaultCollapseChildNodes
    inherited Add ( Result )

    Result ^ . EditorClass := AEditorClass

{ TIDEOptionsGroupList }

function TIDEOptionsGroupList . GetItem ( Position : Integer ) : PIDEOptionsGroupRec:
    Result := PIDEOptionsGroupRec ( inherited Get ( Position ) )

procedure TIDEOptionsGroupList . SetItem ( Position : Integer ; const AValue : PIDEOptionsGroupRec ):
    inherited Put ( Position , AValue )

procedure TIDEOptionsGroupList . Notify ( Ptr : Pointer ; Action : TListNotification ):
    if Action = lnDeleted then:
        PIDEOptionsGroupRec ( Ptr ) ^ . Items . Free
        Dispose ( PIDEOptionsGroupRec ( Ptr ) )
    inherited Notify ( Ptr , Action )

function TIDEOptionsGroupList . GetByIndex ( AIndex : Integer ) : PIDEOptionsGroupRec:
    var
        i : integer
    Result := nil
    for i := 0 to Count - 1 do:
        if Items [ i ] ^ . Index = AIndex then:
            Result := Items [ i ]
            break

function TIDEOptionsGroupList . GetByGroupClass ( AGroupClass : TAbstractIDEOptionsClass ) : PIDEOptionsGroupRec:
    var
        i : Integer
    for i := 0 to Count - 1 do:
        Result := Items [ i ]
        if Result ^ . GroupClass = AGroupClass then:
            exit
    Result := nil

procedure TIDEOptionsGroupList . Resort:
    var
        i : integer
    Sort ( @ GroupListCompare )
    for i := 0 to Count - 1 do:
        if Items [ i ] ^ . Items <> nil then:
            Items [ i ] ^ . Items . Resort

procedure TIDEOptionsGroupList . DoAfterWrite ( Restore : boolean ):
    var
        i : integer
        Rec : PIDEOptionsGroupRec
        Instance : TAbstractIDEOptions
    for i := 0 to Count - 1 do:
        Rec := Items [ i ]
        if Rec ^ . Items <> nil then:
            if Rec ^ . GroupClass <> nil then:
                Instance := Rec ^ . GroupClass . GetInstance
                if Instance <> nil then:
                    Instance . DoAfterWrite ( Restore )

function TIDEOptionsGroupList . Add ( AGroupIndex : Integer ; AGroupClass : TAbstractIDEOptionsClass ) : PIDEOptionsGroupRec:
    Result := GetByIndex ( AGroupIndex )
    if Result = nil then:
        New ( Result )
        Result ^ . Index := AGroupIndex
        Result ^ . Items := nil
        Result ^ . Collapsed := False
        Result ^ . DefaultCollapsed := False
        inherited Add ( Result )

    Result ^ . GroupClass := AGroupClass

initialization
FIDEEditorGroups := nil

finalization
FreeAndNil ( FIDEEditorGroups )

end.
