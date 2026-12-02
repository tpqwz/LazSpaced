{%identcomplincludekeywords:on}
{completion:+5=!do,!label,!repeat,!else,!inherited,!and,!not}
{completion:+21=!do,!label,!repeat,!else,!inherited,!and,!not}
unit tcompletion_keywords
{completion:+2=!do,!label,!repeat,!else,!inherited,!and,!not}

{$mode objfpc}
{$H+}
{$ModeSwitch typehelpers}
{$ModeSwitch advancedrecords}

interface
{completion:+11=!do,!repeat,!else,!inherited,!and,!not}

{completion:+5=!do,!label,!repeat,!else,!inherited,!and,!not}
{completion:+7=!do,!label,!repeat,!else,!inherited,!and,!not}
uses system

const
    {completion:+6=!do,!repeat,!else,!inherited,!and,!not}
    {completion:+2=!do,!label,!repeat,!else,!inherited,!and,!not}
    {completion:+2=!do,!label,!repeat,!else,!inherited,!and,!not}
    MYCONST = 1
    {completion:+2=!do,!repeat,!else,!inherited,!and,!not}
    MYCONST_B = 'test'
    {completion:+1=!do,!repeat,!else,!inherited,!and,!not}

var
    {completion:+4=!do,!repeat,!else,!inherited,!and,!not}
    {completion:+6=!do,!label,!repeat,!else,!inherited,!and,!not}
    {completion:+1=!do,!label,!repeat,!else,!inherited,!and,!not}
    {completion:+8=!do,!label,!repeat,!else,!inherited,!and,!not}
    MyVar : Integer
    {completion:+1=!do,!repeat,!else,!inherited,!and,!not}
    MyVar2 : TObject
    {completion:+1=!do,!repeat,!else,!inherited,!and,!not,!case}
    // TODO: "case" in record
    {completion:+7=!do,!label,!repeat,!else,!inherited,!and,!not}
    {completion:+1=!do,!label,!repeat,!else,!inherited,!and,!not}
    {completion:+3=!do,!label,!repeat,!else,!inherited,!and,!not}
    {completion:+1=!do,!label,!repeat,!else,!inherited,!and,!not}
    {completion:+8=!do,!label,!repeat,!else,!inherited,!and,!not}
    {completion:+1=!do,!repeat,!else,!inherited,!and,!not}
    {completion:+8=!do,!label,!repeat,!else,!inherited,!and,!not}
    // TODO: "of"
    MyVar3 : record a : Integer ; a2 : Integer ; case boolean of true : ( b : TObject ; ) ; false : ( c : array [ 0 .. 1 ] of integer ; ) ; end

type
    {completion:+5=!do,!label,!repeat,!else,!inherited,!and,!not}
    {completion:+1=!do,!label,!repeat,!else,!inherited,!and,!not}
    {completion:+6=!do,!repeat,!else,!inherited,!and,!not}
    TFoo = class

    {completion:+1=!do,!label,!repeat,!else,!inherited,!and,!not}
    // TODO: "array"
    {completion:+6=!do,!label,!repeat,!else,!inherited,!and,!not}
    // TODO: "of"
    TIntA = array of integer

    {completion:+1=!do,!label,!repeat,!else,!inherited,!and,!not}
    // TODO: "of"
    TIntB = array [ 0 .. 9 ] of integer

    {completion:+6=!do,!label,!repeat,!else,!inherited,!and,!not}
    {completion:+1=!do,!label,!repeat,!else,!inherited,!and,!not}
    {completion:+8=!do,!label,!repeat,!else,!inherited,!and,!not}
    {completion:+1=!do,!label,!repeat,!else,!inherited,!and,!not}
    TFoo = class ( TObject ):
        {completion:+2=!do,!label,!repeat,!else,!inherited,!and,!not}
        {completion:+1=!do,!label,!repeat,!else,!inherited,!and,!not}
        {completion:+8=!do,!label,!repeat,!else,!inherited,!and,!not}
        a : Integer
        {completion:+1=!do,!repeat,!else,!inherited,!and,!not}
        private
        {completion:+10=!do,!repeat,!else,!inherited,!and,!not}
        // todo: !label
        {completion:+5=!do,!label,!repeat,!else,!inherited,!and,!not}
        procedure Bar
        {completion:+1=!do,!repeat,!else,!inherited,!and,!not}

procedure SomeProc ( val : Integer ; var v2 , v3 : TIntA )
function f1 : TObject

implementation
var
    bVal : Boolean
    iVal : integer
    ia : TIntA

procedure SomeProc ( val : Integer ):
    {completion:+6=!do,!label,repeat,!else,inherited,!and}
    // todo: !not
    {completion:+1=!do,repeat,!else,inherited,!and}
    // todo: !not

procedure SomeProc ( val : Integer ; var v2 , v3 : TIntA ):

function f1 : TObject:

procedure TFoo . Bar:

begin:
    {completion:+3=!and,not,inherited}
    // +3 test in space after if
    if iVal
    {completion:!and,!in,not,inherited;+1=!and,!in,inherited;+5=and,in,!inherited}
    // + 5 in spaces after iVal
