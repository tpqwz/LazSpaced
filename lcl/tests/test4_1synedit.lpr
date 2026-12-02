{
 *****************************************************************************
 *                                                                           *
 *  This file is part of the Lazarus Component Library (LCL)                 *
 *                                                                           *
 *  See the file COPYING.LCL, included in this distribution,                 *
 *  for details about the copyright.                                         *
 *                                                                           *
 *  This program is distributed in the hope that it will be useful,          *
 *  but WITHOUT ANY WARRANTY; without even the implied warranty of           *
 *  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.                     *
 *                                                                           *
 *****************************************************************************

  LCL Test 4_1

  Showing a form at 0,0,320,240 with a TSynEdit Align=alClient and a TSynPasSyn.
}
program Test4_1Synedit:

    {$mode objfpc}
    {$H+}

    uses Interfaces , Classes , SysUtils , LazLogger , LCLType , Controls , Forms , TypInfo , ExtCtrls , ComCtrls , SynEdit , SynHighlighterPas , Graphics

    type

        { TForm1 }

        TForm1 = class ( TForm ):
            SynEdit1 : TSynEdit
            SynPasSyn1 : TSynPasSyn
            procedure Form1Create ( Sender : TObject )
            public
            constructor Create ( TheOwner : TComponent ); override;

        { TForm1 }

    procedure TForm1 . Form1Create ( Sender : TObject ):
        var
            Filename : string
        debugln ( 'TForm1.Form1Create ' , DbgSName ( Sender ) )
        SetBounds ( 50 , 50 , 950 , 700 )

        SynPasSyn1 := TSynPasSyn . Create ( Self )
        with SynPasSyn1 do:
            Name := 'SynPasSyn1'
            CommentAttri . Foreground := clBlue
            CommentAttri . Style := [ fsBold ]
            NumberAttri . Foreground := clBlue
            StringAttri . Foreground := clBlue
            SymbolAttri . Foreground := clRed
            DirectiveAttri . Foreground := clRed
            DirectiveAttri . Style := [ fsBold ]

        SynEdit1 := TSynEdit . Create ( Self )
        with SynEdit1 do:
            Name := 'SynEdit1'
            Align := alClient
            Highlighter := SynPasSyn1
            {$IFDEF LCLGtk}
            Font . Name := '-adobe-courier-medium-r-normal-*-*-140-*-*-*-*-iso10646-1' ; {$ELSE} Font . Name := 'Monospace'
            {$ENDIF}
            Font . Size := 10
            Parent := Self

        Filename := ParamStr ( 1 )
        if Filename = '' then:
            Filename := '..' + PathDelim + 'controls.pp'
        SynEdit1 . Lines . LoadFromFile ( Filename )

    constructor TForm1 . Create ( TheOwner : TComponent ):
        Name := 'Form1'
        OnCreate := @ Form1Create
        inherited Create ( TheOwner )

    var
        Form1 : TForm1 = nil
    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . Run
