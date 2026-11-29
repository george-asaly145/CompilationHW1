%{
/* ===================================
   1. DEFINITIONS SECTION
   =================================== */

#include "tokens.hpp"
#include "output.hpp"

%}

%option noyywrap yylineno

/* Regular expression definitions */

whitespace [ \t\r\n]
letter    [A-Za-z]
digit     [0-9]
string_char    [^\"\\\r\n]
escape_sequence    \\([\\\"nrt0]|x[0-9a-fA-F]{2})
illegal_escape     \\[^\\\"nrt0x\r\n]

%x IN_STRING

%%

    /* ===================================
       2. RULES SECTION
       =================================== */

    /* Write your token rules here */

"void"       { return VOID; }
"int"        { return INT; }
"byte"       { return BYTE; }
"bool"       { return BOOL; }
"and"        { return AND; }
"or"         { return OR; }
"not"        { return NOT; }
"true"       { return TRUE; }
"false"      { return FALSE; }
"return"     { return RETURN; }
"if"         { return IF; }
"else"       { return ELSE; }
"while"      { return WHILE; }
"break"      { return BREAK; }
"continue"   { return CONTINUE; }

";"          { return SC; }
","          { return COMMA; }
"("          { return LPAREN; }
")"          { return RPAREN; }
"{"          { return LBRACE; }
"}"          { return RBRACE; }

"="          { return ASSIGN; }

(==|!=|[<>]=?)    { return RELOP; }

[+\-*/]          { return BINOP; }

"//"[^\r\n]*    { return COMMENT; }

{letter}({letter}|{digit})*    { return ID; }

([0]|[1-9]{digit}*)             {return NUM; }

([0]|[1-9]{digit}*)b           {return NUM_B; }





\"    { BEGIN(IN_STRING); yymore(); }

<IN_STRING>{string_char}+    { yymore(); }

<IN_STRING>{escape_sequence}    { yymore(); }

<IN_STRING>\"    {
    BEGIN(INITIAL);
    return STRING;
}

<IN_STRING>(\r\n|\r|\n)    { output::errorUnclosedString(); }

<IN_STRING>{illegal_escape}     {
    output::errorUndefinedEscape(yytext + 1);
}

<IN_STRING><<EOF>>    { output::errorUnclosedString(); }



{whitespace}+    { /* Ignore whitespace */ }


.    { output::errorUnknownChar(yytext[0]); }

%%

/* ===================================
   3. C/C++ CODE SECTION
   =================================== */

/* Write helper functions here, if needed */