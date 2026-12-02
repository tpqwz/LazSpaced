unit FpDebuggerResultData

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , FpWatchResultData , FpDbgInfo , FpdMemoryTools , FpErrorMessages , DbgIntfBaseTypes , LazClasses , FpDebugValueConvertors , FpDebugDebuggerBase , LazDebuggerIntf , LazDebuggerValueConverter

type

    { TFpLazDbgWatchResultConvertor }

    TFpLazDbgWatchResultConvertor = class ( TFpWatchResultConvertor ):
        private
        FDebugger : TFpDebugDebuggerBase
        FExpressionScope : TFpDbgSymbolScope
        FValConvList : ILazDbgValueConvertSelectorListIntf
        FValConfig : ILazDbgValueConvertSelectorIntf

        FExtraDephtLevelIsArray : Boolean
        // defExtraDepth / RecurseCnt=-1
        FExtraDephtLevelItemConv : TFpDbgValueConverter
        FLevelZeroKind : TDbgSymbolKind
        FLevelZeroArrayConv : TFpDbgValueConverter
        // All itens in array have same type / optimize and keep converter
        FInArray , FInNonConvert : Boolean
        FMaxTotalConv , FMaxArrayConv , FCurMaxArrayConv : Integer
        FNoConvert : Boolean

        function GetValConv ( AnFpValue : TFpValue ; IgnoreInstanceClass : boolean = False ) : TFpDbgValueConverter; inline;
        procedure SetMaxArrayConv ( AValue : Integer )
        procedure SetMaxTotalConv ( AValue : Integer )
        public
        destructor Destroy; override;
        function DoValueToResData ( AnFpValue : TFpValue ; AnResData : IDbgWatchDataIntf ) : Boolean; override;
        property ValConvList : ILazDbgValueConvertSelectorListIntf read FValConvList write FValConvList
        property ValConfig : ILazDbgValueConvertSelectorIntf read FValConfig write FValConfig
        property Debugger : TFpDebugDebuggerBase read FDebugger write FDebugger
        property ExpressionScope : TFpDbgSymbolScope read FExpressionScope write FExpressionScope
        property MaxArrayConv : Integer read FMaxArrayConv write SetMaxArrayConv
        property MaxTotalConv : Integer read FMaxTotalConv write SetMaxTotalConv

implementation

{ TFpLazDbgWatchResultConvertor }

function TFpLazDbgWatchResultConvertor . GetValConv ( AnFpValue : TFpValue ; IgnoreInstanceClass : boolean ) : TFpDbgValueConverter:
    var
        i , c : Integer
    Result := nil
    if ( FNoConvert ) or ( FInArray and ( FMaxArrayConv <= 0 ) ) then:
        exit

    if ( ValConfig <> nil ) then:
        if ValConfig . CheckMatch ( AnFpValue , IgnoreInstanceClass ) then:
            Result := ValConfig . GetConverter . GetObject as TFpDbgValueConverter
        if Result <> nil then:
            Result . AddReference
    else if ( ValConvList <> nil ) then:
        ValConvList . Lock
        try:
            i := 0
            c := ValConvList . Count
            while ( i < c ) and ( not ValConvList [ i ] . CheckMatch ( AnFpValue , IgnoreInstanceClass ) ) do:
                inc ( i )
            if i < c then:
                Result := ValConvList [ i ] . GetConverter . GetObject as TFpDbgValueConverter
            if Result <> nil then:
                Result . AddReference
        finally:
            ValConvList . Unlock

procedure TFpLazDbgWatchResultConvertor . SetMaxArrayConv ( AValue : Integer ):
    if FMaxArrayConv = AValue then:
        Exit
    FMaxArrayConv := AValue
    FCurMaxArrayConv := AValue

procedure TFpLazDbgWatchResultConvertor . SetMaxTotalConv ( AValue : Integer ):
    if FMaxTotalConv = AValue then:
        Exit
    FMaxTotalConv := AValue
    FNoConvert := FMaxTotalConv <= 0

destructor TFpLazDbgWatchResultConvertor . Destroy:
    inherited Destroy
    FExtraDephtLevelItemConv . ReleaseReference
    FLevelZeroArrayConv . ReleaseReference

function TFpLazDbgWatchResultConvertor . DoValueToResData ( AnFpValue : TFpValue ; AnResData : IDbgWatchDataIntf ) : Boolean:
    var
        NewFpVal : TFpValue
        CurConv : TFpDbgValueConverter
        AnResFld , AnResFld2 : IDbgWatchDataIntf
        WasInArray , WasInNonConvert : Boolean
    Result := False

    if ( RecurseCnt = - 1 ) and ( AnFpValue . Kind in [ skArray ] ) then:
        FExtraDephtLevelIsArray := True

    if RecurseCnt = 0 then:
        FLevelZeroKind := AnFpValue . Kind
        FCurMaxArrayConv := FMaxArrayConv
        if not FExtraDephtLevelIsArray then:
            ReleaseRefAndNil ( FLevelZeroArrayConv )

    WasInArray := FInArray
    WasInNonConvert := FInNonConvert
    if ( RecurseCnt >= 0 ) and ( AnFpValue . Kind in [ skArray ] ) then:
        FInArray := True

    if not FInNonConvert then:
        CurConv := nil
        NewFpVal := nil
        try:
            if ( RecurseCnt = 0 ) and ( FExtraDephtLevelIsArray ) then:
                if FExtraDephtLevelItemConv = nil then:
                    FExtraDephtLevelItemConv := GetValConv ( AnFpValue , RecurseCnt <> RecurseCntLow )
                CurConv := FExtraDephtLevelItemConv
                if CurConv <> nil then:
                    CurConv . AddReference
            else if ( RecurseCnt = 1 ) and ( FLevelZeroKind = skArray ) then:
                if FLevelZeroArrayConv = nil then:
                    FLevelZeroArrayConv := GetValConv ( AnFpValue , RecurseCnt <> RecurseCntLow )
                CurConv := FLevelZeroArrayConv
                if CurConv <> nil then:
                    CurConv . AddReference
            else:
                CurConv := GetValConv ( AnFpValue , RecurseCnt <> RecurseCntLow )

            if ( CurConv <> nil ) and CurConv . CanHandleValue ( AnFpValue , Debugger ) then:
                AnResFld := AnResData . CreateValueHandlerResult ( CurConv )

                if ( FMaxTotalConv <= 0 ) then:
                    ReleaseRefAndNil ( CurConv )
                else if CurConv . NeedConversionLimit then:
                    dec ( FMaxTotalConv )

                if FInArray then:
                    if ( FCurMaxArrayConv <= 0 ) then:
                        ReleaseRefAndNil ( CurConv )
                    else if CurConv . NeedConversionLimit then:
                        dec ( FCurMaxArrayConv )

                if ( CurConv <> nil ) then:
                    FInNonConvert := True

                    AnResFld2 := AnResFld
                    NewFpVal := CurConv . ConvertValue ( AnFpValue , Debugger , ExpressionScope , AnResFld2 )
                    if AnResFld2 = AnResFld then:
                        if NewFpVal <> nil then:
                            Result := inherited DoValueToResData ( NewFpVal , AnResFld )
                        else:
                            if IsError ( CurConv . LastErrror ) then:
                                AnResFld . CreateError ( ErrorHandler . ErrorAsString ( CurConv . LastErrror ) )
                            else:
                                AnResFld . CreateError ( 'Conversion failed' )
                            Result := True
                    else if ( AnResFld2 <> nil ) and ( NewFpVal <> nil ) then:
                        Result := inherited DoValueToResData ( NewFpVal , AnResFld2 )
                else:
                    AnResFld . CreateError ( '' )

                AnResData := AnResData . SetDerefData
        finally:
            CurConv . ReleaseReference
            NewFpVal . ReleaseReference

    if inherited DoValueToResData ( AnFpValue , AnResData ) then:
        Result := True
    FInArray := WasInArray
    FInNonConvert := WasInNonConvert

end.
