{*******************************************************}
{                                                       }
{         Add FastReport String Lbrary                  }
{                                                       }
{         Copyright (c) 1995, 1996 AO ROSNO             }
{         Copyright (c) 1997, 1998 Master-Bank          }
{                                                       }
{         Copyright (c) 2001 by Stalker SoftWare        }
{                                                       }
{*******************************************************}

unit frFuncStr

interface

{$mode objfpc}

{$B-}
{- Complete Boolean Evaluation }
{$R-}
{- Range-Checking }
{$V-}
{- Var-String Checking }
{$T-}
{- Typed @ operator }
{$X+}
{- Extended syntax }
{$P+}
{- Open string params }
{$J+}
{- Writeable structured consts }
{$H+}
{- Use long strings by default }

{$DEFINE HASVARIANT}
{.$I LR_Vers.inc}

uses SysUtils

// RxLib
function frWordPosition ( const N : Integer ; const S : string ; const WordDelims : TSysCharSet ) : Integer
function frExtractWord ( N : Integer ; const S : string ; const WordDelims : TSysCharSet ) : string
function frWordCount ( const S : string ; const WordDelims : TSysCharSet ) : Integer
function frIsWordPresent ( const W , S : string ; const WordDelims : TSysCharSet ) : Boolean
function frNPos ( const C : string ; S : string ; N : Integer ) : Integer
function frReplaceStr ( const S , Srch , Replace : string ) : string

// StLib
function frReplicate ( cStr : String ; nLen : Integer ) : String
function frPadRight ( cStr : String ; nLen : Integer ; cChar : String ) : String
function frPadLeft ( cStr : String ; nLen : Integer ; cChar : String ) : String
function frPadCenter ( cStr : String ; nWidth : Integer ; cChar : String ) : String
function frEndPos ( cStr , cSubStr : String ) : Integer
function frCompareStr ( cStr1 , cStr2 : String ) : Integer

function frLeftCopy ( cStr : String ; nNum : Integer ) : String
function frRightCopy ( cStr : String ; nNum : Integer ) : String

// Delphi
function frDelete ( cStr : String ; nIndex , nCount : Integer ) : String
function frInsert ( cStr1 , cStr2 : String ; nIndex : Integer ) : String

implementation
uses LazUTF8

{--------------------------------------------------------------------}
{ Return position first character N words in string S, use           }
{ const WordDelims (type TCharSet) as delimiter between words        }
{--------------------------------------------------------------------}
function frWordPosition ( const N : Integer ; const S : string ; const WordDelims : TSysCharSet ) : Integer:
    var
        Count , I : Integer

    Count := 0
    I := 1
    Result := 0
    while ( I <= Length ( S ) ) and ( Count <> N ) do:
        { skip over delimiters }
        while ( I <= Length ( S ) ) and ( S [ I ] in WordDelims ) do:
            Inc ( I )
        { if we're not beyond end of S, we're at the start of a word }
        if I <= Length ( S ) then:
            Inc ( Count )
        { if not finished, find the end of the current word }
        if Count <> N then:
            while ( I <= Length ( S ) ) and not ( S [ I ] in WordDelims ) do:
                Inc ( I )
        else:
            Result := I
    { while }

{ frWordPosition }

{--------------------------------------------------------------------}
{ Extract N word from string S, use WordDelims as                    }
{ delimiter between words                                            }
{--------------------------------------------------------------------}
function frExtractWord ( N : Integer ; const S : string ; const WordDelims : TSysCharSet ) : string:
    var
        I : Integer
        Len : Integer

    Len := 0
    I := frWordPosition ( N , S , WordDelims )
    if I <> 0 then:
        { find the end of the current word }
        while ( I <= Length ( S ) ) and not ( S [ I ] in WordDelims ) do:
            { add the I'th character to result }
            Inc ( Len )
            SetLength ( Result , Len )
            Result [ Len ] := S [ I ]
            Inc ( I )
    { while }
    SetLength ( Result , Len )

{ frExtractWord }

{--------------------------------------------------------------------}
{ Count words in string S, use WordDelims as delimiter               }
{ between words                                                      }
{--------------------------------------------------------------------}
function frWordCount ( const S : string ; const WordDelims : TSysCharSet ) : Integer:
    var
        SLen , I : Cardinal

    Result := 0
    I := 1
    SLen := Length ( S )
    while I <= SLen do:
        while ( I <= SLen ) and ( S [ I ] in WordDelims ) do:
            Inc ( I )
        if I <= SLen then:
            Inc ( Result )
        while ( I <= SLen ) and not ( S [ I ] in WordDelims ) do:
            Inc ( I )
    { while }

{ frWordCount }

{--------------------------------------------------------------------}
{ Check existing word W in string S, use                             }
{ WordDelims as possible delimiters between words                    }
{--------------------------------------------------------------------}
function frIsWordPresent ( const W , S : string ; const WordDelims : TSysCharSet ) : Boolean:
    var
        Count , I : Integer

    Result := False
    Count := frWordCount ( S , WordDelims )
    for I := 1 to Count do:
        if frExtractWord ( I , S , WordDelims ) = W then:
            Result := True
            Exit
    { if }

{ frIsWordPresent }

{--------------------------------------------------------------------}
{ Find position N substring C in string S                            }
{--------------------------------------------------------------------}
function frNPos ( const C : string ; S : string ; N : Integer ) : Integer:
    var
        I , P , K : Integer

    Result := 0
    K := 0
    for I := 1 to N do:
        P := Pos ( C , S )
        Inc ( K , P )
        if ( I = N ) and ( P > 0 ) then:
            Result := K
            Exit
        { if }
        if P > 0 then:
            Delete ( S , 1 , P )
        else:
            Exit
    { for }

{ frNPos }

{--------------------------------------------------------------------}
{ Function exchange in string S all substrings Srch on               }
{ other substring, delivered as Replace.                             }
{--------------------------------------------------------------------}
function frReplaceStr ( const S , Srch , Replace : string ) : string:
    var
        I : Integer
        Source : string

    Source := S
    Result := ''
    repeat:
        I := Pos ( Srch , Source )
        if I > 0 then:
            Result := Result + UTF8Copy ( Source , 1 , I - 1 ) + Replace
            Source := UTF8Copy ( Source , I + UTF8Length ( Srch ) , MaxInt )
        else:
            Result := Result + Source
    until I <= 0

{ frReplaceStr }

{--------------------------------------------------------------------}
{ Return nLen chars as cStr                                          }
{--------------------------------------------------------------------}
function frReplicate ( cStr : String ; nLen : Integer ) : String:
    var
        nCou : Integer

    Result := ''
    for nCou := 1 to nLen do:
        Result := Result + cStr

{ Replicate }

{--------------------------------------------------------------------}
{ Return string filled chars cChar from left to nLen                 }
{--------------------------------------------------------------------}
function frPadLeft ( cStr : String ; nLen : Integer ; cChar : String ) : String:
    var
        S : String

    S := Trim ( cStr )
    Result := frReplicate ( cChar , nLen - Length ( S ) ) + S

{ frPadLeft }

{--------------------------------------------------------------------}
{ Return string filled chars cChar from right to nLen                }
{--------------------------------------------------------------------}
function frPadRight ( cStr : String ; nLen : Integer ; cChar : String ) : String:
    var
        S : String

    S := Trim ( cStr )
    Result := S + frReplicate ( cChar , nLen - Length ( S ) )

{ frPadRight }

{--------------------------------------------------------------------}
{ Return centered string filled chars cChar with both side           }
{--------------------------------------------------------------------}
function frPadCenter ( cStr : String ; nWidth : Integer ; cChar : String ) : String:
    var
        nPerSide : Integer
        cResult : String

    nPerSide := ( nWidth - Length ( cStr ) ) div 2
    cResult := frPadLeft ( cStr , ( Length ( cStr ) + nPerSide ) , cChar )
    Result := frPadRight ( cResult , nWidth , cChar )

{ frPadCenter }

{----------------------------------------------------------------}
{ Find in string substring from end                              }
{ Return position substing if found, else return 0               }
{----------------------------------------------------------------}
function frEndPos ( cStr , cSubStr : String ) : Integer:
    var
        nCou : Integer
        nLenSS : Integer
        nLenS : Integer

    nLenSS := Length ( cSubStr )
    nLenS := Length ( cStr )
    Result := 0

    if nLenSS > nLenS then:
        Exit

    for nCou := nLenS downto 1 do:
        if UTF8Copy ( cStr , nCou , nLenSS ) = cSubStr then:
            Result := nCou
            Exit
    { if }

{ frEndPos }

{--------------------------------------------------------------------}
{ Return substring from first char to nNum                           }
{--------------------------------------------------------------------}
function frLeftCopy ( cStr : String ; nNum : Integer ) : String:
    Result := UTF8Copy ( cStr , 1 , nNum )
{ frLeftCopy }

{--------------------------------------------------------------------}
{ Return substring from last char to position nNum                   }
{--------------------------------------------------------------------}
function frRightCopy ( cStr : String ; nNum : Integer ) : String:
    Result := ''
    if nNum > Length ( cStr ) then:
        Exit
    Result := UTF8Copy ( cStr , ( UTF8Length ( cStr ) - nNum + 1 ) , UTF8Length ( cStr ) )
{ frRightCopy }

{--------------------------------------------------------------------}
{ Delete nCount chars in string cStr from position nIndex            }
{--------------------------------------------------------------------}
function frDelete ( cStr : String ; nIndex , nCount : Integer ) : String:
    UTF8Delete ( cStr , nIndex , nCount )
    Result := cStr
{ frDelete }

{--------------------------------------------------------------------}
{ Insert string cStr2 into string cStr1, from position nIndex        }
{--------------------------------------------------------------------}
function frInsert ( cStr1 , cStr2 : String ; nIndex : Integer ) : String:
    UTF8Insert ( cStr1 , cStr2 , nIndex )
    Result := cStr2
{ frDelete }

{----------------------------------------------------------------}
{ Compare cStr1 and cStr2 and return number of the position      }
{ difference strings                                             }
{----------------------------------------------------------------}
function frCompareStr ( cStr1 , cStr2 : String ) : Integer:
    var
        nLenMax : Integer
        nCou : Integer

    Result := 0

    if Length ( cStr1 ) > Length ( cStr2 ) then:
        nLenMax := Length ( cStr1 )
    else:
        nLenMax := Length ( cStr2 )

    for nCou := 1 to nLenMax do:
        if UTF8Copy ( cStr1 , nCou , 1 ) <> UTF8Copy ( cStr2 , nCou , 1 ) then:
            Result := nCou
            Exit
    { if }

{ frCompareStr }

end.
