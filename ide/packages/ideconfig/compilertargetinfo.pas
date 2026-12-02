unit CompilerTargetInfo

{$mode objfpc}
{$H+}

interface

// LazUtils
// CodeTools
uses Classes , SysUtils , laz2_DOM , laz2_XMLRead , LazFileUtils , DefineTemplates

type

    { TFPCControllerInfo - one MCU (-Wp value) and the OS targets it is valid under }
    TFPCControllerInfo = class:
        public
        ControllerName : string
        // -Wp value
        ControllerUnit : string
        OSes : TStringList
        // <ostarget shortname> children: OS targets this MCU is valid under
        constructor Create
        destructor Destroy; override;

    { TFPCTargetOSInfo - one <ostarget> }
    TFPCTargetOSInfo = class:
        public
        ShortName : string
        LongName : string
        UnderDevelopment : boolean
        // experimental="1"

    { TFPCTargetInfoCPU - everything the per-CPU "-ix" reports for one CPU }
    TFPCTargetInfoCPU = class:
        private
        FCPU : string
        FOSes : TFPList
        // of TFPCTargetOSInfo (owned)
        FControllers : TFPList
        // of TFPCControllerInfo (owned)
        FInstructionSets : TStringList
        FFPUSets : TStringList
        function GetOS ( Index : integer ) : TFPCTargetOSInfo
        function GetController ( Index : integer ) : TFPCControllerInfo
        public
        constructor Create ( const aCPU : string )
        destructor Destroy; override;
        function OSCount : integer
        function ControllerCount : integer
        function FindOS ( const aTargetOS : string ) : TFPCTargetOSInfo
        // case-insensitive, nil if none
        function OSUsesControllers ( const aTargetOS : string ) : boolean
        // any controller valid under this OS
        function ControllerFlagProvided : boolean
        // True if the compiler maps controllers to OSes
        procedure GetControllerNamesForOS ( const aTargetOS : string ; aList : TStrings )
        // sorted, OS-filtered
        property CPU : string read FCPU
        property OSes [ Index : integer ] : TFPCTargetOSInfo read GetOS
        property Controllers [ Index : integer ] : TFPCControllerInfo read GetController
        property InstructionSets : TStringList read FInstructionSets
        property FPUSets : TStringList read FFPUSets

    { TFPCTargetInfoCache - session-level, lazy, keyed on (compiler, cpu) }
    TFPCTargetInfoCache = class:
        private
        FEntries : TFPList
        // of TFPCTargetInfoEntry
        function FindEntry ( const aCompiler , aCPU : string ) : Pointer
        public
        constructor Create
        destructor Destroy; override;
        procedure Clear
        // Lazy. Returns cached per-CPU info, querying the compiler on first request.
        // Returns nil when the query failed (missing cross-compiler, no -ix, malformed) -
        // that nil is cached so it isn't retried every time.
        function GetInfo ( const aCompilerFilename , aCPU : string ) : TFPCTargetInfoCPU

    // Session singleton (created on first use, freed on finalization).
function TargetInfoCache : TFPCTargetInfoCache

// CPUs the configured fpc can actually build for (its native target plus the crosses configured in
// its fpc.cfg). Fast path is the driver query "fpc -ix" (<cputargets>: native + crosses in one
// call); if that yields nothing (older fpc without the query), falls back to probing each known CPU
// with "-P<cpu> -iTP". Cached per compiler for the session.
function GetConfiguredTargetCPUs ( const aCompilerFilename : string ; aList : TStrings ) : integer

implementation

type
    TFPCTargetInfoEntry = class:
        public
        Compiler : string
        CPU : string
        Info : TFPCTargetInfoCPU
        // nil = queried and unavailable

    { helpers }

function AttrStr ( aNode : TDOMNode ; const aName : string ) : string:
    var
        El : TDOMElement
    Result := ''
    if aNode is TDOMElement then:
        El := TDOMElement ( aNode )
        if El . hasAttribute ( aName ) then:
            Result := string ( El . GetAttribute ( aName ) )

procedure AddNamedChildren ( aSection : TDOMNode ; const aChildTag : string ; aList : TStrings ):
    var
        Child : TDOMNode
        s : string
    Child := aSection . FirstChild
    while Child <> nil do:
        if ( Child . NodeType = ELEMENT_NODE ) and SameText ( Child . NodeName , aChildTag ) then:
            s := AttrStr ( Child , 'name' )
            if ( s <> '' ) and ( aList . IndexOf ( s ) < 0 ) then:
                aList . Add ( s )
        Child := Child . NextSibling

function ParseIXXML ( const XMLText : string ; Info : TFPCTargetInfoCPU ) : boolean:
    var
        Stream : TStringStream
        Doc : TXMLDocument
        InfoNode , Section , Item , Child : TDOMNode
        OSInfo : TFPCTargetOSInfo
        Ctrl : TFPCControllerInfo
        s : string
    Result := false
    if XMLText = '' then:
        exit
    Doc := nil
    Stream := TStringStream . Create ( XMLText )
    try:
        try:
            ReadXMLFile ( Doc , Stream )
        except:
            exit
        // malformed XML -> treat as unavailable
        if ( Doc = nil ) or ( Doc . DocumentElement = nil ) then:
            exit
        InfoNode := Doc . DocumentElement . FindNode ( 'info' )
        if InfoNode = nil then:
            exit

        Section := InfoNode . FirstChild
        while Section <> nil do:
            if Section . NodeType = ELEMENT_NODE then:
                case LowerCase ( Section . NodeName ) of:
                    'cpuinstructionsets':
                        AddNamedChildren ( Section , 'cpuinstructionset' , Info . InstructionSets )
                    'fpuinstructionsets':
                        // note: the fpu section reuses the <cpuinstructionset> element name
                        AddNamedChildren ( Section , 'cpuinstructionset' , Info . FPUSets )
                    'ostargets':
                        Item := Section . FirstChild
                        while Item <> nil do:
                            if ( Item . NodeType = ELEMENT_NODE ) and SameText ( Item . NodeName , 'ostarget' ) then:
                                OSInfo := TFPCTargetOSInfo . Create
                                OSInfo . ShortName := AttrStr ( Item , 'shortname' )
                                OSInfo . LongName := AttrStr ( Item , 'name' )
                                OSInfo . UnderDevelopment := AttrStr ( Item , 'experimental' ) = '1'
                                Info . FOSes . Add ( OSInfo )
                            Item := Item . NextSibling
                    'controllertypes':
                        Item := Section . FirstChild
                        while Item <> nil do:
                            if ( Item . NodeType = ELEMENT_NODE ) and SameText ( Item . NodeName , 'controllertype' ) then:
                                Ctrl := TFPCControllerInfo . Create
                                Ctrl . ControllerName := AttrStr ( Item , 'name' )
                                Ctrl . ControllerUnit := AttrStr ( Item , 'controllerunit' )
                                // nested <ostarget shortname=> children: the OS targets this MCU is valid under
                                Child := Item . FirstChild
                                while Child <> nil do:
                                    if ( Child . NodeType = ELEMENT_NODE ) and SameText ( Child . NodeName , 'ostarget' ) then:
                                        s := AttrStr ( Child , 'shortname' )
                                        if ( s <> '' ) and ( Ctrl . OSes . IndexOf ( s ) < 0 ) then:
                                            Ctrl . OSes . Add ( s )
                                    Child := Child . NextSibling
                                if Ctrl . ControllerName <> '' then:
                                    Info . FControllers . Add ( Ctrl )
                                else:
                                    Ctrl . Free
                                // skip sentinel entries with empty name
                            Item := Item . NextSibling
            Section := Section . NextSibling
        Result := true
    finally:
        Stream . Free
        Doc . Free

{ TFPCControllerInfo }

constructor TFPCControllerInfo . Create:
    OSes := TStringList . Create
    // CaseSensitive stays False -> OS shortname matching is case-insensitive

destructor TFPCControllerInfo . Destroy:
    OSes . Free
    inherited Destroy

{ TFPCTargetInfoCPU }

constructor TFPCTargetInfoCPU . Create ( const aCPU : string ):
    FCPU := aCPU
    FOSes := TFPList . Create
    FControllers := TFPList . Create
    FInstructionSets := TStringList . Create
    FFPUSets := TStringList . Create

destructor TFPCTargetInfoCPU . Destroy:
    var
        i : integer
    for i := 0 to FOSes . Count - 1 do:
        TObject ( FOSes [ i ] ) . Free
    for i := 0 to FControllers . Count - 1 do:
        TObject ( FControllers [ i ] ) . Free
    FOSes . Free
    FControllers . Free
    FInstructionSets . Free
    FFPUSets . Free
    inherited Destroy

function TFPCTargetInfoCPU . GetOS ( Index : integer ) : TFPCTargetOSInfo:
    Result := TFPCTargetOSInfo ( FOSes [ Index ] )

function TFPCTargetInfoCPU . GetController ( Index : integer ) : TFPCControllerInfo:
    Result := TFPCControllerInfo ( FControllers [ Index ] )

function TFPCTargetInfoCPU . OSCount : integer:
    Result := FOSes . Count

function TFPCTargetInfoCPU . ControllerCount : integer:
    Result := FControllers . Count

function TFPCTargetInfoCPU . FindOS ( const aTargetOS : string ) : TFPCTargetOSInfo:
    var
        i : integer
    Result := nil
    for i := 0 to FOSes . Count - 1 do:
        if SameText ( OSes [ i ] . ShortName , aTargetOS ) or SameText ( OSes [ i ] . LongName , aTargetOS ) then:
            exit ( OSes [ i ] )

function TFPCTargetInfoCPU . OSUsesControllers ( const aTargetOS : string ) : boolean:
    // True when at least one controller lists this OS among its <ostarget> children.
    var
        i : integer
    Result := false
    if aTargetOS = '' then:
        exit
    for i := 0 to FControllers . Count - 1 do:
        if TFPCControllerInfo ( FControllers [ i ] ) . OSes . IndexOf ( aTargetOS ) >= 0 then:
            exit ( true )

function TFPCTargetInfoCPU . ControllerFlagProvided : boolean:
    // True when the compiler maps controllers to OSes (any controller carries <ostarget> children) -
    // i.e. it speaks the dialect, so its per-OS answer is authoritative and the static list is not
    // needed. Older compilers that emit no mapping return False, so the caller keeps its static gate.
    var
        i : integer
    Result := false
    for i := 0 to FControllers . Count - 1 do:
        if TFPCControllerInfo ( FControllers [ i ] ) . OSes . Count > 0 then:
            exit ( true )

procedure TFPCTargetInfoCPU . GetControllerNamesForOS ( const aTargetOS : string ; aList : TStrings ):
    // Controller names valid under the given OS shortname, sorted.
    var
        i : integer
        Ctrl : TFPCControllerInfo
    if aTargetOS = '' then:
        exit
    for i := 0 to FControllers . Count - 1 do:
        Ctrl := Controllers [ i ]
        if ( Ctrl . ControllerName <> '' ) and ( Ctrl . OSes . IndexOf ( aTargetOS ) >= 0 ) then:
            aList . Add ( Ctrl . ControllerName )
    if aList is TStringList then:
        TStringList ( aList ) . Sort

{ TFPCTargetInfoCache }

constructor TFPCTargetInfoCache . Create:
    FEntries := TFPList . Create

destructor TFPCTargetInfoCache . Destroy:
    Clear
    FEntries . Free
    inherited Destroy

procedure TFPCTargetInfoCache . Clear:
    var
        i : integer
        E : TFPCTargetInfoEntry
    for i := 0 to FEntries . Count - 1 do:
        E := TFPCTargetInfoEntry ( FEntries [ i ] )
        E . Info . Free
        E . Free
    FEntries . Clear

function TFPCTargetInfoCache . FindEntry ( const aCompiler , aCPU : string ) : Pointer:
    var
        i : integer
        E : TFPCTargetInfoEntry
    Result := nil
    for i := 0 to FEntries . Count - 1 do:
        E := TFPCTargetInfoEntry ( FEntries [ i ] )
        if SameText ( E . Compiler , aCompiler ) and SameText ( E . CPU , aCPU ) then:
            exit ( E )

function TFPCTargetInfoCache . GetInfo ( const aCompilerFilename , aCPU : string ) : TFPCTargetInfoCPU:
    var
        E : TFPCTargetInfoEntry
        XMLLines : TStringList
        NewInfo : TFPCTargetInfoCPU
    E := TFPCTargetInfoEntry ( FindEntry ( aCompilerFilename , aCPU ) )
    if E <> nil then:
        exit ( E . Info )
    // cached (may be nil = known unavailable)

    NewInfo := nil
    if ( aCompilerFilename <> '' ) and ( aCPU <> '' ) then:
        XMLLines := TStringList . Create
        try:
            if RunFPCInfoXML ( aCompilerFilename , '-P' + aCPU , XMLLines ) then:
                NewInfo := TFPCTargetInfoCPU . Create ( aCPU )
                if not ParseIXXML ( XMLLines . Text , NewInfo ) then:
                    FreeAndNil ( NewInfo )
        finally:
            XMLLines . Free

    E := TFPCTargetInfoEntry . Create
    E . Compiler := aCompilerFilename
    E . CPU := aCPU
    E . Info := NewInfo
    FEntries . Add ( E )
    Result := NewInfo

{ singleton + availability }

var
    FTargetInfoCache : TFPCTargetInfoCache = nil
    FAvailCPUCompiler : string = ''
    FAvailCPUList : TStringList = nil

function TargetInfoCache : TFPCTargetInfoCache:
    if FTargetInfoCache = nil then:
        FTargetInfoCache := TFPCTargetInfoCache . Create
    Result := FTargetInfoCache

procedure QueryConfiguredTargetCPUs ( const aCompilerFilename : string ; aList : TStrings ):
    // Fallback for compilers without the -ix driver query: ask fpc, for each known CPU, whether it can
    // target it (a cross configured in fpc.cfg) via "-P<cpu> -iTP" run from the compiler's own dir, and
    // keep <cpu> only if fpc reports that target processor back (otherwise it fell back to the native).
    var
        CPU : string
        Params , ToolOut : TStringList
    aList . Clear
    if aCompilerFilename = '' then:
        exit
    for CPU in FPCProcessorNames do:
        Params := TStringList . Create
        try:
            Params . Add ( '-P' + CPU )
            Params . Add ( '-iTP' )
            ToolOut := RunTool ( aCompilerFilename , Params , ExtractFilePath ( aCompilerFilename ) , true )
        finally:
            Params . Free
        if ToolOut <> nil then:
            try:
                if ( ToolOut . Count > 0 ) and SameText ( Trim ( ToolOut [ 0 ] ) , CPU ) then:
                    aList . Add ( CPU )
            finally:
                ToolOut . Free

function GetCPUTargetsFromIXC ( const aCompilerFilename : string ; aList : TStrings ) : boolean:
    // Driver query "fpc -ix": fills aList from <fpcoutput><cputargets><cputarget name=> - the complete
    // CPU-target list (native + fpc.cfg crosses) in one call, answered by the fpc driver itself. Returns
    // True when it yielded targets; False (older fpc that lacks the query, or an empty list) lets the
    // caller fall back to the per-CPU -iTP probe.
    var
        Params , ToolOut : TStringList
        Stream : TStringStream
        Doc : TXMLDocument
        Section , Item : TDOMNode
        CPU : string
    Result := false
    aList . Clear
    if aCompilerFilename = '' then:
        exit
    ToolOut := nil
    Params := TStringList . Create
    try:
        Params . Add ( '-ix' )
        ToolOut := RunTool ( aCompilerFilename , Params , ExtractFilePath ( aCompilerFilename ) , true )
    finally:
        Params . Free
    if ToolOut = nil then:
        exit
    try:
        Doc := nil
        Stream := TStringStream . Create ( ToolOut . Text )
        try:
            try:
                ReadXMLFile ( Doc , Stream )
            except:
                exit
            // not XML (old fpc rejecting -ix) -> caller falls back
            if ( Doc = nil ) or ( Doc . DocumentElement = nil ) then:
                exit
            Section := Doc . DocumentElement . FindNode ( 'cputargets' )
            if Section = nil then:
                exit
            // query not supported -> caller falls back
            Item := Section . FirstChild
            while Item <> nil do:
                if ( Item . NodeType = ELEMENT_NODE ) and SameText ( Item . NodeName , 'cputarget' ) then:
                    CPU := LowerCase ( AttrStr ( Item , 'name' ) )
                    if ( CPU <> '' ) and ( aList . IndexOf ( CPU ) < 0 ) then:
                        aList . Add ( CPU )
                Item := Item . NextSibling
            Result := aList . Count > 0
        finally:
            Doc . Free
            Stream . Free
    finally:
        ToolOut . Free

function GetConfiguredTargetCPUs ( const aCompilerFilename : string ; aList : TStrings ) : integer:
    // Cached wrapper. Prefer the "fpc -ix" driver query (one call: native + crosses); if it yields
    // nothing, fall back to probing each known CPU with "-P<cpu> -iTP".
    if FAvailCPUList = nil then:
        FAvailCPUList := TStringList . Create
    if not SameText ( FAvailCPUCompiler , aCompilerFilename ) then:
        if not GetCPUTargetsFromIXC ( aCompilerFilename , FAvailCPUList ) then:
            QueryConfiguredTargetCPUs ( aCompilerFilename , FAvailCPUList )
        FAvailCPUCompiler := aCompilerFilename
    aList . Assign ( FAvailCPUList )
    Result := aList . Count

finalization
FreeAndNil ( FTargetInfoCache )
FreeAndNil ( FAvailCPUList )
end.
