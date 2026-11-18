%option noyywrap yylineno

%{
#include "tokens.hpp"
#include "output.hpp"
%}

%%

[ \t\r\n]+    ;

.             ;

%%
