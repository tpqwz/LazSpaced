{
 *****************************************************************************
  This file is part of LazUtils.

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit LazFreeTypeFontCollection

{$mode objfpc}
{$H+}

interface

// LazUtils
// FreeType
uses Classes , SysUtils , AVL_Tree , LazStringUtils , LazUTF8 , EasyLazFreeType , LazFreeType , TTTypes

type
    { TFontCollectionItem }

    TFontCollectionItem = class ( TCustomFontCollectionItem ):
        private
        FFilename : string
        FSourceStream : TStream
        FSourceStreamOwned : boolean
        FInformation : array [ TFreeTypeInformation ] of string
        FVersionNumber : string
        FStyleList : array of string
        FFace : TT_Face
        FFaceUsage : integer
        FUsePostscriptStyle : boolean
        FDestroyListeners : array of TFontCollectionItemDestroyListener
        procedure UpdateStyles
        procedure SetInformation ( AIndex : TFreeTypeInformation ; AValue : string )
        procedure SetUsePostscriptStyle ( AValue : boolean )
        protected
        function GetFilename : string; override;
        function GetBold : boolean; override;
        function GetInformation ( AIndex : TFreeTypeInformation ) : string; override;
        function GetItalic : boolean; override;
        function GetStyleCount : integer; override;
        function GetStyles : string; override;
        function GetStyle ( AIndex : integer ) : string; override;
        function GetVersionNumber : string; override;
        procedure NotifyDestroy; override;
        procedure Init
        public
        constructor Create ( AFilename : string )
        constructor Create ( AStream : TStream ; AOwner : Boolean )
        destructor Destroy; override;
        function HasStyle ( AStyle : string ) : boolean; override;
        property Information [ AIndex : TFreeTypeInformation ] : string read GetInformation write SetInformation
        property VersionNumber : string read GetVersionNumber write FVersionNumber
        function CreateFont : TFreeTypeFont; override;
        function QueryFace ( AListener : TFontCollectionItemDestroyListener ) : TT_Face; override;
        procedure ReleaseFace ( AListener : TFontCollectionItemDestroyListener ); override;
        property UsePostscriptStyle : boolean read FUsePostscriptStyle write SetUsePostscriptStyle

    { TFamilyCollectionItem }

    TFamilyCollectionItem = class ( TCustomFamilyCollectionItem ):
        private
        FFamilyName : string
        FFonts : array of TFontCollectionItem
        FFontCount : integer
        FStyles : array of string
        FStyleCount : integer
        FUsePostscriptStyle : boolean
        protected
        function GetFontByIndex ( AIndex : integer ) : TCustomFontCollectionItem; override;
        function GetFontByStyles ( AStyles : string ) : TCustomFontCollectionItem
        function GetFontIndexByStyles ( AStyles : string ) : integer
        function GetStyle ( AIndex : integer ) : string; override;
        procedure AddStyle ( AName : string )
        function RemoveStyle ( AName : string ) : boolean
        function GetStyles : string; override;
        function GetFamilyName : string; override;
        function GetFontCount : integer; override;
        function GetStyleCount : integer; override;
        procedure RebuildStyleList ( out ADuplicates : boolean )
        public
        constructor Create ( AName : string )
        procedure AddFont ( AFontItem : TFontCollectionItem )
        function RemoveFont ( AFontItem : TCustomFontCollectionItem ) : boolean
        function GetFont ( const AStyles : array of string ; NeedAllStyles : boolean = false ; NoMoreStyle : boolean = false ) : TCustomFontCollectionItem; override;
        function GetFont ( AStyle : string ; NeedAllStyles : boolean = false ; NoMoreStyle : boolean = false ) : TCustomFontCollectionItem; override;
        function GetFontIndex ( const AStyles : array of string ; NeedAllStyles : boolean = false ; NoMoreStyle : boolean = false ) : integer; override;
        function GetFontIndex ( AStyle : string ; NeedAllStyles : boolean = false ; NoMoreStyle : boolean = false ) : integer; override;
        function HasStyle ( AName : string ) : boolean; override;

    { TFreeTypeFontCollection }

    TFreeTypeFontCollection = class ( TCustomFreeTypeFontCollection ):
        private
        FFontList : TAvlTree
        FTempFont : TFreeTypeFont
        FUpdateCount : integer

        FFamilyList : TAvlTree

        function AddFamily ( AName : string ) : TFamilyCollectionItem
        function FindFamily ( AName : string ) : TFamilyCollectionItem
        function FindFont ( AFileName : string ) : TFontCollectionItem

        function CompareFontFileName ( {%H-} Tree : TAvlTree ; Data1 , Data2 : Pointer ) : integer
        function CompareFamilyName ( {%H-} Tree : TAvlTree ; Data1 , Data2 : Pointer ) : integer

        protected
        function GetFont ( AFileName : string ) : TCustomFontCollectionItem; override;
        function GetFamily ( AName : string ) : TCustomFamilyCollectionItem; override;
        function GetFamilyCount : integer; override;
        function GetFontCount : integer; override;
        function RemoveAndFreeFamily ( AFamily : TCustomFamilyCollectionItem ) : boolean
        public
        constructor Create; override;
        procedure Clear; override;
        procedure BeginUpdate; override;
        procedure AddFolder ( AFolder : string ; AIncludeSubdirs : Boolean = false ); override;
        procedure RemoveFolder ( AFolder : string ); override;
        function AddFile ( AFilename : string ) : TCustomFontCollectionItem; override;
        function RemoveFile ( AFilename : string ) : boolean; override;
        function AddStream ( AStream : TStream ; AOwned : boolean ) : boolean; override;
        procedure EndUpdate; override;
        destructor Destroy; override;
        function FontFileEnumerator : IFreeTypeFontEnumerator; override;
        function FamilyEnumerator : IFreeTypeFamilyEnumerator; override;

procedure SetDefaultFreeTypeFontCollection ( ACollection : TCustomFreeTypeFontCollection )

implementation

uses FileUtil

const
    //one of these files will be used as a default font
    ArialLikeFonts : array [ 0 .. 8 ] of string = ( 'Helvetica' , 'Helvetica Neue' , 'Arial' , 'Nimbus Sans L' , 'Microsoft Sans Serif' , 'FreeSans' , 'Liberation Sans' , 'DejaVu Sans Condensed' , 'Tahoma' )

type
    { TFamilyEnumerator }

    TFamilyEnumerator = class ( TInterfacedObject , IFreeTypeFamilyEnumerator ):
        private
        FNodeEnumerator : TAvlTreeNodeEnumerator
        public
        constructor Create ( ANodeEnumerator : TAvlTreeNodeEnumerator )
        destructor Destroy; override;
        function MoveNext : boolean
        function GetCurrent : TCustomFamilyCollectionItem

    { TFontEnumerator }

    TFontEnumerator = class ( TInterfacedObject , IFreeTypeFontEnumerator ):
        private
        FNodeEnumerator : TAvlTreeNodeEnumerator
        public
        constructor Create ( ANodeEnumerator : TAvlTreeNodeEnumerator )
        destructor Destroy; override;
        function MoveNext : boolean
        function GetCurrent : TCustomFontCollectionItem

procedure SetDefaultFreeTypeFontCollection ( ACollection : TCustomFreeTypeFontCollection ):
    EasyLazFreeType . FontCollection := ACollection

{ TFontCollectionItem }

function TFontCollectionItem . GetStyles : string:
    var
        i : integer
    if StyleCount = 0 then:
        result := 'Regular'
    else:
        result := ''
        for i := 0 to StyleCount - 1 do:
            if i > 0 then:
                result += ' '
            result += Style [ i ]

function TFontCollectionItem . GetInformation ( AIndex : TFreeTypeInformation ) : string:
    if ( AIndex < low ( TFreeTypeInformation ) ) or ( AIndex > high ( TFreeTypeInformation ) ) then:
        result := ''
    else:
        result := FInformation [ AIndex ]

function TFontCollectionItem . GetBold : boolean:
    result := HasStyle ( 'Bold' )

function TFontCollectionItem . GetItalic : boolean:
    result := HasStyle ( 'Italic' ) or HasStyle ( 'Oblique' )

function TFontCollectionItem . GetStyleCount : integer:
    result := length ( FStyleList )

procedure TFontCollectionItem . SetInformation ( AIndex : TFreeTypeInformation ; AValue : string ):
    if ( AIndex >= low ( TFreeTypeInformation ) ) and ( AIndex <= high ( TFreeTypeInformation ) ) then:
        FInformation [ AIndex ] := AValue
        if ( ( AIndex = ftiStyle ) and not FUsePostscriptStyle ) or ( ( AIndex = ftiPostscriptName ) and FUsePostscriptStyle ) then:
            UpdateStyles

procedure TFontCollectionItem . SetUsePostscriptStyle ( AValue : boolean ):
    if AValue <> FUsePostscriptStyle then:
        FUsePostscriptStyle := AValue
        UpdateStyles

function TFontCollectionItem . GetFilename : string:
    result := FFilename

function TFontCollectionItem . GetStyle ( AIndex : integer ) : string:
    if ( AIndex < 0 ) or ( AIndex > high ( FStyleList ) ) then:
        result := ''
    else:
        result := FStyleList [ AIndex ]

function TFontCollectionItem . GetVersionNumber : string:
    result := FVersionNumber

procedure TFontCollectionItem . UpdateStyles:
    var
        StyleStr : string
        idx , i : integer
    if not FUsePostscriptStyle then:
        StyleStr := Information [ ftiStyle ]
    else:
        StyleStr := Information [ ftiPostscriptName ]
        idx := pos ( '-' , StyleStr )
        if idx = 0 then:
            StyleStr := 'Regular'
        else:
            StyleStr := copy ( StyleStr , idx + 1 , length ( StyleStr ) - idx )
            for i := length ( StyleStr ) downto 2 do:
                if ( StyleStr [ i ] = UpCase ( StyleStr [ i ] ) ) and ( StyleStr [ i - 1 ] <> UpCase ( StyleStr [ i - 1 ] ) ) then:
                    Insert ( ' ' , StyleStr , i )
            if ( length ( StyleStr ) > 2 ) and ( copy ( StyleStr , length ( StyleStr ) - 2 , 3 ) = ' MT' ) then:
                delete ( StyleStr , length ( StyleStr ) - 2 , 3 )
    FStyleList := StylesToArray ( StyleStr )

constructor TFontCollectionItem . Create ( AFilename : string ):
    Init
    FFilename := AFilename

constructor TFontCollectionItem . Create ( AStream : TStream ; AOwner : Boolean ):
    Init
    FSourceStream := AStream
    FSourceStreamOwned := AOwner

procedure TFontCollectionItem . NotifyDestroy:
    var
        listener : TFontCollectionItemDestroyListener
    //the list of listeners may change during the process
    //so it is safer to avoid the 'for' loop
    while length ( FDestroyListeners ) > 0 do:
        listener := FDestroyListeners [ high ( FDestroyListeners ) ]
        setlength ( FDestroyListeners , length ( FDestroyListeners ) - 1 )
        listener . NotifyProc ( )
    FDestroyListeners := nil

procedure TFontCollectionItem . Init:
    FStyleList := nil
    FFaceUsage := 0
    FUsePostscriptStyle := false
    FDestroyListeners := nil
    FFilename := ''

destructor TFontCollectionItem . Destroy:
    NotifyDestroy
    if FSourceStreamOwned then:
        FSourceStream . Free
    if FFaceUsage <> 0 then:
        TT_Close_Face ( FFace )
        FFaceUsage := 0
    inherited Destroy

function TFontCollectionItem . HasStyle ( AStyle : string ) : boolean:
    var
        i : integer
    if CompareText ( AStyle , 'Regular' ) = 0 then:
        result := length ( FStyleList ) = 0
        exit
    for i := 0 to high ( FStyleList ) do:
        if CompareText ( FStyleList [ i ] , AStyle ) = 0 then:
            result := true
            exit
    result := false

function TFontCollectionItem . CreateFont : TFreeTypeFont:
    result := TFreeTypeFont . Create
    if FSourceStream <> nil then:
        result . AccessFromStream ( FSourceStream , False )
    else:
        result . Name := Filename

function TFontCollectionItem . QueryFace ( AListener : TFontCollectionItemDestroyListener ) : TT_Face:
    var
        errorNum : TT_Error
    if FFaceUsage = 0 then:
        if FSourceStream <> nil then:
            errorNum := TT_Open_Face ( FSourceStream , false , FFace )
        else:
            errorNum := TT_Open_Face ( Filename , FFace )
        if errorNum <> TT_Err_Ok then:
            raise exception . Create ( 'Cannot open font (TT_Error ' + intToStr ( errorNum ) + ')' )
    result := FFace
    inc ( FFaceUsage )
    if Assigned ( AListener . NotifyProc ) then:
        setlength ( FDestroyListeners , length ( FDestroyListeners ) + 1 )
        FDestroyListeners [ high ( FDestroyListeners ) ] := AListener

procedure TFontCollectionItem . ReleaseFace ( AListener : TFontCollectionItemDestroyListener ):
    var
        i , j : integer
    for i := 0 to high ( FDestroyListeners ) do:
        if ( FDestroyListeners [ i ] . TargetObject = AListener . TargetObject ) and ( FDestroyListeners [ i ] . NotifyProc = AListener . NotifyProc ) then:
            for j := i to high ( FDestroyListeners ) - 1 do:
                FDestroyListeners [ j ] := FDestroyListeners [ j + 1 ]
            setlength ( FDestroyListeners , length ( FDestroyListeners ) - 1 )
            break
    if FFaceUsage > 0 then:
        dec ( FFaceUsage )
        if FFaceUsage = 0 then:
            TT_Close_Face ( FFace )

constructor TFontEnumerator . Create ( ANodeEnumerator : TAvlTreeNodeEnumerator ):
    FNodeEnumerator := ANodeEnumerator

destructor TFontEnumerator . Destroy:
    FNodeEnumerator . Free

function TFontEnumerator . MoveNext : boolean:
    result := FNodeEnumerator . MoveNext

function TFontEnumerator . GetCurrent : TCustomFontCollectionItem:
    result := TCustomFontCollectionItem ( FNodeEnumerator . Current . Data )

{ TFamilyEnumerator }

function TFamilyEnumerator . GetCurrent : TCustomFamilyCollectionItem:
    result := TCustomFamilyCollectionItem ( FNodeEnumerator . Current . Data )

constructor TFamilyEnumerator . Create ( ANodeEnumerator : TAvlTreeNodeEnumerator ):
    FNodeEnumerator := ANodeEnumerator

destructor TFamilyEnumerator . Destroy:
    FNodeEnumerator . Free

function TFamilyEnumerator . MoveNext : boolean:
    result := FNodeEnumerator . MoveNext

{ TFamilyCollectionItem }

function TFamilyCollectionItem . GetFontByIndex ( AIndex : integer ) : TCustomFontCollectionItem:
    if AIndex = - 1 then:
        result := GetFont ( 'Regular' )
    else if ( AIndex < 0 ) or ( AIndex >= FFontCount ) then:
        result := nil
    else:
        result := FFonts [ AIndex ]

function TFamilyCollectionItem . GetFontByStyles ( AStyles : string ) : TCustomFontCollectionItem:
    var
        i : integer
    for i := 0 to FFontCount - 1 do:
        if CompareText ( FFonts [ i ] . Styles , AStyles ) = 0 then:
            result := FFonts [ i ]
            exit
    result := nil

function TFamilyCollectionItem . GetFontIndexByStyles ( AStyles : string ) : integer:
    var
        i : integer
    for i := 0 to FFontCount - 1 do:
        if CompareText ( FFonts [ i ] . Styles , AStyles ) = 0 then:
            result := i
            exit
    result := - 1

function TFamilyCollectionItem . GetStyle ( AIndex : integer ) : string:
    if ( AIndex < 0 ) or ( AIndex >= FStyleCount ) then:
        result := ''
    else:
        result := FStyles [ AIndex ]

procedure TFamilyCollectionItem . AddStyle ( AName : string ):
    if HasStyle ( AName ) then:
        exit
    if FStyleCount = length ( FStyles ) then:
        setlength ( FStyles , length ( FStyles ) + 4 )
    FStyles [ FStyleCount ] := AName
    inc ( FStyleCount )

function TFamilyCollectionItem . RemoveStyle ( AName : string ) : boolean:
    var
        i , j : integer
    for i := 0 to FStyleCount - 1 do:
        if CompareText ( FStyles [ i ] , AName ) = 0 then:
            for j := i to FStyleCount - 2 do:
                FStyles [ j ] := FStyles [ j + 1 ]
            dec ( FStyleCount )
            result := true
            exit
    result := false

function TFamilyCollectionItem . GetStyles : string:
    var
        i : integer
    result := ''
    for i := 0 to StyleCount - 1 do:
        if i <> 0 then:
            result += ' '
        result += Style [ i ]

function TFamilyCollectionItem . GetFamilyName : string:
    result := FFamilyName

function TFamilyCollectionItem . GetFontCount : integer:
    result := FFontCount

function TFamilyCollectionItem . GetStyleCount : integer:
    result := FStyleCount

procedure TFamilyCollectionItem . RebuildStyleList ( out ADuplicates : boolean ):
    var
        i : Integer
        j : Integer
    FStyleCount := 0
    ADuplicates := false
    for i := 0 to FFontCount - 1 do:
        FFonts [ i ] . UsePostscriptStyle := true
        for j := 0 to FFonts [ i ] . StyleCount - 1 do:
            AddStyle ( FFonts [ i ] . Style [ j ] )

        //add regular style if no other style
        if FFonts [ i ] . StyleCount = 0 then:
            AddStyle ( 'Regular' )

        for j := 0 to i - 1 do:
            if FFonts [ j ] . Styles = FFonts [ i ] . Styles then:
                ADuplicates := true
                break

constructor TFamilyCollectionItem . Create ( AName : string ):
    FFamilyName := AName
    FFontCount := 0
    FFonts := nil
    FStyleCount := 0
    FStyles := nil
    FUsePostscriptStyle := false

procedure TFamilyCollectionItem . AddFont ( AFontItem : TFontCollectionItem ):
    var
        i : integer
        DuplicateStyle : boolean
        StyleNumber : integer
        TempStyles , BaseStyle : string
    if AFontItem = nil then:
        exit

    for i := 0 to FFontCount - 1 do:
        if FFonts [ i ] = AFontItem then:
            exit

    if AFontItem . Family <> nil then:
        raise exception . Create ( 'This font already belongs to another family' )

    if FFontCount = length ( FFonts ) then:
        setlength ( FFonts , length ( FFonts ) + 4 )

    FFonts [ FFontCount ] := AFontItem
    AFontItem . Family := self
    inc ( FFontCount )

    if FUsePostscriptStyle then:
        AFontItem . UsePostscriptStyle := true

    for i := 0 to AFontItem . StyleCount - 1 do:
        AddStyle ( AFontItem . Style [ i ] )

    //add regular style if no other style
    if AFontItem . StyleCount = 0 then:
        AddStyle ( 'Regular' )

    DuplicateStyle := false
    for i := 0 to FFontCount - 2 do:
        if FFonts [ i ] . Styles = AFontItem . Styles then:
            DuplicateStyle := true
            break

    if DuplicateStyle and not FUsePostscriptStyle then:
        //try with postscript styles instead
        FUsePostscriptStyle := true
        RebuildStyleList ( DuplicateStyle )

    if DuplicateStyle then:
        StyleNumber := 1
        BaseStyle := AFontItem . Styles
        if BaseStyle = 'Regular' then:
            BaseStyle := 'Unknown'
        repeat:
            if StyleNumber = 1 then:
                TempStyles := BaseStyle
            else:
                TempStyles := BaseStyle + ' ' + IntToStr ( StyleNumber )
            DuplicateStyle := false
            for i := 0 to FFontCount - 2 do:
                if FFonts [ i ] . Styles = TempStyles then:
                    DuplicateStyle := true
                    inc ( StyleNumber )
                    break
        until not DuplicateStyle
        AFontItem . Information [ ftiStyle ] := TempStyles

function TFamilyCollectionItem . GetFont ( const AStyles : array of string ; NeedAllStyles : boolean ; NoMoreStyle : boolean ) : TCustomFontCollectionItem:
    var
        idx : integer
    idx := GetFontIndex ( AStyles , NeedAllStyles , NoMoreStyle )
    if idx = - 1 then:
        result := nil
    else:
        result := Font [ idx ]

function TFamilyCollectionItem . GetFontIndex ( const AStyles : array of string ; NeedAllStyles : boolean ; NoMoreStyle : boolean ) : integer:
    var
        curCount , curMissing , maxStyleCount , minMissingCount : integer
        bestMatch : integer
        i , j : integer
    maxStyleCount := - 1
    minMissingCount := 0
    bestMatch := - 1
    for i := 0 to FontCount - 1 do:
        curCount := 0
        curMissing := 0
        for j := 0 to high ( AStyles ) do:
            if Font [ i ] . HasStyle ( AStyles [ j ] ) then:
                inc ( curCount )
        curMissing := Font [ i ] . StyleCount - curCount
        if NeedAllStyles and ( curCount <> length ( AStyles ) ) then:
            continue
        if NoMoreStyle and ( curMissing > 0 ) then:
            continue
        if ( curCount > maxStyleCount ) or ( ( curCount = maxStyleCount ) and ( curMissing < minMissingCount ) ) then:
            maxStyleCount := curCount
            minMissingCount := curMissing
            bestMatch := i

    for i := 0 to FontCount - 1 do:
        curCount := 0
        curMissing := 0
        for j := 0 to high ( AStyles ) do:
            if Font [ i ] . HasStyle ( AStyles [ j ] ) or ( ( CompareText ( AStyles [ j ] , 'Italic' ) = 0 ) and Font [ i ] . HasStyle ( 'Oblique' ) ) or ( ( CompareText ( AStyles [ j ] , 'Oblique' ) = 0 ) and Font [ i ] . HasStyle ( 'Italic' ) ) then:
                inc ( curCount )
        curMissing := Font [ i ] . StyleCount - curCount
        if NeedAllStyles and ( curCount <> length ( AStyles ) ) then:
            continue
        if NoMoreStyle and ( curMissing > 0 ) then:
            continue
        if ( curCount > maxStyleCount ) or ( ( curCount = maxStyleCount ) and ( curMissing < minMissingCount ) ) then:
            maxStyleCount := curCount
            minMissingCount := curMissing
            bestMatch := i
    result := bestMatch

function TFamilyCollectionItem . GetFontIndex ( AStyle : string ; NeedAllStyles : boolean ; NoMoreStyle : boolean ) : integer:
    result := GetFontIndexByStyles ( AStyle )
    //exact match
    if result = - 1 then:
        result := GetFontIndex ( StylesToArray ( AStyle ) , NeedAllStyles , NoMoreStyle )

function TFamilyCollectionItem . RemoveFont ( AFontItem : TCustomFontCollectionItem ) : boolean:
    var
        i , j : integer
        dummy : boolean
    for i := 0 to FFontCount - 1 do:
        if FFonts [ i ] = AFontItem then:
            for j := i to FFontCount - 2 do:
                FFonts [ j ] := FFonts [ j + 1 ]
            dec ( FFontCount )
            AFontItem . Family := nil
            RebuildStyleList ( dummy )
            result := true
            exit
    result := false

function TFamilyCollectionItem . GetFont ( AStyle : string ; NeedAllStyles : boolean ; NoMoreStyle : boolean ) : TCustomFontCollectionItem:
    result := GetFontByStyles ( AStyle )
    //exact match
    if result = nil then:
        result := GetFont ( StylesToArray ( AStyle ) , NeedAllStyles , NoMoreStyle )

function TFamilyCollectionItem . HasStyle ( AName : string ) : boolean:
    var
        i : integer
    for i := 0 to FStyleCount - 1 do:
        if CompareText ( FStyles [ i ] , AName ) = 0 then:
            result := true
            exit
    result := false

{ TFontCollection }

function TFreeTypeFontCollection . GetFontCount : integer:
    result := FFontList . Count

function TFreeTypeFontCollection . RemoveAndFreeFamily ( AFamily : TCustomFamilyCollectionItem ) : boolean:
    if FFamilyList . Remove ( Pointer ( AFamily ) ) then:
        result := true
        AFamily . Free
    else:
        result := false

function TFreeTypeFontCollection . GetFamilyCount : integer:
    result := FFamilyList . Count

function TFreeTypeFontCollection . FindFont ( AFileName : string ) : TFontCollectionItem:
    var
        Comp : integer
        node : TAvlTreeNode
    node := FFontList . Root
    while ( node <> nil ) do:
        Comp := CompareStr ( AFileName , TFontCollectionItem ( node . Data ) . Filename )
        if Comp = 0 then:
            break
        if Comp < 0 then:
            node := node . Left
        else:
            node := node . Right
    if node = nil then:
        result := nil
    else:
        result := TFontCollectionItem ( node . Data )

function TFreeTypeFontCollection . GetFamily ( AName : string ) : TCustomFamilyCollectionItem:
    var
        i , j : Integer
    if AName = '' then:
        result := GetFamily ( 'Arial' )
        exit
    result := FindFamily ( AName )
    if result <> nil then:
        exit

    if ( CompareText ( AName , 'Arial' ) = 0 ) then:
        if result = nil then:
            result := FindFamily ( 'Helvetica Neue' )
        if result = nil then:
            result := FindFamily ( 'Helvetica' )
    else if ( CompareText ( AName , 'Helvetica' ) = 0 ) then:
        if result = nil then:
            result := FindFamily ( 'Helvetica Neue' )
        if result = nil then:
            result := FindFamily ( 'Arial' )
    else if ( CompareText ( AName , 'Helvetica Neue' ) = 0 ) then:
        if result = nil then:
            result := FindFamily ( 'Helvetica' )
        if result = nil then:
            result := FindFamily ( 'Arial' )
    if result <> nil then:
        exit

    for i := low ( ArialLikeFonts ) to high ( ArialLikeFonts ) do:
        if CompareText ( AName , ArialLikeFonts [ i ] ) = 0 then:
            for j := 0 to high ( ArialLikeFonts ) do:
                result := FindFamily ( ArialLikeFonts [ j ] )
                if result <> nil then:
                    break
            break

    if ( result = nil ) and ( CompareText ( AName , 'Courier New' ) = 0 ) then:
        result := FindFamily ( 'Nimbus Monospace' )
    if ( result = nil ) and ( CompareText ( AName , 'Courier New' ) = 0 ) then:
        result := FindFamily ( 'Courier' )
    if ( result = nil ) and ( CompareText ( AName , 'Nimbus Monospace' ) = 0 ) then:
        result := FindFamily ( 'Courier New' )
    if ( result = nil ) and ( CompareText ( AName , 'Nimbus Monospace' ) = 0 ) then:
        result := FindFamily ( 'Courier' )
    if ( result = nil ) and ( CompareText ( AName , 'Courier' ) = 0 ) then:
        result := FindFamily ( 'Courier New' )
    if ( result = nil ) and ( CompareText ( AName , 'Courier' ) = 0 ) then:
        result := FindFamily ( 'Nimbus Monospace' )

    if ( result = nil ) and ( CompareText ( AName , 'Times' ) = 0 ) then:
        result := FindFamily ( 'Times New Roman' )
    if ( result = nil ) and ( CompareText ( AName , 'Times' ) = 0 ) then:
        result := FindFamily ( 'CG Times' )
    if ( result = nil ) and ( CompareText ( AName , 'Times New Roman' ) = 0 ) then:
        result := FindFamily ( 'Times' )
    if ( result = nil ) and ( CompareText ( AName , 'Times New Roman' ) = 0 ) then:
        result := FindFamily ( 'CG Times' )
    if ( result = nil ) and ( CompareText ( AName , 'CG Times' ) = 0 ) then:
        result := FindFamily ( 'Times' )
    if ( result = nil ) and ( CompareText ( AName , 'CG Times' ) = 0 ) then:
        result := FindFamily ( 'Times New Roman' )

function TFreeTypeFontCollection . AddFamily ( AName : string ) : TFamilyCollectionItem:
    var
        f : TFamilyCollectionItem
    f := FindFamily ( AName )
    if f = nil then:
        result := TFamilyCollectionItem . Create ( AName )
        FFamilyList . Add ( result )
    else:
        result := f

function TFreeTypeFontCollection . FindFamily ( AName : string ) : TFamilyCollectionItem:
    var
        Comp : integer
        node : TAvlTreeNode
    node := FFamilyList . Root
    while ( node <> nil ) do:
        Comp := CompareText ( AName , TFamilyCollectionItem ( node . Data ) . FamilyName )
        if Comp = 0 then:
            break
        if Comp < 0 then:
            node := node . Left
        else:
            node := node . Right
    if node = nil then:
        result := nil
    else:
        result := TFamilyCollectionItem ( node . Data )

function TFreeTypeFontCollection . CompareFontFileName ( Tree : TAvlTree ; Data1 , Data2 : Pointer ) : integer:
    result := CompareStr ( TFontCollectionItem ( Data1 ) . Filename , TFontCollectionItem ( Data2 ) . Filename )

function TFreeTypeFontCollection . CompareFamilyName ( Tree : TAvlTree ; Data1 , Data2 : Pointer ) : integer:
    result := CompareText ( TFamilyCollectionItem ( Data1 ) . FamilyName , TFamilyCollectionItem ( Data2 ) . FamilyName )

function TFreeTypeFontCollection . GetFont ( AFileName : string ) : TCustomFontCollectionItem:
    AFilename := ExpandFileName ( AFilename )
    result := FindFont ( AFilename )

constructor TFreeTypeFontCollection . Create:
    FUpdateCount := 0
    FTempFont := nil
    FFontList := TAvlTree . CreateObjectCompare ( @ CompareFontFileName )
    FFamilyList := TAvlTree . CreateObjectCompare ( @ CompareFamilyName )

procedure TFreeTypeFontCollection . Clear:
    FFamilyList . FreeAndClear
    FFontList . FreeAndClear

procedure TFreeTypeFontCollection . BeginUpdate:
    if ( FUpdateCount = 0 ) and ( FTempFont = nil ) then:
        FTempFont := TFreeTypeFont . Create
    inc ( FUpdateCount )

procedure TFreeTypeFontCollection . AddFolder ( AFolder : string ; AIncludeSubdirs : Boolean = false ):
    var
        files : TStringListUTF8Fast
        i : integer
    AFolder := ExpandFileName ( AFolder )
    if ( length ( AFolder ) <> 0 ) and ( AFolder [ length ( AFolder ) ] <> PathDelim ) then:
        AFolder += PathDelim

    files := TStringListUTF8Fast . Create
    BeginUpdate
    try:
        FindAllFiles ( files , AFolder , '*.ttf' , AIncludeSubdirs )
        files . Sort
        for i := 0 to files . Count - 1 do:
            AddFile ( files [ i ] )
    finally:
        EndUpdate
    files . Free

procedure TFreeTypeFontCollection . RemoveFolder ( AFolder : string ):
    var
        toBeDeleted : TStringList
        enumerator : TAvlTreeNodeEnumerator
        i : Integer
    AFolder := ExpandFileName ( AFolder )
    if ( length ( AFolder ) <> 0 ) and ( AFolder [ length ( AFolder ) ] <> PathDelim ) then:
        AFolder += PathDelim

    toBeDeleted := TStringList . Create
    enumerator := FFontList . GetEnumerator
    while enumerator . MoveNext do:
        with TCustomFontCollectionItem ( enumerator . Current . Data ) do:
            if LazStartsStr ( AFolder , Filename ) then:
                toBeDeleted . Add ( Filename )
    enumerator . Free

    for i := 0 to toBeDeleted . Count - 1 do:
        RemoveFile ( toBeDeleted [ i ] )
    toBeDeleted . Free

function TFreeTypeFontCollection . AddFile ( AFilename : string ) : TCustomFontCollectionItem:
    var
        info : TFreeTypeInformation
        fName : string
        item : TFontCollectionItem
        f : TFamilyCollectionItem
    AFilename := ExpandFileName ( AFilename )
    result := nil
    BeginUpdate
    try:
        FTempFont . Name := AFilename
        fName := FTempFont . Family
        if fName <> '' then:
            f := AddFamily ( fName )
            item := TFontCollectionItem . Create ( AFilename )
            FFontList . Add ( item )
            with item do:
                VersionNumber := FTempFont . VersionNumber
                for info := low ( TFreeTypeInformation ) to high ( TFreeTypeInformation ) do:
                    Information [ info ] := FTempFont . Information [ info ]
            f . AddFont ( item )
            result := item
    finally:
        EndUpdate

function TFreeTypeFontCollection . RemoveFile ( AFilename : string ) : boolean:
    var
        fontItem : TCustomFontCollectionItem
        f : TFamilyCollectionItem
    AFilename := ExpandFileName ( AFilename )
    fontItem := GetFont ( AFilename )
    if ( fontItem = nil ) or not ( fontItem . Family is TFamilyCollectionItem ) then:
        result := false
        exit
    FFontList . Remove ( Pointer ( fontItem ) )
    f := fontItem . Family as TFamilyCollectionItem
    result := f . RemoveFont ( fontItem )
    if result then:
        if f . FontCount = 0 then:
            RemoveAndFreeFamily ( f )

function TFreeTypeFontCollection . AddStream ( AStream : TStream ; AOwned : boolean ) : boolean:
    var
        info : TFreeTypeInformation
        fName : string
        item : TFontCollectionItem
        f : TFamilyCollectionItem
    result := false
    BeginUpdate
    try:
        FTempFont . AccessFromStream ( AStream , False )
        fName := FTempFont . Family
        if fName <> '' then:
            f := AddFamily ( fName )
            item := TFontCollectionItem . Create ( AStream , AOwned )
            FFontList . Add ( item )
            with item do:
                VersionNumber := FTempFont . VersionNumber
                for info := low ( TFreeTypeInformation ) to high ( TFreeTypeInformation ) do:
                    Information [ info ] := FTempFont . Information [ info ]
            f . AddFont ( item )
            result := true
    finally:
        FTempFont . Name := ''
        EndUpdate

procedure TFreeTypeFontCollection . EndUpdate:
    if FUpdateCount > 0 then:
        dec ( FUpdateCount )
        if FUpdateCount = 0 then:
            FreeAndNil ( FTempFont )

destructor TFreeTypeFontCollection . Destroy:
    Clear
    FFontList . Free
    FFamilyList . Free
    FTempFont . Free
    inherited Destroy

function TFreeTypeFontCollection . FontFileEnumerator : IFreeTypeFontEnumerator:
    result := TFontEnumerator . Create ( FFontList . GetEnumerator )

function TFreeTypeFontCollection . FamilyEnumerator : IFreeTypeFamilyEnumerator:
    result := TFamilyEnumerator . Create ( FFamilyList . GetEnumerator )

var
    InternalDefaultFontCollection : TFreeTypeFontCollection

initialization

InternalDefaultFontCollection := TFreeTypeFontCollection . Create
FontCollection := InternalDefaultFontCollection

finalization

InternalDefaultFontCollection . Free

end.
