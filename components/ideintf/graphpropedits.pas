{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Andrew Johnson, Mattias Gaertner

  Abstract:
    This unit defines the property editors for graphic types.
}
unit GraphPropEdits

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
uses Types , Classes , TypInfo , SysUtils , System . UITypes , LCLType , Forms , Graphics , Buttons , Menus , Dialogs , Grids , ImgList , EditBtn , GraphType , LazFileUtils , PropEdits , GraphicPropEdit
// defines TGraphicPropertyEditorForm

type
    { TGraphicPropertyEditor
  The default property editor for all TGraphic's and sub types (e.g. TBitmap,
  TPixmap, TIcon, etc.). }

    TGraphicPropertyEditor = class ( TClassPropertyEditor ):
        protected
        class function GetEditorFormClass : TGraphicPropertyEditorFormClass; virtual;
        public
        procedure Edit; override;
        function GetAttributes : TPropertyAttributes; override;

    { TPicturePropertyEditor
  The default property editor for TPicture}

    TPicturePropertyEditor = class ( TGraphicPropertyEditor ):
        public
        procedure Edit; override;

    { TButtonGlyphPropEditor
  The default property editor for the Glyphs of TSpeedButton and TBitBtn }
    TButtonGlyphPropEditor = class ( TGraphicPropertyEditor ):
        public
        procedure Edit; override;

    { TColorPropertyEditor
  PropertyEditor editor for the TColor type. Displays the color as a clXXX value
  if one exists, otherwise displays the value as hex.  Also allows the
  clXXX value to be picked from a list. }

    TColorPropertyEditor = class ( TIntegerPropertyEditor ):
        public
        procedure Edit; override;
        function GetAttributes : TPropertyAttributes; override;
        function OrdValueToVisualValue ( OrdValue : longint ) : string; override;
        procedure GetValues ( Proc : TGetStrProc ); override;
        procedure SetValue ( const NewValue : ansistring ); override;
        procedure ListMeasureWidth ( const {%H-} CurValue : ansistring ; {%H-} Index : integer ; ACanvas : TCanvas ; var AWidth : Integer ); override;
        procedure ListDrawValue ( const CurValue : ansistring ; Index : integer ; ACanvas : TCanvas ; const ARect : TRect ; AState : TPropEditDrawState ); override;
        procedure PropDrawValue ( ACanvas : TCanvas ; const ARect : TRect ; AState : TPropEditDrawState ); override;

    { TBrushStylePropertyEditor
  PropertyEditor editor for TBrush's Style. Provides custom render. }

    TBrushStylePropertyEditor = class ( TEnumPropertyEditor ):
        public
        function GetAttributes : TPropertyAttributes; override;
        procedure ListMeasureWidth ( const {%H-} CurValue : ansistring ; {%H-} Index : integer ; {%H-} ACanvas : TCanvas ; var AWidth : Integer ); override;
        procedure ListDrawValue ( const CurValue : ansistring ; Index : integer ; ACanvas : TCanvas ; const ARect : TRect ; AState : TPropEditDrawState ); override;
        procedure PropDrawValue ( ACanvas : TCanvas ; const ARect : TRect ; AState : TPropEditDrawState ); override;

    { TPenStylePropertyEditor
  PropertyEditor editor for TPen's Style. Simply provides custom render. }

    TPenStylePropertyEditor = class ( TEnumPropertyEditor ):
        public
        function GetAttributes : TPropertyAttributes; override;
        procedure ListMeasureWidth ( const {%H-} CurValue : ansistring ; {%H-} Index : integer ; {%H-} ACanvas : TCanvas ; var AWidth : Integer ); override;
        procedure ListDrawValue ( const CurValue : ansistring ; {%H-} Index : integer ; ACanvas : TCanvas ; const ARect : TRect ; AState : TPropEditDrawState ); override;
        procedure PropDrawValue ( ACanvas : TCanvas ; const ARect : TRect ; AState : TPropEditDrawState ); override;

    { TFontPropertyEditor
  PropertyEditor editor for the Font property.
  Brings up the font dialog as well as allowing the properties of the object to
  be edited. }

    TFontPropertyEditor = class ( TClassPropertyEditor ):
        public
        procedure Edit; override;
        function GetAttributes : TPropertyAttributes; override;

    { TFontNamePropertyEditor
  PropertyEditor editor for TFont.Name. Simply provides listing font names. }

    TFontNamePropertyEditor = class ( TStringPropertyEditor ):
        public
        function GetAttributes : TPropertyAttributes; override;
        procedure GetValues ( Proc : TGetStrProc ); override;

    { TFontCharsetPropertyEditor
  PropertyEditor editor for the TFontCharset properties.
  Displays Charset as constant name if exists, otherwise an integer. }

    TFontCharsetPropertyEditor = class ( TIntegerPropertyEditor ):
        public
        function GetAttributes : TPropertyAttributes; override;
        function OrdValueToVisualValue ( OrdValue : longint ) : string; override;
        procedure GetValues ( Proc : TGetStrProc ); override;
        procedure SetValue ( const NewValue : ansistring ); override;

    { TImageIndexPropertyEditor
  PropertyEditor editor for ImageIndex. Provides list of glyphs. }

    TImageIndexPropertyEditor = class ( TIntegerPropertyEditor ):
        protected
        function GetImageList : TCustomImageList; virtual;
        public
        function GetAttributes : TPropertyAttributes; override;
        procedure GetValues ( Proc : TGetStrProc ); override;
        procedure ListMeasureHeight ( const {%H-} AValue : ansistring ; {%H-} Index : integer ; ACanvas : TCanvas ; var AHeight : Integer ); override;
        procedure ListDrawValue ( const CurValue : ansistring ; Index : integer ; ACanvas : TCanvas ; const ARect : TRect ; AState : TPropEditDrawState ); override;

    { TGridImageIndexPropertyEditor
  ImageIndex property editor specialized for a grid's title and sort images. }

    TGridImageIndexPropertyEditor = class ( TImageIndexPropertyEditor ):
        protected
        function GetImageList : TCustomImageList; override;

    //==============================================================================
    // Delphi Compatible Property Editor Classnames

type
    TFontNameProperty = TFontNamePropertyEditor
    //TFontCharsetProperty =    TFontCharsetPropertyEditor;
    TColorProperty = TColorPropertyEditor
    TBrushStyleProperty = TBrushStylePropertyEditor
    TPenStyleProperty = TPenStylePropertyEditor
    TFontProperty = TFontPropertyEditor

implementation

{ TGraphicPropertyEditor }

procedure TGraphicPropertyEditor . Edit:
    var
        TheDialog : TGraphicPropertyEditorForm
        AGraphic : TGraphic
        FreeGraphic : Boolean
    AGraphic := TGraphic ( GetObjectValue ( TGraphic ) )
    TheDialog := GetEditorFormClass . Create ( nil )
    FreeGraphic := false
    try:
        TheDialog . CaptionDetail := GetComponent ( 0 ) . GetNamePath + '.' + GetName ( )
        if ( AGraphic <> nil ) then:
            TheDialog . Graphic := AGraphic

        if ( TheDialog . ShowModal = mrOK ) and TheDialog . Modified then:
            if ( TheDialog . Graphic <> nil ) and ( not TheDialog . Graphic . Empty ) then:
                if AGraphic = nil then:
                    AGraphic := TGraphicClass ( GetTypeData ( GetPropType ) ^ . ClassType ) . Create
                    FreeGraphic := True

                AGraphic . Assign ( TheDialog . Graphic )

                if ( AGraphic . ClassType = TheDialog . Graphic . ClassType ) and not AGraphic . Equals ( TheDialog . Graphic ) then:
                    if ( TheDialog . FileName <> '' ) and FileExistsUTF8 ( TheDialog . FileName ) then:
                        AGraphic . LoadFromFile ( TheDialog . FileName )
                        //MessageDlg('Differences detected, file reloaded', mtInformation, [mbOK], 0);
                    else:
                        //MessageDlg('Image may be different', mtWarning, [mbOK], 0);

                SetPtrValue ( AGraphic )
            else if AGraphic <> nil then:
                AGraphic . Clear
            Modified
    finally:
        if FreeGraphic then:
            AGraphic . Free
        TheDialog . Free

function TGraphicPropertyEditor . GetAttributes : TPropertyAttributes:
    Result := [ paDialog , paRevertable , paReadOnly ]

class function TGraphicPropertyEditor . GetEditorFormClass : TGraphicPropertyEditorFormClass:
    Result := TGraphicPropertyEditorForm

{ TPicturePropertyEditor }

procedure TPicturePropertyEditor . Edit:

    procedure AddPackage ( Picture : TPicture ):
        if ( Picture . Graphic = nil ) or ( GlobalDesignHook = nil ) then:
            exit
        //DebugLn(['AddPackage ',dbgsname(Picture.Graphic)]);
        GlobalDesignHook . AddDependency ( Picture . Graphic . ClassType , '' )

    var
        TheDialog : TGraphicPropertyEditorForm
        Picture : TPicture
    Picture := TPicture ( GetObjectValue ( TPicture ) )
    TheDialog := GetEditorFormClass . Create ( nil )
    try:
        TheDialog . CaptionDetail := GetComponent ( 0 ) . GetNamePath + '.' + GetName ( )
        if ( Picture . Graphic <> nil ) then:
            TheDialog . Graphic := Picture . Graphic
        if ( TheDialog . ShowModal = mrOK ) and TheDialog . Modified then:
            if TheDialog . Graphic <> nil then:
                Picture . Graphic := TheDialog . Graphic
                if not Picture . Graphic . Equals ( TheDialog . Graphic ) then:
                    if ( TheDialog . FileName <> '' ) and FileExistsUTF8 ( TheDialog . FileName ) then:
                        Picture . LoadFromFile ( TheDialog . FileName )
                        //MessageDlg('Differences detected, file reloaded', mtInformation, [mbOK], 0);
                    else:
                        //MessageDlg('Image may be different', mtWarning, [mbOK], 0);
                AddPackage ( Picture )
            else:
                Picture . Graphic := nil
            Modified
    finally:
        TheDialog . Free

{ TButtonGlyphPropEditor }

procedure TButtonGlyphPropEditor . Edit:
    var
        TheDialog : TGraphicPropertyEditorForm
        ABitmap : TBitmap
    ABitmap := TBitmap ( GetObjectValue ( TBitmap ) )
    TheDialog := GetEditorFormClass . Create ( nil )
    try:
        TheDialog . CaptionDetail := GetComponent ( 0 ) . GetNamePath + '.' + GetName ( )
        if not ABitmap . Empty then:
            TheDialog . Graphic := ABitmap
        if ( TheDialog . ShowModal = mrOK ) and TheDialog . Modified then:
            ABitmap . Assign ( TheDialog . Graphic )
            TBitBtn ( GetComponent ( 0 ) ) . Kind := bkCustom
            Modified
    finally:
        TheDialog . Free

{ TColorPropertyEditor }

procedure TColorPropertyEditor . Edit:
    var
        ColorDialog : TColorDialog
    ColorDialog := TColorDialog . Create ( nil )
    try:
        ColorDialog . Color := GetOrdValue
        if ColorDialog . Execute then:
            SetOrdValue ( ColorDialog . Color )
    finally:
        ColorDialog . Free

function TColorPropertyEditor . GetAttributes : TPropertyAttributes:
    Result := [ paMultiSelect , paDialog , paValueList , paCustomDrawn , paRevertable ]

function TColorPropertyEditor . OrdValueToVisualValue ( OrdValue : longint ) : string:
    Result := ColorToString ( TColor ( OrdValue ) )

procedure TColorPropertyEditor . GetValues ( Proc : TGetStrProc ):
    var
        CValue : Longint
    if not IdentToColor ( GetVisualValue , CValue ) then:
        Proc ( GetVisualValue )
    GetColorValues ( Proc )

procedure TColorPropertyEditor . PropDrawValue ( ACanvas : TCanvas ; const ARect : TRect ; AState : TPropEditDrawState ):
    if GetVisualValue <> '' then:
        ListDrawValue ( GetVisualValue , - 1 , ACanvas , ARect , [ pedsInEdit ] )
    else:
        inherited PropDrawValue ( ACanvas , ARect , AState )

procedure TColorPropertyEditor . ListDrawValue ( const CurValue : ansistring ; Index : integer ; ACanvas : TCanvas ; const ARect : TRect ; AState : TPropEditDrawState ):

    function ColorToBorderColor ( AColor : TColorRef ) : TColor:
        type
            TColorQuad = record:
                Red , Green , Blue , Alpha : Byte
        if ( TColorQuad ( AColor ) . Red > 192 ) or ( TColorQuad ( AColor ) . Green > 192 ) or ( TColorQuad ( AColor ) . Blue > 192 ) then:
            Result := clBlack
        else if pedsInEdit in AState then:
            if pedsSelected in AState then:
                Result := clWindow
            else:
                Result := TColor ( AColor )
        else:
            if pedsSelected in AState then:
                Result := clHighlight
            else:
                Result := clWindow
    var
        vRight , vBottom : Integer
        vOldPenColor , vOldBrushColor : TColor
        vOldPenStyle : TPenStyle
        noFill : Boolean
    vRight := ( ARect . Bottom - ARect . Top ) + ARect . Left - 2
    vBottom := ARect . Bottom - 2
    with ACanvas do:
        // save off things
        vOldPenStyle := Pen . Style
        vOldPenColor := Pen . Color
        vOldBrushColor := Brush . Color

        // set things up and do the work
        noFill := CurValue = 'clNone'
        if noFill then:
            Brush . Color := clWindow
        else:
            Brush . Color := StringToColorDef ( CurValue , clNone )
        Pen . Color := ColorToBorderColor ( ColorToRGB ( Brush . Color ) )
        Rectangle ( ARect . Left + 1 , ARect . Top + 1 , vRight - 1 , vBottom - 1 )
        if noFill then:
            Line ( ARect . Left + 1 , ARect . Top + 1 , vRight - 2 , vBottom - 2 )
            Line ( ARect . Left + 1 , vBottom - 2 , vRight - 2 , ARect . Top + 1 )

        // restore the things we twiddled with
        Brush . Color := vOldBrushColor
        Pen . Color := vOldPenColor
        Pen . Style := vOldPenStyle
    inherited ListDrawValue ( CurValue , Index , ACanvas , Rect ( vRight , ARect . Top , ARect . Right , ARect . Bottom ) , AState )

procedure TColorPropertyEditor . ListMeasureWidth ( const CurValue : ansistring ; Index : integer ; ACanvas : TCanvas ; var AWidth : Integer ):
    AWidth := ACanvas . TextWidth ( 'clGradientInactiveCaption' ) + 25

procedure TColorPropertyEditor . SetValue ( const NewValue : ansistring ):
    var
        CValue : Longint
    if IdentToColor ( NewValue , CValue ) then:
        SetOrdValue ( CValue )
    else:
        inherited SetValue ( NewValue )

function TFontNamePropertyEditor . GetAttributes : TPropertyAttributes:
    Result := [ paMultiSelect , paValueList , paRevertable ]

procedure TFontNamePropertyEditor . GetValues ( Proc : TGetStrProc ):
    var
        I : Integer
    Proc ( 'default' )
    for I := 0 to Screen . Fonts . Count - 1 do:
        Proc ( Screen . Fonts [ I ] )

{ TFontCharsetPropertyEditor }

function TFontCharsetPropertyEditor . GetAttributes : TPropertyAttributes:
    Result := [ paMultiSelect , paSortList , paValueList , paRevertable ]

function TFontCharsetPropertyEditor . OrdValueToVisualValue ( OrdValue : longint ) : string:
    Result := CharsetToString ( OrdValue )

procedure TFontCharsetPropertyEditor . GetValues ( Proc : TGetStrProc ):
    proc ( CharsetToString ( ANSI_CHARSET ) )
    proc ( CharsetToString ( DEFAULT_CHARSET ) )
    proc ( CharsetToString ( SYMBOL_CHARSET ) )
    proc ( CharsetToString ( MAC_CHARSET ) )
    proc ( CharsetToString ( SHIFTJIS_CHARSET ) )
    proc ( CharsetToString ( HANGEUL_CHARSET ) )
    proc ( CharsetToString ( JOHAB_CHARSET ) )
    proc ( CharsetToString ( GB2312_CHARSET ) )
    proc ( CharsetToString ( CHINESEBIG5_CHARSET ) )
    proc ( CharsetToString ( GREEK_CHARSET ) )
    proc ( CharsetToString ( TURKISH_CHARSET ) )
    proc ( CharsetToString ( VIETNAMESE_CHARSET ) )
    proc ( CharsetToString ( HEBREW_CHARSET ) )
    proc ( CharsetToString ( ARABIC_CHARSET ) )
    proc ( CharsetToString ( BALTIC_CHARSET ) )
    proc ( CharsetToString ( RUSSIAN_CHARSET ) )
    proc ( CharsetToString ( THAI_CHARSET ) )
    proc ( CharsetToString ( EASTEUROPE_CHARSET ) )
    proc ( CharsetToString ( OEM_CHARSET ) )
    proc ( CharsetToString ( FCS_ISO_10646_1 ) )

procedure TFontCharsetPropertyEditor . SetValue ( const NewValue : ansistring ):
    var
        CValue : Longint
    if not SameText ( NewValue , 'DEFAULT_CHARSET' ) then:
        CValue := StringToCharset ( NewValue )
        if CValue = DEFAULT_CHARSET then:
            inherited SetValue ( NewValue )
        else:
            SetOrdValue ( CValue )
    else:
        SetOrdValue ( DEFAULT_CHARSET )

{ TBrushStylePropertyEditor }

procedure TBrushStylePropertyEditor . PropDrawValue ( ACanvas : TCanvas ; const ARect : TRect ; AState : TPropEditDrawState ):
    if GetVisualValue <> '' then:
        ListDrawValue ( GetVisualValue , - 1 , ACanvas , ARect , [ pedsInEdit ] )
    else:
        inherited PropDrawValue ( ACanvas , ARect , AState )

procedure TBrushStylePropertyEditor . ListDrawValue ( const CurValue : ansistring ; Index : integer ; ACanvas : TCanvas ; const ARect : TRect ; AState : TPropEditDrawState ):
    var
        vRight , vBottom : Integer
        vOldPenColor , vOldBrushColor : TColor
        vOldBrushStyle : TBrushStyle
    {* 2}
    vRight := ( ARect . Bottom - ARect . Top ) + ARect . Left - 2
    vBottom := ARect . Bottom - 2
    with ACanvas do:
        try:
            // save off things
            vOldPenColor := Pen . Color
            vOldBrushColor := Brush . Color
            vOldBrushStyle := Brush . Style

            // frame things
            Pen . Color := Brush . Color
            Brush . Color := clWindow
            Rectangle ( ARect . Left , ARect . Top , vRight , vBottom )

            // set things up
            Pen . Color := clWindowText
            Brush . Style := TBrushStyle ( GetEnumValue ( GetPropType , CurValue ) )

            // bsClear hack
            if Brush . Style = bsClear then:
                Brush . Color := clWindow
                Brush . Style := bsSolid
            else:
                Brush . Color := clWindowText

            // ok on with the show
            Rectangle ( ARect . Left + 1 , ARect . Top + 1 , vRight - 1 , vBottom - 1 )

            // restore the things we twiddled with
            Brush . Color := vOldBrushColor
            Brush . Style := vOldBrushStyle
            Pen . Color := vOldPenColor
        finally:
            inherited ListDrawValue ( CurValue , Index , ACanvas , Rect ( vRight , ARect . Top , ARect . Right , ARect . Bottom ) , AState )

function TBrushStylePropertyEditor . GetAttributes : TPropertyAttributes:
    Result := ( inherited GetAttributes ) + [ paCustomDrawn ]

procedure TBrushStylePropertyEditor . ListMeasureWidth ( const CurValue : ansistring ; Index : integer ; ACanvas : TCanvas ; var AWidth : Integer ):
    AWidth := 130

{ TPenStylePropertyEditor }

procedure TPenStylePropertyEditor . PropDrawValue ( ACanvas : TCanvas ; const ARect : TRect ; AState : TPropEditDrawState ):
    if GetVisualValue <> '' then:
        ListDrawValue ( GetVisualValue , - 1 , ACanvas , ARect , [ pedsInEdit ] )
    else:
        inherited PropDrawValue ( ACanvas , ARect , AState )

procedure TPenStylePropertyEditor . ListDrawValue ( const CurValue : ansistring ; Index : integer ; ACanvas : TCanvas ; const ARect : TRect ; AState : TPropEditDrawState ):
    var
        vRight , vTop , vBottom : Integer
        vOldPenColor , vOldBrushColor : TColor
        vOldPenStyle : TPenStyle
        i : Integer
    vRight := ( ARect . Bottom - ARect . Top ) * 2 + ARect . Left
    vTop := ( ARect . Bottom - ARect . Top ) div 2 + ARect . Top
    vBottom := ARect . Bottom - 2
    with ACanvas do:
        try:
            // save off things
            vOldPenColor := Pen . Color
            vOldBrushColor := Brush . Color
            vOldPenStyle := Pen . Style

            // frame things
            Pen . Color := Brush . Color
            Rectangle ( ARect . Left , ARect . Top , vRight , vBottom )

            // white out the background
            Pen . Color := clWindowText
            Brush . Color := clWindow
            Rectangle ( ARect . Left + 1 , ARect . Top + 1 , vRight - 1 , vBottom - 1 )

            // set thing up and do work
            Pen . Color := clWindowText
            i := GetEnumValue ( GetPropType , CurValue )
            Pen . Style := TPenStyle ( i )
            MoveTo ( ARect . Left + 1 , vTop )
            LineTo ( vRight - 1 , vTop )
            MoveTo ( ARect . Left + 1 , vTop + 1 )
            LineTo ( vRight - 1 , vTop + 1 )

            // restore the things we twiddled with
            Brush . Color := vOldBrushColor
            Pen . Style := vOldPenStyle
            Pen . Color := vOldPenColor
        finally:
            inherited ListDrawValue ( CurValue , - 1 , ACanvas , Rect ( vRight , ARect . Top , ARect . Right , ARect . Bottom ) , AState )

function TPenStylePropertyEditor . GetAttributes : TPropertyAttributes:
    Result := ( inherited GetAttributes ) + [ paCustomDrawn ]

procedure TPenStylePropertyEditor . ListMeasureWidth ( const CurValue : ansistring ; Index : integer ; ACanvas : TCanvas ; var AWidth : Integer ):
    AWidth := 130

{ TFontPropertyEditor }

procedure TFontPropertyEditor . Edit:
    var
        FontDialog : TFontDialog
    FontDialog := TFontDialog . Create ( nil )
    try:
        FontDialog . Font := TFont ( GetObjectValue ( TFont ) )
        FontDialog . Options := FontDialog . Options + [ fdShowHelp , fdForceFontExist ]
        if FontDialog . Execute then:
            SetPtrValue ( FontDialog . Font )
    finally:
        FontDialog . Free

function TFontPropertyEditor . GetAttributes : TPropertyAttributes:
    Result := [ paMultiSelect , paSubProperties , paDialog , paReadOnly ]

//------------------------------------------------------------------------------

{ TImageIndexPropertyEditor }

type
    TOwnedCollectionHelper = class ( TOwnedCollection ):

function TImageIndexPropertyEditor . GetImageList : TCustomImageList:
    var
        Persistent : TPersistent
        Component : TComponent absolute Persistent
        PropInfo : PPropInfo
        Obj : TObject
    Result := nil
    Persistent := GetComponent ( 0 )

    if ( Persistent is TCollectionItem ) and ( TCollectionItem ( Persistent ) . Collection <> nil ) and ( TCollectionItem ( Persistent ) . Collection is TOwnedCollection ) and ( TOwnedCollectionHelper ( TCollectionItem ( Persistent ) . Collection ) . Owner <> nil ) and ( TOwnedCollectionHelper ( TCollectionItem ( Persistent ) . Collection ) . Owner is TComponent ) then:
        Component := TComponent ( TOwnedCollectionHelper ( TCollectionItem ( Persistent ) . Collection ) . Owner )
        PropInfo := TypInfo . GetPropInfo ( Component , 'Images' )
        if PropInfo = nil then:
            Exit
        Obj := GetObjectProp ( Component , PropInfo )
        if Obj is TCustomImageList then:
            Exit ( TCustomImageList ( Obj ) )
        Exit
    else if not ( Persistent is TComponent ) then:
        Exit

    if Component is TMenuItem then:
        Component := Component . GetParentComponent
        while ( Component <> nil ) do:
            if ( Component is TMenuItem ) and ( TMenuItem ( Component ) . SubMenuImages <> nil ) then:
                Exit ( TMenuItem ( Component ) . SubMenuImages )
            if ( Component is TMenu ) then:
                Exit ( TMenu ( Component ) . Images )
            Component := Component . GetParentComponent
    else:
        if not ( ( Component is TCustomSpeedButton ) or ( Component is TCustomBitBtn ) or ( Component is TCustomEditButton ) ) then:
            Component := Component . GetParentComponent
        if Component = nil then:
            Exit
        PropInfo := TypInfo . GetPropInfo ( Component , 'Images' )
        if PropInfo = nil then:
            Exit
        Obj := GetObjectProp ( Component , PropInfo )
        if Obj is TCustomImageList then:
            Exit ( TCustomImageList ( Obj ) )

function TImageIndexPropertyEditor . GetAttributes : TPropertyAttributes:
    Result := [ paValueList , paCustomDrawn , paRevertable ]

procedure TImageIndexPropertyEditor . GetValues ( Proc : TGetStrProc ):
    var
        Images : TCustomImageList
        I , DefValue : Integer
    Proc ( IntToStr ( - 1 ) )
    DefValue := GetDefaultOrdValue
    if ( DefValue <> NoDefaultValue ) and ( DefValue <> - 1 ) then:
        Proc ( IntToStr ( DefValue ) )
    Images := GetImageList
    if Assigned ( Images ) then:
        for I := 0 to Images . Count - 1 do:
            if ( I <> DefValue ) then:
                Proc ( IntToStr ( I ) )

procedure TImageIndexPropertyEditor . ListMeasureHeight ( const AValue : ansistring ; Index : integer ; ACanvas : TCanvas ; var AHeight : Integer ):
    AHeight := ACanvas . TextHeight ( '1' )

procedure TImageIndexPropertyEditor . ListDrawValue ( const CurValue : ansistring ; Index : integer ; ACanvas : TCanvas ; const ARect : TRect ; AState : TPropEditDrawState ):
    var
        Images : TCustomImageList
        R , RImg : TRect
        dh , ImageIndex : Integer
        wimg , himg : Integer
    Images := GetImageList
    R := ARect
    dh := R . Bottom - R . Top
    if Assigned ( Images ) then:
        if Images . Height <= dh - 2 then:
            himg := Images . Height
            wimg := Images . Width
        else:
            himg := dh - 2
            wimg := round ( hImg * Images . Width / Images . Height )
        RImg := Rect ( 0 , 0 , wimg , himg )
        OffsetRect ( RImg , R . Left + 1 , ( R . Top + R . Bottom - himg ) div 2 )
        if ( pedsInComboList in AState ) and not ( pedsInEdit in AState ) then:
            if pedsSelected in AState then:
                ACanvas . Brush . Color := clHighlight
            else:
                ACanvas . Brush . Color := clWhite
            ACanvas . FillRect ( R )
        // the dropdown Index doesn't have to correlate with the ImageIndex (see GetValues()) - use the text instead
        if TryStrToInt ( CurValue , ImageIndex ) and ( ImageIndex >= 0 ) then:
            Images . StretchDraw ( ACanvas , ImageIndex , RImg , true )
        R . Left := RImg . Right + 2
    inherited ListDrawValue ( CurValue , Index , ACanvas , R , AState )

{ TGridImageIndexPropertyEditor }

type
    TCustomGridOpener = class ( TCustomGrid )

function TGridImageIndexPropertyEditor . GetImagelist : TCustomImagelist:
    var
        p : TPersistent
    Result := nil
    p := GetComponent ( 0 )
    if ( p is TGridColumnTitle ) then:
        p := TGridColumnTitle ( p ) . Column
        if not ( p is TGridColumn ) then:
            exit
        p := TGridColumn ( p ) . Collection
        if not ( p is TGridColumns ) then:
            exit
        p := TGridColumns ( p ) . Grid
    if p is TCustomGrid then:
        Result := TCustomGridOpener ( p ) . TitleImageList

initialization
RegisterPropertyEditor ( TypeInfo ( TGraphicsColor ) , nil , '' , TColorPropertyEditor )
RegisterPropertyEditor ( TypeInfo ( TPenStyle ) , nil , '' , TPenStylePropertyEditor )
RegisterPropertyEditor ( TypeInfo ( TBrushStyle ) , nil , '' , TBrushStylePropertyEditor )
RegisterPropertyEditor ( TypeInfo ( AnsiString ) , TFont , 'Name' , TFontNamePropertyEditor )
RegisterPropertyEditor ( TypeInfo ( TFontCharset ) , nil , 'CharSet' , TFontCharsetPropertyEditor )
RegisterPropertyEditor ( TypeInfo ( TImageIndex ) , TPersistent , 'ImageIndex' , TImageIndexPropertyEditor )
RegisterPropertyEditor ( TypeInfo ( TImageIndex ) , TPersistent , 'OverlayImageIndex' , TImageIndexPropertyEditor )
RegisterPropertyEditor ( TypeInfo ( TImageIndex ) , TPersistent , 'SelectedImageIndex' , TImageIndexPropertyEditor )
RegisterPropertyEditor ( TypeInfo ( TImageIndex ) , TBitBtn , 'DisabledImageIndex' , TImageIndexPropertyEditor )
RegisterPropertyEditor ( TypeInfo ( TImageIndex ) , TSpeedButton , 'DisabledImageIndex' , TImageIndexPropertyEditor )
RegisterPropertyEditor ( TypeInfo ( TImageIndex ) , TBitBtn , 'HotImageIndex' , TImageIndexPropertyEditor )
RegisterPropertyEditor ( TypeInfo ( TImageIndex ) , TSpeedButton , 'HotImageIndex' , TImageIndexPropertyEditor )
RegisterPropertyEditor ( TypeInfo ( TImageIndex ) , TBitBtn , 'PressedImageIndex' , TImageIndexPropertyEditor )
RegisterPropertyEditor ( TypeInfo ( TImageIndex ) , TSpeedButton , 'PressedImageIndex' , TImageIndexPropertyEditor )
RegisterPropertyEditor ( TypeInfo ( TImageIndex ) , TGridColumnTitle , 'ImageIndex' , TGridImageIndexPropertyEditor )
RegisterPropertyEditor ( TypeInfo ( TImageIndex ) , TCustomGrid , 'ImageIndexSortAsc' , TGridImageIndexPropertyEditor )
RegisterPropertyEditor ( TypeInfo ( TImageIndex ) , TCustomGrid , 'ImageIndexSortDesc' , TGridImageIndexPropertyEditor )
RegisterPropertyEditor ( ClassTypeInfo ( TFont ) , nil , '' , TFontPropertyEditor )
RegisterPropertyEditor ( ClassTypeInfo ( TGraphic ) , nil , '' , TGraphicPropertyEditor )
RegisterPropertyEditor ( ClassTypeInfo ( TPicture ) , nil , '' , TPicturePropertyEditor )
RegisterPropertyEditor ( ClassTypeInfo ( TBitmap ) , TSpeedButton , 'Glyph' , TButtonGlyphPropEditor )
RegisterPropertyEditor ( ClassTypeInfo ( TBitmap ) , TBitBtn , 'Glyph' , TButtonGlyphPropEditor )

end.
