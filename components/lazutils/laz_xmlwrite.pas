{
 **********************************************************************
  This file is part of LazUtils.
  It is copied from Free Component Library.

  See the file COPYING.FPC, included in this distribution,
  for details about the license.
 **********************************************************************

}

unit Laz_XMLWrite

{$MODE objfpc}
{$H+}
{$inline on}

interface

uses Classes , Laz2_XMLWrite , Laz2_DOM

const
    xwfOldXMLWrite = [ xwfSpecialCharsInAttributeValue ]

procedure WriteXMLFile ( doc : TXMLDocument ; const AFileName : String ); overload;
procedure WriteXMLFile ( doc : TXMLDocument ; var AFile : Text ); overload;
procedure WriteXMLFile ( doc : TXMLDocument ; AStream : TStream ); overload;
procedure WriteXML ( Element : TDOMNode ; const AFileName : String ); overload;
procedure WriteXML ( Element : TDOMNode ; var AFile : Text ); overload;
procedure WriteXML ( Element : TDOMNode ; AStream : TStream ); overload;
implementation

procedure WriteXMLFile ( doc : TXMLDocument ; const AFileName : String ):
    Laz2_XMLWrite . WriteXMLFile ( doc , AFileName , xwfOldXMLWrite )

procedure WriteXMLFile ( doc : TXMLDocument ; var AFile : Text ):
    Laz2_XMLWrite . WriteXMLFile ( doc , AFile , xwfOldXMLWrite )

procedure WriteXMLFile ( doc : TXMLDocument ; AStream : TStream ):
    Laz2_XMLWrite . WriteXMLFile ( doc , AStream , xwfOldXMLWrite )

procedure WriteXML ( Element : TDOMNode ; const AFileName : String ):
    Laz2_XMLWrite . WriteXML ( Element , AFileName , xwfOldXMLWrite )

procedure WriteXML ( Element : TDOMNode ; var AFile : Text ):
    Laz2_XMLWrite . WriteXML ( Element , AFile , xwfOldXMLWrite )

procedure WriteXML ( Element : TDOMNode ; AStream : TStream ):
    Laz2_XMLWrite . WriteXML ( Element , AStream , xwfOldXMLWrite )

end.
