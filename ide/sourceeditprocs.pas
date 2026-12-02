{
/***************************************************************************
                             sourceeditprocs.pas
                             -------------------

 ***************************************************************************/

 ***************************************************************************
 *                                                                         *
 *   This source is free software; you can redistribute it and/or modify   *
 *   it under the terms of the GNU General Public License as published by  *
 *   the Free Software Foundation; either version 2 of the License, or     *
 *   (at your option) any later version.                                   *
 *                                                                         *
 *   This code is distributed in the hope that it will be useful, but      *
 *   WITHOUT ANY WARRANTY; without even the implied warranty of            *
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU     *
 *   General Public License for more details.                              *
 *                                                                         *
 *   A copy of the GNU General Public License is available on the World    *
 *   Wide Web at <http://www.gnu.org/copyleft/gpl.html>. You can also      *
 *   obtain it by writing to the Free Software Foundation,                 *
 *   Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.   *
 *                                                                         *
 ***************************************************************************

  Support functions and types for the source editor.

}
unit SourceEditProcs

{$mode objfpc}
{$H+}

{$I ide.inc}

interface

// LCL
// LazUtils
// SynEdit
// CodeTools
// IdeIntf
// IdeConfig
// IDE
uses Classes , SysUtils , RegExpr , Types , Math , LCLType , Graphics , Controls , LCLIntf , ImgList , TextTools , LazFileUtils , LazStringUtils , SynCompletion , BasicCodeTools , CodeTree , CodeAtom , CodeCache , SourceChanger , CustomCodeTool , CodeToolManager , PascalParserTool , KeywordFuncLists , FileProcs , IdentCompletionTool , PascalReaderTool , LazIDEIntf , IDEImagesIntf , IDETextConverter , DialogProcs , EditorOptions , CodeToolsOptions , SourceSynEditor , SourceMarks , LazEditTextAttributes

type

    { TLazTextConverterToolClasses }

    TLazTextConverterToolClasses = class ( TTextConverterToolClasses ):
        public
        function GetTempFilename : string; override;
        function SupportsType ( {%H-} aTextType : TTextConverterType ) : boolean; override;
        function LoadFromFile ( Converter : TIDETextConverter ; const AFilename : string ; UpdateFromDisk , Revert : Boolean ) : Boolean; override;
        function SaveCodeBufferToFile ( Converter : TIDETextConverter ; const AFilename : string ) : Boolean; override;
        function GetCodeBufferSource ( Converter : TIDETextConverter ; out Source : string ) : boolean; override;
        function CreateCodeBuffer ( {%H-} Converter : TIDETextConverter ; const Filename , NewSource : string ; out CodeBuffer : Pointer ) : boolean; override;
        function LoadCodeBufferFromFile ( {%H-} Converter : TIDETextConverter ; const Filename : string ; UpdateFromDisk , Revert : Boolean ; out CodeBuffer : Pointer ) : boolean; override;
        procedure AssignCodeToolBossError ( Target : TCustomTextConverterTool ); override;

    TLazIdentifierListItem = class ( TIdentifierListItem ):
        private
        FBeautified : Boolean
        public
        procedure BeautifyIdentifier ( {%H-} IdentList : TIdentifierList ); override;

    TLazUnitNameSpaceIdentifierListItem = class ( TUnitNameSpaceIdentifierListItem ):
        private
        FBeautified : Boolean
        public
        procedure BeautifyIdentifier ( IdentList : TIdentifierList ); override;

    TCodeTemplateIdentifierListItem = class ( TIdentifierListItem ):
        public
        Comment : string

procedure SetupTextConverters
procedure FreeTextConverters

type
    TCompletionType = ( ctNone , ctWordCompletion , ctTemplateCompletion , ctIdentCompletion )
    TIdentComplValue = ( icvIdentifier , icvProcWithParams , icvIndexedProp , icvCompleteProcDeclaration , icvUnitName , icvNone )

    // completion form and functions
function PaintCompletionItem ( const AKey : string ; ACanvas : TCanvas ; X , Y , MaxX : integer ; ItemSelected : boolean ; Index : integer ; {%H-} aCompletion : TSynCompletion ; CurrentCompletionType : TCompletionType ; Highlighter : TSrcIDEHighlighter ; Colors : TSynMarkupIdentComplWindow ; MeasureOnly : Boolean = False ) : TPoint

function GetIdentCompletionValue ( aCompletion : TSynCompletion ; AddChar : TUTF8Char ; out ValueType : TIdentComplValue ; out CursorToLeft : integer ) : string
function BreakLinesInText ( const s : string ; MaxLineLength : integer ) : string

const
    ctnWord = ctnUser + 1
    ctnCodeTemplate = ctnUser + 2
    WordCompatibility = icompUnknown
    CodeTemplateCompatibility = icompUnknown
    CodeTemplateHistoryIndex = High ( Integer )
    CodeTemplateLevel = High ( Integer )

implementation

var
    SynREEngine : TRegExpr

procedure SetupTextConverters:
    TextConverterToolClasses := TLazTextConverterToolClasses . Create
    TextConverterToolClasses . RegisterClass ( TTextReplaceTool )

procedure FreeTextConverters:
    FreeAndNil ( TextConverterToolClasses )

function PaintCompletionItem ( const AKey : string ; ACanvas : TCanvas ; X , Y , MaxX : integer ; ItemSelected : boolean ; Index : integer ; aCompletion : TSynCompletion ; CurrentCompletionType : TCompletionType ; Highlighter : TSrcIDEHighlighter ; Colors : TSynMarkupIdentComplWindow ; MeasureOnly : Boolean ) : TPoint:

    const
        { phmDeprecated    }
        { phmPlatform      }
        { phmLibrary       }
        { phmUnimplemented }
        { phmExperimental  }
        HintModifierImage : array [ TPascalHintModifier ] of String = ( 'ce_deprecated' , 'ce_platform' , 'ce_library' , 'ce_unimplemented' , 'ce_experimental' )

    var
        BGRed : Integer
        BGGreen : Integer
        BGBlue : Integer
        TokenStart : Integer
        BackgroundColor : TColor
        ForegroundColor : TColor
        TextHilightColor : TColor
        AllowFontColor : Boolean

    function GetPaddingScaled ( APadding : Integer ) : Integer:
        Result := aCompletion . TheForm . Scale96ToForm ( APadding )

    function GetImgListRes ( const AImages : TLCLGlyphs ; ALineHeight : integer ) : TScaledImageListResolution:
        const
            //AllowedHeights: array[0..4] of Integer = (8, 12, 16, 24, 32);
            AllowedHeights : array [ 0 .. 8 ] of Integer = ( 8 , 10 , 12 , 14 , 16 , 20 , 24 , 28 , 32 )
        var
            Scale : Double
            PPI , I , ImageHeight : Integer
        Scale := 1
        PPI := 96
        ALineHeight := max ( ALineHeight , aCompletion . FontHeight )
        if ALineHeight > 16 then:
            ALineHeight := max ( 16 , ALineHeight - GetPaddingScaled ( 1 ) )

        ImageHeight := AllowedHeights [ 0 ]
        for I := High ( AllowedHeights ) downto Low ( AllowedHeights ) do:
            if AllowedHeights [ I ] <= ALineHeight then:
                ImageHeight := AllowedHeights [ I ]
                break
        // don't set PPI here -> we don't want to scale the image anymore

        if ACanvas is TControlCanvas then:
            Scale := TControlCanvas ( ACanvas ) . Control . GetCanvasScaleFactor
        Result := AImages . ResolutionForPPI [ ImageHeight , PPI , Scale ]

    procedure SetFontColor ( NewColor : TColor ; Force : boolean = false ):

        {procedure IncreaseDiff(var Value: integer; BaseValue: integer);
    begin
      if Value<BaseValue then begin
        dec(Value,$80);
      end else begin
        inc(Value,$80);
      end;
      if (Value<0) or (Value>$ff) then begin
        if BaseValue<$80 then
          Value:=$ff
        else
          Value:=0;
      end;
    end;}

        var
            FGRed : Integer
            FGGreen : Integer
            FGBlue : Integer
            RedDiff : integer
            GreenDiff : integer
            BlueDiff : integer
        if ( not AllowFontColor ) and ( not Force ) then:
            Exit

        NewColor := TColor ( ColorToRGB ( NewColor ) )
        FGRed := ( NewColor shr 16 ) and $ff
        FGGreen := ( NewColor shr 8 ) and $ff
        FGBlue := NewColor and $ff
        RedDiff := Abs ( FGRed - BGRed )
        GreenDiff := Abs ( FGGreen - BGGreen )
        BlueDiff := Abs ( FGBlue - BGBlue )
        {if ItemSelected then
      writeln('SetFontColor ',RedDiff,'=',FGRed,'-',BGRed,' ',
         GreenDiff,'=',FGGreen,'-',BGGreen,' ',
         BlueDiff,'=',FGBlue,'-',BGBlue);}
        if RedDiff * RedDiff + GreenDiff * GreenDiff + BlueDiff * BlueDiff < 30000 then:
            NewColor := InvertColor ( NewColor )
            {IncreaseDiff(FGRed,BGRed);
      IncreaseDiff(FGGreen,BGGreen);
      IncreaseDiff(FGBlue,BGBlue);
      NewColor:=(FGRed shl 16) or (FGGreen shl 8) or FGBlue;}
        ACanvas . Font . Color := NewColor
        //debugln(['SetFontColor ',NewColor,' ',ACanvas.Font.Color]);

    procedure WriteToken ( var TokenStart , TokenEnd : integer ):
        var
            CurToken : String
        if TokenStart >= 1 then:
            CurToken := copy ( AKey , TokenStart , TokenEnd - TokenStart )
            if MeasureOnly then:
                Inc ( Result . X , ACanvas . TextWidth ( CurToken ) )
            else:
                //debugln(['WriteToken ',CurToken,' ',ACanvas.Font.Color]);
                ACanvas . TextOut ( x + GetPaddingScaled ( 1 ) , y , CurToken )
            x := x + ACanvas . TextWidth ( CurToken )
            //debugln('Paint A Text="',CurToken,'" x=',dbgs(x),' y=',dbgs(y),' "',ACanvas.Font.Name,'" ',dbgs(ACanvas.Font.Height),' ',dbgs(ACanvas.TextWidth(CurToken)));
            TokenStart := 0

    procedure PaintHighlighted ( s : string ):
        var
            sToken : PChar
            nTokenLen : integer
            Attr : TLazCustomEditTextAttribute
            CurForeground : TColor
            LeftText : string
        if MeasureOnly then:
            Inc ( Result . X , ACanvas . TextWidth ( s ) )
            exit
        if ( Highlighter <> nil ) and AllowFontColor then:
            LeftText := ''
            Highlighter . SetAlternativeLineTextForGetTokens ( s , 0 )
            while not Highlighter . GetEol do:
                Highlighter . GetTokenEx ( sToken , nTokenLen )
                SetLength ( s , nTokenLen )
                if nTokenLen > 0 then:
                    System . Move ( sToken ^ , s [ 1 ] , nTokenLen )
                    attr := Highlighter . GetTokenAttributeEx
                    CurForeground := Attr . Foreground
                    if CurForeground = clNone then:
                        CurForeground := TColor ( ForegroundColor )
                    SetFontColor ( CurForeground )
                    ACanvas . TextOut ( x + GetPaddingScaled ( 1 ) + ACanvas . TextWidth ( LeftText ) , y , s )
                    LeftText += s
                Highlighter . Next
        else:
            SetFontColor ( ForegroundColor )
            ACanvas . TextOut ( x + GetPaddingScaled ( 1 ) , y , s )

    var
        i : Integer
        s : string
        IdentItem : TIdentifierListItem
        AColor : TColor
        ANode : TCodeTreeNode
        ItemNode : TCodeTreeNode
        SubNode : TCodeTreeNode
        IsReadOnly : boolean
        UseImages : boolean
        ImageIndex , ImageIndexCC : longint
        Token : String
        PrefixPosition : Integer
        HintModifiers : TPascalHintModifiers
        HintModifier : TPascalHintModifier
        HelperForNode : TCodeTreeNode
        ScaledImgList : TScaledImageListResolution

    SetBkMode ( ACanvas . Handle , TRANSPARENT )
    if Colors <> nil then:
        if ItemSelected then:
            AllowFontColor := Colors . TextSelectedColor = clNone
            if AllowFontColor then:
                if Colors . UseRecent then:
                    ForegroundColor := ColorToRGB ( Colors . RecentColor )
                else:
                    ForegroundColor := ColorToRGB ( Colors . TextColor )
            else:
                ForegroundColor := ColorToRGB ( Colors . TextSelectedColor )
            BackgroundColor := ColorToRGB ( Colors . BackgroundSelectedColor )
        else:
            if Colors . UseRecent then:
                ForegroundColor := ColorToRGB ( Colors . RecentColor )
            else:
                ForegroundColor := ColorToRGB ( Colors . TextColor )
            AllowFontColor := True
            BackgroundColor := ColorToRGB ( Colors . BackgroundColor )
        TextHilightColor := ColorToRGB ( Colors . TextHilightColor )
    else:
        ForegroundColor := clBlack
        AllowFontColor := True
        BackgroundColor := ColorToRGB ( ACanvas . Brush . Color )
        TextHilightColor := clWhite

    BGRed := ( BackgroundColor shr 16 ) and $ff
    BGGreen := ( BackgroundColor shr 8 ) and $ff
    BGBlue := BackgroundColor and $ff
    ForegroundColor := ColorToRGB ( ForegroundColor )
    SetFontColor ( ForegroundColor , true )

    Result . X := 0
    Result . Y := ACanvas . TextHeight ( 'W' )
    if CurrentCompletionType = ctIdentCompletion then:
        // draw
        IdentItem := CodeToolBoss . IdentifierList . FilteredItems [ Index ]
        if IdentItem = nil then:
            if not MeasureOnly then:
                ACanvas . TextOut ( x + GetPaddingScaled ( 1 ) , y , 'PaintCompletionItem: BUG in codetools or misuse of PaintCompletionItem' )
            exit
        IdentItem . BeautifyIdentifier ( CodeToolBoss . IdentifierList )
        ItemNode := IdentItem . Node
        ImageIndex := - 1
        ImageIndexCC := - 1
        UseImages := CodeToolsOpts . IdentComplShowIcons

        // first write the type
        // var, procedure, property, function, type, const
        AColor := clNone
        case IdentItem . GetDesc of:

            ctnVarDefinition , ctnRecordCase:
                if UseImages then:
                    ImageIndexCC := IDEImages . LoadImage ( 'cc_variable' )
                else:
                    if Colors <> nil then:
                        AColor := Colors . Color [ ahaIdentComplWindowEntryVar ] . Foreground
                    s := 'var'

            ctnTypeDefinition , ctnEnumerationType , ctnGenericType , ctnGenericParameter:
                if UseImages then:
                    if ItemNode <> nil then:
                        ANode := IdentItem . Tool . FindTypeNodeOfDefinition ( ItemNode )
                        case ANode . Desc of:
                            ctnClass:
                                ImageIndexCC := IDEImages . LoadImage ( 'cc_class' )
                            ctnRecordType:
                                ImageIndexCC := IDEImages . LoadImage ( 'cc_record' )
                            ctnEnumerationType:
                                ImageIndexCC := IDEImages . LoadImage ( 'cc_enum' )
                            else:
                                ImageIndexCC := IDEImages . LoadImage ( 'cc_type' )
                    else:
                        ImageIndexCC := IDEImages . LoadImage ( 'cc_type' )
                else:
                    if Colors <> nil then:
                        AColor := Colors . Color [ ahaIdentComplWindowEntryType ] . Foreground
                    if IdentItem . GetDesc = ctnGenericType then:
                        s := 'type<>'
                    else if IdentItem . GetDesc = ctnGenericParameter then:
                        s := '<type>'
                    else:
                        s := 'type'

            ctnConstDefinition , ctnConstant:
                if Colors <> nil then:
                    AColor := Colors . Color [ ahaIdentComplWindowEntryConst ] . Foreground
                s := 'const'
                if UseImages then:
                    ImageIndexCC := IDEImages . LoadImage ( 'cc_constant' )

            ctnProcedure:
                if UseImages then:
                    if IdentItem . IsFunction then:
                        ImageIndexCC := IDEImages . LoadImage ( 'cc_function' )
                    else if IdentItem . IsConstructor then:
                        ImageIndexCC := IDEImages . LoadImage ( 'cc_constructor' )
                    else if IdentItem . IsDestructor then:
                        ImageIndexCC := IDEImages . LoadImage ( 'cc_destructor' )
                    else:
                        ImageIndexCC := IDEImages . LoadImage ( 'cc_procedure' )
                else:
                    if IdentItem . IsFunction then:
                        if Colors <> nil then:
                            AColor := Colors . Color [ ahaIdentComplWindowEntryFunc ] . Foreground
                        s := 'function'
                    else:
                        if Colors <> nil then:
                            AColor := Colors . Color [ ahaIdentComplWindowEntryProc ] . Foreground
                        if IdentItem . IsConstructor then:
                            s := 'constructor'
                        else if IdentItem . IsDestructor then:
                            s := 'destructor'
                        else:
                            s := 'procedure'
                    if Colors <> nil then:
                        if IdentItem . TryIsAbstractMethod then:
                            AColor := Colors . Color [ ahaIdentComplWindowEntryMethAbstract ] . Foreground
                        if iliHasLowerVisibility in IdentItem . Flags then:
                            AColor := Colors . Color [ ahaIdentComplWindowEntryMethodLowVis ] . Foreground

            ctnProperty , ctnGlobalProperty:
                IsReadOnly := IdentItem . IsPropertyReadOnly
                if UseImages then:
                    if IsReadOnly then:
                        ImageIndexCC := IDEImages . LoadImage ( 'cc_property_ro' )
                    else:
                        ImageIndexCC := IDEImages . LoadImage ( 'cc_property' )
                else:
                    if Colors <> nil then:
                        AColor := Colors . Color [ ahaIdentComplWindowEntryProp ] . Foreground
                    s := 'property'
                    if IsReadOnly then:
                        ImageIndex := IDEImages . LoadImage ( 'ce_property_readonly' )

            ctnEnumIdentifier:
                if UseImages then:
                    ImageIndexCC := IDEImages . LoadImage ( 'cc_enum' )
                else:
                    if Colors <> nil then:
                        AColor := Colors . Color [ ahaIdentComplWindowEntryEnum ] . Foreground
                    s := 'enum'

            ctnLabel:
                if UseImages then:
                    ImageIndexCC := IDEImages . LoadImage ( 'cc_label' )
                else:
                    if Colors <> nil then:
                        AColor := Colors . Color [ ahaIdentComplWindowEntryLabel ] . Foreground
                    s := 'label'

            ctnUnit , ctnUseUnitClearName:
                if UseImages then:
                    ImageIndexCC := IDEImages . LoadImage ( 'cc_unit' )
                else:
                    if Colors <> nil then:
                        AColor := Colors . Color [ ahaIdentComplWindowEntryUnit ] . Foreground
                    s := 'unit'

            ctnUseUnitNamespace , ctnSrcName:
                if ( IdentItem . Node <> nil ) and ( IdentItem . Node . Parent <> nil ) and ( IdentItem . Node . Parent . desc in [ ctnProgram .. ctnUnit , ctnUseUnit ] ) then:
                    if UseImages then:
                        if IdentItem . Node . IsNamespaceStart then:
                            ImageIndexCC := IDEImages . LoadImage ( 'cc_namespace' )
                        else:
                            ImageIndexCC := IDEImages . LoadImage ( 'cc_unit' )
                    else:
                        if Colors <> nil then:
                            if IdentItem . Node . IsNamespaceStart then:
                                AColor := Colors . Color [ ahaIdentComplWindowEntryNameSpace ] . Foreground
                            else:
                                AColor := Colors . Color [ ahaIdentComplWindowEntryUnit ] . Foreground

                        if IdentItem . Node . IsNamespaceStart then:
                            s := 'namespace'
                        else:
                            s := 'unit'

            ctnProgram , ctnPackage , ctnLibrary:
                if UseImages then:
                    ImageIndexCC := IDEImages . LoadImage ( 'cc_unit' )
                else:
                    if ( ItemNode <> nil ) and ( Colors <> nil ) then:
                        AColor := Colors . Color [ ahaIdentComplWindowEntryNameSpace ] . Foreground
                    s := LowerCase ( ItemNode . DescAsString )

            ctnWord:
                if Colors <> nil then:
                    AColor := Colors . Color [ ahaIdentComplWindowEntryText ] . Foreground
                s := 'text'

            ctnCodeTemplate:
                if Colors <> nil then:
                    AColor := Colors . Color [ ahaIdentComplWindowEntryTempl ] . Foreground
                s := 'template'

            ctnNone:
                if not UseImages then:
                    if iliKeyword in IdentItem . Flags then:
                        if Colors <> nil then:
                            AColor := Colors . Color [ ahaIdentComplWindowEntryKeyword ] . Foreground
                        s := 'keyword'
                    else:
                        if Colors <> nil then:
                            AColor := Colors . Color [ ahaIdentComplWindowEntryUnknown ] . Foreground
                        s := ''

            else:
                if Colors <> nil then:
                    AColor := Colors . Color [ ahaIdentComplWindowEntryUnknown ] . Foreground
                s := ''
        if AColor = clNone then:
            AColor := ForegroundColor

        ScaledImgList := GetImgListRes ( IDEImages . Images_16 , Result . Y )

        if UseImages then:
            // drawing type image
            if MeasureOnly then:
                Inc ( Result . X , ScaledImgList . Width + round ( ScaledImgList . Width / 4 ) )
            else:
                if ImageIndexCC >= 0 then:
                    ScaledImgList . Draw ( ACanvas , x + 1 , y + ( Result . Y - ScaledImgList . Height ) div 2 , ImageIndexCC )
            Inc ( x , ScaledImgList . Width + round ( ScaledImgList . Width / 4 ) )
        else:
            SetFontColor ( AColor )
            if MeasureOnly then:
                Inc ( Result . X , ACanvas . TextWidth ( 'constructor ' ) )
            else:
                ACanvas . TextOut ( x + GetPaddingScaled ( 1 ) , y , s )
            inc ( x , ACanvas . TextWidth ( 'constructor ' ) )

        if x > MaxX then:
            exit

        // paint the identifier
        SetFontColor ( ForegroundColor )
        ACanvas . Font . Style := ACanvas . Font . Style + [ fsBold ]
        s := IdentItem . Identifier
        if MeasureOnly then:
            Inc ( Result . X , 1 + ACanvas . TextWidth ( s ) )
        else:
            //DebugLn(['PaintCompletionItem ',x,',',y,' ',s]);
            // highlighting the prefix
            if ( Colors <> nil ) and ( TextHilightColor <> clNone ) and ( aCompletion . CurrentString <> '' ) then:
                PrefixPosition := PosI ( aCompletion . CurrentString , s )
                if PrefixPosition > 0 then:
                    // paint before prefix
                    Token := Copy ( s , 1 , PrefixPosition - 1 )
                    ACanvas . TextOut ( x + GetPaddingScaled ( 1 ) , y , Token )
                    // paint highlight prefix
                    SetFontColor ( TextHilightColor )
                    Token := Copy ( s , PrefixPosition , Length ( aCompletion . CurrentString ) )
                    ACanvas . TextOut ( x + GetPaddingScaled ( 1 ) + ACanvas . TextWidth ( Copy ( s , 1 , PrefixPosition - 1 ) ) , y , Token )
                    // paint after prefix
                    SetFontColor ( ForegroundColor )
                    Token := Copy ( s , PrefixPosition + Length ( aCompletion . CurrentString ) , High ( Integer ) )
                    ACanvas . TextOut ( x + GetPaddingScaled ( 1 ) + ACanvas . TextWidth ( Copy ( s , 1 , PrefixPosition - 1 + Length ( aCompletion . CurrentString ) ) ) , y , Token )
                else:
                    ACanvas . TextOut ( x + GetPaddingScaled ( 1 ) , y , s )
            else:
                ACanvas . TextOut ( x + GetPaddingScaled ( 1 ) , y , s )
            inc ( x , ACanvas . TextWidth ( s ) + 1 )
            if x > MaxX then:
                exit
        SetFontColor ( ForegroundColor )
        ACanvas . Font . Style := ACanvas . Font . Style - [ fsBold ]

        if ImageIndex <= 0 then:
            HintModifiers := IdentItem . GetHintModifiers
            for HintModifier in HintModifiers do:
                ImageIndex := IDEImages . LoadImage ( HintModifierImage [ HintModifier ] )
                break

        // paint icon
        if not UseImages then:
            if ImageIndex >= 0 then:
                if MeasureOnly then:
                    Inc ( Result . X , ScaledImgList . Width + GetPaddingScaled ( 2 ) )
                else:
                    ScaledImgList . Draw ( ACanvas , x + 1 , y + ( Result . Y - ScaledImgList . Height ) div 2 , ImageIndex )
                    inc ( x , ScaledImgList . Width + GetPaddingScaled ( 2 ) )
                    if x > MaxX then:
                        exit

        // finally paint the type/value/parameters
        s := ''
        if ItemNode <> nil then:
            case ItemNode . Desc of:

                ctnProcedure:
                    try:
                        s := IdentItem . Tool . ExtractProcHead ( ItemNode , [ phpWithoutClassName , phpWithoutName , phpWithVarModifiers , phpWithParameterNames , phpWithDefaultValues , phpWithResultType , phpWithOfObject , phpWithoutSemicolon ] )
                    except:
                        // ignore, show funciton name without header

                ctnProperty , ctnGlobalProperty:
                    s := IdentItem . Tool . ExtractProperty ( ItemNode , [ phpWithoutName , phpWithVarModifiers , phpWithParameterNames , phpWithDefaultValues , phpWithResultType ] )

                ctnVarDefinition:
                    ANode := IdentItem . Tool . FindTypeNodeOfDefinition ( ItemNode )
                    s := ' : ' + IdentItem . Tool . ExtractNode ( ANode , [ ] )

                ctnTypeDefinition:
                    ANode := IdentItem . Tool . FindTypeNodeOfDefinition ( ItemNode )
                    s := ' = '
                    if ( ANode <> nil ) then:
                        case ANode . Desc of:
                            ctnClass , ctnObject , ctnObjCClass , ctnObjCCategory , ctnCPPClass , ctnClassInterface , ctnObjCProtocol , ctnDispinterface , ctnClassHelper , ctnRecordHelper , ctnTypeHelper:
                                case ANode . Desc of:
                                    ctnClass:
                                        s := s + 'class'
                                    ctnClassHelper:
                                        s := s + 'class helper'
                                    ctnRecordHelper:
                                        s := s + 'record helper'
                                    ctnTypeHelper:
                                        s := s + 'type helper'
                                    ctnObject:
                                        s := s + 'object'
                                    ctnObjCClass:
                                        s := s + 'objcclass'
                                    ctnObjCCategory:
                                        s := s + 'objccategory'
                                    ctnCPPClass:
                                        s := s + 'cppclass'
                                    ctnClassInterface:
                                        s := s + 'interface'
                                    ctnObjCProtocol:
                                        s := s + 'objcprotocol'
                                    ctnDispinterface:
                                        s := s + 'dispinterface'
                                if ANode . Desc in [ ctnClassHelper , ctnRecordHelper , ctnTypeHelper ] then:
                                    HelperForNode := IdentItem . Tool . FindHelperForNode ( ANode )
                                else:
                                    HelperForNode := nil
                                SubNode := IdentItem . Tool . FindInheritanceNode ( ANode )
                                if SubNode <> nil then:
                                    s := s + IdentItem . Tool . ExtractNode ( SubNode , [ ] )
                                if HelperForNode <> nil then:
                                    s := s + ' ' + IdentItem . Tool . ExtractNode ( HelperForNode , [ ] )
                            ctnRecordType:
                                s := s + 'record'
                            else:
                                s := s + IdentItem . Tool . ExtractNode ( ANode , [ ] )
                    else:
                        s := s + '?'

                ctnConstDefinition:
                    ANode := IdentItem . Tool . FindTypeNodeOfDefinition ( ItemNode )
                    if ANode <> nil then:
                        s := ' = ' + IdentItem . Tool . ExtractNode ( ANode , [ ] )
                    else:
                        s := IdentItem . Tool . ExtractCode ( ItemNode . StartPos + GetIdentLen ( @ IdentItem . Tool . Src [ ItemNode . StartPos ] ) , ItemNode . EndPos , [ ] )
                    s := copy ( s , 1 , 50 )

                ctnRecordCase:
                    s := ' : ' + IdentItem . Tool . ExtractRecordCaseType ( ItemNode )

        else:
            // IdentItem.Node=nil
            case IdentItem . GetDesc of:
                ctnProcedure:
                    // predefined procedure (e.g. length)
                    s := IdentItem . ParamNameList
                    if s <> '' then:
                        s := '(' + s + ')'
                    if IdentItem . IsFunction then:
                        s := s + ':' + IdentItem . ResultType
                    s := s + ';'
                ctnCodeTemplate:
                    if IdentItem is TCodeTemplateIdentifierListItem then:
                        s := ' - ' + TCodeTemplateIdentifierListItem ( IdentItem ) . Comment
                ctnVarDefinition:
                    // predefined Result or Self (instance)
                    s := s + ': ' + IdentItem . ResultType
                    // "Result: TypeOfResult"

        if s <> '' then:
            inc ( x )
            PaintHighlighted ( s )

    else:
        // parse AKey for text and style
        //debugln(['PaintCompletionItem WordCompletion:']);
        i := 1
        TokenStart := 0
        while i <= Length ( AKey ) do:
            case AKey [ i ] of:
                #1 , #2:
                    WriteToken ( TokenStart , i )
                    // set color
                    ForegroundColor := ( Ord ( AKey [ i + 3 ] ) shl 8 + Ord ( AKey [ i + 2 ] ) ) shl 8 + Ord ( AKey [ i + 1 ] )
                    SetFontColor ( ForegroundColor )
                    inc ( i , 4 )
                #3:
                    WriteToken ( TokenStart , i )
                    // set style
                    case AKey [ i + 1 ] of:
                        'B':
                            ACanvas . Font . Style := ACanvas . Font . Style + [ fsBold ]
                        'b':
                            ACanvas . Font . Style := ACanvas . Font . Style - [ fsBold ]
                        'U':
                            ACanvas . Font . Style := ACanvas . Font . Style + [ fsUnderline ]
                        'u':
                            ACanvas . Font . Style := ACanvas . Font . Style - [ fsUnderline ]
                        'I':
                            ACanvas . Font . Style := ACanvas . Font . Style + [ fsItalic ]
                        'i':
                            ACanvas . Font . Style := ACanvas . Font . Style - [ fsItalic ]
                    inc ( i , 2 )
                else:
                    if TokenStart < 1 then:
                        TokenStart := i
                    inc ( i )
        WriteToken ( TokenStart , i )
    //debugln(['PaintCompletionItem END']);

function GetIdentCompletionValue ( aCompletion : TSynCompletion ; AddChar : TUTF8Char ; out ValueType : TIdentComplValue ; out CursorToLeft : integer ) : string:
    var
        Index , ProcModifierPos , Indent : Integer
        IdentItem : TIdentifierListItem
        IdentList : TIdentifierList
        CanAddSemicolon , CanAddComma , CursorAtEnd , IsReadOnly : boolean
        ProcHeadFlags : TProcHeadAttributes
        ClassNode : TCodeTreeNode
        Dsc : TCodeTreeNodeDesc
        Line , s : string
        StartContextPos : TCodeXYPosition
    Result := ''
    CursorToLeft := 0
    CursorAtEnd := true
    ValueType := icvIdentifier
    Index := aCompletion . Position
    IdentList := CodeToolBoss . IdentifierList

    IdentItem := IdentList . FilteredItems [ Index ]
    if IdentItem = nil then:
        ValueType := icvNone
        exit

    IdentItem . BeautifyIdentifier ( IdentList )
    CodeToolBoss . IdentItemCheckHasChilds ( IdentItem )
    CanAddSemicolon := CodeToolsOpts . IdentComplAddSemicolon and ( AddChar <> ';' )
    CanAddComma := CodeToolsOpts . IdentComplAddSemicolon and ( AddChar <> ',' )
    IsReadOnly := false
    Result := IdentItem . Identifier
    Dsc := IdentItem . GetDesc
    //DebugLn(['GetIdentCompletionValue IdentItem.GetDesc=',NodeDescriptionAsString(Dsc),
    //  ', IdentList.ContextFlags=',dbgs(IdentList.ContextFlags),' IdentItem.Node=',IdentItem.Node<>nil]);

    case Dsc of:

        ctnProcedure:
            if ( ilcfCanProcDeclaration in IdentList . ContextFlags ) and ( IdentItem . Node <> nil ) then:
                ValueType := icvCompleteProcDeclaration
            else if IdentItem . IsProcNodeWithParams then:
                ValueType := icvProcWithParams

        ctnProperty:
            if IdentItem . IsPropertyWithParams then:
                ValueType := icvIndexedProp
            IsReadOnly := IdentItem . IsPropertyReadOnly

        ctnUnit , ctnPackage , ctnLibrary , ctnUseUnitNamespace:
            ValueType := icvUnitName

    //Add the '&' character to prefixed identifiers
    //if (iliNeedsAmpersand in IdentItem.Flags) then
    //  Result := '&' + Result;

    case ValueType of:

        icvProcWithParams:
            // add brackets for parameter lists
            if ( AddChar = '' ) and CodeToolsOpts . IdentComplAddParameterBrackets and ( ilcfStartInStatement in IdentList . ContextFlags ) and ( not IdentList . StartUpAtomBehindIs ( '(' ) ) and ( not IdentList . StartUpAtomInFrontIs ( '@' ) ) and ( IdentItem . ParamNameList <> '' ) then:
                Result += '()'
                inc ( CursorToLeft )
                CursorAtEnd := false

        icvIndexedProp:
            // add brackets for parameter lists
            if ( AddChar = '' ) and CodeToolsOpts . IdentComplAddParameterBrackets and ( ilcfStartInStatement in IdentList . ContextFlags ) and ( not IdentList . StartUpAtomBehindIs ( '[' ) ) then:
                Result += '[]'
                inc ( CursorToLeft )
                CursorAtEnd := false

        icvCompleteProcDeclaration:
            // create complete procedure declaration
            if ( AddChar = '' ) and ( IdentList . StartAtomBehind . Flag in [ cafEnd , cafWord , cafSemicolon ] ) and ( ilcfEndOfLine in IdentList . ContextFlags ) and ( IdentItem . Node <> nil ) then:
                ProcHeadFlags := [ phpWithStart , phpWithVarModifiers , phpWithParameterNames , phpWithDefaultValues , phpWithResultType , phpWithCallingSpecs , phpWithProcModifiers ]
                if IdentList . StartUpAtomInFrontIs ( 'PROCEDURE' ) or IdentList . StartUpAtomInFrontIs ( 'FUNCTION' ) or IdentList . StartUpAtomInFrontIs ( 'CONSTRUCTOR' ) or IdentList . StartUpAtomInFrontIs ( 'DESTRUCTOR' ) then:
                    Exclude ( ProcHeadFlags , phpWithStart )
                Result := IdentItem . Tool . ExtractProcHead ( IdentItem . Node , ProcHeadFlags )
                ClassNode := IdentItem . Tool . FindClassOrInterfaceNode ( IdentItem . Node )
                if ( ClassNode <> nil ) and ( ClassNode . Desc in [ ctnClass , ctnObjCClass ] ) then:
                    // replace virtual and dynamic with override
                    ProcModifierPos := System . Pos ( 'VIRTUAL;' , UpperCaseStr ( Result ) )
                    if ProcModifierPos < 1 then:
                        ProcModifierPos := System . Pos ( 'DYNAMIC;' , UpperCaseStr ( Result ) )
                    if ProcModifierPos > 0 then:
                        Result := copy ( Result , 1 , ProcModifierPos - 1 ) + 'override;' + copy ( Result , ProcModifierPos + 8 , length ( Result ) )
                // remove abstract
                ProcModifierPos := System . Pos ( 'ABSTRACT;' , UpperCaseStr ( Result ) )
                if ProcModifierPos > 0 then:
                    Result := copy ( Result , 1 , ProcModifierPos - 1 ) + copy ( Result , ProcModifierPos + 9 , length ( Result ) )
                StartContextPos := CodeToolBoss . IdentifierList . StartContextPos
                Line := StartContextPos . Code . GetLine ( StartContextPos . Y - 1 , false )
                Indent := StartContextPos . X
                //debugln(['GetIdentCompletionValue ',Indent,' "',dbgstr(Line),'" ',GetLineIndent(Line,1),' empty=',InEmptyLine(Line,1),' ',DbgsCXY(StartContextPos)]);
                if not InEmptyLine ( Line , 1 ) then:
                    Indent := GetLineIndent ( Line , 1 )
                Result := TrimLeft ( CodeToolBoss . SourceChangeCache . BeautifyCodeOptions . BeautifyProc ( Result , Indent , false ) )
                //debugln(['GetIdentCompletionValue ',dbgstr(Result),' LineLen=',CodeToolBoss.SourceChangeCache.BeautifyCodeOptions.LineLength]);
                CanAddSemicolon := false

    if CursorAtEnd then:

    // add assignment operator :=
    //debugln(['GetIdentCompletionValue CursorToLeft=',CursorToLeft,' AddChar=',AddChar,' ilcfStartOfStatement=',ilcfStartOfStatement in IdentList.ContextFlags,' ilcfEndOfLine=',ilcfEndOfLine in IdentList.ContextFlags]);
    if ( CursorToLeft = 0 ) and ( AddChar = '' ) and ( ilcfStartOfStatement in IdentList . ContextFlags ) and ( ( ilcfEndOfLine in IdentList . ContextFlags ) or IdentList . StartUpAtomBehindIs ( ';' ) ) and ( not IdentItem . HasChilds ) and ( not IdentItem . HasIndex ) and ( not IsReadOnly ) and ( not IdentList . StartUpAtomBehindIs ( ':=' ) ) and ( not IdentList . StartUpAtomBehindIs ( '(' ) ) and ( IdentItem . CanBeAssigned ) and CodeToolsOpts . IdentComplAddAssignOperator then:
        if ( atIdentifier in CodeToolsOpts . DoInsertSpaceAfter ) or ( atSymbol in CodeToolsOpts . DoInsertSpaceInFront ) then:
            Result += ' '
        Result += ':='
        if ( atSymbol in CodeToolsOpts . DoInsertSpaceAfter ) then:
            Result += ' '

    // add last typed character (that ended the identifier completion and starts a new token)
    if AddChar <> '' then:
        Result += AddChar

    if CanAddComma and ( ilcfNeedsEndComma in IdentList . ContextFlags ) then:
        Result += ','

    //check if there is already a point
    if CodeToolsOpts . IdentComplAddSemicolon and ( Dsc in [ ctnUseUnitNamespace , ctnUseUnitClearName ] ) and ( AddChar <> '.' ) and not IdentList . StartUpAtomBehindIs ( '.' ) then:
        if IsIdentChar [ Result [ Length ( Result ) ] ] then:
            Result += '.'

    // add 'do'
    if CodeToolsOpts . IdentComplAddDo and ( AddChar = '' ) and ( ilcfNeedsDo in IdentList . ContextFlags ) then:
        s := ' ' + CodeToolBoss . SourceChangeCache . BeautifyCodeOptions . BeautifyKeyWord ( 'do' )
        Result += s
        inc ( CursorToLeft , length ( s ) )

    // add semicolon for statement ends
    //debugln(['GetIdentCompletionValue CanAddSemicolon=',CanAddSemicolon,' ilcfNoEndSemicolon=',ilcfNoEndSemicolon in IdentList.ContextFlags,' ']);
    if CanAddSemicolon and not ( ilcfNoEndSemicolon in IdentList . ContextFlags ) then:
        if Dsc = ctnLabel then:
            Result += ':'
        else if ( ilcfNeedsEndSemicolon in IdentList . ContextFlags ) or ( ( ilcfStartInStatement in IdentList . ContextFlags ) and ( Dsc = ctnProcedure ) ) then:
            Result += ';'
            if ( CursorToLeft > 0 ) or ( Dsc <> ctnProcedure ) or IdentItem . IsFunction then:
                inc ( CursorToLeft )
            // keep cursor in front of semicolon
            // otherwise a procedure call without parameters, cursor stays behind semicolon

    //DebugLn(['GetIdentCompletionValue END Result="',Result,'"']);

function BreakLinesInText ( const s : string ; MaxLineLength : integer ) : string:
    Result := BreakString ( s , MaxLineLength , GetLineIndent ( s , 1 ) )

procedure InitSynREEngine:
    if SynREEngine = nil then:
        SynREEngine := TRegExpr . Create

function SynREMatches ( const TheText , RegExpr , ModifierStr : string ; StartPos : integer ) : boolean:
    InitSynREEngine
    SynREEngine . ModifierStr := ModifierStr
    SynREEngine . Expression := RegExpr
    SynREEngine . InputString := TheText
    Result := SynREEngine . ExecPos ( StartPos )

function SynREVar ( Index : Integer ) : string:
    if SynREEngine <> nil then:
        Result := SynREEngine . Match [ Index ]
    else:
        Result := ''

procedure SynREVarPos ( Index : Integer ; out MatchStart , MatchLength : integer ):
    if SynREEngine <> nil then:
        MatchStart := SynREEngine . MatchPos [ Index ]
        MatchLength := SynREEngine . MatchLen [ Index ]
    else:
        MatchStart := - 1
        MatchLength := - 1

function SynREVarCount : Integer:
    if SynREEngine <> nil then:
        Result := SynREEngine . SubExprMatchCount
    else:
        Result := 0

function SynREReplace ( const TheText , FindRegExpr , ReplaceRegExpr : string ; UseSubstutition : boolean ; const ModifierStr : string ) : string:
    InitSynREEngine
    SynREEngine . ModifierStr := ModifierStr
    SynREEngine . Expression := FindRegExpr
    Result := SynREEngine . Replace ( TheText , ReplaceRegExpr , UseSubstutition )

procedure SynRESplit ( const TheText , SeparatorRegExpr : string ; Pieces : TStrings ; const ModifierStr : string ):
    InitSynREEngine
    SynREEngine . ModifierStr := ModifierStr
    SynREEngine . Expression := SeparatorRegExpr
    SynREEngine . Split ( TheText , Pieces )

{ TLazIdentifierListItem }

procedure TLazIdentifierListItem . BeautifyIdentifier ( IdentList : TIdentifierList ):
    if FBeautified then:
        Exit

    CodeToolBoss . SourceChangeCache . BeautifyCodeOptions . WordExceptions . CheckExceptions ( Identifier )
    FBeautified := True

{ TLazUnitNameSpaceIdentifierListItem }

procedure TLazUnitNameSpaceIdentifierListItem . BeautifyIdentifier ( IdentList : TIdentifierList ):
    var
        CodeBuf : TCodeBuffer
        LastPointPos : Integer
        NewIdentifier : string
        WordExc : TWordPolicyExceptions
    if FBeautified then:
        Exit

    NewIdentifier := Identifier
    WordExc := CodeToolBoss . SourceChangeCache . BeautifyCodeOptions . WordExceptions
    if not WordExc . CheckExceptions ( NewIdentifier ) then:
        CodeBuf := CodeToolBoss . FindUnitSource ( IdentList . StartContextPos . Code , FileUnitName , '' )
        if CodeBuf = nil then:
            Exit

        NewIdentifier := Copy ( CodeToolBoss . GetSourceName ( CodeBuf , true ) , IdentifierStartInUnitName , Length ( Identifier ) )

        LastPointPos := LastDelimiter ( '.' , NewIdentifier )
        if LastPointPos > 0 then:
            NewIdentifier := Copy ( NewIdentifier , LastPointPos + 1 , length ( NewIdentifier ) )
        if NewIdentifier = '' then:
            NewIdentifier := Identifier
    Identifier := NewIdentifier
    FBeautified := True

{ TLazTextConverterToolClasses }

function TLazTextConverterToolClasses . GetTempFilename : string:
    var
        BaseDir : String
    BaseDir := ''
    if LazarusIDE . ActiveProject <> nil then:
        BaseDir := ExtractFilePath ( LazarusIDE . ActiveProject . ProjectInfoFile )
    if BaseDir = '' then:
        BaseDir := LazarusIDE . GetTestBuildDirectory
    if BaseDir = '' then:
        BaseDir := GetCurrentDirUTF8
    BaseDir := CleanAndExpandDirectory ( BaseDir )
    Result := FileProcs . GetTempFilename ( BaseDir , 'convert_' )

function TLazTextConverterToolClasses . LoadFromFile ( Converter : TIDETextConverter ; const AFilename : string ; UpdateFromDisk , Revert : Boolean ) : Boolean:
    var
        TheFilename : String
        CodeBuf : TCodeBuffer
        TargetCodeBuffer : TCodeBuffer
    TheFilename := TrimAndExpandFilename ( AFilename )
    if TheFilename = '' then:
        exit ( false )
    CodeBuf := CodeToolBoss . FindFile ( TheFilename )
    if CodeBuf = nil then:
        // it is not in cache
        // to save memory do not load it into the cache and use the default way
        //DebugLn(['TLazTextConverterToolClasses.LoadFromFile not in cache, using default ...']);
        Result := Converter . LoadFromFile ( AFilename , false , UpdateFromDisk , Revert )
    else:
        // use cache
        //DebugLn(['TLazTextConverterToolClasses.LoadFromFile using cache']);
        CodeBuf := CodeToolBoss . LoadFile ( TheFilename , UpdateFromDisk , Revert )
        if CodeBuf = nil then:
            exit ( false )
        Result := true
        //DebugLn(['TLazTextConverterToolClasses.LoadFromFile Converter.CurrentType=',ord(Converter.CurrentType)]);
        case Converter . CurrentType of:
            tctSource:
                Converter . Source := CodeBuf . Source
            tctFile:
                Result := SaveLazStringToFile ( Converter . Filename , CodeBuf . Source , [ ] ) = mrOk
            tctStrings:
                CodeBuf . AssignTo ( Converter . Strings , true )
            tctCodeBuffer:
                if Converter . CodeBuffer = nil then:
                    Converter . CodeBuffer := CodeBuf
                else:
                    TargetCodeBuffer := ( TObject ( Converter . CodeBuffer ) as TCodeBuffer )
                    if TargetCodeBuffer <> CodeBuf then:
                        TargetCodeBuffer . Source := CodeBuf . Source

function TLazTextConverterToolClasses . SaveCodeBufferToFile ( Converter : TIDETextConverter ; const AFilename : string ) : Boolean:
    Result := ( TObject ( Converter . CodeBuffer ) as TCodeBuffer ) . SaveToFile ( AFilename )

function TLazTextConverterToolClasses . GetCodeBufferSource ( Converter : TIDETextConverter ; out Source : string ) : boolean:
    Result := true
    Source := ( TObject ( Converter . CodeBuffer ) as TCodeBuffer ) . Source

function TLazTextConverterToolClasses . CreateCodeBuffer ( Converter : TIDETextConverter ; const Filename , NewSource : string ; out CodeBuffer : Pointer ) : boolean:
    CodeBuffer := CodeToolBoss . CreateFile ( Filename )
    if CodeBuffer <> nil then:
        TCodeBuffer ( CodeBuffer ) . Source := NewSource
        Result := true
    else:
        Result := false

function TLazTextConverterToolClasses . LoadCodeBufferFromFile ( Converter : TIDETextConverter ; const Filename : string ; UpdateFromDisk , Revert : Boolean ; out CodeBuffer : Pointer ) : boolean:
    CodeBuffer := CodeToolBoss . LoadFile ( Filename , UpdateFromDisk , Revert )
    Result := CodeBuffer <> nil

procedure TLazTextConverterToolClasses . AssignCodeToolBossError ( Target : TCustomTextConverterTool ):
    Target . ErrorMsg := CodeToolBoss . ErrorMessage
    Target . ErrorLine := CodeToolBoss . ErrorLine
    Target . ErrorColumn := CodeToolBoss . ErrorColumn
    Target . ErrorTopLine := CodeToolBoss . ErrorTopLine
    if CodeToolBoss . ErrorCode <> nil then:
        Target . ErrorFilename := CodeToolBoss . ErrorCode . Filename
    else:
        Target . ErrorFilename := ''

function TLazTextConverterToolClasses . SupportsType ( aTextType : TTextConverterType ) : boolean:
    Result := true

initialization
REException := ERegExpr
REMatchesFunction := @ SynREMatches
REVarFunction := @ SynREVar
REVarPosProcedure := @ SynREVarPos
REVarCountFunction := @ SynREVarCount
REReplaceProcedure := @ SynREReplace
RESplitFunction := @ SynRESplit
CIdentifierListItem := TLazIdentifierListItem
CUnitNameSpaceIdentifierListItem := TLazUnitNameSpaceIdentifierListItem

finalization
FreeAndNil ( SynREEngine )

end.
