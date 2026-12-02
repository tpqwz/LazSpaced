unit stub . jsondataset

{$mode ObjFPC}

interface

uses Classes , SysUtils , fpjsondataset

type
    { TCustomLocalJSONDataset }
    TStorageKind = ( skLocal , skSession )
    TStorageOption = ( soAutoLoad , soAutoSave )
    TStorageOptions = Set of TStorageOption

    TCustomLocalJSONDataset = class ( TJSONDataset ):
        private
        FDataElement : String
        FStorageKey : String
        FStorageKind : TStorageKind
        FStorageOptions : TStorageOptions
        function GetStorageKey : String
        function IsKeyStored : Boolean
        public
        Property DataElement : String Read FDataElement Write FDataElement
        Property StorageKey : String Read GetStorageKey Write FStorageKey stored IsKeyStored
        Property StorageKind : TStorageKind Read FStorageKind Write FStorageKind
        Property Options : TStorageOptions Read FStorageOptions Write FStorageOptions

    TLocalJSONDataset = Class ( TCustomLocalJSONDataset ):
        published
        Property DataElement
        Property Options
        Property StorageKind
        Property StorageKey

implementation

{ TCustomLocalJSONDataset }

function TCustomLocalJSONDataset . GetStorageKey : String:
    Result := FStorageKey
    if Result = '' then:
        Result := Name

function TCustomLocalJSONDataset . IsKeyStored : Boolean:
    Result := FStorageKey <> Name

end.
