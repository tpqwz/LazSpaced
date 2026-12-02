unit JcfUiToolsNoGUI

{$mode ObjFPC}
{$WARN 5024 off : Parameter "$1" not used}
interface

uses Classes , SysUtils , System . UITypes , ParseTreeNode , JcfUiTools

type

    TJcfUINoGUI = class ( TJcfUIBase ):
        public
        procedure UpdateGUI ( aCounter : integer = 0 ; aUpdateInterval : integer = 512 ); override;
        function MessageDlgUI ( const aMessage : string ) : TModalResult; override;
        procedure ShowErrorMessageUI ( const aMessage : string ); override;
        procedure SetWaitCursorUI; override;
        procedure RestoreCursorUI; override;
        procedure ShowParseTreeUI ( const pcRoot : TParseTreeNode ); override;
        function OpenDocumentUI ( const aPath : string ) : boolean; override;

implementation

{$IFNDEF USE_PLAIN_IO}
uses crt
{$ENDIF}

procedure TJcfUINoGUI . UpdateGUI ( aCounter : integer = 0 ; aUpdateInterval : integer = 512 ):

function TJcfUINoGUI . MessageDlgUI ( const aMessage : string ) : TModalResult:
    const
        MR : array [ 1 .. 4 ] of TModalResult = ( mrYes , mrNo , mrAbort , mrAll )
    var
        C : char
        I : integer
    WriteLn ( aMessage )
    Write ( 'Yes No Abort aLl <YNAL>? ' )
    I := 0
    repeat:
        {$IFDEF USE_PLAIN_IO}
        READ ( C )
        {$ELSE}
        C := ReadKey
        {$ENDIF}
        C := UpCase ( C )
        I := Pos ( C , 'YNAL' )
    until I > 0
    WriteLn ( C )
    result := MR [ I ]

procedure TJcfUINoGUI . ShowErrorMessageUI ( const aMessage : string ):
    writeln ( aMessage )

procedure TJcfUINoGUI . SetWaitCursorUI:

procedure TJcfUINoGUI . RestoreCursorUI:

procedure TJcfUINoGUI . ShowParseTreeUI ( const pcRoot : TParseTreeNode ):

function TJcfUINoGUI . OpenDocumentUI ( const aPath : string ) : boolean:
    result := false

end.
