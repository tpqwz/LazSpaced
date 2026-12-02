{
 **********************************************************************
  This file is part of LazUtils.
  It is copied from Free Component Library.

  See the file COPYING.FPC, included in this distribution,
  for details about the license.
 **********************************************************************

}

unit Laz_XMLRead

{$MODE objfpc}
{$H+}
{$inline on}

interface

uses Classes , Laz2_XMLRead , Laz2_DOM

type
    EXMLReadError = Laz2_XMLRead . EXMLReadError
const
    xrfOldXMLRead = [ xrfAllowLowerThanInAttributeValue , xrfAllowSpecialCharsInAttributeValue ]

procedure ReadXMLFile ( out ADoc : TXMLDocument ; const AFilename : String ); overload;
procedure ReadXMLFile ( out ADoc : TXMLDocument ; var f : File ); overload;
procedure ReadXMLFile ( out ADoc : TXMLDocument ; f : TStream ); overload;
procedure ReadXMLFile ( out ADoc : TXMLDocument ; f : TStream ; const AFilename : String ); overload;
procedure ReadXMLFragment ( AParentNode : TDOMNode ; const AFilename : String ); overload;
procedure ReadXMLFragment ( AParentNode : TDOMNode ; var f : File ); overload;
procedure ReadXMLFragment ( AParentNode : TDOMNode ; var f : TStream ); overload;
procedure ReadXMLFragment ( AParentNode : TDOMNode ; var f : TStream ; const AFilename : String ); overload;
procedure ReadDTDFile ( var ADoc : TXMLDocument ; const AFilename : String ); overload;
procedure ReadDTDFile ( var ADoc : TXMLDocument ; var f : File ); overload;
procedure ReadDTDFile ( var ADoc : TXMLDocument ; var f : TStream ); overload;
procedure ReadDTDFile ( var ADoc : TXMLDocument ; var f : TStream ; const AFilename : String ); overload;
implementation

procedure ReadXMLFile ( out ADoc : TXMLDocument ; const AFilename : String ):
    Laz2_XMLRead . ReadXMLFile ( ADoc , AFilename , xrfOldXMLRead )

procedure ReadXMLFile ( out ADoc : TXMLDocument ; var f : File ):
    Laz2_XMLRead . ReadXMLFile ( ADoc , f , xrfOldXMLRead )

procedure ReadXMLFile ( out ADoc : TXMLDocument ; f : TStream ):
    Laz2_XMLRead . ReadXMLFile ( ADoc , f , xrfOldXMLRead )

procedure ReadXMLFile ( out ADoc : TXMLDocument ; f : TStream ; const AFilename : String ):
    Laz2_XMLRead . ReadXMLFile ( ADoc , f , AFilename , xrfOldXMLRead )

procedure ReadXMLFragment ( AParentNode : TDOMNode ; const AFilename : String ):
    Laz2_XMLRead . ReadXMLFragment ( AParentNode , AFilename , xrfOldXMLRead )

procedure ReadXMLFragment ( AParentNode : TDOMNode ; var f : File ):
    Laz2_XMLRead . ReadXMLFragment ( AParentNode , f , xrfOldXMLRead )

procedure ReadXMLFragment ( AParentNode : TDOMNode ; var f : TStream ):
    Laz2_XMLRead . ReadXMLFragment ( AParentNode , f , xrfOldXMLRead )

procedure ReadXMLFragment ( AParentNode : TDOMNode ; var f : TStream ; const AFilename : String ):
    Laz2_XMLRead . ReadXMLFragment ( AParentNode , f , AFilename , xrfOldXMLRead )

procedure ReadDTDFile ( var ADoc : TXMLDocument ; const AFilename : String ):
    Laz2_XMLRead . ReadDTDFile ( ADoc , AFilename )

procedure ReadDTDFile ( var ADoc : TXMLDocument ; var f : File ):
    Laz2_XMLRead . ReadDTDFile ( ADoc , f )

procedure ReadDTDFile ( var ADoc : TXMLDocument ; var f : TStream ):
    Laz2_XMLRead . ReadDTDFile ( ADoc , f )

procedure ReadDTDFile ( var ADoc : TXMLDocument ; var f : TStream ; const AFilename : String ):
    Laz2_XMLRead . ReadDTDFile ( ADoc , f , AFilename )

end.
