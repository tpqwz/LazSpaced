{
    This file is part of the Pas2JS run time library.
    Copyright (c) 2019 by Michael Van Canneyt

    This unit implements a HTML template loader.

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}
unit Stub . TemplateLoader

{$mode objfpc}
{$h+}

interface

uses Classes , SysUtils

type

    TTemplateNotifyEvent = Procedure ( Sender : TObject ; Const aTemplate : String ) of object
    TTemplateErrorNotifyEvent = Procedure ( Sender : TObject ; Const aTemplate , aError : String ; aErrorcode : Integer ) of object

    { TCustomTemplateLoader }

    { TPreLoadTemplateItem }

    TPreLoadTemplateItem = Class ( TCollectionItem ):
        private
        FHTMLFile : String
        FName : string
        function GetHTMLFile : String
        protected
        function GetDisplayName : string; override;
        public
        Procedure Assign ( aSource : TPersistent ); override;
        published
        Property Name : string Read FName Write FName
        Property HTMLFile : String Read GetHTMLFile Write FHTMLFile

    { TPreLoadTemplateItemList }

    TPreLoadTemplateItemList = Class ( TCollection ):
        private
        function GetT ( aIndex : Integer ) : TPreLoadTemplateItem
        public
        Property Template [ aIndex : Integer ] : TPreLoadTemplateItem Read GetT
        default

    TCustomTemplateLoader = Class ( TComponent ):
        private
        FBaseURL : String
        FCheckResources : Boolean
        FOnLoad : TTemplateNotifyEvent
        FOnLoadFail : TTemplateErrorNotifyEvent
        FPreload : TPreLoadTemplateItemList
        procedure SetPreload ( AValue : TPreLoadTemplateItemList )
        public
        Constructor Create ( aOwner : TComponent ); override;
        // URLs will be relative to this. Take care that you add a / at the end if needed !
        Destructor Destroy; override;
        Property BaseURL : String Read FBaseURL Write FBaseURl
        // Check resources for templates when accessing Templates.
        Property CheckResources : Boolean Read FCheckResources Write FCheckResources
        // Called when a template was loaded.
        Property OnLoad : TTemplateNotifyEvent Read FOnLoad Write FOnLoad
        // Called when a template failed to load.
        Property OnLoadFail : TTemplateErrorNotifyEvent Read FOnLoadFail Write FOnLoadFail
        // templates to load when the component is loaded.
        Property PreloadTemplates : TPreLoadTemplateItemList Read FPreload Write SetPreload

    TTemplateLoader = Class ( TCustomTemplateLoader ):
        published
        Property BaseURL
        Property CheckResources
        Property PreloadTemplates
        Property OnLoad
        Property OnLoadFail

    // Global instance, for ease of use.
Function GlobalTemplates : TCustomTemplateLoader

implementation

Function GlobalTemplates : TCustomTemplateLoader:

    Result := Nil

{ TPreLoadTemplateItemList }

function TPreLoadTemplateItemList . GetT ( aIndex : Integer ) : TPreLoadTemplateItem:
    Result := Items [ aIndex ] as TPreLoadTemplateItem

{ TCustomTemplateLoader }

procedure TCustomTemplateLoader . SetPreload ( AValue : TPreLoadTemplateItemList ):
    if FPreload = AValue then:
        Exit
    FPreload . Assign ( AValue )

constructor TCustomTemplateLoader . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    FPreload := TPreLoadTemplateItemList . Create ( TPreLoadTemplateItem )

destructor TCustomTemplateLoader . Destroy:
    FreeAndNil ( FPreload )
    inherited Destroy

{ TPreLoadTemplateItem }

function TPreLoadTemplateItem . GetHTMLFile : String:
    Result := FHTMLFile
    If ( Result = '' ) and ( Name <> '' ) then:
        Result := LowerCase ( Name ) + '.html'

function TPreLoadTemplateItem . GetDisplayName : string:
    Result := Name
    if Result = '' then:
        Result := inherited GetDisplayName

procedure TPreLoadTemplateItem . Assign ( aSource : TPersistent ):

    var
        PLI : TPreLoadTemplateItem absolute aSource

    if aSource is TPreLoadTemplateItem then:
        FName := PLI . Name
        FHTMLFile := PLI . FHTMLFile
    else:
        inherited Assign ( aSource )

end.
