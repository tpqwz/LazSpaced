unit Editors

{$MODE Delphi}

// Utility unit for the advanced Virtual Treeview demo application which contains the implementation of edit link
// interfaces used in other samples of the demo.

interface

uses LCLIntf , delphicompat , Messages , SysUtils , Classes , Graphics , Controls , Forms , Dialogs , StdCtrls , Laz . VirtualTrees , Buttons , ExtCtrls , MaskEdit , LCLType , EditBtn

type
    // Describes the type of value a property tree node stores in its data property.
    TValueType = ( vtNone , vtString , vtPickString , vtNumber , vtPickNumber , vtMemo , vtDate )

    //----------------------------------------------------------------------------------------------------------------------

type
    // Node data record for the the document properties treeview.
    PPropertyData = ^ TPropertyData
    TPropertyData = record:
        ValueType : TValueType
        Value : String
        // This value can actually be a date or a number too.
        Changed : Boolean

    // Our own edit link to implement several different node editors.

    { TPropertyEditLink }

    TPropertyEditLink = class ( TInterfacedObject , IVTEditLink ):
        private
        FEdit : TWinControl
        // One of the property editor classes.
        FTree : TLazVirtualStringTree
        // A back reference to the tree calling.
        FNode : PVirtualNode
        // The node being edited.
        FColumn : Integer
        // The column of the node being edited.
        protected
        procedure EditExit ( Sender : TObject )
        procedure EditKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        public
        destructor Destroy; override;
        function BeginEdit : Boolean; stdcall;
        function CancelEdit : Boolean; stdcall;
        function EndEdit : Boolean; stdcall;
        function GetBounds : TRect; stdcall;
        function PrepareEdit ( Tree : TBaseVirtualTree ; Node : PVirtualNode ; Column : TColumnIndex ) : Boolean; stdcall;
        procedure ProcessMessage ( var Message : TMessage ); stdcall;
        procedure SetBounds ( R : TRect ); stdcall;

    //----------------------------------------------------------------------------------------------------------------------

type
    TPropertyTextKind = ( ptkText , ptkHint )

    // The following constants provide the property tree with default data.

const
    // Types of editors to use for a certain node in VST3.
    // Title
    // Theme
    // Category
    // Keywords
    // Template
    // Page count
    // Word count
    // Character count
    // Lines
    // Paragraphs
    // Scaled
    // Links to update
    // Comments
    // Author
    // Most recently saved by
    // Revision number
    // Primary application
    // Company name
    // Creation date
    // Most recently saved at
    // Last print
    ValueTypes : array [ 0 .. 1 , 0 .. 12 ] of TValueType = ( ( vtString , vtString , vtPickString , vtMemo , vtNone , vtNone , vtNone , vtNone , vtNone , vtNone , vtNone , vtNone , vtMemo ) , ( vtString , vtNone , vtNumber , vtPickString , vtString , vtNone , vtDate , vtNone , vtNone , vtNone , vtNone , vtNone , vtNone ) )

    // types of editors to use for a certain node in VST3
    // Title
    // Theme
    // Category
    // Keywords
    // Template
    // Page count
    // Word count
    // Character count
    // Lines
    // Paragraphs
    // Scaled
    // Links to update
    // Comments
    // Author
    // Most recently saved by
    // Revision number
    // Primary application
    // Company name
    // Creation date
    // Most recently saved at
    // Last print
    DefaultValue : array [ 0 .. 1 , 0 .. 12 ] of String = ( ( 'Virtual Treeview' , 'native Delphi controls' , 'Virtual Controls' , 'virtual, treeview, VCL' , 'no template used' , '> 900' , '?' , '~ 1.000.000' , '~ 28.000' , '' , 'False' , 'www.delphi-gems.com' , 'Virtual Treeview is much more than a simple treeview.' ) , ( 'Dipl. Ing. Mike Lischke' , 'Mike Lischke' , '3.0' , 'Delphi' , '' , 'July 1999' , 'January 2002' , '' , '' , '' , '' , '' , '' ) )

    // Fixed strings for property tree (VST3).
    // first (upper) subtree
    // second (lower) subtree
    // the remaining 5 entries are not used
    PropertyTexts : array [ 0 .. 1 , 0 .. 12 , TPropertyTextKind ] of string = ( ( ( 'Title' , 'Title of the file or document' ) , ( 'Theme' , 'Theme of the file or document' ) , ( 'Category' , 'Category of theme' ) , ( 'Keywords' , 'List of keywords which describe the content of the file' ) , ( 'Template' , 'Name of the template which was used to create the document' ) , ( 'Page count' , 'Number of pages in the document' ) , ( 'Word count' , 'Number of words in the document' ) , ( 'Character count' , 'Number of characters in the document' ) , ( 'Lines' , 'Number of lines in the document' ) , ( 'Paragraphs' , 'Number of paragraphs in the document' ) , ( 'Scaled' , 'Scaling of the document for output' ) , ( 'Links to update' , 'Links which must be updated' ) , ( 'Comments' , 'Description or comments for the file' ) ) , ( ( 'Author' , 'name of the author of the file or document' ) , ( 'Most recently saved by' , 'Name of the person who has saved the document last' ) , ( 'Revision number' , 'Revision number of the file or document' ) , ( 'Primary application' , 'Name of the application which is primarily used to create this kind of file' ) , ( 'Company name' , 'Name of the company or institution' ) , ( 'Creation date' , 'Date when the file or document was created' ) , ( 'Most recently saved at' , 'Date when the file or document was saved the last time' ) , ( 'Last print' , 'Date when the file or document was printed the last time' ) , ( '' , '' ) , ( '' , '' ) , ( '' , '' ) , ( '' , '' ) , ( '' , '' ) ) )

    //----------------------------------------------------------------------------------------------------------------------

type
    PGridData = ^ TGridData
    TGridData = record:
        ValueType : array [ 0 .. 3 ] of TValueType
        // one for each column
        Value : array [ 0 .. 3 ] of Variant
        Changed : Boolean

    // Our own edit link to implement several different node editors.

    { TGridEditLink }

    TGridEditLink = class ( TPropertyEditLink , IVTEditLink ):
        public
        function EndEdit : Boolean; stdcall;
        function PrepareEdit ( Tree : TBaseVirtualTree ; Node : PVirtualNode ; Column : TColumnIndex ) : Boolean; stdcall;

    //----------------------------------------------------------------------------------------------------------------------

implementation

uses PropertiesDemo , GridDemo

//----------------- TPropertyEditLink ----------------------------------------------------------------------------------

// This implementation is used in VST3 to make a connection beween the tree
// and the actual edit window which might be a simple edit, a combobox
// or a memo etc.

destructor TPropertyEditLink . Destroy:

    Application . ReleaseComponent ( FEdit )
    inherited

//----------------------------------------------------------------------------------------------------------------------

procedure TPropertyEditLink . EditExit ( Sender : TObject ):
    FTree . EndEditNode

type
    TVirtualStringTreeAccess = class ( TLazVirtualStringTree )

procedure TPropertyEditLink . EditKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    var
        CanAdvance : Boolean
        node : PVirtualNode
        col : TColumnIndex
        GetStartColumn : function ( ConsiderAllowFocus : Boolean = False ) : TColumnIndex of object
        GetNextColumn : function ( Column : TColumnIndex ; ConsiderAllowFocus : Boolean = False ) : TColumnIndex of object
        GetNextNode : TGetNextNodeProc

    CanAdvance := true

    case Key of:
        VK_ESCAPE:
            if CanAdvance then:
                FTree . CancelEditNode
                Key := 0

        VK_RETURN:
            if CanAdvance then:
                FTree . InvalidateNode ( FNode )
                if ( ssShift in Shift ) then:
                    node := FTree . GetPreviousVisible ( FNode , True )
                else:
                    node := FTree . GetNextVisible ( FNode , True )
                FTree . EndEditNode
                if node <> nil then:
                    FTree . FocusedNode := node
                Key := 0
                if FTree . CanEdit ( FTree . FocusedNode , FTree . FocusedColumn ) then:
                    {$PUSH}
                    {$OBJECTCHECKS OFF}
                    TVirtualStringTreeAccess ( FTree ) . DoEdit
                {$POP}

        VK_UP , VK_DOWN:
            // Consider special cases before finishing edit mode.
            CanAdvance := Shift = [ ]
            if FEdit is TComboBox then:
                CanAdvance := CanAdvance and not TComboBox ( FEdit ) . DroppedDown
            //todo: there's no way to know if date is being edited in LCL
            //if FEdit is TDateEdit then
            //  CanAdvance := CanAdvance and not TDateEdit(FEdit).DroppedDown;

            if CanAdvance then:
                // Forward the keypress to the tree. It will asynchronously change the focused node.
                PostMessage ( FTree . Handle , WM_KEYDOWN , Key , 0 )
                Key := 0

        VK_TAB:
            if CanAdvance then:
                FTree . InvalidateNode ( FNode )
                if ssShift in Shift then:
                    GetStartColumn := FTree . Header . Columns . GetLastVisibleColumn
                    GetNextColumn := FTree . Header . Columns . GetPreviousVisibleColumn
                    GetNextNode := FTree . GetPreviousVisible
                else:
                    GetStartColumn := FTree . Header . Columns . GetFirstVisibleColumn
                    GetNextColumn := FTree . Header . Columns . GetNextVisibleColumn
                    GetNextNode := FTree . GetNextVisible

                // Advance to next/previous visible column/node.
                node := FNode
                col := GetNextColumn ( FColumn , True )
                repeat:
                    // Find a column for the current node which can be focused.
                    while ( col > NoColumn ) and {$PUSH} {$OBJECTCHECKS OFF} not TVirtualStringTreeAccess ( FTree ) . DoFocusChanging ( FNode , node , FColumn , col ) {$POP} do:
                        col := GetNextColumn ( col , True )

                    if col > NoColumn then:
                        // Set new node and column in one go.
                        {$PUSH}
                        {$OBJECTCHECKS OFF}
                        TVirtualStringTreeAccess ( FTree ) . SetFocusedNodeAndColumn ( node , col )
                        {$POP}
                        Break

                    // No next column was accepted for the current node. So advance to next node and try again.
                    node := GetNextNode ( node )
                    col := GetStartColumn ( )
                until node = nil

                FTree . EndEditNode
                Key := 0
                if node <> nil then:
                    FTree . FocusedNode := node
                    FTree . FocusedColumn := col
                if FTree . CanEdit ( FTree . FocusedNode , FTree . FocusedColumn ) then:
                    {$PUSH}
                    {$OBJECTCHECKS OFF}
                    with TVirtualStringTreeAccess ( FTree ) do:
                        EditColumn := FocusedColumn
                        DoEdit
                {$POP}

//----------------------------------------------------------------------------------------------------------------------

function TPropertyEditLink . BeginEdit : Boolean; stdcall:
    Result := True
    FEdit . Show
    FEdit . SetFocus

//----------------------------------------------------------------------------------------------------------------------

function TPropertyEditLink . CancelEdit : Boolean; stdcall:
    Result := True
    FEdit . Hide

//----------------------------------------------------------------------------------------------------------------------

function TPropertyEditLink . EndEdit : Boolean; stdcall:
    var
        Data : PPropertyData
        Buffer : array [ 0 .. 1024 ] of Char
        S : String

    Result := True

    Data := FTree . GetNodeData ( FNode )
    if FEdit is TComboBox then:
        S := TComboBox ( FEdit ) . Text
    else:
        if FEdit is TCustomEdit then:
            S := TCustomEdit ( FEdit ) . Text
        else:
            raise Exception . Create ( 'Unknow edit control' )

    if S <> Data . Value then:
        Data . Value := S
        Data . Changed := True
        FTree . InvalidateNode ( FNode )
    FEdit . Hide
    FTree . SetFocus

//----------------------------------------------------------------------------------------------------------------------

function TPropertyEditLink . GetBounds : TRect; stdcall:
    Result := FEdit . BoundsRect

//----------------------------------------------------------------------------------------------------------------------

function TPropertyEditLink . PrepareEdit ( Tree : TBaseVirtualTree ; Node : PVirtualNode ; Column : TColumnIndex ) : Boolean; stdcall:
    var
        Data : PPropertyData

    Result := True
    FTree := Tree as TLazVirtualStringTree
    FNode := Node
    FColumn := Column

    // determine what edit type actually is needed
    FEdit . Free
    FEdit := nil
    Data := FTree . GetNodeData ( Node )
    case Data . ValueType of:
        vtString:
            FEdit := TEdit . Create ( nil )
            with FEdit as TEdit do:
                Visible := False
                Parent := Tree
                Text := Data . Value
        vtPickString:
            FEdit := TComboBox . Create ( nil )
            with FEdit as TComboBox do:
                Visible := False
                Parent := Tree
                Text := Data . Value
                Items . Add ( Text )
                Items . Add ( 'Standard' )
                Items . Add ( 'Additional' )
                Items . Add ( 'Win32' )
        vtNumber:
            FEdit := TMaskEdit . Create ( nil )
            with FEdit as TMaskEdit do:
                Visible := False
                Parent := Tree
                EditMask := '9999'
                Text := Data . Value
        vtPickNumber:
            FEdit := TComboBox . Create ( nil )
            with FEdit as TComboBox do:
                Visible := False
                Parent := Tree
                Text := Data . Value
        vtMemo:
            FEdit := TComboBox . Create ( nil )
            // In reality this should be a drop down memo but this requires
            // a special control.
            with FEdit as TComboBox do:
                Visible := False
                Parent := Tree
                Text := Data . Value
                Items . Add ( Data . Value )
        vtDate:
            FEdit := TDateEdit . Create ( nil )
            with FEdit as TDateEdit do:
                Visible := False
                Parent := Tree
                Date := StrToDate ( Data . Value )
        else:
            Result := False
    if Result then:
        FEdit . OnKeyDown := EditKeyDown
        FEdit . OnExit := EditExit

//----------------------------------------------------------------------------------------------------------------------

procedure TPropertyEditLink . ProcessMessage ( var Message : TMessage ); stdcall:
    FEdit . WindowProc ( Message )

//----------------------------------------------------------------------------------------------------------------------

procedure TPropertyEditLink . SetBounds ( R : TRect ); stdcall:
    var
        Dummy : Integer

    // Since we don't want to activate grid extensions in the tree (this would influence how the selection is drawn)
    // we have to set the edit's width explicitly to the width of the column.
    FTree . Header . Columns . GetColumnBounds ( FColumn , Dummy , R . Right )
    if FEdit is TDateEdit then:
        R . Right := R . Right - TDateEdit ( FEdit ) . ButtonWidth
    FEdit . BoundsRect := R

//---------------- TGridEditLink ---------------------------------------------------------------------------------------

function TGridEditLink . EndEdit : Boolean:

    var
        Data : PGridData
        Buffer : array [ 0 .. 1024 ] of Char
        //S: WideString;
        S : String
        I : Integer
        D : TDateTime

    Result := True
    Data := FTree . GetNodeData ( FNode )
    if FEdit is TComboBox then:
        S := TComboBox ( FEdit ) . Text
        if S <> Data . Value [ FColumn - 1 ] then:
            Data . Value [ FColumn - 1 ] := S
            Data . Changed := True
    else if FEdit is TMaskEdit then:
        I := StrToInt ( Trim ( TMaskEdit ( FEdit ) . EditText ) )
        if I <> Data . Value [ FColumn - 1 ] then:
            Data . Value [ FColumn - 1 ] := I
            Data . Changed := True
    else if FEdit is TCustomEdit then:
        S := TCustomEdit ( FEdit ) . Text
        if S <> Data . Value [ FColumn - 1 ] then:
            Data . Value [ FColumn - 1 ] := S
            Data . Changed := True
    else if FEdit is TDateEdit then:
        D := TDateEdit ( FEdit ) . Date
        if D <> Data . Value [ FColumn - 1 ] then:
            Data . Value [ FColumn - 1 ] := D
            Data . Changed := True
    else:
        raise Exception . Create ( 'Unknow Edit Control' )

    if Data . Changed then:
        FTree . InvalidateNode ( FNode )
    FEdit . Hide

//----------------------------------------------------------------------------------------------------------------------

function TGridEditLink . PrepareEdit ( Tree : TBaseVirtualTree ; Node : PVirtualNode ; Column : TColumnIndex ) : Boolean:

    var
        Data : PGridData
        TempText : String
    Result := True
    FTree := Tree as TLazVirtualStringTree
    FNode := Node
    FColumn := Column

    // Determine what edit type actually is needed.
    FEdit . Free
    FEdit := nil
    Data := FTree . GetNodeData ( Node )
    case Data . ValueType [ FColumn - 1 ] of:
        vtString:
            FEdit := TEdit . Create ( nil )
            with FEdit as TEdit do:
                Visible := False
                Parent := Tree
                TempText := Data . Value [ FColumn - 1 ]
                Text := TempText
                OnKeyDown := EditKeyDown
        vtPickString:
            FEdit := TComboBox . Create ( nil )
            with FEdit as TComboBox do:
                Visible := False
                Parent := Tree
                TempText := Data . Value [ FColumn - 1 ]
                Text := TempText
                // Here you would usually do a lookup somewhere to get
                // values for the combobox. We only add some dummy values.
                case FColumn of:
                    2:
                        Items . Add ( 'John' )
                        Items . Add ( 'Mike' )
                        Items . Add ( 'Barney' )
                        Items . Add ( 'Tim' )
                    3:
                        Items . Add ( 'Doe' )
                        Items . Add ( 'Lischke' )
                        Items . Add ( 'Miller' )
                        Items . Add ( 'Smith' )
                OnKeyDown := EditKeyDown
        vtNumber:
            FEdit := TMaskEdit . Create ( nil )
            with FEdit as TMaskEdit do:
                Visible := False
                Parent := Tree
                EditMask := '9999;0; '
                TempText := Data . Value [ FColumn - 1 ]
                Text := TempText
                OnKeyDown := EditKeyDown
        vtPickNumber:
            FEdit := TComboBox . Create ( nil )
            with FEdit as TComboBox do:
                Visible := False
                Parent := Tree
                TempText := Data . Value [ FColumn - 1 ]
                Text := TempText
                OnKeyDown := EditKeyDown
        vtMemo:
            FEdit := TComboBox . Create ( nil )
            // In reality this should be a drop down memo but this requires
            // a special control.
            with FEdit as TComboBox do:
                Visible := False
                Parent := Tree
                TempText := Data . Value [ FColumn - 1 ]
                Text := TempText
                Items . Add ( Data . Value [ FColumn - 1 ] )
                OnKeyDown := EditKeyDown
        vtDate:
            FEdit := TDateEdit . Create ( nil )
            with FEdit as TDateEdit do:
                Visible := False
                Parent := Tree
                Date := StrToDate ( Data . Value [ FColumn - 1 ] )
                OnKeyDown := EditKeyDown
        else:
            Result := False

//----------------------------------------------------------------------------------------------------------------------

end.
