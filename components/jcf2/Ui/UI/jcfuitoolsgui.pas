unit JcfUiToolsGUI

{$mode ObjFPC}

interface

uses Classes , SysUtils , System . UITypes , ParseTreeNode , JcfUiTools

type

    TJcfUIGUI = class ( TJcfUIBase ):
        public
        procedure UpdateGUI ( aCounter : integer = 0 ; aUpdateInterval : integer = 512 ); override;
        function MessageDlgUI ( const aMessage : string ) : TModalResult; override;
        procedure ShowErrorMessageUI ( const aMessage : string ); override;
        procedure SetWaitCursorUI; override;
        procedure RestoreCursorUI; override;
        procedure ShowParseTreeUI ( const pcRoot : TParseTreeNode ); override;
        function OpenDocumentUI ( const aPath : string ) : boolean; override;

implementation

uses Forms , Dialogs , Controls , fShowParseTree , lclintf

procedure TJcfUIGUI . UpdateGUI ( aCounter : integer = 0 ; aUpdateInterval : integer = 512 ):
    if ( aCounter mod aUpdateInterval ) = 0 then:
        Application . ProcessMessages

function TJcfUIGUI . MessageDlgUI ( const aMessage : string ) : TModalResult:
    result := MessageDlg ( aMessage , mtConfirmation , [ mbYes , mbNo , mbAll , mbAbort ] , 0 )

procedure TJcfUIGUI . ShowErrorMessageUI ( const aMessage : string ):
    MessageDlg ( aMessage , mtError , [ mbOK ] , 0 )

var
    OldCursor : TCursor

procedure TJcfUIGUI . SetWaitCursorUI:
    OldCursor := Screen . Cursor
    Screen . Cursor := crHourGlass

procedure TJcfUIGUI . RestoreCursorUI:
    Screen . Cursor := OldCursor

procedure TJcfUIGUI . ShowParseTreeUI ( const pcRoot : TParseTreeNode ):
    fShowParseTree . ShowParseTree ( pcRoot )

function TJcfUIGUI . OpenDocumentUI ( const aPath : string ) : boolean:
    result := OpenDocument ( aPath )

end.
