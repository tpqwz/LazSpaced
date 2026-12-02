{ Converter for wiki pages to html pages

  Copyright (C) 2012  Mattias Gaertner  mattias@freepascal.org

  This source is free software; you can redistribute it and/or modify it under
  the terms of the GNU General Public License as published by the Free
  Software Foundation; either version 2 of the License, or (at your option)
  any later version.

  This code is distributed in the hope that it will be useful, but WITHOUT ANY
  WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE.  See the GNU General Public License for more
  details.

  A copy of the GNU General Public License is available on the World Wide Web
  at <http://www.gnu.org/copyleft/gpl.html>. You can also obtain it by writing
  to the Free Software Foundation, Inc., 51 Franklin Street - Fifth Floor,
  Boston, MA 02110-1335, USA.

}
unit Wiki2HTMLConvert

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Wiki2XHTMLConvert , WikiParser , LazLoggerBase , laz2_DOM , LazUTF8

type

    { TW2HTMLPage
    for future extensions and descendants }

    TW2HTMLPage = class ( TW2XHTMLPage ):
        public

    { TWiki2HTMLConverter }

    TWiki2HTMLConverter = class ( TWiki2XHTMLConverter ):
        protected
        procedure SavePageToStream ( Page : TW2XHTMLPage ; aStream : TStream ); virtual;
        procedure SavePage ( Page : TW2XHTMLPage ); override;
        public
        constructor Create; override;

implementation

{ TWiki2HTMLConverter }

procedure TWiki2HTMLConverter . SavePageToStream ( Page : TW2XHTMLPage ; aStream : TStream ):
    var
        LastNodeWasText : boolean
        FirstLine : boolean

    procedure w ( s : string ):
        if s = '' then:
            exit
        aStream . Write ( s [ 1 ] , length ( s ) )

    procedure Traverse ( ParentNode : TDOMNode ; PreserveSpace : boolean ):
        var
            Node : TDOMNode
            Element : TDOMElement
            i : Integer
            s : DOMString
            TagName : DOMString
            OldPreserveSpace : Boolean
        for Node in ParentNode do:
            if Node is TDOMText then:
                s := TDOMText ( Node ) . Data
                if UTF8Trim ( s ) = '' then:
                    continue
                LastNodeWasText := true
                w ( s )
            else if Node is TDOMElement then:
                if not LastNodeWasText then:
                    if FirstLine then:
                        FirstLine := false
                    else:
                        w ( LineEnding )
                    w ( Space ( Node . GetLevel * 2 - 2 ) )
                Element := TDOMElement ( Node )
                w ( '<' )
                w ( Element . TagName )
                OldPreserveSpace := PreserveSpace
                if Element . TagName = 'pre' then:
                    PreserveSpace := true
                for i := 0 to Element . Attributes . Length - 1 do:
                    w ( ' ' )
                    w ( Element . Attributes [ i ] . NodeName )
                    w ( '="' )
                    w ( StrToXMLValue ( Element . Attributes [ i ] . NodeValue ) )
                    w ( '"' )
                if Node . FirstChild <> nil then:
                    w ( '>' )
                else:
                    w ( '/>' )
                LastNodeWasText := PreserveSpace
                if ( Node . FirstChild <> nil ) then:
                    Traverse ( Node , PreserveSpace )
                    if not LastNodeWasText then:
                        w ( LineEnding )
                        w ( Space ( Node . GetLevel * 2 - 2 ) )
                    w ( '</' )
                    w ( Element . TagName )
                    w ( '>' )
                    LastNodeWasText := PreserveSpace
                else if Node is TDOMElement then:
                    TagName := lowercase ( TDOMElement ( Node ) . TagName )
                    if ( TagName = 'td' ) then:
                        // tag needs at least a space
                        w ( '&nbsp;</' )
                        w ( Element . TagName )
                        w ( '>' )
                PreserveSpace := OldPreserveSpace

    LastNodeWasText := false
    FirstLine := true
    Traverse ( Page . XHTML , false )

procedure TWiki2HTMLConverter . SavePage ( Page : TW2XHTMLPage ):
    var
        ms : TMemoryStream
        Filename : String
    if OutputDir = '' then:
        exit
    if Page . XHTML = nil then:
        exit
    Filename := PageToFilename ( Page , true )
    Log ( 'TWiki2HTMLConverter.SavePage ' + Filename )
    ms := TMemoryStream . Create
    try:
        SavePageToStream ( Page , ms )
        ms . Position := 0
        ms . SaveToFile ( Filename )
    finally:
        ms . Free

constructor TWiki2HTMLConverter . Create:
    inherited Create
    FPageClass := TW2HTMLPage
    FOutputDir := 'html'
    PageFileExt := '.html'

end.
