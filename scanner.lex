
%{
/* ===================================
   1. DEFINITIONS SECTION
   =================================== */

#include "tokens.hpp"
#include "output.hpp"

%}

%option noyywrap yylineno

/* Regular expression definitions */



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

(=|!|<|>)=?    { return RELOP; }

[+\-*/]          { return BINOP; }

"//"[^\r\n]*    { return COMMENT; }


%%

/* ===================================
   3. C/C++ CODE SECTION
   =================================== */

/* Write helper functions here, if needed */

