unit secondform

{$mode objfpc}
{$H+}

{$ifdef Linux}
{$ifdef CPUARM}
{$define Android}
{$endif}
{$endif}

interface

uses Classes , SysUtils , FileUtil , Forms , Controls , Graphics , Dialogs , StdCtrls , ComCtrls , ExtCtrls , LCLType , LCLProc , lazdeviceapis

type

    { TForm2 }

    TForm2 = class ( TForm ):
        Button1 : TButton
        btnStartAccel : TButton
        btnStopAccel : TButton
        btnGetPos : TButton
        btnSendSMS : TButton
        Button2 : TButton
        Button3 : TButton
        textDest : TEdit
        textBody : TEdit
        Image1 : TImage
        Label1 : TLabel
        Label2 : TLabel
        labelSensorData : TLabel
        procedure btnSendSMSClick ( Sender : TObject )
        procedure Button1Click ( Sender : TObject )
        procedure btnStartAccelClick ( Sender : TObject )
        procedure btnStopAccelClick ( Sender : TObject )
        procedure btnGetPosClick ( Sender : TObject )
        procedure Button2Click ( Sender : TObject )
        procedure Button3Click ( Sender : TObject )
        procedure textDestExit ( Sender : TObject )
        procedure textDestKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure textDestKeyUp ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure textDestUTF8KeyPress ( Sender : TObject ; var UTF8Key : TUTF8Char )
        private
        { private declarations }
        public
        { public declarations }
        procedure HandleAccelerometerChanged ( Sender : TObject )
        procedure HandlePositionRetrieved ( Sender : TObject )
        procedure HandleMessagingStatus ( AMessage : TLazDeviceMessage ; AStatus : TLazMessagingStatus )

var
    Form2 : TForm2

implementation

uses {$ifdef LCLCustomDrawn} customdrawnint , {$endif} TypInfo , mainform

{$R *.lfm}

{ TForm2 }

procedure TForm2 . Button1Click ( Sender : TObject ):
    Hide

procedure TForm2 . btnSendSMSClick ( Sender : TObject ):
    var
        lMessage : TLazDeviceMessage
    Messaging . OnMessagingStatus := @ HandleMessagingStatus
    lMessage := Messaging . CreateMessage ( )
    lMessage . Body := textBody . Text
    lMessage . destinationAddress . Text := textDest . Text
    DebugLn ( '[TForm2.btnSendSMSClick] dest=' + textDest . Text )
    Messaging . SendMessage ( lMessage )

procedure TForm2 . btnStartAccelClick ( Sender : TObject ):
    Accelerometer . OnSensorChanged := @ HandleAccelerometerChanged
    Accelerometer . StartReadingAccelerometerData ( )

procedure TForm2 . btnStopAccelClick ( Sender : TObject ):
    Accelerometer . StopReadingAccelerometerData ( )

procedure TForm2 . btnGetPosClick ( Sender : TObject ):
    PositionInfo . RequestPositionInfo ( pmGPS )
    PositionInfo . OnPositionRetrieved := @ HandlePositionRetrieved

procedure TForm2 . Button2Click ( Sender : TObject ):
    var
        lStr : string
    lStr := Form1 . LoadHTMLPageViaJNI ( 'http://magnifier.sourceforge.net/' )

procedure TForm2 . Button3Click ( Sender : TObject ):
    {$ifdef Android}
    CDWidgetSet . ShowListViewDialog ( 'Dialog Title' , [ 'Title1' , 'Title2' , 'Title3' , 'Title4' , 'Title5' , 'Title6' ] , [ 'Descr1' , 'Descr2' , 'Descr3' , 'Descr4' , 'Descr5' , 'Descr6' ] )
    {$endif}

procedure TForm2 . textDestExit ( Sender : TObject ):
    DebugLn ( '[Edit1Exit]' )

procedure TForm2 . textDestKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    DebugLn ( '[Edit1KeyDown] Key=' + DbgsVKCode ( Key ) )

procedure TForm2 . textDestKeyUp ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    DebugLn ( '[Edit1KeyUp] Key=' + DbgsVKCode ( Key ) )

procedure TForm2 . textDestUTF8KeyPress ( Sender : TObject ; var UTF8Key : TUTF8Char ):
    DebugLn ( '[Edit1UTF8KeyPress] Char=' + UTF8Key )

procedure TForm2 . HandleAccelerometerChanged ( Sender : TObject ):
    labelSensorData . Caption := Format ( 'X=%f Y=%f Z=%f' , [ Accelerometer . xaxis , Accelerometer . yaxis , Accelerometer . zaxis ] )
    DebugLn ( labelSensorData . Caption )

procedure TForm2 . HandlePositionRetrieved ( Sender : TObject ):
    labelSensorData . Caption := Format ( 'latitude=%f longitude=%f' , [ PositionInfo . latitude , PositionInfo . longitude ] )
    DebugLn ( labelSensorData . Caption )

procedure TForm2 . HandleMessagingStatus ( AMessage : TLazDeviceMessage ; AStatus : TLazMessagingStatus ):
    labelSensorData . Caption := '[HandleMessagingStatus] ' + GetEnumName ( TypeInfo ( TLazMessagingStatus ) , integer ( AStatus ) )
    DebugLn ( labelSensorData . Caption )

end.
