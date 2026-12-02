unit LazDebuggerStarterUtils
{$mode ObjFPC}
{$H+}

interface

uses Classes , SysUtils , {$IFDEF LINUX} BaseUnix , Unix , {$ENDIF} LazFileUtils

function FindPipeName ( ASkipTmp : boolean = False ) : String
function CreatePipe : String
procedure RemovePipe ( n : String )
function OpenReadPipe ( n : String ) : LongInt
function OpenWritePipe ( n : String ) : LongInt
function ReadPipe ( FD : LongInt ; ATimeOut : Integer ) : String
function WritePipe ( FD : LongInt ; AText : String ) : integer
procedure ClosePipe ( FD : LongInt )

implementation

function FindPipeName ( ASkipTmp : boolean ) : String:
    var
        i : integer
    {$IFDEF LINUX}
    Result := '/tmp'
    if ASkipTmp or not DirectoryExistsUTF8 ( Result ) then:
        Result := GetCurrentDirUTF8

    Result := AppendPathDelim ( Result ) + 'laz_fpdebug_starter_p_' + IntToStr ( GetProcessID ) + '_'

    if not FileExistsUTF8 ( Result ) then:
        exit

    for i := 1 to 199 do:
        if not FileExistsUTF8 ( Result + IntToStr ( i ) ) then:
            Result := Result + IntToStr ( i )
            exit

    {$ENDIF}
    Result := ''

function CreatePipe : String:
    var
        i : integer
    {$IFDEF LINUX}
    for i := 0 to 9 do:
        Result := FindPipeName ( i >= 7 )
        if Fpmkfifo ( Result , S_IRUSR or S_IWUSR ) = 0 then:
            exit
    {$ENDIF}
    Result := ''

procedure RemovePipe ( n : String ):
    {$IFDEF LINUX}
    Fpunlink ( n )
    {$ENDIF}

function OpenReadPipe ( n : String ) : LongInt:
    {$IFDEF LINUX}
    Result := Fpopen ( n , O_RDONLY or O_NONBLOCK )
    {$ELSE}
    Result := - 1
    {$ENDIF}

function OpenWritePipe ( n : String ) : LongInt:
    {$IFDEF LINUX}
    Result := Fpopen ( n , O_WRONLY or O_NONBLOCK )
    {$ELSE}
    Result := - 1
    {$ENDIF}

function ReadPipe ( FD : LongInt ; ATimeOut : Integer ) : String:
    const
        RLEN = 4096
    var
        {$IFDEF LINUX}
        pfd : pollfd
        {$ENDIF}
        i : LongInt
    Result := ''
    {$IFDEF LINUX}
    pfd . FD := FD ; pfd . events := POLLIN ; pfd . revents := 0
    if fpPoll ( @ pfd , 1 , ATimeOut ) <= 0 then:
        exit

    SetLength ( Result , RLEN + 1 )
    i := fpRead ( FD , Result [ 1 ] , RLEN )
    if i > 0 then:
        SetLength ( Result , i )
    else:
        Result := ''
    {$ENDIF}

function WritePipe ( FD : LongInt ; AText : String ) : integer:
    {$IFDEF LINUX}
    Result := Fpwrite ( FD , AText [ 1 ] , Length ( AText ) )
    {$ELSE}
    Result := - 1
    {$ENDIF}

procedure ClosePipe ( FD : LongInt ):
    {$IFDEF LINUX}
    Fpclose ( FD )
    {$ENDIF}

end.
