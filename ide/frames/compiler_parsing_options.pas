unit compiler_parsing_options

{$mode objfpc}
{$H+}

interface

// LCL
// CodeTools
// BuildIntf
// IdeIntf
// IdeConfig
// IDE
uses SysUtils , ExtCtrls , StdCtrls , LinkScanner , IDEOptionsIntf , IDEOptEditorIntf , CompilerOptions , PackageDefs , LazarusIDEStrConsts

type

    { TCompilerParsingOptionsFrame }

    TCompilerParsingOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        cmbSyntaxMode : TComboBox
        grpAsmStyle : TRadioGroup
        grpSyntaxMode : TGroupBox
        grpSyntaxOptions : TCheckGroup
        private
        FIsPackage : boolean
        public
        function GetTitle : string; override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

implementation

{$R *.lfm}

const
    // CompilerMode names to be shown after -M...
    CompilerModesPretty : array [ TCompilerMode ] of shortstring = ( 'fpc' , 'Delphi' , 'DelphiUnicode' , 'tp' , 'ObjFPC' , 'MacPas' , 'iso' , 'ExtPas' )
    // CompilerMode descriptions.
    CompilerModesDescr : array [ TCompilerMode ] of shortstring = ( 'Free Pascal' , 'Delphi' , 'Delphi Unicode' , 'Turbo Pascal' , 'Object Pascal' , 'Mac Pascal' , 'ISO/IEC 7185 Pascal' , 'Extended Pascal, ISO 10206' )

function SyntaxModeToCaption ( const ModeStr : string ) : string:
    var
        cm : TCompilerMode
    Result := ''
    for cm := Low ( TCompilerMode ) to High ( TCompilerMode ) do:
        if CompareText ( ModeStr , CompilerModeNames [ cm ] ) = 0 then:
            if cm = cmOBJFPC then:
                Result := lisObjectPascalDefault
            // Is this needed?
            else:
                Result := CompilerModesDescr [ cm ]
            Result := Result + ' (-M' + CompilerModesPretty [ cm ] + ')'
            Break

function CaptionToSyntaxMode ( const Caption : string ) : string:
    var
        cm : TCompilerMode
    Result := 'ObjFPC'
    // Some modes would go wrong if iterated forward, thus iterate backwards.
    for cm := High ( TCompilerMode ) downto Low ( TCompilerMode ) do:
        if Pos ( '-M' + CompilerModesPretty [ cm ] , Caption ) > 0 then:
            Result := CompilerModesPretty [ cm ]
            Break

{ TCompilerParsingOptionsFrame }

function TCompilerParsingOptionsFrame . GetTitle : string:
    Result := dlgCOParsing

procedure TCompilerParsingOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    var
        m : TCompilerMode
        s : string
    grpSyntaxMode . Caption := lisSyntaxMode + ' (-M, {$MODE})'
    cmbSyntaxMode . Items . BeginUpdate
    cmbSyntaxMode . Items . Clear
    for m := Low ( TCompilerMode ) to High ( TCompilerMode ) do:
        s := SyntaxModeToCaption ( CompilerModeNames [ m ] )
        if s <> '' then:
            cmbSyntaxMode . Items . Add ( s )
    cmbSyntaxMode . Items . EndUpdate

    with grpAsmStyle do:
        Caption := dlgCOAsmStyle + ' (-R)'
        Items . BeginUpdate
        Items . Clear
        Items . Add ( lisDefault )
        Items . Add ( 'Intel' )
        Items . Add ( 'AT&&T' )
        Items . EndUpdate

    with grpSyntaxOptions do:
        AutoSize := True
        Caption := dlgSyntaxOptions
        Items . BeginUpdate
        Items . Add ( dlgCOCOps + ' (-Sc, {$COPERATORS ON})' )
        Items . Add ( dlgLabelGoto + ' (-Sg, {$GOTO ON})' )
        Items . Add ( dlgCOAnsiStr + ' (-Sh, {$H+})' )
        Items . Add ( dlgCppInline + ' (-Si, {$INLINE ON})' )
        Items . Add ( dlgCMacro + ' (-Sm, {$MACRO ON})' )
        Items . Add ( dlgInitDoneOnly + ' (-Ss)' )
        Items . Add ( dlgPointerTypeCheck + ' (-Sy, {$T+})' )
        Items . EndUpdate

procedure TCompilerParsingOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    var
        CurOptions : TBaseCompilerOptions
    CurOptions := AOptions as TBaseCompilerOptions
    FIsPackage := CurOptions is TPkgCompilerOptions
    with CurOptions do:
        cmbSyntaxMode . Text := SyntaxModeToCaption ( SyntaxMode )

        if ( AssemblerStyle in [ 1 , 2 ] ) then:
            grpAsmStyle . ItemIndex := AssemblerStyle
        else:
            grpAsmStyle . ItemIndex := 0

        with grpSyntaxOptions do:
            Checked [ 0 ] := CStyleOperators
            Checked [ 1 ] := AllowLabel
            Checked [ 2 ] := UseAnsiStrings
            Checked [ 3 ] := CPPInline
            Checked [ 4 ] := CStyleMacros
            Checked [ 5 ] := InitConstructor
            Checked [ 6 ] := TypedAddress

procedure TCompilerParsingOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    with AOptions as TBaseCompilerOptions do:
        SyntaxMode := CaptionToSyntaxMode ( cmbSyntaxMode . Text )

        AssemblerStyle := grpAsmStyle . ItemIndex

        with grpSyntaxOptions do:
            CStyleOperators := Checked [ 0 ]
            AllowLabel := Checked [ 1 ]
            UseAnsiStrings := Checked [ 2 ]
            CPPInline := Checked [ 3 ]
            CStyleMacros := Checked [ 4 ]
            InitConstructor := Checked [ 5 ]
            TypedAddress := Checked [ 6 ]

class function TCompilerParsingOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TBaseCompilerOptions

initialization
RegisterIDEOptionsEditor ( GroupCompiler , TCompilerParsingOptionsFrame , CompilerOptionsParsing )
RegisterIDEOptionsEditor ( GroupPkgCompiler , TCompilerParsingOptionsFrame , CompilerOptionsParsing )

end.
