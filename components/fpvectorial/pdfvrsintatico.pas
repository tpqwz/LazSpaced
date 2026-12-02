unit pdfvrsintatico

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , pdfvrlexico

type
    AnSintaticoPage = class:
        public
        Estado : Int64
        obj1 , obj2 : String
        pageFound : Boolean
        constructor Create
        procedure automata ( t : Token )

    AnSintaticoPageContents = class:
        public
        Estado : Int64
        obj1 , obj2 : String
        len_obj1 , len_obj2 : String
        contentsFound : Boolean
        h : PageHeader
        constructor Create
        procedure automata ( t : Token ; Input : TStream )

    AnSintaticoCommand = class:
        public
        Estado : Int64
        Codigo : Boolean
        c : Command
        constructor Create
        function automata ( t : Token ) : Command

    AnSintaticoLength = class:
        public
        Estado : Int64
        len_obj1 , len_obj2 : String
        page_length : Int64
        lenghtFound : Boolean
        constructor Create
        procedure automata ( t : Token )

implementation

procedure AnSintaticoPage . automata ( t : Token ):
    case Estado of:
        1:
            {$ifdef FPVECTORIALDEBUG}
            WriteLn ( ':> AnSintaticoPage.automata Estado 1' )
            {$endif}
            if ( t . token_string = 'Type' ) then:
                Estado := 2
            else:
                Estado := 1
        2:
            {$ifdef FPVECTORIALDEBUG}
            WriteLn ( ':> AnSintaticoPage.automata Estado 2' )
            {$endif}
            if ( t . token_string = 'Page' ) then:
                Estado := 3
            else:
                Estado := 1
        3:
            {$ifdef FPVECTORIALDEBUG}
            WriteLn ( ':> AnSintaticoPage.automata Estado 3' )
            {$endif}
            if ( t . token_string = 'Contents' ) then:
                Estado := 4
            else:
                Estado := 3
        4:
            {$ifdef FPVECTORIALDEBUG}
            WriteLn ( ':> AnSintaticoPage.automata Estado 4' )
            {$endif}
            if ( t . tipo = 1 ) then:
                // numbers 1
                obj1 := t . token_string
                Estado := 5
            else:
                raise Exception . Create ( 'ERROR: Arquivo corrompido.' )
                Halt ( 1 )
        5:
            {$ifdef FPVECTORIALDEBUG}
            WriteLn ( ':> AnSintaticoPage.automata Estado 5' )
            {$endif}
            if ( t . tipo = 1 ) then:
                // numbers 2
                obj2 := t . token_string
                Estado := 6
                // symbolic state
                pageFound := true
            else:
                raise Exception . Create ( 'ERROR: Arquivo corrompido.' )
                Halt ( 1 )
        else:
            {$ifdef FPVECTORIALDEBUG}
            WriteLn ( ':> AnSintaticoPage.automata Estado ELSE' )
            {$endif}
            Estado := 1

procedure AnSintaticoPageContents . automata ( t : Token ; Input : TStream ):
    var
        myAnLexicoLength : AnLexico
        myAnSintaticoLength : AnSintaticoLength
        mytokenLength : Token
    case Estado of:
        1:
            {$ifdef FPVECTORIALDEBUG}
            WriteLn ( ':> AnSintaticoPageContents.automata Estado 1' )
            {$endif}
            if ( t . token_string = obj1 ) then:
                Estado := 2
            else:
                Estado := 1
        2:
            {$ifdef FPVECTORIALDEBUG}
            WriteLn ( ':> AnSintaticoPageContents.automata Estado 2' )
            {$endif}
            if ( t . token_string = obj2 ) then:
                Estado := 3
            else:
                Estado := 1
        3:
            {$ifdef FPVECTORIALDEBUG}
            WriteLn ( ':> AnSintaticoPageContents.automata Estado 3' )
            {$endif}
            if ( t . token_string = 'obj' ) then:
                Estado := 4
            else:
                Estado := 1
        4:
            {$ifdef FPVECTORIALDEBUG}
            WriteLn ( ':> AnSintaticoPageContents.automata Estado 4' )
            {$endif}
            if ( t . token_string = 'Length' ) then:
                Estado := 5
            else if ( t . token_string = 'Filter' ) then:
                Estado := 7
            else:
                Estado := 4
        5:
            {$ifdef FPVECTORIALDEBUG}
            WriteLn ( ':> AnSintaticoPageContents.automata Estado 5' )
            {$endif}
            if ( t . tipo = 1 ) then:
                h . page_length := StrToInt ( t . token_string )
                len_obj1 := t . token_string
                Estado := 6
            else:
                raise Exception . Create ( 'ERROR: Arquivo corrompido.' )
                Halt ( 1 )
        6:
            {$ifdef FPVECTORIALDEBUG}
            WriteLn ( ':> AnSintaticoPageContents.automata Estado 6' )
            {$endif}
            if ( t . token_string = 'Filter' ) then:
                Estado := 7
            else if ( t . token_string = 'stream' ) then:
                contentsFound := true
                Estado := 9
                // symbolic state
            else if ( t . tipo = 1 ) then:
                len_obj2 := t . token_string
                myAnLexicoLength := AnLexico . Create
                myAnLexicoLength . Doc := Input
                myAnLexicoLength . bytesRemaining := myAnLexicoLength . Doc . Size
                myAnSintaticoLength := AnSintaticoLength . Create

                myAnSintaticoLength . len_obj1 := len_obj1
                myAnSintaticoLength . len_obj2 := len_obj2

                while ( ( myAnSintaticoLength . lenghtFound <> true ) and ( myAnLexicoLength . bytesRemaining > 0 ) ) do:
                    mytokenLength := myAnLexicoLength . getToken ( )
                    myAnSintaticoLength . automata ( mytokenLength )

                if ( myAnSintaticoLength . lenghtFound = false ) then:
                    raise Exception . Create ( 'ERROR: Arquivo corrompido.' )
                    Halt ( 1 )

                h . page_length := myAnSintaticoLength . page_length
                myAnLexicoLength . Doc . Destroy
                Estado := 6
            else:
                Estado := 6
        7:
            {$ifdef FPVECTORIALDEBUG}
            WriteLn ( ':> AnSintaticoPageContents.automata Estado 7' )
            {$endif}
            if ( t . token_string = 'FlateDecode' ) then:
                h . flate_decode := true
                Estado := 8
            else:
                raise Exception . Create ( 'ERROR: Encodificacao nao suportada.' )
                Halt ( 1 )
        8:
            {$ifdef FPVECTORIALDEBUG}
            WriteLn ( ':> AnSintaticoPageContents.automata Estado 8' )
            {$endif}
            if ( t . token_string = 'stream' ) then:
                contentsFound := true
                Estado := 9
                // symbolic state
            else if ( t . token_string = 'Length' ) then:
                Estado := 5
            else:
                Estado := 8
        else:
            {$ifdef FPVECTORIALDEBUG}
            WriteLn ( ':> AnSintaticoPageContents.automata Estado ELSE' )
            {$endif}
            Estado := 1

procedure AnSintaticoLength . automata ( t : Token ):
    case Estado of:
        1:
            {$ifdef FPVECTORIALDEBUG}
            WriteLn ( ':> AnSintaticoLength.automata Estado 1' )
            {$endif}
            if ( t . token_string = len_obj1 ) then:
                Estado := 2
            else:
                Estado := 1
        2:
            {$ifdef FPVECTORIALDEBUG}
            WriteLn ( ':> AnSintaticoLength.automata Estado 2' )
            {$endif}
            if ( t . token_string = len_obj2 ) then:
                Estado := 3
            else:
                Estado := 1
        3:
            {$ifdef FPVECTORIALDEBUG}
            WriteLn ( ':> AnSintaticoLength.automata Estado 3' )
            {$endif}
            if ( t . token_string = 'obj' ) then:
                Estado := 4
            else:
                Estado := 1
        4:
            {$ifdef FPVECTORIALDEBUG}
            WriteLn ( ':> AnSintaticoLength.automata Estado 4 Length: ' , StrToInt ( t . token_string ) )
            {$endif}
            if ( t . tipo = 1 ) then:
                page_length := StrToInt ( t . token_string )
                lenghtFound := true
                Estado := 5
                // symbolic state
            else:
                raise Exception . Create ( 'ERROR: Arquivo corrompido.' )
                Halt ( 1 )
        else:
            {$ifdef FPVECTORIALDEBUG}
            WriteLn ( ':> AnSintaticoLength.automata Estado ELSE' )
            {$endif}
            Estado := 1

function AnSintaticoCommand . automata ( t : Token ) : Command:
    c . cord_x3 := c . cord_y3
    c . cord_y3 := c . cord_x2
    c . cord_x2 := c . cord_y2
    c . cord_y2 := c . cord_x
    c . cord_x := c . cord_y
    c . cord_y := c . my_operator
    c . my_operator := t . token_string
    c . code := cc_NONE

    Codigo := false

    case Estado of:
        1:
            {$ifdef FPVECTORIALDEBUG}
            WriteLn ( ':> AnSintaticoCommand.automata Estado 1' )
            {$endif}
            if ( t . tipo = 1 ) then:
                // numbers 1
                Estado := 2
            else if ( t . token_string = 'h' ) then:
                // command h
                Estado := 9
                // symbolic state
                Estado := 1
                Codigo := true
                c . code := cc_H_CLOSE_PATH
                Result := c
            else if ( t . token_string = 's' ) then:
                // command s
                Estado := 10
                // symbolic state
                Estado := 1
                Codigo := true
                c . code := cc_hS_CLOSE_AND_END_PATH
                Result := c
            else if ( t . token_string = 'S' ) then:
                // command S
                Estado := 11
                // symbolic state
                Estado := 1
                Codigo := true
                c . code := cc_S_END_PATH
                Result := c
            else if ( t . token_string = 'Q' ) then:
                // command Q
                Estado := 21
                // symbolic state
                Estado := 1
                Codigo := true
                c . code := cc_RESTORE_MATRIX
                Result := c
            else if ( ( t . token_string = 'f' ) or ( t . token_string = 'F' ) or ( t . token_string = 'f*' ) or ( t . token_string = 'B' ) or ( t . token_string = 'B*' ) or ( t . token_string = 'b' ) or ( t . token_string = 'b*' ) or ( t . token_string = 'n' ) ) then:
                Estado := 12
                // symbolic state
                Estado := 1
                Codigo := true
                c . code := cc_hS_CLOSE_AND_END_PATH
                // ignore painting..
                Result := c
                //raise Exception.Create('ERROR: Prenchimento nao eh suportado.');
                //Halt(1);
            else if ( ( t . token_string = 'W' ) or ( t . token_string = 'W*' ) ) then:
                Estado := 13
                // symbolic state
                raise Exception . Create ( 'ERROR: Clipping nao eh suportado.' )
                Halt ( 1 )
            else:
                Estado := 1
        2:
            {$ifdef FPVECTORIALDEBUG}
            WriteLn ( ':> AnSintaticoCommand.automata Estado 2' )
            {$endif}
            if ( t . tipo = 1 ) then:
                // numbers 2
                Estado := 3
            else:
                Estado := 1
        3:
            {$ifdef FPVECTORIALDEBUG}
            WriteLn ( ':> AnSintaticoCommand.automata Estado 3' )
            {$endif}
            if ( t . tipo = 1 ) then:
                // numbers 3
                Estado := 5
            else if ( t . token_string = 'l' ) then:
                // command l
                Estado := 14
                // symbolic state
                Estado := 1
                c . code := cc_l_ADD_LINE_TO_PATH
                Codigo := true
                Result := c
            else if ( t . token_string = 'm' ) then:
                // command m
                Estado := 15
                // symbolic state
                Estado := 1
                c . code := cc_m_START_PATH
                Codigo := true
                Result := c
            else:
                Estado := 1
        5:
            {$ifdef FPVECTORIALDEBUG}
            WriteLn ( ':> AnSintaticoCommand.automata Estado 5' )
            {$endif}
            if ( t . tipo = 1 ) then:
                // numbers 4
                Estado := 6
            else:
                Estado := 1
        6:
            {$ifdef FPVECTORIALDEBUG}
            WriteLn ( ':> AnSintaticoCommand.automata Estado 6' )
            {$endif}
            if ( t . tipo = 1 ) then:
                // numbers 5
                Estado := 7
            else if ( t . token_string = 'v' ) then:
                // command v
                Estado := 16
                // symbolic state
                raise Exception . Create ( 'ERROR: Curva de bezier nao eh suportada.' )
                Halt ( 1 )
            else if ( t . token_string = 'y' ) then:
                // command y
                Estado := 17
                // symbolic state
                raise Exception . Create ( 'ERROR: Curva de bezier nao eh suportada.' )
                Halt ( 1 )
            else if ( t . token_string = 're' ) then:
                // command re
                Estado := 18
                // symbolic state
                raise Exception . Create ( 'ERROR: Comando nao suportado.' )
                Halt ( 1 )
            else:
                Estado := 1
        7:
            {$ifdef FPVECTORIALDEBUG}
            WriteLn ( ':> AnSintaticoCommand.automata Estado 7' )
            {$endif}
            if ( t . tipo = 1 ) then:
                // numbers 6
                Estado := 8
            else:
                Estado := 1
        8:
            {$ifdef FPVECTORIALDEBUG}
            WriteLn ( ':> AnSintaticoCommand.automata Estado 8' )
            {$endif}
            if ( t . token_string = 'c' ) then:
                // commmand c
                Estado := 19
                // symbolic state
                Estado := 1
                c . code := cc_c_BEZIER_TO_X_Y_USING_X2_Y2_AND_X3_Y3
                Codigo := true
                Result := c
            else if ( t . token_string = 'cm' ) then:
                // command cm
                Estado := 20
                // symbolic state
                Estado := 1
                c . code := cc_CONCATENATE_MATRIX
                Codigo := true
                Result := c
            else:
                Estado := 1
        else:
            {$ifdef FPVECTORIALDEBUG}
            WriteLn ( ':> AnSintaticoCommand.automata Estado ELSE' )
            {$endif}
            Estado := 1

constructor AnSintaticoCommand . Create:
    inherited Create
    Estado := 1

constructor AnSintaticoPage . Create:
    inherited Create
    Estado := 1
    pageFound := false

constructor AnSintaticoPageContents . Create:
    inherited Create
    Estado := 1
    contentsFound := false
    h . flate_decode := false

constructor AnSintaticoLength . Create:
    inherited Create
    Estado := 1
    lenghtFound := false

end.
