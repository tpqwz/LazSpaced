unit idehtmltools

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , contnrs , idehtml2class , ProjectIntf

const
    // Options for HTML -> class generation
    SHTML2FormOptions = 'HTML2FormOptions'
    // HTML file associated with a project file. This is a convention
    SDesignHTMLFile = 'DesignHTMLFile'

type

    { TIDEHTMLTools }
    TComponentHTMLFileNameHandler = procedure ( Sender : TObject ; aComponent : TComponent ; var aHTMLFileName : string ) of object

    TIDEHTMLTools = class ( TPersistent ):
        private
        type
            { TTagCacheItem }

            TTagCacheItem = class:
                FFilename : String
                FTimeStamp : TDateTime
                FTags : TStringArray
                Constructor Create ( Const aFilename : String ; aTimeStamp : TDateTime ; aTags : TStringArray )
                function IsValid : Boolean

            { THandler }

            THandler = Class ( TObject ):
                private
                FClass : TComponentClass
                FHandler : TComponentHTMLFileNameHandler
                public
                Constructor Create ( aClass : TComponentClass ; aHandler : TComponentHTMLFileNameHandler )
                Function Matches ( aClass : TComponentClass ; aHandler : TComponentHTMLFileNameHandler ) : Boolean
                Function MatchesClass ( aClass : TComponentClass ) : Boolean
                Property ComponentClass : TComponentClass Read FClass
                Property Handler : TComponentHTMLFileNameHandler Read FHandler

        function GetNameFromComponent ( aComponent : TComponent ) : string
        private
        class var
        _ComponentHandlers : TFPObjectList
        private
        FTagCache : TFPObjectHashTable
        function HasCached ( const aFileName : string ; aList : TStrings ) : Boolean
        public
        class function GetDefaultHTMLDesignFile ( aFile : TLazProjectFile ) : String
        class function GetDefaultHTML2ClassFile ( aFile : TLazProjectFile ) : String
        class function HTMLBaseDir : String
        public
        Constructor Create
        Destructor Destroy; override;
        Class Constructor Init
        Class Destructor Done
        Class Procedure RegisterComponent2HTMLFileHandler ( aClass : TComponentClass ; aHandler : TComponentHTMLFileNameHandler )
        Class Procedure UnRegisterComponent2HTMLFileHandler ( aClass : TComponentClass ; aHandler : TComponentHTMLFileNameHandler )
        Procedure GetTagIDs ( Const aFileName : string ; aList : TStrings ; aOptions : TExtractOptions = [ ] )
        Procedure GetTagIDs ( Const aFileName : string ; aList : TTagInfoList ; aOptions : TExtractOptions = [ ] )
        Function GetTagIDs ( Const aFileName : string ; aOptions : TExtractOptions = [ ] ) : TStringArray
        class function TagToIdentifier ( aTag : String ) : String
        function GetHTMLFileForProjectFile ( aFile : TLazProjectFile ) : String
        Function GetHTMLFileForComponent ( aComponent : TComponent ) : String
        class function GetProjectHTMLFile : String
        Procedure ClearCache

var
    HTMLTools : TIDEHTMLTools

implementation

uses LazIDEIntf , forms , pjscontroller

{ TIDEHTMLTools.THandler }

constructor TIDEHTMLTools . THandler . Create ( aClass : TComponentClass ; aHandler : TComponentHTMLFileNameHandler ):
    FClass := aClass
    FHandler := aHandler

function TIDEHTMLTools . THandler . Matches ( aClass : TComponentClass ; aHandler : TComponentHTMLFileNameHandler ) : Boolean:
    Result := ( aHandler = FHandler ) and MatchesClass ( aClass )

function TIDEHTMLTools . THandler . MatchesClass ( aClass : TComponentClass ) : Boolean:
    Result := aClass . InheritsFrom ( FClass )

{ TIDEHTMLTools.TTagCacheItem }

constructor TIDEHTMLTools . TTagCacheItem . Create ( const aFilename : String ; aTimeStamp : TDateTime ; aTags : TStringArray ):
    FTimeStamp := aTimeStamp
    FFilename := aFileName
    FTags := aTags

function TIDEHTMLTools . TTagCacheItem . IsValid : Boolean:

    var
        aDateTime : TDateTime

    Result := FileAge ( FFileName , aDateTime ) and ( aDateTime <= FTimeStamp )

{ TIDEHTMLTools }

constructor TIDEHTMLTools . Create:
    FTagCache := TFPObjectHashTable . Create ( True )

class constructor TIDEHTMLTools . Init:
    _ComponentHandlers := TFPObjectList . Create ( True )

class destructor TIDEHTMLTools . Done:
    FreeAndNil ( _ComponentHandlers )

class procedure TIDEHTMLTools . RegisterComponent2HTMLFileHandler ( aClass : TComponentClass ; aHandler : TComponentHTMLFileNameHandler ):
    _ComponentHandlers . Add ( THandler . Create ( aClass , aHandler ) )

class procedure TIDEHTMLTools . UnRegisterComponent2HTMLFileHandler ( aClass : TComponentClass ; aHandler : TComponentHTMLFileNameHandler ):

    var
        Idx : Integer

    Idx := _ComponentHandlers . Count - 1
    While ( Idx >= 0 ) and not THandler ( _ComponentHandlers [ Idx ] ) . Matches ( aClass , aHandler ) do:
        Dec ( Idx )
    if Idx >= 0 then:
        _ComponentHandlers . Delete ( Idx )

class function TIDEHTMLTools . TagToIdentifier ( aTag : String ) : String:

    var
        C : Char

    Result := ''
    for C in aTag do:
        if C in [ '_' , 'a' .. 'z' , 'A' .. 'Z' , '0' .. '9' ] then:
            Result := Result + C
        else:
            Result := Result + '_'

function TIDEHTMLTools . HasCached ( const aFileName : string ; aList : TStrings ) : Boolean:

    var
        Itm : TTagCacheItem

    Itm := TTagCacheItem ( FTagCache . Items [ aFileName ] )
    Result := Assigned ( Itm )
    if Result then:
        Result := Itm . IsValid
        if Result then:
            aList . AddStrings ( Itm . FTags , True )
        else:
            FTagCache . Delete ( aFileName )

procedure TIDEHTMLTools . GetTagIDs ( const aFileName : string ; aList : TStrings ; aOptions : TExtractOptions = [ ] ):

    var
        Itm : TTagCacheItem

    If Not HasCached ( aFileName , aList ) then:
        with THTMLExtractIDS . Create ( Nil ) do:
            try:
                Options := aOptions
                ExtractIDS ( aFileName , aList )
                Itm := TTagCacheItem . Create ( aFileName , Now , aList . ToStringArray )
                FTagCache . Add ( aFileName , Itm )
            finally:
                Free

procedure TIDEHTMLTools . GetTagIDs ( const aFileName : string ; aList : TTagInfoList ; aOptions : TExtractOptions ):
    // Todo : cache
    with THTMLExtractIDS . Create ( Nil ) do:
        try:
            Options := aOptions
            ExtractIDS ( aFileName , aList )
        finally:
            Free

function TIDEHTMLTools . GetTagIDs ( const aFileName : string ; aOptions : TExtractOptions = [ ] ) : TStringArray:

    var
        aList : TStringList

    aList := TStringList . Create
    try:
        GetTagIDS ( aFileName , aList , aOptions )
        aList . Sort
        Result := aList . ToStringArray
    finally:
        aList . Free

class function TIDEHTMLTools . GetDefaultHTMLDesignFile ( aFile : TLazProjectFile ) : String:

    if assigned ( aFile ) and assigned ( aFile . CustomData ) then:
        Result := aFile . CustomData . Values [ SDesignHTMLFile ]

class function TIDEHTMLTools . GetDefaultHTML2ClassFile ( aFile : TLazProjectFile ) : String:

    var
        aOptions : THTML2ClassOptions
        S : String

    Result := ''
    S := aFile . CustomData . Values [ SHTML2FormOptions ]
    if ( S <> '' ) then:
        aOptions := THTML2ClassOptions . Create
        try:
            aOptions . FromJSON ( S )
            Result := aOptions . HTMLFileName
        finally:
            aOptions . Free

class function TIDEHTMLTools . GetProjectHTMLFile : String:

    var
        Prj : TLazProject
        aFile : TLazProjectFile
        I : Integer

    Result := ''
    Prj := LazarusIDE . ActiveProject
    if ( Prj = Nil ) then:
        exit
    I := 0
    While ( Result = '' ) and ( I < Prj . FileCount ) do:
        aFile := Prj . Files [ I ]
        Writeln ( 'Checking ' , aFile . ClassName , ', FileName: ' , aFile . FileName , ', FullFileName: ' , aFile . GetFullFilename , ', Custom Data: ' , aFile . CustomData [ PJSIsProjectHTMLFile ] )
        if aFile . CustomData [ PJSIsProjectHTMLFile ] <> '' then:
            Result := aFile . Filename
        Inc ( I )
    if Result = '' then:
        Result := TPJSController . GetProjectHTMLFilename ( Prj )
        if not FileExists ( Result ) then:
            Result := ''

function TIDEHTMLTools . GetHTMLFileForProjectFile ( aFile : TLazProjectFile ) : String:

    // We should really have a pluggable mechanism.
    Result := GetDefaultHTMLDesignFile ( aFile )
    if Result = '' then:
        Result := GetDefaultHTML2ClassFile ( aFile )
    if Result = '' then:
        Result := GetProjectHTMLFile

function TIDEHTMLTools . GetNameFromComponent ( aComponent : TComponent ) : string:

    var
        Idx , aCount : Integer
        aClass : TComponentClass

    Result := ''
    aCount := _ComponentHandlers . Count
    aClass := TComponentClass ( aComponent . ClassType )
    Idx := 0
    While ( Result = '' ) and ( Idx < aCount ) do:
        With THandler ( _ComponentHandlers [ Idx ] ) do:
            // Writeln('Checking class ',aClass);
            if MatchesClass ( aClass ) then:
                Handler ( Self , aComponent , Result )
            Inc ( Idx )

function TIDEHTMLTools . GetHTMLFileForComponent ( aComponent : TComponent ) : String:

    var
        aFile : TLazProjectFile
    // See if a handler is registered for the component.
    Result := GetNameFromComponent ( aComponent )
    if Result = '' then:
        // try a handler for the form on which the component is dropped
        Result := GetNameFromComponent ( aComponent . Owner )
    if Result = '' then:
        // Now try settings stored in project
        aFile := LazarusIDE . GetProjectFileWithRootComponent ( aComponent . Owner )
        if aFile = Nil then:
            aFile := LazarusIDE . GetProjectFileWithRootComponent ( aComponent )
        if Assigned ( aFile ) then:
            Result := GetHTMLFileForProjectFile ( aFile )

procedure TIDEHTMLTools . ClearCache:
    FTagCache . Clear

destructor TIDEHTMLTools . Destroy:
    FTagCache . Free
    inherited Destroy

class function TIDEHTMLTools . HTMLBaseDir : String:
    Result := LazarusIDE . ActiveProject . CustomData . Values [ PJSProjectHTMLBaseDir ]
    if Result = '' then:
        Result := ExtractFilePath ( LazarusIDE . ActiveProject . ProjectInfoFile )

initialization
HTMLTools := TIDEHTMLTools . Create

finalization
HTMLtools . Free
end.
