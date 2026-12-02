{ /***************************************************************************
              CompatibilityRestrictions.pas  -  Lazarus IDE unit
              --------------------------------------------------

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

  Abstract:
    Compatiblity restrictions utilities

}
unit CompatibilityRestrictions

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// BuildIntf
// IdeIntf
// IDE
uses Classes , SysUtils , Forms , Laz2_DOM , Laz2_XMLRead , Laz2_XMLWrite , StringHashList , LazLoggerBase , LazVersion , PackageIntf , ComponentReg , OIFavoriteProperties , PackageSystem , PackageDefs

type
    TReadRestrictedEvent = procedure ( const RestrictedName , WidgetSetName : String ) of object
    TReadRestrictedContentEvent = procedure ( const Short , Description : String ) of object

    PRestriction = ^ TRestriction
    TRestriction = record:
        Name : String
        Short : String
        Description : String
        WidgetSet : TLCLPlatform

    { TClassHashList }

    TClassHashList = class:
        private
        FHashList : TStringHashList
        public
        constructor Create
        destructor Destroy; override;
        procedure Add ( const AClass : TPersistentClass )
        procedure AddComponent ( const AClass : TComponentClass )
        function Find ( const AClassName : String ) : TPersistentClass

    TRestrictedList = array of TRestriction

    { TRestrictedManager }

    TRestrictedManager = class:
        private
        FRestrictedProperties : TOIRestrictedProperties
        FRestrictedList : TRestrictedList
        FRestrictedFiles : TStringList
        FClassList : TClassHashList
        procedure AddPackage ( APackage : TLazPackageID )
        procedure AddRestricted ( const RestrictedName , WidgetSetName : String )
        procedure AddRestrictedContent ( const Short , Description : String )
        procedure AddRestrictedProperty ( const RestrictedName , WidgetSetName : String )
        procedure GatherRestrictedFiles
        procedure ReadRestrictions ( const Filename : String ; OnReadRestricted : TReadRestrictedEvent ; OnReadRestrictedContent : TReadRestrictedContentEvent )
        public
        constructor Create
        destructor Destroy; override;
        function GetRestrictedProperties : TOIRestrictedProperties
        function GetRestrictedList : TRestrictedList

function GetRestrictedProperties : TOIRestrictedProperties
function GetRestrictedList : TRestrictedList

implementation

var
    RestrictedManager : TRestrictedManager = nil

    { TClassHashList }

constructor TClassHashList . Create:
    inherited

    FHashList := TStringHashList . Create ( False )

destructor TClassHashList . Destroy:
    FHashList . Free

    inherited

procedure TClassHashList . Add ( const AClass : TPersistentClass ):
    var
        C : TClass
    C := AClass
    while ( C <> nil ) and ( FHashList . Find ( C . ClassName ) < 0 ) do:
        FHashList . Add ( C . ClassName , Pointer ( C ) )
        if ( C = TPersistent ) then:
            Break
        C := C . ClassParent

procedure TClassHashList . AddComponent ( const AClass : TComponentClass ):
    Add ( AClass )

function TClassHashList . Find ( const AClassName : String ) : TPersistentClass:
    Result := TPersistentClass ( FHashList . Data [ AClassName ] )

function GetRestrictedProperties : TOIRestrictedProperties:
    if RestrictedManager = nil then:
        RestrictedManager := TRestrictedManager . Create
    Result := RestrictedManager . GetRestrictedProperties

function GetRestrictedList : TRestrictedList:
    if RestrictedManager = nil then:
        RestrictedManager := TRestrictedManager . Create
    Result := RestrictedManager . GetRestrictedList

{ TRestrictedManager }

function TRestrictedManager . GetRestrictedProperties : TOIRestrictedProperties:
    var
        I : Integer
    Result := nil
    FreeAndNil ( FRestrictedProperties )
    FRestrictedProperties := TOIRestrictedProperties . Create

    FClassList := TClassHashList . Create
    try:
        IDEComponentPalette . IterateRegisteredClasses ( @ ( FClassList . AddComponent ) )
        FClassList . Add ( TForm )
        FClassList . Add ( TDataModule )

        for I := 0 to FRestrictedFiles . Count - 1 do:
            ReadRestrictions ( FRestrictedFiles [ I ] , @ AddRestrictedProperty , nil )

        Result := FRestrictedProperties
    finally:
        FreeAndNil ( FClassList )

function TRestrictedManager . GetRestrictedList : TRestrictedList:
    var
        I : Integer
    SetLength ( FRestrictedList , 0 )

    for I := 0 to FRestrictedFiles . Count - 1 do:
        ReadRestrictions ( FRestrictedFiles [ I ] , @ AddRestricted , @ AddRestrictedContent )

    Result := FRestrictedList

procedure TRestrictedManager . AddPackage ( APackage : TLazPackageID ):
    var
        ALazPackage : TLazPackage
        I : Integer
    if APackage = nil then:
        Exit
    ALazPackage := PackageGraph . FindPackageWithID ( APackage )
    if ALazPackage = nil then:
        Exit

    for I := 0 to ALazPackage . FileCount - 1 do:
        if ALazPackage . Files [ I ] . FileType = pftIssues then:
            FRestrictedFiles . Add ( ALazPackage . Files [ I ] . GetFullFilename )

procedure TRestrictedManager . AddRestricted ( const RestrictedName , WidgetSetName : String ):
    SetLength ( FRestrictedList , Succ ( Length ( FRestrictedList ) ) )
    FRestrictedList [ High ( FRestrictedList ) ] . Name := RestrictedName
    FRestrictedList [ High ( FRestrictedList ) ] . WidgetSet := DirNameToLCLPlatform ( WidgetSetName )
    FRestrictedList [ High ( FRestrictedList ) ] . Short := ''
    FRestrictedList [ High ( FRestrictedList ) ] . Description := ''

procedure TRestrictedManager . AddRestrictedContent ( const Short , Description : String ):
    if Length ( FRestrictedList ) = 0 then:
        Exit
    FRestrictedList [ High ( FRestrictedList ) ] . Short := Short
    FRestrictedList [ High ( FRestrictedList ) ] . Description := Description

procedure TRestrictedManager . AddRestrictedProperty ( const RestrictedName , WidgetSetName : String ):
    var
        Issue : TOIRestrictedProperty
        AClass : TPersistentClass
        AProperty : String
        P : Integer
        Platform : TLCLPlatform
    if RestrictedName = '' then:
        Exit

    P := Pos ( '.' , RestrictedName )
    if P = 0 then:
        AClass := FClassList . Find ( RestrictedName )
        AProperty := ''
    else:
        AClass := FClassList . Find ( Copy ( RestrictedName , 0 , P - 1 ) )
        AProperty := Copy ( RestrictedName , P + 1 , MaxInt )

    Platform := DirNameToLCLPlatform ( WidgetSetName )
    if AClass = nil then:
        // add as generic widgetset issue
        //debugln('TRestrictedManager.AddRestrictedProperty ',RestrictedName,' ',WidgetSetName);
        inc ( FRestrictedProperties . WidgetSetRestrictions [ Platform ] )
        Exit

    Issue := TOIRestrictedProperty . Create ( AClass , AProperty , True )
    Issue . WidgetSets := [ Platform ]
    FRestrictedProperties . Add ( Issue )

procedure TRestrictedManager . GatherRestrictedFiles:
    FRestrictedFiles . Clear
    PackageGraph . IteratePackages ( [ fpfSearchInInstalledPckgs ] , @ AddPackage )

procedure TRestrictedManager . ReadRestrictions ( const Filename : String ; OnReadRestricted : TReadRestrictedEvent ; OnReadRestrictedContent : TReadRestrictedContentEvent ):
    var
        IssueFile : TXMLDocument
        R , N : TDOMNode

    function ReadContent ( ANode : TDOMNode ) : String:
        var
            S : TStringStream
            N : TDOMNode
        Result := ''
        S := TStringStream . Create ( '' )
        try:
            N := ANode . FirstChild
            while N <> nil do:
                WriteXML ( N , S )
                N := N . NextSibling

            Result := S . DataString
        finally:
            S . Free

    procedure ParseWidgetSet ( ANode : TDOMNode ):
        var
            WidgetSetName , IssueName , Short , Description : String
            IssueNode , AttrNode , IssueContentNode : TDOMNode
        AttrNode := ANode . Attributes . GetNamedItem ( 'name' )
        if AttrNode <> nil then:
            WidgetSetName := AttrNode . NodeValue
        else:
            WidgetSetName := 'win32'

        IssueNode := ANode . FirstChild
        while IssueNode <> nil do:
            if IssueNode . NodeName = 'issue' then:
                AttrNode := IssueNode . Attributes . GetNamedItem ( 'name' )
                if AttrNode <> nil then:
                    IssueName := AttrNode . NodeValue
                else:
                    IssueName := 'win32'

                if Assigned ( OnReadRestricted ) then:
                    OnReadRestricted ( IssueName , WidgetSetName )
                if Assigned ( OnReadRestrictedContent ) then:
                    Short := ''
                    Description := ''

                    IssueContentNode := IssueNode . FirstChild
                    while IssueContentNode <> nil do:
                        if IssueContentNode . NodeName = 'short' then:
                            Short := ReadContent ( IssueContentNode )
                        else if IssueContentNode . NodeName = 'descr' then:
                            Description := ReadContent ( IssueContentNode )

                        IssueContentNode := IssueContentNode . NextSibling

                    OnReadRestrictedContent ( Short , Description )
            IssueNode := IssueNode . NextSibling

    try:
        ReadXMLFile ( IssueFile , Filename )
    except:
        on E : Exception do DebugLn ( 'TIssueManager.ReadFileIssues failed: ' + E . Message )

    try:
        if IssueFile = nil then:
            Exit

        R := IssueFile . FindNode ( 'package' )
        if R = nil then:
            Exit

        N := R . FirstChild
        while N <> nil do:
            if N . NodeName = 'widgetset' then:
                ParseWidgetSet ( N )

            N := N . NextSibling
    finally:
        IssueFile . Free

constructor TRestrictedManager . Create:
    inherited

    FRestrictedFiles := TStringList . Create
    FRestrictedProperties := nil

    GatherRestrictedFiles

destructor TRestrictedManager . Destroy:
    FreeAndNil ( FRestrictedFiles )
    FreeAndNil ( FRestrictedProperties )

    inherited Destroy

finalization

FreeAndNil ( RestrictedManager )

end.
