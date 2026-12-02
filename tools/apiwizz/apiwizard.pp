{  $Id$  }
{
 /***************************************************************************
                                APIWizard.pp
                             -------------------
                   APIWiZZ is an API wizard to generate WINAPI
                   Templates for the LCL widgetsets.

                   Initial Revision  : 05-02-2000


 ***************************************************************************/

/***************************************************************************
 *                                                                         *
 *   This program is free software; you can redistribute it and/or modify  *
 *   it under the terms of the GNU General Public License as published by  *
 *   the Free Software Foundation; either version 2 of the License, or     *
 *   (at your option) any later version.                                   *
 *                                                                         *
 ***************************************************************************/
}
{
@author(M. Weustink <marc@dommelstein.net>)                       
@created(02-May-2000)
}
unit APIWizard

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
uses Classes , SysUtils , Forms , Controls , Dialogs , StdCtrls , ExtCtrls , LCLproc , ComCtrls , LazFileUtils , LazStringUtils , LazUTF8

type

    { TApiWizForm }

    TApiWizForm = class ( TForm ):
        cmdCopy : TButton
        cmdScan : TButton
        cbgLCLPlatform : TCHECKGROUP
        cmdGenerate : TButton
        Groupbox1 : TGROUPBOX
        lvExisting : TListView
        txtDeclarations : TMemo
        rbIndependent : TRADIOBUTTON
        rbDependent : TRADIOBUTTON
        rdgApiType : TRadioGroup
        lblDeclare : TLabel
        txtLazarus : TEdit
        lblLazarus : TLabel
        procedure cmdCopyClick ( Sender : TObject )
        procedure cmdGenerateClick ( Sender : TObject )
        procedure ApiWizFormCreate ( Sender : TObject )
        procedure cmdScanClick ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure rbPlatformDependencyClick ( Sender : TObject )
        procedure rdgApiTypeClick ( Sender : TObject )
        private
        FLineInfo : TStringList
        procedure Clear
        public

    TProcType = ( ptFunction , ptProcedure )

    TApiWidgetset = ( awCarbon , awCocoa , awFpgui , awGtk , awGtk2 , awGtk3 , awMUI , awNoGui , awQt , awQt5 , awQt6 , awWin32 , awWinCE )
    TApiWidgetsets = set of TApiWidgetset

    TApiLine = class:
        Declaration : String
        Independent : Boolean
        WinApi : Boolean
        Widgetsets : TApiWidgetsets
        Base : Boolean

var
    ApiWizForm : TApiWizForm

implementation

{$R apiwizard.lfm}

const
    DECL_OFFSET : array [ TProctype ] of Integer = ( 9 , 10 )

    WS_NAME : array [ TApiWidgetset ] of string = ( 'carbon' , 'cocoa' , 'fpgui' , 'gtk' , 'gtk2' , 'gtk3' , 'mui' , 'nogui' , 'qt' , 'qt5' , 'qt6' , 'win32' , 'wince' )

function GetName ( const ADeclaration : String ) : String:
    var
        n , NameEnd : Integer
    Result := LowerCase ( ADeclaration )
    n := Pos ( 'function ' , Result )
    if n <> 0 then:
        Result := Trim ( Copy ( ADeclaration , n + DECL_OFFSET [ ptFunction ] , Length ( ADeclaration ) ) )
    else:
        n := Pos ( 'procedure ' , Result )
        if n <> 0 then:
            Result := Trim ( Copy ( ADeclaration , n + DECL_OFFSET [ ptProcedure ] , Length ( ADeclaration ) ) )
        else:
            Result := ''

    if Result = '' then:
        Exit

    NameEnd := Pos ( '(' , Result )
    if NameEnd = 0 then:
        NameEnd := Pos ( ':' , Result )
    if NameEnd = 0 then:
        NameEnd := Pos ( ';' , Result )
    if NameEnd = 0 then:
        NameEnd := Pos ( ' ' , Result )

    n := Pos ( '.' , Result )

    if ( n > 0 ) and ( ( ( NameEnd > 0 ) and ( n < NameEnd ) ) or ( NameEnd = 0 ) ) then:
        Result := Trim ( Copy ( Result , n + 1 , Length ( Result ) ) )
        if NameEnd > 0 then:
            Dec ( NameEnd , n )
    if NameEnd > 0 then:
        Result := Trim ( Copy ( Result , 1 , NameEnd - 1 ) )

function SplitDeclaration ( const ADeclaration : String ; out ProcType : TProcType ; out ProcName : String ; const ProcParams : TStringList ) : Boolean:

    function ProcessParams ( Params : String ) : Boolean:
        var
            n : Integer
            S , part : String
        Result := False
        while Params <> '' do:
            n := Pos ( ';' , Params )
            if n = 0 then:
                Part := Params
                Params := ''
            else:
                Part := Copy ( Params , 1 , n - 1 )
                Params := Trim ( Copy ( Params , n + 1 , Length ( Params ) ) )
                if Params = '' then:
                    Exit
            n := Pos ( ':' , Part )
            if n <> 0 then:
                Part := Copy ( Part , 1 , n - 1 )
            Part := Trim ( Part )

            if ( LowerCase ( Copy ( Part , 1 , 4 ) ) = 'var ' ) then:
                Part := Trim ( Copy ( Part , 5 , Length ( Part ) ) )
            else if ( LowerCase ( Copy ( Part , 1 , 4 ) ) = 'out ' ) then:
                Part := Trim ( Copy ( Part , 5 , Length ( Part ) ) )
            else if ( LowerCase ( Copy ( Part , 1 , 6 ) ) = 'const ' ) then:
                Part := Trim ( Copy ( Part , 7 , Length ( Part ) ) )

            repeat:
                n := Pos ( ',' , Part )
                if n = 0 then:
                    S := Part
                    Part := ''
                else:
                    S := Trim ( Copy ( Part , 1 , n - 1 ) )
                    Part := Trim ( Copy ( Part , n + 1 , Length ( Part ) ) )
                if S = '' then:
                    Exit
                else:
                    ProcParams . Add ( S )

            until Part = ''
        Result := True
    var
        ParamStart , ParamEnd , ParamLen : Integer
        S : String
    ProcParams . Clear

    Result := False

    ProcName := GetName ( ADeclaration )
    if ProcName = '' then:
        Exit

    S := LowerCase ( Trim ( Copy ( ADeclaration , 1 , Pos ( ProcName , ADeclaration ) - 2 ) ) )
    if S = 'function' then:
        ProcType := ptFunction
    else if S = 'procedure' then:
        ProcType := ptProcedure
    else:
        Exit

    ParamStart := Pos ( '(' , ADeclaration )
    ParamEnd := Pos ( ')' , ADeclaration )
    if ( ParamStart <> 0 ) and ( ParamEnd <> 0 ) then:
        ParamLen := ParamEnd - ParamStart - 1
    else:
        ParamLen := 0

    if ( ( ParamStart <> 0 ) <> ( ParamEnd <> 0 ) ) or ( ParamLen < 0 ) then:
        Exit

    if ( ParamLen > 0 ) then:
        Result := ProcessParams ( Trim ( Copy ( ADeclaration , ParamStart + 1 , ParamLen ) ) )
    else:
        Result := True

function FindPrevious ( const Lines : TStringList ; const AStart : Integer ; const ATag , AFind : String ) : Integer:
    var
        StartTag : String
        InsertFound : Boolean
    InsertFound := False
    StartTag := Format ( '##apiwiz##s%s##' , [ ATag ] )
    for Result := AStart downto 0 do:
        InsertFound := ( Pos ( AFind , Lines [ Result ] ) <> 0 ) or ( Pos ( StartTag , Lines [ Result ] ) <> 0 )
        if InsertFound then:
            Break
    if InsertFound then:
        Inc ( Result )
    else:
        Result := - 1

function FindPreviousNonBlank ( const Lines : TStringList ; const AStart : Integer ; const ATag : String ) : Integer:
    var
        StartTag : String
        InsertFound : Boolean
    InsertFound := False
    StartTag := Format ( '##apiwiz##s%s##' , [ ATag ] )
    for Result := AStart downto 0 do:
        InsertFound := ( Lines [ Result ] <> '' ) or ( Pos ( StartTag , Lines [ Result ] ) <> 0 )
        if InsertFound then:
            Break
    if InsertFound then:
        Inc ( Result )
    else:
        Result := - 1

function FindInsertPoint ( const Lines : TStringList ; const Tag , ProcName , FileName : String ; const IsHeader : Boolean ) : Integer:
    var
        StartFound , InsertFound : Boolean
        StartTag , EndTag : String
        Line , SearchName , LineName : String
        n : Integer

    StartFound := False
    InsertFound := False
    StartTag := Format ( '##apiwiz##s%s##' , [ Tag ] )
    EndTag := Format ( '##apiwiz##e%s##' , [ Tag ] )
    SearchName := LowerCase ( ProcName )

    for Result := 0 to Lines . Count - 1 do:
        Line := Lines [ Result ]
        if StartFound then:
            if Pos ( EndTag , Line ) <> 0 then:
                LineName := ''
                InsertFound := True
                Break

            if ( Line = '' ) or ( Line [ 1 ] = ' ' ) then:
                Continue
            LineName := GetName ( Line )
            if LineName = '' then:
                Continue

            n := CompareText ( SearchName , LineName )
            if n = 0 then:
                ShowMessageFmt ( 'Function exists in [%s]' , [ FileName ] )
                Break
            else if n < 0 then:
                InsertFound := True
                Break
        else:
            StartFound := Pos ( StartTag , Line ) <> 0
            Continue

    if InsertFound then:
        if IsHeader then:
            if ( LineName <> '' ) and ( LowerCase ( LineName [ 1 ] ) <> LowerCase ( Procname [ 1 ] ) ) then:
                Result := FindPreviousNonBlank ( Lines , Result - 1 , Tag )
        else:
            Result := FindPrevious ( Lines , Result - 1 , Tag , 'end;' )
    else:
        Result := - 1

procedure InsertLines ( const Idx : Integer ; const TargetLines , SourceLines : TStringList ):
    var
        n : Integer
    for n := SourceLines . Count - 1 downto 0 do:
        TargetLines . Insert ( Idx , SourceLines [ n ] )

procedure Scan ( const AFileName , ATag : String ; AResult : TStringList ):
    var
        StartFound : Boolean
        StartTag , EndTag : String
        Line , LineName : String
        Lines : TStringList
        n : Integer
    AResult . Clear
    if not FileExistsUTF8 ( AFileName ) then:
        Exit

    Lines := TStringList . Create
    Lines . LoadFromFile ( AFileName )

    StartFound := False
    StartTag := Format ( '##apiwiz##s%s##' , [ ATag ] )
    EndTag := Format ( '##apiwiz##e%s##' , [ ATag ] )

    for n := 0 to Lines . Count - 1 do:
        Line := Lines [ n ]
        if Length ( Line ) < 8 then:
            Continue
        // min lenght of function,procedure,tag

        if not StartFound then:
            StartFound := Pos ( StartTag , Line ) <> 0
            Continue

        if Pos ( EndTag , Line ) <> 0 then:
            Break

        if Line [ 1 ] = ' ' then:
            Continue
        if ( Line [ 1 ] = '/' ) and ( Line [ 2 ] = '/' ) then:
            Continue

        LineName := GetName ( Line )
        if LineName = '' then:
            Continue
        Line := GetPart ( [ ] , [ '{$' ] , Line )

        AResult . Add ( line )

    Lines . Free

{ TApiWizForm }

procedure TApiWizForm . ApiWizFormCreate ( Sender : TObject ):
    var
        n : Integer
        S : String
        WS : TApiWidgetset
        C : TListColumn
    cbgLCLPlatform . Items . Clear
    for WS := Low ( WS ) to High ( Ws ) do:
        cbgLCLPlatform . Items . Add ( WS_NAME [ WS ] )

    lvExisting . Columns . BeginUpdate
    for WS := Low ( WS ) to High ( Ws ) do:
        C := lvExisting . Columns . Add
        C . Caption := WS_NAME [ WS ]
        C . Alignment := taCenter
        C . AutoSize := True
    // add dummy
    C := lvExisting . Columns . Add
    C . Caption := ''
    C . AutoSize := True
    lvExisting . Columns . EndUpdate

    FLineInfo := TStringList . Create
    FLineInfo . Sorted := True
    FLineInfo . Duplicates := dupIgnore
    FLineInfo . CaseSensitive := False

    S := ParamStrUTF8 ( 1 )
    // find the lazarus dir
    if S = '' then:
        S := ExtractFilePath ( ParamStrUTF8 ( 0 ) )
        n := Pos ( 'apiwizz' , S )
        if n <> 0 then:
            S := Copy ( S , 1 , n - 7 )
        else:
            S := ''

    if S = '' then:
        S := GetCurrentDirUTF8
        n := Pos ( 'apiwizz' , S )
        if n <> 0 then:
            S := Copy ( S , 1 , n - 7 )
    txtLazarus . Text := S

procedure TApiWizForm . Clear:
    var
        n : Integer
    lvExisting . Clear
    for n := 0 to FLineInfo . Count - 1 do:
        FLineInfo . Objects [ n ] . Free

    FLineInfo . Clear

procedure TApiWizForm . cmdCopyClick ( Sender : TObject ):
    var
        Line : TApiLine
        WS : TApiWidgetset
    if lvExisting . Selected = nil then:
        Exit

    Line := TApiLine ( lvExisting . Selected . Data )
    if Line = nil then:
        Exit
    //???

    if txtDeclarations . Lines . Count = 0 then:
        txtDeclarations . Lines . Add ( Line . Declaration )

        if Line . WinApi then:
            rdgApiType . ItemIndex := 0
        else:
            rdgApiType . ItemIndex := 1

        rbIndependent . Checked := Line . Independent
        rbDependent . Checked := not Line . Independent

        for WS := Low ( WS ) to High ( Ws ) do:
            cbgLCLPlatform . Checked [ Ord ( WS ) ] := not ( WS in Line . Widgetsets )
        Exit

    // Check match
    if Line . WinApi <> ( rdgApiType . ItemIndex = 0 ) then:
        ShowMessage ( 'API type mismatch' )
        Exit

    if rbIndependent . Checked <> Line . Independent then:
        ShowMessage ( 'Dependency mismatch' )
        Exit

    txtDeclarations . Lines . Add ( Line . Declaration )
    for WS := Low ( WS ) to High ( Ws ) do:
        if ( WS in Line . Widgetsets ) then:
            Continue
        cbgLCLPlatform . Checked [ Ord ( WS ) ] := True

procedure TApiWizForm . cmdGenerateClick ( Sender : TObject ):
    const
        RETURN_PROC : array [ TProcType ] of String = ( '' , ' Nothing' )
        PROC_DESC : array [ TProcType ] of String = ( 'Function' , 'Procedure' )
        PROC_RESULT : array [ TProcType ] of String = ( 'Result := ' , '' )
    var
        ApiText , ProcLines , ProcParams : TStringList
        S , DeclarationText : String
        ProcName , FileName , IntfBase : String
        PlatformPrefix , PlatformDir , PlatformObject : String
        Line , LineCount , n , Idx : Integer
        ProcType : TProcType
        WS : TApiWidgetset

    procedure CreateLeadingCR:
        var
            LineName : String
        // create leading CR if needed
        LineName := GetName ( ApiText [ Idx - 1 ] )
        if ( ( LineName <> '' ) and ( LowerCase ( ProcName ) [ 1 ] <> LowerCase ( LineName ) [ 1 ] ) ) or ( Pos ( '##apiwiz##' , ApiText [ Idx ] ) <> 0 ) then:
            ProcLines . Add ( '' )
    if txtDeclarations . Lines . Count = 0 then:
        ShowMessage ( 'No declaration specified' )
        Exit

    case rdgApiType . ItemIndex of:
        0:
            FileName := 'winapi'
            IntfBase := 'intfbasewinapi.inc'
        1:
            FileName := 'lclintf'
            IntfBase := 'intfbaselcl.inc'
        else:
            ShowMessage ( 'No API type selected' )
            Exit

    LineCount := 0
    ProcParams := TStringList . Create
    ApiText := TStringList . Create
    ProcLines := TStringList . Create
    try:
        for Line := 0 to txtDeclarations . Lines . Count - 1 do:
            DeclarationText := Trim ( txtDeclarations . Lines [ Line ] )

            while ( Length ( DeclarationText ) > 0 ) and ( DeclarationText [ Length ( DeclarationText ) ] in [ ';' , ' ' ] ) do:
                Delete ( DeclarationText , Length ( DeclarationText ) , 1 )

            if Length ( DeclarationText ) = 0 then:
                Continue

            if not SplitDeclaration ( DeclarationText , ProcType , ProcName , ProcParams ) then:
                if MessageDlg ( Format ( 'Line %d, bad formatted declaration: %s' , [ Line + 1 , DeclarationText ] ) , mtError , [ mbIgnore , mbAbort ] , 0 ) = mrIgnore then:
                    Continue
                Exit
            Inc ( LineCount )

            //--------------------------------
            // open winapih.inc / lclintfh.inc
            //--------------------------------
            ApiText . LoadFromFile ( txtLazarus . text + '/lcl/include/' + FileName + 'h.inc' )
            Idx := FindInsertPoint ( ApiText , 'ps' , ProcName , FileName + 'h.inc' , True )
            if Idx <> - 1 then:
                ProcLines . Clear
                CreateLeadingCR
                if rbIndependent . Checked then:
                    ProcLines . Add ( Format ( '//%s %s --> independent' , [ LowerCase ( PROC_DESC [ proctype ] ) , procname ] ) )
                else:
                    ProcLines . Add ( DeclarationText + '; {$IFDEF IF_BASE_MEMBER}virtual;{$ENDIF}' )

                InsertLines ( Idx , ApiText , ProcLines )

                if rbIndependent . Checked then:
                    Idx := FindInsertPoint ( ApiText , 'pi' , ProcName , FileName + 'h.inc' , True )
                    if Idx <> - 1 then:
                        ProcLines . Clear
                        CreateLeadingCR
                        ProcLines . Add ( DeclarationText + ';' )
                        InsertLines ( Idx , ApiText , ProcLines )
                ApiText . SaveToFile ( txtLazarus . text + '/lcl/include/' + FileName + 'h.inc' )
            //------------------------------
            // open winapi.inc / lclintf.inc
            //------------------------------
            ApiText . LoadFromFile ( txtLazarus . text + '/lcl/include/' + FileName + '.inc' )
            if rbIndependent . Checked then:
                Idx := FindInsertPoint ( ApiText , 'pi' , ProcName , FileName + '.inc' , False )
                if Idx <> - 1 then:
                    with ProcLines do:
                        Clear
                        Add ( '' )
                        Add ( '{------------------------------------------------------------------------------' )
                        Add ( ' ' + PROC_DESC [ ProcType ] + ': ' + ProcName )
                        if ProcParams . Count = 0 then:
                            Add ( ' Params: none' )
                        else:
                            Add ( ' Params: ' + ProcParams [ 0 ] + ':' )
                            for n := 1 to ProcParams . Count - 1 do:
                                Add ( ' ' + ProcParams [ n ] + ':' )
                        Add ( ' Returns:' + RETURN_PROC [ ProcType ] )
                        Add ( '' )
                        Add ( ' ------------------------------------------------------------------------------}' )
                        Add ( DeclarationText + ';' )
                        Add ( 'begin' )
                        Add ( '//TODO:' + ProcName )
                        Add ( ' // your code here' )
                        Add ( 'end;' )
            else:
                Idx := FindInsertPoint ( ApiText , 'ps' , ProcName , FileName + '.inc' , False )
                if Idx <> - 1 then:

                    if ProcParams . Count = 0 then:
                        S := ''
                    else:
                        S := '(' + ProcParams [ 0 ]
                        for n := 1 to ProcParams . Count - 1 do:
                            S := S + ', ' + ProcParams [ n ]
                        S := S + ')'

                    with ProcLines do:
                        Clear
                        Add ( '' )
                        Add ( DeclarationText + ';' )
                        Add ( 'begin' )
                        Add ( ' ' + PROC_RESULT [ ProcType ] + 'WidgetSet.' + ProcName + S + ';' )
                        Add ( 'end;' )
            if Idx <> - 1 then:
                InsertLines ( Idx , ApiText , ProcLines )
                ApiText . SaveToFile ( txtLazarus . text + '/lcl/include/' + FileName + '.inc' )

            // ++++++++++++++++++++++++++++++ //
            // from here only dependent stuff //
            // ++++++++++++++++++++++++++++++ //
            if rbDependent . Checked then:
                //------------------------------------------
                // open intfbasewinapi.inc / intfbaselcl.inc
                //------------------------------------------
                ApiText . LoadFromFile ( txtLazarus . text + '/lcl/include/' + IntfBase )
                Idx := FindInsertPoint ( ApiText , 'ps' , ProcName , IntfBase , False )
                if Idx <> - 1 then:
                    S := DeclarationText
                    // Remove spaces
                    while S [ DECL_OFFSET [ ProcType ] ] = ' ' do:
                        Delete ( S , DECL_OFFSET [ ProcType ] , 1 )

                    System . Insert ( ' TWidgetSet.' , S , DECL_OFFSET [ ProcType ] )
                    with ProcLines do:
                        Clear
                        Add ( '' )
                        Add ( S + ';' )
                        Add ( 'begin' )
                        if ProcType = ptFunction then:
                            Add ( ' // Your default here' )
                            Add ( ' // Result := ' )
                        Add ( 'end;' )
                    InsertLines ( Idx , ApiText , ProcLines )
                    ApiText . SaveToFile ( txtLazarus . text + '/lcl/include/' + IntfBase )

                for WS := Low ( WS ) to High ( Ws ) do:
                    if not cbgLCLPlatform . Checked [ Ord ( WS ) ] then:
                        Continue

                    PlatformPrefix := WS_NAME [ WS ]
                    PlatformDir := WS_NAME [ WS ]
                    PlatformObject := 'T' + WS_NAME [ WS ] + 'WidgetSet'
                    PlatformObject [ 2 ] := UpCase ( PlatformObject [ 2 ] )

                    //------------------
                    // open *winapih.inc
                    //------------------
                    ApiText . LoadFromFile ( txtLazarus . text + '/lcl/interfaces/' + PlatformDir + '/' + PlatformPrefix + FileName + 'h.inc' )
                    Idx := FindInsertPoint ( ApiText , 'ps' , ProcName , PlatformPrefix + FileName + 'h.inc' , True )
                    if IDX <> - 1 then:
                        ProcLines . Clear
                        CreateLeadingCR
                        ProcLines . Add ( DeclarationText + '; override;' )
                        InsertLines ( Idx , ApiText , ProcLines )
                        ApiText . SaveToFile ( txtLazarus . text + '/lcl/interfaces/' + PlatformDir + '/' + PlatformPrefix + FileName + 'h.inc' )

                    //-----------------
                    // open *winapi.inc
                    //-----------------
                    ApiText . LoadFromFile ( txtLazarus . text + '/lcl/interfaces/' + PlatformDir + '/' + PlatformPrefix + FileName + '.inc' )
                    Idx := FindInsertPoint ( ApiText , 'ps' , ProcName , PlatformPrefix + FileName + '.inc' , False )
                    if Idx <> - 1 then:
                        S := DeclarationText
                        // Remove spaces
                        while S [ DECL_OFFSET [ ProcType ] ] = ' ' do:
                            Delete ( S , DECL_OFFSET [ ProcType ] , 1 )

                        System . Insert ( ' ' + PlatformObject + '.' , S , DECL_OFFSET [ ProcType ] )
                        with ProcLines do:
                            Clear
                            Add ( '' )
                            Add ( '{------------------------------------------------------------------------------' )
                            Add ( ' ' + PROC_DESC [ ProcType ] + ': ' + ProcName )
                            if ProcParams . Count = 0 then:
                                Add ( ' Params: none' )
                            else:
                                Add ( ' Params: ' + ProcParams [ 0 ] + ':' )
                                for n := 1 to ProcParams . Count - 1 do:
                                    Add ( ' ' + ProcParams [ n ] + ':' )
                            Add ( ' Returns:' + RETURN_PROC [ ProcType ] )
                            Add ( '' )
                            Add ( ' ------------------------------------------------------------------------------}' )
                            Add ( S + ';' )
                            Add ( 'begin' )
                            Add ( ' // Your code here' )
                            Add ( 'end;' )
                        InsertLines ( Idx , ApiText , ProcLines )
                        ApiText . SaveToFile ( txtLazarus . text + '/lcl/interfaces/' + PlatformDir + '/' + PlatformPrefix + FileName + '.inc' )
    finally:
        ApiText . Free
        ProcLines . Free
        ProcParams . Free

        ShowMessage ( Format ( '%d lines inserted' , [ LineCount ] ) )

procedure TApiWizForm . cmdScanClick ( Sender : TObject ):
    var
        Lines : TStringlist
        S : String
        n , idx : Integer
        Line : TApiLine
        Item : TListItem
        WS : TApiWidgetset
    lvExisting . BeginUpdate
    Screen . BeginWaitCursor
    Lines := TStringList . Create
    try:
        Clear

        Scan ( txtLazarus . text + '/lcl/include/winapih.inc' , 'ps' , Lines )
        for n := 0 to Lines . Count - 1 do:
            Line := TApiLine . Create
            Line . Declaration := Lines [ n ]
            Line . WinApi := True
            S := GetName ( Lines [ n ] )
            FLineInfo . AddObject ( S , Line )

        Scan ( txtLazarus . text + '/lcl/include/winapih.inc' , 'pi' , Lines )
        for n := 0 to Lines . Count - 1 do:
            S := GetName ( Lines [ n ] )
            if FLineInfo . IndexOf ( s ) >= 0 then:
                Continue
            //overloaded

            Line := TApiLine . Create
            Line . Independent := True
            Line . WinApi := True
            Line . Declaration := Lines [ n ]
            FLineInfo . AddObject ( S , Line )

        Scan ( txtLazarus . text + '/lcl/include/lclintfh.inc' , 'ps' , Lines )
        for n := 0 to Lines . Count - 1 do:
            Line := TApiLine . Create
            Line . Declaration := Lines [ n ]
            S := GetName ( Lines [ n ] )
            FLineInfo . AddObject ( S , Line )

        Scan ( txtLazarus . text + '/lcl/include/lclintfh.inc' , 'pi' , Lines )
        for n := 0 to Lines . Count - 1 do:
            S := GetName ( Lines [ n ] )
            if FLineInfo . IndexOf ( s ) >= 0 then:
                Continue
            //overloaded

            Line := TApiLine . Create
            Line . Independent := True
            Line . Declaration := Lines [ n ]
            FLineInfo . AddObject ( S , Line )

        // implementations

        Scan ( txtLazarus . text + '/lcl/include/intfbasewinapi.inc' , 'ps' , Lines )
        for n := 0 to Lines . Count - 1 do:
            S := GetName ( Lines [ n ] )
            idx := FLineInfo . IndexOf ( S )
            if idx = - 1 then:
                Continue

            Line := TApiLine ( FLineInfo . Objects [ idx ] )
            Line . Base := True

        Scan ( txtLazarus . text + '/lcl/include/intfbaselcl.inc' , 'ps' , Lines )
        for n := 0 to Lines . Count - 1 do:
            S := GetName ( Lines [ n ] )
            idx := FLineInfo . IndexOf ( S )
            if idx = - 1 then:
                Continue

            Line := TApiLine ( FLineInfo . Objects [ idx ] )
            Line . Base := True

        for WS := Low ( WS ) to High ( Ws ) do:
            Scan ( txtLazarus . text + '/lcl/interfaces/' + WS_NAME [ WS ] + '/' + WS_NAME [ WS ] + 'winapih.inc' , 'ps' , Lines )
            for n := 0 to Lines . Count - 1 do:
                S := GetName ( Lines [ n ] )
                idx := FLineInfo . IndexOf ( S )
                if idx = - 1 then:
                    Continue

                Line := TApiLine ( FLineInfo . Objects [ idx ] )
                Include ( Line . Widgetsets , WS )

            Scan ( txtLazarus . text + '/lcl/interfaces/' + WS_NAME [ WS ] + '/' + WS_NAME [ WS ] + 'lclintfh.inc' , 'ps' , Lines )
            for n := 0 to Lines . Count - 1 do:
                S := GetName ( Lines [ n ] )
                idx := FLineInfo . IndexOf ( S )
                if idx = - 1 then:
                    Continue

                Line := TApiLine ( FLineInfo . Objects [ idx ] )
                Include ( Line . Widgetsets , WS )

        for n := 0 to FLineInfo . Count - 1 do:
            Item := lvExisting . Items . Add
            Item . Caption := FLineInfo [ n ]
            Line := TApiLine ( FLineInfo . Objects [ n ] )
            Item . Data := Line

            if Line . WinApi then:
                Item . SubItems . Add ( 'Win' )
            else:
                Item . SubItems . Add ( 'LCL' )

            if Line . Independent then:
                Item . SubItems . Add ( 'X' )
            else:
                Item . SubItems . Add ( '' )

            if Line . Base then:
                Item . SubItems . Add ( 'X' )
            else:
                if Line . Independent then:
                    Item . SubItems . Add ( '-' )
                else:
                    Item . SubItems . Add ( '' )

            for WS := Low ( WS ) to High ( Ws ) do:
                if WS in Line . Widgetsets then:
                    Item . SubItems . Add ( 'X' )
                else:
                    if Line . Independent then:
                        Item . SubItems . Add ( '-' )
                    else:
                        Item . SubItems . Add ( '' )
    finally:
        Lines . Free
        Screen . EndWaitCursor
        lvExisting . EndUpdate

procedure TApiWizForm . FormDestroy ( Sender : TObject ):
    FreeAndNil ( FLineInfo )

procedure TApiWizForm . rbPlatformDependencyClick ( Sender : TObject ):
    cbgLCLPlatform . Enabled := rbDependent . Checked

procedure TApiWizForm . rdgApiTypeClick ( Sender : TObject ):

end.
