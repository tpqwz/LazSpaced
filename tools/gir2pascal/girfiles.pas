{
girfiles.pas
Copyright (C) 2011  Andrew Haines andrewd207@aol.com

This program is free software; you can redistribute it and/or
modify it under the terms of the GNU General Public License
as published by the Free Software Foundation; either version 2
of the License, or (at your option) any later version.

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with this program; if not, write to the Free Software
Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA  02110-1301, USA.
}
unit girFiles

{$mode objfpc}
{$H+}
{$INTERFACES CORBA}

interface

uses Classes , SysUtils , DOM , girNameSpaces , girParser , CommandLineOptions

type

    { TgirFile }

    TgirFile = class ( IgirParser ):
        private
        FNameSpaces : TgirNamespaces
        FOnNeedGirFile : TgirNeedGirFileEvent
        FOwner : TObject
        FCmdOptions : TCommandLineOptions
        procedure ParseNode ( ANode : TDomNode )
        procedure SetOnNeedGirFile ( AValue : TgirNeedGirFileEvent )
        procedure SetOwner ( const AValue : TObject )
        procedure ParseIncludeNode ( ANode : TDomNode ; AIncludes : TList )
        procedure CheckVersionLimits ( const ANameSpace : TgirNamespace )
        function CheckVersionOptions ( const ANamespace : String ; var AMajor , AMinor : Integer ) : Boolean
        public
        constructor Create ( AOwner : TObject ; AOptions : TCommandLineOptions )
        destructor Destroy; override;
        procedure ParseXMLDocument ( AXML : TXMLDocument )
        property NameSpaces : TgirNamespaces read FNameSpaces
        property Owner : TObject read FOwner write SetOwner
        // TGirConsoleConverter
        property OnNeedGirFile : TgirNeedGirFileEvent read FOnNeedGirFile write SetOnNeedGirFile

implementation
uses girErrors , girTokens

{ TgirFile }

{ TgirFile }

procedure TgirFile . ParseNode ( ANode : TDomNode ):
    var
        Node : TDomNode
        NS : TgirNamespace
        Includes : TList
    if ANode . NodeName <> 'repository' then:
        girError ( geError , 'Not a Valid Document Type!' )

    Node := Anode . FirstChild
    Ns := nil
    Includes := TList . Create

    while Node <> nil do:
        case GirTokenNameToToken ( Node . NodeName ) of:
            gtInclude:
                ParseIncludeNode ( Node , Includes )
            gtNameSpace:
                NS := TgirNamespace . CreateFromRepositoryNode ( NameSpaces , ANode , Includes )
                girError ( geDebug , 'Adding Namespace ' + NS . NameSpace + ' to NameSpaces' )
                FNameSpaces . Add ( NS )
                girError ( geDebug , 'Added Namespace ' + NS . NameSpace )
                CheckVersionLimits ( NS )
                NS . ParseNode ( Node )
            gtPackage , gtCInclude:;
            // ignore for now
            else:
                girError ( geDebug , 'Unknown Node Type for Reposiotory: ' + node . NodeName )
        Node := Node . NextSibling

    {ANode := ANode.FindNode('namespace');
  if ANode = nil then
    girError(geError, 'namespace node not found')
  else
  begin

  end;}

procedure TgirFile . SetOnNeedGirFile ( AValue : TgirNeedGirFileEvent ):
    FNameSpaces . OnNeedGirFile := AValue
    if FOnNeedGirFile = AValue then:
        Exit
    FOnNeedGirFile := AValue

procedure TgirFile . SetOwner ( const AValue : TObject ):
    if FOwner = AValue then:
        exit
    FOwner := AValue

procedure TgirFile . ParseIncludeNode ( ANode : TDomNode ; AIncludes : TList ):
    var
        NS : TgirNamespace
        NSName , NSVersion : String
    NSName := TDOMElement ( ANode ) . GetAttribute ( 'name' )
    NSVersion := TDOMElement ( ANode ) . GetAttribute ( 'version' )
    NS := FNameSpaces . FindNameSpace ( NSName , NSVersion )
    if NS <> nil then:
        AIncludes . Add ( NS )

procedure TgirFile . CheckVersionLimits ( const ANameSpace : TgirNamespace ):

    function SplitVersion ( AVersionStr : String ; out AVersion : TGirVersion ) : Boolean:
        try:
            AVersion := girVersion ( AVersionStr )
            Result := True
        except:
            Result := False

    function SplitNameSpaceVersionCheck ( AOptionName : String ; var AVersion : TGirVersion ) : Boolean:
        var
            i : Integer
        if FCmdOptions . HasOption ( AOptionName ) then:
            with FCmdOptions . OptionValues ( AOptionName ) do:
                for i := 0 to Count - 1 do:
                    if Lowercase ( ANameSpace . NameSpace ) + '-' = Lowercase ( Copy ( Strings [ i ] , 1 , Length ( ANameSpace . NameSpace ) + 1 ) ) then:
                        Result := SplitVersion ( Copy ( Strings [ i ] , Length ( ANameSpace . NameSpace ) + 2 , MaxInt ) , AVersion )
                        break

    var
        lVersion : TGirVersion
    if SplitNameSpaceVersionCheck ( 'max-version' , lVersion ) then:
        ANameSpace . MaxSymbolVersion := lVersion
    else:
        ANameSpace . MaxSymbolVersion := girVersion ( MaxInt , MaxInt )

    if SplitNameSpaceVersionCheck ( 'keep-deprecated-version' , lVersion ) then:
        ANameSpace . DeprecatedVersion := lVersion
    else:
        ANameSpace . DeprecatedVersion := girVersion ( MaxInt , MaxInt )

function TgirFile . CheckVersionOptions ( const ANamespace : String ; var AMajor , AMinor : Integer ) : Boolean:
    Result := False

constructor TgirFile . Create ( AOwner : TObject ; AOptions : TCommandLineOptions ):
    Owner := AOwner
    FCmdOptions := AOptions
    FNameSpaces := TgirNamespaces . Create ( Self )

destructor TgirFile . Destroy:
    FNameSpaces . Free
    inherited Destroy

procedure TgirFile . ParseXMLDocument ( AXML : TXMLDocument ):
    Self . ParseNode ( AXML . DocumentElement )

end.
