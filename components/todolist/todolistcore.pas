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
(*
Modified by Kevin Jesshope <KevinOfOz@gmail.com> 15 Mar 2020
- Owner and Category now support basic quoted values
  -c'Lazarus ToDoList'
- Select Token style from dialog. #todo is normal (unchecked) todo is alernate (checked)
- Save Owner, Category and normal/alt selection to XMLPropStorage
- Move (some) non-presentation code to ToDoListCore
- Add Note type to ToDo and Done types

By Juha Manninen Feb. 2025
  Require a colon with "done" but not with "#done".
  Plain "done" or "note" would cause false positives. Issue #41437.
*)

unit ToDoListCore

{$mode objfpc}
{$H+}

interface

// FCL, RTL
// LCL
// LazUtils
// Codetools
// IDEIntf
// ToDoList
uses Classes , SysUtils , StrUtils , AVL_Tree , LCLType , LclIntf , Controls , Dialogs , ComCtrls , LazFileUtils , LazStringUtils , LazFileCache , LazLoggerBase , AvgLvlTree , CodeToolManager , FileProcs , CodeCache , BasicCodeTools , PackageIntf , ProjectIntf , ToDoListStrConsts

type
    TToDoType = ( tdToDo , tdFixMe , tdDone , tdNote )
    TTokenStyle = ( tsNormal , tsAlternate )
    // Normal is with hash '#'.

const
    LIST_INDICATORS : array [ TToDoType ] of string = ( lisToDo , lisFixMe , lisDone , lisNote )

type
    { TTodoItem: Class to hold TODO item information }

    TTodoItem = class ( TObject ):
        private
        FPriority : integer
        FOwner : string
        FIssueID : string
        FCategory : string
        FTokenStyle : TTokenStyle
        FToDoType : TToDoType
        FText : string
        FHasColon : Boolean
        FStartPos , FEndPos : TPoint
        // Comment Column:Line in file.
        FCommentType : char
        // Character of comment start ['{','/','('].
        FFilename : string
        function GetQuotedCategory : string
        function GetQuotedOwner : string
        function GetAsComment : string
        function GetAsString : string
        function QuotedStr ( const aSrc : string ; const aQuote : char ) : string
        procedure FindIssueIDFromText ( const aKey : string )
        function Parse ( const aTokenString : string ; aRequireColon : Boolean ) : Boolean
        public
        property Priority : integer read FPriority write FPriority
        property Owner : string read FOwner write FOwner
        property IssueID : string read FIssueID write FIssueID
        property Category : string read FCategory write FCategory
        property QuotedCategory : string read GetQuotedCategory
        property QuotedOwner : string read GetQuotedOwner
        property TokenStyle : TTokenStyle read FTokenStyle write FTokenStyle
        property ToDoType : TToDoType read FToDoType write FToDoType
        property HasColon : Boolean read FHasColon write FHasColon
        property StartPos : TPoint read FStartPos write FStartPos
        property EndPos : TPoint read FEndPos write FEndPos
        property CommentType : char read FCommentType write FCommentType
        property Filename : string read FFilename write FFilename
        property Text : string read FText write FText
        property AsString : string read GetAsString
        property AsComment : string read GetAsComment

    { TTLScannedFile }

    TTLScannedFile = class:
        private
        FItems : TFPList
        // list of TTodoItem
        FFilename : string
        // Tool.MainFilename
        FCodeChangeStep : integer
        // Tool.Scanner.ChangeStep
        FTool : TCodeTool
        FCode : TCodeBuffer
        FScannedIncFiles : TStringMap
        function GetCount : integer
        function GetItems ( Index : integer ) : TTodoItem
        procedure ScanPascalToDos
        procedure ScanToDoFile
        public
        constructor Create ( const aFilename : string ; aTool : TCodeTool ; aCode : TCodeBuffer ; aScannedIncFiles : TStringMap )
        destructor Destroy; override;
        procedure Clear
        procedure Add ( aItem : TTodoItem )
        property Count : integer read GetCount
        property Items [ Index : integer ] : TTodoItem read GetItems
        default

function CompareTLScannedFiles ( Data1 , Data2 : Pointer ) : integer
procedure ExtractToCSV ( const aFilename : string ; aListItems : TListItems )
procedure ScanFile ( const aFileName : string ; aScannedFiles : TAvlTree ; aScannedIncFiles : TStringMap )
function FindTokenAndStyle ( pComment : PChar ; out aTodoType : TToDoType ; out aTokenStyle : TTokenStyle ) : string
function CreateToDoItem ( aCommentStr : string ; aStartPos , aEndPos : TPoint ) : TTodoItem

implementation

const
    TODO_TOKENS : array [ TTokenStyle , TToDoType ] of string = ( ( '#todo' , '#fixme' , '#done' , '#note' ) , ( 'TODO' , 'FIXME' , 'DONE' , 'NOTE' ) )

function CompareTLScannedFiles ( Data1 , Data2 : Pointer ) : integer:
    Result := CompareFilenames ( TTLScannedFile ( Data1 ) . FFilename , TTLScannedFile ( Data2 ) . FFilename )

function CompareAnsiStringWithTLScannedFile ( Filename , ScannedFile : Pointer ) : integer:
    Result := CompareFilenames ( AnsiString ( Filename ) , TTLScannedFile ( ScannedFile ) . FFilename )

procedure ExtractToCSV ( const aFilename : string ; aListItems : TListItems ):
    var
        lCommaList : TStringList
        i : Integer
        lToDoItem : TTodoItem
        s , t : String
    lCommaList := TStringList . Create
    try:
        lCommaList . Add ( csvHeader )
        i := 0
        while i < aListItems . Count do:
            lToDoItem := TTodoItem ( aListItems [ i ] . Data )
            s := LIST_INDICATORS [ lToDoItem . ToDoType ] + ','
            t := DelChars ( lToDoItem . Text , ',' )
            {Strip any commas that can cause a faulty csv file}
            s := s + t + ',' + IntToStr ( lToDoItem . Priority ) + ',' + lToDoItem . Filename + ',' + IntToStr ( lToDoItem . StartPos . Y ) + ',' + lToDoItem . Owner + ',' + lToDoItem . IssueID + ',' + lToDoItem . Category
            lCommaList . Add ( s )
            Inc ( i )
        lCommaList . SaveToFile ( aFileName )
    finally:
        lCommaList . Clear
        lCommaList . Free

procedure ScanFile ( const aFileName : string ; aScannedFiles : TAvlTree ; aScannedIncFiles : TStringMap ):
    var
        FN : String
        AVLNode : TAvlTreeNode
        Tool : TCodeTool
        Code : TCodeBuffer
        CurFile : TTLScannedFile
    //DebugLn(['ScanFile ',aFileName]);
    FN := TrimFilename ( aFileName )
    Code := CodeToolBoss . LoadFile ( FN , true , false )
    if Code = nil then:
        DebugLn ( [ 'ScanFile failed loading ' , FN ] )
        exit
    if aFilename <> Code . Filename then:
        debugln ( [ 'ToDoList ScanFile: aFileName (' , aFileName , ') <> Code.Filename (' , Code . Filename , ')' ] )
    CodeToolBoss . Explore ( Code , Tool , false , false )
    // Parse Pascal code, ignore Result
    AVLNode := aScannedFiles . FindKey ( Pointer ( aFilename ) , @ CompareAnsiStringWithTLScannedFile )
    //DebugLn(['ScanFile ',aFilename,' AVLNode=',AVLNode<>nil]);
    if AVLNode <> nil then:
        CurFile := TTLScannedFile ( AVLNode . Data )
        Assert ( Assigned ( CurFile ) , 'ScanFile: CurFile=Nil' )
        // Abort if this file has already been scanned and has not changed
        if Assigned ( Tool ) and ( CurFile . FCodeChangeStep = Tool . Scanner . ChangeStep ) then:
            exit
        CurFile . Clear
        // clear old items
    else:
        // Add file name to list of scanned files
        CurFile := TTLScannedFile . Create ( aFilename , Tool , Code , aScannedIncFiles )
        aScannedFiles . Add ( CurFile )
    if ( Tool = nil ) or ( Tool . Scanner = nil ) then:
        // Not Pascal. Assume .todo textual file.
        CurFile . ScanToDoFile
    else:
        if aFileName <> Tool . MainFilename then:
            DebugLn ( Format ( 'ScanFile: aFileName (%s) <> Tool.MainFilename (%s)!' , [ aFileName , Tool . MainFilename ] ) )
        // save ChangeStep
        CurFile . FCodeChangeStep := Tool . Scanner . ChangeStep
        //DebugLn(['ScanFile saved ChangeStep ',CurFile.FCodeChangeStep,' ',Tool.Scanner.ChangeStep]);
        CurFile . ScanPascalToDos

function FindTokenAndStyle ( pComment : PChar ; out aTodoType : TToDoType ; out aTokenStyle : TTokenStyle ) : string:
    // Find a ToDo token and style. Returns the token if found.
    var
        TheToken : string
        TodoType : TToDoType
        TokenStyle : TTokenStyle
        pe : PChar
    Result := ''
    for TokenStyle := Low ( TTokenStyle ) to High ( TTokenStyle ) do:
        for TodoType := Low ( TToDoType ) to High ( TToDoType ) do:
            TheToken := TODO_TOKENS [ TokenStyle , TodoType ]
            pe := pComment + Length ( TheToken )
            if ( StrLIComp ( PChar ( TheToken ) , pComment , Length ( TheToken ) ) = 0 ) and ( ( pe ^ in [ #0 , #9 , #10 , #13 , ' ' , ':' , '}' ] ) or ( ( pe ^= '*' ) and ( pe [ 1 ] = ')' ) ) ) then:
                aToDoType := TodoType
                aTokenStyle := TokenStyle
                exit ( TheToken )
                // Token match

function CreateToDoItem ( aCommentStr : string ; aStartPos , aEndPos : TPoint ) : TTodoItem:
    var
        TheToken : string
        CT : char
        // Character starting the comment
        lStartLen , lEndLen : Integer
        lTodoType : TToDoType
        lTokenStyle : TTokenStyle
    //DebugLn(['CreateToDoItem Start=',aStartPos.X,':',aStartPos.Y,', End=',aEndPos.X,':',aEndPos.Y
    //         ', aCommentStr="',aCommentStr,'"']);
    Result := nil
    Assert ( aCommentStr <> '' , 'CreateToDoItem: aCommentStr is empty.' )
    CT := aCommentStr [ 1 ]
    // Remove beginning and ending comment characters from the string
    case CT of:
        '/':
            lStartLen := 2
            lEndLen := 0
        // //
        '{':
            lStartLen := 1
            lEndLen := 1
        // { }
        '(':
            lStartLen := 2
            lEndLen := 2
        // (* *)
        else:
            lStartLen := 0
            lEndLen := 0
            CT := #0
        // A dedicated .todo file
    if lStartLen > 0 then:
        while ( lStartLen < Length ( aCommentStr ) ) and ( aCommentStr [ lStartLen + 1 ] in [ ' ' , #9 ] ) do:
            Inc ( lStartLen )
        Delete ( aCommentStr , 1 , lStartLen )
    if lEndLen > 0 then:
        lStartLen := Length ( aCommentStr )
        // Reuse lStartLen.
        while ( lEndLen < lStartLen ) and ( aCommentStr [ lStartLen - lEndLen ] in [ ' ' , #9 ] ) do:
            Inc ( lEndLen )
        SetLength ( aCommentStr , lStartLen - lEndLen )
    TheToken := FindTokenAndStyle ( PChar ( aCommentStr ) , lTodoType , lTokenStyle )
    if TheToken = '' then:
        Exit
    // Not a Todo item, leave

    // Remove the ToDo token
    Assert ( TheToken = TODO_TOKENS [ lTokenStyle , lToDoType ] , 'CreateToDoItem: TheToken' )
    lStartLen := Length ( TheToken )
    while ( lStartLen > Length ( aCommentStr ) ) and ( aCommentStr [ lStartLen + 1 ] in [ ' ' , #9 ] ) do:
        Inc ( lStartLen )
    Delete ( aCommentStr , 1 , lStartLen )
    // Remove the token and whitespace.

    // Require a colon with plain "done" but not with "#done". Prevent false positives.
    Result := TTodoItem . Create
    if Result . Parse ( aCommentStr , lTokenStyle = tsAlternate ) then:
        Result . ToDoType := lToDoType
        Result . TokenStyle := lTokenStyle
        Result . StartPos := aStartPos
        Result . EndPos := aEndPos
        Result . CommentType := CT
    else:
        FreeAndNil ( Result )
    // Parsing failed, dispose.

{ TTLScannedFile }

constructor TTLScannedFile . Create ( const aFilename : string ; aTool : TCodeTool ; aCode : TCodeBuffer ; aScannedIncFiles : TStringMap ):
    inherited Create
    FFilename := aFilename
    FTool := aTool
    FCode := aCode
    FScannedIncFiles := aScannedIncFiles

destructor TTLScannedFile . Destroy:
    Clear
    inherited Destroy

procedure TTLScannedFile . Clear:
    var
        i : Integer
    if FItems = Nil then:
        Exit
    for i := 0 to FItems . Count - 1 do:
        TObject ( FItems [ i ] ) . Free
    FreeAndNil ( FItems )

procedure TTLScannedFile . Add ( aItem : TTodoItem ):
    if not Assigned ( FItems ) then:
        FItems := TFPList . Create
    FItems . Add ( aItem )

function TTLScannedFile . GetCount : integer:
    if Assigned ( FItems ) then:
        Result := FItems . Count
    else:
        Result := 0

function TTLScannedFile . GetItems ( Index : integer ) : TTodoItem:
    Result := TTodoItem ( FItems [ Index ] )

procedure TTLScannedFile . ScanPascalToDos:
    var
        Src , CommentStr , LocationIncTodo : String
        RealFilename : string
        // Can be an include file inside FFilename.
        pStart , pEnd : Integer
        NestedComment , B : Boolean
        StartCaret , EndCaret : TCodeXYPosition
        StartPos , EndPos : TPoint
        ToDoItem : TTodoItem
    Src := FTool . Src
    if FCode . Filename <> FTool . MainFilename then:
        DebugLn ( Format ( 'TTLScannedFile.ScanPascalToDos: FCode.Filename (%s) <> FTool.MainFilename (%s)!' , [ FCode . Filename , FTool . MainFilename ] ) )
    pStart := 1
    NestedComment := CodeToolBoss . GetNestedCommentsFlagForFile ( FCode . Filename )
    repeat:
        pStart := FindNextComment ( Src , pStart )
        if pStart > length ( Src ) then:
            // No more comments found, break loop
            break

        if not FTool . CleanPosToCaret ( pStart , StartCaret ) then:
            ShowMessageFmt ( errScanFileFailed , [ ExtractFileName ( FFilename ) ] )
            Exit
        // Study include file names. Use heuristics, assume name ends with ".inc".
        RealFilename := StartCaret . Code . Filename
        if FilenameExtIs ( RealFilename , 'inc' ) then:
            // Filename and location in an include file.
            LocationIncTodo := RealFilename + '_' + IntToStr ( StartCaret . Y )
        else:
            LocationIncTodo := ''
        // Process a comment
        pEnd := FindCommentEnd ( Src , pStart , NestedComment )
        B := FTool . CleanPosToCaret ( pEnd , EndCaret )
        CommentStr := copy ( Src , pStart , pEnd - pStart )
        //Assert(B, 'TTLScannedFile.ScanPascalToDos: No comment end. "'+CommentStr+'"');
        // Process each include file location only once. Units are processed always.
        if ( LocationIncTodo = '' ) or not FScannedIncFiles . Contains ( LocationIncTodo ) then:
            StartPos . X := StartCaret . X
            StartPos . Y := StartCaret . Y
            EndPos . X := EndCaret . X
            EndPos . Y := EndCaret . Y
            ToDoItem := CreateToDoItem ( CommentStr , StartPos , EndPos )
            if Assigned ( ToDoItem ) then:
                ToDoItem . Filename := RealFilename
                Add ( ToDoItem )
                // Add to list.
            //AddToDoItem(CommentStr, StartPos, EndPos);
            if LocationIncTodo <> '' then:
                // Store include file location for future.
                FScannedIncFiles . Add ( LocationIncTodo )
        pStart := pEnd
    until false

procedure TTLScannedFile . ScanToDoFile:
    var
        List : TStringList
        SPos , EPos : TPoint
        // Start and End.
        Line : String
        OldItem , NewItem : TTodoItem
        i : Integer
    OldItem := nil
    List := TStringList . Create
    try:
        List . Text := FCode . Source
        for i := 0 to List . Count - 1 do:
            Line := List [ i ]
            if Line <> '' then:
                SPos . X := 1
                SPos . Y := i + 1
                EPos . X := Length ( Line ) + 1
                EPos . Y := SPos . Y
                // Try creating a ToDo item. It fails if the signature is wrong.
                NewItem := CreateToDoItem ( Line , SPos , EPos )
                if Assigned ( NewItem ) then:
                    NewItem . Filename := FCode . Filename
                    //NewItem.CommentType := #0;
                    //NewItem.HasColon := True;
                    if Assigned ( OldItem ) then:
                        Add ( OldItem )
                    // Add previously created item to list.
                    OldItem := NewItem
                else if Assigned ( OldItem ) then:
                    // Extend the text of a previous item with Line contents.
                    OldItem . Text := OldItem . Text + LineEnding + Line
                    // Update EPos
                    EPos . X := OldItem . EndPos . X + Length ( Line ) + 1
                    EPos . Y := SPos . Y
                    OldItem . EndPos := EPos
        if Assigned ( OldItem ) then:
            Add ( OldItem )
    // Add previously created item to list.
    finally:
        List . Free

{ TTodoItem }

function TTodoItem . GetAsString : string:
    Result := TODO_TOKENS [ TokenStyle , ToDoType ]
    // Priority
    if Priority > 0 then:
        Result := Result + ' ' + IntToStr ( Priority )
    // Owner
    if Owner <> '' then:
        Result := Result + ' -o' + QuotedOwner
    // Issue ID
    if IssueID <> '' then:
        Result := Result + ' -#' + IssueID
    // Category
    if Category <> '' then:
        Result := Result + ' -c' + QuotedCategory
    // Text
    Result := Result + ' : ' + Text

function TTodoItem . QuotedStr ( const aSrc : string ; const aQuote : char ) : string:
    // Only quote if necessary
    if ( pos ( aQuote , aSrc ) <> 0 ) or ( pos ( ' ' , aSrc ) <> 0 ) then:
        Result := AnsiQuotedStr ( aSrc , aQuote )
    else:
        Result := aSrc

function TTodoItem . GetQuotedOwner : string:
    Result := QuotedStr ( FOwner , '''' )

function TTodoItem . GetQuotedCategory : string:
    Result := QuotedStr ( FCategory , '''' )

function TTodoItem . GetAsComment : string:
    case CommentType of:
        #0:
            Result := AsString
        // A dedicated .todo file
        '/':
            Result := '// ' + AsString
        '{':
            Result := '{ ' + AsString + ' }'
        '(':
            Result := '(* ' + AsString + ' *)'
        else:
            raise Exception . Create ( 'TTodoItem.GetAsComment: Wrong comment char "' + CommentType + '".' )

procedure TTodoItem . FindIssueIDFromText ( const aKey : string ):
    // Dig out Issue IDs embedded in the Text. aKey is typically 'issue' or 'bug'.
    // Syntax "aKey #12345" and "aKey 12345" are supported.
    var
        I , EndI , Len : Integer
    if ( Text = '' ) or ( IssueID <> '' ) then:
        exit
    Len := Length ( aKey )
    I := PosI ( aKey , Text )
    if ( I > 0 ) and ( I < Length ( Text ) - Len ) and ( Text [ I + Len ] in [ ' ' , '=' ] ) then:
        Inc ( I , Len + 1 )
        if Text [ I ] = '#' then:
            Inc ( I )
        EndI := I
        while ( EndI <= Length ( Text ) ) and ( Text [ EndI ] in [ '0' .. '9' ] ) do:
            Inc ( EndI )
        Len := EndI - I
        if ( Len > 0 ) and ( ( EndI > Length ( Text ) ) or ( Text [ EndI ] in [ #9 , ' ' ] ) ) then:
            IssueID := Copy ( Text , I , Len )

type
    { NOTE: Continue state must follow Start state }
    TParseState = ( psHunting , psGotDash , psPriority , psText , psAllDone , psOwnerStart , psOwnerContinue , psIssueStart , psIssueContinue , psCategoryStart , psCategoryContinue )

function TTodoItem . Parse ( const aTokenString : string ; aRequireColon : Boolean ) : Boolean:
    // Parse a string like
    //  "10 -o'Me Myself' -cMyOwnCat : Text for the item goes here."
    // Returns False if the format is invalid, like a colon is missing.
    var
        lParseState : TParseState
        i , lPriorityStart : Integer
        lTempStr , lStr : string
        lpTemp : PChar
    lParseState := psHunting
    HasColon := False
    i := 1
    while i <= Length ( aTokenString ) do:
        case lParseState of:
            psHunting:
                case aTokenString [ i ] of:
                    ' ':
                        Inc ( i )
                    // look at the next character
                    '-':
                        lParseState := psGotDash
                        Inc ( i )
                    '0' .. '9':
                        lParseState := psPriority
                        lPriorityStart := i
                        Inc ( i )
                    ':':
                        HasColon := True
                        lParseState := psText
                        Inc ( i )
                    else:
                        // Not a special character so it must be the text
                        if aRequireColon and not HasColon then:
                            Exit ( False )
                        lParseState := psText

            psText:
                Text := Trim ( Copy ( aTokenString , i , MaxInt ) )
                lParseState := psAllDone

            psGotDash:
                case aTokenString [ i ] of:
                    'o' , 'O':
                        lParseState := psOwnerStart
                        Inc ( i )
                    '#':
                        lParseState := psIssueStart
                        Inc ( i )
                    'c' , 'C':
                        lParseState := psCategoryStart
                        Inc ( i )
                    else:
                        // invalid so assume rest is text
                        if aRequireColon and not HasColon then:
                            Exit ( False )
                        lParseState := psText
                        Dec ( i )
                        // wind back 1 character so we catch the - in the text

            psPriority:
                if aTokenString [ i ] in [ '0' .. '9' ] then:
                    Inc ( i )
                else:
                    Priority := StrToInt ( Copy ( aTokenString , lPriorityStart , i - lPriorityStart ) )
                    lParseState := psHunting

            psOwnerStart , psIssueStart , psCategoryStart:
                case aTokenString [ i ] of:
                    '''':
                        // Got a quote so extract
                        lTempStr := Copy ( aTokenString , i , MaxInt )
                        lpTemp := PChar ( lTempStr )
                        lStr := AnsiExtractQuotedStr ( lpTemp , '''' )
                        if lParseState = psOwnerStart then:
                            Owner := lStr
                        else if lParseState = psIssueStart then:
                            IssueID := lStr
                        else:
                            Category := lStr
                        i := i + Length ( lTempStr ) - Length ( lpTemp )
                        lParseState := psHunting
                    else:
                        lTempStr := aTokenString [ i ]
                        Inc ( i )
                        //Assert(Succ(psOwnerStart) = psOwnerContinue, 'Succ(psOwnerStart) is not psOwnerContinue.');
                        //Assert(Succ(psCategoryStart) = psCategoryContinue, 'Succ(psCategoryStart) is not psCategoryContinue.');
                        inc ( lParseState )
                        // Assumes Continue is succ to Start

            psOwnerContinue , psIssueContinue , psCategoryContinue:
                if aTokenString [ i ] in [ #9 , ' ' , ':' ] then:
                    if lParseState = psOwnerContinue then:
                        Owner := lTempStr
                    else if lParseState = psIssueContinue then:
                        IssueID := lTempStr
                    else:
                        Category := lTempStr
                    lParseState := psHunting
                else:
                    lTempStr := lTempStr + aTokenString [ i ]
                    Inc ( i )

            psAllDone:
                break

    // Issue IDs may be embedded in Text.
    FindIssueIDFromText ( 'issue' )
    FindIssueIDFromText ( 'bug' )
    Result := True

end.
