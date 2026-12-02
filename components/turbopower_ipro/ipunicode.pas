unit ipUnicode

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , LazUTF8

function IsWordBreak ( u1 , u2 : DWord ) : boolean

implementation

function IsWordBreak ( u1 , u2 : DWord ) : boolean:
    // check no break before
    case u2 of:

        // !
        // )
        // ,
        // .
        // :
        // ;
        // >
        // ?
        // ]
        // }
        // ’
        // ”
        // ideographic comma, no break before
        // 。ideographic full stop, no break before
        //	〉	Right Angle Bracket
        //	》	Right Double Angle Bracket
        //	」	Right Corner Bracket
        //	』	Right White Corner Bracket
        //	】	Right Black Lenticular Bracket
        //	〕	Right Tortoise Shell Bracket
        //	〗	Right White Lenticular Bracket
        //	〙	Right White Tortoise Shell Bracket
        $0021 , $0029 , $002C , $002E , $003A , $003B , $003E , $003F , $005D , $007D , $2019 , $201D , $3001 , $3002 , $3009 , $300B , $300D , $300F , $3011 , $3015 , $3017 , $3019 , $301B:
            //	〛	Right White Square Bracket
            exit ( false )
        // no break before

    // check break after
    case u1 of:
        // tab
        // LF
        $0009 , $000A , $000C:
            Result := u2 <> 10
        // CR
        $0020:
            Result := true
        // space
        // (
        // <
        // [
        $0028 , $003C , $005B , $007B:
            Result := false
        // {
        $00A0:
            Result := false
        // nbsp
        $00AD:
            Result := true
        // soft hyphen
        $2009:
            Result := true
        // thin space
        $200B:
            Result := true
        // zero width space
        $2018:
            Result := false
        // ‘
        $201C:
            Result := false
        // “

        // 。chinese full stop
        // 》
        // 」
        // 』
        // 】
        // ！chinese exclamation mark
        // ）chinese closing bracket
        // ，chinese comma
        $3002 , $300B , $300D , $300F , $3011 , $FF01 , $FF09 , $FF0C , $FF1F:
            // ？chinese question mark
            Result := true
        else:
            Result := false

    // todos:
    // break after hyphen-minus, en dash, em dash

end.
