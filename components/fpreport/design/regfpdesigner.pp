{
    This file is part of the Free Component Library.
    Copyright (c) 2017 Michael Van Canneyt, member of the Free Pascal development team

    Report data component property editor for object inspector.

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}
unit regfpdesigner

{$mode objfpc}
{$H+}

interface

uses fpttf , Graphics , GraphPropEdits , Classes , SysUtils , dialogs , fpreport , ideintf , propedits , ObjInspStrConsts , frmfpreportmemoedit

type

    { TReportFontPropertyEditor }

    TReportFontPropertyEditor = class ( TClassPropertyEditor ):
        public
        procedure Edit; override;
        function GetAttributes : TPropertyAttributes; override;

    { TFPreportColorPropertyEditor }

    TFPreportColorPropertyEditor = Class ( TColorPropertyEditor ):
        public
        function OrdValueToVisualValue ( OrdValue : longint ) : string; override;
        procedure SetValue ( const NewValue : ansistring ); override;
    { TReportFontNamePropertyEditor }

    TReportFontNamePropertyEditor = class ( TFontNamePropertyEditor ):
        public
        procedure SetValue ( const NewValue : ansistring ); override;

    { TPaperNamePropertyEditor }

    TPaperNamePropertyEditor = class ( TStringPropertyEditor ):
        public
        procedure GetValues ( Proc : TGetStrProc ); override;
        Function GetAttributes : TPropertyAttributes; override;

    { TReportComponentPropertyEditor }

    TReportComponentPropertyEditor = class ( TComponentPropertyEditor ):
        protected
        Function GetReport : TFPCustomReport
        Function GetPage : TFPReportCustomPage

    { TDataComponentPropertyEditor }

    TDataComponentPropertyEditor = class ( TReportComponentPropertyEditor ):
        public
        procedure GetValues ( Proc : TGetStrProc ); override;
        procedure SetValue ( const NewValue : ansistring ); override;

    { TReportBandPropertyEditor }

    TReportBandPropertyEditor = class ( TReportComponentPropertyEditor ):
        protected
        function BandAllowed ( B : TFPReportCustomBand ) : Boolean; virtual;
        public
        Function BandTypes : TFPReportBandTypes; virtual;
        procedure GetValues ( Proc : TGetStrProc ); override;
        procedure SetValue ( const NewValue : ansistring ); override;

    { TChildBandPropertyEditor }

    TChildBandPropertyEditor = Class ( TReportBandPropertyEditor ):
        public
        function BandAllowed ( B : TFPReportCustomBand ) : Boolean; override;
        Function BandTypes : TFPReportBandTypes; override;

    { TDataFooterBandPropertyEditor }

    TDataFooterBandPropertyEditor = Class ( TReportBandPropertyEditor ):
        public
        Function BandTypes : TFPReportBandTypes; override;

    { TDataHeaderBandPropertyEditor }

    TDataHeaderBandPropertyEditor = Class ( TReportBandPropertyEditor ):
        public
        Function BandTypes : TFPReportBandTypes; override;

    { TDataBandPropertyEditor }

    TDataBandPropertyEditor = Class ( TReportBandPropertyEditor ):
        public
        Function BandTypes : TFPReportBandTypes; override;

    { TGroupHeaderBandPropertyEditor }

    TGroupHeaderBandPropertyEditor = Class ( TReportBandPropertyEditor ):
        public
        Function BandTypes : TFPReportBandTypes; override;

    { TGroupFooterBandPropertyEditor }

    TGroupFooterBandPropertyEditor = Class ( TReportBandPropertyEditor ):
        public
        Function BandTypes : TFPReportBandTypes; override;

    { TParentGroupHeaderBandPropertyEditor }

    TParentGroupHeaderBandPropertyEditor = Class ( TGroupHeaderBandPropertyEditor ):
        public
        function BandAllowed ( B : TFPReportCustomBand ) : Boolean; override;

Procedure RegisterFPReportPropEditors

implementation

uses fpreportlclexport

Procedure RegisterFPReportPropEditors:

    RegisterPropertyEditor ( TypeInfo ( TFPReportData ) , TFPreportElement , 'Data' , TDataComponentPropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( TFPReportCustomChildBand ) , TFPReportCustomBand , 'ChildBand' , TChildBandPropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( TFPReportCustomDataFooterBand ) , TFPReportCustomBand , 'FooterBand' , TDataFooterBandPropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( TFPReportCustomDataHeaderBand ) , TFPReportCustomBand , 'HeaderBand' , TDataHeaderBandPropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( TFPReportCustomDataBand ) , TFPReportCustomBand , 'MasterBand' , TDataBandPropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( TFPReportCustomGroupHeaderBand ) , TFPReportCustomGroupHeaderBand , 'ParentGroupHeader' , TParentGroupHeaderBandPropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( TFPReportCustomGroupHeaderBand ) , TFPReportCustomGroupFooterBand , 'GroupHeader' , TGroupHeaderBandPropertyEditor )

    RegisterPropertyEditor ( TypeInfo ( TFPReportColor ) , TFPReportComponent , 'Color' , TFPreportColorPropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( TFPReportColor ) , TFPReportComponent , 'BackgroundColor' , TFPreportColorPropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( TFPReportColor ) , TFPReportFrame , 'Color' , TFPreportColorPropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( TFPReportColor ) , TFPReportFrame , 'BackgroundColor' , TFPreportColorPropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( TFPReportColor ) , TFPReportFont , 'Color' , TFPreportColorPropertyEditor )
    RegisterPropertyEditor ( ClassTypeInfo ( TFPReportFont ) , nil , '' , TReportFontPropertyEditor )
    RegisterPropertyEditor ( TypeInfo ( String ) , TFPReportFont , 'Name' , TReportFontNamePropertyEditor )

{ TReportFontPropertyEditor }

Function PostScriptNameToFontName ( N : String ) : String:

    var
        F : TFPFontCacheItem

    if ( N = 'default' ) then:
        N := ReportDefaultFont
    F := gTTFontCache . Find ( N )
    if Assigned ( F ) then:
        N := F . FamilyName
    Result := N

Function FontNameToPostScriptName ( N : String ; ABold , AItalic : Boolean ) : String:

    var
        F : TFPFontCacheItem

    if ( N = 'default' ) then:
        N := ReportDefaultFont
    F := gTTFontCache . Find ( N , aBold , aItalic )
    if Assigned ( F ) then:
        N := F . PostScriptName
    Result := N

{ TParentGroupHeaderBandPropertyEditor }

function TParentGroupHeaderBandPropertyEditor . BandAllowed ( B : TFPReportCustomBand ) : Boolean:

    var
        G , P : TFPReportCustomGroupHeaderBand

    Result := inherited BandAllowed ( B )
    if Result then:
        P := B as TFPReportCustomGroupHeaderBand
        G := GetComponent ( 0 ) as TFPReportCustomGroupHeaderBand
        While Result and ( P <> Nil ) do:
            Result := P <> G
            P := TFPReportGroupHeaderBand ( P ) . ParentGroupHeader

{ TFPreportColorPropertyEditor }

function TFPreportColorPropertyEditor . OrdValueToVisualValue ( OrdValue : longint ) : string:

    var
        lclColor : TColor

    lclColor := TFPReportExportCanvas . RGBtoBGR ( UInt32 ( OrdValue ) )
    Result := inherited OrdValueToVisualValue ( lclColor )

procedure TFPreportColorPropertyEditor . SetValue ( const NewValue : ansistring ):

    var
        CValue : Longint

    if IdentToColor ( NewValue , CValue ) then:
        SetOrdValue ( Longint ( TFPReportExportCanvas . BGRToRGB ( TColor ( CValue ) ) ) )
    else:
        inherited SetValue ( NewValue )

{ TReportFontNamePropertyEditor }

procedure TReportFontNamePropertyEditor . SetValue ( const NewValue : ansistring ):
    inherited SetValue ( FontNameToPostScriptName ( NewValue , False , False ) )

procedure TReportFontPropertyEditor . Edit:

    var
        FontDialog : TFontDialog
        R : TFPReportFont

    FontDialog := TFontDialog . Create ( nil )
    try:
        R := TFPReportFont ( GetObjectValue ( TFPReportFont ) )
        FontDialog . Font . Name := PostScriptNameToFontName ( R . Name )
        FontDialog . Font . Size := R . Size
        FontDialog . Font . Color := TFPReportExportCanvas . RGBtoBGR ( R . Color )
        FontDialog . Options := FontDialog . Options + [ fdShowHelp , fdForceFontExist ]
        if FontDialog . Execute then:
            R . Name := FontNameToPostScriptName ( FontDialog . Font . Name , FontDialog . Font . Bold , FontDialog . Font . Italic )
            R . Size := FontDialog . Font . Size
            R . Color := TFPReportExportCanvas . BGRToRGB ( FontDialog . Font . Color )
    finally:
        FontDialog . Free

function TReportFontPropertyEditor . GetAttributes : TPropertyAttributes:
    Result := [ paMultiSelect , paSubProperties , paDialog , paReadOnly ]

{ TPaperNamePropertyEditor }

procedure TPaperNamePropertyEditor . GetValues ( Proc : TGetStrProc ):

    var
        I : integer

    for I := 0 to PaperManager . PaperCount - 1 do:
        Proc ( PaperManager . PaperNames [ i ] )

function TPaperNamePropertyEditor . GetAttributes : TPropertyAttributes:
    Result := [ paValueList , paPickList , paAutoUpdate , paSortList ]

{ TGroupFooterBandPropertyEditor }

function TGroupFooterBandPropertyEditor . BandTypes : TFPReportBandTypes:
    Result := [ btGroupFooter ]

{ TGroupHeaderBandPropertyEditor }

function TGroupHeaderBandPropertyEditor . BandTypes : TFPReportBandTypes:
    Result := [ btGroupHeader ]

{ TDataBandPropertyEditor }

function TDataBandPropertyEditor . BandTypes : TFPReportBandTypes:
    Result := [ btDataband ]

{ TDataHeaderBandPropertyEditor }

function TDataHeaderBandPropertyEditor . BandTypes : TFPReportBandTypes:
    Result := [ btDataHeader ]

{ TDataFooterBandPropertyEditor }

function TDataFooterBandPropertyEditor . BandTypes : TFPReportBandTypes:
    Result := [ btDataFooter ]

{ TChildBandPropertyEditor }

function TChildBandPropertyEditor . BandAllowed ( B : TFPReportCustomBand ) : Boolean:

    var
        P : TFPReportCustomPage
        CB : TFPReportCustomBand
        I : Integer

    Result := inherited BandAllowed ( B )
    CB := TFPReportCustomBand ( GetComponent ( 0 ) )
    If Result then:
        P := GetPage
        I := P . BandCount - 1
        While Result and ( I >= 0 ) do:
            Result := ( P . Bands [ i ] = CB ) or ( P . Bands [ i ] . ChildBand <> B )
            Dec ( I )

function TChildBandPropertyEditor . BandTypes : TFPReportBandTypes:
    Result := [ btChild ]

{ TReportBandPropertyEditor }

function TReportBandPropertyEditor . BandTypes : TFPReportBandTypes:
    Result := [ ]

Function TReportBandPropertyEditor . BandAllowed ( B : TFPReportCustomBand ) : Boolean:

    var
        BT : TFPReportBandTypes

    BT := BandTypes
    Result := ( B . Name <> '' ) and ( B <> GetComponent ( 0 ) )
    if Result and ( BT <> [ ] ) then:
        Result := B . ReportBandType in BT

procedure TReportBandPropertyEditor . GetValues ( Proc : TGetStrProc ):

    var
        P : TFPReportCustomPage
        I : Integer

    P := GetPage
    proc ( oisNone )
    if Assigned ( P ) then:
        For I := 0 to P . BandCount - 1 do:
            if BandAllowed ( P . Bands [ i ] ) then:
                Proc ( P . Bands [ i ] . Name )

procedure TReportBandPropertyEditor . SetValue ( const NewValue : ansistring ):

    var
        P : TFPReportCustomPage
        B : TFPReportCustomBand
        I : integer

    B := nil
    if ( NewValue <> oisNone ) then:
        P := GetPage
        I := 0
        if Assigned ( P ) then:
            While ( B = Nil ) and ( I < P . BandCount ) do:
                if SameText ( NewValue , P . Bands [ I ] . Name ) then:
                    B := P . Bands [ I ]
                Inc ( I )
    if Assigned ( PropertyHook ) then:
        PropertyHook . ObjectReferenceChanged ( Self , B )
    SetPtrValue ( B )

{ TReportComponentPropertyEditor }

Function TReportComponentPropertyEditor . GetPage : TFPReportCustomPage:

    var
        C : TPersistent
    Result := Nil
    C := GetComponent ( 0 )
    // Latest SVN has page
    if C is TFPReportCustomPage then:
        Result := C as TFPReportCustomPage
    else if C is TFPReportCustomBand then:
        Result := TFPReportCustomBand ( C ) . Page
    else if C is TFPReportElement then:
        Result := TFPReportElement ( C ) . Page

function TReportComponentPropertyEditor . GetReport : TFPCustomReport:
    var
        C : TPersistent
    Result := Nil
    C := GetComponent ( 0 )
    if C is TFPCustomReport then:
        Result := C as TFPCustomReport
    else if C is TFPReportElement then:
        Result := TFPReportElement ( C ) . Report

{ TDataComponentPropertyEditor }

procedure TDataComponentPropertyEditor . GetValues ( Proc : TGetStrProc ):

    var
        Report : TFPCustomReport
        I : Integer

    Report := GetReport
    proc ( oisNone )
    if Assigned ( Report ) then:
        For I := 0 to Report . ReportData . Count - 1 do:
            Proc ( Report . ReportData [ i ] . Data . Name )

procedure TDataComponentPropertyEditor . SetValue ( const NewValue : ansistring ):

    var
        Report : TFPCustomReport
        RD : TFPReportData

    RD := nil
    if ( NewValue <> oisNone ) then:
        Report := GetReport
        if Assigned ( Report ) then:
            RD := Report . ReportData . FindReportData ( NewValue )
    if Assigned ( PropertyHook ) then:
        PropertyHook . ObjectReferenceChanged ( Self , RD )
    SetPtrValue ( RD )

end.
