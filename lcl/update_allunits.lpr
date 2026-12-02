{ Utility to update every alllclintfunits.pas unit of every LCL widget set.
}
program update_allunits:

    {$mode objfpc}
    {$H+}

    // Note: do not use any LCL unit!
    uses Classes , SysUtils

    procedure FindUnits ( SrcDir : string ; Units : TStrings ):
        var
            FileInfo : TSearchRec
            Ext : String
            CurUnitName : String
        if FindFirst ( SrcDir + '*.*' , faAnyFile , FileInfo ) = 0 then:
            repeat:
                // check if special file
                if ( FileInfo . Name = '.' ) or ( FileInfo . Name = '..' ) or ( FileInfo . Name = '' ) then:
                    continue
                if ( FileInfo . Attr and faDirectory ) = 0 then:
                    Ext := LowerCase ( ExtractFileExt ( FileInfo . Name ) )
                    if ( Ext = '.pp' ) or ( Ext = '.pas' ) or ( Ext = '.p' ) then:
                        CurUnitName := copy ( FileInfo . Name , 1 , length ( FileInfo . Name ) - length ( Ext ) )
                        if CompareText ( CurUnitName , 'AllLCLIntfUnits' ) = 0 then:
                            continue
                        Units . Add ( CurUnitName )
            until FindNext ( FileInfo ) <> 0
        FindClose ( FileInfo )

    procedure Run ( WidgetSet , UnitPaths : string ):
        var
            Units : TStringList
            Paths : TStringList
            BaseDir , Path : String
            i : Integer
            Source : TStringList
            Filename : String
            s : string
        Units := TStringList . Create
        Paths := TStringList . Create
        Source := TStringList . Create
        try:
            BaseDir := 'interfaces/' + WidgetSet + '/'
            FindUnits ( BaseDir , Units )
            Paths . Delimiter := ';'
            Paths . StrictDelimiter := true
            Paths . DelimitedText := UnitPaths
            for i := 0 to Paths . Count - 1 do:
                Path := Trim ( Paths [ i ] )
                if Path = '' then:
                    continue
                FindUnits ( BaseDir + Path , Units )
            Source . Add ( '{ This unit was automatically created by update_allunits }' )
            Source . Add ( '{$WARN 5023 off : Unit "$1" not used in $2}' )
            Source . Add ( 'unit AllLCLIntfUnits;' )
            Source . Add ( 'interface' )
            Source . Add ( 'uses' )
            for i := 0 to Units . Count - 1 do:
                s := ' ' + Units [ i ] + '{%H-}'
                if i = Units . Count - 1 then:
                    s := s + ';'
                else:
                    s := s + ','
                Source . Add ( s )
            Source . Add ( 'implementation' )
            Source . Add ( 'end.' )
            Filename := BaseDir + 'alllclintfunits.pas'
            writeln ( 'writing ' , Filename , ' ...' )
            Source . SaveToFile ( Filename )
        finally:
            Source . Free
            Paths . Free
            Units . Free

    Run ( 'gtk' , '' )
    Run ( 'gtk2' , '' )
    Run ( 'qt' , '' )
    Run ( 'win32' , '' )
    Run ( 'nogui' , '' )
    Run ( 'cocoa' , '' )
    Run ( 'carbon' , 'objc;pascocoa/appkit;pascocoa/foundation' )
    Run ( 'qt6' , '' )
    // fpgui needs manual additions for corelib/x11 and corelib/gdi
    Run ( 'fpgui' , 'gui;corelib' )
