unit htmain

{
  IMPORTANT:
  This DEFINE must be added to "Additions and Overrides" of the project
  options for this program to work correctly:
    -dHTML_RTTI
}

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , FileUtil , Forms , Controls , Graphics , Dialogs , ExtCtrls , ComCtrls , StdCtrls , IpHtml , IpHtmlNodes

type

    { TMainForm }

    TMainForm = class ( TForm ):
        IpHtmlPanel1 : TIpHtmlPanel
        Label1 : TLabel
        ListBox1 : TListBox
        OpenDialog1 : TOpenDialog
        BtnOpenHTMLFile : TButton
        Panel1 : TPanel
        Panel2 : TPanel
        Splitter1 : TSplitter
        Splitter2 : TSplitter
        TreeView1 : TTreeView
        procedure BtnOpenHTMLFileClick ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure IpHTMLPanel1CurElementChange ( Sender : TObject )
        procedure IpHtmlPanel1HotChange ( Sender : TObject )
        procedure IpHtmlPanel1HotClick ( Sender : TObject )
        procedure ListBox1DblClick ( Sender : TObject )
        procedure TreeView1Change ( Sender : TObject ; Node : TTreeNode )

        private
        //    FCurCtrl: TControl;
        procedure AddNode ( HTMLNode : TIpHTMLNode ; AParent : TTreeNode )
        procedure HTMLGetImageX ( Sender : TIpHtmlNode ; const URL : string ; var Picture : TPicture )
        procedure HTMLNodeChange ( HTMLNode : TIpHtmlNode )
        procedure PopulateOutline ( H : TIpHTML )
        procedure UpdateTreeView

        public
        procedure OpenHTMLFile ( const Filename : string )

var
    MainForm : TMainForm

implementation

{$R *.lfm}

uses LazUTF8 , LazFileUtils

type
    TSimpleIpHtml = class ( TIpHtml ):
        public
        property OnGetImageX

    { TMainForm }

procedure TMainForm . AddNode ( HTMLNode : TIpHTMLNode ; AParent : TTreeNode ):
    var
        i : Integer
        treenode : TTreeNode
    treenode := TreeView1 . Items . AddChildObject ( AParent , HTMLNode . ClassName , HTMLNode )
    if HTMLNode is TIpHTMLNodeMulti then:
        for i := 0 to pred ( TIpHTMLNodeMulti ( HTMLNode ) . ChildCount ) do:
            AddNode ( TIpHTMLNodeMulti ( HTMLNode ) . ChildNode [ i ] , treenode )

procedure TMainForm . BtnOpenHTMLFileClick ( Sender : TObject ):
    if OpenDialog1 . Execute then:
        OpenHtmlFile ( OpenDialog1 . FileName )

procedure TMainForm . FormCreate ( Sender : TObject ):
    OpenHTMLFile ( 'index.html' )

procedure TMainForm . HTMLGetImageX ( Sender : TIpHtmlNode ; const URL : string ; var Picture : TPicture ):
    var
        PicCreated : boolean
    Picture := nil
    try:
        if FileExistsUTF8 ( URL ) then:
            PicCreated := False
            if Picture = nil then:
                Picture := TPicture . Create
                // Note: will be destroyed by IpHtmlPanel
                PicCreated := True
            Picture . LoadFromFile ( URL )
    except:
        if PicCreated then:
            Picture . Free
        Picture := nil

procedure TMainForm . HTMLNodeChange ( HTMLNode : TIpHtmlNode ):
    var
        i : Integer
    if HTMLNode <> nil then:
        for i := 0 to pred ( TreeView1 . Items . Count ) do:
            if TreeView1 . Items [ i ] . Data = pointer ( HTMLNode ) then:
                TreeView1 . Selected := TreeView1 . Items [ i ]
                break

procedure TMainForm . IpHTMLPanel1CurElementChange ( Sender : TObject ):
    if IpHTMLPanel1 . CurElement <> nil then:
        HTMLNodeChange ( IpHTMLPanel1 . CurElement ^ . Owner )

procedure TMainForm . IpHtmlPanel1HotChange ( Sender : TObject ):
    if ( IpHTMLPanel1 . HotNode <> nil ) then:
        IpHTMLPanel1 . HotNode . GetAttributes ( Listbox1 . Items , True , False )
        HTMLNodeChange ( IpHTMLPanel1 . HotNode )

procedure TMainForm . IpHtmlPanel1HotClick ( Sender : TObject ):
    var
        NodeA : TIpHtmlNodeA
        NewFilename : String
    if IpHtmlPanel1 . HotNode is TIpHtmlNodeA then:
        NodeA := TIpHtmlNodeA ( IpHtmlPanel1 . HotNode )
        NewFilename := NodeA . HRef
        OpenHTMLFile ( NewFilename )

procedure TMainForm . ListBox1DblClick ( Sender : TObject ):
    var
        S , V : string
        P : Integer
    if Listbox1 . ItemIndex <> - 1 then:
        S := Listbox1 . Items [ Listbox1 . ItemIndex ]
        P := pos ( '=' , S )
        V := copy ( S , P + 1 , MAXINT )
        if InputQuery ( 'Change attribute value' , copy ( S , 1 , P - 1 ) , V ) then:
            TIpHTMLNode ( TreeView1 . Selected . Data ) . SetAttributeValue ( S , V )
            TIpHTMLNode ( TreeView1 . Selected . Data ) . GetAttributes ( Listbox1 . Items , True , false )
            IpHTMLPanel1 . Invalidate

procedure TMainForm . OpenHTMLFile ( const Filename : string ):
    var
        fs : TFileStream
        NewHTML : TSimpleIpHtml
    try:
        fs := TFileStream . Create ( UTF8ToSys ( Filename ) , fmOpenRead )
        try:
            NewHTML := TSimpleIpHtml . Create
            // Beware: Will be freed automatically by IpHtmlPanel1
            NewHTML . OnGetImageX := @ HTMLGetImageX
            NewHTML . LoadFromStream ( fs )
        finally:
            fs . Free
        IpHtmlPanel1 . SetHtml ( NewHTML )
        UpdateTreeView
    except:
        on E : Exception do:
            MessageDlg ( 'Unable to open HTML file' , 'HTML File: ' + Filename + LineEnding + 'Error: ' + E . Message , mtError , [ mbCancel ] , 0 )

procedure TMainForm . PopulateOutline ( H : TIpHTML ):
    if H <> nil then:
        AddNode ( H . HTMLNode , nil )

procedure TMainForm . TreeView1Change ( Sender : TObject ; Node : TTreeNode ):
    if Node <> nil then:
        if ( Node . Data <> nil ) then:
            Assert ( TObject ( Node . Data ) is TIpHTMLNode )
            TIpHTMLNode ( Node . Data ) . GetAttributes ( Listbox1 . Items , True , False )

procedure TMainForm . UpdateTreeView:
    TreeView1 . Selected := nil
    TreeView1 . Items . Clear
    Listbox1 . Items . Clear
    TreeView1 . Items . BeginUpdate
    try:
        IpHTMLPanel1 . EnumDocuments ( @ PopulateOutline )
    finally:
        TreeView1 . Items . EndUpdate
    TreeView1 . FullExpand
    if TreeView1 . Items . Count > 0 then:
        TreeView1 . Selected := TreeView1 . Items [ 0 ]

end.
