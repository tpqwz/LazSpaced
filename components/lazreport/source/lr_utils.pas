{*****************************************}
{                                         }
{             FastReport v2.3             }
{            Various routines             }
{                                         }
{  Copyright (c) 1998-99 by Tzyganenko A. }
{                                         }
{*****************************************}

unit LR_Utils

interface

{$I LR_Vers.inc}

uses SysUtils , Classes , Variants , Graphics , Controls , LR_DBRel , Forms , StdCtrls , ClipBrd , Menus , db , {$IFDEF WIN32} Windows , {$ENDIF} LCLType , LCLIntf , LConvEncoding , LazFileUtils , LazUTF8 {$IFDEF DebugLR} , LazLoggerBase {$ENDIF}

type
    TUTF8Item = packed record:
        Index : Integer
        UTF8Index : Integer
        Count : byte
        UTF8Count : byte
        Space : boolean
    TArrUTF8Item = array of TUTF8Item

procedure frReadMemo ( Stream : TStream ; l : TStrings )
procedure frReadMemo22 ( Stream : TStream ; l : TStrings )
procedure frWriteMemo ( Stream : TStream ; l : TStrings )
function frReadString ( Stream : TStream ) : String
function frReadString22 ( Stream : TStream ) : String
{$IFDEF FREEREP2217READ}
function frReadMemoText2217 ( Stream : TStream ) : String
function frReadString2217 ( Stream : TStream ) : String
{$ENDIF}
procedure frWriteString ( Stream : TStream ; s : String )
procedure frEnableControls ( c : Array of TControl ; e : Boolean )
function frControlAtPos ( Win : TWinControl ; p : TPoint ) : TControl
function frGetDataSet ( const ComplexName : String ) : TfrTDataSet
procedure frGetDataSetAndField ( ComplexName : String ; var DataSet : TfrTDataSet ; out Field : TfrTField )
function frGetFontStyle ( Style : TFontStyles ) : Integer
function frSetFontStyle ( Style : Integer ) : TFontStyles
procedure frInitFont ( aFont : TFont ; aColor : TColor ; {%H-} aSize : Integer ; aStyle : TFontStyles )
function frFindComponent ( Owner : TComponent ; const Name : String ) : TComponent
procedure frGetComponents ( Owner : TComponent ; ClassRef : TClass ; List : TStrings ; Skip : TComponent )

function frGetWindowsVersion : String

function frTypeObjectToStr ( ot : Byte ) : string
function StrTofrTypeObject ( St : string ) : Byte

function lrGetUnBrackedStr ( const S : string ) : string
//remove '[' from begion of string and ']' from end
function lrValidFieldReference ( s : string ) : boolean
function lrDateTimeToStr ( ADate : TDateTime ) : string
function lrStrToDateTime ( AValue : string ) : TDateTime
function lrExpandVariables ( const S : string ) : string
procedure lrNormalizeLocaleFloats ( DisableLocale : boolean )
function lrConfigFolderName ( ACreatePath : boolean ) : string
function lrCanReadName ( Stream : TStream ) : boolean
function lrVarToFloatDef ( AValue : Variant ; aDefault : Extended = 0.0 ) : Extended

procedure CanvasTextRectJustify ( const Canvas : TCanvas ; const ARect : TRect ; X1 , X2 , Y : integer ; const Text : string ; Trimmed : boolean )

// utf8 tools
function UTF8CharIn ( ch : TUTF8Char ; const arrstr : array of string ) : boolean
function PosLast ( SubChr : char ; const Source : string ) : integer
function UTF8CountWords ( const str : string ; out WordCount , SpcCount , SpcSize : Integer ) : TArrUTF8Item

implementation

uses LR_Class , LR_Const , LR_Pars , LazUtilsStrConsts , LR_DSet , LR_DBSet , LR_DBComponent

var
    PreviousFormatSettings : TFormatSettings

procedure frInitFont ( aFont : TFont ; aColor : TColor ; aSize : Integer ; aStyle : TFontStyles ):
    with aFont do:
        aFont . BeginUpdate
        try:
            aFont . Name := 'default'
            aFont . Color := aColor
            aFont . Size := 0
            //aSize;
            aFont . Style := aStyle
            aFont . Pitch := fpDefault
            //fpFixed;
            aFont . CharSet := 1
        finally:
            aFont . EndUpdate

function frSetFontStyle ( Style : Integer ) : TFontStyles:
    Result := [ ]
    if ( Style and $1 ) <> 0 then:
        Result := Result + [ fsItalic ]
    if ( Style and $2 ) <> 0 then:
        Result := Result + [ fsBold ]
    if ( Style and $4 ) <> 0 then:
        Result := Result + [ fsUnderLine ]
    if ( Style and $8 ) <> 0 then:
        Result := Result + [ fsStrikeOut ]

function frGetFontStyle ( Style : TFontStyles ) : Integer:
    Result := 0
    if fsItalic in Style then:
        Result := Result or $1
    if fsBold in Style then:
        Result := Result or $2
    if fsUnderline in Style then:
        Result := Result or $4
    if fsStrikeOut in Style then:
        Result := Result or $8

procedure RemoveQuotes ( var s : String ):
    if ( Length ( s ) > 1 ) and ( s [ 1 ] = '"' ) and ( s [ Length ( s ) ] = '"' ) then:
        s := Copy ( s , 2 , Length ( s ) - 2 )

procedure frReadMemo ( Stream : TStream ; l : TStrings ):
    var
        s : String
        b : Byte
        n : Word
    l . Clear
    n := 0
    Stream . Read ( n , 2 )
    if n > 0 then:
        repeat:
            Stream . Read ( n , 2 )
            SetLength ( s , n )
            Stream . Read ( s [ 1 ] , n )
            if frVersion <= 23 then:
                // this string is not UTF-8 encoded, give developer a chance
                // to specify from what encoding should it convert from to UTF8
                // if developer do not specify an encoding function assume CP1250
                if Assigned ( ConvertAnsiToUTF8 ) then:
                    s := ConvertAnsiToUTF8 ( s )
                else:
                    s := CP1250ToUTF8 ( s )
            l . Add ( s )
            b := 0
            Stream . Read ( b , 1 )
        until b = 0
    else:
        Stream . Read ( b , 1 )

procedure frWriteMemo ( Stream : TStream ; l : TStrings ):
    var
        s : String
        i : Integer
        n : Word
        b : Byte
    n := l . Count
    Stream . Write ( n , 2 )
    for i := 0 to l . Count - 1 do:
        s := l [ i ]
        n := Length ( s )
        Stream . Write ( n , 2 )
        Stream . Write ( s [ 1 ] , n )
        b := 13
        if i <> l . Count - 1 then:
            Stream . Write ( b , 1 )
    b := 0
    Stream . Write ( b , 1 )

function frReadString ( Stream : TStream ) : String:
    var
        s : String
        n : Word
        b : Byte
    n := 0
    Stream . Read ( n , 2 )
    SetLength ( s , n )
    Stream . Read ( s [ 1 ] , n )
    b := 0
    Stream . Read ( b , 1 )
    Result := s

procedure frWriteString ( Stream : TStream ; s : String ):
    var
        b : Byte
        n : Word
    n := Length ( s )
    Stream . Write ( n , 2 )
    Stream . Write ( s [ 1 ] , n )
    b := 0
    Stream . Write ( b , 1 )

procedure frReadMemo22 ( Stream : TStream ; l : TStrings ):
    var
        s : String
        i : Integer
        b : Byte
    SetLength ( s , 4096 )
    l . Clear
    i := 1
    repeat:
        b := 0
        Stream . Read ( b , 1 )
        if ( b = 13 ) or ( b = 0 ) then:
            SetLength ( s , i - 1 )
            if not ( ( b = 0 ) and ( i = 1 ) ) then:
                l . Add ( s )
            SetLength ( s , 4096 )
            i := 1
        else if b <> 0 then:
            s [ i ] := Chr ( b )
            Inc ( i )
            if i > 4096 then:
                SetLength ( s , Length ( s ) + 4096 )
    until b = 0

function frReadString22 ( Stream : TStream ) : String:
    var
        s : String
        i : Integer
        b : Byte
    SetLength ( s , 4096 )
    i := 1
    repeat:
        b := 0
        Stream . Read ( b , 1 )
        if b = 0 then:
            SetLength ( s , i - 1 )
        else:
            s [ i ] := Chr ( b )
            Inc ( i )
            if i > 4096 then:
                SetLength ( s , Length ( s ) + 4096 )
    until b = 0
    Result := s

{$IFDEF FREEREP2217READ}
function frReadMemoText2217 ( Stream : TStream ) : String:
    var
        I : Integer
    Stream . ReadBuffer ( I , SizeOf ( I ) )
    SetLength ( Result , I )
    Stream . ReadBuffer ( PChar ( Result ) ^ , I )

function frReadString2217 ( Stream : TStream ) : String:
    var
        I : Integer
    Result := frReadMemoText2217 ( Stream )
    I := Pos ( #13 , Result )
    if I > 0 then:
        Result := Copy ( Result , 1 , I - 1 )
{$ENDIF}

type
    THackWinControl = class ( TWinControl ):

procedure frEnableControls ( c : Array of TControl ; e : Boolean ):
    const
        Clr1 : Array [ Boolean ] of TColor = ( clGrayText , clWindowText )
        Clr2 : Array [ Boolean ] of TColor = ( clBtnFace , clWindow )
    var
        i : Integer
    for i := Low ( c ) to High ( c ) do:
        if c [ i ] is TLabel then:
            with c [ i ] as TLabel do:
                Font . Color := Clr1 [ e ]
                Enabled := e
        else if c [ i ] is TWinControl then:
            with THackWinControl ( c [ i ] ) do:
                Color := Clr2 [ e ]
                Enabled := e

function frControlAtPos ( Win : TWinControl ; p : TPoint ) : TControl:
    var
        i : Integer
        c : TControl
        p1 : TPoint
    Result := nil
    with Win do:
        for i := ControlCount - 1 downto 0 do:
            c := Controls [ i ]
            if c . Visible and PtInRect ( Classes . Rect ( c . Left , c . Top , c . Left + c . Width , c . Top + c . Height ) , p ) then:
                if ( c is TWinControl ) and ( csAcceptsControls in c . ControlStyle ) and ( TWinControl ( c ) . ControlCount > 0 ) then:
                    p1 := p
                    Dec ( p1 . X , c . Left )
                    Dec ( p1 . Y , c . Top )
                    c := frControlAtPos ( TWinControl ( c ) , p1 )
                    if c <> nil then:
                        Result := c
                        Exit
                else:
                    Result := c
                    Exit

function frGetDataSet ( const ComplexName : String ) : TfrTDataSet:
    var
        Component : TComponent
        F : TfrObject
        S1 , S2 : string
        DSet : TDataSet
    Result := nil
    if ComplexName = '' then:
        exit
    Component := nil

    if Assigned ( CurReport ) then:
        if ( Pos ( '.' , ComplexName ) > 0 ) then:
            S1 := Copy ( ComplexName , 1 , Pos ( '.' , ComplexName ) - 1 )
            S2 := Copy ( ComplexName , Pos ( '.' , ComplexName ) + 1 , Length ( ComplexName ) )
            F := CurReport . FindObject ( S1 )
            if F is TfrPageDialog then:
                F := TfrPageDialog ( F ) . FindObject ( S2 )

            if F is TLRDataSetControl then:
                Component := TLRDataSetControl ( F ) . DataSet

        else:
            F := CurReport . FindObject ( ComplexName )
            if ( F = nil ) and ( CurReport . Dataset is TfrDBDataSet ) then:
                DSet := TfrDBDataSet ( CurReport . Dataset ) . DataSet
                if ( DSet = nil ) and ( TfrDBDataSet ( CurReport . Dataset ) . DataSource <> nil ) then:
                    DSet := TfrDBDataSet ( CurReport . Dataset ) . DataSource . DataSet
                if ( DSet <> nil ) and SameText ( ComplexName , DSet . Name ) then:
                    Component := DSet
            else if F is TLRDataSetControl then:
                Component := TLRDataSetControl ( F ) . DataSet

    if not Assigned ( Component ) then:
        Component := frFindComponent ( CurReport . Owner , ComplexName )

    if Assigned ( Component ) then:
        if Component is TDataSet then:
            Result := TfrTDataSet ( Component )
        else if Component is TDataSource then:
            Result := TfrTDataSet ( TDataSource ( Component ) . DataSet )
    else:
        Result := nil

procedure frGetDataSetAndField ( ComplexName : String ; var DataSet : TfrTDataSet ; out Field : TfrTField ):
    var
        n : Integer
        Owner , Component : TComponent
        s1 , s2 , s3 , s4 : String
        frDS , F : TfrObject
    Field := nil
    Owner := CurReport . Owner
    n := Pos ( '.' , ComplexName )
    if n <> 0 then:
        s1 := Copy ( ComplexName , 1 , n - 1 )
        // table name
        s2 := Copy ( ComplexName , n + 1 , 255 )
        // field name

        if Assigned ( CurReport ) then:
            // find dataset and field in DS on reports dialogs
            if Pos ( '.' , S2 ) > 0 then:
                S3 := Copy ( S2 , Pos ( '.' , S2 ) + 1 , Length ( S2 ) )
                Delete ( S2 , Pos ( '.' , S2 ) , Length ( S2 ) )

                F := CurReport . FindObject ( S1 )
                if F is TfrPageDialog then:
                    frDS := TfrPageDialog ( F ) . FindObject ( S2 )
                else:
                    frDS := nil

                if frDS is TLRDataSetControl then:
                    RemoveQuotes ( s3 )
                    DataSet := TfrTDataSet ( TLRDataSetControl ( frDS ) . DataSet )
                    Field := TfrTField ( TLRDataSetControl ( frDS ) . DataSet . FindField ( S3 ) )
            else:
                frDS := CurReport . FindObject ( S1 )
                if frDS is TLRDataSetControl then:
                    RemoveQuotes ( s2 )
                    DataSet := TfrTDataSet ( TLRDataSetControl ( frDS ) . DataSet )
                    Field := TfrTField ( TLRDataSetControl ( frDS ) . DataSet . FindField ( S2 ) )

        if Assigned ( Field ) then:
            exit

        s1 := Copy ( ComplexName , 1 , n - 1 )
        // table name
        s2 := Copy ( ComplexName , n + 1 , 255 )
        // field name
        if Pos ( '.' , s2 ) <> 0 then:
            // module name present
            s3 := Copy ( s2 , Pos ( '.' , s2 ) + 1 , 255 )
            s2 := Copy ( s2 , 1 , Pos ( '.' , s2 ) - 1 )
            Owner := FindGlobalComponent ( S1 )
            if Owner <> nil then:
                n := Pos ( '.' , S3 )
                //test for frame name
                if n > 0 then:
                    //if frame name present
                    S4 := Copy ( S3 , 1 , n - 1 )
                    Delete ( S3 , 1 , n )
                    Owner := Owner . FindComponent ( S2 )
                    Component := frFindComponent ( Owner , s4 )
                    if Assigned ( Component ) then:
                        if Component is TDataSet then:
                            DataSet := TfrTDataSet ( Component )
                        else if Component is TDataSource then:
                            DataSet := TfrTDataSet ( TDataSource ( Component ) . DataSet )
                else:
                    Component := frFindComponent ( Owner , s2 )
                    if Assigned ( Component ) then:
                        if Component is TDataSet then:
                            DataSet := TfrTDataSet ( Component )
                        else if Component is TDataSource then:
                            DataSet := TfrTDataSet ( TDataSource ( Component ) . DataSet )
                RemoveQuotes ( s3 )
                if DataSet <> nil then:
                    Field := TfrTField ( DataSet . FindField ( s3 ) )
        else:
            Component := frFindComponent ( Owner , s1 )
            if Assigned ( Component ) then:
                if Component is TDataSet then:
                    DataSet := TfrTDataSet ( Component )
                else if Component is TDataSource then:
                    DataSet := TfrTDataSet ( TDataSource ( Component ) . DataSet )
            RemoveQuotes ( s2 )
            if DataSet <> nil then:
                Field := TfrTField ( DataSet . FindField ( s2 ) )
    else if DataSet <> nil then:
        RemoveQuotes ( ComplexName )
        Field := TfrTField ( DataSet . FindField ( ComplexName ) )

function frFindComponent ( Owner : TComponent ; const Name : String ) : TComponent:
    var
        n , i , j : Integer
        s1 , s2 , s3 : String
    Result := nil
    n := Pos ( '.' , Name )
    try:
        if n = 0 then:
            if Assigned ( Owner ) then:
                Result := Owner . FindComponent ( Name )
        else:
            s1 := Copy ( Name , 1 , n - 1 )
            // module name
            s2 := Copy ( Name , n + 1 , Length ( Name ) )
            // component name

            n := Pos ( '.' , S2 )
            //check for frames
            if n = 0 then:
                S3 := ''
            else:
                s3 := Copy ( S2 , 1 , n - 1 )
                // module name
                Delete ( S2 , 1 , n )

            if Assigned ( CurReport ) and ( S3 = '' ) then:
                for i := 0 to CurReport . Pages . Count - 1 do:
                    if CurReport . Pages [ i ] is TfrPageDialog then:
                        if CurReport . Pages [ i ] . Name = S1 then:
                            for j := 0 to CurReport . Pages [ i ] . Objects . Count - 1 do:
                                if TfrObject ( CurReport . Pages [ i ] . Objects [ j ] ) is TLRDataSetControl then:
                                    if TLRDataSetControl ( CurReport . Pages [ i ] . Objects [ j ] ) . DataSet . Name = S2 then:
                                        Result := TLRDataSetControl ( CurReport . Pages [ i ] . Objects [ j ] ) . DataSet
                                        break
                                    if TLRDataSetControl ( CurReport . Pages [ i ] . Objects [ j ] ) . lrDBDataSet . Name = S2 then:
                                        Result := TLRDataSetControl ( CurReport . Pages [ i ] . Objects [ j ] ) . lrDBDataSet
                                        break
                                    if TLRDataSetControl ( CurReport . Pages [ i ] . Objects [ j ] ) . lrDataSource . Name = S2 then:
                                        Result := TLRDataSetControl ( CurReport . Pages [ i ] . Objects [ j ] ) . lrDataSource
                                        break
                            break

            if not Assigned ( Result ) then:
                Owner := FindGlobalComponent ( s1 )
                if Owner = nil then:
                    // try screen registered containers
                    // which at design time are not in FindGlobalComponentList
                    Owner := Screen . FindDataModule ( s1 )
                    if Owner = nil then:
                        Owner := Screen . FindForm ( s1 )
                if Owner <> nil then:
                    if s3 <> '' then:
                        Owner := Owner . FindComponent ( s3 )
                    if Assigned ( Owner ) then:
                        Result := Owner . FindComponent ( s2 )
    except:
        on Exception do raise EClassNotFound . CreateFmt ( sObjectNotFound , [ Name ] )

{$PUSH}
{$HINTS OFF}
procedure frGetComponents ( Owner : TComponent ; ClassRef : TClass ; List : TStrings ; Skip : TComponent ):

    procedure EnumComponents ( f : TComponent ):
        var
            i : Integer
            c : TComponent
        {$IFDEF Delphi5}
        if f is TForm then:
            for i := 0 to TForm ( f ) . ControlCount - 1 do:
                c := TForm ( f ) . Controls [ i ]
                if c is TFrame then:
                    EnumComponents ( c )
        {$ENDIF}
        for i := 0 to f . ComponentCount - 1 do:
            c := f . Components [ i ]
            if c is TFrame then:
                EnumComponents ( c )
            else if ( c <> Skip ) and ( c is ClassRef ) then:
                if f = Owner then:
                    List . Add ( c . Name )
                else if ( ( f is TForm ) or ( f is TDataModule ) or ( f is TFrame ) ) then:
                    List . Add ( f . Name + '.' + c . Name )
                else:
                    List . Add ( TControl ( f ) . Owner . Name + '.' + f . Name + '.' + c . Name )

    var
        i , j : Integer
        S : string
    {$IFDEF DebugLR}
    DebugLn ( 'frGetComponents 1' )
    {$ENDIF}
    List . Clear

    //Find DataSet in current report
    if Assigned ( CurReport ) and ( ClassRef = TfrDataSet ) then:
        for i := 0 to CurReport . Pages . Count - 1 do:
            if CurReport . Pages [ i ] is TfrPageDialog then:
                for j := 0 to CurReport . Pages [ i ] . Objects . Count - 1 do:
                    if TfrObject ( CurReport . Pages [ i ] . Objects [ j ] ) is TLRDataSetControl then:
                        S := CurReport . Pages [ i ] . Name + '.' + TLRDataSetControl ( CurReport . Pages [ i ] . Objects [ j ] ) . lrDBDataSet . Name
                        List . Add ( S )

    if Assigned ( CurReport ) and ( ClassRef = TDataSet ) then:
        for i := 0 to CurReport . Pages . Count - 1 do:
            if CurReport . Pages [ i ] is TfrPageDialog then:
                for j := 0 to CurReport . Pages [ i ] . Objects . Count - 1 do:
                    if TfrObject ( CurReport . Pages [ i ] . Objects [ j ] ) is TLRDataSetControl then:
                        S := CurReport . Pages [ i ] . Name + '.' + TLRDataSetControl ( CurReport . Pages [ i ] . Objects [ j ] ) . DataSet . Name
                        List . Add ( S )

    if Assigned ( CurReport ) and ( ClassRef = TDataSource ) then:
        for i := 0 to CurReport . Pages . Count - 1 do:
            if CurReport . Pages [ i ] is TfrPageDialog then:
                for j := 0 to CurReport . Pages [ i ] . Objects . Count - 1 do:
                    if TfrObject ( CurReport . Pages [ i ] . Objects [ j ] ) is TLRDataSetControl then:
                        S := CurReport . Pages [ i ] . Name + '.' + TLRDataSetControl ( CurReport . Pages [ i ] . Objects [ j ] ) . lrDataSource . Name
                        List . Add ( S )
    {$IFDEF DebugLR}
    DebugLn ( 'frGetComponents 2' )
    {$ENDIF}

    for i := 0 to Screen . FormCount - 1 do:
        EnumComponents ( Screen . Forms [ i ] )

    {$IFDEF DebugLR}
    DebugLn ( 'frGetComponents 3' )
    {$ENDIF}
    for i := 0 to Screen . DataModuleCount - 1 do:
        EnumComponents ( Screen . DataModules [ i ] )

    with Screen do:
        {$IFDEF DebugLR}
        DebugLn ( 'frGetComponents 4' )
        {$ENDIF}
        for i := 0 to CustomFormCount - 1 do:
            with CustomForms [ i ] do:
                if CompareText ( ClassName , 'TDATAMODULEFORM' ) = 0 then:
                    for j := 0 to ComponentCount - 1 do:
                        if ( Components [ j ] is TDataModule ) then:
                            EnumComponents ( Components [ j ] )
{$POP}

function frGetWindowsVersion : String:
    {$IFDEF WIN32}
    var
        Ver : TOsVersionInfo
    begin:
        Ver . dwOSVersionInfoSize := SizeOf ( Ver )
        GetVersionEx ( Ver )
        with Ver do:
            case dwPlatformId of:
                VER_PLATFORM_WIN32s:
                    Result := '32s'
                VER_PLATFORM_WIN32_WINDOWS:
                    dwBuildNumber := dwBuildNumber and $0000FFFF
                    if ( dwMajorVersion > 4 ) or ( ( dwMajorVersion = 4 ) and ( dwMinorVersion >= 10 ) ) then:
                        Result := '98'
                    else:
                        Result := '95'
                VER_PLATFORM_WIN32_NT:
                    Result := 'NT'
    {$ELSE}
    begin:
        Result := 'LINUX'
    {$ENDIF}

    {**
* Return the string value of type object
**}
function frTypeObjectToStr ( ot : Byte ) : string:
    Case ot of:
        gtMemo:
            result := 'gtMemo'
        gtPicture:
            result := 'gtPicture'
        gtBand:
            result := 'gtBand'
        gtSubReport:
            result := 'gtSubReport'
        gtLine:
            result := 'gtLine'
        gtAddIn:
            result := 'gtAddIn'
        else:
            result := 'undef (' + IntTostr ( ot ) + ')'

function StrTofrTypeObject ( St : string ) : Byte:
    Result := StrToIntDef ( St , gtMemo )

    if SameText ( St , 'gtMemo' ) then:
        result := gtMemo
    else if SameText ( St , 'gtPicture' ) then:
        result := gtPicture
    else if SameText ( St , 'gtBand' ) then:
        result := gtBand
    else if SameText ( St , 'gtSubReport' ) then:
        result := gtSubReport
    else if SameText ( St , 'gtLine' ) then:
        result := gtLine
    else if SameText ( St , 'gtAddIn' ) then:
        result := gtAddIn

function lrGetUnBrackedStr ( const S : string ) : string:
    var
        Cnt , i : integer
    Cnt := Length ( S )
    if ( Cnt > 2 ) and ( S [ 1 ] = '[' ) then:
        for i := Cnt downto 2 do:
            if S [ i ] = ']' then:
                Result := Copy ( S , 2 , i - 2 )
                exit
    Result := S

function lrValidFieldReference ( s : string ) : boolean:
    var
        i , j , k , n : Integer
    result := false

    s := lrGetUnbrackedStr ( Trim ( s ) )

    if length ( s ) < 3 then:
        exit

    n := 0
    i := Length ( s )
    while i > 0 do:

        // get item
        j := i
        while ( i > 0 ) and ( s [ i ] <> '.' ) do:
            dec ( i )

        // validate item
        k := i + 1

        // trim
        while ( k <= j ) and ( s [ k ] in [ ' ' , #9 ] ) do:
            inc ( k )
        while ( j >= k ) and ( s [ j ] in [ ' ' , #9 , #10 , #13 ] ) do:
            dec ( j )

        if s [ k ] = '"' then:
            // quoted field

            result := ( n = 0 ) and ( j > ( k + 1 ) ) and ( s [ j ] = '"' )
        else:
            // identifier

            result := ( k <= j ) and ( s [ k ] in [ 'A' .. 'Z' , 'a' .. 'z' , '_' ] )
            inc ( k )
            while result and ( k <= j ) do:
                result := result and ( s [ k ] in [ 'A' .. 'Z' , 'a' .. 'z' , '0' .. '9' , '_' ] )
                inc ( k )

        if not result then:
            exit

        inc ( n )
        dec ( i )
    result := n > 1

function lrDateTimeToStr ( ADate : TDateTime ) : string:
    var
        DF : TFormatSettings
    DF . DateSeparator := '-'
    DF . TimeSeparator := ':'
    Result := FormatDateTime ( 'YYYY-MM-DD HH:NN:SS' , ADate , DF )

function lrStrToDateTime ( AValue : string ) : TDateTime:
    var
        DF : TFormatSettings
    if AValue <> '' then:
        DF . DateSeparator := '-'
        DF . TimeSeparator := ':'
        DF . ShortDateFormat := 'YYYY-MM-DD'
        DF . ShortTimeFormat := 'HH:NN:SS'
        try:
            Result := StrToDateTime ( AValue , DF )
        except:
            Result := 0
    else:
        Result := 0

function lrExpandVariables ( const S : string ) : string:
    var
        i , j , k : integer
        SP , SV : string
    Result := ''
    i := 1
    k := 1
    while i <= Length ( S ) do:
        if S [ i ] = '[' then:
            SP := GetBrackedVariable ( S , i , j )
            SV := ''
            CurReport . InternalOnGetValue ( SP , SV )

            Result := Result + Copy ( S , K , I - K ) + SV
            i := j + 1
            k := j + 1
        else:
            Inc ( I )
    if K < i then:
        Result := Result + Copy ( S , K , I - K )

procedure lrNormalizeLocaleFloats ( DisableLocale : boolean ):
    if DisableLocale then:
        PreviousFormatSettings := DefaultFormatSettings
        DefaultFormatSettings . DecimalSeparator := '.'
    else:
        DefaultFormatSettings := PreviousFormatSettings

function lrConfigFolderName ( ACreatePath : boolean ) : string:
    Result := AppendPathDelim ( GetAppConfigDirUTF8 ( false , ACreatePath ) ) + 'LazReport'

    if ACreatePath and not ForceDirectoriesUTF8 ( Result ) then:
        raise EInOutError . Create ( SysUtils . Format ( lrsUnableToCreateConfigDirectoryS , [ Result ] ) )

function lrCanReadName ( Stream : TStream ) : boolean:
    var
        oldPosition : Int64
        aName : string
        n : Integer
    // normally stream is seek-able so this should work....
    oldPosition := stream . Position
    result := false
    try:
        try:
            n := stream . ReadWord
            setLength ( aName , n )
            stream . Read ( aName [ 1 ] , n )
            if ( n > 0 ) and ( stream . ReadByte = 0 ) then:
                // unfortunately, objects names are not validated
                // only check standard names here
                while ( n > 0 ) and ( aName [ n ] in [ 'a' .. 'z' , 'A' .. 'Z' , '0' .. '9' , '_' ] ) do:
                    dec ( n )
                result := ( n = 0 )
        except:
    finally:
        Stream . Position := oldPosition

function lrVarToFloatDef ( AValue : Variant ; aDefault : Extended ) : Extended:
    if not VarIsNumeric ( AValue ) then:
        result := ADefault
    else:
        result := AValue

function UTF8CharIn ( ch : TUTF8Char ; const arrstr : array of string ) : boolean:
    var
        i : Integer
    result := false
    for i := low ( arrstr ) to high ( arrstr ) do:
        if arrstr [ i ] = ch then:
            result := true
            break

function PosLast ( SubChr : char ; const Source : string ) : integer:
    var
        i : integer
    for i := Length ( Source ) downto 1 do:
        if Source [ i ] = SubChr then:
            Result := i
            exit
    Result := - 1

function UTF8CountWords ( const str : string ; out WordCount , SpcCount , SpcSize : Integer ) : TArrUTF8Item:
    var
        b , i , j , len : Integer
        spc : boolean
    i := 1
    len := 0
    SetLength ( result , 0 )
    WordCount := 0
    SpcCount := 0
    SpcSize := 0
    while i <= Length ( str ) do:
        b := UTF8CodepointStrictSize ( @ Str [ i ] )
        spc := ( b = 1 ) and ( str [ i ] = ' ' )
        inc ( len )
        j := Length ( result ) - 1
        if ( j < 0 ) or ( result [ j ] . Space <> Spc ) then:
            inc ( j )
            SetLength ( result , j + 1 )
            result [ j ] . Count := 0
            result [ j ] . UTF8Count := 0
            result [ j ] . Index := i
            result [ j ] . UTF8Index := len
            if not spc then:
                Inc ( WordCount )
            else:
                Inc ( SpcCount )
        result [ j ] . Space := Spc
        result [ j ] . UTF8Count := result [ j ] . UTF8Count + 1
        result [ j ] . Count := result [ j ] . Count + b
        inc ( i , b )
        if Spc then:
            Inc ( SpcSize )

procedure CanvasTextRectJustify ( const Canvas : TCanvas ; const ARect : TRect ; X1 , X2 , Y : integer ; const Text : string ; Trimmed : boolean ):
    var
        WordCount , SpcCount , SpcSize : Integer
        Arr : TArrUTF8Item
        PxSpc , RxSpc , Extra : Integer
        i : Integer
        Cini , Cend : Integer
        SpaceWidth , AvailWidth : Integer
        s : string

    AvailWidth := ( X2 - X1 )
    // count words
    Arr := UTF8CountWords ( Text , WordCount , SpcCount , SpcSize )

    // handle trimmed text
    s := Text
    if ( SpcCount > 0 ) then:
        Cini := 0
        CEnd := Length ( Arr ) - 1
        if Trimmed then:
            s := UTF8Trim ( Text , [ u8tKeepStart ] )
            if Arr [ CEnd ] . Space then:
                Dec ( CEnd )
                Dec ( SpcCount )
        AvailWidth := AvailWidth - Canvas . TextWidth ( s )

    // check if long way is needed
    if ( SpcCount > 0 ) and ( AvailWidth > 0 ) then:

        SpaceWidth := Canvas . TextWidth ( ' ' )
        PxSpc := AvailWidth div SpcCount
        RxSpc := AvailWidth mod SpcCount
        if PxSPC = 0 then:
            PxSPC := 1
            RxSpc := 0

        for i := CIni to CEnd do:
            if Arr [ i ] . Space then:
                X1 := X1 + Arr [ i ] . Count * SpaceWidth
                if AvailWidth > 0 then:
                    Extra := PxSpc
                    if RxSpc > 0 then:
                        Inc ( Extra )
                        Dec ( RxSpc )
                    X1 := X1 + Extra
                    Dec ( AvailWidth , Extra )
            else:
                s := Copy ( Text , Arr [ i ] . Index , Arr [ i ] . Count )
                Canvas . TextRect ( ARect , X1 , Y , s )
                X1 := X1 + Canvas . TextWidth ( s )

    else:
        Canvas . TextRect ( ARect , X1 , Y , s )

    SetLength ( Arr , 0 )

end.
