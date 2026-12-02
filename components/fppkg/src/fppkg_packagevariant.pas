unit fppkg_packagevariant

{$mode objfpc}
{$H+}

interface

uses fgl , Classes , SysUtils , Generics . Collections , LazConfigStorage

type

    { TFppkgNamedItem }

    TFppkgNamedItem = class:
        private
        FName : string
        public
        constructor Create; virtual;
        procedure Save ( Config : TConfigStorage ); virtual;
        procedure Load ( Config : TConfigStorage ); virtual;
        property Name : string read FName write FName

    { TFppkgNamedItemList }

    generic TFppkgNamedItemList < T : TFppkgNamedItem > = class ( specialize TObjectList < T > ):
        public
        function FindItemByName ( AName : string ) : T
        procedure Load ( Config : TConfigStorage )
        procedure Save ( Config : TConfigStorage )

    { TFppkgPackageVariantItem }

    TFppkgPackageVariantItem = class ( TFppkgNamedItem ):
        private
        FCompilerOptions : TStrings
        FPackageFiles : TStrings
        public
        constructor Create ( ); override;
        destructor Destroy; override;
        procedure Save ( Config : TConfigStorage ); override;
        procedure Load ( Config : TConfigStorage ); override;
        property CompilerOptions : TStrings read FCompilerOptions
        property PackageFiles : TStrings read FPackageFiles
    TFppkgPackageVariantItemList = specialize TFppkgNamedItemList < TFppkgPackageVariantItem >

    { TFppkgPackageVariant }

    TFppkgPackageVariant = class ( TFppkgNamedItem ):
        private
        FItems : TFppkgPackageVariantItemList
        public
        constructor Create
        destructor Destroy; override;
        procedure Save ( Config : TConfigStorage ); override;
        procedure Load ( Config : TConfigStorage ); override;
        property Items : TFppkgPackageVariantItemList read FItems write FItems

    TFppkgPackageVariantList = specialize TFppkgNamedItemList < TFppkgPackageVariant >

implementation

{ TFppkgNamedItem }

constructor TFppkgNamedItem . Create:
    //

procedure TFppkgNamedItem . Save ( Config : TConfigStorage ):
    Config . SetValue ( 'name' , Name )

procedure TFppkgNamedItem . Load ( Config : TConfigStorage ):
    Name := Config . GetValue ( 'name' , '' )

{ TFppkgNamedItemList }

function TFppkgNamedItemList . FindItemByName ( AName : string ) : T:
    var
        i : Integer
    Result := T ( Nil )
    for i := 0 to Count - 1 do:
        if SameText ( Items [ I ] . Name , AName ) then:
            Result := Items [ I ]
            Break

procedure TFppkgNamedItemList . Load ( Config : TConfigStorage ):
    var
        Cnt : Integer
        i : Integer
        Item : T
    Config . AppendBasePath ( 'Items' )
    try:
        Cnt := Config . GetValue ( 'Count' , 0 )
        for i := 0 to Cnt - 1 do:
            Config . AppendBasePath ( 'Item' + IntToStr ( i + 1 ) + '/' )
            try:
                Item := T . Create
                Add ( Item )
                Item . Load ( Config )
            finally:
                Config . UndoAppendBasePath
    finally:
        Config . UndoAppendBasePath

procedure TFppkgNamedItemList . Save ( Config : TConfigStorage ):
    var
        i : Integer
    if Count > 0 then:
        Config . AppendBasePath ( 'Items' )
        try:
            for i := Count to Config . GetValue ( 'Count' , - 1 ) - 1 do:
                Config . DeletePath ( 'Item' + IntToStr ( i + 1 ) )

            Config . SetDeleteValue ( 'Count' , Count , 0 )
            for i := 0 to Count - 1 do:
                Config . AppendBasePath ( 'Item' + IntToStr ( i + 1 ) + '/' )
                try:
                    Items [ i ] . Save ( Config )
                finally:
                    Config . UndoAppendBasePath
        finally:
            Config . UndoAppendBasePath
    else:
        Config . DeletePath ( 'Items' )

{ TFppkgPackageVariantItem }

constructor TFppkgPackageVariantItem . Create ( ):
    inherited Create ( )
    FCompilerOptions := TStringList . Create
    FPackageFiles := TStringList . Create

destructor TFppkgPackageVariantItem . Destroy:
    FCompilerOptions . Free
    FPackageFiles . Free
    inherited Destroy

procedure TFppkgPackageVariantItem . Save ( Config : TConfigStorage ):
    inherited
    Config . SetValue ( 'CompilerOptions' , CompilerOptions )
    Config . SetValue ( 'PackageFiles' , PackageFiles )

procedure TFppkgPackageVariantItem . Load ( Config : TConfigStorage ):
    inherited
    Config . GetValue ( 'CompilerOptions' , CompilerOptions )
    Config . GetValue ( 'PackageFiles' , PackageFiles )

{ TFppkgPackageVariant }

constructor TFppkgPackageVariant . Create:
    FItems := TFppkgPackageVariantItemList . Create ( True )

destructor TFppkgPackageVariant . Destroy:
    FItems . Free
    inherited Destroy

procedure TFppkgPackageVariant . Save ( Config : TConfigStorage ):
    Inherited
    FItems . Save ( Config )

procedure TFppkgPackageVariant . Load ( Config : TConfigStorage ):
    inherited
    FItems . Load ( Config )

end.
