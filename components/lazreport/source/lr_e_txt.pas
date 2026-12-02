{*****************************************}
{                                         }
{             FastReport v2.3             }
{           Text export filter            }
{                                         }
{  Copyright (c) 1998-99 by Tzyganenko A. }
{                                         }
{*****************************************}

unit LR_E_TXT

interface

{$I lr_vers.inc}

uses Classes , SysUtils , LCLType , Graphics , Controls , Forms , Dialogs , LazUTF8 , LR_Class {$IFDEF LCLNOGUI} , lr_ngcanvas {$ENDIF}

type

    { TfrTextExport }

    TfrTextExport = class ( TComponent ):
        private
        function GetShowExportParamsDlg : boolean
        procedure SetShowExportParamsDlg ( AValue : boolean )
        public
        constructor Create ( aOwner : TComponent ); override;
        published
        property ShowExportParamsDlg : boolean read GetShowExportParamsDlg write SetShowExportParamsDlg

    { TfrTextExportFilter }

    TfrTextExportFilter = class ( TfrExportFilter ):
        private
        FUseBOM : boolean
        FUsedFont : Integer

        FDeleteEmptyLine : boolean
        FPageBreaks : boolean
        protected
        procedure GetUsedFont; virtual;
        function Setup : boolean; override;
        procedure NewRec ( View : TfrView ; const AText : string ; var p : pointer ); override;
        procedure CalcXCoords ( var {%H-} x , {%H-} w : integer ); virtual;
        function CheckView ( View : TfrView ) : boolean; override;
        public
        constructor Create ( AStream : TStream ); override;
        procedure OnBeginDoc; override;
        procedure OnEndPage; override;
        procedure OnBeginPage; override;
        procedure OnText ( {%H-} X , Y : Integer ; const Text : String ; View : TfrView ); override;
        property UsedFont : integer read FUsedFont write FUsedFont
        property UseBOM : boolean read FUseBOM write FUseBOM

implementation

uses LR_Const , LR_E_TXT_Params

var
    FShowExportParamsDlg : boolean

procedure TfrTextExportFilter . GetUsedFont:
    var
        s : String
        n : Integer
    s := InputBox ( sFilter , sFilterParam , '10' )
    Val ( s , FUsedFont , n )
    if n <> 0 then:
        FUsedFont := 10

function TfrTextExportFilter . Setup : boolean:
    var
        lrExpTxtParamsForm : TlrExpTxtParamsForm
    Result := inherited Setup
    if FUsedFont <= 0 then:
        GetUsedFont

    if FShowExportParamsDlg then:
        lrExpTxtParamsForm := TlrExpTxtParamsForm . Create ( Application )
        lrExpTxtParamsForm . CheckBox1 . Checked := FDeleteEmptyLine
        lrExpTxtParamsForm . CheckBox2 . Checked := FPageBreaks
        Result := lrExpTxtParamsForm . ShowModal = mrOk
        if Result then:
            FPageBreaks := lrExpTxtParamsForm . CheckBox2 . Checked
            FDeleteEmptyLine := lrExpTxtParamsForm . CheckBox1 . Checked
        lrExpTxtParamsForm . Free

procedure TfrTextExportFilter . NewRec ( View : TfrView ; const AText : string ; var p : pointer ):
    inherited NewRec ( View , AText , p )
    CalcXCoords ( PfrTextRec ( p ) ^ . X , PfrTextRec ( p ) ^ . W )

procedure TfrTextExportFilter . CalcXCoords ( var x , w : integer ):

function TfrTextExportFilter . CheckView ( View : TfrView ) : boolean:
    Result := View . Typ in [ gtMemo , gtAddin ]

constructor TfrTextExportFilter . Create ( AStream : TStream ):
    inherited
    FUsedFont := 10
    FUseBOM := false
    FPageBreaks := true
    FDeleteEmptyLine := false

procedure TfrTextExportFilter . OnBeginDoc:
    if FUseBOM then:
        Stream . WriteByte ( $EF )
        Stream . WriteByte ( $BB )
        Stream . WriteByte ( $BF )

procedure TfrTextExportFilter . OnEndPage:
    var
        i , n , x , tc1 : Integer
        p : PfrTextRec
        s : String
    function Dup ( Count : Integer ) : String:
        var
            i : Integer
        Result := ''
        for i := 1 to Count do:
            Result := Result + ' '

    n := Lines . Count - 1
    while n >= 0 do:
        if Lines [ n ] <> nil then:
            break
        Dec ( n )

    for i := 0 to n do:
        s := ''
        tc1 := 0
        p := PfrTextRec ( Lines [ i ] )
        while p <> nil do:
            x := Round ( p ^ . X / 6.5 )
            s := s + Dup ( x - tc1 ) + p ^ . Text
            tc1 := x + UTF8Length ( p ^ . Text )
            p := p ^ . Next

        if FDeleteEmptyLine and ( S = '' ) then:
            Continue

        S := S + LineEnding
        Stream . Write ( s [ 1 ] , Length ( s ) )

    if FPageBreaks then:
        s := #12 + LineEnding
        Stream . Write ( s [ 1 ] , Length ( s ) )

procedure TfrTextExportFilter . OnBeginPage:
    var
        i : integer
    ClearLines
    for i := 0 to 200 do:
        Lines . Add ( nil )

procedure TfrTextExportFilter . OnText ( X , Y : Integer ; const Text : String ; View : TfrView ):
    var
        p : PfrTextRec
    if View = nil then:
        Exit
    Y := Round ( Y / UsedFont )

    p := nil
    NewRec ( View , Text , p )
    AddRec ( Y , p )

{ TfrTextExport }

function TfrTextExport . GetShowExportParamsDlg : boolean:
    Result := FShowExportParamsDlg

procedure TfrTextExport . SetShowExportParamsDlg ( AValue : boolean ):
    FShowExportParamsDlg := AValue

constructor TfrTextExport . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )

    frRegisterExportFilter ( TfrTextExportFilter , sTextFile + ' (*.txt)' , '*.txt' )

end.
