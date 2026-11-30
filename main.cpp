#include <string>
#include "tokens.hpp"
#include "output.hpp"

/* defined in scanner.lex: decoded value of the last STRING token */
extern std::string g_string_value;

int main() {
    int token;
    while ((token = yylex())) {
        if (token == STRING) {
            output::printToken(yylineno, STRING, g_string_value.c_str());
        } else {
            output::printToken(yylineno, static_cast<tokentype>(token), yytext);
        }
    }
    return 0;
}