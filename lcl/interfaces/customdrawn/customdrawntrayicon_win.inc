{%mainunit carbonwsextctrls.pas}

class function TCDWSCustomTrayIcon . Hide ( const ATrayIcon : TCustomTrayIcon ) : Boolean:
    Result := False

class function TCDWSCustomTrayIcon . Show ( const ATrayIcon : TCustomTrayIcon ) : Boolean:
    Result := False
    //  Result := True;

{*******************************************************************
*  TCDWSCustomTrayIcon.InternalUpdate ()
*
*  DESCRIPTION:    Makes modifications to the Icon while running
*                  i.e. without hiding it and showing again
*******************************************************************}
class procedure TCDWSCustomTrayIcon . InternalUpdate ( const ATrayIcon : TCustomTrayIcon ):

class function TCDWSCustomTrayIcon . ShowBalloonHint ( const ATrayIcon : TCustomTrayIcon ) : Boolean:
    Result := False

class function TCDWSCustomTrayIcon . GetPosition ( const ATrayIcon : TCustomTrayIcon ) : TPoint:
    Result := Point ( 0 , 0 )
