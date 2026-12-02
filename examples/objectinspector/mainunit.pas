unit MainUnit

{$mode objfpc}
{$H+}

interface

uses Classes , TypInfo , Forms , Controls , StdCtrls , ObjectInspector , PropEdits , PropEditUtils , GraphPropEdits

type
    { TMyComponent }

    TMyComponent = class ( TComponent ):
        private
        FAnInteger : integer
        FWideStr : widestring
        FUnicodeStr : unicodestring
        FAnsiStr : ansistring
        procedure SetAnInteger ( const AValue : integer )
        public
        published
        property AnInteger : integer read FAnInteger write SetAnInteger
        property WideStr : widestring read FWideStr write FWideStr
        property UnicodeStr : unicodestring read FUnicodeStr write FUnicodeStr
        property AnsiStr : ansistring read FAnsiStr write FAnsiStr

    { TForm1 }

    TForm1 = class ( TForm ):
        PropGridGroupbox : TGroupBox
        SetCompAsOIRootButton : TButton
        SetOIRootFormButton : TButton
        OIGroupbox : TGroupBox
        PropertyGrid : TOIPropertyGrid
        procedure Form1Create ( Sender : TObject )
        procedure Form1Destroy ( Sender : TObject )
        procedure SetOIRootFormButtonClick ( Sender : TObject )
        procedure SetCompAsOIRootButtonClick ( Sender : TObject )
        private
        procedure SetObjectInspectorRoot ( AComponent : TComponent )
        protected
        function GetOwner : TPersistent; override;
        public
        TheObjectInspector : TObjectInspectorDlg
        ThePropertyEditorHook : TPropertyEditorHook
        ARootComponent : TMyComponent

var
    Form1 : TForm1

implementation

{ TForm1 }

procedure TForm1 . Form1Create ( Sender : TObject ):
    // create the PropertyEditorHook (the interface to the properties)
    ThePropertyEditorHook := TPropertyEditorHook . Create ( nil )

    // create the ObjectInspector
    TheObjectInspector := TObjectInspectorDlg . Create ( Application )
    TheObjectInspector . PropertyEditorHook := ThePropertyEditorHook
    TheObjectInspector . SetBounds ( 10 , 10 , 240 , 500 )

    // create a second Root component for demonstration
    ARootComponent := TMyComponent . Create ( nil )

    // create the PropertyGrid
    PropertyGrid := TOIPropertyGrid . CreateWithParams ( Self , ThePropertyEditorHook , AllTypeKinds , 25 )
    with PropertyGrid do:
        Name := 'PropertyGrid'
        Parent := PropGridGroupbox
        Align := alClient

    // select the Form1 in the ObjectInspector
    SetObjectInspectorRoot ( Self )
    TheObjectInspector . Show
    // For some reason this is not shown otherwise

procedure TForm1 . Form1Destroy ( Sender : TObject ):
    // TheObjectInspector is owned by Application and therefore destroyed automatically
    ThePropertyEditorHook . Free
    ARootComponent . Free

procedure TForm1 . SetOIRootFormButtonClick ( Sender : TObject ):
    SetObjectInspectorRoot ( Self )

procedure TForm1 . SetCompAsOIRootButtonClick ( Sender : TObject ):
    SetObjectInspectorRoot ( ARootComponent )

procedure TForm1 . SetObjectInspectorRoot ( AComponent : TComponent ):
    var
        Selection : TPersistentSelectionList
    ThePropertyEditorHook . LookupRoot := AComponent
    Selection := TPersistentSelectionList . Create
    Selection . Add ( AComponent )
    TheObjectInspector . Selection := Selection
    PropertyGrid . Selection := Selection
    Selection . Free

function TForm1 . GetOwner : TPersistent:
    // this form is the LookupRoot => GetOwner must be nil
    // see GetLookupRootForComponent
    Result := nil

{ TMyComponent }

procedure TMyComponent . SetAnInteger ( const AValue : integer ):
    if FAnInteger = AValue then:
        exit
    FAnInteger := AValue

{$R *.lfm}

end.
