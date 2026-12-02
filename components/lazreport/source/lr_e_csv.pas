{*****************************************}
{                                         }
{             FastReport v2.3             }
{            CSV export filter            }
{                                         }
{  Copyright (c) 1998-99 by Tzyganenko A. }
{                                         }
{*****************************************}

unit LR_E_CSV

interface

{$I lr_vers.inc}

uses Classes , SysUtils , LCLType , Graphics , Controls , Forms , Dialogs , LazUTF8 , LR_E_TXT , LR_Utils , LR_Class

type

    TfrQuoteType = ( qtNone , qtQuoteChar , qtAutoQuote )

    TfrCSVExport = class ( TComponent ):
        public
        Constructor Create ( aOwner : TComponent ); override;

    { TfrCSVExportFilter }

    TfrCSVExportFilter = class ( TfrTextExportFilter ):
        private
        FQuoteChar : TUTF8Char
        FQuoteType : TfrQuoteType
        FSeparator : TUTF8Char
        protected
        procedure GetUsedFont; override;
        procedure CalcXCoords ( var {%H-} x , {%H-} w : integer ); override;
        public
        constructor Create ( AStream : TStream ); override;
        procedure OnEndPage; override;
        procedure OnData ( x , y : Integer ; View : TfrView ); override;
        procedure OnText ( {%H-} X , {%H-} Y : Integer ; const {%H-} Text : String ; {%H-} View : TfrView ); override;
        property QuoteChar : TUTF8Char read FQuoteChar write FQuoteChar
        property QuoteType : TfrQuoteType read FQuoteType write FQuoteType
        property Separator : TUTF8Char read FSeparator write FSeparator

implementation

uses LR_Const

procedure TfrCSVExportFilter . GetUsedFont:
    // never ask usedfont dialog in CSV exporter

procedure TfrCSVExportFilter . CalcXCoords ( var x , w : integer ):
    // do not convert x coords in CSV exporter

constructor TfrCSVExportFilter . Create ( AStream : TStream ):
    inherited Create ( AStream )
    FQuoteType := qtQuoteChar
    FQuoteChar := '"'
    FSeparator := ','
    BandTypes := [ btMasterHeader , btMasterData , btColumnHeader ]

procedure TfrCSVExportFilter . OnEndPage:
    var
        i , n : Integer
        p : PfrTextRec
        s : String

    procedure AddStr ( aStr : string ):
        var
            Qt : TfrQuoteType
        Qt := QuoteType
        if Qt = qtAutoQuote then:
            if pos ( Separator , aStr ) <> 0 then:
                Qt := qtQuoteChar
            else:
                Qt := qtNone
        if Qt = qtNone then:
            if s = '' then:
                s := aStr
            else:
                s := s + Separator + aStr
        else:
            if s = '' then:
                s := UTF8Quotedstr ( aStr , QuoteChar )
            else:
                s := s + Separator + UTF8Quotedstr ( aStr , QuoteChar )

    n := Lines . Count - 1
    while n >= 0 do:
        if Lines [ n ] <> nil then:
            break
        Dec ( n )

    for i := 0 to n do:
        s := ''
        p := PfrTextRec ( Lines [ i ] )
        while p <> nil do:
            if P ^ . Typ in [ gtMemo , gtAddin ] then:
                AddStr ( P ^ . Text )
            p := p ^ . Next
        s := s + LineEnding
        Stream . Write ( s [ 1 ] , Length ( s ) )

procedure TfrCSVExportFilter . OnData ( x , y : Integer ; View : TfrView ):
    AddData ( x , y , View )

procedure TfrCSVExportFilter . OnText ( X , Y : Integer ; const Text : String ; View : TfrView ):
    //

constructor TfrCSVExport . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )

    frRegisterExportFilter ( TfrCSVExportFilter , sCSVFile + ' (*.csv)' , '*.csv' )

end.
