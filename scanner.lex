
%{
/* ===================================
   1. DEFINITIONS SECTION
   =================================== */

#include "tokens.hpp"
#include "output.hpp"
#include <string>

std::string g_string_value;
bool null_seen = false;

void append_char(char c) {
    if (!null_seen) {
        g_string_value += c;
    }
}

int hex_digit(char c) {
    if (c >= '0' && c <= '9') return c - '0';
    if (c >= 'a' && c <= 'f') return c - 'a' + 10;
    return c - 'A' + 10;
}

%}

%option noyywrap yylineno

/* Regular expression definitions */

whitespace    [ \t\r\n]
letter        [A-Za-z]
digit         [0-9]
string_char   [\x20\x21\x23-\x5B\x5D-\x7E\t]

%x IN_STRING

%%

    /* ===================================
       2. RULES SECTION
       =================================== */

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

[+\-*/]      { return BINOP; }

"//"[^\r\n]*  { return COMMENT; }

{letter}({letter}|{digit})*    { return ID; }

(0|[1-9]{digit}*)              { return NUM; }

(0|[1-9]{digit}*)b             { return NUM_B; }

\"    {
    g_string_value.clear();
    null_seen = false;
    BEGIN(IN_STRING);
}

<IN_STRING>\"    {
    BEGIN(INITIAL);
    return STRING;
}

<IN_STRING>{string_char}+    {
    for (int i = 0; i < yyleng; i++) {
        append_char(yytext[i]);
    }
}

<IN_STRING>\\\\    { append_char('\\'); }
<IN_STRING>\\\"    { append_char('"'); }
<IN_STRING>\\n     { append_char('\n'); }
<IN_STRING>\\r     { append_char('\r'); }
<IN_STRING>\\t     { append_char('\t'); }
<IN_STRING>\\0     { null_seen = true; }

<IN_STRING>\\x[0-9a-fA-F]{2}    {
    int value = hex_digit(yytext[2]) * 16 + hex_digit(yytext[3]);

    if (!((value >= 0x20 && value <= 0x7E) ||
          value == 9 || value == 10 || value == 13)) {
        output::errorUndefinedEscape(yytext + 1);
    }

    append_char((char)value);
}

<IN_STRING>\\x[^\"\\\r\n]{0,2}    {
    output::errorUndefinedEscape(yytext + 1);
}

<IN_STRING>\\[^\\\"nrt0x\r\n]    {
    output::errorUndefinedEscape(yytext + 1);
}

<IN_STRING>\\    { output::errorUnclosedString(); }

<IN_STRING>(\r\n|\r|\n)    { output::errorUnclosedString(); }

<IN_STRING><<EOF>>    { output::errorUnclosedString(); }

<IN_STRING>.    { output::errorUnknownChar(yytext[0]); }

{whitespace}+    { }

.    { output::errorUnknownChar(yytext[0]); }

%%

/* ===================================
   3. C/C++ CODE SECTION
   =================================== */
