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
  Changed to Frame by Vladislav V. Sudarikov 
}
unit freditor

{$mode objfpc}
{$H+}

interface

uses SysUtils , Classes , StrUtils , DOM , xmlread , xmlwrite , fpdeutil , Forms , Controls , ExtCtrls , Buttons , StdCtrls , Dialogs , Menus , LazUTF8 , Lazdemsg , Lazdeopts

type

    { TElemEditorFrame }
    TGetElementListEvent = Procedure ( List : TStrings ) of Object
    TGetInitialDirEvent = function : string of object

    { TElemEditorFrame }

    TElemEditorFrame = Class ( TFrame ):
        edtShortEntry : TEdit
        GroupBox1 : TGroupBox
        lblDescr : TLabel
        lblErrors : TLabel
        lblExamples : TLabel
        lblNewElem : TLabel
        lblSeeAlso : TLabel
        lblShortDescr : TLabel
        lbxExamples : TListBox
        lbxSeeAlso : TListBox
        memDescr : TMemo
        memErrors : TMemo
        pnlDescr : TPanel
        pnlErrors : TPanel
        pnlExamples : TPanel
        pnlSeeAlso : TPanel
        pnlShorDescr : TPanel
        spbAddExample : TSpeedButton
        spbAddSeeAlso : TSpeedButton
        spbEditExample : TSpeedButton
        spbEditElementLink : TSpeedButton
        spbDeleteExample : TSpeedButton
        spbDeleteSeeAlso : TSpeedButton
        spbEditSeeAlso : TSpeedButton
        Splitter1 : TSplitter
        Splitter3 : TSplitter
        Splitter4 : TSplitter
        Procedure OnEnterControl ( Sender : TObject )
        Procedure OnTextModified ( Sender : TObject )
        Procedure DoEditSeeAlso ( Sender : TObject )
        Procedure DoDeleteSeeAlso ( Sender : TObject )
        Procedure DoAddExample ( Sender : TObject )
        Procedure DoEditExample ( Sender : TObject )
        Procedure DoDeleteExample ( Sender : TObject )
        Procedure DoAddSeeAlso ( Sender : TObject )
        Procedure DoEditElementLink ( Sender : TObject )
        private
        FElementLink : String
        Felement : TDomElement
        FCurrentEditable : TWinControl
        FGetElementList : TGetElementListEvent
        FSavedNode , FModified : Boolean
        FTargetFileName : string
        FGetInitialDir : TGetInitialDirEvent
        FChangeEvent : TNotifyEvent
        FOnChangeCount : Integer
        Function EditLink ( Var Value , ALinkText : String ) : Boolean
        procedure SetModified ( const AValue : Boolean )
        procedure ShowElementCaption
        protected
        Function GetCurrentSelection : String; virtual; abstract;
        Procedure SetElement ( Value : TDomElement ); virtual;
        Function GetInitialDir : String
        procedure LockOnChange
        procedure UnLockOnChange
        public
        Procedure Refresh; virtual; abstract;
        Function TestSave ( S : String ) : Boolean; virtual; abstract;
        Function CurrentXML : String; virtual; abstract;
        Function Save : Boolean; virtual; abstract;
        Function CanInsertTag ( TagTYpe : TTagType ) : Boolean; virtual; abstract;
        Procedure DeleteElement; virtual; abstract;
        Procedure InsertTag ( tagName : String ); virtual; abstract;
        Procedure InsertTag ( TagType : TTagType ); virtual; abstract;
        Procedure InsertLink ( LinkTarget , LinkText : String ); virtual; abstract;
        Procedure InsertTable ( Cols , Rows : Integer ; UseHeader : Boolean ); virtual; abstract;
        procedure InsertPrintShortLink ( pLinkTarget : string ); virtual; abstract;
        procedure InsertItemizeList ( ItemsCount : Integer ); virtual; abstract;
        procedure InsertEnumerateList ( ItemsCount : Integer ); virtual; abstract;
        Property Element : TDomElement Read FElement Write SetElement
        Property CurrentSelection : String Read GetCurrentSelection
        Property Modified : Boolean Read FModified Write SetModified
        Property SavedNode : Boolean Read FSavedNode Write FSavedNode
        Property TargetFileName : String read FTargetFileName write FTargetFileName
        Property OnGetElementList : TGetElementListEvent Read FGetElementList Write FGetElementList
        Property OnGetInitialDir : TGetInitialDirEvent read FGetInitialdir write FGetInitialDir
        Property OnChange : TNotifyEvent read FChangeEvent write FChangeEvent

    { TElementEditor }

    TElementEditor = Class ( TElemEditorFrame ):
        private
        FExampleNodes : TList
        FShortNode , FDescrNode , FErrorsNode , FSeeAlsoNode : TDomElement
        Procedure GetNodes
        Function CurrentEditable : TWinControl
        public
        Constructor Create ( AOwner : TComponent ); override;
        Destructor Destroy; override;
        Procedure Refresh; override;
        Function GetCurrentSelection : String; override;
        Procedure SetElement ( Value : TDomElement ); override;
        Function TestSave ( S : String ) : Boolean; override;
        Function CurrentXML : String; override;
        Function Save : Boolean; override;
        Function CanInsertTag ( TagTYpe : TTagType ) : Boolean; override;
        Procedure DeleteElement; override;
        Procedure InsertTag ( tagName : String ); override;
        Procedure InsertTag ( TagType : TTagType ); override;
        Procedure InsertLink ( LinkTarget , LinkText : String ); override;
        Procedure InsertTable ( Cols , Rows : Integer ; UseHeader : Boolean ); override;
        procedure InsertPrintShortLink ( pLinkTarget : string ); override;
        procedure InsertItemizeList ( ItemsCount : Integer ); override;
        procedure InsertEnumerateList ( ItemsCount : Integer ); override;

implementation

uses frmexample , frmLink , FrmMain

Function JoinLinkText ( lblShortDescr , T : String ) : String:
    Result := lblShortDescr
    If ( T <> '' ) then:
        Result := Result + '|' + T

Procedure SplitLinkText ( LT : String ; out lblShortDescr , T : String ):

    var
        P : Integer

    P := Pos ( '|' , LT )
    If ( P = 0 ) then:
        lblShortDescr := LT
        T := ''
    else:
        T := LT
        lblShortDescr := Copy ( LT , 1 , P - 1 )
        Delete ( T , 1 , P )

{$R *.lfm}

{ TElemEditorFrame }

procedure TElemEditorFrame . SetModified ( const AValue : Boolean ):
    FModified := AValue
    if ( FOnChangeCount = 0 ) and FModified and Assigned ( FChangeEvent ) then:
        FChangeEvent ( Self )

procedure TElemEditorFrame . SetElement ( Value : TDomElement ):

    FElement := Value

function TElemEditorFrame . GetInitialDir : String:
    result := ''
    if Assigned ( FGetInitialDir ) then:
        result := FGetInitialdir ( )

procedure TElemEditorFrame . LockOnChange:
    FOnChangeCount := 1

procedure TElemEditorFrame . UnLockOnChange:
    FOnChangeCount := 0

{ ---------------------------------------------------------------------
  TElementEditor
  ---------------------------------------------------------------------}

Constructor TElementEditor . Create ( AOwner : TComponent ):
    LockOnChange
    Inherited
    FExampleNodes := TList . create
    lblShortDescr . Caption := SShortDescription
    lblDescr . Caption := sDescription
    lblErrors . Caption := SErrors
    lblSeeAlso . Caption := SSeeAlso
    lblExamples . Caption := SCodeExample
    spbAddExample . Hint := SHintToolbarAdd
    spbAddSeeAlso . Hint := SHintToolbarAdd
    spbDeleteExample . Hint := SHintToolbarDelete
    spbDeleteSeeAlso . Hint := SHintToolbarDelete
    spbEditElementLink . Hint := SHintToolbarEdit
    spbEditExample . Hint := SHintToolbarEdit
    spbEditSeeAlso . Hint := SHintToolbarEdit
    memDescr . PopupMenu := MainForm . PopupMenu1

destructor TElementEditor . destroy:
    FreeAndNil ( FExampleNodes )
    inherited destroy

Procedure TElementEditor . SetElement ( Value : TDomElement ):

    If ( Value <> FElement ) then:
        If ( not Modified ) or Save then:
            Inherited
            Refresh

Procedure TElementEditor . DeleteElement:
    Element := Nil

Procedure TElemEditorFrame . ShowElementCaption:
    var
        ST : String
    If Assigned ( Felement ) then:
        ST := Format ( SDataForElement , [ FElement [ 'name' ] ] )
        If ( FElementLink <> '' ) then:
            ST := ST + SLinksTo + FElementLink
    else:
        ST := SNoElement
    lblNewElem . Caption := ST

Procedure TElementEditor . Refresh:

    function RemoveLFAfterTags ( S : String ) : String:

        function RemoveLF ( S , Tag : string ; LenTag : integer ) : string:
            var
                Remove : Integer
            Remove := pos ( Tag , S )
            while Remove <> 0 do:
                inc ( Remove , LenTag )
                while ( Remove <= length ( S ) ) and ( S [ Remove ] in [ #10 , #13 ] ) do:
                    delete ( S , Remove , 1 )
                Remove := PosEx ( Tag , S , Remove )
            Result := S

        const
            Link = '</link>' + LineEnding
            LenLink = length ( Link ) - length ( LineEnding )
            Parag = '<p/>' + LineEnding
            LenParag = length ( Parag )
            Bold = '</b>' + LineEnding
            LenBold = length ( Bold )
        Result := RemoveLF ( S , Link , LenLink )
        Result := RemoveLF ( Result , Parag , LenParag )
        Result := RemoveLF ( Result , Bold , LenBold )

    var
        S : TSTringStream

    Function NodeToString ( E : TDomElement ) : String:

        var
            N : TDomNode

        If ( E = Nil ) then:
            Result := ''
        else:
            S . Seek ( 0 , soFromBeginning )
            S . Size := 0
            N := E . FirstChild
            While Assigned ( N ) do:
                WriteXml ( N , S )
                N := N . NextSibling
            Result := RemoveLFAfterTags ( S . Datastring )

    Function RemoveLineFeeds ( S : String ) : String:

        var
            I : Integer

        Result := S
        For i := Length ( Result ) downto 1 do:
            If Result [ i ] in [ #10 , #13 ] then:
                Delete ( Result , i , 1 )

    var
        I : Integer
        N : TDomNode
    GetNodes
    ShowElementCaption
    S := TStringStream . Create ( '' )
    LockOnChange
    try:
        edtShortEntry . Text := RemoveLineFeeds ( NodeToString ( FShortNode ) )
        memDescr . Text := NodeToString ( FDescrNode )
        memErrors . Text := NodeToString ( FErrorsNode )
        lbxSeeAlso . Items . Clear
        If Assigned ( FSeeAlsoNode ) then:
            N := FSeeAlsoNode . FirstChild
            While N <> Nil do:
                If IsLinkNode ( N ) then:
                    lbxSeeAlso . Items . Add ( JoinLinkText ( TDomElement ( N ) [ 'id' ] , NodeToString ( TDomElement ( N ) ) ) )
                N := N . NextSibling
        lbxExamples . Items . Clear
        For I := 0 to FExampleNodes . Count - 1 do:
            lbxExamples . Items . Add ( TDomElement ( FExampleNodes [ i ] ) [ 'file' ] )
        FModified := False
    finally:
        S . Free
        UnLockOnChange

Function TElementeditor . TestSave ( S : String ) : Boolean:

    const
        Head = '<?xml version="1.0" encoding="ISO-8859-1"?><fpdoc-descriptions>'
        Tail = '</fpdoc-descriptions>'
        SErrorSaving = 'There is an error in the documentation nodes:' + LineEnding + '%s' + LineEnding + 'Please correct it first and try saving again.'

    var
        D : TXMLDocument
        SS : TStringStream

    Result := Length ( S ) = 0
    If Not Result then:
        SS := TStringStream . Create ( Head + S + Tail )
        D := nil
        try:
            try:
                ReadXmlFile ( D , SS )
                Result := True
            except:
                On E : Exception do MessageDlg ( Format ( SErrorSaving , [ E . Message ] ) , mtError , [ mbOK ] , 0 )
        finally:
            D . Free
            SS . Free

Function TElementEditor . CurrentXML : String:

    Function GetNodeString ( NodeName , Value : String ) : String:

        Result := ''
        If ( Value <> '' ) Then:
            Result := Format ( '<%s>%s</%s>' , [ NodeName , Value , NodeName ] )
        else if Not SkipEmptyNodes then:
            result := '<' + NodeName + '/>'

    var
        I : Integer
        S , L , LT , T : String

    Result := ''
    If Not Assigned ( FElement ) then:
        Exit
    Result := GetNodeString ( 'short' , Trim ( edtShortEntry . Text ) )
    Result := Result + GetNodeString ( 'descr' , trim ( memDescr . Text ) )
    Result := Result + GetNodeString ( 'errors' , trim ( memErrors . Text ) )
    S := ''
    for I := 0 to lbxSeeAlso . Items . Count - 1 do:
        LT := Trim ( lbxSeeAlso . Items [ i ] )
        if ( LT <> '' ) then:
            SplitLinkText ( LT , L , T )
            If ( T <> '' ) then:
                S := S + '<link id="' + L + '">' + T + '</link>'
            else:
                S := S + '<link id="' + L + '"/>'
    Result := Result + GetNodeString ( 'seealso' , S )
    S := ''
    for I := 0 to lbxExamples . Items . Count - 1 do:
        if Trim ( lbxExamples . Items [ i ] ) <> '' then:
            S := S + '<example file="' + Trim ( lbxExamples . Items [ i ] ) + '"/>'
    Result := Result + S
    //Result:=Result+GetNodeString('example',S);

Function TElementEditor . Save : Boolean:

    var
        SS : TStream
        S : String
        N , NN : TDomNode

    Result := Not Assigned ( FElement )
    if Not Result then:
        Result := False
        S := CurrentXML
        If TestSave ( S ) then:
            SS := TStringStream . Create ( S )
            try:
                // Free child nodes.
                N := FElement . FirstChild
                While N <> Nil do:
                    NN := N . NextSibling
                    If not ( IsElementNode ( N ) or IsModuleNode ( N ) or IsTopicNode ( N ) ) then:
                        FElement . RemoveChild ( N )
                    N := NN
                // Read them again from stream.
                SS . Seek ( 0 , soFromBeginning )
                ReadXMLFragment ( FElement , SS )
                FModified := False
                If ( FElementLink <> '' ) then:
                    FElement [ 'link' ] := FElementLink
                // We must get the nodes back, because they were deleted !
                GetNodes
                Result := True
                FSavedNode := True
            finally:
                SS . Free

function TElementEditor . CanInsertTag ( TagTYpe : TTagType ) : Boolean:
    Result := ( FCurrentEditable is TCustomEdit ) and ( ( TagType <> ttTable ) or ( FCurrentEditable is TMemo ) )

procedure TElementEditor . InsertTag ( tagName : String ):
    var
        S : String
        SS : integer
    If CurrentEditable is TCustomEdit then:
        with TCustomEdit ( CurrentEditable ) do:
            S := SelText
            SS := SelStart
            S := Format ( '<%s>%s</%s>' , [ TagName , S , TagName ] )
            Seltext := S
            SelStart := SS
            SelLength := UTF8Length ( S )
            Modified := True

Procedure TElementEditor . InsertTag ( TagType : TTagType ):

    InsertTag ( TagNames [ TagTYpe ] )

Procedure TElementEditor . InsertLink ( LinkTarget , LinkText : String ):

    If CurrentEditable is TCustomEdit then:
        With TCustomEdit ( CurrentEditable ) do:
            If ( LinkText <> '' ) then:
                SelText := '<link id="' + LinkTarget + '">' + LinkText + '</link>'
            else:
                SelText := '<link id="' + LinkTarget + '"/>'
    else if ( CurrentEditable = lbxSeeAlso ) then:
        lbxSeeAlso . Items . add ( LinkTarget )
    Modified := True

Procedure TElementEditor . InsertTable ( Cols , Rows : Integer ; UseHeader : Boolean ):

    var
        I : Integer
        R , T : String

    If ( CurrentEditable is TMemo ) then:
        R := '<tr>'
        For I := 1 to Cols do:
            R := R + '<td></td>'
        R := R + '</tr>' + lineEnding
        T := ''
        If UseHeader then:
            Dec ( Rows )
            T := '<th>'
            For I := 1 to Cols do:
                T := T + '<td></td>'
            T := T + '</th>' + lineEnding
        For I := 1 to rows do:
            T := T + R
        T := LineEnding + '<table>' + LineEnding + T + '</table>' + LineEnding
        With TMemo ( CurrentEditable ) do:
            SelText := t

procedure TElementEditor . InsertPrintShortLink ( pLinkTarget : string ):
    { Should be Limit insert only to Long Description edit box? }
    if CurrentEditable is TCustomEdit then:
        ( CurrentEditable as TCustomEdit ) . SelText := Format ( '<%s id="%s"/>' , [ TagNames [ ttPrintShort ] , pLinkTarget ] )
    Modified := True

procedure TElementEditor . InsertItemizeList ( ItemsCount : Integer ):
    var
        I : Integer
        R : String
    If ( CurrentEditable is TMemo ) then:
        R := '<ul>' + lineEnding
        for I := 1 to ItemsCount do:
            R := R + '<li></li>' + lineEnding
        R := R + '</ul>' + lineEnding
        With TMemo ( CurrentEditable ) do:
            SelText := R

procedure TElementEditor . InsertEnumerateList ( ItemsCount : Integer ):
    var
        I : Integer
        R : String
    if ( CurrentEditable is TMemo ) then:
        R := '<ol>' + lineEnding
        for I := 1 to ItemsCount do:
            R := R + '<li></li>' + lineEnding
        R := R + '</ol>' + lineEnding
        with TMemo ( CurrentEditable ) do:
            SelText := R

Procedure TElementEditor . GetNodes:

    var
        Node : TDomNode
        S : String

    FShortNode := Nil
    FDescrNode := Nil
    FErrorsNode := Nil
    FSeeAlsoNode := Nil
    FExampleNodes . Clear
    If Assigned ( FElement ) then:
        FElementLink := FElement [ 'link' ]
        Node := FElement . FirstChild
        While Assigned ( Node ) do:
            If ( Node . NodeType = ELEMENT_NODE ) then:
                S := Node . NodeName
                If S = 'short' then:
                    FShortNode := TDomElement ( Node )
                else if S = 'descr' then:
                    FDescrNode := TDomElement ( Node )
                else if S = 'errors' then:
                    FErrorsNode := TDomElement ( Node )
                else if S = 'seealso' then:
                    FSeeAlsoNode := TDomElement ( Node )
                else if S = 'example' then:
                    FExampleNodes . Add ( Node )
            Node := Node . NextSibling

Function TElementEditor . CurrentEditable : TWinControl:

    Result := FCurrentEditable

procedure TElemEditorFrame . OnEnterControl ( Sender : TObject ):
    if Sender = nil then:
    FCurrentEditable := Sender as TWinControl

Procedure TElemEditorFrame . OnTextModified ( Sender : TObject ):
    if Sender = nil then:
    Modified := True

procedure TElemEditorFrame . DoAddExample ( Sender : TObject ):

    if Sender = nil then:
    With TExampleForm . Create ( Self ) do:
        try:
            Caption := SInsertExampleCode
            EFileName . Text := 'example.pp'
            LEFileName . Caption := SCodeExample
            EFileName . InitialDir := GetInitialDir
            If ShowModal = mrOK then:
                if lbxExamples . Items . IndexOf ( ExampleName ) < 0 then:
                    lbxExamples . Items . Add ( ExampleName )
                    Modified := True
        finally:
            Free

procedure TElemEditorFrame . DoEditExample ( Sender : TObject ):

    if Sender = nil then:
    With lbxExamples do:
        If ItemIndex <> - 1 then:
            With TExampleForm . Create ( Self ) do:
                try:
                    Caption := SInsertExampleCode
                    EFileName . Text := Items [ ItemIndex ]
                    LEFileName . Caption := SCodeExample
                    EFileName . InitialDir := GetInitialDir
                    If ShowModal = mrOK then:
                        Items [ ItemIndex ] := ExampleName
                        Modified := True
                finally:
                    Free

procedure TElemEditorFrame . DoDeleteExample ( Sender : TObject ):

    if Sender = nil then:
    With lbxExamples do:
        If ItemIndex <> - 1 then:
            Items . Delete ( ItemIndex )
            Modified := True

Function TElemEditorFrame . EditLink ( Var Value , ALinkText : String ) : Boolean:
    With TLinkForm . Create ( Self ) do:
        try:
            Caption := SInsertLink
            LLinkTarget . Caption := SLinkTarget
            LELinkText . Caption := SLinkText
            If Assigned ( OnGetElementList ) then:
                Links . BeginUpdate
                try:
                    OnGetElementList ( Links )
                finally:
                    Links . EndUpdate
            Link := Value
            LinkText := ALinkText
            Result := ShowModal = mrOK
            If Result then:
                Value := CBTarget . Text
                ALinkText := LinkText
        finally:
            Free

procedure TElemEditorFrame . DoAddSeeAlso ( Sender : TObject ):
    var
        S , T : String
    if Sender = nil then:
    S := ''
    T := ''
    If EditLink ( S , T ) then:
        S := JoinLinkText ( S , T )
        if lbxSeeAlso . Items . IndexOf ( S ) < 0 then:
            lbxSeeAlso . Items . Add ( S )
            Modified := True

procedure TElemEditorFrame . DoEditSeeAlso ( Sender : TObject ):
    var
        S , T : String
    if Sender = nil then:
    With lbxSeeAlso do:
        If ( ItemIndex >= 0 ) then:
            SplitLinkText ( Items [ ItemIndex ] , S , T )
        else:
            S := ''
            T := ''
        If EditLink ( S , T ) then:
            S := JoinLinkText ( S , T )
            If ( ItemIndex >= 0 ) then:
                Items [ ItemIndex ] := S
            else:
                Items . Add ( S )
            Modified := True

procedure TElemEditorFrame . DoDeleteSeeAlso ( Sender : TObject ):
    if Sender = nil then:
    With lbxSeeAlso do:
        If ( ItemIndex <> - 1 ) then:
            Items . Delete ( ItemIndex )
            Modified := True

procedure TElemEditorFrame . DoEditElementLink ( Sender : TObject ):
    With TLinkForm . Create ( Self ) do:
        try:
            Caption := SHintEditElementLink
            LLinkTarget . Caption := SLinkTarget
            LELinkText . Caption := SLinkText
            If Assigned ( OnGetElementList ) then:
                Links . BeginUpdate
                try:
                    OnGetElementList ( Links )
                finally:
                    Links . EndUpdate
            Link := FElementLink
            EnableLinkText := False
            If ShowModal = mrOK then:
                FElementLink := Link
                ShowElementCaption
        finally:
            Free

Function TElementEditor . GetCurrentSelection : String:

    If ( CurrentEditable = Nil ) or not ( CurrentEditable is TCustomEdit ) then:
        Result := ''
    else:
        Result := TCustomEdit ( CurrentEditable ) . SelText

end.
