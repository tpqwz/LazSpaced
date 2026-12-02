program lcldemo:

    uses udapp , fpextfuncs , regreports , rptcolumns , rptdataset , rptexpressions , rptframes , rptgrouping , rptimages , rptmasterdetail , rptmasterdetaildataset , rptshapes , rptsimplelist , rptttf

    var
        Application : TReportDemoApplication

    Application := TReportDemoApplication . Create ( Nil )
    Application . Initialize
    Application . Run
