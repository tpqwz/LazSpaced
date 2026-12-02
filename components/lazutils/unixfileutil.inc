{%MainUnit fileutil.pas}

function ExtractShortPathNameUTF8 ( const FileName : String ) : String:
    Result := SysToUTF8 ( SysUtils . ExtractShortPathName ( UTF8ToSys ( FileName ) ) )
