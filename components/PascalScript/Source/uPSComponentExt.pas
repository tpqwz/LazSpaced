{
@abstract(Component wrapper for IFPS3 compiler and executer)
A component wrapper for IFPS3, including debugging support.

}
{$I PascalScript.inc}

unit uPSComponentExt

interface

uses {$IFNDEF LINUX} Windows , {$ENDIF} SysUtils , Classes , uPSRuntime , uPSDebugger , uPSUtils , uPSComponent , contnrs , uPSCompiler , uPSC_dll , uPSR_dll , uPSPreProcessor , typInfo

const
    {alias to @link(ifps3.cdRegister)}
    cdRegister = uPSRuntime . cdRegister
    {alias to @link(ifps3.cdPascal)}
    cdPascal = uPSRuntime . cdPascal
    { alias to ifps3.cdCdecl }
    CdCdecl = uPSRuntime . CdCdecl
    {alias to @link(ifps3.cdStdcall)}
    CdStdCall = uPSRuntime . CdStdCall

type
    {Alias to @link(ifps3.TPSCallingConvention)}
    TDelphiCallingConvention = uPSRuntime . TPSCallingConvention
    {Alias to @link(ifps3.TPSRuntimeClassImporter)}
    TPSRuntimeClassImporter = uPSRuntime . TPSRuntimeClassImporter

    TPSScriptExtension = class

    {Base class for all plugins for the component}
    TPSOnCompCleanup = Function ( Sender : TObject ; aComp : TPSPascalCompiler ) : Boolean of object
    TPSOnInsertProcedure = Procedure ( Sender : TObject ; aProc : tbtstring ; OnTop : Boolean ) of object
    TPSOnException = procedure ( Sender : TPSExec ; ExError : TPSError ; const ExParam : tbtstring ; ExObject : TObject ; ProcNo , Position : Cardinal ) of object

    TMethodList = class
    TProcObj = Class:
        private
        FName : tbtstring
        fOwner : TMethodList
        procedure SetName ( const Value : tbtstring )
        public
        ProcType : TStringList
        Method : TMethod
        constructor create ( aOwner : TMethodList )
        destructor Destroy; override;
        property Name : tbtstring read FName write SetName

    TMethodObj = Class:
        Instance : TPersistent
        PropName : tbtstring
        ProcName : tbtstring

    TMethodList = class:
        private
        fOwner : TPSScriptExtension
        fProcList : TObjectList
        fEventList : TObjectList
        function GetObject ( Index : Integer ) : TMethodObj; virtual;
        function GetProcObj ( Index : Integer ) : TProcObj
        function GetMethodName ( Instance : TObject ; PropName : tbtstring ) : tbtstring
        procedure SetMethodName ( Instance : TObject ; PropName : tbtstring ; const Value : tbtstring )
        procedure CreateProc ( ProcName : tbtstring ; aPropType : TTypeData )
        public
        constructor create ( aOwner : TPSScriptExtension )
        destructor Destroy; override;
        function methodIndexOf ( Instance : TObject ; PropName : tbtstring ) : Integer
        Function ProcIndexOf ( Name : tbtstring ) : Integer
        Procedure ListEventsName ( EventType : tbtstring ; List : TStrings )

        Procedure AddProcedure ( ProcName , ProcType : tbtstring )
        procedure InsertMethod ( NewProc : tbtstring ; OnTop : Boolean = false )

        Procedure FillMethods
        procedure ClearProcList
        Procedure ClearAll
        function ProcCount : Integer
        Function MethodCount : Integer
        property Procs [ Index : Integer ] : TProcObj read GetProcObj
        property Methods [ Index : Integer ] : TMethodObj read GetObject
        property ProcName [ Instance : TObject ; PropName : tbtstring ] : tbtstring read GetMethodName write SetMethodName

    TPSScriptExtension = class ( TPSScriptDebugger ):
        private
        FOnBeforeCleanUp : TPSOnCompCleanup
        FMethodList : TMethodList
        FOnInsertMethod : TPSOnInsertProcedure
        FNeedCompiling : Boolean
        FOnScriptChance : TNotifyEvent
        FOnException : TPSOnException

        fItems , fInserts : TStrings
        fScriptPos : Cardinal
        fObjectNest : tbtstring

        Procedure GetCodeProps
        function GetProcName ( Instance : TObject ; PropName : tbtstring ) : tbtstring
        procedure SetProcName ( Instance : TObject ; PropName : tbtstring ; const Value : tbtstring )

        protected
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        procedure DoVerifyProc ( Sender : TPSScript ; Proc : TPSInternalProcedure ; const Decl : tbtstring ; var Error : Boolean ); reintroduce;
        Function DoBeforeCleanup ( Sender : TObject ; aComp : TPSPascalCompiler ) : Boolean
        procedure DoScriptChance ( sender : TObject )

        public
        {Create an instance of the CompExec component}
        {Destroy the CompExec component}
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        function Compile : Boolean; Override;
        { Create a list of all var's, const's, Type's and functions }
        function Execute : Boolean; Override;
        Procedure GetValueDefs ( aItems , aInserts : TStrings ; Const aObjectNest : tbtstring = '' ; aScriptPos : Integer = 0 )

        {Compile the source only when the source is modified}
        procedure CompileIfNeeded
        {Is the source modified}
        Property NeedCompiling : Boolean read FNeedCompiling

        {Fills all function in the script to there connected Events.
     This is called automatic after a succesfull Compilition}
        Procedure FillMethods

        {Removes all events from the Objects Fills all function in the script to there connected Events.
     This function is automatic called before a Compilition}
        procedure ClearProcList
        Procedure RemoveObjEvents ( Obj : TObject )

        {This property helps you set the events that must becalled from within the script
     Instance is the object where the Propname must be set.
     You need te create the function yopur self in the script.
     When the new Procname dose not exists in the script, it is automatic created for you.}
        property ProcName [ Instance : TObject ; PropName : tbtstring ] : tbtstring read GetProcName write SetProcName
        property MethodList : TMethodList read FMethodList

        published

        property OnBeforeCleanUp : TPSOnCompCleanup read FOnBeforeCleanUp write FOnBeforeCleanUp
        //<NVDS>
        property OnInsertMethod : TPSOnInsertProcedure read FOnInsertMethod write FOnInsertMethod
        Property OnScriptChance : TNotifyEvent read FOnScriptChance write fOnScriptChance
        property OnException : TPSOnException read FOnException write FOnException

implementation

resourcestring
    sMissingEndStatment = 'Missing some ''End'' statments'

function CompExportCheck ( Sender : TPSPascalCompiler ; Proc : TPSInternalProcedure ; const ProcDecl : tbtstring ) : Boolean:
    TPSScriptExtension ( Sender . ID ) . DoVerifyProc ( Sender . Id , Proc , ProcDecl , Result )
    Result := not Result

Function BeforeCleanup ( Sender : TPSPascalCompiler ) : Boolean:
    result := TPSScriptExtension ( Sender . ID ) . DoBeforeCleanUp ( Sender . ID , Sender )

procedure CEException ( Sender : TPSExec ; ExError : TIFError ; const ExParam : tbtstring ; ExObject : TObject ; ProcNo , Position : Cardinal ):
    if @ TPSScriptExtension ( Sender . ID ) . FOnException <> nil then:
        TPSScriptExtension ( Sender . ID ) . FOnException ( Sender , ExError , ExParam , ExObject , ProcNo , Position )

{ TPSScriptExtension }

function TPSScriptExtension . Compile : Boolean:
    ClearProcList

    result := inherited Compile
    if result then:
        FillMethods

    FNeedCompiling := not result

constructor TPSScriptExtension . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    Comp . OnBeforeCleanup := BeforeCleanup
    Comp . OnExportCheck := CompExportCheck
    Exec . OnException := CEException

    TStringList ( script ) . OnChange := DoScriptChance
    FMethodList := TMethodList . create ( Self )
    FNeedCompiling := True

destructor TPSScriptExtension . Destroy:
    FMethodList . Free
    FMethodList := nil
    inherited Destroy

procedure TPSScriptExtension . DoVerifyProc ( Sender : TPSScript ; Proc : TPSInternalProcedure ; const Decl : tbtstring ; var Error : Boolean ):
    var
        {,m,p}
        n : Integer
        tstType : TPSProceduralType
    Error := False
    for n := 0 to sender . comp . GetTypeCount - 1 do:
        If comp . GetType ( n ) is TPSProceduralType then:
            tstType := comp . GetType ( n ) as TPSProceduralType
            If tstType . ProcDef . Same ( Proc . Decl ) then:
                MethodList . addprocedure ( Proc . OriginalName , tstType . Name )
                //        Proc. aExport := etExportDecl;
    if assigned ( OnVerifyProc ) then:
        onVerifyProc ( Sender , Proc , Decl , Error )

type
    TMyPascalCompiler = class ( TPSPascalCompiler )
const
    sIFPSParameterMode : array [ pmIn .. pmInOut ] of tbtstring = ( '' , '\style{+B}out\style{-B} ' , '\style{+B}Var\style{-B} ' )

Procedure TPSScriptExtension . GetCodeProps:

    Function existsItem ( aName : tbtstring ) : Boolean:
        result := FInserts . indexof ( aName ) <> - 1

    Procedure addListItem ( aType , aName : tbtstring ; aDef : tbtstring = '' ):
        var
            x : LongInt
        If not ( ( aName = '' ) or ( aName [ 1 ] = '!' ) ) then:
            x := FInserts . Add ( aName )
            fItems . Insert ( x , format ( '%s \column{}\style{+B}%s\style{-B} %s' , [ aType , aName , aDef ] ) )

    procedure Getdecl ( decl : TPSParametersDecl ; var T , v : tbtstring ):
        var
            m : Integer
        v := ''
        for m := 0 to Decl . ParamCount - 1 do:
            v := V + ';' + sIFPSParameterMode [ Decl . Params [ m ] . Mode ] + Decl . Params [ m ] . OrgName
            if Decl . Params [ m ] . aType <> nil then:
                v := v + ':' + Decl . Params [ m ] . aType . OriginalName
        delete ( v , 1 , 1 )
        If v <> '' then:
            v := '(' + v + ')'
        if Decl . Result <> nil then:
            v := v + ':' + Decl . Result . OriginalName
            t := 'Function'
        else:
            t := 'Procedure'

    Function getTypeDef ( xr : TPSType ; aZoek : tbtstring = '' ) : Boolean; forward;
    Function getClassDef ( xc : TPSCompileTimeClass ; aZoek : tbtstring = '' ) : Boolean:
        var
            Show : Boolean
            Zoek , bZoek : tbtstring
            tci : TPSDelphiClassItem
            n : Integer
            T , v : tbtstring

        Show := aZoek = ''
        Zoek := aZoek
        If Pos ( '.' , aZoek ) > 0 then:
            Zoek := copy ( aZoek , 1 , Pos ( '.' , aZoek ) - 1 )
            bZoek := copy ( aZoek , Pos ( '.' , aZoek ) + 1 , 999 )
        else:
            bZoek := ''

        result := ( xc <> nil ) and Show
        if XC <> nil then:
            For n := 0 to xc . Count - 1 do:
                tci := xc . Items [ n ]
                If ( tci = nil ) or existsItem ( tci . OrgName ) then:
                    continue
                if tci is TPSDelphiClassItemConstructor then:
                    Getdecl ( tci . decl , T , V )
                    If Show then:
                        addListItem ( 'constructor' , tci . OrgName , v )
                else if tci is TPSDelphiClassItemMethod then:
                    If Show then:
                        Getdecl ( tci . decl , T , V )
                        addListItem ( T , tci . OrgName , v )
                    else if ( tci . decl . Result <> nil ) and ( tci . Name = Zoek ) then:
                        result := getTypeDef ( tci . decl . Result , bZoek )
                else if tci is TPSDelphiClassItemProperty then:
                    If Show then:
                        t := ''
                        If tci . Decl . Result <> nil then:
                            t := ': ' + tci . Decl . Result . OriginalName
                        addListItem ( 'Property' , tci . OrgName , t )
                    else if ( tci . decl . Result <> nil ) and ( tci . Name = Zoek ) then:
                        result := getTypeDef ( tci . decl . Result , bZoek )
                If result and not show then:
                    exit
            result := getClassDef ( XC . ClassInheritsFrom , aZoek ) or result

    Function getTypeDef ( xr : TPSType ; aZoek : tbtstring = '' ) : Boolean:
        var
            Show : Boolean
            Zoek : tbtstring
            xri : PIFPSRecordFieldTypeDef
            n : Integer
        Show := aZoek = ''
        result := ( xr <> nil ) and Show
        if xr <> nil then:
            If xr is TPSRecordType then:
                Zoek := aZoek
                If Pos ( '.' , aZoek ) > 0 then:
                    Zoek := copy ( aZoek , 1 , Pos ( '.' , aZoek ) - 1 )
                    aZoek := copy ( aZoek , Pos ( '.' , aZoek ) + 1 , 999 )
                else:
                    aZoek := ''
                for n := 0 to ( xr as TPSRecordType ) . RecValCount - 1 do:
                    xri := ( xr as TPSRecordType ) . RecVal ( n )
                    If Show then:
                        addListItem ( 'var' , xri . FieldOrgName , xri . aType . OriginalName )
                    else if ( xri . aType <> nil ) and ( xri . FieldName = Zoek ) then:
                        result := getTypeDef ( xri . aType , aZoek )
            else if ( xr is TPSClassType ) then:
                result := getClassDef ( ( xr as TPSClassType ) . Cl , aZoek )
            else:
                result := False

    Function FindVarProc ( aVarName : tbtstring ; aZoek : tbtstring = '' ) : Boolean:
        var
            //    cv   : tbtstring;
            hh , h , i : Longint
            proc : TPSProcedure
            ip : TPSInternalProcedure
            ipv : PIFPSProcVar
            ipp : TPSParameterDecl
            //    t    : tbtstring;
        Hh := MakeHash ( aVarName )
        result := False
        If FScriptPos = 0 then:
            exit
        for i := Comp . GetProcCount - 1 downto 0 do:
            Proc := Comp . GetProc ( i )
            If ( Proc . ClassType = TPSInternalProcedure ) and ( ( Proc as TPSInternalProcedure ) . DeclarePos < FScriptPos ) then:
                ip := Proc as TPSInternalProcedure
                for h := 0 to ip . ProcVars . Count - 1 do:
                    ipv := PIFPSProcVar ( ip . ProcVars [ h ] )
                    If aVarName = '' then:
                        addListItem ( 'var' , ipv . OrgName , ': ' + ipv . AType . OriginalName )
                    else if ( ipv . NameHash = HH ) and ( ipv . Name = aVarName ) then:
                        result := getTypeDef ( ipv . aType , aZoek )
                        exit
                for h := 0 to ip . Decl . ParamCount - 1 do:
                    ipp := TPSParameterDecl ( ip . Decl . Params [ h ] )
                    If aVarName = '' then:
                        addListItem ( 'var' , ipp . OrgName , ': ' + ipp . aType . OriginalName )
                    {(ipp.Hash = HH) and}
                    else if ( ipp . Name = aVarName ) then:
                        result := getTypeDef ( ipp . aType , aZoek )
                        exit

    Function FindVarFunctType ( aProcName : tbtstring ) : Boolean:
        var
            cv : tbtstring
            h , i : Longint
            proc : TPSProcedure
            xr : TPSRegProc
            //    t  : tbtstring;
        cv := aProcName
        If Pos ( '.' , aProcName ) > 0 then:
            cv := copy ( aProcName , 1 , Pos ( '.' , aProcName ) - 1 )
            aProcName := copy ( aProcName , Pos ( '.' , aProcName ) + 1 , 999 )
        else:
            aProcName := ''
        H := MakeHash ( Cv )
        //    Result := False;
        for i := 0 to Comp . GetVarCount - 1 do:
            if ( Comp . GetVar ( I ) . NameHash = H ) and ( Comp . GetVar ( I ) . Name = CV ) then:
                Result := getTypeDef ( Comp . GetVar ( I ) . aType , aProcName )
                Exit
        for i := 0 to Comp . GetTypeCount - 1 do:
            if ( Comp . GetType ( I ) . NameHash = H ) and ( Comp . GetType ( I ) . Name = CV ) then:
                Result := getTypeDef ( Comp . GetType ( I ) , aProcName )
                Exit
        result := FindVarProc ( cv , aProcName )
        If result then:
            exit
        for i := 0 to Comp . GetProcCount - 1 do:
            Proc := Comp . GetProc ( i )
            If Proc . ClassType = TPSInternalProcedure then:
                if ( ( Proc as TPSInternalProcedure ) . NameHash = H ) and ( ( Proc as TPSInternalProcedure ) . Name = CV ) then:
                    Result := getTypeDef ( ( Proc as TPSInternalProcedure ) . Decl . Result , aProcName )
                    exit
        with TMyPascalCompiler ( Comp ) do:
            for i := 0 to FRegProcs . Count - 1 do:
                xr := FRegProcs [ i ]
                if ( xr . NameHash = H ) and ( xr . Name = CV ) then:
                    result := getTypeDef ( xr . Decl . Result , aProcName )
                    exit

    var
        n : Integer
        s , t , v : tbtstring
        proc : TPSProcedure
        xr : TPSRegProc

    If ( fItems = nil ) or ( fInserts = Nil ) then:
        exit
    fItems . BeginUpdate
    fInserts . BeginUpdate
    tStringList ( fInserts ) . Sorted := true
    tStringList ( fInserts ) . Duplicates := dupAccept
    try:
        fInserts . Clear
        fItems . Clear

        If ( FObjectNest <> '' ) then:
            FindVarFunctType ( FastUpperCase ( FObjectNest ) )
            exit

        for n := 0 to Comp . GetTypeCount - 1 do:
            addListItem ( 'Type' , Comp . GetType ( n ) . OriginalName )
        for n := 0 to Comp . GetVarCount - 1 do:
            addListItem ( 'var' , Comp . GetVar ( n ) . OrgName , ': ' + Comp . Getvar ( n ) . aType . OriginalName )
        with TMyPascalCompiler ( Comp ) do:
            for n := 0 to FConstants . Count - 1 do:
                addListItem ( 'const' , TPSConstant ( FConstants [ n ] ) . OrgName )
            for n := 0 to FRegProcs . Count - 1 do:
                xr := FRegProcs [ n ]
                Getdecl ( xr . decl , T , v )
                addListItem ( t , xr . OrgName , v )
        FindVarProc ( '' )
        for n := 0 to Comp . GetProcCount - 1 do:
            s := ''
            proc := Comp . GetProc ( n )
            If Proc . ClassType = TPSInternalProcedure then:
                s := ( Proc as TPSInternalProcedure ) . OriginalName
                Getdecl ( ( Proc as TPSInternalProcedure ) . decl , T , v )
            If s <> '' then:
                addListItem ( t , s , v )
    finally:
        fInserts . EndUpdate
        fItems . EndUpdate

procedure TPSScriptExtension . GetValueDefs ( aItems , aInserts : TStrings ; const aObjectNest : tbtstring ; aScriptPos : Integer ):
    fItems := aItems
    fInserts := aInserts
    FScriptPos := aScriptPos
    fObjectNest := aObjectNest
    try:
        compile
    finally:
        fItems := Nil
        fInserts := Nil
        FScriptPos := 0
        fObjectNest := ''

function TPSScriptExtension . DoBeforeCleanup ( Sender : TObject ; aComp : TPSPascalCompiler ) : Boolean:
    result := true
    If fItems <> nil then:
        GetCodeProps
    If @ FOnBeforeCleanUp <> nil then:
        result := FOnBeforeCleanUp ( Sender , aComp )

function TPSScriptExtension . Execute : Boolean:
    CompileIfNeeded
    MethodList . FillMethods
    result := inherited Execute

procedure TPSScriptExtension . DoScriptChance ( sender : TObject ):
    FNeedCompiling := True
    self . ClearProcList
    If @ FOnScriptChance <> NIL then:
        FOnScriptChance ( sender )

procedure TPSScriptExtension . CompileIfNeeded:
    if FNeedCompiling then:
        Compile

procedure TPSScriptExtension . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited
    If Operation = opRemove then:
        if MethodList <> nil then:
            MethodList . SetMethodName ( aComponent , '' , '' )

function TPSScriptExtension . GetProcName ( Instance : TObject ; PropName : tbtstring ) : tbtstring:
    Result := MethodList . ProcName [ Instance , Propname ]

procedure TPSScriptExtension . SetProcName ( Instance : TObject ; PropName : tbtstring ; const Value : tbtstring ):
    MethodList . ProcName [ Instance , Propname ] := Value

procedure TPSScriptExtension . ClearProcList:
    MethodList . ClearProcList

procedure TPSScriptExtension . RemoveObjEvents ( Obj : TObject ):
    MethodList . SetMethodName ( Obj , '' , '' )

procedure TPSScriptExtension . FillMethods:
    MethodList . FillMethods

{ TMethodList }

procedure TMethodList . AddProcedure ( ProcName , ProcType : tbtstring ):
    var
        po : TProcObj
        x , y : Integer

    ProcType := Uppercase ( ProcType )
    x := ProcIndexOf ( ProcName )
    if x <> - 1 then:
        y := Procs [ x ] . ProcType . IndexOf ( ProcType )
        If y = - 1 then:
            TProcObj ( fProcList . Items [ x ] ) . ProcType . add ( ProcType )
    else:
        po := TProcObj . create ( self )
        po . Name := ProcName
        po . ProcType . add ( ProcType )
        fProcList . add ( po )

procedure TMethodList . ClearProcList:
    fProcList . Clear

constructor TMethodList . create ( aOwner : TPSScriptExtension ):
    inherited create
    fOwner := aOwner
    fProcList := TObjectList . create ( true )
    fEventList := TObjectList . create ( true )

procedure TMethodList . CreateProc ( ProcName : tbtstring ; aPropType : TTypeData ):
    var
        newProc : tbtstring
        P : PByte
        i : Integer
        pf : TParamFlags

        {$IFDEF FPC}
        // mh: TParamFlags(P^) doesn't compile in FPC, this function will "fix" it.
        // yes it's ugly, but I don't know an other way to fix it
    function GetParamFlags ( P : Byte ) : TParamFlags:
        result := [ ]
        if ( Ord ( pfVar ) and P <> 0 ) then:
            Include ( result , pfVar )
        if ( Ord ( pfConst ) and P <> 0 ) then:
            Include ( result , pfConst )
        if ( Ord ( pfArray ) and P <> 0 ) then:
            Include ( result , pfArray )
        if ( Ord ( pfAddress ) and P <> 0 ) then:
            Include ( result , pfAddress )
        if ( Ord ( pfReference ) and P <> 0 ) then:
            Include ( result , pfReference )
        if ( Ord ( pfOut ) and P <> 0 ) then:
            Include ( result , pfOut )
    {$ENDIF}

    WITH aPropType do:
        if MethodKind = mkProcedure then:
            NewProc := 'procedure '
        else:
            NewProc := 'function '
        NewProc := NewProc + ProcName + '('
        P := PByte ( @ ParamList )
        for i := 0 to Pred ( ParamCount ) do:
            {$IFDEF FPC}
            pf := GetParamFlags ( P ^ )
            {$ELSE}
            pf := TParamFlags ( P ^ )
            {$ENDIF}
            if pfVar in pf then:
                NewProc := NewProc + 'var '
            if pfConst in pf then:
                NewProc := NewProc + 'const '
            Inc ( P )
            NewProc := NewProc + PShortString ( P ) ^ + ' : '
            Inc ( P , Succ ( P ^ ) )
            if pfArray in pf then:
                NewProc := NewProc + 'array of '
            NewProc := NewProc + PShortString ( P ) ^
            Inc ( P , Succ ( P ^ ) )
            If i < Pred ( ParamCount ) then:
                NewProc := NewProc + '; '
        NewProc := NewProc + ')'
        if ( MethodKind = mkFunction ) then:
            NewProc := NewProc + ':' + PShortString ( P ) ^
        NewProc := NewProc + ';'^m^j + 'Begin'^m^j^m^j + 'End;'^m^j
        If @ fowner . FOnInsertMethod <> nil then:
            fowner . FOnInsertMethod ( fOwner , NewProc , false )
        else:
            InsertMethod ( NewProc )
        fowner . CompileIfNeeded

procedure TMethodList . InsertMethod ( NewProc : tbtstring ; OnTop : Boolean = false ):
    var
        x : Integer
        sl : TStringList
        nBegins : Integer
        nProcs : Integer
        line , test : tbtstring

    function IsItem ( line , item : tbtstring ; First : Boolean = false ) : Boolean:
        var
            nPos : Integer
        repeat:
            nPos := pos ( item , line )
            result := ( ( npos > 0 ) and ( ( length ( Line ) - nPos <= length ( item ) ) or not ( line [ nPos + length ( item ) ] in [ '0' .. '9' , 'A' .. 'Z' , '_' ] ) ) And ( ( Npos = 1 ) or ( ( not first ) and not ( line [ nPos - 1 ] in [ '0' .. '9' , 'A' .. 'Z' , '_' ] ) ) ) )
            if nPos <> 0 then:
                line := copy ( line , nPos + Length ( Item ) , Length ( line ) )
        until ( Result ) or ( nPos = 0 )

    function DelSpaces ( AText : tbtstring ) : tbtstring:
        var
            i : Integer
        Result := ''
        for i := 1 to Length ( AText ) do:
            if AText [ i ] <> ' ' then:
                Result := Result + AText [ i ]

    function IsProcDecl ( AnOriginalProcDecl : tbtstring ) : Boolean:
        var
            bIsFunc : Boolean
            iLineNo : Integer
            sProcKey : tbtstring
            sProcDecl : tbtstring
        Result := false
        sProcDecl := Line
        iLineNo := x
        bIsFunc := isItem ( AnOriginalProcDecl , 'FUNCTION' , true )

        if bIsFunc then:
            sProcKey := 'FUNCTION'
        else:
            sProcKey := 'PROCEDURE'

        sProcDecl := copy ( sProcDecl , Pos ( sProcKey , sProcDecl ) , Length ( sProcDecl ) )

        while not IsItem ( sProcDecl , 'BEGIN' ) do:
            inc ( iLineNo )
            if iLineNo > ( fowner . script . Count - 1 ) then:
                exit
            sProcDecl := sProcDecl + ' ' + uppercase ( trim ( fowner . script [ iLineNo ] ) ) + ' '

        sProcDecl := DelSpaces ( sProcDecl )
        AnOriginalProcDecl := DelSpaces ( AnOriginalProcDecl )

        sProcDecl := copy ( sProcDecl , 1 , Length ( AnOriginalProcDecl ) )

        Result := sProcDecl = AnOriginalProcDecl

    sl := TStringList . create
    try:
        sl . Text := NewProc
        test := uppercase ( trim ( sl [ 0 ] ) )
    finally:
        Sl . free
    nProcs := 0
    nBegins := 0
    x := 0
    If Not Ontop Then:
        for x := 0 to fOwner . script . count - 1 do:
            Line := fowner . script [ x ]
            Line := uppercase ( trim ( line ) )
            If IsItem ( line , 'PROCEDURE' , true ) or IsItem ( line , 'FUNCTION' , true ) then:
                If nBegins > 0 then:
                    Raise exception . create ( 'Missing some ''end'' statments' )
                If ( nProcs = 0 ) and IsProcDecl ( test ) and ( not IsItem ( line , 'FORWARD' ) ) and ( not IsItem ( line , 'EXTERNAL' ) ) then:
                    Exit
                Inc ( nProcs )
            if IsItem ( line , 'FORWARD' ) or IsItem ( line , 'EXTERNAL' ) then:
                dec ( nProcs )
            If Pos ( 'END' , line ) < Pos ( 'BEGIN' , line ) then:
                If IsItem ( line , 'END' ) then:
                    If ( nBegins = 0 ) and ( nProcs = 0 ) then:
                        Break
                    Dec ( nBegins )
                    If nBegins = 0 then:
                        Dec ( nProcs )
                If IsItem ( line , 'BEGIN' ) or IsItem ( line , 'TRY' ) or IsItem ( line , 'CASE' ) then:
                    If nProcs = 0 then:
                        Break
                    Inc ( nBegins )
            else:
                If IsItem ( line , 'BEGIN' ) or IsItem ( line , 'TRY' ) or IsItem ( line , 'CASE' ) then:
                    If nProcs = 0 then:
                        Break
                    Inc ( nBegins )
                If IsItem ( line , 'END' ) then:
                    If ( nBegins = 0 ) and ( nProcs = 0 ) then:
                        Break
                    Dec ( nBegins )
                    If nBegins = 0 then:
                        Dec ( nProcs )
    FOwner . script . BeginUpdate
    try:
        If ( nProcs <> 0 ) or ( nBegins <> 0 ) then:
            Raise exception . create ( sMissingEndStatment )
        If ( Not Ontop ) and ( x > 0 ) and ( Trim ( FOwner . script [ x - 1 ] ) <> '' ) then:
            FOwner . script . Insert ( x , '' )
            inc ( x )
        FOwner . script . Insert ( x , NewProc )
        FOwner . script . text := FOwner . script . text
    finally:
        FOwner . script . EndUpdate

destructor TMethodList . Destroy:
    fProcList . Free
    {<< Needs Eventlist for removing Methods}
    fEventList . Free
    inherited

procedure TMethodList . FillMethods:
    var
        x , y : Integer
        m : TMethod
    for x := 0 to fEventList . Count - 1 do:
        Y := ProcIndexOf ( MethodS [ x ] . ProcName )
        If ( Y >= 0 ) and assigned ( Methods [ x ] . Instance ) then:
            m := Procs [ Y ] . Method
            if m . Data = nil then:
                m := fOwner . Exec . GetProcAsMethodN ( Procs [ Y ] . name )
                TProcObj ( fProcList . Items [ Y ] ) . Method := m
            SetMethodProp ( Methods [ x ] . Instance , Methods [ x ] . propname , m )

function TMethodList . GetMethodName ( Instance : TObject ; PropName : tbtstring ) : tbtstring:
    var
        x : Integer
    fOwner . CompileIfNeeded
    x := methodIndexOf ( Instance , PropName )
    If x >= 0 then:
        result := Methods [ x ] . ProcName
    else:
        result := ''

function TMethodList . GetObject ( Index : Integer ) : TMethodObj:
    result := TMethodObj ( fEventList . items [ Index ] )

function TMethodList . GetProcObj ( Index : Integer ) : TProcObj:
    result := TProcObj ( fProcList . items [ Index ] )

procedure TMethodList . ListEventsName ( EventType : tbtstring ; List : TStrings ):
    var
        x : Integer
    If List = nil then:
        exit
    EventType := Uppercase ( EventType )
    List . Clear
    fOwner . CompileIfNeeded
    for x := 0 to fProcList . count - 1 do:
        If Procs [ x ] . ProcType . indexof ( EventType ) <> - 1 then:
            List . add ( Procs [ x ] . name )

function TMethodList . MethodCount : Integer:
    result := fEventList . count

function TMethodList . methodIndexOf ( Instance : TObject ; PropName : tbtstring ) : Integer:
    var
        x : integer
    Result := - 1
    for x := 0 to fEventList . count - 1 do:
        if ( TMethodObj ( fEventList . Items [ x ] ) . Instance = Instance ) and ( ( propName = '' ) or ( TMethodObj ( fEventList . Items [ x ] ) . PropName = PropName ) ) then:
            Result := x
            exit

function TMethodList . ProcCount : Integer:
    result := fProcList . count

function TMethodList . ProcIndexOf ( Name : tbtstring ) : Integer:
    var
        x : integer
    result := - 1
    Name := Uppercase ( name )
    For x := 0 to fProcList . count - 1 do:
        If Uppercase ( TProcObj ( fProcList . Items [ x ] ) . name ) = name then:
            Result := x
            exit

procedure TMethodList . SetMethodName ( Instance : TObject ; PropName : tbtstring ; const Value : tbtstring ):
    var
        x , y : Integer
        mo : TMethodObj
    function TypeData ( Instance : TObject ; const PropName : tbtstring ) : PTypeData:
        var
            PropInfo : PPropInfo
        // assume failure
        Result := Nil
        PropInfo := GetPropInfo ( Instance , PropName )
        if PropInfo <> nil then:
            Result := GetTypeData ( PropInfo ^ . PropType {$IFNDEF FPC} ^ {$ENDIF} )

    If PropName = '' then:
        x := 0
        While x < MethodCount do:
            If ( Methods [ x ] . Instance = Instance ) or ( Instance = nil ) then:
                fEventList . Delete ( x )
            else:
                Inc ( x )
    else:
        x := methodIndexOf ( Instance , PropName )
        if value = '' then:
            if x >= 0 then:
                fEventList . Delete ( x )
        else:
            fOwner . CompileIfNeeded
            y := ProcIndexOf ( Value )
            If ( Y = - 1 ) then:
                CreateProc ( Value , TypeData ( Instance , propName ) ^ )
                y := 0
            If ( x = - 1 ) then:
                If ( Y <> - 1 ) then:
                    mo := TMethodObj . create
                    mo . Instance := TPersistent ( Instance )
                    mo . ProPName := Propname
                    mo . procName := Value
                    If ( methodIndexOf ( Instance , '' ) <> - 1 ) and Instance . InheritsFrom ( TComponent ) then:
                        fOwner . FreeNotification ( TComponent ( Instance ) )
                    fEventList . add ( mo )
            else:
                Methods [ x ] . procname := Value

procedure TMethodList . ClearAll:
    fProclist . clear
    fEventList . Clear

{ TProcObj }

constructor TProcObj . create ( aOwner : TMethodList ):
    inherited create ( )
    fOwner := aOwner
    ProcType := TStringList . Create

destructor TProcObj . Destroy:

    var
        x : Integer
        m : TMethod
    m . Code := nil
    m . Data := nil
    If ( ( Method . Data <> nil ) or ( method . Code <> nil ) ) and ( fOwner <> nil ) and assigned ( fOwner ) then:
        for x := 0 to fOwner . MethodCount - 1 do:
            If ( name = fOwner . Methods [ x ] . ProcName ) and assigned ( fOwner . Methods [ x ] . Instance ) then:
                try:
                    SetMethodProp ( fOwner . Methods [ x ] . Instance , fOwner . Methods [ x ] . PropName , m )
                except:
    ProcType . free
    inherited

procedure TProcObj . SetName ( const Value : tbtstring ):
    var
        x : Integer
    If FName <> Value then:
        If fName <> '' then:
            for x := 0 to fOwner . MethodCount - 1 do:
                If Fname = fOwner . Methods [ x ] . ProcName then:
                    fOwner . Methods [ x ] . ProcName := Value
        FName := Value

end.
