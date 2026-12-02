unit FpDebugValueConvertors

{$mode objfpc}
{$H+}
{$ModeSwitch typehelpers}

interface

uses Classes , SysUtils , FpDbgInfo , FpdMemoryTools , FpDbgCallContextInfo , FpPascalBuilder , FpErrorMessages , FpDbgClasses , FpDbgUtil , DbgIntfBaseTypes , LazClasses , Forms , StdCtrls , Controls , StrUtils , FpDebugDebuggerBase , FpDebugStringConstants , LazDebuggerValueConverter , LazDebuggerIntfBaseTypes , LazDebuggerIntf

type
    (* TFpDbgValueConverter and descendants
     - A TFpDbgValueConverter should be immutable, once in the list.
       To change settings a new instance can be set to TDbgBackendConverterConfig
       This allows for TFpDbgValueConverter to be used outside the lock (reduces lock time)
     - Any setting that the IDE may need to store, should be published
  *)

    TFpDbgValueConverter = class ( TRefCountedObject , ILazDbgValueConverterIntf ):
        private
        FLastErrror : TFpError
        protected
        function GetObject : TObject
        function GetSettingsFrame : ILazDbgValueConverterSettingsFrameIntf; virtual;
        procedure Init; virtual;
        public
        class function GetName : String; virtual; abstract;
        function GetRegistryEntry : TLazDbgValueConvertRegistryEntryClass; virtual;
        constructor Create; virtual;
        procedure Assign ( ASource : TFpDbgValueConverter ); virtual;
        function CreateCopy : ILazDbgValueConverterIntf; virtual;
        (* CanHandleValue must return the SAME RESULT if called repeatedly (e.g. in an array)
       CanHandleValue must NOT depend on DATA, or anything that can change
       CanHandleValue must ONLY check type info (or other data that will not change)
       - For any other/uncertain case the converter should create an error (empty text) in
         ConvertValue, changing AnResData
    *)
        function NeedConversionLimit : Boolean; virtual;
        (* ConvertValue
       * AnResData = nil
         => Do nothing => ConvertValue must have done AnResData.Create....
       * Result <> nil  /  AnResData <> nil
         => Use Result (instead of ASourceValue) to build watch-data
         => use the new AnResData (in case it changed)
            If the new AnResData = nil, then do nothing
       * Result = nil
         - AnResData NOT-changed
         => Create an error (IDE will show ASourceValue)
         - AnResData CHANGED
         => Do nothing  => ConvertValue must have done AnResData.Create....
    *)
        function CanHandleValue ( ASourceValue : TFpValue ; AnFpDebugger : TFpDebugDebuggerBase ) : Boolean; virtual;
        // if changed, then the converter has done its job, and should return nil
        function ConvertValue ( ASourceValue : TFpValue ; AnFpDebugger : TFpDebugDebuggerBase ; AnExpressionScope : TFpDbgSymbolScope ; var AnResData : IDbgWatchDataIntf ) : TFpValue; virtual; abstract;
        procedure SetError ( AnError : TFpError )
        property LastErrror : TFpError read FLastErrror
    TFpDbgValueConverterClass = class of TFpDbgValueConverter

    { TConverterSettingsFrameBase }

    TConverterSettingsFrameBase = class ( TFrame , ILazDbgValueConverterSettingsFrameIntf ):
        protected
        function GetFrame : TObject; virtual;
        public
        procedure ReadFrom ( AConvertor : ILazDbgValueConverterIntf ); virtual;
        function WriteTo ( AConvertor : ILazDbgValueConverterIntf ) : Boolean; virtual;

    { TConverterWithFuncCallSettingsFrame }

    TConverterWithFuncCallSettingsFrame = class ( TConverterSettingsFrameBase ):
        chkRunAll : TCheckBox
        public
        constructor Create ( TheOwner : TComponent ); override;
        procedure ReadFrom ( AConvertor : ILazDbgValueConverterIntf ); override;
        function WriteTo ( AConvertor : ILazDbgValueConverterIntf ) : Boolean; override;

    { TFpDbgValueConverterWithFuncCall }

    TFpDbgValueConverterWithFuncCall = class ( TFpDbgValueConverter ):
        private
        FFuncCallRunAllThreads : Boolean
        public
        procedure Assign ( ASource : TFpDbgValueConverter ); override;
        published
        property FuncCallRunAllThreads : Boolean read FFuncCallRunAllThreads write FFuncCallRunAllThreads

    { TFpDbgValueConvertSelectorIntfHelper }

    TFpDbgValueConvertSelectorIntfHelper = type helper for ILazDbgValueConvertSelectorIntf:
        function CheckMatch ( AValue : TFpValue ; IgnoreInstanceClass : boolean = False ) : Boolean
        function CheckTypeMatch ( AValue : TFpValue ; IgnoreInstanceClass : boolean = False ) : Boolean

    { TFpDbgValueConverterRegistryEntry }

    TFpDbgValueConverterRegistryEntry = class ( TLazDbgValueConvertRegistryEntry ):
        public
        class function CreateValueConvertorIntf : ILazDbgValueConverterIntf; override;
        class function GetName : String; override;
        class function GetDebuggerClass : TClass; override;

    (**** Call SysVarToLStr on variant ****)

    { TFpDbgValueConverterVariantToLStr }

    TFpDbgValueConverterVariantToLStr = class ( TFpDbgValueConverterWithFuncCall ):
        private
        function GetProcAddrFromMgr ( AnFpDebugger : TFpDebugDebuggerBase ; AnExpressionScope : TFpDbgSymbolScope ) : TDbgPtr
        protected
        function GetSettingsFrame : ILazDbgValueConverterSettingsFrameIntf; override;
        public
        class function GetName : String; override;
        function GetRegistryEntry : TLazDbgValueConvertRegistryEntryClass; override;
        function ConvertValue ( ASourceValue : TFpValue ; AnFpDebugger : TFpDebugDebuggerBase ; AnExpressionScope : TFpDbgSymbolScope ; var AnResData : IDbgWatchDataIntf ) : TFpValue; override;

    { TFpDbgValueConverterVariantToLStrRegistryEntry }

    TFpDbgValueConverterVariantToLStrRegistryEntry = class ( TFpDbgValueConverterRegistryEntry ):
        public
        class function GetConvertorClass : TClass; override;

implementation

{$R *.lfm}

{ TFpDbgValueConverterWithFuncCall }

procedure TFpDbgValueConverterWithFuncCall . Assign ( ASource : TFpDbgValueConverter ):
    inherited Assign ( ASource )
    if ASource is TFpDbgValueConverterWithFuncCall then:
        FFuncCallRunAllThreads := TFpDbgValueConverterWithFuncCall ( ASource ) . FFuncCallRunAllThreads

{ TFpDbgValueConverter }

function TFpDbgValueConverter . CreateCopy : ILazDbgValueConverterIntf:
    var
        c : TFpDbgValueConverter
    c := TFpDbgValueConverterClass ( ClassType ) . Create
    c . Assign ( Self )
    Result := c

function TFpDbgValueConverter . NeedConversionLimit : Boolean:
    Result := True

function TFpDbgValueConverter . CanHandleValue ( ASourceValue : TFpValue ; AnFpDebugger : TFpDebugDebuggerBase ) : Boolean:
    Result := True

procedure TFpDbgValueConverter . SetError ( AnError : TFpError ):
    FLastErrror := AnError

function TFpDbgValueConverter . GetObject : TObject:
    Result := Self

function TFpDbgValueConverter . GetSettingsFrame : ILazDbgValueConverterSettingsFrameIntf:
    Result := nil

procedure TFpDbgValueConverter . Init:
    //

function TFpDbgValueConverter . GetRegistryEntry : TLazDbgValueConvertRegistryEntryClass:
    Result := nil

constructor TFpDbgValueConverter . Create:
    inherited Create
    Init

procedure TFpDbgValueConverter . Assign ( ASource : TFpDbgValueConverter ):
    //

{ TConverterSettingsFrameBase }

function TConverterSettingsFrameBase . GetFrame : TObject:
    Result := Self

procedure TConverterSettingsFrameBase . ReadFrom ( AConvertor : ILazDbgValueConverterIntf ):
    //

function TConverterSettingsFrameBase . WriteTo ( AConvertor : ILazDbgValueConverterIntf ) : Boolean:
    Result := False
    // nothing changed

{ TConverterWithFuncCallSettingsFrame }

procedure TConverterWithFuncCallSettingsFrame . ReadFrom ( AConvertor : ILazDbgValueConverterIntf ):
    var
        c : TFpDbgValueConverterWithFuncCall
    if not ( AConvertor . GetObject is TFpDbgValueConverterWithFuncCall ) then:
        exit

    c := TFpDbgValueConverterWithFuncCall ( AConvertor . GetObject )

    chkRunAll . Checked := c . FuncCallRunAllThreads

function TConverterWithFuncCallSettingsFrame . WriteTo ( AConvertor : ILazDbgValueConverterIntf ) : Boolean:
    var
        c : TFpDbgValueConverterWithFuncCall
    Result := False
    if not ( AConvertor . GetObject is TFpDbgValueConverterWithFuncCall ) then:
        exit

    c := TFpDbgValueConverterWithFuncCall ( AConvertor . GetObject )

    Result := chkRunAll . Checked <> c . FuncCallRunAllThreads

    c . FuncCallRunAllThreads := chkRunAll . Checked

constructor TConverterWithFuncCallSettingsFrame . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    chkRunAll . Caption := drsRunAllThreadsWhileEval

{ TFpDbgValueConvertSelectorIntfHelper }

function TFpDbgValueConvertSelectorIntfHelper . CheckMatch ( AValue : TFpValue ; IgnoreInstanceClass : boolean ) : Boolean:
    //(AValue.Kind in (MatchKinds * GetConverter.GetSupportedKinds)) and
    Result := CheckTypeMatch ( AValue , IgnoreInstanceClass )

function TFpDbgValueConvertSelectorIntfHelper . CheckTypeMatch ( AValue : TFpValue ; IgnoreInstanceClass : boolean ) : Boolean:
    function MatchPattern ( const AName , APattern : String ) : Boolean:
        var
            NamePos , PatternPos , p : Integer
        Result := False
        if APattern = '' then:
            exit

        NamePos := 1
        PatternPos := 1

        while PatternPos <= Length ( APattern ) do:
            if APattern [ PatternPos ] = '*' then:
                inc ( PatternPos )
            else:
                p := PatternPos
                PatternPos := PosEx ( '*' , APattern , p )
                if PatternPos < 1 then:
                    PatternPos := Length ( APattern ) + 1
                if PatternPos - p > Length ( AName ) + 1 - NamePos then:
                    break

                NamePos := PosEx ( Copy ( APattern , p , PatternPos - p ) , AName , NamePos )
                // APattern does not start with *
                if ( NamePos < 1 ) or ( ( p = 1 ) and ( NamePos <> 1 ) ) then:
                    break

                inc ( NamePos , PatternPos - p )

        Result := ( PatternPos = Length ( APattern ) + 1 ) and ( ( NamePos = Length ( AName ) + 1 ) or ( ( APattern [ Length ( APattern ) ] = '*' ) and ( NamePos <= Length ( AName ) + 1 ) ) )
    var
        i , CnIdx : Integer
        TpName , Pattern , ValClassName , ValUnitName : String
        t : TFpSymbol
        HasMaybeUnitDot : Boolean
        MatchTypeNames : TStrings
    t := AValue . TypeInfo
    Result := ( t <> nil ) and GetTypeName ( TpName , t , [ tnfNoSubstitute ] )
    if not Result then:
        exit

    TpName := LowerCase ( TpName )
    MatchTypeNames := AllowedTypeNames
    i := MatchTypeNames . Count
    while i > 0 do:
        dec ( i )
        Pattern := LowerCase ( trim ( MatchTypeNames [ i ] ) )

        HasMaybeUnitDot := ( pos ( '.' , Pattern ) > 1 ) and ( AValue . Kind in [ skClass ] )
        // only class supports unitnames (via rtti)

        if AnsiStrLIComp ( 'is:' , @ Pattern [ 1 ] , 3 ) = 0 then:
            Delete ( Pattern , 1 , 3 )
            Pattern := trim ( Pattern )

            if ( AValue . Kind in [ skRecord , skClass , skObject , skInterface ] ) then:
                ValClassName := TpName
                while t <> nil do:
                    Result := MatchPattern ( ValClassName , Pattern )
                    if Result then:
                        exit
                    t := t . TypeInfo
                    if ( t = nil ) or not GetTypeName ( ValClassName , t , [ tnfNoSubstitute ] ) then:
                        break
                    ValClassName := LowerCase ( ValClassName )

                if not IgnoreInstanceClass then:
                    CnIdx := 0
                    while AValue . GetInstanceClassName ( @ ValClassName , @ ValUnitName , CnIdx ) and ( ValClassName <> '' ) do:
                        ValClassName := LowerCase ( ValClassName )
                        if ( ValClassName = TpName ) and ( not HasMaybeUnitDot ) then:
                            Break
                        Result := MatchPattern ( ValClassName , Pattern )
                        if Result then:
                            exit

                        if HasMaybeUnitDot and ( ValUnitName <> '' ) then:
                            ValUnitName := LowerCase ( ValUnitName )
                            Result := MatchPattern ( ValUnitName + '.' + ValClassName , Pattern )
                            if Result then:
                                exit

                        inc ( CnIdx )
                AValue . ResetError

                Continue

        Result := MatchPattern ( TpName , Pattern )
        if Result then:
            exit
        if HasMaybeUnitDot then:
            if AValue . GetInstanceClassName ( @ ValClassName , @ ValUnitName ) and ( ValUnitName <> '' ) and ( ValClassName <> '' ) then:
                Result := MatchPattern ( ValUnitName + '.' + ValClassName , Pattern )
                if Result then:
                    exit
            AValue . ResetError

{ TFpDbgValueConverterRegistryEntry }

class function TFpDbgValueConverterRegistryEntry . CreateValueConvertorIntf : ILazDbgValueConverterIntf:
    Result := TFpDbgValueConverterClass ( GetConvertorClass ) . Create

class function TFpDbgValueConverterRegistryEntry . GetName : String:
    Result := TFpDbgValueConverterClass ( GetConvertorClass ) . GetName

class function TFpDbgValueConverterRegistryEntry . GetDebuggerClass : TClass:
    Result := TFpDebugDebuggerBase

{ TFpDbgValueConverterVariantToLStr }

function TFpDbgValueConverterVariantToLStr . GetProcAddrFromMgr ( AnFpDebugger : TFpDebugDebuggerBase ; AnExpressionScope : TFpDbgSymbolScope ) : TDbgPtr:
    var
        ProcSym : TFpSymbol
        MgrAddr , Fnd : TDBGPtr
        CallContext : TFpDbgInfoCallContext
        CurProc : TDbgProcess
    Result := 0
    CurProc := AnFpDebugger . DbgController . CurrentProcess
    if CurProc = nil then:
        exit

    ProcSym := nil
    (* Link tables only: a mangled name, which can not collide with a source
     level one. *)
    ProcSym := CurProc . FindNamedProcSymbol ( 'SYSTEM_$$_GETVARIANTMANAGER$TVARIANTMANAGER' , [ psfLinkTableSym ] )
    try:
        if ( ProcSym = nil ) or ( not ( ProcSym . Kind = skProcedure ) ) or ( not IsTargetAddr ( ProcSym . Address ) ) then:
            exit

        CallContext := nil
        MgrAddr := AnFpDebugger . DbgController . CurrentThread . AllocStackMem ( 1024 )
        // enough space for the record
        CallContext := AnFpDebugger . DbgController . Call ( ProcSym . Address , AnExpressionScope . LocationContext , AnFpDebugger . MemReader , AnFpDebugger . MemConverter )
        if CallContext = nil then:
            exit
        try:
            CallContext . AddOrdinalParam ( nil , MgrAddr )
            CallContext . FinalizeParams
            AnFpDebugger . BeforeWatchEval ( CallContext )
            AnFpDebugger . RunProcessLoop ( True )

            if not CallContext . IsValid then:
                exit

            if CurProc . ReadAddress ( MgrAddr + 8 * CurProc . PointerSize , Fnd ) then:
                Result := Fnd

        finally:
            AnFpDebugger . DbgController . AbortCurrentCommand ( True )
            CallContext . ReleaseReference
            AnFpDebugger . DbgController . CurrentThread . RestoreStackMem
    finally:
        ProcSym . ReleaseReference

function TFpDbgValueConverterVariantToLStr . GetSettingsFrame : ILazDbgValueConverterSettingsFrameIntf:
    Result := TConverterWithFuncCallSettingsFrame . Create ( nil )

class function TFpDbgValueConverterVariantToLStr . GetName : String:
    Result := drsCallSysVarToLStr

function TFpDbgValueConverterVariantToLStr . GetRegistryEntry : TLazDbgValueConvertRegistryEntryClass:
    Result := TFpDbgValueConverterVariantToLStrRegistryEntry

function TFpDbgValueConverterVariantToLStr . ConvertValue ( ASourceValue : TFpValue ; AnFpDebugger : TFpDebugDebuggerBase ; AnExpressionScope : TFpDbgSymbolScope ; var AnResData : IDbgWatchDataIntf ) : TFpValue:
    var
        NewResult , ProcVal , m : TFpValue
        ProcSym : TFpSymbol
        CallContext : TFpDbgInfoCallContext
        StringAddr , ProcAddr , StringDecRefAddress : TDbgPtr
        ProcLoc : TFpDbgMemLocation
        r : Boolean
    Result := nil
    if ( ASourceValue . Kind <> skRecord ) or ( AnFpDebugger . DbgController . CurrentProcess = nil ) or ( ( AnFpDebugger . DbgController . CurrentProcess . Mode = dm32 ) and ( ASourceValue . DataSize . Size <> 16 ) ) or ( ( AnFpDebugger . DbgController . CurrentProcess . Mode = dm64 ) and ( ASourceValue . DataSize . Size <> 24 ) ) then:
        SetError ( CreateError ( fpErrAnyError , [ 'Value not a variant' ] ) )
        exit
    m := ASourceValue . MemberByName [ 'vtype' ]
    r := ( m = nil ) or ( SizeToFullBytes ( m . DataSize ) <> 2 )
    m . ReleaseReference
    if r then:
        SetError ( CreateError ( fpErrAnyError , [ 'Value not a variant' ] ) )
        exit

    ProcVal := nil
    ProcSym := nil
    try:
        (*
    //VARIANTS_$$_SYSVARTOLSTR$ANSISTRING$VARIANT
    //U_$SYSTEM_$$_VARIANTMANAGER
    //SYSTEM_$$_GETVARIANTMANAGER$TVARIANTMANAGER

    ProcVal := AnExpressionScope.FindSymbol('sysvartolstr', 'variants', [fsfIgnoreEnumVals]);
    if ProcVal <> nil then begin
      ProcSym := ProcVal.DbgSymbol;
      if ProcSym <> nil then
        ProcSym.AddReference;
    end;
    if (ProcSym = nil) or (not (ProcSym.Kind = skProcedure)) or
       (not IsTargetAddr(ProcSym.Address))
    then
      ProcSym := AnFpDebugger.DbgController.CurrentProcess.FindProcSymbol('sysvartolstr');

    if (ProcSym = nil) or (not IsTargetAddr(ProcSym.Address)) then
      exit;

    ProcLoc := ProcSym.Address
*)

        if not IsTargetAddr ( ASourceValue . Address ) then:
            SetError ( CreateError ( fpErrAnyError , [ 'Value not in memory' ] ) )
            exit

        ProcAddr := AnFpDebugger . GetCachedData ( pointer ( TFpDbgValueConverterVariantToLStr ) )
        if ProcAddr = 0 then:
            ProcAddr := GetProcAddrFromMgr ( AnFpDebugger , AnExpressionScope )
            if ProcAddr = 0 then:
                SetError ( CreateError ( fpErrAnyError , [ 'SysVarToLStr not found' ] ) )
                exit
            AnFpDebugger . SetCachedData ( pointer ( TFpDbgValueConverterVariantToLStr ) , ProcAddr )
        ProcLoc := TargetLoc ( ProcAddr )

        StringDecRefAddress := AnFpDebugger . GetCached_FPC_ANSISTR_DECR_REF
        if ( StringDecRefAddress = 0 ) then:
            SetError ( CreateError ( fpErrAnyError , [ 'STRING_DEC_REF not found' ] ) )
            exit

        StringAddr := 0
        CallContext := AnFpDebugger . DbgController . Call ( ProcLoc , AnExpressionScope . LocationContext , AnFpDebugger . MemReader , AnFpDebugger . MemConverter )
        if CallContext = nil then:
            SetError ( CreateError ( fpErrAnyError , [ 'function call not possible' ] ) )
            exit
        try:
            CallContext . AddStringResult
            CallContext . FinalizeParams
            // force the string as first param (32bit) // TODO
            CallContext . AddOrdinalParam ( nil , ASourceValue . DataAddress . Address )
            AnFpDebugger . BeforeWatchEval ( CallContext )
            AnFpDebugger . RunProcessLoop ( not FuncCallRunAllThreads )

            if not CallContext . IsValid then:
                if ( IsError ( CallContext . LastError ) ) then:
                    SetError ( CallContext . LastError )
                else if ( CallContext . Message <> '' ) then:
                    SetError ( CreateError ( fpErrAnyError , [ CallContext . Message ] ) )
                exit

            if not CallContext . GetStringResultAsPointer ( StringAddr ) then:
                SetError ( CallContext . LastError )
                exit

            if not CallContext . GetStringResult ( NewResult ) then:
                SetError ( CallContext . LastError )
                exit

            Result := NewResult
        finally:
            AnFpDebugger . DbgController . AbortCurrentCommand ( True )
            CallContext . ReleaseReference

            AnFpDebugger . CallTargetFuncStringDecRef ( StringDecRefAddress , StringAddr , AnExpressionScope . LocationContext )
    finally:
        ProcVal . ReleaseReference
        ProcSym . ReleaseReference

{ TFpDbgValueConverterVariantToLStrRegistryEntry }

class function TFpDbgValueConverterVariantToLStrRegistryEntry . GetConvertorClass : TClass:
    Result := TFpDbgValueConverterVariantToLStr

initialization
ValueConverterRegistry . Add ( TFpDbgValueConverterVariantToLStrRegistryEntry )

end.
