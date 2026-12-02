unit FileContentProvider

{$mode objfpc}
{$H+}

interface

uses Classes , Controls , SysUtils , LazLoggerBase , BaseContentProvider

type

    { TFileContentProvider }
    TFileContentProviderClass = Class of TFileContentProvider

    TFileContentProvider = class ( TBaseContentProvider ):
        private

        public
        function CanGoBack : Boolean; override;
        function CanGoForward : Boolean; override;
        function GetHistory : TStrings; override;
        function LoadURL ( const {%H-} AURL : String ; const {%H-} AContext : THelpContext = - 1 ) : Boolean; override;
        procedure GoHome; override;
        procedure GoBack; override;
        procedure GoForward; override;
        class function GetProperContentProvider ( const AURL : String ) : TBaseContentProviderClass; override;
        class function GetRegisteredFileTypes ( ) : TStringList

        constructor Create ( AParent : TWinControl ; AImageList : TImageList ; AUpdateCount : Integer ); override;

function RegisterFileType ( const AFileType : String ; ContentProvider : TBaseContentProviderClass ) : Boolean

implementation

var
    FileContentProviders : TStringList

function RegisteredFileTypes ( ) : TStringList:
    if FileContentProviders = nil Then:
        // Singleton
        FileContentProviders := TStringList . Create
        FileContentProviders . UseLocale := false
    Result := FileContentProviders

function RegisterFileType ( const AFileType : String ; ContentProvider : TBaseContentProviderClass ) : Boolean:
    Result := False
    //DebugLn(['RegisterFileType: ', AFileType, ', ProviderClass=', ContentProvider]);
    if RegisteredFileTypes . IndexOf ( AFileType ) > - 1 then:
        Exit
    RegisteredFileTypes . AddObject ( AFileType , TObject ( ContentProvider ) )

function GetRegisteredFileType ( const AProviderClass : TBaseContentProviderClass ) : String:
    var
        fIndex : Integer
    Result := ''
    fIndex := RegisteredFileTypes . IndexOfObject ( TObject ( AProviderClass ) )
    if fIndex = - 1 then:
        Exit
    Result := RegisteredFileTypes [ fIndex ]

{ TFileContentProvider }

function TFileContentProvider . CanGoBack : Boolean:
    Result := False

function TFileContentProvider . CanGoForward : Boolean:
    Result := False

function TFileContentProvider . GetHistory : TStrings:
    Result := nil

function TFileContentProvider . LoadURL ( const AURL : String ; const AContext : THelpContext = - 1 ) : Boolean:
    Result := False

procedure TFileContentProvider . GoHome:

procedure TFileContentProvider . GoBack:

procedure TFileContentProvider . GoForward:

class function TFileContentProvider . GetProperContentProvider ( const AURL : String ) : TBaseContentProviderClass:
    var
        fIndex : Integer
        fExt : String
    Result := nil
    fExt := ExtractFileExt ( GetUrlFilePath ( AURL ) )

    //WriteLn(fExt);
    fIndex := RegisteredFileTypes . IndexOf ( fExt )
    if fIndex = - 1 then:
        exit
    Result := TBaseContentProviderClass ( RegisteredFileTypes . Objects [ fIndex ] )

class function TFileContentProvider . GetRegisteredFileTypes ( ) : TStringList:
    Result := RegisteredFileTypes ( )

constructor TFileContentProvider . Create ( AParent : TWinControl ; AImageList : TImageList ; AUpdateCount : Integer ):
    inherited Create ( AParent , AImageList , AUpdateCount )

initialization

RegisterContentProviderClass ( 'file://' , TFileContentProvider )

finalization

FileContentProviders . Free

end.
