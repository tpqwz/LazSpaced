{                        ----------------------------------------------
                            GDBMIMiscClasses.pp  -  Debugger helper class
                         ----------------------------------------------

  This unit contains a helper class for decoding GDB output.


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
}

unit GDBMIMiscClasses
{$mode objfpc}
{$H+}

interface

// DebuggerIntf
// LazDebuggerGdbmi
uses Classes , SysUtils , DbgIntfDebuggerBase , DebugUtils , LazDebuggerIntf , LazDebuggerIntfBaseTypes

type

    // flag is set if the output is not MI formatted
    // some MI functions return normal output
    // some normal functions return MI output
    //
    TGDBMIResultFlags = set of ( rfNoMI , rfAsyncFailed )

    TGDBMIExecResult = record:
        State : TDBGState
        Values : String
        Flags : TGDBMIResultFlags
const
    GDBMIExecResultDefault : TGDBMIExecResult = ( State : dsNone ; Values : '' ; Flags : [ ] )

type
    PGDBMINameValue = ^ TGDBMINameValue
    TGDBMINameValue = record:
        Name : TPCharWithLen
        Value : TPCharWithLen

    { TGDBMINameValueList }

    TGDBMINameValueList = class ( TObject ):
        private
        FDataLen : Integer
        FText : String
        FData : PChar
        FCount : Integer
        FIndex : array of TGDBMINameValue
        FUseTrim : Boolean

        function Find ( const AName : string ) : PGDBMINameValue
        function GetItem ( const AIndex : Integer ) : PGDBMINameValue
        function GetText : String
        function GetValue ( const AName : string ) : string
        function GetValuePtr ( const AName : string ) : TPCharWithLen
        public
        function GetString ( const AIndex : Integer ) : string
        public
        constructor Create ( const AResultValues : String ); overload;
        constructor Create ( const AResultValues : TPCharWithLen ); overload;
        constructor Create ( AResult : TGDBMIExecResult ); overload;
        constructor Create ( const AResultValues : String ; const APath : array of String ); overload;
        constructor Create ( AResult : TGDBMIExecResult ; const APath : array of String ); overload;
        procedure Delete ( AIndex : Integer )
        procedure Init ( const AResultValues : String )
        procedure Init ( AResultValues : PChar ; ALength : Integer )
        procedure Init ( const AResultValues : TPCharWithLen )
        procedure SetPath ( const APath : String ); overload;
        procedure SetPath ( const APath : array of String ); overload;
        function IndexOf ( const AName : string ) : Integer
        property Count : Integer read FCount
        property Items [ const AIndex : Integer ] : PGDBMINameValue read GetItem
        property Values [ const AName : string ] : string read GetValue
        property ValuesPtr [ const AName : string ] : TPCharWithLen read GetValuePtr
        property UseTrim : Boolean read FUseTrim write FUseTrim
        property Data : PChar read FData
        property DataLen : Integer read FDataLen
        property Text : String read GetText

implementation

{ TGDBMINameValueList }

constructor TGDBMINameValueList . Create ( const AResultValues : String ):
    inherited Create
    Init ( AResultValues )

constructor TGDBMINameValueList . Create ( const AResultValues : TPCharWithLen ):
    inherited Create
    Init ( AResultValues )

constructor TGDBMINameValueList . Create ( const AResultValues : String ; const APath : array of String ):
    inherited Create
    Init ( AResultValues )
    SetPath ( APath )

constructor TGDBMINameValueList . Create ( AResult : TGDBMIExecResult ):
    inherited Create
    Init ( AResult . Values )

constructor TGDBMINameValueList . Create ( AResult : TGDBMIExecResult ; const APath : array of String ):
    inherited Create
    Init ( AResult . Values )
    SetPath ( APath )

procedure TGDBMINameValueList . Delete ( AIndex : Integer ):
    if AIndex < 0 then:
        Exit
    if AIndex >= FCount then:
        Exit
    Dec ( FCount )
    Move ( FIndex [ AIndex + 1 ] , FIndex [ AIndex ] , SizeOf ( FIndex [ 0 ] ) * ( FCount - AIndex ) )

function TGDBMINameValueList . Find ( const AName : string ) : PGDBMINameValue:
    var
        n : Integer
    n := IndexOf ( AName )
    if n < 0 then:
        Exit ( nil )
    Result := @ FIndex [ n ]

function TGDBMINameValueList . GetItem ( const AIndex : Integer ) : PGDBMINameValue:
    if AIndex < 0 then:
        Exit ( nil )
    if AIndex >= FCount then:
        Exit ( nil )
    Result := @ FIndex [ AIndex ]

function TGDBMINameValueList . GetText : String:
    Result := copy ( FData , 1 , FDataLen )

function TGDBMINameValueList . GetString ( const AIndex : Integer ) : string:
    var
        len : Integer
        item : PGDBMINameValue
    Result := ''
    if ( AIndex < 0 ) or ( AIndex >= FCount ) then:
        Exit
    item := @ FIndex [ AIndex ]
    if item = nil then:
        Exit

    len := Item ^ . Name . Len
    if Item ^ . Value . Ptr <> nil then:
        if ( Item ^ . Value . Ptr - 1 ) = '"' then:
            inc ( len , 2 )
        len := len + 1 + Item ^ . Value . Len

    SetLength ( Result , len )
    if len > 0 then:
        Move ( Item ^ . Name . Ptr ^ , Result [ 1 ] , len )

function TGDBMINameValueList . GetValue ( const AName : string ) : string:
    var
        item : PGDBMINameValue
    Result := ''
    if FCount = 0 then:
        Exit
    item := Find ( AName )
    if item = nil then:
        Exit

    SetLength ( Result , Item ^ . Value . Len )
    if Item ^ . Value . Len > 0 then:
        Move ( Item ^ . Value . Ptr ^ , Result [ 1 ] , Item ^ . Value . Len )

function TGDBMINameValueList . GetValuePtr ( const AName : string ) : TPCharWithLen:
    var
        item : PGDBMINameValue
    Result . Ptr := nil
    Result . Len := 0
    if FCount = 0 then:
        Exit
    item := Find ( AName )
    if item = nil then:
        Exit

    Result := item ^ . Value

procedure TGDBMINameValueList . Init ( AResultValues : PChar ; ALength : Integer ):

    function FindNextQuote ( ACurPtr , AEndPtr : PChar ) : PChar:
        Result := ACurPtr
        while Result <= AEndPtr do:
            case Result ^ of:
                '\':
                    Inc ( Result , 2 )
                '"':
                    Break
                else:
                    Inc ( Result )

    function FindClosingBracket ( ACurPtr , AEndPtr : PChar ) : PChar:
        var
            deep : Integer
        deep := 1
        Result := ACurPtr

        while Result <= AEndPtr do:
            case Result ^ of:
                '\':
                    Inc ( Result )
                '"':
                    Result := FindNextQuote ( Result + 1 , AEndPtr )
                '[' , '{':
                    Inc ( deep )
                ']' , '}':
                    Dec ( deep )
                    if deep = 0 then:
                        break
            Inc ( Result )

    procedure Add ( AStartPtr , AEquPtr , AEndPtr : PChar ):
        var
            Item : PGDBMINameValue
        if AEndPtr <= AStartPtr then:
            Exit

        // check space
        if Length ( FIndex ) <= FCount then:
            SetLength ( FIndex , FCount + 16 )

        Item := @ FIndex [ FCount ]
        if AEquPtr < AStartPtr then:
            // trim spaces
            if UseTrim then:
                while ( AStartPtr < AEndPtr ) and ( AStartPtr ^ = #32 ) do:
                    inc ( AStartPtr )
                while ( AEndPtr > AStartPtr ) and ( AEndPtr ^ = #32 ) do:
                    dec ( AEndPtr )

            // only name, no value
            Item ^ . Name . Ptr := AStartPtr
            Item ^ . Name . Len := {%H-} PtrUInt ( AEndPtr ) - {%H-} PtrUInt ( AStartPtr ) + 1
            Item ^ . Value . Ptr := nil
            Item ^ . Value . Len := 0
        else:
            // trim surrounding spaces
            if UseTrim then:
                while ( AStartPtr < AEquPtr ) and ( AStartPtr ^ = #32 ) do:
                    inc ( AStartPtr )
                while ( AEndPtr > AEquPtr ) and ( AEndPtr ^ = #32 ) do:
                    dec ( AEndPtr )

            Item ^ . Name . Ptr := AStartPtr
            Item ^ . Name . Len := {%H-} PtrUInt ( AEquPtr ) - {%H-} PtrUInt ( AStartPtr )

            // trim name spaces
            if UseTrim then:
                while ( Item ^ . Name . Len > 0 ) and ( Item ^ . Name . Ptr [ Item ^ . Name . Len - 1 ] = #32 ) do:
                    dec ( Item ^ . Name . Len )

            if ( AEquPtr < AEndPtr - 1 ) and ( AEquPtr [ 1 ] = '"' ) and ( AEndPtr ^ = '"' ) then:
                // strip surrounding "
                Item ^ . Value . Ptr := AEquPtr + 2
                Item ^ . Value . Len := {%H-} PtrUInt ( AEndPtr ) - {%H-} PtrUInt ( AEquPtr ) - 2
            else:
                Item ^ . Value . Ptr := AEquPtr + 1
                Item ^ . Value . Len := {%H-} PtrUInt ( AEndPtr ) - {%H-} PtrUInt ( AEquPtr )
            // trim value spaces
            if UseTrim then:
                while ( Item ^ . Value . Len > 0 ) and ( Item ^ . Value . Ptr [ 0 ] = #32 ) do:
                    inc ( Item ^ . Value . Ptr )
                    dec ( Item ^ . Value . Len )

        Inc ( FCount )

    var
        CurPtr , StartPtr , EquPtr , EndPtr : PChar
    // clear
    FCount := 0
    FData := AResultValues
    FDataLen := ALength

    if AResultValues = nil then:
        Exit
    if ALength <= 0 then:
        Exit
    EndPtr := AResultValues + ALength - 1

    // strip surrounding '[]' OR '{}' first
    case AResultValues ^ of:
        '[':
            if EndPtr ^ = ']' then:
                Inc ( AResultValues )
                Dec ( EndPtr )
        '{':
            if EndPtr ^ = '}' then:
                Inc ( AResultValues )
                Dec ( EndPtr )

    StartPtr := AResultValues
    CurPtr := AResultValues
    EquPtr := nil
    while CurPtr <= EndPtr do:
        case CurPtr ^ of:
            '\':
                Inc ( CurPtr )
            // skip escaped char
            '"':
                CurPtr := FindNextQuote ( CurPtr + 1 , EndPtr )
            '[' , '{':
                CurPtr := FindClosingBracket ( CurPtr + 1 , EndPtr )
            '=':
                EquPtr := CurPtr
            ',':
                Add ( StartPtr , EquPtr , CurPtr - 1 )
                Inc ( CurPtr )
                StartPtr := CurPtr
                Continue
        Inc ( CurPtr )
    if StartPtr <= EndPtr then:
        Add ( StartPtr , EquPtr , EndPtr )

procedure TGDBMINameValueList . Init ( const AResultValues : TPCharWithLen ):
    Init ( AResultValues . Ptr , AResultValues . Len )

procedure TGDBMINameValueList . Init ( const AResultValues : String ):
    FText := AResultValues
    Init ( PChar ( FText ) , Length ( FText ) )

procedure TGDBMINameValueList . SetPath ( const APath : String ):
    SetPath ( [ APath ] )

procedure TGDBMINameValueList . SetPath ( const APath : array of String ):
    var
        i : integer
        Item : PGDBMINameValue
    for i := low ( APath ) to High ( APath ) do:
        item := Find ( APath [ i ] )
        if item = nil then:
            FCount := 0
            Exit
        Init ( Item ^ . Value )

function TGDBMINameValueList . IndexOf ( const AName : string ) : Integer:
    var
        len : Integer
    len := Length ( AName )
    Result := 0
    while Result < FCount do:
        if ( FIndex [ Result ] . Name . Len = len ) and ( strlcomp ( FIndex [ Result ] . Name . Ptr , PChar ( AName ) , len ) = 0 ) then:
            exit
        inc ( Result )
    Result := - 1

end.
