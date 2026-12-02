program Advanced:

    // this includes the LCL widgetset
    //SpeedDemo in 'SpeedDemo.pas' {SpeedForm},
    //DrawTreeDemo in 'DrawTreeDemo.pas' {DrawTreeForm},
    //GeneralAbilitiesDemo in 'GeneralAbilitiesDemo.pas' {frmGeneralAbilities},
    //PropertiesDemo in 'PropertiesDemo.pas' {PropertiesForm},
    //GridDemo in 'GridDemo.pas' {GridForm},
    //Editors in 'Editors.pas',
    //VisibilityDemo in 'VisibilityDemo.pas' {VisibilityForm},
    //AlignDemo in 'AlignDemo.pas' {AlignForm},
    {MainForm}
    //WindowsXPStyleDemo in 'WindowsXPStyleDemo.pas' {WindowsXPForm},
    //MultilineDemo in 'MultilineDemo.pas' {NodeForm},
    //HeaderCustomDrawDemo in 'HeaderCustomDrawDemo.pas' {HeaderOwnerDrawForm},
    {StateForm}
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , Main in 'Main.pas' , States in 'States.pas' , Printer4Lazarus

    {$R *.res}
    {$R extraresources.res}

    Application . Scaled := True
    Application . Title := ''
    Application . Initialize
    Application . CreateForm ( TMainForm , MainForm )
    Application . CreateForm ( TStateForm , StateForm )
    Application . Run
